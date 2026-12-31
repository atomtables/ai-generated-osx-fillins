# Running Google Chrome 87 on OS X 10.9 Mavericks: Root Causes, Fixes & Remaining Graphical Glitches

This document explains **why** `/Applications/Google Chrome.app` (Chrome `87.0.4280.88`, minimum OS `10.10.0`) initially failed to load and run on OS X 10.9.5 Mavericks under `OSXFillinsPatcher`, how each failure was resolved in OSXFillins, and the exact AppKit/WindowServer mechanics behind the remaining UI/graphical glitches.

---

## Part 1: Why Google Chrome Failed (Root Causes & Fixes)

Chrome 87 is a multi-process Chromium application (`Google Chrome` launcher + `Google Chrome Framework` + GPU/Renderer/Utility/Plugin helpers + `chrome_crashpad_handler` + `libwidevinecdm.dylib`). Getting it from `SIGABRT` in `main()` to a fully composited New Tab page uncovered **seven distinct compatibility layers** between OS X 10.9 and 10.10+:

### 1. Private `libc++.1.dylib` Hijacking (`JavaScriptCore`)
- **Symptom:** `Google Chrome.real` aborted immediately in `main()` (`SIGABRT`) when `dlopen`ing `Google Chrome Framework`:
  ```
  Symbol not found: __ZNSt3__122__libcpp_verbose_abortEPKcz
    Referenced from: /System/Library/Frameworks/JavaScriptCore.framework/Versions/A/JavaScriptCore
  ```
- **Why it happened:**
  - `DYLD_LIBRARY_PATH` matches libraries strictly by **basename** (`libc++.1.dylib`), regardless of their original install path.
  - `ATAppPatcher` previously enabled `shims/lib` (which includes our 10.9-based `libc++.1.dylib` shim) whenever *any* binary in the bundle linked `/usr/lib/libc++.1.dylib`.
  - Chromium statically bundles its own C++ standard library, so neither `Google Chrome` nor `Google Chrome Framework` links `/usr/lib/libc++.1.dylib`—only the nested Widevine DRM library (`libwidevinecdm.dylib`) did, and it did not even use any missing 10.10 `libc++` symbols.
  - Putting `shims/lib` on `DYLD_LIBRARY_PATH` hijacked `JavaScriptCore.framework`'s private `Versions/A/Frameworks/libc++.1.dylib` (on systems with an upgraded WebKit/JavaScriptCore), replacing it with 10.9's older `/usr/lib/libc++.1.dylib` and breaking C++ ABI symbols inside `JavaScriptCore`.
- **Fix:** Added `needsLibCppShim` detection in `Tools/osxfillins-run/osxfillins_macho.{h,c}`, `Tools/osxfillins-run/main.c`, and `Tools/OSXFillinsPatcher/ATAppPatcher.m` so `shims/lib` (with `libc++.1.dylib`) is only selected when a binary is a Swift binary or explicitly references missing 10.10 `__time_get_c_storage` symbols; otherwise `shims/lib-no-cxx` is used.

### 2. Missing `_NSURLQuarantinePropertiesKey` in `CoreFoundation` Two-Level Namespace
- **Symptom:** `dlopen` of `Google Chrome Framework` failed with:
  ```
  Symbol not found: _NSURLQuarantinePropertiesKey
    Expected in: /System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation
  ```
- **Why it happened:**
  - Although declared in `<Foundation/NSURL.h>`, on macOS all `NSURL*Key` file-resource constants (as well as `NSThumbnail1024x1024SizeKey` and `NSCalendarIdentifier*`) are exported by **`CoreFoundation.framework`**, not `Foundation.framework`.
  - Under Mach-O two-level namespaces, Chrome's linker recorded `_NSURLQuarantinePropertiesKey` as `(from CoreFoundation)`. OSXFillins had previously defined `kCFURLQuarantinePropertiesKey` in `libOSXFillinsCoreFoundation.dylib` but placed `NSURLQuarantinePropertiesKey` in `libOSXFillinsFoundation.dylib`, leaving it invisible to `CoreFoundation` bindings.
  - In addition, OS X 10.9's `NSURL` resource-value machinery does not natively understand `"NSURLQuarantinePropertiesKey"`.
- **Fix:** Moved the CoreFoundation-owned `NSURL*Key`, `NSThumbnail1024x1024SizeKey`, and `NSCalendarIdentifierIslamic*` constant definitions into `Sources/OSXFillinsCoreFoundation/ATCoreFoundationCompatibility.c` (re-exported by the `CoreFoundation.framework` shim) and added `NSURL` swizzling in `Sources/OSXFillinsFoundation/ATNSURLCompatibility.m` that bridges `NSURLQuarantinePropertiesKey` to LaunchServices' `LSCopyItemAttribute` / `LSSetItemAttribute` (`kLSItemQuarantineProperties`).

### 3. Missing `_CMSampleBufferCreateReady` in `CoreMedia`
- **Symptom:** `dlopen` of `Google Chrome Framework` failed with:
  ```
  Symbol not found: _CMSampleBufferCreateReady
    Expected in: /System/Library/Frameworks/CoreMedia.framework/Versions/A/CoreMedia
  ```
- **Why it happened:**
  - `CMSampleBufferCreateReady` (along with `CMSampleBufferCreateReadyWithImageBuffer` and `CMAudioSampleBufferCreateReadyWithPacketDescriptions`) was introduced in OS X 10.10 as a convenience wrapper over OS X 10.7's `CMSampleBufferCreate` with `dataReady = true` and `makeDataReadyCallback = NULL`.
  - OSXFillins did not yet have a `CoreMedia` compatibility library or proxy shim.
- **Fix:** Created `Sources/OSXFillinsCoreMedia/ATCoreMediaCompatibility.{h,c}` (`libOSXFillinsCoreMedia.dylib`) and added the `CoreMedia.framework` proxy shim in `Tools/build-shims.sh`, `Tools/build-macos-10.9.sh`, `Tools/build-linux.sh`, `Tools/verify_exports.py`, and `OSXFillins.xcodeproj/project.pbxproj`.

### 4. Missing `_abort_report_np` in `libSystem.B.dylib`
- **Symptom:** Static Mach-O audit showed `Google Chrome Framework` and all four `Google Chrome Helper` executables had a non-weak undefined reference to `_abort_report_np` from `libSystem.B.dylib`.
- **Why it happened:**
  - `abort_report_np(const char *fmt, ...)` was added to macOS `libsystem_c` in OS X 10.11. Modern Chromium/Clang toolchains emit calls to it on fatal aborts even when targeting deployment target 10.10.
- **Fix:** Implemented `abort_report_np` in `Sources/OSXFillinsSystem/ATTraceActivityCompatibility.{h,c}` (re-exported by `shims/lib/libSystem.B.dylib`), formatting the message to `stderr` before calling `abort()`.

### 5. Runtime Crash: `+[NSFont systemFontOfSize:weight:]` Unrecognized Selector
- **Symptom:** Once Chrome loaded and began constructing its browser UI, the browser process crashed (`SIGILL` via `-[NSApplication _crashOnException:]`) with:
  ```
  +[NSFont systemFontOfSize:weight:]: unrecognized selector sent to class NSFont
  ```
- **Why it happened:**
  - `+[NSFont systemFontOfSize:weight:]` and the `NSFontWeight*` constants were introduced together in OS X 10.11.
  - `libOSXFillinsAppKit.dylib` exported the `NSFontWeightUltraLight`..`NSFontWeightBlack` symbols, but did not implement the matching `NSFont` class methods.
  - Chrome 87 checks for weak-linked `NSFontWeight*` symbol presence (non-NULL pointer check) to decide whether to call `+[NSFont systemFontOfSize:weight:]`. Seeing our exported `NSFontWeight*` constants, Chrome took the 10.11+ code path and crashed when calling the missing selector on 10.9's `NSFont`.
- **Fix:** Implemented `+[NSFont systemFontOfSize:weight:]`, `+[NSFont monospacedDigitSystemFontOfSize:weight:]`, and `+[NSFont monospacedSystemFontOfSize:weight:]` in `Sources/OSXFillinsAppKit/ATNSAppKitCompatibility.{h,m}` using `NSFont` + `NSFontManager`.

### 6. OS X 10.9 CoreText Crash in `CTFontManagerCreateFontDescriptorFromData` (`SpiderSymbol`)
- **Symptom:** After `NSFont` was fixed, Chrome crashed with `SIGSEGV` in `CrBrowserMain`:
  ```
  0 libFontParser.dylib  TFPFont::GetNumberOfGlyphs() const + 28
  4 CoreGraphics         CGFontGetNumberOfGlyphs + 9
  5 CoreText             TBaseFont::CopyGraphicsFont() const + 52
  7 CoreText             CTFontDrawGlyphs + 144
  ```
- **Why it happened:**
  - At startup, Skia probes macOS font smoothing by loading an embedded 2-glyph TrueType font named `SpiderSymbol` from memory using `CTFontManagerCreateFontDescriptorFromData(data)` followed by `CTFontCreateWithFontDescriptor(desc, 16.0, NULL)` and `CTFontDrawGlyphs(...)`.
  - OS X 10.9 Mavericks has a native CoreText bug (fixed by Apple in OS X 10.10): a `CTFontRef` created via `CTFontManagerCreateFontDescriptorFromData` -> `CTFontCreateWithFontDescriptor` leaves its internal `TBaseFont` / `TFPFont` pointer broken/NULL, causing a deterministic `SIGSEGV` when drawing glyphs or querying `CopyGraphicsFont`/`CopyFamilyName`. (Confirmed reproducible in a 10-line standalone C program on 10.9 with zero shims.)
  - Creating the font via `CGDataProviderCreateWithCFData` -> `CGFontCreateWithDataProvider` -> `CTFontCreateWithGraphicsFont` works reliably on 10.9.
- **Fix:** Interposed `CTFontManagerCreateFontDescriptorFromData`, `CTFontCreateWithFontDescriptor`, and `CTFontCreateWithFontDescriptorAndOptions` in `Sources/OSXFillins/ATOSXFillinsUmbrella.m`. The descriptor created from raw font data carries the backing `CGFontRef` in a custom `CTFontDescriptor` attribute (automatically reference-counted and propagated across `CTFontDescriptorCreateCopyWithAttributes`), and `CTFontCreateWithFontDescriptor*` realizes it via `CTFontCreateWithGraphicsFont`.

### 7. OS X 10.9 Seatbelt Sandbox Profile Incompatibilities (`sysctl-name`, `iokit-registry-entry-class`, `iokit-get-properties`)
- **Symptom (Phase A — Helper crashes):**
  ```
  Google Chrome Helper: SeatbeltExecServer: Failed to initialize sandbox: -1 line 146: unbound variable: sysctl-name
  ```
- **Symptom (Phase B — Blank white page after `sysctl-name` was shimmed):**
  ```
  IOSurface couldn't open service: IOSurfaceRoot
  ERROR:gpu_memory_buffer_impl_io_surface.cc(78): Failed to open IOSurface via mach port returned to client.
  ```
- **Why it happened:**
  - Chrome's helper processes (Renderer, GPU, Network, Storage, Utility) compile macOS 10.10+ Seatbelt Scheme profiles via `sandbox_init_with_parameters`.
  - OS X 10.9's `libsandbox.1.dylib` does not define 10.10+ Seatbelt Scheme predicates/operations:
    - `sysctl-name`, `sysctl-name-prefix`, `sysctl-name-regex` (10.9's `sysctl-read` had no name filter).
    - `iokit-registry-entry-class` (in 10.9, `iokit-open` used `iokit-user-client-class` instead).
    - `iokit-get-properties`, `file-map-executable`, `file-test-existence`, `nvram-get`, `dynamic-code-generation`.
  - Additionally, Chrome's Renderer sandbox profile allows `(allow iokit-open (iokit-registry-entry-class "IOSurfaceRootUserClient"))`. If `iokit-registry-entry-class` is stripped as a no-op instead of aliased to `iokit-user-client-class`, the Renderer is blocked from opening `IOSurfaceRoot`, causing every GPU-composited tile to fail and leaving the web content area solid white.
  - Helper processes also need read access to `/usr/local/lib/osx-on-osx10.9` so `dlopen` can load OSXFillins shims inside the sandbox.
- **Fix:** Interposed `sandbox_init_with_parameters` and `sandbox_init` in `Sources/OSXFillins/ATOSXFillinsUmbrella.m` to inject an OS X 10.10-on-10.9 Seatbelt Scheme compatibility preamble right after `(version 1)` (defining `sysctl-name*`, aliasing `iokit-registry-entry-class` to `iokit-user-client-class`, mapping `file-map-executable` -> `file-read-data`, `file-test-existence` -> `file-read-metadata`, and safely skipping unsupported no-op operations while keeping all real `allow`/`deny` rules enforced by XNU) plus `(allow file-read* (subpath "/usr/local/lib/osx-on-osx10.9"))`.

---

## Part 2: Remaining Graphical Glitches in Chrome on OS X 10.9 (Root Cause Analysis)

Visual inspection of Chrome running on OS X 10.9.5 (`chrome_verified.png`) and inspection of Chrome's Objective-C window classes (`BrowserNativeWidgetWindow`, `BrowserWindowFrame`, `NativeWidgetMacNSWindow`, `NativeWidgetMacFramelessNSWindowFrame`) against OS X 10.9 `AppKit` (`NSThemeFrame`) identified the exact cause of every remaining graphical glitch:

### 1. Extra 22px Gray Titlebar Above the Tab Strip (+ Legacy 10.9 Fullscreen Arrows)
- **What you see:** A solid ~22px Mavericks brushed-gray titlebar sits above Chrome's tab strip, with Mavericks' 10.9 top-right double-arrow fullscreen button visible on the right.
- **Why it happens:**
  - Chrome 87 creates `BrowserNativeWidgetWindow` with the OS X 10.10+ style bit `NSFullSizeContentViewWindowMask` (`1 << 15`), `titleVisibility = NSWindowTitleHidden`, and `titlebarAppearsTransparent = YES`.
  - On OS X 10.10+, `NSThemeFrame` responds to `NSFullSizeContentViewWindowMask` by extending `contentView` all the way to the top edge (`NSMaxY(frame)`), suppresses drawing the opaque titlebar background when `titlebarAppearsTransparent == YES`, and moves fullscreen into the green traffic light.
  - On OS X 10.9 Mavericks:
    - `NSThemeFrame` does not recognize bit `1 << 15`, so `contentRectForFrameRect:styleMask:` still reserves a standard 22px titlebar at the top and pushes `contentView` (containing Chrome's tab strip) **below** it.
    - OSXFillins's `ATNSViewControllerCompatibility.m` currently stores `titlebarAppearsTransparent` and `titleVisibility` in associated objects without swizzling 10.9 `NSThemeFrame` geometry or titlebar drawing.
    - `-[BrowserNativeWidgetWindow _usesCustomDrawing]` returns `NO`, so 10.9 `NSThemeFrame` paints the standard Mavericks gray titlebar and places the 10.9 fullscreen button in the top-right corner.

### 2. Missing Traffic Light Buttons (Close / Minimize / Zoom) & Empty Left Margin in the Tab Strip
- **What you see:** The red/yellow/green window control buttons are completely absent from both the 22px Mavericks titlebar and Chrome's tab strip (even though Chrome's tab strip still reserves ~70px of blank space on the left of the first tab for them). Meanwhile, the top-right 10.9 fullscreen button *is* visible.
- **Why it happens (verified via disassembly of `BrowserWindowFrame` and 10.9 `NSThemeFrame`):**
  - Chrome's `BrowserWindowFrame` (a subclass of `NSThemeFrame`) overrides `-[BrowserWindowFrame _titlebarHeight]` to return the Chromium tab strip height (~37–40pt) and overrides `_shouldCenterTrafficLights` to return `YES` (a 10.10+ private selector).
  - In OS X 10.9 `AppKit`, `-[NSThemeFrame _closeButtonOrigin]` computes the traffic lights' `y` coordinate relative to the **bottom** of `[self titlebarRect]` (`NSMinY(titlebarRect) + offset` = `frameHeight - _titlebarHeight + ~3pt` ≈ `frameHeight - 37pt`).
  - Meanwhile, `-[NSThemeFrame _fullScreenButtonOrigin]` anchors to the **top** of `titlebarRect` (`NSMaxY(titlebarRect) - buttonHeight`), keeping it inside the visible top 22px bar.
  - Because 10.9 lacks `NSFullSizeContentViewWindowMask` and `NSTitlebarContainerView`, `contentView` (`BridgedContentView`, backed by an opaque `CALayerHost` / `IOSurface`) covers `y = 0 .. frameHeight - 22pt` and is composited **above** the non-layer-backed `NSThemeFrame` window buttons.
  - Result: the three traffic lights are actually positioned at `y ≈ frameHeight - 37pt .. frameHeight - 23pt`, **completely hidden behind Chrome's opaque tab strip `contentView`**!

### 3. Missing Drop Shadow (and Square Unclipped Edges) on the "Restore pages?" Bubble and Other Popups
- **What you see:** The "Restore pages?" popup dialog has zero drop shadow and sharp 90° edges, blending directly into the white New Tab page behind it with no border or visual separation.
- **Why it happens:**
  - Chromium Views bubbles (`Restore pages?`, permission prompts, omnibox/profile popups, etc.) use `NativeWidgetMacFramelessNSWindow` / `NativeWidgetMacFramelessNSWindowFrame` (where `_titlebarHeight` returns `0.0`), configured with `opaque = NO`, `backgroundColor = [NSColor clearColor]`, and `hasShadow = YES`.
  - All visible pixels of the bubble are rendered by Chromium's GPU compositor into a remote CoreAnimation **`CALayerHost` / `CAContext` / `IOSurface`** tree attached to the window's layer-hosting `BridgedContentView`—**nothing is drawn into the `NSWindow`'s Quartz `CGContext` backing store via `drawRect:`**.
  - On OS X 10.9 Mavericks, WindowServer computes drop shadows for non-opaque (`opaque == NO`) windows strictly from the **AppKit/Quartz window backing store alpha channel**, *not* from CoreAnimation `CALayerHost` / `IOSurface` layers (layer-derived window shadow masks were added in OS X 10.10 Yosemite).
  - Because the Quartz backing store of the bubble window is 100% transparent (`alpha = 0`), WindowServer sees an empty shape and renders **no drop shadow**.

### 4. Vibrancy / Behind-Window Blur Fallback (`NSVisualEffectView`)
- **What you see:** Translucent surfaces or menus that use `NSVisualEffectView` appear flat/tinted rather than having live blurred desktop/window backdrop vibrancy.
- **Why it happens:** OS X 10.9 WindowServer does not have the `CGSWindowBackdrop` private compositor API introduced in OS X 10.10 Yosemite; `Sources/OSXFillinsAppKit/ATNSVisualEffectView.m` intentionally provides a translucent tint fallback.

### 5. Additional Minor Visual / Chrome Details
- **Tab-strip window dragging alignment:** `-[BrowserWindowFrame _draggableFrame]` and `BridgedContentView._opaqueRectForWindowMoveWhenInTitlebar` assume the tab strip starts at the top of the window (`NSFullSizeContentViewWindowMask`), whereas 10.9 pushes `contentView` down by 22px (so the 22px Mavericks bar is draggable, while the tab strip's drag region is vertically offset).
- **Window corner masking:** On 10.10+, full-size layer-backed content views are clipped to the window's rounded corner mask by WindowServer/`NSThemeFrame`; on 10.9, `CALayerHost` surfaces are not automatically corner-clipped unless the root layer sets `cornerRadius` / `masksToBounds`.
- **OS deprecation infobar:** Chrome displays *"To get future Google Chrome updates, you'll need OS X 10.11 or later. This computer is using OS X 10.10."* because Chrome 87's minimum supported OS logic treats `< 10.11` as `10.10`.
- **GPU backend:** `Metal.framework` and `MetalKit.framework` are weak-linked and absent on 10.9, so Chrome cleanly uses its OpenGL + `IOSurface` compositor path.

---

---

## Part 3: Exact Implementation of the Graphical Glitch Fixes

All of the window-chrome, traffic-light, corner-clipping, and popup-shadow glitches above were fixed generically for OS X 10.10 apps on Mavericks in `Sources/OSXFillinsAppKit/ATNSWindowFullSizeAndShadowCompatibility.{h,m}` and `Sources/OSXFillinsAppKit/ATNSViewControllerCompatibility.m`.

### 1. Eliminating the Extra 22px Mavericks Titlebar & Legacy 10.9 Fullscreen Button
- **Geometry swizzles (`NSFullSizeContentViewWindowMask = 1UL << 15`):**
  - Swizzled `+[NSWindow contentRectForFrameRect:styleMask:]`, `+[NSWindow frameRectForContentRect:styleMask:]`, `-[NSWindow contentRectForFrameRect:]`, `-[NSWindow frameRectForContentRect:]`, and the matching `NSThemeFrame` class/instance methods (`contentRectForFrameRect:styleMask:`, `frameRectForContentRect:styleMask:`, `contentRect`, `_contentRectExcludingToolbar`, `_contentRectIncludingToolbarAtHome`) via dynamic `NSClassFromString(@"NSThemeFrame")` lookup.
  - When `styleMask & NSFullSizeContentViewWindowMask` is set, the content rect equals the full frame rect (`1200×650` instead of `1200×628`), so Chrome's `BridgedContentView` and tab strip extend flush to the top edge of the window—also fixing the 22px vertical offset of `-[BrowserWindowFrame _draggableFrame]`.
  - Updated `-[NSWindow contentLayoutRect]` in `ATNSViewControllerCompatibility.m` to subtract `-[NSThemeFrame _titlebarHeight]` from the top of `contentView.bounds` when `NSFullSizeContentViewWindowMask` is active (matching OS X 10.10's `contentLayoutRect` contract).
- **Titlebar drawing suppression:**
  - Swizzled `-[NSThemeFrame _drawTitleBar:]`, `-[NSThemeFrame _drawTitleBarBackgroundInClipRect:]`, `-[NSThemeFrame _drawTitleStringInClip:]`, and `-[NSThemeFrame _needsTitlebarSeparator]`.
  - When `window.titlebarAppearsTransparent == YES` (or full-size + `NSWindowTitleHidden`), 10.9 `NSThemeFrame` skips painting the opaque gray Mavericks titlebar, title string, and bottom hairline separator.
  - Updated `setTitlebarAppearsTransparent:` and `setTitleVisibility:` to trigger `ATUpdateFullSizeContentAndTitlebarChrome` so dynamic changes take effect immediately.
- **Legacy fullscreen button hiding:**
  - In `ATLayoutFullSizeTitlebarButtons`, `[window standardWindowButton:NSWindowFullScreenButton]` is hidden (`setHidden:YES`) on windows with `NSFullSizeContentViewWindowMask`, removing the floating 10.9 top-right double-arrow icon.

### 2. Restoring, Vertically Centering & Layering the Traffic Light Buttons
- **Origin & rollover tracking (`_closeButtonOrigin`):**
  - Disassembly of OS X 10.9's `-[NSThemeFrame _zoomButtonOrigin]` confirmed that `NSThemeFrame` derives `_collapseButtonOrigin`, `_zoomButtonOrigin`, and the hover rollover tracking rect (`_leftGroupRect`) from `-[NSThemeFrame _closeButtonOrigin]`.
  - Swizzling `-[NSThemeFrame _closeButtonOrigin]` for `NSFullSizeContentViewWindowMask` windows checks `-[NSThemeFrame _shouldCenterTrafficLights]` (or `_titlebarHeight > 26.0`) and returns `x = (titlebarH > 28.0 ? 12.0 : 7.0)` and `y = floor(boundsHeight - titlebarH / 2 - btnHeight / 2)`, vertically centering all three traffic lights inside Chrome's ~38–40pt tab strip and aligning them cleanly inside its 70px left margin.
  - Whenever buttons are repositioned in `ATLayoutFullSizeTitlebarButtons`, `-[NSThemeFrame _updateMouseTracking]` is invoked so Mavericks' rollover tracking area tracks the centered buttons.
  - Because OS X 10.9 `_NSThemeCloseWidget`/`_NSThemeWidget` buttons are not originally layer-backed, swizzles on `-[NSThemeFrame _updateButtonState]`, `-[NSThemeFrame _setMouseEnteredGroup:entered:]`, and `NSWindow`'s key/main transitions (`becomeKeyWindow`, `resignKeyWindow`, `becomeMainWindow`, `resignMainWindow`) explicitly call `[btn setNeedsDisplay:YES]` on layer-backed traffic lights so active (red/yellow/green), inactive (gray), and hover rollover (`×`/`-`/`+`) states always repaint immediately.
- **Floating above layer-backed `BridgedContentView` (`CALayerHost`):**
  - Swizzled `-[NSWindow setContentView:]`, `-[NSWindow orderWindow:relativeTo:]`, `-[NSWindow setFrame:display:]`, `-[NSThemeFrame _tileTitlebarAndRedisplay:]`, `-[NSThemeFrame _updateButtons]`, and `-[NSThemeFrame setFrameSize:]` to call `ATLayoutFullSizeTitlebarButtons`.
  - Each of `closeButton`, `miniaturizeButton`, and `zoomButton` receives `wantsLayer = YES` and `layer.zPosition = 100.0` when `contentView.wantsLayer == YES`, ensuring CoreAnimation composites them *above* `BridgedContentView`'s `CALayerHost` / `IOSurface`.
  - **10.9 AppKit pitfall avoided:** Calling `[themeFrame addSubview:btn positioned:NSWindowAbove relativeTo:contentView]` on a button that is already a subview of `themeFrame` triggers an `NSRangeException` (`insertObject:atIndex: index beyond bounds`) on OS X 10.9 because 10.9 computes the target index before removing the view. Instead, `ATLayoutFullSizeTitlebarButtons` reorders subviews safely in-place via `[themeFrame sortSubviewsUsingFunction:ATSortTrafficLightsAboveContent context:&ctx]`, keeping the three buttons last in `themeFrame.subviews` so both visual z-order and reverse-order AppKit `hitTest:` reach them first.

### 3. Exact Window Corner Clipping
- When `NSFullSizeContentViewWindowMask` is active and the window is not fullscreen (`(styleMask & NSFullScreenWindowMask) == 0`), `ATLayoutFullSizeTitlebarButtons` queries `-[NSThemeFrame roundedCornerRadius]` (falling back to `4.0`pt) and sets `contentView.layer.cornerRadius` + `masksToBounds = YES` (resetting to `0.0` in fullscreen). This prevents `BridgedContentView`'s `CALayerHost` from bleeding square corners outside the rounded Mavericks window frame.

### 4. Native WindowServer Drop Shadows on Layer-Backed Frameless / Bubble Windows
- Created `ATLayerWindowShadowBackingView` (a non-layer-backed `NSView` subclass with `isOpaque == NO` and `hitTest:` returning `nil` so it never intercepts events).
- Swizzled `-[NSWindow setContentView:]`, `-[NSWindow orderWindow:relativeTo:]`, `-[NSWindow setHasShadow:]`, `-[NSWindow setOpaque:]`, and `-[NSWindow setFrame:display:]` to evaluate `ATWindowNeedsLayerShadowBacking(window)`:
  - Matches non-opaque (`!isOpaque`), shadowed (`hasShadow == YES`), layer-backed (`contentView.wantsLayer == YES`) borderless/frameless windows whose `backgroundColor` has alpha `< 0.05` (such as Chrome's `Restore pages?` bubble and other `NativeWidgetMacNSWindowBorderlessFrame` / `NativeWidgetMacFramelessNSWindow` popups).
  - Inserts `ATLayerWindowShadowBackingView` at the bottom of `frameView` (`NSWindowBelow relativeTo:contentView`, `wantsLayer = NO`) and calls `[window invalidateShadow]`.
  - In `drawRect:`, `ATLayerWindowShadowBackingView` paints a rounded rectangle (`NSInsetRect(bounds, 1.5, 1.5)`, `radius = min(7.0, minDim * 0.25)`) at `alpha = 0.98` into the Quartz backing store behind `BridgedContentView`'s `CALayerHost`. The 1.5pt inset prevents any backing fringe around antialiased dark or light popup corners while giving Mavericks WindowServer a full-opacity rounded silhouette to cast a native OS X drop shadow.

### 5. Verified Visual Results & Remaining OS-Level Limits
- **Verified via `CGWindowListCreateImage` captures:**
  - Main Chrome browser window (`1228×680` with shadow): extra 22px gray bar gone, legacy 10.9 fullscreen button gone, tab strip flush with rounded top corners, all three traffic lights visible and vertically centered in the tab strip.
  - "Restore pages?" bubble (`348×252` for a `320×224` window): crisp +28px native Mavericks WindowServer rounded drop shadow with zero corner fringe.
- **Inherent OS X 10.9 limits (unchanged by design):**
  - Live `NSVisualEffectView` behind-window blur remains a translucent tint fallback (Mavericks lacks `CGSWindowBackdrop`).
  - Chrome's *"This computer is using OS X 10.10"* update banner reflects Chrome 87's own `< 10.11` clamping.

---

**Mission summary:** Documents every linker, runtime, CoreText, and Seatbelt root cause that prevented Google Chrome 87 from running on OS X 10.9.5, records the verified OSXFillins fixes, and details the exact `NSWindow`/`NSThemeFrame` and WindowServer backing-store implementations that resolved Chrome's titlebar, traffic-light, corner-clipping, and popup-shadow graphical glitches.
