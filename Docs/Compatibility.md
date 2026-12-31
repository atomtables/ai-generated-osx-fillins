# OSXFillins Compatibility Catalog

OSXFillins is a KernelEx-style modular compatibility library suite allowing
OS X 10.10 Yosemite applications (including Swift 1.x/2.x apps) to run on
OS X 10.9 Mavericks using real 10.9 primitives and two-level namespace proxy
shims.

## Documentation Index

- **[SDK Diff Inventory](SDKDiff.md)** — Exact deduplicated header & Mach-O
  symbol diff between `MacOSX10.9.sdk` and `MacOSX10.10.sdk`.
- **[PrivateFrameworks Diff & Handoff Guide](PrivateFrameworksDiff.md)** — Complete
  OS X 10.9 → 10.10 `PrivateFrameworks` Mach-O stub diff (288 → 360 frameworks,
  332 → 447 stubs), [`AddedFrameworks.md`](PrivateFrameworks/AddedFrameworks.md),
  [`ModifiedFrameworks.md`](PrivateFrameworks/ModifiedFrameworks.md),
  [`PlugInKit.md`](PrivateFrameworks/PlugInKit.md), and Final Cut Pro Trial 10.2.3
  blocker analysis + AI handoff playbook.
- **[Architecture & Tools](Architecture.md)** — Modular dylib layout,
  `Tools/build-shims.sh` two-level namespace proxy shims, `osxfillins-run`
  launcher, and Xcode 5 / Linux cross-compilation workflows.
- **[Swift 10.10 Support](SwiftSupport.md)** — `libobjc.A`
  `objc_readClassPair`, QoS/dispatch, `libc++.1` `__time_get_c_storage`,
  `___isOSVersionAtLeast`, `LC_VERSION_MIN_MACOSX`, `@rpath/libswift*.dylib`,
  and `OSXFILLINS_SPOOF_OS`.
- **[C, POSIX, Darwin & Core System Namespaces](CFunctions.md)** — Complete
  reference covering `qos`, `dispatch_block`, POSIX `*at`, `fdopendir`,
  `getattrlist*`, `CommonRandom`, `xattr_flags`, `notify`, `OSAtomic`,
  `os_activity`/`os_trace`, `mach-o`, `simd`, `asl`, `objc`, `CoreFoundation`,
  `LaunchServices`/`UTType`, `CoreText`, `CoreGraphics`, `ImageIO`, and
  `Security`.
- **[Foundation Classes](Foundation/ExpandedClasses.md)** — Complete reference
  covering all fixed and newly implemented 10.10 Foundation classes & categories
  (plus per-API legacy pages in [`Foundation/`](Foundation/)).
- **[AppKit Classes](AppKit/Classes.md)** — Complete reference covering all
  10.10 AppKit classes, categories, and honest WindowServer/Force Touch limits.
- **[Secondary Frameworks](Frameworks/SecondaryFrameworks.md)** — `CoreData`,
  `AVFoundation`, `CoreLocation`, `CoreWLAN`, `SpriteKit`, `SceneKit`,
  `CoreBluetooth` (re-export shim), `LocalAuthentication`,
  `NotificationCenter`, and `CoreImage`.
- **[Unsupported Frameworks](Frameworks/UnsupportedFrameworks.md)** — Honest
  inventory of kernel/daemon/hardware-only 10.10 subsystems.
- **[Google Chrome 87 on Mavericks Case Study](ChromeOnMavericks.md)** — Root
  causes and fixes for all linker, CoreText, AppKit, and Seatbelt bugs hit by
  Chrome 87 on OS X 10.9.5, plus a technical breakdown of remaining UI/window
  graphical glitches.
- **[Final Cut Pro Trial 10.2.3 on Mavericks](FinalCutProOnMavericks.md)** —
  Living case study and AI handoff log covering LaunchServices cache refresh,
  `PlugInKit`, bundled `CoreMedia` collision exclusion, and the 7-framework /
  27-symbol shim batch (`CoreVideo`, `Accelerate`/`vImage`, `AudioToolbox`,
  `CFNetwork`, `CoreGraphics`, `iLifeMediaBrowser`, `MediaLibrary`).

## Verification Status

- All **14 Mach-O dynamic libraries**, **23 two-level namespace proxy shims**
  (non-self-recursive `@loader_path` re-exports via `Tools/patch_shim_paths.py`),
  and `osxfillins-run` (both Mach-O `x86_64` and native Linux) compile and link
  cleanly against real `MacOSX10.9.sdk` using `clang` 19 and `ld64.lld-19`.
- `Tools/verify_exports.py` passes all symbol, non-recursion, and
  `LC_REEXPORT_DYLIB` checks.
- Black-box OS X 10.10-only applications in
  [`Tests/RealWorldApps/`](../Tests/RealWorldApps/) (zero `OSXFillins` headers)
  compile strictly against `MacOSX10.10.sdk`, and
  `Tools/verify_dyld_resolution.py` verifies every missing 10.10 symbol resolves
  through the two-level namespace proxy shim graph with zero unresolved symbols.
- Native Linux C unit tests (`Tests/NativeTests/`) pass 100%.
- All 15 Xcode 5 `XCTest` files (`Tests/OSXFillinsTests/`) compile-verify
  against `MacOSX10.9.sdk` with zero errors and zero warnings.
- `Tools/validate_pbxproj.py` confirms `OSXFillins.xcodeproj/project.pbxproj`
  and `OSXFillins.xcscheme` are valid and Xcode 5 compatible (16 targets, 160
  file refs, 122 build refs, 3 scheme refs).

**Mission summary:** This catalog unifies every implemented, partial, and
unsupported OS X 10.10 API into a verified, honest compatibility reference for
Mavericks.
