# OSXFillins Architecture

OSXFillins uses a **KernelEx-style modular compatibility architecture** built
specifically for **OS X 10.9 Mavericks** and compatible with **Xcode 5**
(`objectVersion = 46`, `SDKROOT = macosx10.9`, `MACOSX_DEPLOYMENT_TARGET = 10.9`).

## Modular Dynamic Libraries

Each OS domain ships as its own Mach-O dynamic library (`@rpath/libOSXFillins*.dylib`),
plus an umbrella library (`libOSXFillins.dylib`) that re-exports the core stack:

| Target | Product | Purpose |
| --- | --- | --- |
| `OSXFillinsSystem` | `libOSXFillinsSystem.dylib` | Pure C/POSIX/Darwin layer (`-lSystem -lobjc` only): QoS, `dispatch_block_*`, POSIX `*at`, `fdopendir`, `CCRandomGenerateBytes`, `xattr_flags`, `notify_is_valid_token`, `OSAtomic*`, `os_activity`/`os_trace`, Mach-O swap/`getsect`, SIMD math, ASL, `object_isClass`, `objc_readClassPair`. |
| `OSXFillinsCoreFoundation` | `libOSXFillinsCoreFoundation.dylib` | `CFBundleCopyLocalizedStringForLocalization`, LaunchServices (`LS*` + 56 `kUTType*` constants), `CTRubyAnnotation`, CoreText/CoreGraphics/ImageIO constants, `SecAccessControl`. |
| `OSXFillinsFoundation` | `libOSXFillinsFoundation.dylib` | Foundation categories, constants, fixed unit formatters, `NSURLQueryItem`/`NSURLComponents`, `NSDateComponentsFormatter`, `NSDateIntervalFormatter`, `NSFileAccessIntent`, `NSBackgroundActivityScheduler`, `NSUserNotificationAction`, `NSUserActivity`, `NSExtensionItem`, `NSItemProvider`. |
| `OSXFillinsAppKit` | `libOSXFillinsAppKit.dylib` | `NSVisualEffectView`, `NSGestureRecognizer` family, `NSViewController` lifecycle/presentation, `NSSplitViewController`, `NSTabViewController`, `NSTitlebarAccessoryViewController`, `NSStoryboard`, `NSLayoutConstraint`, `NSControl`, `NSTextField`, `NSStatusBarButton`, `NSPathControlItem`, `NSAccessibilityElement`, `NSWorkspace`, `CIQRCodeFeature`/`CIRectangleFeature`. |
| `OSXFillinsCoreData` | `libOSXFillinsCoreData.dylib` | `NSPersistentStoreResult`, `NSBatchUpdateRequest`/`Result`, `NSAsynchronousFetchRequest`/`Result`, `NSManagedObjectContext`, `NSPersistentStoreCoordinator`. |
| `OSXFillinsAVFoundation` | `libOSXFillinsAVFoundation.dylib` | `AVMetadataItem` identifiers/mapping & constants, `AVAssetReaderOutput.supportsRandomAccess`. |
| `OSXFillinsCoreLocation` | `libOSXFillinsCoreLocation.dylib` | `CLCircularRegion`, `CLRegionState`, `CLRegion.notifyOnEntry`/`Exit`, `CLLocationManager` state/availability helpers. |
| `OSXFillinsCoreWLAN` | `libOSXFillinsCoreWLAN.dylib` | `CWWiFiClient`, `CWEventType`, `CWEventDelegate` backed by 10.9 `CWInterface`. |
| `OSXFillinsSpriteKit` | `libOSXFillinsSpriteKit.dylib` | `SKShapeNode` CGPath factories, `SKNode` keyed subscript. |
| `OSXFillinsSceneKit` | `libOSXFillinsSceneKit.dylib` | `SCNAction`, `SCNActionable`, recursive `SCNNode` enumeration, `SCNMatrix4*` math. |
| `OSXFillinsLocalAuth` | `libOSXFillinsLocalAuth.dylib` | Honest unavailable `LAContext` (`LAErrorTouchIDNotAvailable = -6`). |
| `OSXFillinsNotificationCenter` | `libOSXFillinsNotificationCenter.dylib` | Link-safe `NCWidgetController`, `NCWidgetListViewController`, `NCWidgetSearchViewController`. |
| `OSXFillinsSwiftSupport` | `libOSXFillinsSwiftSupport.dylib` | `___isOSVersionAtLeast`, `___isPlatformVersionAtLeast`, `ATSwiftSupport`, 28 `libc++.1.dylib` `__time_get_c_storage` symbols, `OSXFILLINS_SPOOF_OS` handling. |
| `OSXFillins` (umbrella) | `libOSXFillins.dylib` | Re-exports `System`, `CoreFoundation`, `Foundation`, `AppKit`, and `SwiftSupport` via `LC_REEXPORT_DYLIB`. |

**Mission summary:** Modular libraries isolate dependencies so processes only
load the compatibility surfaces they require and keep `libOSXFillinsSystem.dylib`
free of Foundation/AppKit initialization cycles.

## Two-Level Namespace Re-Export Shims (`Tools/build-shims.sh`)

OS X Mach-O binaries use **two-level namespace** binding by default: each
undefined symbol records the exact library or framework expected to export it.
Injecting a single flat dylib via `DYLD_INSERT_LIBRARIES` alone does **not**
satisfy C functions or new Objective-C classes unless `DYLD_FORCE_FLAT_NAMESPACE=1`
is used (which breaks apps with duplicate symbols).

`Tools/build-shims.sh` builds lightweight proxy shims in `shims/` that use
`LC_REEXPORT_DYLIB` (`-reexport_library`) to combine the **real 10.9 system
library** with the corresponding **OSXFillins compatibility dylib** while
preserving the original `LC_ID_DYLIB` install name and 10.10-compatible
`compatibility_version`/`current_version`.

To avoid `DYLD_FRAMEWORK_PATH` / `DYLD_LIBRARY_PATH` self-recursion traps, every
shim points its re-export to a **non-colliding symlink** under `shims/orig/`
(for example `orig/real_fw_Foundation.dylib`).

Two relocated OS X 10.10 libraries are solved purely with re-export shims:

- **`CoreBluetooth.framework`** → re-exports 10.9's
  `/System/Library/Frameworks/IOBluetooth.framework/Versions/A/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth`.
- **`libsystem_coreservices.dylib`** → re-exports 10.9's
  `/usr/lib/system/libsystem_c.dylib` (where `NSStartSearchPathEnumeration` and
  `NSGetNextSearchPathEnumeration` live on Mavericks).

**Mission summary:** Two-level namespace re-export shims let unmodified 10.10
apps resolve missing C functions, constants, relocated libraries, and new
Objective-C classes cleanly on OS X 10.9 without forcing flat namespace.

## `osxfillins-run` Launcher (`Tools/osxfillins-run/`)

`osxfillins-run` is a portable C99/POSIX command-line inspector, optional binary
patcher, and launcher (compiles and runs on both OS X 10.9 and Linux):

```sh
# Inspect a 10.10 .app bundle or Mach-O binary
./osxfillins-run --inspect /Applications/Example.app

# Preview computed DYLD_* environment variables without launching
./osxfillins-run --dry-run --shims-dir ./shims --lib-dir ./build/lib /Applications/Example.app

# Copy binary, lower LC_VERSION_MIN_MACOSX to 10.9.0, and launch with optional version spoof
./osxfillins-run --patch-min-os --spoof-os 10.10.0 /Applications/Example.app
```

Features:
- Resolves `.app` bundles via `Contents/Info.plist` (`CFBundleExecutable`).
- Parses 64-bit Mach-O (`MH_MAGIC_64`) and Universal/Fat binaries (`FAT_MAGIC`/`FAT_CIGAM`).
- Detects `LC_VERSION_MIN_MACOSX`, `LC_LOAD_DYLIB`, `LC_RPATH`, `__swift*` sections,
  `__RESTRICT,__restrict` (warns that `dyld` ignores `DYLD_*`), and undefined
  external symbols matching known 10.10-only APIs.
- Only sets `DYLD_FORCE_FLAT_NAMESPACE=1` when `--flat-namespace` is explicitly passed.
- Warns when `--patch-min-os` invalidates `LC_CODE_SIGNATURE`.

**Mission summary:** `osxfillins-run` provides a single KernelEx-style entry
point for diagnosing, preparing, and launching 10.10 apps on OS X 10.9.

## Building & Verifying

### On macOS with Xcode 5
Open `OSXFillins.xcodeproj` in Xcode 5 (targeted at `macosx10.9`, `MACOSX_DEPLOYMENT_TARGET = 10.9`)
and build the `OSXFillins` scheme or individual modular targets. Run `OSXFillinsTests`
with Product → Test (`Cmd+U`).

### On Linux (Cross-Compilation & Native Tests)
```sh
bash Tools/build-linux.sh
```
This compiles all 14 Mach-O dylibs, builds all 17 proxy shims, compiles both
native and Mach-O builds of `osxfillins-run`, runs all native C unit tests
(`Tests/NativeTests/`), syntax-checks every `XCTest` file against `MacOSX10.9.sdk`,
verifies exports with `Tools/verify_exports.py`, and validates `project.pbxproj`
with `Tools/validate_pbxproj.py`.

**Mission summary:** Dual Xcode 5 and Linux cross-compilation pipelines ensure
every target stays buildable, linkable, and verified continuously.
