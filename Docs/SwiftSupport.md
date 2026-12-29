# Swift 10.10 Compatibility on OS X 10.9

## Why 10.10 Swift 1.x / 2.x Apps Fail on Mavericks

Swift predates ABI stability (introduced in Swift 5 / macOS 10.14.4). Every
Xcode 6 (Swift 1.0–1.2) and Xcode 7 (Swift 2.0–2.2) macOS app **bundles its own
Swift runtime and standard library** inside `App.app/Contents/Frameworks/libswift*.dylib`.
Therefore, `_swift_*` runtime symbols do **not** come from OS X 10.9 or 10.10.

Instead, 10.10 Swift apps fail to launch on OS X 10.9 for five concrete reasons:

1. **`LC_VERSION_MIN_MACOSX` floor**: LaunchServices and `dyld` refuse binaries
   stamped with min OS `>= 10.10.0`.
2. **Missing `libobjc.A.dylib` symbols**: `_objc_readClassPair` (used by Swift's
   `SwiftObject.mm` to register dynamic/generic classes) and `_object_isClass`.
3. **Missing `libSystem` / `libdispatch` / `pthread` QoS symbols**:
   `qos_class_self`, `qos_class_main`, `pthread_*_qos_class*_np`,
   `dispatch_block_*`, `dispatch_queue_attr_make_with_qos_class`,
   `dispatch_queue_get_qos_class`, `os_retain`, `os_release`.
4. **Missing `libc++.1.dylib` symbols**: 28 `std::__1::__time_get_c_storage<{char,wchar_t}>`
   guard variables and static C-locale strings added in 10.10.
5. **Missing Foundation/AppKit classes and version-check mismatches**:
   `NSURLQueryItem`, `NSDateComponentsFormatter`, `NSVisualEffectView`,
   `NSGestureRecognizer`, `NSStoryboard`, etc., plus the **10.9.5 quirk** where
   `NSProcessInfo` responds to `operatingSystemVersion` even though the running
   OS is Mavericks.

**Mission summary:** Running 10.10 Swift apps on 10.9 requires filling the
underlying `libobjc`, `libSystem`/`libdispatch`, `libc++`, Foundation, and
AppKit symbols plus handling Mach-O version metadata—not rewriting `_swift_*`.

## `libOSXFillinsSwiftSupport.dylib`

### `___isOSVersionAtLeast` and `___isPlatformVersionAtLeast`
Implemented in `Sources/OSXFillinsSwiftSupport/ATSwiftCompilerRT.c`. Consults
`OSXFILLINS_SPOOF_OS` when set, otherwise queries `sysctlbyname("kern.osrelease")`
(mapping Darwin `13.x` → `10.9.x`, `14.x` → `10.10.x`). Returns `1` iff the
effective OS version is at least the requested version on macOS (`platform == 1`).

**Mission summary:** Supplies compiler-rt availability check helpers compatible
with both real Mavericks detection and explicit opt-in version spoofing.

### `ATSwiftSupport`
Implemented in `Sources/OSXFillinsSwiftSupport/ATSwiftSupport.m`. Provides
`+compatibilityVersion`, `+isSpoofingOSVersion`, `+effectiveOSVersionString`,
and logs once from `+load` when `OSXFILLINS_SPOOF_OS` is active.

**Mission summary:** Gives diagnostics and Swift-facing code a single status
surface for verifying OSXFillins Swift support and version-spoofing state.

### `libc++.1.dylib` `__time_get_c_storage` Compatibility
Implemented in `Sources/OSXFillinsSwiftSupport/ATLibCppTimeGetStorage.c`. Exports
all 28 mangled symbols added to `libc++.1.dylib` in OS X 10.10:
- 14 pre-initialized ABI guard variables (`__ZGVZNKSt3__120__time_get_c_storage... = 1`)
- 7 narrow `char` C-locale `std::string` statics encoded using 64-bit
  little-endian libc++ short-string optimization (all strings ≤ 22 bytes:
  `"%H:%M:%S"`, `"%a %b %e %H:%M:%S %Y"`, `"%I:%M:%S %p"`, `"%m/%d/%y"`,
  AM/PM, weekdays, months)
- 7 wide `wchar_t` ABI-sized zero-initialized placeholders (for applications
  that do not perform wide-char `time_get` C-locale formatting; full wide
  formatting requires 10.10's `libc++.1.dylib`).

**Mission summary:** Eliminates `dyld` missing-symbol launch failures for
10.10 C++ and Swift binaries that bind to the new `std::__1::__time_get_c_storage`
symbols.

## Mach-O, `@rpath`, and Code Signing Notes

- Use `osxfillins-run --inspect App.app` to verify:
  - `__swift*` sections or `@rpath/libswift*.dylib` load commands
  - presence of `@executable_path/../Frameworks` in `LC_RPATH`
  - presence of `__RESTRICT,__restrict` (causes 10.9 `dyld` to strip `DYLD_*`)
  - undefined 10.10-only symbols (`_objc_readClassPair`, etc.)
- Use `--patch-min-os` to copy the executable and rewrite `LC_VERSION_MIN_MACOSX`
  to `10.9.0` (`0x000A0900`). Note that modifying Mach-O headers invalidates
  `LC_CODE_SIGNATURE`; 10.9 predates SIP and Library Validation, so patched
  binaries still execute.
- `OSXFILLINS_SPOOF_OS=10.10.0` is opt-in only and affects `NSProcessInfo` and
  `___isOSVersionAtLeast` / `___isPlatformVersionAtLeast`.

**Mission summary:** Combining `libOSXFillinsSwiftSupport.dylib`,
`libOSXFillinsSystem.dylib` (`_objc_readClassPair`, QoS, `dispatch_block_*`),
proxy shims, and `osxfillins-run` addresses every known 10.10 Swift launch
blocker on Mavericks.
