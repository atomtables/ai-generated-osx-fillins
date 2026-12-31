# OS X 10.9 → 10.10 Canonical PrivateFrameworks Diff & Handoff Guide

This document summarizes the complete Mach-O stub diff of
`/System/Library/PrivateFrameworks` between `MacOSX10.9.sdk` and
`MacOSX10.10.sdk`, produced by
[`Tools/diff_private_frameworks.py`](../Tools/diff_private_frameworks.py) into
[`Docs/PrivateFrameworks/diff_10.9_to_10.10.json`](PrivateFrameworks/diff_10.9_to_10.10.json).

Neither SDK ships `.h` headers under `System/Library/PrivateFrameworks/`, so
every delta is measured directly from Mach-O stub binaries (`nm -gU -m`,
`otool -l`), classified by section (`__TEXT,__text`, `__TEXT,__const`,
`__DATA,__const`, `__DATA,__objc_data`, ivars), and cross-checked against
symbols removed from OS X 10.9 public and private frameworks.

## Detailed Reference Files

- **[`Docs/PrivateFrameworks/AddedFrameworks.md`](PrivateFrameworks/AddedFrameworks.md)** — Complete per-framework breakdown of all **78 added top-level PrivateFrameworks** (127 added stubs including nested subframeworks) and **6 removed PrivateFrameworks** (12 removed stubs).
- **[`Docs/PrivateFrameworks/ModifiedFrameworks.md`](PrivateFrameworks/ModifiedFrameworks.md)** — Complete table of all **212 modified common PrivateFramework stubs**, detailed breakdowns for the top 20 changed stubs, and all 16 PrivateFrameworks referenced by Final Cut Pro Trial 10.2.3.
- **[`Docs/PrivateFrameworks/PlugInKit.md`](PrivateFrameworks/PlugInKit.md)** — Exact 139-symbol Mach-O section inventory and OS X 10.9 implementation specification for `PlugInKit.framework`.
- **[`Docs/PrivateFrameworks/diff_10.9_to_10.10.json`](PrivateFrameworks/diff_10.9_to_10.10.json)** — Full machine-readable diff dataset for automated tooling or follow-up AI sessions.

## High-Level Totals

| Category | OS X 10.9 | OS X 10.10 | Delta |
| --- | ---: | ---: | --- |
| Top-level `PrivateFrameworks/*.framework` | 288 | 360 | **+78 added**, **-6 removed**, 282 common |
| Mach-O stubs (incl. nested subframeworks) | 332 | 447 | **+127 added**, **-12 removed**, 320 common |
| Common Mach-O stubs modified / unchanged | — | — | **212 modified**, 108 unchanged |
| Exported symbols in added / removed stubs | — | — | **+40,802 added**, **-4,650 removed** |
| Exported symbol deltas in common stubs | — | — | **+9,385 added**, **-7,005 removed** |
| Public/private `.h` headers in SDK tree | 0 | 0 | Stub-only in both SDKs |

## Key Relocations & Splits Discovered

| New 10.10 PrivateFramework | Matching Removed 10.9 Symbols | Origin / Notes |
| --- | ---: | --- |
| `UIFoundation.framework` | 734 | Split out of `AppKit.framework` — prime `LC_REEXPORT_DYLIB` shim candidate |
| `GameCenterFoundation.framework` | 365 | Split out of `GameKit.framework` (requires `gamed` for live networking) |
| `GameCenterUI.framework` | 107 | Split out of `GameKit.framework` |
| `GameCenterPrivateUIMac.framework` | 59 | Split out of `GameKit.framework` |
| `StoreFoundation.framework` | 516 | Split out of `CommerceKit.framework` |
| `OSInstaller.framework` | 102 | Split out of `Install.framework/Frameworks/OSInstall.framework` |
| `CloudDocs.framework` | 33 | Replaced removed `Librarian.framework` (requires `bird` daemon for sync) |
| `FindMyDevice.framework` | 4 | Replaced part of removed `AOSNotification.framework` |
| `SystemAdministrationInterface.framework` | 2 | Split out of `SystemAdministration.framework` |

> **False-positive note:** `CloudKitDaemon.framework` and `Parsec.framework`
> each share 741 symbols with removed 10.9 `CommerceKit.framework` exports.
> Direct symbol inspection confirms these are statically linked FairPlay /
> CoreADI obfuscated symbols (`_fp_dh_*`, `_Fc3vhtJDvr`, `_IPaI1oem5iL`, etc.),
> **not** a framework split.

## Categorized Overview of All 78 Added PrivateFrameworks

### Tier 1 — High-Priority Userspace & Compatibility Candidates (12)
- **FCP Trial blocker (implement first):** `PlugInKit.framework` (139 symbols; see [`PlugInKit.md`](PrivateFrameworks/PlugInKit.md)).
- **Pure re-export / split bridge:** `UIFoundation.framework` (780 symbols; 734 from 10.9 `AppKit.framework`).
- **General userspace / UI / data:** `CommonUtilities.framework`, `Contacts.framework`, `vCard.framework`, `AnnotationKit.framework`, `CalendarUIKit.framework`, `JavaScriptAppleEvents.framework`, `JavaScriptOSA.framework`, `LanguageModeling.framework`, `ToneLibrary.framework`, `ToneKit.framework`.

### Tier 2 — Partial Wrappers / Splits / App Integration (19)
`CloudDocs.framework`, `GameCenterFoundation.framework`, `GameCenterUI.framework`, `GameCenterPrivateUIMac.framework`, `StoreFoundation.framework`, `OSInstaller.framework`, `SystemAdministrationInterface.framework`, `FindMyDevice.framework`, `CacheDelete.framework`, `StorageKit.framework`, `AppleJPEG.framework`, `Quagga.framework`, `NyxAudioAnalysis.framework`, `AOSUILite.framework`, `AOSAccountsLite.framework`, `PhotoLibrary.framework`, `PhotoLibraryPrivate.framework`, `TimeMachine.framework`, `BatteryUIKit.framework`.

### Tier 3 — Daemon / Kernel / Hardware / iCloud / Continuity (47)
`ACDEClient`, `AccountPolicy`, `AirPlaySupport`, `AmbientDisplay`, `AppleIDAuthSupport`, `AppleIDSSOAuthentication`, `AppleShareClientCore`, `AppleVPA`, `AskPermission`, `CPMLBestShim`, `CallHistory`, `CloudDocsDaemon`, `CloudFamilyRestrictions`, `CloudFamilyRestrictionsDaemon`, `CloudKitDaemon`, `CloudPhotoLibrary`, `CloudPhotoServices`, `CoreDuet`, `CoreDuetAdmissionControlLog`, `CoreDuetDaemonProtocol`, `CoreDuetDataModel`, `CoreDuetDataParity`, `CoreDuetDebugLogging`, `CoreDuetStatistics`, `CorePrediction`, `CoreSpectrum`, `CoreWiFi`, `DataSourceManagement`, `FMF`, `FMFUI`, `FTAWD`, `FamilyCircle`, `FamilyNotification`, `FileProvider`, `MFiAuthentication`, `MapsSupport`, `Netrb`, `Parsec`, `ParsecUI`, `PersistentConnection`, `ProtectedCloudStorage`, `WirelessDiagnostics`, `WirelessProximity`, `XprotectFramework`, `acfs`, `kperfdata`.
*(All `.framework`; see `AddedFrameworks.md` for full symbol tables and per-framework notes.)*

## Top Changed Common PrivateFrameworks (by `+Symbols`)

| Framework Stub | +Syms | -Syms | +Classes | +Funcs | Domain |
| --- | ---: | ---: | ---: | ---: | --- |
| `GeoServices.framework` | +999 | -212 | +203 | +269 | Maps / CoreLocation |
| `Safari.framework` | +745 | -25 | +0 | +87 | Browser internals |
| `MobileDevice.framework` | +634 | -31 | +1 | +325 | iOS USB/sync (**referenced by FCP `MPEG4.RADPlug`**) |
| `CalendarUI.framework` | +399 | -8 | +146 | +4 | Calendar UI |
| `Slideshows.framework` | +390 | -334 | +59 | +6 | Slideshows |
| `PerformanceAnalysis.framework` | +323 | -20 | +50 | +83 | Diagnostics |
| `CoreMediaStream.framework` | +314 | -3 | +38 | +27 | Photo Stream |
| `IDSFoundation.framework` | +283 | -4 | +30 | +28 | Continuity / Messages |
| `SystemMigration.framework` | +249 | -556 | +59 | +10 | Migration Assistant |
| `SpeechObjects/.../DictationServices` | +233 | -21 | +32 | +5 | Dictation |
| `ShareKit.framework` | +142 | -126 | +42 | +17 | Sharing extensions |
| `ViewBridge.framework` | +124 | -13 | +34 | +21 | Out-of-process UI |
| `PhysicsKit.framework` | +122 | -1 | +14 | +68 | SpriteKit physics |
| `Sharing.framework` | +115 | -2 | +17 | +49 | AirDrop / Handoff |
| `CoreUI.framework` | +114 | -5 | +18 | +12 | Yosemite UI theming |
| `iLifeMediaBrowser.framework` | +58 | -11 | — | — | **FCP Trial imports missing `_ILPhotosPluginIdentifier`** |

## Final Cut Pro Trial 10.2.3 Blocker & Dependency Report

**Target:** `/Users/atomtables/Downloads/Final Cut Pro Trial.app` (10.2.3, 175 Mach-O binaries).
*(Never touch `/Applications/Final Cut Pro.app` 10.1.4, which already runs on Mavericks.)*

1. **LaunchServices cache bug (causes `"You have OS X 10.9.5. This application requires OS X 10.10.4."`):**
   - `OSXFillinsPatcher` already patched `Contents/Info.plist` (`LSMinimumSystemVersion` `10.10.4` → `10.9.0`), but did **not** call `utimes()` + `lsregister -f <app>`.
   - `lsregister -dump` still shows cached `sys version: 10.10.4`.
   - **Fix:** Refresh LaunchServices in `Tools/OSXFillinsPatcher/ATAppPatcher.m` on both patch and unpatch.
2. **Missing PrivateFramework (`PlugInKit.framework`):**
   - `Contents/Frameworks/ProAppsFxSupport.framework/Versions/A/ProAppsFxSupport` hard-links `/System/Library/PrivateFrameworks/PlugInKit.framework/Versions/A/PlugInKit` and imports `_PKProtocolAttribute` (plus uses `PKHost` at runtime).
   - **Fix:** Implement `Sources/OSXFillinsPlugInKit/` exporting all 139 symbols and emit `shims/Frameworks/PlugInKit.framework/Versions/A/PlugInKit`.
3. **Bundled `CoreMedia.framework` collision with `DYLD_FRAMEWORK_PATH`:**
   - FCP Trial bundles its own **10.10 `CoreMedia.framework` (1,561 symbols)** inside `Contents/Frameworks/CoreMedia.framework`.
   - Mavericks' system `CoreMedia.framework` has only **966 symbols** (595 missing).
   - Setting `DYLD_FRAMEWORK_PATH=/usr/local/lib/osx-on-osx10.9/shims/Frameworks` **shadows** FCP's bundled 1,561-symbol `CoreMedia.framework` with our 10.9-reexporting shim!
   - **Fix:** When patching an `.app`, detect collisions between `Contents/Frameworks/*.framework` and `shims/Frameworks/*.framework` and build a per-app `Contents/.osxfillins-shims/Frameworks/` symlink directory omitting colliding frameworks (such as `CoreMedia.framework`).
4. **Verified Missing Non-Weak Symbols in Live OS X 10.9.5 Binaries (after excluding legacy 32-bit `DSPPublishing` / `Create Disc.app` slices):**

| Library | Missing Symbols (verified absent on live 10.9.5) | Referenced By (inside FCP Trial) |
| --- | --- | --- |
| `PlugInKit.framework` | Missing framework (`_PKProtocolAttribute`) | `ProAppsFxSupport.framework` |
| `iLifeMediaBrowser.framework` | `_ILPhotosPluginIdentifier` | `Flexo.framework` |
| `MediaLibrary.framework` | `_MLMediaSourcePhotosIdentifier`, `_MLPhotosRootGroupTypeIdentifier` | `Ozone.framework` |
| `CoreVideo.framework` | `_CVPixelBufferPoolFlush`, `_kCVPixelBufferPoolNameKey`, `_kCVPixelFormatContainsYCbCr` | `MediaToolbox.framework`, `VideoToolbox.framework` |
| `Accelerate.framework` (`vImage`) | 16 symbols: `_kvImage_{ARGBToYpCbCr,YpCbCrToARGB}Matrix_ITU_R_{601_4,709_2}`, 10 `_vImageConvert_*YpCbCr*` / `420`/`422`, `_vImageConvert_{ARGBToYpCbCr,YpCbCrToARGB}_GenerateConversion` | `VideoToolbox.framework` |
| `AudioToolbox.framework` | `_AudioQueueConvertToScaledSampleTime`, `_AudioQueueConvertToUnscaledSampleTime`, `_AudioQueueProcessingTapGetQueueTime_CM2` | `MediaToolbox.framework` |
| `CFNetwork.framework` | `__CFURLRequestSetAllowedProtocolTypes` | `MediaToolbox.framework` |
| `CoreGraphics.framework` | `_kCGSSessionOnConsoleKey` | `CoreMediaIO.framework` |

*(Optional/plugin-only external dependency: `/Library/Frameworks/3DconnexionClient.framework` referenced by `Ozone.framework/PlugIns/Navigator.ozp`.)*

### Runtime Verification Log (After `PlugInKit` + LaunchServices + `CoreMedia` Fixes)

- **`lsregister -dump`** now reports `sys version: 10.9` for `/Users/atomtables/Downloads/Final Cut Pro Trial.app` (no longer `10.10.4`).
- **`OSXFillinsPatcher`** built cleanly with Xcode 5 and patched 138 nested Mach-O binaries, excluded colliding `CoreMedia.framework` via `Contents/.osxfillins-shims/Frameworks/`, and ran `lsregister -f`.
- **`bash Tools/build-macos-10.9.sh`**, **`python3 Tools/verify_exports.py`** (139/139 `libOSXFillinsPlugInKit.dylib` exports + `PlugInKit.framework` shim), and **`python3 Tools/validate_pbxproj.py`** (19 targets, 174 file refs, 133 build refs, 5 scheme refs) all passed with exit code 0.
- **Direct launch** of `"/Users/atomtables/Downloads/Final Cut Pro Trial.app/Contents/MacOS/Final Cut Pro Trial"` **cleared** the `PlugInKit.framework` `dyld: Library not loaded` error completely — confirming OS X 10.9 `DYLD_FRAMEWORK_PATH` intercepts `/System/Library/PrivateFrameworks/PlugInKit.framework/Versions/A/PlugInKit`.
- **Next dyld blocker (exact output, exit 133):**
  ```text
  dyld: Symbol not found: _kCVPixelBufferPoolNameKey
    Referenced from: /Users/atomtables/Downloads/Final Cut Pro Trial.app/Contents/MacOS/../Frameworks//VideoToolbox.framework/Versions/A/VideoToolbox
    Expected in: /System/Library/Frameworks/CoreVideo.framework/Versions/A/CoreVideo
  ```
- **GUI `open` test note:** `open` was blocked by a user-configured command deny rule during this session; double-click/Finder testing should be run manually or after adding the remaining `CoreVideo`/`Accelerate`/`AudioToolbox`/`CFNetwork`/`CoreGraphics`/`iLifeMediaBrowser`/`MediaLibrary` shims listed above.

## AI Handoff Playbook (Implementing Additional PrivateFrameworks)

Follow this exact sequence to implement any PrivateFramework compatibility module in `OSXFillins`:

1. **Inspect exact stub symbols:** Read the entry in `Docs/PrivateFrameworks/AddedFrameworks.md` or `diff_10.9_to_10.10.json`, or run `nm -gU -m` and `otool -l` on the stub inside `/Users/atomtables/Downloads/macos-sdk/MacOSX10.10.sdk/System/Library/PrivateFrameworks/`.
2. **Create modular source target:** Add `Sources/OSXFillins<Name>/AT<Name>Compatibility.{h,m}` matching exact Mach-O section types (`const char []` vs `NSString * const`, C functions, ObjC classes/metaclasses).
3. **Wire build scripts:**
   - `Tools/build-macos-10.9.sh`: add `build_fw <Name> Sources/OSXFillins<Name> ...`
   - `Tools/build-linux.sh`: add matching cross-compile step.
   - `Tools/build-shims.sh`: add `<Name>` to the new-10.10 framework shim loop (or use `make_fw_shim` when re-exporting an existing 10.9 framework like `UIFoundation` → `AppKit` or `iLifeMediaBrowser` → 10.9 `iLifeMediaBrowser`).
     - *Note:* Verify on OS X 10.9 whether `DYLD_FRAMEWORK_PATH` intercepts `/System/Library/PrivateFrameworks/<Name>.framework/Versions/A/<Name>` by basename (`<Name>.framework`).
4. **Update verification & Xcode project:**
   - `Tools/verify_exports.py`: add required exports for `libOSXFillins<Name>.dylib` and shim check for `Frameworks/<Name>.framework/Versions/A/<Name>`.
   - `OSXFillins.xcodeproj/project.pbxproj`: add matching `PBXNativeTarget` (copy `OSXFillinsLocalAuth` structure) and validate via `python3 Tools/validate_pbxproj.py`.
5. **Prioritized next backlog after `PlugInKit`:**
   1. `UIFoundation.framework` (pure `LC_REEXPORT_DYLIB` shim to 10.9 `AppKit.framework` + missing constants if any).
   2. `iLifeMediaBrowser.framework` shim exporting `_ILPhotosPluginIdentifier` (for FCP Trial `Flexo.framework`).
   3. `MediaLibrary.framework` shim exporting `_MLMediaSourcePhotosIdentifier` & `_MLPhotosRootGroupTypeIdentifier` (for FCP Trial `Ozone.framework`).
   4. `CoreVideo.framework`, `Accelerate`/`vImage`, `AudioToolbox`, `CFNetwork`, `CoreGraphics` shims for FCP Trial's bundled `MediaToolbox` / `VideoToolbox` / `CoreMediaIO`.
   5. `CommonUtilities.framework`, `vCard.framework`, `Contacts.framework` as needed by real-world 10.10 apps.

**Mission summary:** Provides the authoritative, reproducible OS X 10.9 → 10.10 `PrivateFrameworks` diff, exact Final Cut Pro Trial 10.2.3 blocker analysis, and step-by-step handoff instructions so any engineer or AI model can seamlessly implement remaining compatibility shims.
