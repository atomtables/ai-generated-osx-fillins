# OS X 10.9 → 10.10 Canonical SDK Diff Summary

This inventory was produced by cloning both `MacOSX10.9.sdk` and
`MacOSX10.10.sdk` (from `alexey-lysiuk/macos-sdk`), canonicalizing symlink
aliases (`Versions/Current`), separating public headers from private headers,
and diffing **both** canonical header files and exported Mach-O stub symbols
using `llvm-nm -g --defined-only`.

## High-Level Totals

| Category | OS X 10.9 | OS X 10.10 | Delta |
| --- | ---: | ---: | --- |
| Canonical `usr/include` headers | 2,053 | 2,049 | +79 added, 336 modified, 83 removed |
| Canonical framework public headers | 3,075 | 3,303 | 98 changed frameworks |
| Mach-O stub libraries (`usr/lib` + Frameworks) | 281 | 305 | 177 libraries with exported symbol diffs |

## Top Changed Frameworks (Public Headers & Exported Symbols)

| Framework / Library | +Headers | Mod Headers | +Symbols | -Symbols | Notes |
| --- | ---: | ---: | ---: | ---: | --- |
| `AppKit` | 19 | 202 | 505 | 1,251 | `NSVisualEffectView`, `NSGestureRecognizer`, `NSStoryboard`, `NSSplitViewController`, `NSTabViewController`, `NSViewController`; removals are `UIFoundation` split |
| `AVFoundation` | 33 | 40 | 799 | 135 | `AVMetadataIdentifiers`, `AVAssetReaderOutput`, `AVAudioEngine` |
| `Foundation` | 11 | 143 | 837 | 195 | `NSURLQueryItem`, formatters, `NSBackgroundActivityScheduler`, `NSFileAccessIntent`, `NSUserActivity`, `NSURL*` re-exports to `CFNetwork` |
| `CFNetwork` | 0 | 11 | 1,404 | 100 | Absorbed `NSURL*`/`NSHTTP*`/`NSNetService*`/`NSURLSession*` from Foundation |
| `CoreFoundation` | 0 | 46 | 202 | 31 | `CFBundleCopyLocalizedStringForLocalization`, Islamic calendars, `kCFURL*` keys |
| `CoreServices__LaunchServices` | 0 | 6 | 148 | 24 | 7 new public `LS*`/`UTType*` functions, 56 new `kUTType*` constants |
| `CoreText` | 1 | 14 | 133 | 0 | `CTRubyAnnotation`, font weight/width/text-style constants |
| `CoreGraphics` | 0 | 7 | 129 | 103 | No new public APIs; WindowServer `CGSWindowBackdrop*` and Force Touch SPIs |
| `QuartzCore` / `CoreImage` | 0 | 43 | 86 | 9 | `CIQRCodeFeature`, `CIRectangleFeature`, noise-reduction keys, backdrop SPIs |
| `ImageIO` | 0 | 5 | 39 | 0 | 9 public `kCGImage*` constants (APNG, max pixel size, embed thumbnail, GPS) |
| `CoreData` | 2 | 27 | 28 | 0 | `NSBatchUpdateRequest`, `NSAsynchronousFetchRequest`, `NSPersistentStoreResult` |
| `Security` | 1 | 73 | 87 | 3 | `SecAccessControl`, `kSecAttrAccessControl`, `kSecUse*` constants |
| `CoreLocation` | 2 | 10 | 51 | 1 | `CLCircularRegion`, `CLRegionState`, `notifyOnEntry`/`Exit` |
| `CoreWLAN` | 1 | 9 | 87 | 5 | `CWWiFiClient`, `CWEventType`, `CWEventDelegate` |
| `SpriteKit` | 9 | 21 | 57 | 2 | `SKShapeNode` factories, `SKNode` subscript |
| `SceneKit` | 11 | 24 | 148 | 43 | `SCNAction`, `SCNActionable`, `SCNMatrix4*` math |
| `CoreBluetooth` | 15 | 0 | 158 | 0 | Relocated from `IOBluetooth/Frameworks/CoreBluetooth.framework` |
| `LocalAuthentication` | 4 | 0 | 7 | 0 | New framework (`LAContext`, `LAErrorDomain`) |
| `NotificationCenter` | 5 | 0 | 133 | 0 | New Today Widget extension framework |
| `libdispatch` | 1 | 3 | 32 | 0 | `dispatch_block_*`, queue QoS, `os_retain`/`os_release` |
| `libsystem_pthread` | 4 | 0 | 28 | 7 | `qos_class_*`, `pthread_*_qos_class*_np`, `posix_spawnattr_*_qos_class_np` |
| `libsystem_kernel` | 0 | 5 | 95 | 3 | Public POSIX `*at`, `getattrlistat`, `getattrlistbulk`, plus XNU 456–489 syscalls |
| `libsystem_c` | 1 | 3 | 27 | 8 | `fdopendir`, `kOSThermalNotificationPressureLevelName` |
| `libsystem_coreservices` | 0 | 0 | 11 | 0 | New split-out library re-exporting `NSSystemDirectories` from `libsystem_c` |
| `libsystem_platform` | 0 | 1 | 28 | 0 | Exported `OSAtomic{Increment,Decrement}{32,64}{,Barrier}` |
| `libsystem_trace` | 2 | 0 | 48 | 0 | New library for `os_activity_*` and `os_trace_*` |
| `libcommonCrypto` | 2 | 1 | 11 | 0 | `CCRandomGenerateBytes`, `kCCOverflow`, `kCCRNGFailure` |
| `libcopyfile` | 1 | 1 | 5 | 3 | `<xattr_flags.h>` (`xattr_*`) |
| `libobjc.A` | 0 | 5 | 5 | 2 | `object_isClass`, `objc_readClassPair`, isa debug masks |
| `libc++.1` | 0 | 0 | 28 | 111 | `std::__1::__time_get_c_storage<{char,wchar_t}>` statics and guards |
| `libextension` | 0 | 0 | 39 | 0 | New library hosting `NSExtension*` and `NSItemProvider` |
| `libmacho` | 0 | 2 | 11 | 0 | `getsectbynamefromheaderwithswap_64`, 10 `swap_*_command` functions |
| `libsystem_m` | 10 | 1 | 20 | 0 | SIMD `__sin_*`, `__cos_*`, `__invert_*`, `matrix_identity_*` |
| `libsystem_asl` | 0 | 1 | 89 | 4 | `asl_log_message`, `asl_retain`/`release`, `asl_fetch_key_val_op` |
| `libsystem_notify` | 0 | 1 | 1 | 0 | `notify_is_valid_token` |

**Mission summary:** This document captures the authoritative, deduplicated
header and Mach-O symbol deltas between OS X 10.9 and OS X 10.10 so every
compatibility library targets real missing symbols rather than header noise.
