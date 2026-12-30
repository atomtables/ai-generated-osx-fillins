# Real-World OS X 10.10 Test Applications

Unlike the unit tests in [`Tests/OSXFillinsTests/`](../OSXFillinsTests/) and
[`Tests/NativeTests/`](../NativeTests/), **none** of the applications in this
directory import any header from `Sources/` or reference any `AT*` or
`OSXFillins` symbol. They are compiled strictly against Apple's real
`MacOSX10.10.sdk` with `-mmacosx-version-min=10.10`, making them
indistinguishable from third-party OS X Yosemite applications.

## Applications

| App | Language / Type | 10.10 APIs Exercised |
|---|---|---|
| [`YosemiteCLI/`](YosemiteCLI/main.c) | C CLI | POSIX `*at`, `fdopendir`, QoS (`pthread_set_qos_class_self_np`, `qos_class_self`, overrides), cancellable `dispatch_block_*`, `CCRandomGenerateBytes`, `xattr_flags`, `os_activity`, `simd/simd.h`, `UTType*`, `kUTTypeJSON`, `kUTTypePropertyList`, `LSCopyDefaultApplicationURLForURL`, `CTRubyAnnotation*`, ImageIO constants, `SecAccessControlCreateWithFlags` |
| [`YosemiteFoundationCLI/`](YosemiteFoundationCLI/main.m) | Objective-C CLI | `NSProcessInfo.operatingSystemVersion`, `NSString` search methods, `NSURLComponents`/`NSURLQueryItem`, `NSLength`/`Mass`/`EnergyFormatter`, `NSDateComponentsFormatter`, `NSDateIntervalFormatter`, `NSOperationQueue.qualityOfService`/`underlyingQueue`, `NSFileCoordinator`+`NSFileAccessIntent`, `NSBackgroundActivityScheduler`, `NSUserActivity`, `NSExtensionItem`/`NSItemProvider`, CoreData `NSBatchUpdateRequest`, `LAContext`, `object_isClass` |
| [`YosemiteNotesApp/`](YosemiteNotesApp/main.m) | Cocoa GUI `.app` | Full native menu bar & `NSStatusItem.button` menu, `NSFullSizeContentViewWindowMask`, transparent titlebar, `NSTitlebarAccessoryViewController`, `NSSplitViewController`/`Item`, 5-tab `NSTabViewController` (Notes editor with `NSPathControlItem`/`NSDateIntervalFormatter`/popover/sheet, interactive Framework Lab testing Foundation/System/QoS/`dispatch_block_*`, NotificationCenter `NCWidget*`, dynamic WebKit `WKWebView`/legacy `WebView` probe, `LAContext`, CoreData batch update & async fetch, AVFoundation, CoreLocation, CoreWLAN, CoreBluetooth shim, CoreImage, CoreServices/CoreText/Security, live SceneKit 3D `SCNView` + `SCNAction`, live SpriteKit 2D `SKView` + `SKShapeNode`, and AppKit & Gestures lab with 5 gesture recognizers, `NSVisualEffectView` materials, weighted `NSFontDescriptor`, `NSAccessibilityElement`, sheet/popover/modal presentations) (`--self-test` mode supported) |
| [`YosemiteCppTool/`](YosemiteCppTool/main.cpp) | C++11 (`libc++`) CLI | `std::time_get<char>`, `std::time_get<wchar_t>`, `std::get_time`, `std::put_time`, `std::thread`, `<chrono>` (plus `libcpp_abi_probe.c` for Linux Mach-O verification of the 28 `libc++.1.dylib` `__time_get_c_storage` symbols) |
| [`YosemiteSwiftCLI/`](YosemiteSwiftCLI/main.swift) | Swift 1.2/2.0 CLI | `NSProcessInfo`, `NSURLComponents`/`NSURLQueryItem`, `NSLengthFormatter`, `NSDateComponentsFormatter`, `NSOperationQueue` QoS, GCD QoS queues, `NSBatchUpdateRequest`, `LAContext` |
| [`YosemiteSwiftApp/`](YosemiteSwiftApp/AppDelegate.swift) | Swift 1.2/2.0 Cocoa `.app` | `NSVisualEffectView`, `NSSplitViewController`, `NSTitlebarAccessoryViewController`, `NSClickGestureRecognizer`, `NSLayoutConstraint.activateConstraints`, `NSColor.labelColor()`, weighted system fonts (`--self-test` mode supported; plus `swift_runtime_probe.m` for Linux Mach-O verification of `__TEXT,__swift2_types`, `LC_RPATH`, `libobjc`, `libc++`, `libSystem`, and framework bindings) |

## Verification Modes

### 1. Linux Cross-Compile & Two-Level Namespace Dyld Verification (Automated)
`Tools/build-linux.sh` cross-compiles `YosemiteCLI`, `YosemiteFoundationCLI`,
`YosemiteNotes.app`, `YosemiteCppProbe`, and `YosemiteSwiftRuntimeProbe` strictly
against `MacOSX10.10.sdk` (`-mmacosx-version-min=10.10`) into `build/realworld/`
and runs [`Tools/verify_dyld_resolution.py`](../../Tools/verify_dyld_resolution.py)
to prove:
- Each binary targets `LC_VERSION_MIN_MACOSX = 10.10.0`.
- `osxfillins-run --inspect` and `--patch-min-os` work cleanly on every binary/bundle.
- Every bound symbol missing from OS X 10.9 (`MacOSX10.9.sdk`) resolves through
  the two-level namespace proxy shim graph in `shims/` and `build/lib/`.
- Zero proxy shims self-recurse back to their own system install name.

### 2. Real OS X 10.10 Baseline & OS X 10.9 Execution
On macOS 10.10+ (Xcode 6/7):
```bash
bash Tests/RealWorldApps/build-macos-10.10.sh
bash Tests/RealWorldApps/run-realworld-tests.sh --direct build/realworld-macos
```
Copy `build/realworld-macos/`, `build/lib/`, `shims/`, and `osxfillins-run` to an
OS X 10.9 Mavericks machine:
```bash
bash Tests/RealWorldApps/run-realworld-tests.sh --via-osxfillins ./osxfillins-run build/realworld-macos ./shims ./build/lib
```

**Mission summary:** Provides black-box, zero-coupling OS X 10.10 application
test coverage across C, Objective-C, Cocoa GUI, C++11 (`libc++`), and Swift
1.2/2.0 so compatibility is proven against real 10.10-compiled Mach-O binaries
rather than internal test hooks.
