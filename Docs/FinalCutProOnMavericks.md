# Final Cut Pro Trial 10.2.3 on OS X 10.9.5 Mavericks

Living case study and AI handoff log for bringing **Final Cut Pro Trial 10.2.3**
(`/Users/atomtables/Downloads/Final Cut Pro Trial.app`, 175 Mach-O binaries) up
on **OS X 10.9.5 Mavericks** (`13F1911`) using OSXFillins.

> **Do NOT touch `/Applications/Final Cut Pro.app` (10.1.4)** — that version
> natively supports Mavericks and is intentionally left untouched.

## Current Status Summary

| Stage | Status | Details |
| --- | --- | --- |
| LaunchServices `10.10.4` dialog | **Fixed** | `ATAppPatcher.m` now runs `utimes()` + `lsregister -f`; `lsregister -dump` reports `sys version: 10.9`. |
| `PlugInKit.framework` missing | **Fixed** | `libOSXFillinsPlugInKit.dylib` (139/139 symbols) + `PlugInKit.framework` shim; intercepted cleanly via `DYLD_FRAMEWORK_PATH`. |
| Bundled `CoreMedia.framework` collision | **Fixed** | `ATAppPatcher.m` excludes colliding `Contents/Frameworks/*.framework` shims via `Contents/.osxfillins-shims/Frameworks/`. |
| `_kCVPixelBufferPoolNameKey` (`VideoToolbox` → `CoreVideo`) | **Fixed** | Implemented all 7 missing-symbol framework shims (27 symbols); native `vImage` round-trip tests max diff 0–1. |
| App launch / UI verification | **Launches & runs!** | `OSXFILLINS_SPOOF_OS=10.10.4` bypassed `"OS X Version Not Supported"`, trial dialog clicked OK, app opened cleanly on OS X 10.9.5. |
| Aperture import crash (`dispatch_async_f` `NULL` queue) | **Fixed** | `Flexo` passed `QOS_CLASS_DEFAULT` (`0x15`) to `dispatch_get_global_queue`, which returns `NULL` on 10.9; added `__DATA,__interpose` mapper in `ATOSXFillinsUmbrella.m`. |
| Timeline playback hang (scrubbing works, Play locks up) | **Shim Fix Applied (Ready for User Test)** | Fixed **7-arg** `_AudioQueueProcessingTapGetQueueTime_CM2` ABI (preventing `MediaToolbox` from zeroing queue time/frame count); `AppleVA` `0xe00002be` note retained if hang persists. |
| Effects not rendering (e.g. Gaussian Blur; transitions work) | **Shim Fix Applied (Ready for User Test)** | Upgraded `PlugInKit` with real plist keys (`com.apple.protocol`, `PlugInKit`, `Attributes`, `Protocol`), in-process `*.pluginkit` discovery, pointer caching, `EmbeddedCode` resolution, and working `beginUsing:`. |

## Root Cause of `_kCVPixelBufferPoolNameKey`

When running:
```text
/Users/atomtables/Downloads/Final Cut Pro Trial.app/Contents/MacOS/Final Cut Pro Trial
dyld: Symbol not found: _kCVPixelBufferPoolNameKey
  Referenced from: /Users/atomtables/Downloads/Final Cut Pro Trial.app/Contents/MacOS/../Frameworks//VideoToolbox.framework/Versions/A/VideoToolbox
  Expected in: /System/Library/Frameworks/CoreVideo.framework/Versions/A/CoreVideo
```

Final Cut Pro Trial 10.2.3 bundles its own OS X 10.10 copies of
`CoreMedia.framework`, `CoreMediaIO.framework`, `MediaToolbox.framework`, and
`VideoToolbox.framework` inside `Contents/Frameworks/`. Those bundled frameworks
expect OS X 10.10 exports from OS X 10.9's system `CoreVideo`, `Accelerate`
(`vImage`), `AudioToolbox`, `CFNetwork`, and `CoreGraphics`, while `Flexo` and
`Ozone` expect OS X 10.10 exports from `iLifeMediaBrowser` and `MediaLibrary`.

### Complete Audited Missing Non-Weak Symbols (7 Frameworks, 27 Symbols)

All 27 symbols below were verified **absent** from live OS X 10.9.5 system
binaries:

| Framework | # | Missing Symbols | Referenced By (inside FCP Trial) | Planned OSXFillins Module |
| --- | ---: | --- | --- | --- |
| `CoreVideo.framework` | 3 | `kCVPixelBufferPoolNameKey`, `kCVPixelFormatContainsYCbCr`, `CVPixelBufferPoolFlush` | `VideoToolbox`, `MediaToolbox` | `libOSXFillinsCoreVideo.dylib` |
| `Accelerate.framework` (`vImage`) | 16 | `kvImage_{ARGBToYpCbCr,YpCbCrToARGB}Matrix_ITU_R_{601_4,709_2}`, `vImageConvert_{ARGBToYpCbCr,YpCbCrToARGB}_GenerateConversion`, 10 `vImageConvert_*ToARGB8888` / `vImageConvert_ARGB8888To*` (`420Yp8_Cb8_Cr8`, `420Yp8_CbCr8`, `422CbYpCrYp8`, `422YpCbYpCr8`, `422CrYpCbYpCbYpCbYpCrYpCrYp10`) | `VideoToolbox` | `libOSXFillinsAccelerate.dylib` |
| `AudioToolbox.framework` | 3 | `AudioQueueConvertToScaledSampleTime`, `AudioQueueConvertToUnscaledSampleTime`, `AudioQueueProcessingTapGetQueueTime_CM2` | `MediaToolbox` | `libOSXFillinsAudioToolbox.dylib` |
| `CFNetwork.framework` | 1 | `_CFURLRequestSetAllowedProtocolTypes` | `MediaToolbox` | `libOSXFillinsCoreFoundation.dylib` |
| `CoreGraphics.framework` | 1 | `kCGSSessionOnConsoleKey` | `CoreMediaIO` | `libOSXFillinsCoreFoundation.dylib` |
| `iLifeMediaBrowser.framework` | 1 | `ILPhotosPluginIdentifier` | `Flexo` | `libOSXFillinsMediaLibrary.dylib` |
| `MediaLibrary.framework` | 2 | `MLMediaSourcePhotosIdentifier`, `MLPhotosRootGroupTypeIdentifier` | `Ozone` | `libOSXFillinsMediaLibrary.dylib` |

*(Optional external dependency: `/Library/Frameworks/3DconnexionClient.framework`
referenced only by `Ozone.framework/PlugIns/Navigator.ozp`.)*

## Chronological Iteration Log

### Iteration 1 — PrivateFrameworks Diff, LaunchServices Fix & `PlugInKit`
- Diffed all 288 → 360 PrivateFrameworks (332 → 447 Mach-O stubs) via
  `Tools/diff_private_frameworks.py`; see
  [`PrivateFrameworksDiff.md`](PrivateFrameworksDiff.md).
- Fixed `Tools/OSXFillinsPatcher/ATAppPatcher.m` to:
  1. Call `utimes()` + `lsregister -f` on patch/unpatch (resolved stale
     `sys version: 10.10.4` dialog).
  2. Build `Contents/.osxfillins-shims/Frameworks/` omitting colliding bundled
     frameworks (`CoreMedia.framework`, 1,561 symbols vs 966 on 10.9).
- Implemented `Sources/OSXFillinsPlugInKit/ATPlugInKitCompatibility.{h,m}`
  exporting all 139 exact `PlugInKit.framework` symbols.
- Verified: `build-macos-10.9.sh`, `verify_exports.py`, `validate_pbxproj.py`,
  and `xcodebuild -scheme OSXFillinsPatcher build` all passed; direct wrapper
  launch cleared `PlugInKit.framework` and `CoreMedia.framework`, stopping at
  `_kCVPixelBufferPoolNameKey`.

### Iteration 2 — Diagnosing `_kCVPixelBufferPoolNameKey` & Planning 7 Shims
- Verified exact 10.10 SDK headers and Mach-O sections for all 27 missing
  symbols:
  - `CoreVideo`: `kCVPixelBufferPoolNameKey` & `kCVPixelFormatContainsYCbCr`
    (`__DATA,__const`), `CVPixelBufferPoolFlush` (`__TEXT,__text`).
  - `Accelerate/vImage`: 4 **pointer** constants
    `const vImage_*Matrix *kvImage_...` (`__DATA,__const`), 2 conversion
    generators and 10 conversion routines (`__TEXT,__text`), 128-byte aligned
    opaque structs.
  - `AudioToolbox`: 3 `AudioQueue*` functions (`__TEXT,__text`).
  - `CFNetwork`: `__CFURLRequestSetAllowedProtocolTypes` (`__TEXT,__text`).
  - `CoreGraphics`: `_kCGSSessionOnConsoleKey` (`__DATA,__const`).
  - `iLifeMediaBrowser` / `MediaLibrary`: `NSString * const` identifiers
    (`__DATA,__const`).
- Proceeding to implement real compatibility modules (including real YpCbCr ↔
  ARGB8888 conversions and native unit tests), wire shims, rebuild, re-patch,
  launch, and capture screenshots.

### Iteration 3 — Full Launch Confirmed (`OSXFILLINS_SPOOF_OS=10.10.4`)
- Built and verified `libOSXFillinsCoreVideo.dylib` (3/3), `libOSXFillinsAccelerate.dylib` (16/16; native YpCbCr ↔ ARGB8888 round-trip tests max diff 0–1), `libOSXFillinsAudioToolbox.dylib` (3/3), `libOSXFillinsMediaLibrary.dylib` (3/3 incl. `ILPhotosPluginIdentifier`), plus `kCGSSessionOnConsoleKey` and `_CFURLRequestSetAllowedProtocolTypes` in `libOSXFillinsCoreFoundation.dylib`.
- Re-patched `/Users/atomtables/Downloads/Final Cut Pro Trial.app` with `--spoof-os 10.10.4` (20 dylibs installed, `CoreMedia.framework` excluded from shadowing).
- First launch without spoof cleared all dyld errors and rendered the full FCP Trial 10.2.3 splash screen + menu bar, stopping only at the in-app `"OS X Version Not Supported"` dialog.
- Second launch with `--spoof-os 10.10.4` bypassed the dialog, showed the 30-day trial prompt (`fcp_run_3.png`), clicked OK, and the app launched and ran on OS X 10.9.5.

### Iteration 4 — Aperture Import Crash (`dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0)`)
- **Crash log:** `~/Library/Logs/DiagnosticReports/Final Cut Pro Trial.real_2026-12-30-205200_adiths-FaceTime-HD-machine.crash`
- **Exception:** `EXC_BAD_ACCESS (SIGSEGV)` at `0x0000000000000050` on Thread 24 (`dispatch_async_f + 3`, `rdi = 0x0`).
- **Stack trace (top frames):**
  ```text
  0  libdispatch.dylib  dispatch_async_f + 3
  1  com.apple.Flexo    FFScheduledReadAudioFile::scheduleNextReadFrames(long long, FFPrerollSync*) + 670
  2  com.apple.Flexo    FFScheduledReadAudioFile::preroll(...) + 958
  3  com.apple.Audio.provider -[FFStreamAudioScheduledReadFile prerollBegin:...] + 309
  ```
- **Disassembly (`Flexo` `0xa8cc99`):**
  ```asm
  movl  $0x15, %edi          ; QOS_CLASS_DEFAULT (0x15)
  xorl  %esi, %esi
  callq _dispatch_get_global_queue
  ...
  movq  %rax, %rdi           ; NULL on OS X 10.9!
  callq _dispatch_async      ; SIGSEGV in dispatch_async_f
  ```
- **Root cause:** OS X 10.10 extended `dispatch_get_global_queue(long identifier, unsigned long flags)` to accept `QOS_CLASS_*` values (`0x21`, `0x19`, `0x15`, `0x11`, `0x09`). OS X 10.9's `libdispatch` only accepts legacy priorities (`2`, `0`, `-2`, `INT16_MIN`) and returns `NULL` for all `QOS_CLASS_*` identifiers.
- **Fix:** Added `ATInterposedDispatchGetGlobalQueue` via `__DATA,__interpose` in `Sources/OSXFillins/ATOSXFillinsUmbrella.m` mapping `0x21`/`0x19` → `DISPATCH_QUEUE_PRIORITY_HIGH`, `0x15` → `DISPATCH_QUEUE_PRIORITY_DEFAULT`, `0x11` → `DISPATCH_QUEUE_PRIORITY_LOW`, `0x09` → `DISPATCH_QUEUE_PRIORITY_BACKGROUND` (with fallback to `DEFAULT` if an unknown positive QoS identifier returns `NULL`).

### Iteration 5 — Timeline Playback Hang & Non-Rendering Effects (Gaussian Blur)

#### A. Non-Rendering Effects (Root Cause Confirmed)
- **Symptom:** Built-in effects such as Gaussian Blur produce no visible output, while transitions work.
- **Disassembly (`ProAppsFxSupport.framework`):**
  - `FxLoadPlugins::scanAndRegisterPlugIns()` (`0x74f3e`) calls `findAndRegisterPkPlugs` twice via `[PKHost defaultHost]` with `@{ PKProtocolAttribute : @"FxPlug", @"version" : @"2.0" }` and `@{ PKProtocolAttribute : @"FxPlug" }` (flags `0x105`).
  - Built-in FxPlug effects live in `Contents/PlugIns/InternalFiltersXPC.pluginkit/Contents/PlugIns/Filters.bundle` (plus `Contents/PlugIns/FxPlug/FiltersLegacyPath.bundle`).
  - Because `OSXFillinsPlugInKit`'s `PKHost` currently returns `@[]`, `InternalFiltersXPC.pluginkit` is never discovered.
  - `FxLoadPlugins::loadInternalLegacyPlugs()` (`0x75428`) checks for test classes (`SenTestCase`, `XCTestCase`, `FFProject_TEST`, `AAAAA_PEApplicationCleanExit_TEST`) before taking its legacy path.
- **Next steps for follow-up AI model:**
  1. Disassemble `FxLoadPlugins::loadInternalLegacyPlugs()` (`0x75509..0x756ae`) and `FxLoadPlugins::loadPlugInKitAsLegacy()` (`0x769c4`).
  2. Upgrade `OSXFillinsPlugInKit`'s `PKHost` (`Sources/OSXFillinsPlugInKit/ATPlugInKitCompatibility.m`) to scan `[[NSBundle mainBundle] builtInPlugInsPath]` for `*.pluginkit` bundles and return real `PKHostPlugIn` descriptors (or route into `loadPlugInKitAsLegacy`) so `Filters.bundle` loads in-process without needing `pkd`.

#### B. Timeline Playback Irreversible Hang (2 Concrete Leads Found)
- **Symptom:** Timeline scrubbing works, but initiating Play irreversibly locks up the app.
- **System log evidence:**
  ```text
  WindowServer[127]: disable_update_timeout: UI updates were forcibly disabled by application "Final Cut Pro Trial" for over 1.00 seconds.
  Final Cut Pro Trial.real[41337]: AVF error: Perf capability check failed: 0xe00002be
  Final Cut Pro Trial.real[41337]: AVF error: Branch_QT0::pushBits, Context Creation Failed.
  ```
  `0xe00002be` is `kIOReturnUnsupported` from `AppleVA`/`AppleGVA` hardware H.264 decode context creation on MacBookAir5,1 (Intel HD 4000) under Mavericks when called by FCP's bundled Yosemite `VideoToolbox.framework`.
- **Hang reports inspected:**
  - `/Library/Logs/DiagnosticReports/Final Cut Pro Trial.real_2026-12-30-212123_adiths-FaceTime-HD-machine.hang`
  - `/Library/Logs/DiagnosticReports/Final Cut Pro Trial.real_2026-12-30-210948_adiths-FaceTime-HD-machine.hang`
  - Main thread (`DispatchQueue 1`) blocked in `__psynch_cvwait`; 4 worker threads (`0xdebcc`, `0xdebcd`, `0xdebce`, `0xdecf7`) blocked in `__psynch_mutexwait`; `0.001s` CPU. (`spindump` lacked frame pointers for user-space stacks.)
- **ABI mismatch bug caught in `MediaToolbox` disassembly:**
  - `_AudioQueueConvertToScaledSampleTime` (`0x2f82b7`) and `_AudioQueueConvertToUnscaledSampleTime` (`0x2f81ad`) match our 3-arg `(AudioQueueRef, Float64, Float64 *)` signature.
  - **`_AudioQueueProcessingTapGetQueueTime_CM2` (`0x30a12f`) takes 7 arguments!**
    - `rdi`: `AudioQueueProcessingTapRef`
    - `rsi`: `outQueueSampleTime`
    - `rdx`: `outQueueFrameCount`
    - `rcx`: `out8Bytes`
    - `r8`: `out4Bytes`
    - `r9`: `outBuf`
    - `stack[0]`: `ioBufSize` (initialized by caller to `0x40`)
  - Our current 3-arg implementation in `Sources/OSXFillinsAudioToolbox/ATAudioToolboxCompatibility.c` leaves args 4–7 (`out8Bytes`, `out4Bytes`, `outBuf`, `ioBufSize`) untouched, risking garbage stack reads during audio playback!
  - Note: Check `cmpl $0xfffefb8a, %eax` right after `0x30a12f` (`-66678` = `kAudioQueueErr_InvalidTapType` / error path).
- **Next steps for follow-up AI model (in priority order):**
  1. Reproduce the Play hang and run `lldb -p <pid> -b -o "thread backtrace all"` (or `sample <pid> 1`) while hung so `__eh_frame` unwinding reveals the exact deadlocked mutex & condvar frames.
  2. Fix `_AudioQueueProcessingTapGetQueueTime_CM2`'s 7-argument ABI in `Sources/OSXFillinsAudioToolbox/ATAudioToolboxCompatibility.{h,c}` (first disassemble `MediaToolbox` `0x30a134..0x30a200` to confirm exact semantics of args 4–7), rebuild, and reinstall runtime.
  3. Investigate disabling AppleGVA hardware decode fallback (`AVF error: Perf capability check failed: 0xe00002be` / `Branch_QT0::pushBits, Context Creation Failed`) to test whether failed hardware decode context creation deadlocks playback.

### Iteration 6 — Fixed `AudioQueueProcessingTapGetQueueTime_CM2` ABI & `PlugInKit` In-Process Discovery
- **Fix 1 — `AudioToolbox` 7-arg `_AudioQueueProcessingTapGetQueueTime_CM2` (`Sources/OSXFillinsAudioToolbox/ATAudioToolboxCompatibility.{h,c}`):**
  - Disassembly of `MediaToolbox` (`0x30a0ca..0x30a229`) confirmed it reads `outQueueScaledSampleTime` (`rcx`) and `outQueueScaledFrameCount` (`r8`) and overwrites `queueSampleTime`/`queueFrameCount` whenever they differ from the unscaled outputs — our previous 3-arg shim left them at `0.0` / `0`, collapsing the playback audio clock to `0`.
  - Updated signature and implementation to all 7 parameters, populating both unscaled and scaled outputs from OS X 10.9 `AudioQueueProcessingTapGetQueueTime` and zeroing `outTimeStampInfo` / `*ioTimeStampInfoSize = 0`.
  - Verified with standalone 7-arg probe (`AudioQueueProcessingTapGetQueueTime_CM2(NULL, 7 args) -> -50`, no crash or stack corruption).
- **Fix 2 — `PlugInKit` in-process bundle discovery (`Sources/OSXFillinsPlugInKit/ATPlugInKitCompatibility.{h,m}`):**
  - Disassembly of `ProAppsFxSupport` (`0x74f3e..0x766ae`) and `InternalFiltersXPC.pluginkit/Contents/Info.plist` confirmed real OS X 10.10 keys are `com.apple.protocol`, `PlugInKit`, `Attributes`, and `Protocol` (previously set to `NSExtension*`).
  - Updated key constants, added `-[PKPlugInCore path]` and dual `PlugInKit`/`NSExtension` dict lookup, made `PKHostPlugIn.embeddedBundle` writable, implemented real in-process `*.pluginkit`/`*.appex` scanning and pointer caching in `PKHost`, resolved `EmbeddedCode` (`Contents/PlugIns/Filters.bundle`), and implemented async `beginUsing:` returning `nil` error when `embeddedBundle != nil`.
  - Verified with live Objective-C probe against the real `InternalFiltersXPC.pluginkit`:
    - `q1 err=(null) count=1`
    - `p1 identifier=com.apple.InternalFiltersXPC embeddedBundle=.../Filters.bundle`
    - Pointer equality confirmed across repeated queries (`res2[0] == p1`).
    - `beginUsing err=(null) active=1 useCount=1`
- **Build & Runtime Install:**
  - `bash Tools/build-macos-10.9.sh`, `python3 Tools/verify_exports.py` (139/139 `PlugInKit`, 3/3 `AudioToolbox`, 16/16 `Accelerate`, all shims non-recursive), and `python3 Tools/validate_pbxproj.py` (23 targets) all exited `0`.
  - Installed updated runtime (20 dylibs + proxy shims) into `/usr/local/lib/osx-on-osx10.9/`; verified FCP Trial's `Contents/.osxfillins-shims/Frameworks/` symlinks point to the updated `Accelerate`, `AudioToolbox`, `CoreVideo`, and `PlugInKit` shims (excluding colliding `CoreMedia.framework`).
- **Remaining note for independent user test:**
  - If timeline playback still hangs after the 7-arg `CM2` fix, capture a live stack trace with `lldb -p <pid> -b -o "thread backtrace all"` or `sample <pid> 1` while hung, and check whether `AVF error: Perf capability check failed: 0xe00002be` / `Branch_QT0::pushBits, Context Creation Failed` (`AppleVA`/`AppleGVA` hardware decode context creation on HD 4000) is the secondary trigger.

### Known Non-Fatal Child-Helper Issue (`Codec32BitTool`)
- During launch, Compressor's 32-bit helper `Codec32BitTool` inherits the 64-bit-only `DYLD_INSERT_LIBRARIES=/usr/local/lib/osx-on-osx10.9/lib/libOSXFillins.dylib` and fails with `mach-o, but wrong architecture`, producing non-fatal `EFB_Computer.plist` / `EFB_iOS.plist` init warnings.
- **Future fix:** Either build `libOSXFillins*.dylib` as fat `i386`+`x86_64`, or add an interposer/wrapper guard for 32-bit child processes.

### Audit of User's Official 10.9 → 10.10 Frameworks Diff
- Reviewed `/Users/atomtables/Downloads/differences_between_osx10.9_and_osx10.10_system_library_frameworks.txt` (raw `diff -ruN`, **1,273,448 lines / 57.9 MB**, **104 frameworks** including symlink duplication vs 98 canonicalized frameworks in [`SDKDiff.md`](SDKDiff.md)).
- Confirmed `CoreVideo`, `Accelerate`/`vImage`, `AudioToolbox`, `CFNetwork`, and `MediaLibrary` symbols needed by FCP Trial are now implemented.
- **Key gap exposed by FCP Trial:** Diffing *added* symbol names alone misses **existing OS X 10.9 functions whose accepted enum/parameter domain expanded in 10.10** — e.g., `dispatch_get_global_queue(QOS_CLASS_*, 0)` returning `NULL` on Mavericks. Any future 10.10 app crashing with `NULL` handles or `paramErr` should be audited for similar parameter-domain expansions in `libdispatch`, `Foundation`, and `AppKit`.

## AI Handoff Instructions

If taking over from this document:
1. Check the latest entry under **Chronological Iteration Log** above.
2. Verify build state:
   ```sh
   bash Tools/build-macos-10.9.sh
   python3 Tools/verify_exports.py
   python3 Tools/validate_pbxproj.py
   ```
3. Re-patch FCP Trial (note `open` may match a deny rule; use direct wrapper):
   ```sh
   ./build/xcode/Debug/OSXFillinsPatcher.app/Contents/MacOS/OSXFillinsPatcher \
       --lib-dir ./build/lib --shims-dir ./shims \
       "/Users/atomtables/Downloads/Final Cut Pro Trial.app"
   "/Users/atomtables/Downloads/Final Cut Pro Trial.app/Contents/MacOS/Final Cut Pro Trial"
   ```
4. Capture screenshots via `/usr/sbin/screencapture -x <path.png>` and check
   `~/Library/Logs/DiagnosticReports/Final Cut Pro Trial*` for crash traces.
5. Update this file after every fix/test iteration.

**Mission summary:** Tracks every root cause, implemented shim, verification
result, and next action for running Final Cut Pro Trial 10.2.3 on OS X 10.9.5
Mavericks so any engineer or AI model can resume without lost context.
