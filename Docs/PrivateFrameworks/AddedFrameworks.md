# Added OS X 10.10 PrivateFrameworks (78 Frameworks, 127 Mach-O Stubs)

Generated from [`diff_10.9_to_10.10.json`](diff_10.9_to_10.10.json) by `Tools/diff_private_frameworks.py`.
Neither `MacOSX10.9.sdk` nor `MacOSX10.10.sdk` ships headers inside `System/Library/PrivateFrameworks/`, so all entries below are derived from Mach-O stub symbol tables (`nm -gU -m`) and load commands (`otool -l`).

## Summary Table of All 78 Added Top-Level Frameworks

| Framework | Stubs | Total Symbols | ObjC Classes | C Functions | Tier | Primary Notes |
| --- | ---: | ---: | ---: | ---: | --- | --- |
| `ACDEClient.framework` | 1 | 170 | 56 | 12 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `AOSAccountsLite.framework` | 1 | 14 | 1 | 10 | Tier 2 — Lightweight Account | Lightweight iCloud account helpers. |
| `AOSUILite.framework` | 1 | 107 | 11 | 29 | Tier 2 — Lightweight UI | Lightweight Apple ID / iCloud UI helpers. |
| `AccountPolicy.framework` | 2 | 79 | 3 | 14 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `AirPlaySupport.framework` | 1 | 399 | 0 | 393 | Tier 3 — Daemon / Kernel / Hardware | Requires 10.10 AirPlay/CoreUtils transport daemon. |
| `AmbientDisplay.framework` | 1 | 83 | 1 | 63 | Tier 3 — Daemon / Kernel / Hardware | Display hardware/ICC ambient light control daemon. |
| `AnnotationKit.framework` | 1 | 542 | 170 | 144 | Tier 1 — AppKit UI | Markup/annotation UI controllers and canvas rendering introduced for Yosemite Preview/Mail. |
| `AppleIDAuthSupport.framework` | 1 | 49 | 0 | 22 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `AppleIDSSOAuthentication.framework` | 1 | 9 | 0 | 0 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `AppleJPEG.framework` | 1 | 82 | 0 | 71 | Tier 2 — Codec Library | Hardware/software JPEG codec library (may be wrapped over ImageIO for subset). |
| `AppleShareClientCore.framework` | 1 | 158 | 0 | 154 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `AppleVPA.framework` | 1 | 12 | 0 | 12 | Tier 3 — Daemon / Kernel / Hardware | Hardware video processing accelerator driver/framework. |
| `AskPermission.framework` | 1 | 43 | 4 | 4 | Tier 3 — Daemon / Kernel / Hardware | Requires Family Sharing `askpermissiond` daemon. |
| `BatteryUIKit.framework` | 1 | 22 | 4 | 1 | Tier 2 — Menu Extra UI | Battery menu-bar UI helper library. |
| `CPMLBestShim.framework` | 1 | 38 | 4 | 0 | Tier 3 — Daemon / Kernel / Hardware | CorePowerManagement / thermal telemetry shim. |
| `CacheDelete.framework` | 1 | 33 | 3 | 21 | Tier 2 — System Service | Client API for `deleted` daemon cache purging; safe no-op/zero-purge client possible. |
| `CalendarUIKit.framework` | 1 | 42 | 17 | 4 | Tier 1 — AppKit/EventKit UI | Calendar UI helpers and date/event formatting utilities. |
| `CallHistory.framework` | 1 | 187 | 28 | 13 | Tier 3 — Daemon / Kernel / Hardware | Requires Continuity / FaceTime call history daemon (`CallHistorySyncHelper`). |
| `CloudDocs.framework` | 1 | 340 | 20 | 157 | Tier 2 — Librarian Replacement | Replaced 10.9 `Librarian.framework` (33 matching symbols); client API requires `bird` daemon for real iCloud Drive sync. |
| `CloudDocsDaemon.framework` | 1 | 236 | 40 | 12 | Tier 3 — Daemon / Kernel / Hardware | Requires OS X 10.10 system daemon absent on Mavericks. |
| `CloudFamilyRestrictions.framework` | 1 | 212 | 3 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure. |
| `CloudFamilyRestrictionsDaemon.framework` | 1 | 214 | 3 | 1 | Tier 3 — Daemon / Kernel / Hardware | Requires OS X 10.10 system daemon absent on Mavericks. |
| `CloudKitDaemon.framework` | 1 | 1,156 | 40 | 141 | Tier 3 — Daemon / Kernel / Hardware | Requires OS X 10.10 system daemon absent on Mavericks. |
| `CloudPhotoLibrary.framework` | 1 | 257 | 113 | 16 | Tier 3 — Daemon / Kernel / Hardware | Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure. |
| `CloudPhotoServices.framework` | 2 | 257 | 28 | 3 | Tier 3 — Daemon / Kernel / Hardware | Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure. |
| `CommonUtilities.framework` | 1 | 77 | 8 | 47 | Tier 1 — Userspace Utility | General-purpose Foundation/GCD/XPC helper utilities (file utils, timers, power/reachability wrappers). |
| `Contacts.framework` | 1 | 0 | 0 | 0 | Tier 1 — AddressBook Bridge | Early Yosemite Contacts model layer bridging `AddressBook.framework`. |
| `CoreDuet.framework` | 1 | 15 | 7 | 1 | Tier 3 — Daemon / Kernel / Hardware | Requires `coreduetd` / Duet telemetry daemon introduced in 10.10. |
| `CoreDuetAdmissionControlLog.framework` | 1 | 11 | 3 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires `coreduetd` / Duet telemetry daemon introduced in 10.10. |
| `CoreDuetDaemonProtocol.framework` | 1 | 15 | 7 | 1 | Tier 3 — Daemon / Kernel / Hardware | Requires OS X 10.10 system daemon absent on Mavericks. |
| `CoreDuetDataModel.framework` | 1 | 56 | 28 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires `coreduetd` / Duet telemetry daemon introduced in 10.10. |
| `CoreDuetDataParity.framework` | 1 | 2 | 1 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires `coreduetd` / Duet telemetry daemon introduced in 10.10. |
| `CoreDuetDebugLogging.framework` | 1 | 2 | 1 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires `coreduetd` / Duet telemetry daemon introduced in 10.10. |
| `CoreDuetStatistics.framework` | 1 | 4 | 2 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires `coreduetd` / Duet telemetry daemon introduced in 10.10. |
| `CorePrediction.framework` | 1 | 558 | 6 | 457 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `CoreSpectrum.framework` | 1 | 337 | 111 | 12 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `CoreWiFi.framework` | 1 | 1,485 | 44 | 291 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `DataSourceManagement.framework` | 1 | 28 | 12 | 2 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `FMF.framework` | 1 | 18 | 10 | 2 | Tier 3 — Daemon / Kernel / Hardware | Requires Find My Friends Yosemite server/daemon stack. |
| `FMFUI.framework` | 1 | 3 | 3 | 0 | Tier 3 — Daemon / Kernel / Hardware | Requires Find My Friends Yosemite server/daemon stack. |
| `FTAWD.framework` | 1 | 28 | 0 | 28 | Tier 3 — Daemon / Kernel / Hardware | FaceTime Apple Wireless Diagnostics telemetry. |
| `FamilyCircle.framework` | 1 | 33 | 15 | 1 | Tier 3 — Daemon / Kernel / Hardware | Requires Family Sharing Yosemite daemon/server infrastructure. |
| `FamilyNotification.framework` | 1 | 9 | 3 | 1 | Tier 3 — Daemon / Kernel / Hardware | Requires Family Sharing Yosemite daemon/server infrastructure. |
| `FileProvider.framework` | 1 | 18 | 1 | 14 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `FindMyDevice.framework` | 1 | 23 | 4 | 0 | Tier 2 — Replaces AOSNotification | Absorbed 4 symbols from removed 10.9 `AOSNotification.framework`; requires daemon. |
| `GameCenterFoundation.framework` | 1 | 667 | 139 | 42 | Tier 2 — Split from GameKit | Absorbed 365 symbols removed from 10.9 `GameKit.framework`; networking requires `gamed`. |
| `GameCenterPrivateUIMac.framework` | 1 | 698 | 280 | 8 | Tier 2 — Split from GameKit | Absorbed 59 symbols removed from 10.9 `GameKit.framework`. |
| `GameCenterUI.framework` | 1 | 187 | 46 | 16 | Tier 2 — Split from GameKit | Absorbed 107 symbols removed from 10.9 `GameKit.framework`. |
| `JavaScriptAppleEvents.framework` | 1 | 213 | 58 | 73 | Tier 1 — Scripting | JavaScript for Automation (JXA) runtime over OSA/AppleEvents. |
| `JavaScriptOSA.framework` | 1 | 7 | 3 | 1 | Tier 1 — Scripting | OSA component bridging JavaScriptCore to Open Scripting Architecture. |
| `LanguageModeling.framework` | 1 | 82 | 0 | 55 | Tier 1 — Userspace NLP | Lexicon/language modeling library used by AppKit/CoreNLP. |
| `MFiAuthentication.framework` | 1 | 212 | 0 | 15 | Tier 3 — Daemon / Kernel / Hardware | Requires MFi hardware authentication coprocessor/kernel support. |
| `MapsSupport.framework` | 1 | 43 | 11 | 15 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `Netrb.framework` | 1 | 37 | 0 | 20 | Tier 3 — Daemon / Kernel / Hardware | Requires 10.10 kernel/daemon network bridge (`netrb`). |
| `NyxAudioAnalysis.framework` | 1 | 12 | 0 | 12 | Tier 2 — Audio DSP | Audio BPM/energy/analysis DSP library. |
| `OSInstaller.framework` | 1 | 218 | 22 | 84 | Tier 2 — Split from OSInstall | Absorbed 102 symbols removed from 10.9 `Install.framework/Frameworks/OSInstall.framework`. |
| `Parsec.framework` | 1 | 849 | 46 | 93 | Tier 3 — Daemon / Kernel / Hardware | Requires Yosemite Spotlight Suggestions (`parsecd`) server API; contains statically linked FairPlay symbols. |
| `ParsecUI.framework` | 1 | 182 | 64 | 31 | Tier 3 — Daemon / Kernel / Hardware | Requires Yosemite Spotlight Suggestions (`parsecd`) server API; contains statically linked FairPlay symbols. |
| `PersistentConnection.framework` | 1 | 132 | 6 | 14 | Tier 3 — System / Private Apple Service | Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service). |
| `PhotoLibrary.framework` | 2 | 47 | 13 | 11 | Tier 2 — Photos Framework | Yosemite Photos app integration library. |
| `PhotoLibraryPrivate.framework` | 20 | 12,681 | 2,561 | 842 | Tier 2 — Photos Framework | Large Photos internal suite (includes `UXKit`, `PhotoFoundation`, `MediaConversionService`, etc.). |
| `PlugInKit.framework` | 1 | 139 | 13 | 8 | Tier 1 — High Priority (FCP Blocker) | Extension discovery & host/service protocol framework; directly blocks Final Cut Pro Trial 10.2.3 via ProAppsFxSupport (`_PKProtocolAttribute`, `PKHost`). |
| `ProtectedCloudStorage.framework` | 1 | 492 | 0 | 352 | Tier 3 — Daemon / Kernel / Hardware | Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure. |
| `Quagga.framework` | 1 | 65 | 0 | 21 | Tier 2 — Image/Barcode | Barcode/QR decoding engine (partial CoreImage/ImageIO subset only). |
| `StorageKit.framework` | 1 | 88 | 11 | 19 | Tier 2 — DiskArbitration Wrapper | Higher-level disk/partition manager wrapping DiskArbitration/CoreStorage. |
| `StoreFoundation.framework` | 1 | 625 | 58 | 53 | Tier 2 — Split from CommerceKit | Absorbed 516 symbols removed from 10.9 `CommerceKit.framework`. |
| `SystemAdministrationInterface.framework` | 1 | 6 | 3 | 0 | Tier 2 — Split from SystemAdministration | Absorbed 2 symbols removed from 10.9 `SystemAdministration.framework`. |
| `TelephonyUtilities.framework` | 1 | 266 | 25 | 50 | Tier 3 — Daemon / Kernel / Hardware | Requires Continuity / iPhone Cellular Calls (`callservicesd`). |
| `TimeMachine.framework` | 1 | 351 | 45 | 80 | Tier 2 — System Utility | Time Machine client UI/API helpers. |
| `ToneKit.framework` | 1 | 40 | 20 | 0 | Tier 1 — AppKit UI | UI wrapper over ToneLibrary for ringtone/alert selection. |
| `ToneLibrary.framework` | 1 | 50 | 8 | 10 | Tier 1 — Media Metadata | Tone identifier/picker metadata model (lightweight userspace subset possible). |
| `UIFoundation.framework` | 1 | 780 | 71 | 34 | Tier 1 — Re-export / Split Bridge | Split from OS X 10.9 `AppKit.framework` (734 matching removed AppKit symbols). Prime `LC_REEXPORT_DYLIB` shim candidate. |
| `WirelessDiagnostics.framework` | 23 | 12,902 | 145 | 7,609 | Tier 3 — Daemon / Kernel / Hardware | Requires 10.10 AWDL/BLE/airportd Continuity kernel/daemon stack. |
| `WirelessProximity.framework` | 1 | 46 | 9 | 5 | Tier 3 — Daemon / Kernel / Hardware | Requires 10.10 AWDL/BLE/airportd Continuity kernel/daemon stack. |
| `XprotectFramework.framework` | 1 | 37 | 4 | 0 | Tier 3 — Daemon / Kernel / Hardware | System malware signature framework. |
| `acfs.framework` | 1 | 63 | 0 | 55 | Tier 3 — Daemon / Kernel / Hardware | Requires Xsan / Apple Cluster File System kernel driver. |
| `kperfdata.framework` | 1 | 40 | 0 | 40 | Tier 3 — Daemon / Kernel / Hardware | Requires 10.10 XNU `kperf` kernel tracing ABI. |
| `vCard.framework` | 1 | 391 | 63 | 0 | Tier 1 — Pure Data Serialization | vCard parsing/serialization; mostly Foundation/CoreFoundation userspace logic. |

## Added Nested Subframeworks Under Existing 10.9 PrivateFrameworks

| Parent Framework | Stub Path | Symbols | ObjC Classes | C Functions | Compat / Curr Version |
| --- | --- | ---: | ---: | ---: | --- |
| `CalendarAgent.framework` | `CalendarAgent.framework/Executables/CalendarAgent` | 0 | 0 | 0 | ` / ` |
| `CoreSymbolication.framework` | `CoreSymbolication.framework/Versions/A/Resources/libCoreSymbolicationLTO.dylib` | 4 | 0 | 4 | `1.0.0 / 57020.1.0` |
| `Slideshows.framework` | `Slideshows.framework/Versions/A/Frameworks/OpusFoundation.framework/Versions/A/OpusFoundation` | 182 | 43 | 45 | `1.0.0 / 1.0.0` |
| `Slideshows.framework` | `Slideshows.framework/Versions/A/Frameworks/OpusKit.framework/Versions/A/OpusKit` | 491 | 169 | 1 | `1.0.0 / 1.0.0` |
| `SpeechObjects.framework` | `SpeechObjects.framework/Versions/A/Frameworks/DictationFeedbackServices.framework/Versions/A/DictationFeedbackServices` | 14 | 0 | 8 | `1.0.0 / 1.0.0` |

## Detailed Per-Framework Breakdown (All 78 Added Top-Level Frameworks)

### `ACDEClient.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `ACDEClient.framework/Versions/A/ACDEClient` (`1.0.0 / 1.0.0`, **170** symbols: 56 classes, 12 functions, 2 text consts, 11 data consts, 33 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/ACDEClient.framework/Versions/A/ACDEClient`
  - **ObjC classes:** `ACC2SVController`, `ACC2SVTrustedDeviceObject`, `ACD2SVAuthenticationUIController`, `ACDAppIconView`, `ACDBaseViewController`, `ACDDeviceListViewController`, `ACDEAppleConnect`, `ACDEAppleConnectImpl`, `ACDEAppleConnectImplComponents`, `ACDEAuthenticationRequestImpl`, `ACDEAuthenticationResponseImpl`, `ACDECertificateStoragePolicy`, `ACDELocalization`, `ACDERequest`, `ACDETicketManager`, `ACDExternalAppleConnectPreferences`, `ACDExternalEnvironmentPreferences`, `ACDSignInViewController`, `ACDStateManager`, `ACDSystemInfo` *(+36 more)*
  - **Functions:** `_ACFErrorCreateWithNotifyStatus`, `_ACFLogImpl`, `_ACFLogImplASL`, `_ACFLogImplStandard`, `_ACFLogSettingsGetLevelName`, `_ACFMakeRandomData`, `_ACFMakeRandomString`, `_ACFProfileCurrentTime`, `_ACFSecUtilsDeriveKeyFromPassword`, `_ACFSysConfigGetIPAddress`, `_ACMStringByAddingPercentEscapesForHTTPUsingEncoding`, `_ACMURLGetForURL`
  - **Constants:** `_kACMAppleConnectURLScheme`, `_kACMSSOKeyRecentAuthenticationDate`, `_kACMSSOKeyRecentUnlockDate`, `_kACMTokenVersion`, `_kAcceptanceTestRealm`, `_kAppleConnectExternalDesktopErrorDomain`, `_kAppleConnectMobileErrorDomain`, `_kHTTPServerErrorDomain`, `_kOldAcceptanceTestRealm`, `_kProductionRealm`, `_kSecAccessGroupsString`

### `AOSAccountsLite.framework`
- **Tier:** Tier 2 — Lightweight Account
- **Notes:** Lightweight iCloud account helpers.
- **Stub:** `AOSAccountsLite.framework/Versions/A/AOSAccountsLite` (`1.0.0 / 1.8.42`, **14** symbols: 1 classes, 10 functions, 2 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AOSAccountsLite.framework/Versions/A/AOSAccountsLite`
  - **ObjC classes:** `AOSAccountLite`
  - **Functions:** `_MMLAccountCopyProperty`, `_MMLAccountIsVetted`, `_MMLAccountLogin`, `_MMLCopyLoggedInAccount`, `_MMLCopyMailActivationInfo`, `_MMLServiceCopyProperty`, `__copyBagAccountProperty`, `__copyBagServiceProperty`, `__getBag`, `__useFullAOSAccounts`

### `AOSUILite.framework`
- **Tier:** Tier 2 — Lightweight UI
- **Notes:** Lightweight Apple ID / iCloud UI helpers.
- **Stub:** `AOSUILite.framework/Versions/A/AOSUILite` (`1.0.0 / 360.91.0`, **107** symbols: 11 classes, 29 functions, 2 text consts, 48 data consts, 6 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AOSUILite.framework/Versions/A/AOSUILite`
  - **Matching removed 10.9 private symbols:** {'CommerceKit.framework/Versions/A/CommerceKit': 1}
  - **ObjC classes:** `MMAlert`, `MMDateFormatter`, `MMDeviceInfo`, `MMJSDialog`, `MMJSDialogController`, `MMMBWebKitViewController`, `MMModalDialog`, `MMNetworkReachability`, `MMURLRequestFactory`, `MMUtilities`, `MMWebKitController`
  - **Functions:** `_AddGlobalObject`, `_CallJSFunctionWithParameters`, `_EvaluateJavaScript`, `_GetKeybagHWInfo`, `_JSCopyStringValue`, `_JSValueFromNSString`, `_JSValueRefsAreEqual`, `_MMBeginAlertSheet`, `_MMBeginModalDialog`, `_MMJSDialogClass`, `_NSObjectFromJSValue`, `_NSStringFromJSString`, `_NSStringFromJSValue`, `_Shared_JS_Logger`, `_Shared_JS_ShowConfirmDialogWithMessage` *(+14 more)*
  - **Constants (sample):** `_MMAOSSafariKeychainData`, `_MMAlertInvalidParameterException`, `_MMUtilitiesEnergySaverPath`, `_MMUtilitiesInternetAccountsPrefPath`, `_MMUtilitiesParentalControlsPrefPath`, `_MMUtilitiesPhotosAppBundleIdentifier`, `_MMUtilitiesSecurityPrefPath`, `_MMUtilitiesSharingPrefPath`, `_MMUtilitiesSoftwareUpdateBundleIdentifier`, `_MMUtilitiesiCloudPrefPath`, `__unknownErrorShowing`, `_addressBookBundleIdentifier`, `_iCalBundleIdentifier`, `_iphotoBundleIdentifier`, `_kAOSUIDialogImageBTMM` *(+33 more)*

### `AccountPolicy.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `AccountPolicy.framework/Frameworks/CFAccountPolicy.framework/Versions/A/CFAccountPolicy` (`1.0.0 / 1.0.0`, **60** symbols: 0 classes, 13 functions, 2 text consts, 45 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AccountPolicy.framework/Frameworks/CFAccountPolicy.framework/Versions/A/CFAccountPolicy`
  - **Functions:** `_APAttributesUsedByPolicies`, `_APAuthenticationAllowed`, `_APCategoryAndIdentifierForLegacyPolicyName`, `_APInvalidateCacheForPolicySet`, `_APLegacyPoliciesWithPolicySet`, `_APPasswordChangeAllowed`, `_APPolicySetWithLegacyPolicies`, `_APSecondsUntilAuthenticationExpiration`, `_APSecondsUntilPasswordExpiration`, `_APWillAuthenticationsExpire`, `_APWillPasswordExpire`, `__APAutoreleasePoolAlloc`, `__APAutoreleasePoolRelease`
  - **Constants (sample):** `_kAPAttributeConsecutiveCharacters`, `_kAPAttributeCreationTime`, `_kAPAttributeCurrentDate`, `_kAPAttributeCurrentDayOfWeek`, `_kAPAttributeCurrentTime`, `_kAPAttributeCurrentTimeOfDay`, `_kAPAttributeDaysUntilExpiration`, `_kAPAttributeEnableAtTimeOfDay`, `_kAPAttributeEnableOnDate`, `_kAPAttributeEnableOnDayOfWeek`, `_kAPAttributeExpiresAtTimeOfDay`, `_kAPAttributeExpiresEveryNDays`, `_kAPAttributeExpiresOnDate`, `_kAPAttributeExpiresOnDayOfWeek`, `_kAPAttributeFailedAuthentications` *(+30 more)*
- **Stub:** `AccountPolicy.framework/Versions/A/AccountPolicy` (`1.0.0 / 1.0.0`, **19** symbols: 3 classes, 1 functions, 0 text consts, 12 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AccountPolicy.framework/Versions/A/AccountPolicy`
  - **Re-exports:** `/System/Library/PrivateFrameworks/AccountPolicy.framework/Frameworks/CFAccountPolicy.framework/Versions/A/CFAccountPolicy`
  - **ObjC classes:** `APMessage`, `APPolicyRequest`, `AccountPolicy`
  - **Functions:** `_APCreateError`
  - **Constants:** `_kAPErrorDomain`, `_kAPHelperName`, `_kAPMessageDataKeyCacheContents`, `_kAPMessageDataKeyExpiresIn`, `_kAPMessageDataKeyFailureReason`, `_kAPMessageDataKeyLoggingLevel`, `_kAPMessageDataKeyPoliciesNeeded`, `_kAPMessageDataKeyPolicyCategory`, `_kAPMessageDataKeyPolicyParameters`, `_kAPMessageDataKeyPolicySetGUID`, `_kAPMessageDataKeyRecordInfo`, `_kAPMessageDataKeyResultCode`

### `AirPlaySupport.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires 10.10 AirPlay/CoreUtils transport daemon.
- **Stub:** `AirPlaySupport.framework/Versions/A/AirPlaySupport` (`1.0.0 / 1.0.0`, **399** symbols: 0 classes, 393 functions, 0 text consts, 6 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AirPlaySupport.framework/Versions/A/AirPlaySupport`
  - **Functions:** `_APSAsyncConnection_ConnectSync`, `_APSAsyncConnection_ConnectSyncEx`, `_APSAudioSessionCopyLatencies`, `_APSAudioSessionEnsureSetup`, `_APSAudioSessionEnsureTornDown`, `_APSAudioSessionGetSupportedInputFormats`, `_APSAudioSessionGetSupportedOutputFormats`, `_APSAudioSessionSetEventHandler`, `_APSAudioStreamCreate`, `_APSAudioStreamGetTypeID`, `_APSAudioStreamGetVolume`, `_APSAudioStreamPrepare`, `_APSAudioStreamRampVolume`, `_APSAudioStreamSetInputCallback`, `_APSAudioStreamSetOutputCallback` *(+378 more)*
  - **Constants:** `_gAPSArgC`, `_gAPSArgI`, `_gAPSArgV`, `_gAPSExitCode`, `_gAPSProgramLongName`, `_gAPSProgramName`

### `AmbientDisplay.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Display hardware/ICC ambient light control daemon.
- **Stub:** `AmbientDisplay.framework/Versions/A/AmbientDisplay` (`1.0.0 / 1.0.0`, **83** symbols: 1 classes, 63 functions, 0 text consts, 3 data consts, 15 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AmbientDisplay.framework/Versions/A/AmbientDisplay`
  - **ObjC classes:** `DeviceGammaContext`
  - **Functions:** `_AMBDCreateIntentionContext`, `_AMBDDestroyIntentionContext`, `_AMBDLerpLUTinContext`, `_AMBDLogMessage`, `_AMBDShowUI`, `_AMBDStoreIntentionToContext`, `_AMBDTest`, `_AMBDWarpLUTbasedOnIntentionInContext`, `_AMBDapplyIntentionFromPreferences`, `_AMBDcalculateBlackPointBasedOnParameters`, `_AMBDcanEnableCompensation`, `_AMBDcopyLUT`, `_AMBDcopyUserIntentionForDisplay`, `_AMBDgetCompensationState`, `_AMBDinitiate` *(+48 more)*
  - **Constants:** `_CGSIsAmbientDisplayEnabledPtr`, `_CGSSetDisplayIntentionPtr`, `_CGSSetDisplayIntentionWiperPtr`

### `AnnotationKit.framework`
- **Tier:** Tier 1 — AppKit UI
- **Notes:** Markup/annotation UI controllers and canvas rendering introduced for Yosemite Preview/Mail.
- **Stub:** `AnnotationKit.framework/Versions/A/AnnotationKit` (`1.0.0 / 1.0.0`, **542** symbols: 170 classes, 144 functions, 8 text consts, 14 data consts, 36 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AnnotationKit.framework/Versions/A/AnnotationKit`
  - **ObjC classes:** `AKActionController`, `AKAdornmentLayer`, `AKAlignedItem`, `AKAlignmentGuide`, `AKAlignmentGuideController`, `AKAlignmentGuideLineLayer`, `AKAlternateHandleLayer`, `AKAnnotation`, `AKAnnotationEventHandler`, `AKAnnotationEventHandler_Mac`, `AKAnnotationLayer`, `AKAnnotationPointOfInterestHelper`, `AKAnnotationRenderer`, `AKAnnotationRendererUtilities`, `AKArrowAnnotation`, `AKArrowAnnotationEventHandler_Mac`, `AKArrowAnnotationRenderer`, `AKArrowShapeAnnotation`, `AKArrowShapeAnnotationEventHandler_Mac`, `AKArrowShapeAnnotationRenderer` *(+150 more)*
  - **Functions:** `_AKDrawGradientPattern`, `_AKLog`, `_CGPointWithTSDDoublePoint`, `_TSDAddPoints`, `_TSDAddSizes`, `_TSDAliasRound`, `_TSDAliasRoundedPoint`, `_TSDAliasRoundedRectForScale`, `_TSDAngleFromDelta`, `_TSDAveragePoints`, `_TSDBSplineToBezier`, `_TSDBezierToBSpline`, `_TSDCeilSize`, `_TSDCenterOfRect`, `_TSDCenterRectOverRect` *(+129 more)*
  - **Constants:** `_AKAdornmentZPositionOffset`, `_AKAlignmentGuideLayerLineWidth`, `_AKBezelFreeButtonDragEndedNotification`, `_AKBoxLayerBorderWidth`, `_AKControllerWillTeardownNotification`, `_AKCopyPasteItemUTI`, `_AKDetectorMode`, `_AKDragShapeItemUTI`, `_AKEllipseLayerBorderWidth`, `_AKFormFeatureFlags`, `_AKGridViewSelectionIndexesContext`, `_AKPointOfInterestRadius_Handle_Alternate`, `_AKPointOfInterestSize_Handle`, `_AKVerticalEdgeClassification`

### `AppleIDAuthSupport.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `AppleIDAuthSupport.framework/Versions/A/AppleIDAuthSupport` (`1.0.0 / 28.1.3`, **49** symbols: 0 classes, 22 functions, 0 text consts, 27 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AppleIDAuthSupport.framework/Versions/A/AppleIDAuthSupport`
  - **Functions:** `_AppleIDAuthSupportAuthenticate`, `_AppleIDAuthSupportCopyAppToken`, `_AppleIDAuthSupportCopyAppTokens`, `_AppleIDAuthSupportCopyAppTokensOptions`, `_AppleIDAuthSupportCopyContextAppTokens`, `_AppleIDAuthSupportCopyProvidedData`, `_AppleIDAuthSupportCopySessionKey`, `_AppleIDAuthSupportCopyString`, `_AppleIDAuthSupportCopyToken`, `_AppleIDAuthSupportCreate`, `_AppleIDAuthSupportCreateVerifier`, `_AppleIDAuthSupportDeterministicRandomCreate`, `_AppleIDAuthSupportGetOption`, `_AppleIDAuthSupportGetTypeID`, `_AppleIDAuthSupportIsDone` *(+7 more)*
  - **Constants (sample):** `_kAppleIDAuthSupportActionData`, `_kAppleIDAuthSupportAlternateDSID`, `_kAppleIDAuthSupportApplication`, `_kAppleIDAuthSupportClientProvidedData`, `_kAppleIDAuthSupportCookie`, `_kAppleIDAuthSupportDisregardChannelBindings`, `_kAppleIDAuthSupportDuration`, `_kAppleIDAuthSupportErrorActionDelayInSeconds`, `_kAppleIDAuthSupportErrorActionRestartInSeconds`, `_kAppleIDAuthSupportErrorOverrideAction`, `_kAppleIDAuthSupportErrorOverrideValue`, `_kAppleIDAuthSupportErrorResponseCode`, `_kAppleIDAuthSupportGsIdmsSessionKey`, `_kAppleIDAuthSupportGsIdmsToken`, `_kAppleIDAuthSupportPBKDFIterations` *(+12 more)*

### `AppleIDSSOAuthentication.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `AppleIDSSOAuthentication.framework/Versions/A/AppleIDSSOAuthentication` (`1.0.0 / 1.0.0`, **9** symbols: 0 classes, 0 functions, 0 text consts, 9 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AppleIDSSOAuthentication.framework/Versions/A/AppleIDSSOAuthentication`
  - **Constants:** `_AppleIDAuthenticationAppleIDSettingsTokenIdentifier`, `_AppleIDAuthenticationServicesKey`, `_AppleIDAuthenticationiCloudSettingsTokenIdentifier`, `_kAlternateDSIDKey`, `_kDSIDKey`, `_kDeviceProvisioningMIDKey`, `_kDeviceProvisioningOTPKey`, `_kiCloudPersonIDKey`, `_kiCloudPrimaryAccountKey`

### `AppleJPEG.framework`
- **Tier:** Tier 2 — Codec Library
- **Notes:** Hardware/software JPEG codec library (may be wrapped over ImageIO for subset).
- **Stub:** `AppleJPEG.framework/Versions/A/AppleJPEG` (`1.0.0 / 1.0.0`, **82** symbols: 0 classes, 71 functions, 0 text consts, 11 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AppleJPEG.framework/Versions/A/AppleJPEG`
  - **Functions:** `_AJCreateResizedJPEGFromData`, `_AJCreateResizedJPEGFromURL`, `_AJReducerCloseSource`, `_AJReducerCreate`, `_AJReducerDestinationBytesWritten`, `_AJReducerGetAPIVersionNumber`, `_AJReducerIsDataPacked`, `_AJReducerIsFilePacked`, `_AJReducerIsSourcePacked`, `_AJReducerOpenSourceData`, `_AJReducerOpenSourceURL`, `_AJReducerPackToData`, `_AJReducerPackToURL`, `_AJReducerRelease`, `_AJReducerSourceUnpackedFileSize` *(+56 more)*
  - **Constants:** `_kAJReducerCompressionMethodAdaptiveArithmetic`, `_kAJReducerCompressionMethodKey`, `_kAJReducerCompressionMethodSemistaticArithmetic`, `_kAJReducerDoNotOverwriteOutputFileKey`, `_kAJResizeAspectRatioFill`, `_kAJResizeAspectRatioFit`, `_kAJResizeAspectRatioIgnore`, `_kAJResizeAspectRatioKey`, `_kAJResizeMethodHardware`, `_kAJResizeMethodKey`, `_kAJResizeMethodSoftware`

### `AppleShareClientCore.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `AppleShareClientCore.framework/Versions/A/AppleShareClientCore` (`1.0.0 / 1.0.0`, **158** symbols: 0 classes, 154 functions, 1 text consts, 3 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AppleShareClientCore.framework/Versions/A/AppleShareClientCore`
  - **Functions:** `_AFPCopyPString`, `_AFPCopyPtoCString`, `_AFPGetTagFromBuffer`, `_AFPHexDump`, `_AFPLoadModules`, `_AFPLogToMessageTracer`, `_AFPMountURL`, `_AFPResolveDNS`, `_DSCloseSession`, `_DSCommand`, `_DSGetParms`, `_DSGetSessionInfo`, `_DSGetStatus`, `_DSMountVolume`, `_DSOpenSession` *(+139 more)*
  - **Constants:** `__ZN11TUAMHandler15fCurrentHandlerE`, `__ZTI11TUAMHandler`, `__ZTV11TUAMHandler`

### `AppleVPA.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Hardware video processing accelerator driver/framework.
- **Stub:** `AppleVPA.framework/Versions/A/AppleVPA` (`1.0.0 / 1.0.0`, **12** symbols: 0 classes, 12 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AppleVPA.framework/Versions/A/AppleVPA`
  - **Functions:** `_VPA_CreateMediaAcceleratorInterface`, `_VPA_HWJPEG_CreateDestIOSurface`, `_VPA_HWJPEG_DecodeSessionCreate`, `_VPA_HWJPEG_DecodeSessionGetTypeID`, `_VPA_HWJPEG_GetAccelerationAvailability`, `_VPA_HWJPEG_GetImageInfo`, `_VPA_HWJPEG_GetProperty`, `_VPA_HWJPEG_SetProperty`, `_VPA_HWJPEG_TransferImageAsync`, `_VPA_HWJPEG_TransferImageSync`, `_VPA_HWJPEG_WaitForAsyncTransfers`, `_VPA_NR_CreateAcceleratorInterface`

### `AskPermission.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Family Sharing `askpermissiond` daemon.
- **Stub:** `AskPermission.framework/Versions/A/AskPermission` (`1.0.0 / 1.0.0`, **43** symbols: 4 classes, 4 functions, 0 text consts, 31 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/AskPermission.framework/Versions/A/AskPermission`
  - **ObjC classes:** `PRLogging`, `PRRequest`, `PRRequestQueue`, `PRUIHelper`
  - **Functions:** `_PRCurrentRegionIsUS`, `_PRFrameworkBundle`, `_PRLocalizedString`, `_PRLog`
  - **Constants (sample):** `_KPRRequestInfoStoreSalableParent`, `_kPRRequestInfoStoreAdamID`, `_kPRRequestInfoStoreApprovalStatus`, `_kPRRequestInfoStoreApprovalWindowHeight`, `_kPRRequestInfoStoreApprovalWindowWidth`, `_kPRRequestInfoStoreApproveButtonTitle`, `_kPRRequestInfoStoreApprovedMessageString`, `_kPRRequestInfoStoreApproverDSID`, `_kPRRequestInfoStoreBuyParams`, `_kPRRequestInfoStoreDeclineButtonTitle`, `_kPRRequestInfoStoreDeclinedMessageString`, `_kPRRequestInfoStoreItemPrice`, `_kPRRequestInfoStoreParentSalableLocalizedName`, `_kPRRequestInfoStorePreviewURL`, `_kPRRequestInfoStorePriceString` *(+16 more)*

### `BatteryUIKit.framework`
- **Tier:** Tier 2 — Menu Extra UI
- **Notes:** Battery menu-bar UI helper library.
- **Stub:** `BatteryUIKit.framework/Versions/A/BatteryUIKit` (`1.0.0 / 1.0.0`, **22** symbols: 4 classes, 1 functions, 2 text consts, 0 data consts, 11 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/BatteryUIKit.framework/Versions/A/BatteryUIKit`
  - **ObjC classes:** `BUIBatteryObserver`, `BUIImage`, `BUIPowerSource`, `BUIViewController`
  - **Functions:** `_NSStringFromPowerSource`

### `CPMLBestShim.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** CorePowerManagement / thermal telemetry shim.
- **Stub:** `CPMLBestShim.framework/Versions/A/CPMLBestShim` (`1.0.0 / 1.0.0`, **38** symbols: 4 classes, 0 functions, 0 text consts, 30 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CPMLBestShim.framework/Versions/A/CPMLBestShim`
  - **ObjC classes:** `CPMLBestAppShim`, `CPMLBestBadgeShim`, `CPMLBestShim`, `CPMLBestShimContext`
  - **Constants (sample):** `_kCPMLAppTitle`, `_kCPMLAppType`, `_kCPMLAppUsageTime`, `_kCPMLBTCondition`, `_kCPMLBundleID`, `_kCPMLChangeCount`, `_kCPMLCondfidence`, `_kCPMLConfidence`, `_kCPMLConnectStatus`, `_kCPMLDeviceType`, `_kCPMLEmergenceHalfLife`, `_kCPMLEmergenceTime`, `_kCPMLEventSunrise`, `_kCPMLEventSunset`, `_kCPMLEventTime` *(+15 more)*

### `CacheDelete.framework`
- **Tier:** Tier 2 — System Service
- **Notes:** Client API for `deleted` daemon cache purging; safe no-op/zero-purge client possible.
- **Stub:** `CacheDelete.framework/Versions/A/CacheDelete` (`1.0.0 / 1.0.0`, **33** symbols: 3 classes, 21 functions, 0 text consts, 0 data consts, 6 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CacheDelete.framework/Versions/A/CacheDelete`
  - **ObjC classes:** `CDService`, `CacheDeleteListener`, `CacheDeleteServiceListener`
  - **Functions:** `_CacheDeleteCancelPurge`, `_CacheDeleteCopyItemizedPurgeableSpace`, `_CacheDeleteCopyItemizedPurgeableSpaceWithInfo`, `_CacheDeleteCopyPurgeableSpaceWithInfo`, `_CacheDeletePurgeSpace`, `_CacheDeletePurgeSpaceWithInfo`, `_CacheDeletePurgeableSpace`, `_CacheDeleteRegisterCallbacks`, `_CacheDeleteRegisterCallbacksForProcess`, `_CacheDeleteRegisterInfoCallbacks`, `_CacheDeleteRegisterInfoCallbacksForProcess`, `_CallCacheD`, `_CallService`, `_connectionIsEntitled`, `_dmlog` *(+6 more)*

### `CalendarUIKit.framework`
- **Tier:** Tier 1 — AppKit/EventKit UI
- **Notes:** Calendar UI helpers and date/event formatting utilities.
- **Stub:** `CalendarUIKit.framework/Versions/A/CalendarUIKit` (`1.0.0 / 66.0.0`, **42** symbols: 17 classes, 4 functions, 0 text consts, 4 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CalendarUIKit.framework/Versions/A/CalendarUIKit`
  - **ObjC classes:** `CUIKAttendeeDescriptionGenerator`, `CUIKAttendeeHeuristics`, `CUIKDateStrings`, `CUIKEventDescriptionGenerator`, `CUIKEventHeuristics`, `CUIKRecurrenceRuleDescriptionGenerator`, `CUIKSingleDayTimelineLayout`, `CUIKSingleDayTimelineLayoutPartition`, `CUIKSingleDayTimelineOccurrenceBucket`, `CUIKUserActivity`, `CUIKUserActivityCalendarDate`, `CUIKUserActivityCalendarEvent`, `CUIKUserActivityRemindersListCategory`, `CUIKUserActivityRemindersListDate`, `CUIKUserActivityRemindersListScheduled`, `CUIKUserActivityRemindersListSharedInvitation`, `CUIKUserActivityWithSource`
  - **Functions:** `_CUIKBundle`, `_CUIKLog`, `_CUIKParticipantDisplaySort`, `_CUIKShouldLog`
  - **Constants:** `_CUIKEventDescriptionWasInvalidatedNotification`, `_CUIKNS_Continuity_Log`, `_CUIKNS_DateStrings_Log`, `_CUIKNS_Log`

### `CallHistory.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Continuity / FaceTime call history daemon (`CallHistorySyncHelper`).
- **Stub:** `CallHistory.framework/Versions/A/CallHistory` (`1.0.0 / 2.0.0`, **187** symbols: 28 classes, 13 functions, 21 text consts, 83 data consts, 14 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CallHistory.framework/Versions/A/CallHistory`
  - **ObjC classes:** `AWDLogger`, `CHLogger`, `CHManager`, `CHMigrationPolicy`, `CHMigrator`, `CHPhoneBookOSXManager`, `CHPhoneNumber`, `CHPluginHelper`, `CHRecentCall`, `CHSharedAddressBook`, `CHSynchronizable`, `CHSynchronizedLoggable`, `CallDBManager`, `CallDBMigrator`, `CallDBProperties`, `CallFingerprint`, `CallHistoryDBClientHandle`, `CallHistoryDBHandle`, `CallRecord`, `DBHandleManager` *(+8 more)*
  - **Functions:** `_createDirectoryAtPath`, `_createLogDirectoryAtPath`, `_decryptUserData`, `_encryptUserData`, `_getCurrentLocale`, `_getDBLocationForFrameworkClient`, `_getDBLocationForSyncHelper`, `_getDataStoreName`, `_getLoggedInUserName`, `_getOperatingSystemVersion`, `_isCarrierBuild`, `_isInternalBuild`, `_notifyClientsOfEvent`
  - **Constants (sample):** `_kABRecordInfoNotFound`, `_kCHABCacheABMultiValueIdKey`, `_kCHABCacheABRecordIdKey`, `_kCHABCacheABRecordRefKey`, `_kCHABCacheCallerIdKey`, `_kCHBytesOfDataUsedKey`, `_kCHCallOccurrenceCallStatusKey`, `_kCHCallOccurrenceCallTypeKey`, `_kCHCallOccurrenceDataUsageKey`, `_kCHCallOccurrenceDateKey`, `_kCHCallOccurrenceDurationKey`, `_kCHCallOccurrenceUniqueIdKey`, `_kCHCallStatusKey`, `_kCHCallTypeKey`, `_kCHCallerIdAvailability` *(+68 more)*

### `CloudDocs.framework`
- **Tier:** Tier 2 — Librarian Replacement
- **Notes:** Replaced 10.9 `Librarian.framework` (33 matching symbols); client API requires `bird` daemon for real iCloud Drive sync.
- **Stub:** `CloudDocs.framework/Versions/A/CloudDocs` (`0.0.0 / 321.6.0`, **340** symbols: 20 classes, 157 functions, 0 text consts, 84 data consts, 59 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudDocs.framework/Versions/A/CloudDocs`
  - **Matching removed 10.9 private symbols:** {'Librarian.framework/Versions/A/Librarian': 33}
  - **ObjC classes:** `BRAccount`, `BRContainer`, `BRContainersMonitor`, `BRDaemonConnection`, `BRListNonLocalVersionsOperation`, `BRNonLocalVersion`, `BRNotificationQueue`, `BROperation`, `BRQueryItem`, `BRReachabilityMonitor`, `BRServerInfoRecordInfo`, `BRShareCopyAccessTokenOperation`, `BRShareCopyOperation`, `BRShareCopyWebAuthTokenOperation`, `BRShareCopyiWorkShareURLOperation`, `BRShareDestroyOperation`, `BRShareSaveOperation`, `BRTask`, `BRXPCSyncProxy`, `BRZombie`
  - **Functions:** `_BRAppStoreDidInstallAppAtURL`, `_BRBundleDidAccessExternalDocument`, `_BRCFGetAttributeValuesForItem`, `_BRCPrettyPrintBitmap`, `_BRCPrettyPrintEnum`, `_BRCXPCInterface`, `_BRCXPCTokenInterface`, `_BRCloudDocsCanBeEnabledForCurrentUser`, `_BRContainerIconCKAssetKeyForName`, `_BRContainerIconCKAssetKeys`, `_BRContainerIconNameForCKAssetKey`, `_BRContainerIconNameForSizeAndScale`, `_BRContainerIconScaleForName`, `_BRContainerIconSizeForName`, `_BRCopyBundleIdentifierForURLInContainer` *(+142 more)*
  - **Constants (sample):** `_BRAccountDidCompleteFirstSyncDownKey`, `_BRAccountIsDatabaseFromTheFutureKey`, `_BRAccountIsServiceEnabledKey`, `_BRAccountMigrationStatusKey`, `_BRApplicationInfoHasLocalChanges`, `_BRApplicationInfoHasUbiquitousItems`, `_BRCanForceConflictEntitlement`, `_BRCanGetApplicationInfoEntitlement`, `_BRCanGrantAccessToDocumentEntitlement`, `_BRCanPublishiWorkDocumentEntitlement`, `_BRCanReclaimSpaceEntitlement`, `_BRCloudDocsErrorDomain`, `_BRConflictLosersLastEditorDeviceNameKey`, `_BRConflictLosersLastEditorNameKey`, `_BRContainerCurrentStatusKey` *(+69 more)*

### `CloudDocsDaemon.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires OS X 10.10 system daemon absent on Mavericks.
- **Stub:** `CloudDocsDaemon.framework/Versions/A/CloudDocsDaemon` (`0.0.0 / 321.6.0`, **236** symbols: 40 classes, 12 functions, 0 text consts, 50 data consts, 94 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudDocsDaemon.framework/Versions/A/CloudDocsDaemon`
  - **ObjC classes:** `BRCAccountHandler`, `BRCAccountSession`, `BRCContainerScheduler`, `BRCDaemon`, `BRCFSEventsMonitor`, `BRCFSReader`, `BRCFSWriter`, `BRCFileCoordinator`, `BRCGenerationID`, `BRCItemID`, `BRCItemToPathLookup`, `BRCLocalContainer`, `BRCLocalItem`, `BRCMinHeap`, `BRCPackageChecksummer`, `BRCPackageItem`, `BRCPackageManifestReader`, `BRCPackageManifestWriter`, `BRCPathToItemLookup`, `BRCPrivateServerZone` *(+20 more)*
  - **Functions:** `_BRCItemFieldsPrettyPrint`, `_BRCPrettyPrintBitmapWithContext`, `_BRCPrettyPrintEnumWithContext`, `_BRFieldCKInfoReadFrom`, `_BRFieldFinderTagsReadFrom`, `_BRFieldPkgHeaderReadFrom`, `_BRFieldPkgItemReadFrom`, `_BRFieldPkgLocalItemReadFrom`, `_BRFieldUserIdentityReadFrom`, `_BRFieldXattrBlobReadFrom`, `_BRFieldXattrReadFrom`, `_prettyprintFSEventFlags`
  - **Constants (sample):** `_BRCItemIDDocuments`, `_BRCItemIDRoot`, `_BRCSharingNoOverrideString`, `_kBRCSyncThrottlePredicateFormatKey`, `_kBRCSyncThrottleSupportedPlatformsKey`, `_kBRCSyncThrottlesKey`, `_kBRCThrottleForgetAfter`, `_kBRCThrottleGiveUpAfter`, `_kBRCThrottleStartAfter`, `_kBRCThrottleWaitAtLeast`, `_kBRCThrottleWaitAtMost`, `_kBRCXPCActivityAllowBattery`, `_kBRCXPCActivityDelay`, `_kBRCXPCActivityGracePeriod`, `_kBRCXPCActivityInterval` *(+35 more)*

### `CloudFamilyRestrictions.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure.
- **Stub:** `CloudFamilyRestrictions.framework/Versions/A/CloudFamilyRestrictions` (`1.0.0 / 1.0.0`, **212** symbols: 3 classes, 0 functions, 2 text consts, 204 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudFamilyRestrictions.framework/Versions/A/CloudFamilyRestrictions`
  - **ObjC classes:** `CFRRating`, `CFRRatingProvider`, `CFRRestrictionManagement`
  - **Constants (sample):** `_CFRAllowedContactEmail`, `_CFRAllowedContacts`, `_CFRAppAccessEnabledKey`, `_CFRAppBlackListKey`, `_CFRAppLimitsDomain`, `_CFRAppLimitsOldDomain`, `_CFRAppStoreDomain`, `_CFRAppStoreRestrictPurchaseKey`, `_CFRAppStoreRestrictPurchaseLimitKey`, `_CFRAppWhiteListKey`, `_CFRBurnSupportKey`, `_CFRCameraUsageAllowedKey`, `_CFRCameraUsageDomain`, `_CFRChangePasswordKey`, `_CFRClassicDomain` *(+189 more)*

### `CloudFamilyRestrictionsDaemon.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires OS X 10.10 system daemon absent on Mavericks.
- **Stub:** `CloudFamilyRestrictionsDaemon.framework/Versions/A/CloudFamilyRestrictionsDaemon` (`1.0.0 / 1.0.0`, **214** symbols: 3 classes, 1 functions, 2 text consts, 205 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudFamilyRestrictionsDaemon.framework/Versions/A/CloudFamilyRestrictionsDaemon`
  - **ObjC classes:** `CFRPushManager`, `CFRRestrictionManagementService`, `CFRSettingsDispatcher`
  - **Functions:** `_CFRLog`
  - **Constants (sample):** `_CFRAllowedContactEmail`, `_CFRAllowedContacts`, `_CFRAppAccessEnabledKey`, `_CFRAppBlackListKey`, `_CFRAppLimitsDomain`, `_CFRAppLimitsOldDomain`, `_CFRAppStoreDomain`, `_CFRAppStoreRestrictPurchaseKey`, `_CFRAppStoreRestrictPurchaseLimitKey`, `_CFRAppWhiteListKey`, `_CFRBurnSupportKey`, `_CFRCameraUsageAllowedKey`, `_CFRCameraUsageDomain`, `_CFRChangePasswordKey`, `_CFRClassicDomain` *(+190 more)*

### `CloudKitDaemon.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires OS X 10.10 system daemon absent on Mavericks.
- **Stub:** `CloudKitDaemon.framework/Versions/A/CloudKitDaemon` (`1.0.0 / 283.67.2`, **1156** symbols: 40 classes, 141 functions, 638 text consts, 96 data consts, 201 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudKitDaemon.framework/Versions/A/CloudKitDaemon`
  - **Matching removed 10.9 public symbols:** {'MediaToolbox.framework': 1}
  - **Matching removed 10.9 private symbols:** {'CommerceKit.framework/Versions/A/CommerceKit': 741} *(shared statically linked FairPlay/CoreADI `_fp_dh_*` symbols, not a framework split)*
  - **ObjC classes:** `CKDAccountNotifier`, `CKDAppContainerTuple`, `CKDAssetCache`, `CKDBackingAccount`, `CKDBatchGetUserPrivacySettingsOperation`, `CKDClientContext`, `CKDCloudDatabaseServer`, `CKDContainerPrivacySettings`, `CKDGetAuthTokensForPutURLRequest`, `CKDGlobalConfigurationOperation`, `CKDKeyValueDiskCache`, `CKDMetadataCache`, `CKDPNotificationSyncResponsePushMessage`, `CKDPRecord`, `CKDPRecordField`, `CKDPRecordFieldDerivedField`, `CKDPRecordFieldIdentifier`, `CKDPRecordFieldValue`, `CKDPRecordReference`, `CKDPRecordType` *(+20 more)*
  - **Functions:** `_APSEnvironmentStringFromCKDPAPNSEnv`, `_CKAllowedSystemFieldNames`, `_CKContainerEnvironmentForCKDPContainerEnvironment`, `_CKDPAPNSEnvFromAPSEnvironmentString`, `_CKDPContainerEnvironmentForCKContainerEnvironment`, `_CKDPLoggingSetFormatterOverrides`, `_CKDPNotificationSyncResponsePushMessageReadFrom`, `_CKDPParticipantStateForCKShareParticipantAcceptanceStatus`, `_CKDPPartitionTypeFromCKDPPartitionTypeString`, `_CKDPPartitionTypeFromCKPartitionType`, `_CKDPQueryFilterTypeForNSPredicateOperatorType`, `_CKDPRecordFieldDerivedFieldReadFrom`, `_CKDPRecordFieldIdentifierForUserFieldName`, `_CKDPRecordFieldIdentifierReadFrom`, `_CKDPRecordFieldReadFrom` *(+126 more)*
  - **Constants (sample):** `_CKClientContextAccountDidChangeNotification`, `_CKDPushConnectionDidReceivePublicTokenNotification`, `_CKDPushConnectionDidReceiveTokenNotification`, `_CKDPushConnectionDidReceiveTokenNotificationAPSEnvironmentStringKey`, `_CKDPushConnectionDidReceiveTokenNotificationAppContainerTupleKey`, `_CKDPushConnectionDidReceiveTokenNotificationIsDarkWakeEnabledKey`, `_CKDPushConnectionDidReceiveTokenNotificationIsPublicTokenKey`, `_CKDPushConnectionDidReceiveTokenNotificationTokenKey`, `_CKDURLRequestHTTPHeader_Accept`, `_CKDURLRequestHTTPHeader_AcceptCharset`, `_CKDURLRequestHTTPHeader_AcceptEncoding`, `_CKDURLRequestHTTPHeader_AcceptLanguage`, `_CKDURLRequestHTTPHeader_AcceptRanges`, `_CKDURLRequestHTTPHeader_Age`, `_CKDURLRequestHTTPHeader_Allow` *(+81 more)*

### `CloudPhotoLibrary.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure.
- **Stub:** `CloudPhotoLibrary.framework/Versions/A/CloudPhotoLibrary` (`1.0.0 / 1.0.0`, **257** symbols: 113 classes, 16 functions, 0 text consts, 14 data consts, 1 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudPhotoLibrary.framework/Versions/A/CloudPhotoLibrary`
  - **ObjC classes:** `CPLAdjustmentFingerprinting`, `CPLAdjustments`, `CPLAlbumChange`, `CPLArchiver`, `CPLAssetChange`, `CPLAssetKeywordSortDescriptor`, `CPLBackgroundDownloadsTask`, `CPLBackgroundUploadsTask`, `CPLBaseEngineLibrary`, `CPLBaseScheduler`, `CPLBaseSyncManager`, `CPLBatteryMonitor`, `CPLBucketFileStorage`, `CPLBucketFileStorageEnumerator`, `CPLBucketFileStorageItem`, `CPLChangeBatch`, `CPLChangeSession`, `CPLCloudKitDownloadBatchTask`, `CPLCloudKitGetAssetCountsTask`, `CPLCloudKitRemoveLibraryTask` *(+93 more)*
  - **Functions:** `__CPLAbort`, `__CPLExit`, `__CPLLogSectionBegin`, `__CPLLogSectionEnd`, `__CPLLogSectionsClear`, `__CPLLogSectionsInherit`, `__CPLLogSectionsSet`, `__CPLLogSetSilent`, `__CPLLogShouldBeSynchronous`, `___CPLEngineStoreSetFakeUserIdentifier`, `___CPLEnvironmentDictionary`, `___CPLLogDispatchOnce`, `___CPLLog_base`, `___CPLLog_basev`, `___CPLShouldLog` *(+1 more)*
  - **Constants:** `_CPLErrorDomain`, `_CPLErrorRecordIdentifiersWithMissingResourcesKey`, `_CPLErrorRetryAfterDateKey`, `_CPLSyncProgressCountOfPulledAssetsKey`, `_CPLSyncProgressStateKey`, `__CPLConfigurationDidChangeNotification`, `__CPLDefaultValueBOOLNO`, `__CPLDefaultValueObjectNil`, `__CPLStatusDidChangeNotification`, `___CPLCheckOriginalResourceInMaster`, `___CPLEngineLogDomain`, `___CPLGenericLogDomain`, `___CPLLogEverything`, `___CPLStoreLogDomain`

### `CloudPhotoServices.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure.
- **Stub:** `CloudPhotoServices.framework/Versions/A/CloudPhotoServices` (`1.0.0 / 209.51.0`, **177** symbols: 22 classes, 1 functions, 2 text consts, 130 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudPhotoServices.framework/Versions/A/CloudPhotoServices`
  - **ObjC classes:** `CPSCloudPhotoLibraryServiceClient`, `ICPEmailDetector`, `ICPMutableMyPhotoStreamMediaItem`, `ICPMutableSharedPhotoStream`, `ICPMutableSharedPhotoStreamComment`, `ICPMutableSharedPhotoStreamCommentList`, `ICPMutableSharedPhotoStreamMediaItem`, `ICPMutableSharedPhotoStreamPerson`, `ICPMutableSharedPhotoStreamSharingRelationship`, `ICPMyPhotoStreamMediaItem`, `ICPMyPhotoStreamServiceClient`, `ICPPhoneNumberDetector`, `ICPServiceClient`, `ICPSharedPhotoStream`, `ICPSharedPhotoStreamCloudFeedEntry`, `ICPSharedPhotoStreamComment`, `ICPSharedPhotoStreamCommentList`, `ICPSharedPhotoStreamMediaItem`, `ICPSharedPhotoStreamPerson`, `ICPSharedPhotoStreamServiceClient` *(+2 more)*
  - **Functions:** `_NSStringFromSharedPhotoStreamRelationshipState`
  - **Constants (sample):** `_AssetManagementAssetCollectionIDKey`, `_AssetManagementAssetCountKey`, `_AssetManagementAssetIDKey`, `_AssetManagementBookmarkKey`, `_AssetManagementEmailKey`, `_AssetManagementEmailListKey`, `_AssetManagementFileCreationDateKey`, `_AssetManagementFileModificationDateKey`, `_AssetManagementFileSizeKey`, `_AssetManagementFilenameKey`, `_AssetManagementFirstNameKey`, `_AssetManagementFormatConversionOnlyKey`, `_AssetManagementFullNameKey`, `_AssetManagementImageMetadataAllowLocation`, `_AssetManagementIsVideoKey` *(+115 more)*
- **Stub:** `CloudPhotoServices.framework/Versions/A/Frameworks/CloudPhotoServicesConfiguration.framework/Versions/A/CloudPhotoServicesConfiguration` (`1.0.0 / 209.51.0`, **80** symbols: 6 classes, 2 functions, 0 text consts, 66 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CloudPhotoServices.framework/Versions/A/Frameworks/CloudPhotoServicesConfiguration.framework/Versions/A/CloudPhotoServicesConfiguration`
  - **ObjC classes:** `CPSConfigurationClient`, `CPSConfigurationUtilities`, `CPSStatusChangeRequest`, `CPSStatusInformation`, `LegacyPhotoStreamConfiguration`, `LegacyPhotoStreamStatusInformation`
  - **Functions:** `_default_asl_message`, `_update_asl_filter`
  - **Constants (sample):** `_CPSAccountAppleIDKey`, `_CPSAccountAuthTokenKey`, `_CPSAccountDisplayNameKey`, `_CPSAccountFirstNameKey`, `_CPSAccountLastNameKey`, `_CPSAccountPersonIDKey`, `_CPSAccountPrimaryEmailKey`, `_CPSAccountQuotaInformationKey`, `_CPSAccountServiceListKey`, `_CPSAccountServicePropertiesKey`, `_CPSAccountServiceRampStateKey`, `_CPSAccountStatusKey`, `_CPSCloudPhotoLibraryAllCloudOriginalsOnDiskKey`, `_CPSCloudPhotoLibraryBytesFreeOnSystemPhotoLibraryFileSystemKey`, `_CPSCloudPhotoLibraryBytesRequiredForAllResourcesKey` *(+51 more)*

### `CommonUtilities.framework`
- **Tier:** Tier 1 — Userspace Utility
- **Notes:** General-purpose Foundation/GCD/XPC helper utilities (file utils, timers, power/reachability wrappers).
- **Stub:** `CommonUtilities.framework/Versions/A/CommonUtilities` (`1.0.0 / 800.0.0`, **77** symbols: 8 classes, 47 functions, 0 text consts, 4 data consts, 10 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CommonUtilities.framework/Versions/A/CommonUtilities`
  - **ObjC classes:** `CUTFileCopier`, `CUTNetworkInterfaceListener`, `CUTPowerAssertion`, `CUTPowerMonitor`, `CUTReachability`, `CUTTelephonyManager`, `CUTWeakReference`, `CUTWiFiManager`
  - **Functions:** `_CUTAuditTokenTaskHasEntitlement`, `_CUTCreateDictionaryFromXPCObject`, `_CUTCreateXPCObjectFromDictionary`, `_CUTCurrentBacktraceHasSelector`, `_CUTDataForPropertyList`, `_CUTGetMainBundle`, `_CUTGetMainBundleIdentifier`, `_CUTGetXPCBoolFromDictionary`, `_CUTGetXPCConnectionContext`, `_CUTGetXPCDataFromDictionary`, `_CUTGetXPCDoubleFromDictionary`, `_CUTGetXPCIntFromDictionary`, `_CUTGetXPCStringFromDictionary`, `_CUTInsertBoolsToXPCDictionary`, `_CUTInsertDatasToXPCDictionary` *(+32 more)*
  - **Constants:** `_CUTWiFiManagerMaxMeasurementErrorKey`, `_CUTWiFiManagerPMDurationKey`, `_CUTWiFiManagerSSIDKey`, `_CUTWiFiManagerTotalDurationKey`

### `Contacts.framework`
- **Tier:** Tier 1 — AddressBook Bridge
- **Notes:** Early Yosemite Contacts model layer bridging `AddressBook.framework`.
- **Stub:** `Contacts.framework/Versions/A/Contacts` (`1.0.0 / 1579.0.0`, **0** symbols: 0 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/Contacts.framework/Versions/A/Contacts`

### `CoreDuet.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires `coreduetd` / Duet telemetry daemon introduced in 10.10.
- **Stub:** `CoreDuet.framework/Versions/A/CoreDuet` (`1.0.0 / 1.0.0`, **15** symbols: 7 classes, 1 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuet.framework/Versions/A/CoreDuet`
  - **ObjC classes:** `CDAttribute`, `CDAttributeOccurrence`, `CDBudget`, `CDDevice`, `CDSession`, `CDTrendLogic`, `CDTrigger`
  - **Functions:** `_CDDIsValidResponse`

### `CoreDuetAdmissionControlLog.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires `coreduetd` / Duet telemetry daemon introduced in 10.10.
- **Stub:** `CoreDuetAdmissionControlLog.framework/Versions/A/CoreDuetAdmissionControlLog` (`1.0.0 / 1.0.0`, **11** symbols: 3 classes, 0 functions, 2 text consts, 3 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuetAdmissionControlLog.framework/Versions/A/CoreDuetAdmissionControlLog`
  - **ObjC classes:** `CDAdmissionControlLogReader`, `CDAdmissionControlLogWriter`, `WeakPowerLogInterface`
  - **Constants:** `_kCDAdmissionControlAdmissionRoleTypeString`, `_kCDAdmissionControlEventTypeString`, `_kCDAdmissionControlUpdateTypeString`

### `CoreDuetDaemonProtocol.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires OS X 10.10 system daemon absent on Mavericks.
- **Stub:** `CoreDuetDaemonProtocol.framework/Versions/A/CoreDuetDaemonProtocol` (`1.0.0 / 1.0.0`, **15** symbols: 7 classes, 1 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuetDaemonProtocol.framework/Versions/A/CoreDuetDaemonProtocol`
  - **ObjC classes:** `CDDClientConnection`, `CDDHistoryWindow`, `CDDPluginConnection`, `CDDPluginResponder`, `CDDServerResponder`, `CDDXPCConnection`, `CDPClientConnection`
  - **Functions:** `_CDDSetError`

### `CoreDuetDataModel.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires `coreduetd` / Duet telemetry daemon introduced in 10.10.
- **Stub:** `CoreDuetDataModel.framework/Versions/A/CoreDuetDataModel` (`1.0.0 / 1.0.0`, **56** symbols: 28 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuetDataModel.framework/Versions/A/CoreDuetDataModel`
  - **ObjC classes:** `CDDMAirplaneModeEvent`, `CDDMAppNameMapper`, `CDDMAppStateChangeEvent`, `CDDMAttributeNameMapper`, `CDDMBacklightEvent`, `CDDMBatteryEvent`, `CDDMBookkeeping`, `CDDMBootOrShutdownEvent`, `CDDMDeviceEvent`, `CDDMDeviceMapper`, `CDDMForecast`, `CDDMForecastInteger`, `CDDMForecastReal`, `CDDMForecastScore`, `CDDMForecastString`, `CDDMIntegerAttribute`, `CDDMPluginEvent`, `CDDMPool`, `CDDMPoolNameMapper`, `CDDMRealAttribute` *(+8 more)*

### `CoreDuetDataParity.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires `coreduetd` / Duet telemetry daemon introduced in 10.10.
- **Stub:** `CoreDuetDataParity.framework/Versions/A/CoreDuetDataParity` (`1.0.0 / 1.0.0`, **2** symbols: 1 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuetDataParity.framework/Versions/A/CoreDuetDataParity`
  - **ObjC classes:** `CoreDuetDataParity`

### `CoreDuetDebugLogging.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires `coreduetd` / Duet telemetry daemon introduced in 10.10.
- **Stub:** `CoreDuetDebugLogging.framework/Versions/A/CoreDuetDebugLogging` (`1.0.0 / 1.0.0`, **2** symbols: 1 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuetDebugLogging.framework/Versions/A/CoreDuetDebugLogging`
  - **ObjC classes:** `CDDebug`

### `CoreDuetStatistics.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires `coreduetd` / Duet telemetry daemon introduced in 10.10.
- **Stub:** `CoreDuetStatistics.framework/Versions/A/CoreDuetStatistics` (`1.0.0 / 1.0.0`, **4** symbols: 2 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreDuetStatistics.framework/Versions/A/CoreDuetStatistics`
  - **ObjC classes:** `CDSBasisObject`, `CDSEngine`

### `CorePrediction.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `CorePrediction.framework/Versions/A/CorePrediction` (`1.0.0 / 1.0.0`, **558** symbols: 6 classes, 457 functions, 20 text consts, 69 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CorePrediction.framework/Versions/A/CorePrediction`
  - **ObjC classes:** `CPMLDB`, `CPMLEvalutionResult`, `CPMLModel`, `CPMLModelEvaluate`, `CPMLSchema`, `CPMLTrainer`
  - **Functions:** `_CPMLTrainAndSaveDataFrom`, `_CPMLTrainAndSaveDataFromDict`, `_CPMLTrainAndSaveDataWith`, `_CPMLTrainAndSaveDataWithDict`, `_CPMLTrainAndSaveOBJDataFrom`, `_CPMLTrainAndSaveOBJDataWith`, `_CPMLTrainDataFrom`, `_CPMLTrainDataFromDict`, `_CPMLTrainDataWith`, `_CPMLTrainDataWithDict`, `_CPMLTrainOBJDataFrom`, `_CPMLTrainOBJDataWith`, `__Z10configTreeP17RegressTreeConfigjjj`, `__Z10kernel_dotiPdS_`, `__Z10printCountPPPyyyPi` *(+442 more)*
  - **Constants (sample):** `_CPKNNCLassfierDistance_TypeDef`, `_CPML_LOG_CRIT`, `_CPML_LOG_DEBUG`, `_CPML_LOG_EMERGENCY`, `_CPML_LOG_ERR`, `_CPML_LOG_INFO`, `_CPML_LOG_NOTICE`, `_CPML_LOG_WARNING`, `_TABLEITERATOR`, `__ZTI10NaiveBayes`, `__ZTI13CPMLAlgorithm`, `__ZTI14CPGMMClassfier`, `__ZTI14CPKNNClassfier`, `__ZTI17CPMLSerialization`, `__ZTI19CPMLDBSerialization` *(+54 more)*

### `CoreSpectrum.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `CoreSpectrum.framework/Versions/A/CoreSpectrum` (`1.0.0 / 19.0.0`, **337** symbols: 111 classes, 12 functions, 6 text consts, 96 data consts, 1 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreSpectrum.framework/Versions/A/CoreSpectrum`
  - **ObjC classes:** `SPCAffineTransform`, `SPCArchive`, `SPCAsset`, `SPCAssetFile`, `SPCAssetKey`, `SPCAssetManager`, `SPCAssetManagerSession`, `SPCAssetManagerSessionItem`, `SPCBlendModeTypeDescriptor`, `SPCCGEffectRenderer`, `SPCCGFillEffectRenderer`, `SPCCGOuterStrokeEffectRenderer`, `SPCCGRenderDelegate`, `SPCCGRenderSettings`, `SPCCGStyleRenderer`, `SPCColor`, `SPCColorTypeDescriptor`, `SPCCompoundPath`, `SPCEffect`, `SPCEffectPropertyDescriptor` *(+91 more)*
  - **Functions:** `_SPCAffineTransformFromString`, `_SPCGraphicsGetImageFromCurrentImageContextAsMask`, `_SPCMagnitudeEqualToMagnitude`, `_SPCRectFromString`, `_SPCStringFromRect`, `_UIGraphicsBeginImageContext`, `_UIGraphicsEndImageContext`, `_UIGraphicsGetCurrentContext`, `_UIGraphicsPopContext`, `_UIGraphicsPushContext`, `__NXHSBToRGB`, `__NXRGBToHSB`
  - **Constants (sample):** `_SPCApplicationBundleIdentifierKey`, `_SPCApplicationDictionaryKey`, `_SPCApplicationIdentifierKey`, `_SPCApplicationNameKey`, `_SPCConnectionDiedMessage`, `_SPCConnectionIdentifierKey`, `_SPCDefaultsDomain`, `_SPCDefaultsRemoteEditingEnabledKey`, `_SPCExpressionOperatorFunctionAdd`, `_SPCExpressionOperatorFunctionDivide`, `_SPCExpressionOperatorFunctionGroupSequence`, `_SPCExpressionOperatorFunctionInvalid`, `_SPCExpressionOperatorFunctionLeftParenthesis`, `_SPCExpressionOperatorFunctionMultiply`, `_SPCExpressionOperatorFunctionNegate` *(+81 more)*

### `CoreWiFi.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `CoreWiFi.framework/Versions/A/CoreWiFi` (`1.0.0 / 1.0.0`, **1485** symbols: 44 classes, 291 functions, 0 text consts, 543 data consts, 563 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/CoreWiFi`
  - **Matching removed 10.9 private symbols:** {'CoreUtils.framework/Versions/A/CoreUtils': 1}
  - **ObjC classes:** `CoreWiFiAppleDeviceIE`, `CoreWiFiAppleGeneralIE`, `CoreWiFiAppleP2PIE`, `CoreWiFiAppleSWAPIE`, `CoreWiFiAppleiOSIE`, `CoreWiFiBSSCoexistenceIE`, `CoreWiFiBSSConfig`, `CoreWiFiBSSIntolerantIE`, `CoreWiFiChannel`, `CoreWiFiChannelTuple`, `CoreWiFiClient`, `CoreWiFiCountry`, `CoreWiFiCountryIE`, `CoreWiFiDWDSIE`, `CoreWiFiHTCapabilitiesIE`, `CoreWiFiHTOperationIE`, `CoreWiFiIE`, `CoreWiFiInterface`, `CoreWiFiLinkQuality`, `CoreWiFiLogging` *(+24 more)*
  - **Functions:** `_ASPrintF`, `_AppendNumericSuffix`, `_AppendPrintF`, `_BCDTextFromInt`, `_BCDTextToInt`, `_BitListString_Make`, `_BitListString_Parse`, `_BoyerMooreSearch`, `_CFArrayCreatedSortedByKeyPath`, `_CFCopyCString`, `_CFCreateObjectFromString`, `_CFCreateObjectFromStringEx`, `_CFDataCreateWithANSIFile`, `_CFDataCreateWithFilePath`, `_CFDictionaryCopyCString` *(+276 more)*
  - **Constants (sample):** `_gArgC`, `_gArgI`, `_gArgV`, `_gCLICurrentOption`, `_gCoreWiFiLogging`, `_gExitCode`, `_gLogCategory_LogUtils`, `_gLogCategory_WiFi`, `_gLogCategory_WiFiBPF`, `_gLogCategory_WiFiBT`, `_gLogCategory_WiFiEAPOL`, `_gLogCategory_WiFiIE`, `_gLogCategory_WiFiIO80211`, `_gLogCategory_WiFiJoin`, `_gLogCategory_WiFiScan` *(+528 more)*

### `DataSourceManagement.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `DataSourceManagement.framework/Versions/A/DataSourceManagement` (`1.0.0 / 1.0.0`, **28** symbols: 12 classes, 2 functions, 0 text consts, 2 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/DataSourceManagement.framework/Versions/A/DataSourceManagement`
  - **ObjC classes:** `DSMBasicDataStream`, `DSMBasicDataStreamEvent`, `DSMBasicDataStreamInterval`, `DSMBasicDataStreamValue`, `DSMBasicDataStreamValueInterval`, `DSMDataStreamDescription`, `DSMDataStreamMetaDataDescription`, `DSMFileSystemIO`, `DSMFileSystemIOManager`, `DSMMode`, `DataSourceManagerTestClient_Private`, `VnodeInfo`
  - **Functions:** `_DSMEncodableResultsDictionaryFromResultsDictionary`, `_DSMTruncateResultsDictionaryToTimeRangeAndMakeEncodable`
  - **Constants:** `_DSMFileSystem_IOValueIntervalStreamKey`, `_DSMFileSystem_StartEventStreamKey`

### `FMF.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Find My Friends Yosemite server/daemon stack.
- **Stub:** `FMF.framework/Versions/A/FMF` (`1.0.0 / 1.0.0`, **18** symbols: 10 classes, 2 functions, 0 text consts, 5 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FMF.framework/Versions/A/FMF`
  - **ObjC classes:** `FMFAppAccountInfo`, `FMFAppSession`, `FMFDevice`, `FMFFriendshipRequest`, `FMFHandle`, `FMFLocation`, `FMFSession`, `FMFSynchronizer`, `FMFSystemLog`, `FMFUserNotification`
  - **Functions:** `_FMFLogInitialize`, `_FMFLogSetLogLevel`
  - **Constants:** `_FMFErrorDomain`, `_FMFGroupIdGroup`, `_FMFGroupIdOneToOne`, `_FMFLogFacilityFMFSession`, `_activeFMFLogLevel`

### `FMFUI.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Find My Friends Yosemite server/daemon stack.
- **Stub:** `FMFUI.framework/Versions/A/FMFUI` (`1.0.0 / 1.0.0`, **3** symbols: 3 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FMFUI.framework/Versions/A/FMFUI`
  - **ObjC classes:** `FMFActiveDeviceSelectionViewController`, `FMFLocationSharingViewController`, `FMFMapViewController`

### `FTAWD.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** FaceTime Apple Wireless Diagnostics telemetry.
- **Stub:** `FTAWD.framework/Versions/A/FTAWD` (`1.0.0 / 800.0.0`, **28** symbols: 0 classes, 28 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FTAWD.framework/Versions/A/FTAWD`
  - **Functions:** `_FTAWDLogCallAcceptReceived`, `_FTAWDLogCallAcceptSent`, `_FTAWDLogCallCancelSent`, `_FTAWDLogCallConnected`, `_FTAWDLogCallDeclineSent`, `_FTAWDLogCallEnded`, `_FTAWDLogCallEndedViceroy`, `_FTAWDLogCallFailed`, `_FTAWDLogCallInterruptionBegan`, `_FTAWDLogCallInterruptionEnded`, `_FTAWDLogCallInvitationReceived`, `_FTAWDLogCallInvitationSent`, `_FTAWDLogCallRelayInitiateReceived`, `_FTAWDLogCallRelayInitiateSent`, `_FTAWDLogCallRelayUpdateSent` *(+13 more)*

### `FamilyCircle.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Family Sharing Yosemite daemon/server infrastructure.
- **Stub:** `FamilyCircle.framework/Versions/A/FamilyCircle` (`1.0.0 / 1.0.0`, **33** symbols: 15 classes, 1 functions, 0 text consts, 2 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FamilyCircle.framework/Versions/A/FamilyCircle`
  - **ObjC classes:** `FAAddFamilyMemberRequest`, `FAClearFamilyCircleCacheRequest`, `FADispatchFamilyPushRequest`, `FAFamilyCircle`, `FAFamilyCircleRequest`, `FAFamilyCloudKitProperties`, `FAFamilyMember`, `FAFamilySettings`, `FAFetchFamilyCircleRequest`, `FAFetchFamilyPhotoRequest`, `FAHandleFamilyEventPushNotificationRequest`, `FALogging`, `FAPushNotificationHandler`, `FARegisterPushTokenRequest`, `FARemoveFamilyMemberRequest`
  - **Functions:** `_FALog`
  - **Constants:** `_kFAServicePasswordOption`, `_kFAServiceUsernameOption`

### `FamilyNotification.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Family Sharing Yosemite daemon/server infrastructure.
- **Stub:** `FamilyNotification.framework/Versions/A/FamilyNotification` (`1.0.0 / 1.0.0`, **9** symbols: 3 classes, 1 functions, 2 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FamilyNotification.framework/Versions/A/FamilyNotification`
  - **ObjC classes:** `FAFamilyNotification`, `FAFamilyNotifier`, `FALogging`
  - **Functions:** `_FALog`

### `FileProvider.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `FileProvider.framework/Versions/A/FileProvider` (`1.0.0 / 1.0.0`, **18** symbols: 1 classes, 14 functions, 2 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FileProvider.framework/Versions/A/FileProvider`
  - **ObjC classes:** `FPLocalization`
  - **Functions:** `_FPBookmarkableStringFromDocumentURL`, `_FPClientLacksEntitlement`, `_FPDocumentURLFromBookmarkableString`, `_FPInvalidBookmarkableStringError`, `_FPInvalidParameterError`, `_FPInvalidURLError`, `_FPLoc`, `_FPLog`, `_FPNotFoundError`, `_FPNotPermittedError`, `_FPPluginOperationFailedError`, `_FPProxyNotFoundError`, `_FPRegisterFileProvidersForFileCoordination`, `_FPSandboxExtensionFailedError`

### `FindMyDevice.framework`
- **Tier:** Tier 2 — Replaces AOSNotification
- **Notes:** Absorbed 4 symbols from removed 10.9 `AOSNotification.framework`; requires daemon.
- **Stub:** `FindMyDevice.framework/Versions/A/FindMyDevice` (`1.0.0 / 1.0.0`, **23** symbols: 4 classes, 0 functions, 0 text consts, 17 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/FindMyDevice.framework/Versions/A/FindMyDevice`
  - **Matching removed 10.9 private symbols:** {'AOSNotification.framework/Versions/A/AOSNotification': 4}
  - **ObjC classes:** `FMDFMMAccountInfo`, `FMDFMMManager`, `FMDLogger`, `FMDPreferencesUtil`
  - **Constants (sample):** `_FMDLogFacilityDefault`, `_FMDLogFacilityLocation`, `_FMDLogFacilitySyslog`, `_FMDLogFacilityTraffic`, `___fmdLogLevel`, `___fmdLogLocations`, `___fmdLogNetworkTraffic`, `_fmdFMMLastOperationResult`, `_kFMDErrorDomain`, `_kFMDNotBackedUpPrefDomain`, `_kFMDPostWipePrefDomain`, `_kFMDPrefDomain`, `_kFMDPublicNotBackedUpPrefDomain`, `_kFMMAuthRight`, `_kFMMEnabledPrefDomain` *(+2 more)*

### `GameCenterFoundation.framework`
- **Tier:** Tier 2 — Split from GameKit
- **Notes:** Absorbed 365 symbols removed from 10.9 `GameKit.framework`; networking requires `gamed`.
- **Stub:** `GameCenterFoundation.framework/Versions/A/GameCenterFoundation` (`1.0.0 / 1.0.0`, **667** symbols: 139 classes, 42 functions, 0 text consts, 301 data consts, 46 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/GameCenterFoundation.framework/Versions/A/GameCenterFoundation`
  - **Matching removed 10.9 public symbols:** {'GameKit.framework': 365}
  - **ObjC classes:** `GKABAddressBook`, `GKABMultiValue`, `GKABMutableMultiValue`, `GKABObject`, `GKABPerson`, `GKABRecord`, `GKAccountServiceInterface`, `GKAccountServicePrivateInterface`, `GKAchievement`, `GKAchievementChallenge`, `GKAchievementChallengeInternal`, `GKAchievementDescription`, `GKAchievementDescriptionInternal`, `GKAchievementInternal`, `GKAchievementLeaderboardScoreRangeRequest`, `GKAnalyticsServiceInterface`, `GKAnalyticsServicePrivateInterface`, `GKAnonymousPlayerInternal`, `GKApplicationProxy`, `GKApplicationWorkspace` *(+119 more)*
  - **Functions:** `_GKAbsoluteTimeAsWhenString`, `_GKAbsoluteTimeAsWhenStringWithOptions`, `_GKActiveLogBits`, `_GKApplicationLinkedOnOrAfter`, `_GKCacheRoot`, `_GKDateAsWhenString`, `_GKFormatNetworkStringWithArguments`, `_GKFormattedStringFromInteger`, `_GKFormattedStringFromPercentInteger`, `_GKFormattedStringWithGroupingFromInteger`, `_GKFrameworkVersionDescription`, `_GKGameCenterFoundationBundle`, `_GKGameCenterPrivateUIFrameworkBundle`, `_GKGameCenterUIFrameworkBundle`, `_GKGameCenterUIServiceBundle` *(+27 more)*
  - **Constants (sample):** `_GKAcceptFriendRequestIDs`, `_GKAcceptGameInviteNotification`, `_GKAcceptedGameInviteNotification`, `_GKAcceptedTurnBasedGameEventNotification`, `_GKAccountNameKey`, `_GKAliasKey`, `_GKAnonymousPlayerID`, `_GKAppDataKey`, `_GKApplicationsChangeNotificationName`, `_GKAuthenticateAlertKey`, `_GKAuthorizeAccountURLKey`, `_GKAutoMatchPlayerID`, `_GKBagKey`, `_GKBagKeyGetAchievement`, `_GKBagKeyGetFindFriendsMetadata` *(+286 more)*

### `GameCenterPrivateUIMac.framework`
- **Tier:** Tier 2 — Split from GameKit
- **Notes:** Absorbed 59 symbols removed from 10.9 `GameKit.framework`.
- **Stub:** `GameCenterPrivateUIMac.framework/Versions/A/GameCenterPrivateUIMac` (`1.0.0 / 1.0.0`, **698** symbols: 280 classes, 8 functions, 4 text consts, 34 data consts, 92 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/GameCenterPrivateUIMac.framework/Versions/A/GameCenterPrivateUIMac`
  - **Matching removed 10.9 public symbols:** {'GameKit.framework': 59}
  - **ObjC classes:** `AchievementHeadToHeadScore`, `AchievementLeaderboard`, `GKAbbreviatedNumberFormatter`, `GKAccountViewController`, `GKAchievementCell`, `GKAchievementChallengeSuggestionCell`, `GKAchievementChallengeSuggestionDataSource`, `GKAchievementDetailViewController`, `GKAchievementIconView`, `GKAchievementPointsDataSource`, `GKAchievementSectionHeaderView`, `GKAchievementsDataSource`, `GKAchievementsViewController`, `GKAddButtonSectionHeaderView`, `GKAggregateCollectionViewWrapper`, `GKAggregateMapping`, `GKBadgedGameIconBrush`, `GKBaseBubbleWithTextControl`, `GKBaseGameCell`, `GKBasePlayerCell` *(+260 more)*
  - **Functions:** `_GKBubbleFlowTransitionPhaseName`, `_GKBubbleFlowTransitionTypeName`, `_GKBubbleTypeName`, `_IntegralPositionForBounds`, `_NSCollectionViewCreateItemAccessibilityProxyElement`, `__GKGLKVector3IsGLKVector3Zero`, `__GKShortVCDescription`, `__gkRangeFromToDescription`
  - **Constants (sample):** `_GKBubbleFlowTransitionPhase`, `_GKBubbleFlowTransitionType`, `_GKBubblePathAnimatorType`, `_GKCollectionViewCellLeadingMarginConstraintIdentifier`, `_GKCollectionViewCellTrailingMarginConstraintIdentifier`, `_GKFixedHeightSentinel`, `_GKGridLayoutKeyContentBoxMetricKey`, `_GKGridLayoutKeyHeaderMetricKey`, `_GKGridLayoutKeyPlaceholderMetricKey`, `_GKGridLayoutKeySearchBarMetricKey`, `_GKGridLayoutKeySearchPlaceholderMetricKey`, `_GKGridLayoutKeySegmentedBoxMetricKey`, `_GKGridLayoutKeySegmentedControlMetricKey`, `_GKGridLayoutKeyShowMoreMetricKey`, `_GKLoadStateContentLoaded` *(+19 more)*

### `GameCenterUI.framework`
- **Tier:** Tier 2 — Split from GameKit
- **Notes:** Absorbed 107 symbols removed from 10.9 `GameKit.framework`.
- **Stub:** `GameCenterUI.framework/Versions/A/GameCenterUI` (`1.0.0 / 1.0.0`, **187** symbols: 46 classes, 16 functions, 0 text consts, 7 data consts, 72 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/GameCenterUI.framework/Versions/A/GameCenterUI`
  - **Matching removed 10.9 public symbols:** {'GameKit.framework': 107}
  - **ObjC classes:** `GKAchievementViewController`, `GKAdditions_NSAlert_SuperDelegate`, `GKBrush`, `GKBrushList`, `GKChallengeEventHandlerUIDelegate`, `GKCircleImageBrush`, `GKComposedImageBrush`, `GKConditionBrush`, `GKDialogController`, `GKDialogController_Concrete`, `GKFriendRequestComposeViewController`, `GKGameCenterViewController`, `GKHostedChallengeIssueController`, `GKImageBrush`, `GKImageContext`, `GKImageKey`, `GKImageSource`, `GKLeaderboardViewController`, `GKLocalImageSource`, `GKLoginAlertAccessoryView` *(+26 more)*
  - **Functions:** `_GKIsVoiceoverEnabled`, `_GKUISetRemote`, `_NSStringFromUIEdgeInsets`, `_UIImageJPEGRepresentation`, `_UIImagePNGRepresentation`, `_UIRectCenteredIntegralRect`, `_UIRectCenteredXInRect`, `_UIRectCenteredYInRect`, `__UIGraphicsGetImageFromCurrentImageContext`, `__UIGraphicsGetMaskImageFromCurrentImageContext`, `__UIKitShimGraphicsBeginImageContext`, `__UIKitShimGraphicsBeginImageContextWithOptions`, `__UIKitShimGraphicsEndImageContext`, `__UIKitShimGraphicsGetCurrentContext`, `__UIKitShimGraphicsGetImageFromCurrentImageContext` *(+1 more)*
  - **Constants:** `_GKViewServiceLocalInitialStateKey`, `_GKViewServiceMessageTypeKey`, `_GKViewServiceMessagesFromClientKey`, `_GKViewServiceMessagesFromServiceKey`, `_GKViewServiceRequestsDismissKey`, `__GKIsRemoteUI`, `__GKIsRemoteUIUsingPadIdiom`

### `JavaScriptAppleEvents.framework`
- **Tier:** Tier 1 — Scripting
- **Notes:** JavaScript for Automation (JXA) runtime over OSA/AppleEvents.
- **Stub:** `JavaScriptAppleEvents.framework/Versions/A/JavaScriptAppleEvents` (`1.0.0 / 1.0.0`, **213** symbols: 58 classes, 73 functions, 0 text consts, 9 data consts, 15 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/JavaScriptAppleEvents.framework/Versions/A/JavaScriptAppleEvents`
  - **ObjC classes:** `AEApplication`, `AEClass`, `AECommandDetails`, `AECommandParameter`, `AEContents`, `AEElement`, `AEEnumeration`, `AEError`, `AELibrary`, `AEObject`, `AEProperty`, `AEScriptableEntity`, `JSAE`, `JSAEConverter`, `JSAEError`, `JSAEParameterChecker`, `JSExportNames`, `JSModule`, `JSModuleConstructor`, `JSOC` *(+38 more)*
  - **Functions:** `_AEApplicationSendMessage`, `_CreateAEObjectContainer`, `_CreateJSAEArray`, `_CreateJSAEObjectSpecifier`, `_CurrentThreadIsMainOrCooperative`, `_GetProperty`, `_HasProperty`, `_JSAEAddHandlerDetails`, `_JSAEApplicationClass`, `_JSAEApplicationConstructor`, `_JSAEApplicationPrototypeCreate`, `_JSAEComponentInstance`, `_JSAEContextCreate`, `_JSAEContextSetup`, `_JSAECurrentApplication` *(+58 more)*
  - **Constants:** `_JSModuleMainModuleIdentifier`, `_JSOCSubclassImplementationsBySelectorKey`, `_JSOCSubclassInstanceScalarMapKey`, `_JSOCSubclassInstanceStrongObjectMapKey`, `_JSOCSubclassInstanceWeakObjectMapKey`, `_JSOCSubclassPropertiesByGetterSelectorKey`, `_JSOCSubclassPropertiesBySetterSelectorKey`, `_JSValuePrivatePropertiesPropertyName`, `_kJSAEErrorDomain`

### `JavaScriptOSA.framework`
- **Tier:** Tier 1 — Scripting
- **Notes:** OSA component bridging JavaScriptCore to Open Scripting Architecture.
- **Stub:** `JavaScriptOSA.framework/Versions/A/JavaScriptOSA` (`1.0.0 / 1.0.0`, **7** symbols: 3 classes, 1 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/JavaScriptOSA.framework/Versions/A/JavaScriptOSA`
  - **ObjC classes:** `JSStorage`, `JSStorageResult`, `JSStorageScriptContext`
  - **Functions:** `_JavaScriptOpen`

### `LanguageModeling.framework`
- **Tier:** Tier 1 — Userspace NLP
- **Notes:** Lexicon/language modeling library used by AppKit/CoreNLP.
- **Stub:** `LanguageModeling.framework/Versions/A/LanguageModeling` (`1.0.0 / 1.0.0`, **82** symbols: 0 classes, 55 functions, 0 text consts, 27 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/LanguageModeling.framework/Versions/A/LanguageModeling`
  - **Functions:** `_LMLanguageModelAdaptationIsEnabled`, `_LMLanguageModelAddTokenForString`, `_LMLanguageModelApplyExponentialDecay`, `_LMLanguageModelConditionalProbability`, `_LMLanguageModelConditionalProbabilityVector`, `_LMLanguageModelConditionalProbabilityVectorWithEffectiveOrders`, `_LMLanguageModelConditionalProbabilityWithEffectiveOrder`, `_LMLanguageModelConvertToExternalTokenIDs`, `_LMLanguageModelConvertToInternalTokenIDs`, `_LMLanguageModelCountDynamicNgrams`, `_LMLanguageModelCreate`, `_LMLanguageModelCreateConditionalProbabilityExplanation`, `_LMLanguageModelCreateExemplarCharacterStringForLocale`, `_LMLanguageModelCreatePredictionEnumerator`, `_LMLanguageModelCreateStringForSpecialTokenID` *(+40 more)*
  - **Constants (sample):** `_kLMLanguageModelAdaptationEnabledKey`, `_kLMLanguageModelAdaptationVersionNumberKey`, `_kLMLanguageModelAppContextKey`, `_kLMLanguageModelBundleKey`, `_kLMLanguageModelCacheModelWeightKey`, `_kLMLanguageModelColloquialRegister`, `_kLMLanguageModelContextIdentifierKey`, `_kLMLanguageModelCustomDynamicResourceDirectoryKey`, `_kLMLanguageModelCustomResourceDirectoryKey`, `_kLMLanguageModelDefaultRegister`, `_kLMLanguageModelDynamicModelOrderKey`, `_kLMLanguageModelDynamicModelWeightKey`, `_kLMLanguageModelDynamicNgramCountThresholdKey`, `_kLMLanguageModelDynamicNgramWeightsKey`, `_kLMLanguageModelDynamicTotalUnigramCountThresholdKey` *(+12 more)*

### `MFiAuthentication.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires MFi hardware authentication coprocessor/kernel support.
- **Stub:** `MFiAuthentication.framework/Versions/A/MFiAuthentication` (`1.0.0 / 1.0.0`, **212** symbols: 0 classes, 15 functions, 194 text consts, 3 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/MFiAuthentication.framework/Versions/A/MFiAuthentication`
  - **Functions:** `_GetCertClass`, `_GetRandomDigest`, `_IapAuthCertSerial`, `_IapAuthCertVerify`, `_IapAuthChallengeVerify`, `_IapAuthGetCertClass`, `_IapAuthRandomNumber`, `_IapAuthVerifyCertSerialNumber`, `_RandomBytes`, `_VerifyCertAuthority`, `_VerifyCertSerialNumber`, `_VerifyNonceSigned`, `__SecKeyVerifySignedSHA1_Transform`, `_getNumRevokedAuthICBatches`, `_getRevokedAuthICBatches`
  - **Constants:** `_kAuthCertBufferKey`, `_kAuthNonceBufferKey`, `_kAuthResponseBufferKey`

### `MapsSupport.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `MapsSupport.framework/Versions/A/MapsSupport` (`1.0.0 / 1.0.0`, **43** symbols: 11 classes, 15 functions, 0 text consts, 6 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/MapsSupport.framework/Versions/A/MapsSupport`
  - **ObjC classes:** `MSPBookmarkStorage`, `MSPCompanionSyncedItem`, `MSPDirectionsSearch`, `MSPDroppedPin`, `MSPPin`, `MSPPinStorage`, `MSPPlaceBookmark`, `MSPQuerySearch`, `MSPRegionBookmark`, `MSPRouteBookmark`, `MSPSearchRequestStorage`
  - **Functions:** `_MSPBookmarkStorageArrayFromPropertyList`, `_MSPBookmarkStorageReadFrom`, `_MSPCompanionSyncedItemReadFrom`, `_MSPDirectionsSearchReadFrom`, `_MSPDroppedPinReadFrom`, `_MSPPinReadFrom`, `_MSPPinStorageReadFrom`, `_MSPPlaceBookmarkReadFrom`, `_MSPPropertyListFromBookmarkStorageArray`, `_MSPPropertyListFromSearchRequestStorageArray`, `_MSPQuerySearchReadFrom`, `_MSPRegionBookmarkReadFrom`, `_MSPRouteBookmarkReadFrom`, `_MSPSearchRequestStorageArrayFromPropertyList`, `_MSPSearchRequestStorageReadFrom`
  - **Constants:** `_MSPBookmarksKey`, `_MSPBookmarksVersionCurrent`, `_MSPBookmarksVersionKey`, `_MSPHistoryKey`, `_MSPHistoryVersionCurrent`, `_MSPHistoryVersionKey`

### `Netrb.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires 10.10 kernel/daemon network bridge (`netrb`).
- **Stub:** `Netrb.framework/Versions/A/Netrb` (`1.0.0 / 1.0.0`, **37** symbols: 0 classes, 20 functions, 2 text consts, 15 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/Netrb.framework/Versions/A/Netrb`
  - **Functions:** `_NETRBClientSendNotification`, `_NETRBDebugLog`, `_NETRBEndPointCleanup`, `_NETRBErrorLog`, `_NETRBInfoLog`, `_NETRBLogCreate`, `_NETRBNoticeLog`, `_NETRBXPCCleanup`, `_NETRBXPCCreate`, `_NETRBXPCEndPointCreate`, `_NETRBXPCSetupAndSend`, `__NETRBClientCopyFixtureForwardedPorts`, `__NETRBClientCreate`, `__NETRBClientDestroy`, `__NETRBClientGetDynamicStoreKey` *(+5 more)*
  - **Constants:** `_netrbClientAnyExternal`, `_netrbClientDeviceType`, `_netrbClientForwardedHighPort`, `_netrbClientForwardedLowPort`, `_netrbClientInterfaceEndAddress`, `_netrbClientInterfaceInstance`, `_netrbClientInterfaceMTU`, `_netrbClientInterfaceName`, `_netrbClientInterfaceNetworkMask`, `_netrbClientInterfaceSpeed`, `_netrbClientInterfaceStartAddress`, `_netrbClientMACAddress`, `_netrbClientMACUUID`, `_netrbClientNotificationKey`, `_netrbClientSocketFD`

### `NyxAudioAnalysis.framework`
- **Tier:** Tier 2 — Audio DSP
- **Notes:** Audio BPM/energy/analysis DSP library.
- **Stub:** `NyxAudioAnalysis.framework/Versions/A/NyxAudioAnalysis` (`1.0.0 / 1.0.0`, **12** symbols: 0 classes, 12 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/NyxAudioAnalysis.framework/Versions/A/NyxAudioAnalysis`
  - **Functions:** `_NyxAudioAnalysisCreateCFRepresentation`, `_NyxAudioAnalysisDispose`, `_NyxAudioAnalysisGetParameter`, `_NyxAudioAnalysisGetProperty`, `_NyxAudioAnalysisGlobalCopyKeys`, `_NyxAudioAnalysisInitialize`, `_NyxAudioAnalysisNew`, `_NyxAudioAnalysisProcess`, `_NyxAudioAnalysisPushAudio`, `_NyxAudioAnalysisReset`, `_NyxAudioAnalysisSetParameter`, `_NyxAudioAnalysisSetProperty`

### `OSInstaller.framework`
- **Tier:** Tier 2 — Split from OSInstall
- **Notes:** Absorbed 102 symbols removed from 10.9 `Install.framework/Frameworks/OSInstall.framework`.
- **Stub:** `OSInstaller.framework/Versions/A/OSInstaller` (`1.0.0 / 660.0.0`, **218** symbols: 22 classes, 84 functions, 0 text consts, 27 data consts, 63 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/OSInstaller.framework/Versions/A/OSInstaller`
  - **Matching removed 10.9 private symbols:** {'Install.framework/Frameworks/OSInstall.framework/Versions/A/OSInstall': 102}
  - **ObjC classes:** `OSIAIPostInstall`, `OSIAttachLoggingElement`, `OSICleanUpElement`, `OSIConvertToCS`, `OSIEraseDiskElement`, `OSIInstallElement`, `OSIInstallQueueElement`, `OSIInstallRecoverySystemElement`, `OSIMessageTracer`, `OSIMigrateElement`, `OSIPreSizingElement`, `OSIPrepareVolumeElement`, `OSIReapPreviousSystem`, `OSIReapableSpaceChecker`, `OSIRepairDiskElement`, `OSIRunEFIUpdaterTool`, `OSIRunSMCUpdaterTool`, `OSISyntheticChoice`, `OSISystemProfiler`, `OSInstallController` *(+2 more)*
  - **Functions:** `_BRBLLogFunc`, `_BRCopyActiveBootPartitions`, `_BRCopyBootFiles`, `_BRCopyBootFilesToDir`, `_BREraseBootFiles`, `_BRUpdateBootFiles`, `__daDone`, `__writeResource`, `_addKextToAlertDict`, `_addToArrayIfAbsent`, `_beQuiet`, `_checkPath`, `_checkRebuildAllCaches`, `_checkUpdateCachesAndBoots`, `_check_csfde` *(+69 more)*
  - **Constants (sample):** `_OSIMTDomainKey`, `_OSIMTFieldsKey`, `_OSProductManagerAutomationFile`, `_OSProductManagerCompatUpdateIdentifier`, `_OSProductManagerIAEndDate`, `_OSProductManagerIAEndProgressPercentage`, `_OSProductManagerIAEndTimeEstimate`, `_OSProductManagerIALogFile`, `_OSProductManagerMutableProductName`, `_OSProductManagerNetworkName`, `_OSProductManagerODSDiscName`, `_OSProductManagerODSDiscURL`, `_OSProductManagerODSShareName`, `_OSProductManagerProductCookieFileName`, `_OSProductManagerProductCookieURLKey` *(+12 more)*

### `Parsec.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Yosemite Spotlight Suggestions (`parsecd`) server API; contains statically linked FairPlay symbols.
- **Stub:** `Parsec.framework/Versions/A/Parsec` (`1.0.0 / 917.33.0`, **849** symbols: 46 classes, 93 functions, 640 text consts, 24 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/Parsec.framework/Versions/A/Parsec`
  - **Matching removed 10.9 public symbols:** {'MediaToolbox.framework': 1}
  - **Matching removed 10.9 private symbols:** {'CommerceKit.framework/Versions/A/CommerceKit': 741} *(shared statically linked FairPlay/CoreADI `_fp_dh_*` symbols, not a framework split)*
  - **ObjC classes:** `PRSAbandonmentFeedback`, `PRSApp`, `PRSBagHandler`, `PRSBaseCardSection`, `PRSCardSection`, `PRSColumnSection`, `PRSCoreDuet`, `PRSDecoder`, `PRSDescriptionCardSection`, `PRSEngagementFeedback`, `PRSFairPlaySAPSession`, `PRSFakeQueryTask`, `PRSFeedback`, `PRSImage`, `PRSLinkEntry`, `PRSLinkTableCardSection`, `PRSLogisticRegressionEngine`, `PRSLogisticWithNaiveBayesEngine`, `PRSMapsEngagementFeedback`, `PRSMovie` *(+26 more)*
  - **Functions:** `_Fc3vhtJDvr`, `_IPaI1oem5iL`, `_Mib5yocT`, `_PRSLogInit`, `_cp2g1b9ro`, `_decodeImage`, `_decodeImageAlignment`, `_decodeImageArray`, `_decodeTextAlignment`, `_fp_dh_005a19204735b270dd6d11527e7492a4`, `_fp_dh_01fe574cae31c539d4b1285b56f8bfd5`, `_fp_dh_02899719ce8c49c77cb06d56e843512f`, `_fp_dh_052b19bf80497015b9edfaef5db20ee4`, `_fp_dh_0beadc59d1390865287e2355ed48c396`, `_fp_dh_155e266a7059c7d99324bc1338a3686a` *(+78 more)*
  - **Constants (sample):** `_PRSFairPlayErrorDomain`, `_fp_dh_073c37ed4bf9050403483bcbc5725322`, `_fp_dh_087cc9472bdc0ad21fc22cb0da26dc00`, `_fp_dh_1612482650634ebdddc04c3a01568195`, `_fp_dh_2735339b87dfe0d4277c8821598c4081`, `_fp_dh_28fb40e37839083ecf58d9c3b58204b4`, `_fp_dh_2e6f51e4d7c502736c63b74962d81b60`, `_fp_dh_33b57e134a63311ba9afd77646167b6b`, `_fp_dh_4663346dc3c483054a7d96ec33932ac1`, `_fp_dh_62aaf6948e775e6e201ba937adb9d207`, `_fp_dh_648b8b5c9a16331c3c62ea89bc956226`, `_fp_dh_a3120b79aab4b4a49bed4e68f92aa5e9`, `_fp_dh_a6e857f1a6e4276609da727447879e93`, `_fp_dh_ac0942c4ee826d185e125f123fffe9b1`, `_fp_dh_b7bf9f4d77068fa02c8be61d61c75937` *(+9 more)*

### `ParsecUI.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Yosemite Spotlight Suggestions (`parsecd`) server API; contains statically linked FairPlay symbols.
- **Stub:** `ParsecUI.framework/Versions/A/ParsecUI` (`1.0.0 / 917.33.0`, **182** symbols: 64 classes, 31 functions, 4 text consts, 17 data consts, 2 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/ParsecUI.framework/Versions/A/ParsecUI`
  - **ObjC classes:** `PRSAppearanceTextField`, `PRSAssistantPreviewController`, `PRSCalculationResult`, `PRSCalculatorResult`, `PRSCardSectionSliceViewController`, `PRSColumnsSliceView`, `PRSColumnsSliceViewController`, `PRSConversion`, `PRSConversionResult`, `PRSCurrencyConversionResult`, `PRSDescriptionSliceView`, `PRSDescriptionSliceViewController`, `PRSDictionaryResult`, `PRSEncyclopediaPreviewController`, `PRSFTEController`, `PRSImageView`, `PRSLevelIndicatorView`, `PRSLinkButton`, `PRSLinkTableSliceView`, `PRSLinkTableSliceViewController` *(+44 more)*
  - **Functions:** `_PRSBodyColor`, `_PRSBodyFont`, `_PRSCircledImage`, `_PRSCircledRect`, `_PRSDescriptionBodyColorOfWeight`, `_PRSDescriptionBodyFontOfWeightSize`, `_PRSDescriptionBodyLineSpacingOfSize`, `_PRSDescriptionTitleColorOfWeight`, `_PRSDescriptionTitleFontOfWeight`, `_PRSHeaderColor`, `_PRSHeaderFont`, `_PRSLinkColor`, `_PRSMicroFont`, `_PRSQuaternaryColor`, `_PRSRowKeyColorOfWeight` *(+16 more)*
  - **Constants (sample):** `_PRSPreviewViewClosedNotification`, `_PRSResultDidUpdate`, `__SPStartedPlaying`, `_connectionToService`, `_gFTELearnMoreString`, `_gFTELocString1`, `_gFTELocString2`, `_gLocaleSupported`, `_gParsecReady`, `_gParsecSupported`, `_gQueryId`, `_gSplitText`, `_gStatsDictionary`, `_gSupportedServices`, `_gWebSearchSupported` *(+2 more)*

### `PersistentConnection.framework`
- **Tier:** Tier 3 — System / Private Apple Service
- **Notes:** Apple-internal Yosemite private framework (daemon, auth, Continuity, or app-private service).
- **Stub:** `PersistentConnection.framework/Versions/A/PersistentConnection` (`1.0.0 / 1.0.0`, **132** symbols: 6 classes, 14 functions, 0 text consts, 9 data consts, 97 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PersistentConnection.framework/Versions/A/PersistentConnection`
  - **ObjC classes:** `PCConnectionManager`, `PCInterfaceMonitor`, `PCLogging`, `PCPersistentInterfaceManager`, `PCPersistentTimer`, `PCSimpleTimer`
  - **Functions:** `_PCSettingsGetClassPollInterval`, `_PCSettingsGetClassPushEnabled`, `_PCSettingsGetForceManualWhenRoamingForMCCAccount`, `_PCSettingsGetGlobalMCCForceManualWhenRoaming`, `_PCSettingsGetPollInterval`, `_PCSettingsGetStyle`, `_PCSettingsPurgeDictionariesExceptForCurrent`, `_PCSettingsSetClassPollInterval`, `_PCSettingsSetClassPushEnabled`, `_PCSettingsSetDefaultStyle`, `_PCSettingsSetForceManualWhenRoamingForMCCAccount`, `_PCSettingsSetGlobalMCCForceManualWhenRoaming`, `_PCSettingsSetStyle`, `__PCSettingsGetStyle`
  - **Constants:** `_PCForceDemoMaxKeepAliveIntervalKey`, `_PCForceMinKeepAliveIntervalKey`, `_PCIntervalCacheChangedNotification`, `_PCIntervalCacheDateKey`, `_PCIntervalCacheKeepAliveIntervalKey`, `_PCPersistentConnectionBundleIdentifier`, `_PCPreferencesDidChangeNotification`, `_PCSettingsMobileMeOTASyncAccountIdentifier`, `_PCWiFiInterfaceNameKey`

### `PhotoLibrary.framework`
- **Tier:** Tier 2 — Photos Framework
- **Notes:** Yosemite Photos app integration library.
- **Stub:** `PhotoLibrary.framework/Versions/A/Frameworks/PhotosFormats.framework/Versions/A/PhotosFormats` (`1.0.0 / 209.51.0`, **33** symbols: 8 classes, 11 functions, 2 text consts, 4 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibrary.framework/Versions/A/Frameworks/PhotosFormats.framework/Versions/A/PhotosFormats`
  - **ObjC classes:** `PFAssetAdjustments`, `PFSlowMotionConfiguration`, `PFSlowMotionRampConfiguration`, `PFSlowMotionTimeRangeMapper`, `PFSlowMotionTimeRangeMapperScaledRegion`, `PFSlowMotionUtilities`, `PFVideoAVObjectBuilder`, `PFVideoAdjustments`
  - **Functions:** `_PFSlowMotionUtilitiesCreateErrorWithDescription`, `_PFVideoAVCFObjectBuilderCopyAVCFAsset`, `_PFVideoAVCFObjectBuilderCreateErrorWithDescription`, `_PFVideoAVCFObjectBuilderCreateExportSessionWithExportPreset`, `_PFVideoAVCFObjectBuilderCreatePlayerItem`, `_PFVideoAVCFObjectBuilderCreateWithVideoAsset`, `_PFVideoAVCFObjectBuilderDefaultVideoAdjustments`, `_PFVideoAVCFObjectBuilderGetAudioMix`, `_PFVideoAVCFObjectBuilderGetMutableComposition`, `_PFVideoAVCFObjectBuilderGetTypeID`, `___PFVideoAVCFObjectBuilderClassInitialize`
  - **Constants:** `_PFAssetAdjustmentsBaseVersionKey`, `_PFAssetAdjustmentsDataBlobKey`, `_PFAssetAdjustmentsFormatIdentifierKey`, `_PFAssetAdjustmentsFormatVersionKey`
- **Stub:** `PhotoLibrary.framework/Versions/A/PhotoLibrary` (`1.0.0 / 209.51.0`, **14** symbols: 5 classes, 0 functions, 2 text consts, 2 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibrary.framework/Versions/A/PhotoLibrary`
  - **ObjC classes:** `PHLIngestAdjustment`, `PHLIngestAsset`, `PHLIngestController`, `PHLIngestRequest`, `PHLMutableIngestRequest`
  - **Constants:** `_kPHLErrorDomain_Ingest`, `_kPHLLogDomain_Ingest`

### `PhotoLibraryPrivate.framework`
- **Tier:** Tier 2 — Photos Framework
- **Notes:** Large Photos internal suite (includes `UXKit`, `PhotoFoundation`, `MediaConversionService`, etc.).
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/Faces.framework/Versions/A/Faces` (`1.0.0 / 3.67.0`, **23** symbols: 10 classes, 0 functions, 0 text consts, 13 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/Faces.framework/Versions/A/Faces`
  - **ObjC classes:** `FCSError`, `FCSFace`, `FCSFaceGroup`, `FCSFaceprint`, `FCSImage`, `FCSImageMetaData`, `FCSObject`, `FCSPerson`, `FCSSuggestionResult`, `FacesApi`
  - **Constants:** `_FCSErrorDataInconsistency`, `_FCSErrorRepresentativeFaceNotFound`, `_FCSErrorStorageError`, `_FCSNotificationEnableNamingFlow`, `_FCSNotificationFacesEngineReady`, `_FCSNotificationGroupingFinished`, `_FCSNotificationGroupingStarted`, `_FCSNotificationSuggestionsGenerationFinished`, `_FacesParamLimit`, `_FacesParamScope`, `_FacesScopeEvent`, `_FacesScopeGlobal`, `_FacesWorkingDirectory`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/Faces.framework/Versions/A/Frameworks/FaceCoreEmbedded.framework/Versions/A/FaceCoreEmbedded` (`1.0.0 / 3.9.10`, **59** symbols: 6 classes, 6 functions, 0 text consts, 42 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/Faces.framework/Versions/A/Frameworks/FaceCoreEmbedded.framework/Versions/A/FaceCoreEmbedded`
  - **ObjC classes:** `FCEFace`, `FCEFaceDetector`, `FCEFaceprint`, `FCEImage`, `FCELandmark`, `FCESimilarityMatrixUtils`
  - **Functions:** `_FCEFaceDetectionParameters`, `_FCEFastFaceDetectionParameters`, `_FCEKeypointTrackingParameters`, `_FCEPreciseDetectionParameters`, `_FCESmallDetectionParameters`, `_FCEStandardTrackingParameters`
  - **Constants (sample):** `_FCEDetectionParamDetectionRegion`, `_FCEDetectionParamEnhancedEyesAndMouthLocalization`, `_FCEDetectionParamInitialAngle`, `_FCEExtractionParamEnhancedEyesAndMouthLocalization`, `_FCEExtractionParamExtractBlink`, `_FCEExtractionParamExtractFaceBlur`, `_FCEExtractionParamExtractFaceprint`, `_FCEExtractionParamExtractLandmarkPoints`, `_FCEExtractionParamExtractSmile`, `_FCEExtractionParamInitialAngle`, `_FCEFaceBlurScore`, `_FCEFaceBlurred`, `_FCEFaceDetectorErrorDomain`, `_FCEFaceExpressionLeftEyeClosed`, `_FCEFaceExpressionLeftEyeClosedScore` *(+27 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/Geode.framework/Versions/A/Geode` (`1.0.0 / 209.51.0`, **1399** symbols: 171 classes, 257 functions, 50 text consts, 301 data consts, 449 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/Geode.framework/Versions/A/Geode`
  - **ObjC classes:** `DGAdjustmentsIntensityOperation`, `DGBWBilateralConvolution`, `DGBiasFilter`, `DGBilateralConvolution`, `DGBilateralFilter`, `DGBilateralSliceConvolution`, `DGBrightnessContrastFilter`, `DGBrushCursor`, `DGBrushCursorCacheItem`, `DGBrushStroke`, `DGBrushStrokeCIImageProvider`, `DGBufferProcessingAdapter`, `DGBurnFilter`, `DGCIBitmapRenderer`, `DGChromaticAberrationFilter`, `DGChromaticAberrationOperation`, `DGCloneFilter`, `DGCloneProcessor`, `DGColorBalanceFilter`, `DGColorCastCorrectionFilter` *(+151 more)*
  - **Functions:** `_CGPointOffset`, `_CGPointScale`, `_CGRectFlipInRect`, `_CGRectGrowInRect`, `_CGRectScale`, `_CGRectShrinkInRect`, `_CGSizeScale`, `_CGVectorOffset`, `_CGVectorScale`, `_ConvertREDEYEFORMATtoYCbCr`, `_ConvertRedChannel2toY`, `_ConvertRedChannel5toY`, `_ConvertYCbCrtoREDEYEFORMAT`, `_CreateAdobeLinearRGB`, `_CreateAdobeRGB` *(+242 more)*
  - **Constants (sample):** `_DGBitsPerComponentsPtr`, `_DGCSDataDepth`, `_DGCSDataLayout`, `_DGComponentCountsPtr`, `_DGFormatAlphaInfoPtr`, `_DGFormatColorModelsPtr`, `_DGFormatFloatInfoPtr`, `_DGFormatsPtr`, `_kDGAttributeActionName`, `_kDGAttributeAdvanced`, `_kDGAttributeAdvancedDisplayName`, `_kDGAttributeClass`, `_kDGAttributeCustomViewIdentifier`, `_kDGAttributeDefault`, `_kDGAttributeDisableBrushSupport` *(+286 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/MediaConversionService.framework/Versions/A/MediaConversionService` (`1.0.0 / 209.51.0`, **44** symbols: 5 classes, 0 functions, 0 text consts, 34 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/MediaConversionService.framework/Versions/A/MediaConversionService`
  - **ObjC classes:** `PAImageConversionServiceClient`, `PAMediaConversionServiceImageMetadataPolicy`, `PAMediaConversionServiceImagingUtilities`, `PAMediaConversionServiceSharedPhotoStreamImageMetadataPolicy`, `PAVideoConversionServiceClient`
  - **Constants (sample):** `_PAMediaConversionServiceBookmarkKey`, `_PAMediaConversionServiceConversionEndDateKey`, `_PAMediaConversionServiceConversionStartDateKey`, `_PAMediaConversionServiceErrorDomain`, `_PAMediaConversionServiceErrorOffendingItemNameKey`, `_PAMediaConversionServiceFileSizeKey`, `_PAMediaConversionServiceFormatConversionOnlyKey`, `_PAMediaConversionServiceJobGroupIdentifierKey`, `_PAMediaConversionServiceJobIdentifierKey`, `_PAMediaConversionServiceJobStatusKey`, `_PAMediaConversionServiceMetadataPolicyKey`, `_PAMediaConversionServiceOptionAVIncludeMetadataKey`, `_PAMediaConversionServiceOptionAVMetadataDescriptionKey`, `_PAMediaConversionServiceOptionAVMetadataIncludeLocationKey`, `_PAMediaConversionServiceOptionAVMetadataKeywordsKey` *(+19 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/Moments.framework/Versions/A/Moments` (`1.0.0 / 209.51.0`, **45** symbols: 14 classes, 8 functions, 2 text consts, 7 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/Moments.framework/Versions/A/Moments`
  - **ObjC classes:** `MTAnalysisDataProvider`, `MTCachingModelInstanceStore`, `MTFetchingModelInstanceStore`, `MTGenerationAndAnalysisMomentProcessor`, `MTGenerationDataProvider`, `MTModelChanges`, `MTMomentGenerationDataProvider`, `MTMomentManager`, `MTMomentManagerStatistics`, `MTMomentModelSupport`, `MTMomentProcessor`, `MTMomentStateStore`, `MTNetworkObserver`, `MTPlacesUpdater`
  - **Functions:** `_collectionPropertiesToLoadFromLibrary`, `_debugLogQOS`, `_isValidLibrary`, `_momentPropertiesToLoadFromLibrary`, `_versionPropertiesToLoadFromLibrary`, `_versionPropertiesToMonitorFromLibrary`, `_versionsForMomentRebuildFilter`, `_yearPropertiesToLoadFromLibrary`
  - **Constants:** `_MTMomentErrorDomain`, `_MTTraceSubsystem`, `_MTTraceSubsystemDataManagement`, `_MTTraceSubsystemMomentManager`, `_MTTraceSubsystemPhotomoments`, `_MTTraceSubsystemPhotomomentsQOS`, `_PTPlacesUpdaterLogDomain`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/MomentsLibrary.framework/Versions/A/MomentsLibrary` (`1.0.0 / 209.51.0`, **42** symbols: 18 classes, 4 functions, 0 text consts, 2 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/MomentsLibrary.framework/Versions/A/MomentsLibrary`
  - **ObjC classes:** `PLMomentAnalyzer`, `PLMomentAnalyzerGeoRequestInfo`, `PLMomentAnalyzerQueue`, `PLMomentAnalyzerWorkThread`, `PLMomentCluster`, `PLMomentClustering`, `PLMomentGeneration`, `PLMomentListCluster`, `PLMomentListClustering`, `PLMomentNameInfo`, `PLMomentNode`, `PLMomentNodeCache`, `PLMomentTemporalSnapshot`, `PLRevGeoCompoundNameInfo`, `PLRevGeoLocationInfo`, `PLRevGeoPlace`, `PLRevGeoPlaceInfo`, `PLRevGeoRepresentativeNameInfo`
  - **Functions:** `_MomentsFrameworkBundle`, `_PLMomentsCanUseLocation`, `_PLMomentsLocalizedFrameworkString`, `_geoServicesConfigurationChangedNotification`
  - **Constants:** `_MomentsHomeLocationName`, `_PLMomentsLibraryTraceSubsystem`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/Mondrian.framework/Versions/A/Mondrian` (`1.0.0 / 209.51.0`, **302** symbols: 71 classes, 45 functions, 11 text consts, 102 data consts, 2 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/Mondrian.framework/Versions/A/Mondrian`
  - **ObjC classes:** `AXTextField`, `MOAssetsLayout`, `MOAssetsMediaView`, `MOAssetsView`, `MOCollectionView`, `MOFast2DIndex`, `MOImageDiskCache`, `MOLRUCache`, `MOLiveUpdateController`, `MOLogger`, `MOLoggingStore`, `MOMSMonitoringProcessInfo`, `MOMSMonitoringSystemInfo`, `MOMediaFileSystemItem`, `MOMediaItem`, `MOMediaItemsCache`, `MOMediaRedRockItem`, `MOMediaSection`, `MOMediaSectionsCache`, `MOMediaView` *(+51 more)*
  - **Functions:** `_GridRectEdgeOppositeEdge`, `_MOAVAssetCreateThumbnailWithURL`, `_MOAssetsViewCustomStyleCellRegistration`, `_MOAssetsViewCustomStyleDefaultCellRegistration`, `_MOAssetsViewCustomStyleDefaultHeaderViewRegistration`, `_MOAssetsViewCustomStyleHeaderViewRegistration`, `_MOAssetsViewCustomStyleSupplementaryViewRegistration`, `_MOBenchmarkGetMemory`, `_MOCGImageCreateThumbnailWithData`, `_MOCGImageCreateThumbnailWithURL`, `_MOCGImageCreateWithData`, `_MOCGImageCreateWithDataInDeviceRGB`, `_MOCGImageCreateWithURL`, `_MOCGImageDecompressImage`, `_MOCGImageDecompressImageInDeviceRGB` *(+30 more)*
  - **Constants (sample):** `_MOErrorDomain`, `_MOMediaViewCellDefaultReuseIdentifier`, `_MOMediaViewLayoutOptionsDescriptionControl`, `_MOMediaViewLayoutOptionsDescriptionControlTypeCheckbox`, `_MOMediaViewLayoutOptionsDescriptionControlTypeEdgeInsets`, `_MOMediaViewLayoutOptionsDescriptionControlTypeSection`, `_MOMediaViewLayoutOptionsDescriptionControlTypeSize`, `_MOMediaViewLayoutOptionsDescriptionControlTypeSlider`, `_MOMediaViewLayoutOptionsDescriptionControlTypeStepper`, `_MOMediaViewLayoutOptionsDescriptionControlTypeTextfield`, `_MOMediaViewLayoutOptionsDescriptionDefault`, `_MOMediaViewLayoutOptionsDescriptionKeypath`, `_MOMediaViewLayoutOptionsDescriptionLabel`, `_MOMediaViewLayoutOptionsDescriptionMax`, `_MOMediaViewLayoutOptionsDescriptionMin` *(+87 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PAImaging.framework/Versions/A/PAImaging` (`1.0.0 / 209.51.0`, **1092** symbols: 383 classes, 54 functions, 19 text consts, 47 data consts, 206 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PAImaging.framework/Versions/A/PAImaging`
  - **ObjC classes:** `CropAspectContext`, `CropInteractionContext`, `CropRotationContext`, `CropZoomContext`, `IPAAdjustmentLiveUpgrader`, `IPAAdjustmentLiveUpgrader_EnsureEffectVersionInBounds`, `IPAAdjustmentLiveUpgrader_EnsureNewCropValid`, `IPAAdjustmentLiveUpgrader_FixEffectNameFromSochiAuto`, `IPAAdjustmentLiveUpgrader_FlattenWhiteBalance`, `IPAAdjustmentLiveUpgrader_LegacyEffect`, `IPAAdjustmentLiveUpgrader_MigrateCropAutoToSharedKeys`, `IPAAdjustmentLiveUpgrader_MigrateCurves`, `IPAAdjustmentLiveUpgrader_MigrateWhiteBalance`, `IPAAdjustmentLiveUpgrader_RawDecodeTypes`, `IPAAdjustmentLiveUpgrader_RemapHighlightShadowsV1`, `IPAAdjustmentLiveUpgrader_SmartBWAutoKeys`, `IPAAdjustmentLiveUpgrader_SmartBWOffsetStrength`, `IPAAdjustmentLiveUpgrader_SmartColorAuto`, `IPAAdjustmentLiveUpgrader_SmartToneAuto`, `IPAAdjustmentRepairer` *(+363 more)*
  - **Functions:** `_CATransform3DFromNSString`, `_CGAffineTransformFromNSString`, `_CGVectorEqualWithAbsError`, `_NSStringFromCATransform3D`, `_NSStringFromCGAffineTransform`, `_NSStringFromEditStatus`, `_PAAnimationDuration`, `_PAImplicitAnimationEnabled`, `_PALayerTraceBuffer`, `_PAMaskSupplier_getScaledPixels`, `__ATFIsAutomated`, `__ATFLog1PerformanceNumber`, `__ATFLogError`, `__ATFLogErrorString`, `__ATFLogInfo` *(+39 more)*
  - **Constants (sample):** `_PACanvasItemViewFrameSizeDidChangeNotification`, `_PAImageItemViewDidChangeDisplayNotification`, `_PAImageItemViewOldBackingScaleFactorUserInfoKey`, `_gAutoCalcTrace`, `_gDebugFileNumber`, `_g_extensions`, `_g_sharedPAGLUtilities`, `_g_sharedShaderSupport`, `_g_supportsARBFragmentProgram`, `_kIPADebugAnimationAssertLayerDrawCount`, `_kIPADebugAnimationDumpLayerTree`, `_kIPADebugAnimationHideBackgroundLayer`, `_kIPADebugAnimationHideDestinationLayer`, `_kIPADebugAnimationHideSourceLayer`, `_kIPADebugAnimationShowLayerBorder` *(+32 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PAImagingCore.framework/Versions/A/PAImagingCore` (`1.0.0 / 209.51.0`, **387** symbols: 136 classes, 8 functions, 10 text consts, 11 data consts, 86 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PAImagingCore.framework/Versions/A/PAImagingCore`
  - **ObjC classes:** `IPAAdjustmentShim`, `IPACropOperation`, `IPAGeometryConverter`, `IPAHistogramDifferencer`, `IPAOperation`, `IPAPhotoEffect`, `IPAPhotoEffectFilter`, `IPAPhotoEffectOperation`, `IPARenderedImageData`, `IPASmartBlackAndWhiteOperation`, `PA2DBuffer`, `PA2DBufferContiguousBacking`, `PA2DBufferContiguousTemporaryBacking`, `PA2DBufferLazySourceBacking`, `PA2DBufferPurgeableContiguousBacking`, `PA2DBufferPurgeableTiledBacking`, `PA2DBufferTiledBacking`, `PA2DMutableBuffer`, `PA2DMutablePurgeableBuffer`, `PAAVAssetRequest` *(+116 more)*
  - **Functions:** `_CompareLab`, `_PARenderPipelineDumpCIImageToDisk`, `_PARenderPipeline_CalculateGeometry`, `_PARenderPipeline_RenderType_CalculateGeometry`, `_PARenderPipeline_StraightenCrop`, `_PARenderPipeline_legacyCropRectForInputSize`, `_PA_NSStringFromExportToFileCollisionPolicy`, `_writeBitmapContextToTIFF`
  - **Constants:** `_IPACIFilter_PhotoEffect`, `_IPAPhotoEffectFilter_Input_EffectNumber`, `_IPAPhotoEffectFilter_Input_EffectVersion`, `_IPAPhotoEffectOperation_Input_EffectNumber`, `_IPAPhotoEffectOperation_Input_EffectVersion`, `_PADiscreteFileLoadRequest_urlKey`, `_PAImagingErrorDomain`, `_PALoadRequest_CGOptionsKey`, `_PALoadRequest_imageSizePolicyKey`, `_PANonLocalizedErrorKey`, `_PAValidationErrorsKey`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PMR.framework/Versions/A/PMR` (`1.0.0 / 209.51.0`, **85** symbols: 30 classes, 14 functions, 1 text consts, 3 data consts, 7 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PMR.framework/Versions/A/PMR`
  - **ObjC classes:** `PMR`, `PMRAbstractTimer`, `PMRActivity`, `PMRArrayLogger`, `PMRBlockObserver`, `PMRCSVFormatter`, `PMRCodeLocation`, `PMRCounterTimer`, `PMRDataSet`, `PMRFileLogger`, `PMRFilterObserver`, `PMRFormatter`, `PMRHistogram`, `PMRJSONFormatter`, `PMRKeepaliveTimer`, `PMRLogger`, `PMRMeasurement`, `PMRMeasurementFilter`, `PMRMeasurementList`, `PMRMedMadMeasurementFilter` *(+10 more)*
  - **Functions:** `_pmr_absolute_time`, `_pmr_absolute_time_seconds`, `_pmr_stopwatch_create`, `_pmr_stopwatch_init`, `_pmr_stopwatch_microseconds`, `_pmr_stopwatch_milliseconds`, `_pmr_stopwatch_nanoseconds`, `_pmr_stopwatch_release`, `_pmr_stopwatch_reset`, `_pmr_stopwatch_restart`, `_pmr_stopwatch_running`, `_pmr_stopwatch_seconds`, `_pmr_stopwatch_start`, `_pmr_stopwatch_stop`
  - **Constants:** `_PMRDurationUnits`, `_PMRFPSUnits`, `_PMRTimestampUnits`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoFoundation.framework/Versions/A/PhotoFoundation` (`1.0.0 / 209.51.0`, **649** symbols: 159 classes, 138 functions, 12 text consts, 42 data consts, 139 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoFoundation.framework/Versions/A/PhotoFoundation`
  - **ObjC classes:** `PFAction`, `PFActionGroup`, `PFActionLog`, `PFActionSemaphore`, `PFApertureFormatter`, `PFAppPMR`, `PFAssertionHandler`, `PFAssertionInfo`, `PFAssertionPolicyAbort`, `PFAssertionPolicyAlert`, `PFAssertionPolicyAlertRadar`, `PFAssertionPolicyComposite`, `PFAssertionPolicyCrashReport`, `PFAssertionPolicyDebuggerFatal`, `PFAssertionPolicyDebuggerWarning`, `PFAssertionPolicyLog`, `PFAssertionPolicyThrow`, `PFAssertionPolicyThrowAlways`, `PFAssertionPolicyUnique`, `PFAssertionPolicyUnitTest` *(+139 more)*
  - **Functions:** `_NSStringFromPFIntPoint`, `_NSStringFromPFIntRect`, `_NSStringFromPFIntSize`, `_PFAspectRatioToWholeLengths`, `_PFCMTimeDescription`, `_PFCMTimeFromQTTimeString`, `_PFCMTimeRangeDescription`, `_PFCMTimeRangeFromQTTimeRangeString`, `_PFConstrainPointToRect`, `_PFDateFormatterForTimeZone`, `_PFDateFormatterForTimeZoneAndFormat`, `_PFDateFromGMTDateTimeZone`, `_PFDateFromStringTimeZoneFormat`, `_PFDispatchAfterMainQueue`, `_PFDispatchAsyncEnforceCurrentQoS` *(+123 more)*
  - **Constants (sample):** `_LastAddRemoveTaskState`, `_PFErrorDomain`, `_PFFileNameUniquingEmptyString`, `_PFFileNameUniquingFormat`, `_PFFileNameUniquingInitialCountString`, `_PFFileNameUniquingLeftDelimiter`, `_PFFileNameUniquingRightParen`, `_PFLocalizedDateRangeLocaleOptionName`, `_PFLocalizedDateRangeUndefinedFromDateRepresentationOptionName`, `_PFLocalizedDateRangeUndefinedToDateRepresentationOptionName`, `_PFLogOptionAttachmentURL`, `_PFLogOptionAttachmentUTI`, `_PFLogOptionFacilityPrefix`, `_PFLogUserDefaultsLogDebugSubsystemsKey`, `_PFLogUserDefaultsLogDecalogPathKey` *(+27 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoLibraryServices.framework/Versions/A/PhotoLibraryServices` (`1.0.0 / 209.51.0`, **2** symbols: 0 classes, 0 functions, 2 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoLibraryServices.framework/Versions/A/PhotoLibraryServices`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoPrintProduct.framework/Versions/A/PhotoPrintProduct` (`1.0.0 / 578.0.0`, **3760** symbols: 562 classes, 129 functions, 56 text consts, 1104 data consts, 1347 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoPrintProduct.framework/Versions/A/PhotoPrintProduct`
  - **ObjC classes:** `CCHashBuilder`, `IPUpscaleOperation`, `KHAccessibilityManager`, `KHActionItem`, `KHActivityOverlay`, `KHAddress`, `KHAlertManager`, `KHAlertManagerDeferralQueue`, `KHAppliedBehavior`, `KHAppliedBehaviorEntity`, `KHAppliedBehaviorTrait`, `KHAppliedBehaviorTraitEntity`, `KHAppliedTrait`, `KHAppliedTraitEntity`, `KHArtLayerRenderer`, `KHAsset`, `KHAssetEntity`, `KHAssetThumbnailer`, `KHAssetVersion`, `KHAssetVersionEntity` *(+542 more)*
  - **Functions:** `_CGAffineTransformConcatPhotoOrientation`, `_CGContextDrawSelectionInRect`, `_CGContextDrawStringInRoundedRect`, `_CGContextMakeRoundedRect`, `_CGFloatEquivalentToFloat`, `_CGPointApplyTranslation`, `_CGPointDifference`, `_CGRectApplyTranslation`, `_CGRectEquivalentToRect`, `_CGRectFillsPercentageOfRect`, `_CGRectFloor`, `_CGRectFromSize`, `_CGRectGetArea`, `_CGRectGetCenter`, `_CGRectIsLargerThanRect` *(+114 more)*
  - **Constants (sample):** `_JournalEmailThemeIdentifier`, `_KHAdvancedModePrefKey`, `_KHAppWillTerminateDatabaseAccessible`, `_KHAppWillTerminateDatabaseClose`, `_KHAppliedBehaviorBehaviorId`, `_KHAppliedBehaviorEntityClass`, `_KHAppliedBehaviorEntityId`, `_KHAppliedBehaviorTraitBehaviorId`, `_KHAppliedBehaviorTraitEntityClass`, `_KHAppliedBehaviorTraitEntityId`, `_KHAppliedBehaviorTraitTraitId`, `_KHAppliedTraitEntityClass`, `_KHAppliedTraitEntityId`, `_KHAppliedTraitTraitId`, `_KHArrayValue` *(+1089 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoPrintProductStore.framework/Versions/A/PhotoPrintProductStore` (`1.0.0 / 107.0.0`, **909** symbols: 127 classes, 13 functions, 8 text consts, 403 data consts, 231 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotoPrintProductStore.framework/Versions/A/PhotoPrintProductStore`
  - **ObjC classes:** `SHAccount`, `SHActivityOverlay`, `SHAddressValidationContext`, `SHAddressValidator`, `SHAddressVerification`, `SHAlertController`, `SHCart`, `SHCartLineItem`, `SHCheckoutViewController`, `SHEntryItem`, `SHModel`, `SHOffer`, `SHOfferDelivery`, `SHOfferLineItem`, `SHOfferShippingMethod`, `SHOrderCompleteViewController`, `SHOrderContext`, `SHOrderSummaryCell`, `SHOrderSummaryView`, `SHOrderViewController` *(+107 more)*
  - **Functions:** `_SHBackgroundSignalHandler`, `_SHOrderCheckoutModeForString`, `_SHProgressViewControllerPreferredSize`, `_SHStepperCreate`, `_XPCOURLStringWithProtocolToAppleHostWithPath`, `_errorWithCodeAndDescription`, `_removeCharactersFromStringsInDataStructure`, `_stringByRemoveCharactersFromSetInString`, `_xpcoAppName`, `_xpcoAppVersion`, `_xpcoOSBuildNumber`, `_xpcoOSName`, `_xpcoOSNumber`
  - **Constants (sample):** `_SHAddressCorrections`, `_SHAddressVerificationAcceptedCharacterSetUserInfoKey`, `_SHAddressVerificationFieldNameErrorUserInfoKey`, `_SHAddressVerificationFieldValueErrorUserInfoKey`, `_SHAvailableCountriesKey`, `_SHConnectionStateDidChangeNotification`, `_SHCountriesKey`, `_SHCountryLanguageDictionaryKey`, `_SHEnvironmentsKey`, `_SHLoggingEnabledKey`, `_SHOverridesKey`, `_SHShowDebugOrderFinalization`, `_SHStoreClientCountryCodeKey`, `_SHStoreClientDidChangeStoreFrontNotification`, `_SHStoreClientErrorDomain` *(+388 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotosImagingFoundation.framework/Versions/A/PhotosImagingFoundation` (`1.0.0 / 209.51.0`, **369** symbols: 65 classes, 77 functions, 3 text consts, 156 data consts, 3 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/PhotosImagingFoundation.framework/Versions/A/PhotosImagingFoundation`
  - **ObjC classes:** `IPAAdjustment`, `IPAAdjustmentEnvelope`, `IPAAdjustmentSerialization`, `IPAAdjustmentStack`, `IPAAdjustmentStackSerializer`, `IPAAdjustmentVersion`, `IPAAdjustmentVersionInfo`, `IPAAggregateLargestImageSizePolicy`, `IPAAutoRegistry`, `IPAAutoRegistryEntry`, `IPAAutoSettings`, `IPABestFitEvenTotalPixelCountImageSizePolicy`, `IPABestFitEvenWidthTotalPixelCountImageSizePolicy`, `IPABestFitImageHeightPolicy`, `IPABestFitImageSizePolicy`, `IPABestFitImageWidthPolicy`, `IPABestFitShortSideWithLongSideLimit`, `IPABestFitTotalPixelCountImageSizePolicy`, `IPAColorProfile`, `IPAColorProfileIndex` *(+45 more)*
  - **Functions:** `_CGAffineTransformDeterminant`, `_CGAffineTransformDot`, `_CGAffineTransformFixedPoint`, `_CGAffineTransformForMappingFromRectToRect`, `_CGAffineTransformHasRotation`, `_CGAffineTransformIsValid`, `_CGAffineTransformMove`, `_CGAffineTransformRelative`, `_CGAffineTransformRoot`, `_CGAffineTransformSubstract`, `_IPAAdjustmentCurrentVersionForIdentifier`, `_IPAAdjustmentsComeFromOSXPhotos`, `_IPAAdjustmentsComeFromSupportedApp`, `_IPAClipTime`, `_IPAClipTimeRange` *(+62 more)*
  - **Constants (sample):** `_IPAAdjustmentErrorDomain`, `_IPAAdjustmentFormatVersionKey`, `_IPAAdjustmentIdentifierKey`, `_IPAAdjustmentLogComponent`, `_IPAAdjustmentOriginator_OSX_Legacy`, `_IPAAdjustmentOriginator_OSX_Photos`, `_IPAAdjustmentOriginator_Unknown`, `_IPAAdjustmentOriginator_iOS_Camera`, `_IPAAdjustmentOriginator_iOS_Photos`, `_IPAAdjustmentPlatform_OSX`, `_IPAAdjustmentPlatform_iOS`, `_IPAAdjustmentSettingsKey`, `_IPAAdjustmentsArrayKey`, `_IPAAdjustmentsFormatVersionKey`, `_IPAAdjustmentsMetadataKey` *(+141 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/RedRock.framework/Versions/A/RedRock` (`1.0.0 / 209.51.0`, **781** symbols: 162 classes, 6 functions, 35 text consts, 242 data consts, 174 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/RedRock.framework/Versions/A/RedRock`
  - **ObjC classes:** `AVAssetFile`, `AVCHDAssetFile`, `ArchiveTypeToDisplayStringTransformer`, `AssetFile`, `AssetLoader`, `AudioVolumePercentValueTransformer`, `AudioVolumeValueTransformer`, `AvchdDownloadFileOperation`, `AvchdImportAsset`, `BoolToDisplayColorValueTransformer`, `BoolToRedColorValueTransformer`, `ContainsLessThanTwoObjectsTransformer`, `ContainsMoreThanOneObjectTransformer`, `DGColorOperation`, `DGControlPoint`, `DGCurvesOperation`, `DGEnhanceOperation`, `DGExposureOperation`, `DGLevelsOperation`, `DGMutableSpotPatchSpot` *(+142 more)*
  - **Functions:** `_BackgroundServiceNameForType`, `_NSStringFromImageStyle`, `_RKLogAlways`, `_getFSRef`, `_roundDGCurvePoint`, `_runningUnderDebugger`
  - **Constants (sample):** `_QoS_ServiceType_BackgroundImaging`, `_QoS_ServiceType_EmptyTrash`, `_QoS_ServiceType_Export`, `_QoS_ServiceType_Faces`, `_QoS_ServiceType_Import`, `_QoS_ServiceType_ImportAssets`, `_QoS_ServiceType_ImportPreviews`, `_RKFacesCleanupTaskImageIdKey`, `_RKFacesPostOpenCleanupServiceDefaultPrioritySet`, `_RKFacesPostOpenCleanupServiceHighPrioritySet`, `_RKFileNamer`, `_RKFileNamingPolicyNeedsToBeSaved`, `_RKFolderNamer`, `_RKFullSizeJPEGRepositoryName`, `_RKGenericException` *(+227 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/ShareServicesCore.framework/Versions/A/ShareServicesCore` (`1.0.0 / 209.51.0`, **100** symbols: 33 classes, 3 functions, 1 text consts, 30 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/ShareServicesCore.framework/Versions/A/ShareServicesCore`
  - **ObjC classes:** `PLCloudAssetChangeNotification`, `PLCloudCommentsChangeNotification`, `PLCloudFeedAssetsEntry`, `PLCloudFeedCommentsEntry`, `PLCloudFeedEntriesChangeNotification`, `PLCloudFeedEntry`, `SBLAutoUploadTask`, `SBLCPLStatus`, `SBLCloudFeedEntriesManager`, `SBLCloudPhotoLibraryManager`, `SBLCloudPhotoLibraryModelIdInterestTracker`, `SBLCloudPhotoLibraryPriorityManager`, `SBLCloudPhotoLibraryPriorityStats`, `SBLCloudPhotoLibraryThumbnailManager`, `SBLCreateSharedPhotoStreamRequest`, `SBLDownloadProvidersOperation`, `SBLFullfillProvidersOperation`, `SBLMutableCreateSharedPhotoStreamRequest`, `SBLMutablePostVersionsToSharedPhotoStreamRequest`, `SBLMutableSharedPhotoStreamSettings` *(+13 more)*
  - **Functions:** `_IPXAssetCountsByType`, `_IPXLocalizationKeyForAssets`, `_SBLSharedCountFormatter`
  - **Constants (sample):** `_IPXReachabilityTestHost`, `_SBLSubsystem`, `_SBLSubsystemCloudFeed`, `_SBLSubsystemCloudLibrary`, `_SBLSubsystemMPSManager`, `_SBLSubsystemSPSManager`, `_SBLSubsystemSSManager`, `_SBLSubsystemShareKit`, `_cloudFeedEntryKey`, `_kCompletedUnitCountProperty`, `_kSBLActivityViewLayoutOrientationKey`, `_kSBLActivityViewResizableLayoutKey`, `_kSBLCloudPhotoLibraryErrorDomain`, `_kSBLCloudPhotoLibraryLogDomain`, `_kSBLItemKey` *(+15 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/UXKit.framework/Versions/A/UXKit` (`1.0.0 / 209.51.0`, **304** symbols: 91 classes, 16 functions, 4 text consts, 17 data consts, 85 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/UXKit.framework/Versions/A/UXKit`
  - **Matching removed 10.9 public symbols:** {'GameKit.framework': 8}
  - **ObjC classes:** `NSViewAnimationContext`, `UIMutableIndexPath`, `UXAuxiliaryNavigationStore`, `UXBackButton`, `UXBackButtonCell`, `UXBar`, `UXBarButtonItem`, `UXBarItem`, `UXClickEventTracker`, `UXCollectionClipView`, `UXCollectionDocumentView`, `UXCollectionReusableView`, `UXCollectionView`, `UXCollectionViewAnimation`, `UXCollectionViewCell`, `UXCollectionViewController`, `UXCollectionViewData`, `UXCollectionViewFlowLayout`, `UXCollectionViewFlowLayoutInvalidationContext`, `UXCollectionViewIndexPathsSet` *(+71 more)*
  - **Functions:** `_NSStringFromUXCollectionViewLayoutDropPosition`, `_UXEventTrackerStateToString`, `_UXLocalizedString`, `__UXApplyTintColorWithViewController`, `__UXDebugFramesOfView`, `__UXDefaultTintColor`, `__UXImageBackChevron`, `__UXImageCheckmark`, `__UXImageForwardChevron`, `__UXImageLeftChevron`, `__UXImageRightChevron`, `__UXLowPassFilter`, `__animationForViewFromValueToValueKeyPath`, `__transitionControllerClassForTransition`, `__uxImageFromRect` *(+1 more)*
  - **Constants (sample):** `_UXCollectionElementKindCell`, `_UXCollectionElementKindSectionFooter`, `_UXCollectionElementKindSectionHeader`, `_UXCollectionViewDraggingPasteboardItemType`, `_UXCollectionViewElementKindCell`, `_UXCollectionViewElementKindDecorationView`, `_UXCollectionViewElementKindSectionFooter`, `_UXCollectionViewElementKindSectionHeader`, `_UXCollectionViewEmptyPasteboardItemType`, `_UXCollectionViewSourcePointerPasteboardItemType`, `_UXFlowLayoutCommonRowHorizontalAlignmentKey`, `_UXFlowLayoutLastRowHorizontalAlignmentKey`, `_UXFlowLayoutRowVerticalAlignmentKey`, `_UXTransitionContextFromViewControllerKey`, `_UXTransitionContextToViewControllerKey` *(+2 more)*
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/Frameworks/iLifeKit.framework/Versions/A/iLifeKit` (`1.0.0 / 350.16.0`, **192** symbols: 40 classes, 0 functions, 2 text consts, 11 data consts, 99 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/Frameworks/iLifeKit.framework/Versions/A/iLifeKit`
  - **ObjC classes:** `ILKBarSlider`, `ILKBarSliderCell`, `ILKBarSliderTextField`, `ILKBarSliderValueTextField`, `ILKBarSliderValueTextFieldCell`, `ILKButton`, `ILKButtonCell`, `ILKMenuLineView`, `ILKMenuPopover`, `ILKMenuPopoverCellView`, `ILKMenuPopoverMenu`, `ILKMenuPopoverMenuView`, `ILKMenuPopoverRowView`, `ILKMenuPopoverTableView`, `ILKSegmentedCell`, `ILKSegmentedControl`, `ILKSegmentedLabelTextFieldCell`, `ILKSkimmingSlider`, `ILKSkimmingSliderCell`, `ILKSkimmingSliderKnobView` *(+20 more)*
  - **Constants:** `_IPKRectBottom`, `_IPKRectLeft`, `_IPKRectRight`, `_IPKRectTop`, `_IPKThemeControlFontDidChangeNotification`, `_IPKThemeDidChangeNotification`, `_IPKThemeWillChangeNotification`, `__IPKdefaultAttributes`, `__IPKdefaultEllipsisString`, `__IPKdefaultEllipsisStringWidth`, `__IPKdefaultEllipsisStringWidthIsStale`
- **Stub:** `PhotoLibraryPrivate.framework/Versions/A/PhotoLibraryPrivate` (`1.0.0 / 209.51.0`, **2137** symbols: 478 classes, 64 functions, 27 text consts, 957 data consts, 133 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PhotoLibraryPrivate.framework/Versions/A/PhotoLibraryPrivate`
  - **ObjC classes:** `IPAAdjustmentDataLiveUpgradeRequest`, `IPAAdjustmentDataLiveUpgradeResult`, `IPAAdjustmentLiveUpgradeRequest`, `IPAAdjustmentLiveUpgradeResult`, `IPAAdjustmentServiceDirectory`, `IPALegacyAdjustmentConversionSession`, `IPALegacyPhotoAdjustmentConversionContext`, `LiAbstractAction`, `LiAccessFile`, `LiActivityObserver`, `LiActivityObserverStrongKey`, `LiActivityOfInterest`, `LiActivityRecord`, `LiAddress`, `LiAddressList`, `LiApplyFilterModelRequest`, `LiAvailableLibraryKeysReply`, `LiBase64Codec`, `LiBase64MercuryCodec`, `LiBindPoint` *(+458 more)*
  - **Functions:** `_LiFilterAnd`, `_LiFilterAnyTextBeginsWith`, `_LiFilterAnyTextContains`, `_LiFilterAnyTextEndsWith`, `_LiFilterAnyTextEquals`, `_LiFilterBeginsWith`, `_LiFilterBinary`, `_LiFilterCompound`, `_LiFilterContainsRegion`, `_LiFilterContainsText`, `_LiFilterEndsWith`, `_LiFilterEqual`, `_LiFilterGreaterThan`, `_LiFilterGreaterThanOrEqual`, `_LiFilterInClosedRange` *(+49 more)*
  - **Constants (sample):** `_AUDIO_PREVIEW_EXTENSION`, `_IMAGE_PREVIEW_EXTENSION`, `_IPAAdjustmentLiveUpgradeVersion10`, `_IPAAdjustmentLiveUpgradeVersionCurrent`, `_LiAnyPropertyString`, `_LiConnectionInfoConnectionIdKey`, `_LiConnectionInfoLibraryURLStringKey`, `_LiConnectionInfoWellKnownClientIdentifier`, `_LiDatabaseCompatibleBackToMinorVersionKey`, `_LiDatabaseCreateDateKey`, `_LiDatabaseMinorVersionKey`, `_LiDatabaseUuidKey`, `_LiDatabaseVersionKey`, `_LiErrorDomain`, `_LiErrorKeyLibraryVersion` *(+942 more)*

### `PlugInKit.framework`
- **Tier:** Tier 1 — High Priority (FCP Blocker)
- **Notes:** Extension discovery & host/service protocol framework; directly blocks Final Cut Pro Trial 10.2.3 via ProAppsFxSupport (`_PKProtocolAttribute`, `PKHost`).
- **Stub:** `PlugInKit.framework/Versions/A/PlugInKit` (`1.0.0 / 1.0.0`, **139** symbols: 13 classes, 8 functions, 24 text consts, 81 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/PlugInKit.framework/Versions/A/PlugInKit`
  - **ObjC classes:** `PKBundle`, `PKDaemonClient`, `PKDiscoveryDriver`, `PKHost`, `PKHostDefaults`, `PKHostPlugIn`, `PKManager`, `PKPlugInCore`, `PKSandboxExtension`, `PKService`, `PKServiceDefaults`, `PKServicePersonality`, `PKXPCObject`
  - **Functions:** `_pkAugmentInterface`, `_pkError`, `_pkErrorf`, `_pkFindProtocol`, `_pkFindProtocols`, `_pkIssueSandboxExtension`, `_xpc_dictionary_get_array`, `_xpc_dictionary_get_dictionary`
  - **Constants (sample):** `_PKAllowedPlugInsEntitlement`, `_PKAnnotationElectionKey`, `_PKAnnotationExtensionKey`, `_PKAnnotationsFormKey`, `_PKAttributesInfoKey`, `_PKAttributesInfoKey_L`, `_PKAutoElectEntitlement`, `_PKBookmarkFormKey`, `_PKBundleInfoFormKey`, `_PKCleanTimeoutInfoKey`, `_PKContainingPathFormKey`, `_PKDataAnnotationsKey`, `_PKDataProtocol`, `_PKDedicatedInfoKey`, `_PKDelegateInfoKey` *(+66 more)*

### `ProtectedCloudStorage.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires iCloud / CloudKit / `cloudd` / `bird` Yosemite infrastructure.
- **Stub:** `ProtectedCloudStorage.framework/Versions/A/ProtectedCloudStorage` (`1.0.0 / 1.0.0`, **492** symbols: 0 classes, 352 functions, 9 text consts, 131 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/ProtectedCloudStorage.framework/Versions/A/ProtectedCloudStorage`
  - **Functions:** `_CopyCreationTime`, `_CopyOSVersion`, `_CreateKeychainAccess`, `_CreateNumberFromLong`, `_CreateWithExportedInternal`, `_PCSAbort`, `_PCSAbortCF`, `_PCSAbortv`, `_PCSBackupCopyRecoveredKeysetWithIdentity`, `_PCSBackupCreateEscrowedKeysetWithIdentity`, `_PCSCFStringToCString`, `_PCSCloudKitShareTokenCopyDecryptedData`, `_PCSCloudKitShareTokenCopyEncryptedData`, `_PCSCopyUnwrappedDataForFDEWithIdentity`, `_PCSCopyUnwrappedKey` *(+337 more)*
  - **Constants (sample):** `__PCSSecureBackupSymbols`, `_asn1_PCSAttributes`, `_asn1_PCSAttributes_tag__4`, `_asn1_PCSBackupEscrow`, `_asn1_PCSBackupEscrow_tag__38`, `_asn1_PCSBackupEscrow_tag__39`, `_asn1_PCSBuildAndTime`, `_asn1_PCSBuildAndTime_tag__7`, `_asn1_PCSBuildAndTime_tag_build_8`, `_asn1_PCSBuildAndTime_tag_creationTime_10`, `_asn1_PCSCurrentKey`, `_asn1_PCSCurrentKey_tag__29`, `_asn1_PCSEncryptedKeys`, `_asn1_PCSEncryptedKeys_oldMasterKeys_1`, `_asn1_PCSEncryptedKeys_tag__7` *(+116 more)*

### `Quagga.framework`
- **Tier:** Tier 2 — Image/Barcode
- **Notes:** Barcode/QR decoding engine (partial CoreImage/ImageIO subset only).
- **Stub:** `Quagga.framework/Versions/A/Quagga` (`1.0.0 / 1.0.0`, **65** symbols: 0 classes, 21 functions, 0 text consts, 44 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/Quagga.framework/Versions/A/Quagga`
  - **Functions:** `_ACBSConfigCopy`, `_ACBSConfigCopySymbologiesEnabled`, `_ACBSConfigCreate`, `_ACBSConfigFree`, `_ACBSConfigSetDebuggingEnabled`, `_ACBSConfigSetFailedLocationsEnabled`, `_ACBSConfigSetLocateMode`, `_ACBSConfigSetMaxLinearDecodeScanlines`, `_ACBSConfigSetMaxLinearDecodeTime`, `_ACBSConfigSetMaxQRModuleSamples`, `_ACBSConfigSetSymbologiesEnabled`, `_ACBSCreateFrameInfoBySearchingForBarcodesInCGImage`, `_ACBSCreateFrameInfoBySearchingForBarcodesInCVPixelBuffer`, `_ACBSCreateSymbolDescriptorFromBasicDescriptor`, `_ACBSCreateSymbolDescriptorFromBasicDescriptorWithDefaultPayloadEncoding` *(+6 more)*
  - **Constants (sample):** `_kACBarcodeDescriptionAcceptanceThreshold`, `_kACBarcodeDescriptionAztecDataCodewords`, `_kACBarcodeDescriptionAztecDataLayers`, `_kACBarcodeDescriptionAztecIsCompact`, `_kACBarcodeDescriptionAztecMessageBits`, `_kACBarcodeDescriptionCodeProperties`, `_kACBarcodeDescriptionCroppedProfileLength`, `_kACBarcodeDescriptionDecodedBackwards`, `_kACBarcodeDescriptionLocatorPoints`, `_kACBarcodeDescriptionPeakDetectionWindowSize`, `_kACBarcodeDescriptionProfileCropPitch`, `_kACBarcodeFrameInfoFocusScore`, `_kACBarcodeFrameInfoInputImage`, `_kACBarcodeFrameInfoLocatorPoints`, `_kACBarcodeFrameInfoResultErrorCode` *(+29 more)*

### `StorageKit.framework`
- **Tier:** Tier 2 — DiskArbitration Wrapper
- **Notes:** Higher-level disk/partition manager wrapping DiskArbitration/CoreStorage.
- **Stub:** `StorageKit.framework/Versions/A/StorageKit` (`1.0.0 / 54.0.0`, **88** symbols: 11 classes, 19 functions, 0 text consts, 30 data consts, 17 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/StorageKit.framework/Versions/A/StorageKit`
  - **ObjC classes:** `SKBindableDisk`, `SKCSDisk`, `SKCSLVGDisk`, `SKCSPVDisk`, `SKDisk`, `SKError`, `SKHelperClient`, `SKManager`, `SKOSXSystemDisk`, `SKRAIDDisk`, `SKWaitingForDiskElement`
  - **Functions:** `_AddUserToRecipe`, `_CreateScaledUserGraphics`, `_GetDataValueForODAttribute`, `_GetStringValueForODAttribute`, `_GetUUID`, `_GetValueForODAttribute`, `_SKHelperClientInterface`, `_SKHelperConnectionInterface`, `_SKLogDebug`, `_SKLogError`, `_SKLogInfo`, `_SKLogSetLogsToConsole`, `_SKLogSetLogsToStd`, `_SKLogSetLogsToSys`, `_SKProgressHandlerInterface` *(+4 more)*
  - **Constants (sample):** `_SKErrorDomain`, `_kSKDiskRoleBooter`, `_kSKDiskRoleDigitalCameraData`, `_kSKDiskRoleExternalMedia`, `_kSKDiskRoleLegacyMacData`, `_kSKDiskRoleLegacyMacSystem`, `_kSKDiskRoleMacApplicationData`, `_kSKDiskRoleMacData`, `_kSKDiskRoleMacSystem`, `_kSKDiskRoleMacUserData`, `_kSKDiskRoleNoRole`, `_kSKDiskRolePhysicalDisk`, `_kSKDiskRoleStorageImplmentation`, `_kSKDiskRoleWindowsData`, `_kSKDiskRoleWindowsSystem` *(+15 more)*

### `StoreFoundation.framework`
- **Tier:** Tier 2 — Split from CommerceKit
- **Notes:** Absorbed 516 symbols removed from 10.9 `CommerceKit.framework`.
- **Stub:** `StoreFoundation.framework/Versions/A/StoreFoundation` (`1.0.0 / 376.24.0`, **625** symbols: 58 classes, 53 functions, 1 text consts, 237 data consts, 218 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/StoreFoundation.framework/Versions/A/StoreFoundation`
  - **Matching removed 10.9 public symbols:** {'StoreKit.framework': 3}
  - **Matching removed 10.9 private symbols:** {'CommerceKit.framework/Versions/A/CommerceKit': 516}
  - **ObjC classes:** `CKBook`, `CKBookFetchCoverImageOperation`, `CKDAAPPurchasedItem`, `CKDockMessaging`, `CKLocalization`, `CKRootHelper`, `CKSoftwareProduct`, `CKUpdate`, `ISAppleIDLookupOperation`, `ISAuthenticationChallenge`, `ISAuthenticationContext`, `ISAuthenticationResponse`, `ISCertificate`, `ISDataProvider`, `ISDelayedInvocationRecorder`, `ISDevice`, `ISDialog`, `ISDialogButton`, `ISDialogDelegateProxy`, `ISDialogOperation` *(+38 more)*
  - **Functions:** `_CKAppStoreVersion`, `_CKDefaultDownloadLocation`, `_CKDownloadLocationForAdamID`, `_CKIconLocationForAdamID`, `_CKInstallLocationForAdamID`, `_CKIsAppleInternal`, `_CKIsClientAppAllowedToLaunch`, `_CKIsDarkWake`, `_CKLocalizedStringFromTableInBundle`, `_CKLogASLMessage`, `_CKMakeDownloadLocationForAdamID`, `_CKNonSandboxHomeDirectory`, `_CKOnRecoveryPartition`, `_CKPreflightLocationForAdamID`, `_CKROMAddress` *(+38 more)*
  - **Constants (sample):** `_CKProgressDownloadBytesDownloadedKey`, `_CKProgressDownloadTotalSizeKey`, `_CKProgressProductBundleIdentifierKey`, `_CKProgressProductInstallPathKey`, `_CKProgressProductItemIdentifierKey`, `_CKProgressProductTitleKey`, `_CKProgressStatusKey`, `_CKProgressTimeRemainingInSeconds`, `_CKRestrictStoreToDisableAppAdoption`, `_CKRestrictStoreToDisableSoftwareUpdateNotifications`, `_CKRestrictStoreToRequireAdminForSoftwareInstall`, `_CKRestrictStoreToSoftwareUpdatesOnly`, `_ISDialogDismissNotification`, `_ISDialogReceivedNotification`, `_ISErrorDialogKey` *(+222 more)*

### `SystemAdministrationInterface.framework`
- **Tier:** Tier 2 — Split from SystemAdministration
- **Notes:** Absorbed 2 symbols removed from 10.9 `SystemAdministration.framework`.
- **Stub:** `SystemAdministrationInterface.framework/Versions/A/SystemAdministrationInterface` (`1.0.0 / 1.0.0`, **6** symbols: 3 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/SystemAdministrationInterface.framework/Versions/A/SystemAdministrationInterface`
  - **Matching removed 10.9 private symbols:** {'SystemAdministration.framework/Versions/A/SystemAdministration': 2}
  - **ObjC classes:** `ADMAutoLoginController`, `ADMChangePasswordController`, `SysAdminUIUtilities`

### `TelephonyUtilities.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Continuity / iPhone Cellular Calls (`callservicesd`).
- **Stub:** `TelephonyUtilities.framework/Versions/A/TelephonyUtilities` (`1.0.0 / 1.0.0`, **266** symbols: 25 classes, 50 functions, 0 text consts, 159 data consts, 7 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/TelephonyUtilities.framework/Versions/A/TelephonyUtilities`
  - **ObjC classes:** `TUAVConferenceConnection`, `TUAVConferenceInterface`, `TUAccountsController`, `TUAudioController`, `TUAudioRoute`, `TUAudioSystemController`, `TUCall`, `TUCallCapabilities`, `TUCallCenter`, `TUCallCenterCallModelState`, `TUCallCenterCallsCache`, `TUCallGroup`, `TUCallModel`, `TUCallModelState`, `TUCallServicesInterface`, `TUFaceTimeAudioCall`, `TUFaceTimeAudioCallModel`, `TUFaceTimeCall`, `TUFaceTimeVideoCall`, `TUHardPauseController` *(+5 more)*
  - **Functions:** `_IDSCopyCanonicalAddressForDestinationID`, `_TUActiveCountryCode`, `_TUAddDarwinObserver`, `_TUAddLocalNSObserver`, `_TUAddLocalObserver`, `_TUBundle`, `_TUBundleIdentifierForService`, `_TUCallTypeForService`, `_TUConvertDestinationIDToLatinNumbers`, `_TUCountryCodeForIncomingCall`, `_TUDialAssistIsEnabled`, `_TUFormatBytesToHumanReadableString`, `_TUFormattedPhoneNumber`, `_TUGetBooleanDefaultInDomains`, `_TUGetMyProcessName` *(+35 more)*
  - **Constants (sample):** `_CNFFaceTimeURLAddressBookUIDKey`, `_CNFFaceTimeURLCallBarsOffscreenKey`, `_CNFFaceTimeURLCallWaitingKey`, `_CNFFaceTimeURLConferenceIDKey`, `_CNFFaceTimeURLCountryCodeKey`, `_CNFFaceTimeURLLockScreenKey`, `_CNFFaceTimeURLUpgradeKey`, `_TUAVConferenceConnectionDidCloseNotification`, `_TUAVConferenceConnectionWillCloseNotification`, `_TUAVConferenceLocalFrequencyChanged`, `_TUAVConferenceMutedChanged`, `_TUAVConferenceRemoteFrequencyChanged`, `_TUAVConferenceSendingAudioChanged`, `_TUAccountsControllerOutgoingRelayCallerIDChangedNotification`, `_TUAudioSystemAudioPickableRoutesChanged` *(+144 more)*

### `TimeMachine.framework`
- **Tier:** Tier 2 — System Utility
- **Notes:** Time Machine client UI/API helpers.
- **Stub:** `TimeMachine.framework/Versions/A/TimeMachine` (`1.0.0 / 1.0.0`, **351** symbols: 45 classes, 80 functions, 0 text consts, 13 data consts, 168 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/TimeMachine.framework/Versions/A/TimeMachine`
  - **ObjC classes:** `ACLAccess`, `AppleDoubleEditor`, `AppleDoubleReader`, `AppleDoubleResource`, `AppleDoubleXattrResource`, `ChunkStoreItem`, `ChunkedTreeRemover`, `DeltaClassifier`, `DeltaCreationMarker`, `DeltaDeletionMarker`, `DeltaHierarchy`, `DeltaMarker`, `DeltaMoveBackpointerMarker`, `DeltaMoveForwardMarker`, `DeltaOrdinaryMarker`, `DeltaSnapshotInfo`, `DeltaTester`, `DeltaVolumeHierarchy`, `FSPath`, `FileAttrs` *(+25 more)*
  - **Functions:** `_DebugBreak_`, `_DebugPrint_`, `_GetDebugLevel`, `_IsMainThread`, `_MDHash`, `_MDHashQuick32`, `_MDHashQuick32Pair`, `_MDHashQuick64`, `_MDHashQuickPtrAsInt`, `_MDPlistArrayGetCount`, `_MDPlistArrayGetPlistObjectAtIndex`, `_MDPlistArrayIterate`, `_MDPlistBooleanGetValue`, `_MDPlistContainerAddBooleanValue`, `_MDPlistContainerAddCString` *(+65 more)*
  - **Constants:** `_MDSPathFilterDefineField`, `_MDSPathFilterDefineFieldPtr`, `_MDSPathFilterSizeErrorArray`, `_TM_STDRULES_CONTENTS_EXCLUDED`, `_TM_STDRULES_FILE_CONTENTS_EXCLUDED`, `_TM_STDRULES_INCLUDED_VOLUME`, `_TM_STDRULES_MISC`, `_TM_STDRULES_PATHS_EXCLUDED`, `_TM_STDRULES_USER_LIBRARY_PATHS_EXCLUDED`, `_TM_STDRULES_USER_PATHS_EXCLUDED`, `___gDebugLevel`, `_kMTMDSignature`, `_kMTMFSSignature`

### `ToneKit.framework`
- **Tier:** Tier 1 — AppKit UI
- **Notes:** UI wrapper over ToneLibrary for ringtone/alert selection.
- **Stub:** `ToneKit.framework/Versions/A/ToneKit` (`1.0.0 / 1.0.0`, **40** symbols: 20 classes, 0 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/ToneKit.framework/Versions/A/ToneKit`
  - **ObjC classes:** `TKCapabilitiesManager`, `TKPickerDividerItem`, `TKPickerItem`, `TKPickerOutlineView`, `TKPickerPopUpButton`, `TKPickerPopUpButtonCell`, `TKPickerRowItem`, `TKPickerSectionItem`, `TKPickerSelectableItem`, `TKPickerTableCellView`, `TKPickerTableRowView`, `TKToneClassicsPickerItem`, `TKTonePickerController`, `TKTonePickerItem`, `TKTonePickerOutlineViewController`, `TKTonePickerPopUpButtonController`, `TKTonePickerPopUpButtonViewController`, `TKTonePickerSectionItem`, `TKTonePickerView`, `TKTonePickerViewController`

### `ToneLibrary.framework`
- **Tier:** Tier 1 — Media Metadata
- **Notes:** Tone identifier/picker metadata model (lightweight userspace subset possible).
- **Stub:** `ToneLibrary.framework/Versions/A/ToneLibrary` (`1.0.0 / 1.0.0`, **50** symbols: 8 classes, 10 functions, 0 text consts, 24 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/ToneLibrary.framework/Versions/A/ToneLibrary`
  - **ObjC classes:** `TLAccessQueue`, `TLAlert`, `TLAlertController`, `TLAlertLoopPlayer`, `TLAlertTone`, `TLITunesTone`, `TLSound`, `TLToneManager`
  - **Functions:** `_NSStringFromTLAlertType`, `_TLAlertTypeFromString`, `_TLLocalizedString`, `_TLLogGetLevel`, `_TLLogSetLevel`, `_TLLogShouldLogWithLevel`, `__TLAlertTypeValidateConsistencyOfEnumeration`, `__TLAssert`, `__TLLog`, `__TLLogV`
  - **Constants (sample):** `_TLServiceAgentIdentifier`, `_TLServiceCommunicationErrorDomain`, `_TLServicePersistenceErrorDomain`, `_TLServiceValidationErrorDomain`, `_TLToneIdentifierNone`, `__TLToneIdentifierAlertTonePrefix`, `__TLToneIdentifierITunesPrefix`, `__TLToneIdentifierSystemPrefix`, `__TLToneManagerContentsChangedNotification`, `_kSystemSoundID_InvalidTone`, `_kSystemSoundID_NoneTone`, `_kToneAlbumKey`, `_kToneArtistKey`, `_kToneArtworkFileKey`, `_kToneDurationKey` *(+9 more)*

### `UIFoundation.framework`
- **Tier:** Tier 1 — Re-export / Split Bridge
- **Notes:** Split from OS X 10.9 `AppKit.framework` (734 matching removed AppKit symbols). Prime `LC_REEXPORT_DYLIB` shim candidate.
- **Stub:** `UIFoundation.framework/Versions/A/UIFoundation` (`1.0.0 / 1.0.0`, **780** symbols: 71 classes, 34 functions, 0 text consts, 157 data consts, 447 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/UIFoundation.framework/Versions/A/UIFoundation`
  - **Matching removed 10.9 public symbols:** {'AppKit.framework': 734}
  - **ObjC classes:** `NSATSGlyphStorage`, `NSATSLineFragment`, `NSATSTypesetter`, `NSAttributeDictionary`, `NSAttributeDictionaryEnumerator`, `NSCIDGlyphInfo`, `NSCTFont`, `NSCTFontDescriptor`, `NSCTGlyphInfo`, `NSConcreteGlyphGenerator`, `NSConcreteNotifyingMutableAttributedString`, `NSConcreteTextStorage`, `NSDocFormatReader`, `NSDocFormatWriter`, `NSExtraLMData`, `NSFont`, `NSFontDescriptor`, `NSGlyphGenerator`, `NSGlyphInfo`, `NSGlyphNameGlyphInfo` *(+51 more)*
  - **Functions:** `_NSConvertGlyphsToPackedGlyphs`, `_NSDefaultFont`, `_NSTextAlignmentFromCTTextAlignment`, `_NSTextAlignmentToCTTextAlignment`, `__NSAddDirtyLayoutManager`, `__NSAttachmentCharacterSet`, `__NSBidiControlCharacterSet`, `__NSBidiEmbeddingAndOverrideCharSet`, `__NSBlockNumberForIndex`, `__NSCalculateContainerOrigin`, `__NSClearGlyphIndexForPointCache`, `__NSDrawLinearMaskLayerForTextLayer`, `__NSFastFillAllGlyphHolesForCharacterRange`, `__NSFastFillAllGlyphHolesForGlyphRange`, `__NSFastFillAllGlyphHolesUpToGlyphIndex` *(+19 more)*
  - **Constants (sample):** `_NSAccessibilitySpellingStateAttributeName`, `_NSAllRomanInputSourcesLocaleIdentifier`, `_NSAntialiasThresholdChangedNotification`, `_NSAttachmentAttributeName`, `_NSAttachmentEditableDataAttributeName`, `_NSAttachmentEditableDataTypeIdentifierAttributeName`, `_NSAuthorDocumentAttribute`, `_NSBackgroundColorAttributeName`, `_NSBackgroundColorDocumentAttribute`, `_NSBackgroundLayoutTrace`, `_NSBaseURLDocumentOption`, `_NSBaselineOffsetAttributeName`, `_NSBottomMarginDocumentAttribute`, `_NSCategoryDocumentAttribute`, `_NSCharacterEncodingDocumentAttribute` *(+142 more)*

### `WirelessDiagnostics.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires 10.10 AWDL/BLE/airportd Continuity kernel/daemon stack.
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobuf.dylib` (`1.0.0 / 1.0.0`, **641** symbols: 0 classes, 446 functions, 116 text consts, 79 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobuf.dylib`
  - **Functions:** `__ZN3awd7metrics10MetricFile10SharedCtorEv`, `__ZN3awd7metrics10MetricFile10SharedDtorEv`, `__ZN3awd7metrics10MetricFile16default_instanceEv`, `__ZN3awd7metrics10MetricFile21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics10MetricFile21InitAsDefaultInstanceEv`, `__ZN3awd7metrics10MetricFile27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics10MetricFile4SwapEPS1_`, `__ZN3awd7metrics10MetricFile5ClearEv`, `__ZN3awd7metrics10MetricFile8CopyFromERKS1_`, `__ZN3awd7metrics10MetricFile9MergeFromERKS1_`, `__ZN3awd7metrics10MetricFileC1ERKS1_`, `__ZN3awd7metrics10MetricFileC1Ev`, `__ZN3awd7metrics10MetricFileC2ERKS1_`, `__ZN3awd7metrics10MetricFileC2Ev`, `__ZN3awd7metrics10MetricFileD0Ev` *(+431 more)*
  - **Constants (sample):** `__ZN3awd7metrics10MetricFile15_default_model_E`, `__ZN3awd7metrics10MetricFile17default_instance_E`, `__ZN3awd7metrics10MetricFile19_default_buildtype_E`, `__ZN3awd7metrics10MetricFile22_default_serialnumber_E`, `__ZN3awd7metrics10MetricFile23_default_softwarebuild_E`, `__ZN3awd7metrics10MetricFile25_default_basebandversion_E`, `__ZN3awd7metrics10MetricFile25_default_debugconfiginfo_E`, `__ZN3awd7metrics10MetricFile25_default_firmwareversion_E`, `__ZN3awd7metrics10MetricFile26_default_crashreporterkey_E`, `__ZN3awd7metrics10MetricFile31_default_debughardwarerevision_E`, `__ZN3awd7metrics10TestNested17default_instance_E`, `__ZN3awd7metrics11AwddStartup17default_instance_E`, `__ZN3awd7metrics12AwddShutdown17default_instance_E`, `__ZN3awd7metrics12InnerMessage14_default_text_E`, `__ZN3awd7metrics12InnerMessage17default_instance_E` *(+64 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufAirPlay.dylib` (`1.0.0 / 1.0.0`, **1010** symbols: 0 classes, 530 functions, 375 text consts, 105 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufAirPlay.dylib`
  - **Functions:** `__ZN3awd7metrics19AirPlaySessionEnded10SharedCtorEv`, `__ZN3awd7metrics19AirPlaySessionEnded10SharedDtorEv`, `__ZN3awd7metrics19AirPlaySessionEnded16default_instanceEv`, `__ZN3awd7metrics19AirPlaySessionEnded21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics19AirPlaySessionEnded21InitAsDefaultInstanceEv`, `__ZN3awd7metrics19AirPlaySessionEnded27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics19AirPlaySessionEnded4SwapEPS1_`, `__ZN3awd7metrics19AirPlaySessionEnded5ClearEv`, `__ZN3awd7metrics19AirPlaySessionEnded8CopyFromERKS1_`, `__ZN3awd7metrics19AirPlaySessionEnded9MergeFromERKS1_`, `__ZN3awd7metrics19AirPlaySessionEndedC1ERKS1_`, `__ZN3awd7metrics19AirPlaySessionEndedC1Ev`, `__ZN3awd7metrics19AirPlaySessionEndedC2ERKS1_`, `__ZN3awd7metrics19AirPlaySessionEndedC2Ev`, `__ZN3awd7metrics19AirPlaySessionEndedD0Ev` *(+515 more)*
  - **Constants (sample):** `__ZN3awd7metrics19AirPlaySessionEnded17default_instance_E`, `__ZN3awd7metrics19AirPlaySessionEnded21_default_sessionuuid_E`, `__ZN3awd7metrics21AirPlaySessionStarted17default_instance_E`, `__ZN3awd7metrics21AirPlaySessionStarted21_default_sessionuuid_E`, `__ZN3awd7metrics32AirPlayAudioSessionEndedOnClient17default_instance_E`, `__ZN3awd7metrics32AirPlayAudioSessionEndedOnClient21_default_sessionuuid_E`, `__ZN3awd7metrics32AirPlayAudioSessionEndedOnServer17default_instance_E`, `__ZN3awd7metrics32AirPlayAudioSessionEndedOnServer21_default_sessionuuid_E`, `__ZN3awd7metrics32AirPlayPhotoSessionEndedOnClient17default_instance_E`, `__ZN3awd7metrics32AirPlayPhotoSessionEndedOnClient21_default_sessionuuid_E`, `__ZN3awd7metrics32AirPlayPhotoSessionEndedOnServer17default_instance_E`, `__ZN3awd7metrics32AirPlayPhotoSessionEndedOnServer21_default_sessionuuid_E`, `__ZN3awd7metrics32AirPlayVideoSessionEndedOnClient17default_instance_E`, `__ZN3awd7metrics32AirPlayVideoSessionEndedOnClient21_default_sessionuuid_E`, `__ZN3awd7metrics32AirPlayVideoSessionEndedOnServer17default_instance_E` *(+90 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufBluetooth.dylib` (`1.0.0 / 1.0.0`, **1149** symbols: 0 classes, 761 functions, 216 text consts, 172 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufBluetooth.dylib`
  - **Functions:** `__ZN3awd7metrics16BluetoothPairing10SharedCtorEv`, `__ZN3awd7metrics16BluetoothPairing10SharedDtorEv`, `__ZN3awd7metrics16BluetoothPairing16default_instanceEv`, `__ZN3awd7metrics16BluetoothPairing21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics16BluetoothPairing21InitAsDefaultInstanceEv`, `__ZN3awd7metrics16BluetoothPairing27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics16BluetoothPairing4SwapEPS1_`, `__ZN3awd7metrics16BluetoothPairing5ClearEv`, `__ZN3awd7metrics16BluetoothPairing8CopyFromERKS1_`, `__ZN3awd7metrics16BluetoothPairing9MergeFromERKS1_`, `__ZN3awd7metrics16BluetoothPairingC1ERKS1_`, `__ZN3awd7metrics16BluetoothPairingC1Ev`, `__ZN3awd7metrics16BluetoothPairingC2ERKS1_`, `__ZN3awd7metrics16BluetoothPairingC2Ev`, `__ZN3awd7metrics16BluetoothPairingD0Ev` *(+746 more)*
  - **Constants (sample):** `__ZN3awd7metrics16BluetoothPairing17default_instance_E`, `__ZN3awd7metrics16BluetoothPairing19_default_deviceoui_E`, `__ZN3awd7metrics16BluetoothPairing20_default_devicename_E`, `__ZN3awd7metrics16BluetoothPairing23_default_deviceaddress_E`, `__ZN3awd7metrics18BluetoothHwFailure16_default_script_E`, `__ZN3awd7metrics18BluetoothHwFailure17default_instance_E`, `__ZN3awd7metrics18BluetoothHwFailure19_default_modulemfg_E`, `__ZN3awd7metrics18BluetoothUnpairing17default_instance_E`, `__ZN3awd7metrics18BluetoothUnpairing19_default_deviceoui_E`, `__ZN3awd7metrics18BluetoothUnpairing20_default_devicename_E`, `__ZN3awd7metrics18BluetoothUnpairing23_default_deviceaddress_E`, `__ZN3awd7metrics19BluetoothPowerState17default_instance_E`, `__ZN3awd7metrics20BluetoothMagnetState17default_instance_E`, `__ZN3awd7metrics21BluetoothSCOAudioStop17default_instance_E`, `__ZN3awd7metrics21BluetoothSCOAudioStop19_default_deviceoui_E` *(+157 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufCallHistory.dylib` (`1.0.0 / 1.0.0`, **395** symbols: 0 classes, 301 functions, 52 text consts, 42 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufCallHistory.dylib`
  - **Functions:** `__ZN3awd7metrics15CallHistorySync10SharedCtorEv`, `__ZN3awd7metrics15CallHistorySync10SharedDtorEv`, `__ZN3awd7metrics15CallHistorySync16default_instanceEv`, `__ZN3awd7metrics15CallHistorySync21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics15CallHistorySync21InitAsDefaultInstanceEv`, `__ZN3awd7metrics15CallHistorySync27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics15CallHistorySync4SwapEPS1_`, `__ZN3awd7metrics15CallHistorySync5ClearEv`, `__ZN3awd7metrics15CallHistorySync8CopyFromERKS1_`, `__ZN3awd7metrics15CallHistorySync9MergeFromERKS1_`, `__ZN3awd7metrics15CallHistorySyncC1ERKS1_`, `__ZN3awd7metrics15CallHistorySyncC1Ev`, `__ZN3awd7metrics15CallHistorySyncC2ERKS1_`, `__ZN3awd7metrics15CallHistorySyncC2Ev`, `__ZN3awd7metrics15CallHistorySyncD0Ev` *(+286 more)*
  - **Constants (sample):** `__ZN3awd7metrics15CallHistorySync17default_instance_E`, `__ZN3awd7metrics18CallHistoryNilUuid17default_instance_E`, `__ZN3awd7metrics20CallHistoryDeleteAll17default_instance_E`, `__ZN3awd7metrics22CallHistoryErrorReport17default_instance_E`, `__ZN3awd7metrics23CallHistoryDatabaseInfo17default_instance_E`, `__ZN3awd7metrics24CallHistorySyncOverLimit17default_instance_E`, `__ZN3awd7metrics25CallHistoryDeviceUnlocked17default_instance_E`, `__ZN3awd7metrics28CallHistoryDatabaseMigration17default_instance_E`, `__ZN3awd7metrics28CallHistoryDatabaseSaveError15_default_table_E`, `__ZN3awd7metrics28CallHistoryDatabaseSaveError17default_instance_E`, `__ZN3awd7metrics29CallHistoryTransactionLogSize17default_instance_E`, `__ZN3awd7metrics30CallHistoryCommCenterMigration17default_instance_E`, `__ZN3awd7metrics31CallHistoryEntitlementRejection17default_instance_E`, `__ZN3awd7metrics31CallHistoryEntitlementRejection18_default_procname_E`, `__ZN3awd7metrics32CallHistoryCallAddedBeforeUnlock17default_instance_E` *(+27 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufCaptive.dylib` (`1.0.0 / 1.0.0`, **83** symbols: 0 classes, 27 functions, 49 text consts, 7 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufCaptive.dylib`
  - **Functions:** `__ZN3awd7metrics14CaptiveSession10SharedCtorEv`, `__ZN3awd7metrics14CaptiveSession10SharedDtorEv`, `__ZN3awd7metrics14CaptiveSession16default_instanceEv`, `__ZN3awd7metrics14CaptiveSession21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics14CaptiveSession21InitAsDefaultInstanceEv`, `__ZN3awd7metrics14CaptiveSession27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics14CaptiveSession4SwapEPS1_`, `__ZN3awd7metrics14CaptiveSession5ClearEv`, `__ZN3awd7metrics14CaptiveSession8CopyFromERKS1_`, `__ZN3awd7metrics14CaptiveSession9MergeFromERKS1_`, `__ZN3awd7metrics14CaptiveSessionC1ERKS1_`, `__ZN3awd7metrics14CaptiveSessionC1Ev`, `__ZN3awd7metrics14CaptiveSessionC2ERKS1_`, `__ZN3awd7metrics14CaptiveSessionC2Ev`, `__ZN3awd7metrics14CaptiveSessionD0Ev` *(+12 more)*
  - **Constants:** `__ZN3awd7metrics14CaptiveSession17default_instance_E`, `__ZN3awd7metrics14CaptiveSession20_default_handlercnp_E`, `__ZN3awd7metrics14CaptiveSession28_default_autologincarrierid_E`, `__ZN3awd7metrics14CaptiveSession36_default_apptriggeredpassivesymptom_E`, `__ZN3awd7metrics46static_descriptor_initializer_Captive_2eproto_E`, `__ZTIN3awd7metrics14CaptiveSessionE`, `__ZTVN3awd7metrics14CaptiveSessionE`
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufEasyConfig.dylib` (`1.0.0 / 1.0.0`, **72** symbols: 0 classes, 26 functions, 37 text consts, 9 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufEasyConfig.dylib`
  - **Functions:** `__ZN3awd7metrics19EasyConfigCompleted10SharedCtorEv`, `__ZN3awd7metrics19EasyConfigCompleted10SharedDtorEv`, `__ZN3awd7metrics19EasyConfigCompleted16default_instanceEv`, `__ZN3awd7metrics19EasyConfigCompleted21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics19EasyConfigCompleted21InitAsDefaultInstanceEv`, `__ZN3awd7metrics19EasyConfigCompleted27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics19EasyConfigCompleted4SwapEPS1_`, `__ZN3awd7metrics19EasyConfigCompleted5ClearEv`, `__ZN3awd7metrics19EasyConfigCompleted8CopyFromERKS1_`, `__ZN3awd7metrics19EasyConfigCompleted9MergeFromERKS1_`, `__ZN3awd7metrics19EasyConfigCompletedC1ERKS1_`, `__ZN3awd7metrics19EasyConfigCompletedC1Ev`, `__ZN3awd7metrics19EasyConfigCompletedC2ERKS1_`, `__ZN3awd7metrics19EasyConfigCompletedC2Ev`, `__ZN3awd7metrics19EasyConfigCompletedD0Ev` *(+11 more)*
  - **Constants:** `__ZN3awd7metrics19EasyConfigCompleted17default_instance_E`, `__ZN3awd7metrics19EasyConfigCompleted21_default_eamodelname_E`, `__ZN3awd7metrics19EasyConfigCompleted24_default_eabundleseedid_E`, `__ZN3awd7metrics19EasyConfigCompleted28_default_eafirmwarerevision_E`, `__ZN3awd7metrics19EasyConfigCompleted28_default_eahardwarerevision_E`, `__ZN3awd7metrics19EasyConfigCompleted28_default_eamanufacturername_E`, `__ZN3awd7metrics49static_descriptor_initializer_EasyConfig_2eproto_E`, `__ZTIN3awd7metrics19EasyConfigCompletedE`, `__ZTVN3awd7metrics19EasyConfigCompletedE`
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufFacetime.dylib` (`1.0.0 / 1.0.0`, **664** symbols: 0 classes, 439 functions, 160 text consts, 65 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufFacetime.dylib`
  - **Functions:** `__ZN3awd7metrics12PLRHistogram10SharedCtorEv`, `__ZN3awd7metrics12PLRHistogram10SharedDtorEv`, `__ZN3awd7metrics12PLRHistogram16default_instanceEv`, `__ZN3awd7metrics12PLRHistogram21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics12PLRHistogram21InitAsDefaultInstanceEv`, `__ZN3awd7metrics12PLRHistogram27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics12PLRHistogram4SwapEPS1_`, `__ZN3awd7metrics12PLRHistogram5ClearEv`, `__ZN3awd7metrics12PLRHistogram8CopyFromERKS1_`, `__ZN3awd7metrics12PLRHistogram9MergeFromERKS1_`, `__ZN3awd7metrics12PLRHistogramC1ERKS1_`, `__ZN3awd7metrics12PLRHistogramC1Ev`, `__ZN3awd7metrics12PLRHistogramC2ERKS1_`, `__ZN3awd7metrics12PLRHistogramC2Ev`, `__ZN3awd7metrics12PLRHistogramD0Ev` *(+424 more)*
  - **Constants (sample):** `__ZN3awd7metrics12PLRHistogram17default_instance_E`, `__ZN3awd7metrics12RTTHistogram17default_instance_E`, `__ZN3awd7metrics17VideoQualityStats17default_instance_E`, `__ZN3awd7metrics18MaxJitterHistogram17default_instance_E`, `__ZN3awd7metrics19FaceTimeVideoStatus17default_instance_E`, `__ZN3awd7metrics19RTCSessionEndMetric17default_instance_E`, `__ZN3awd7metrics21FaceTimeBasebandStats17default_instance_E`, `__ZN3awd7metrics21TargetTxRateHistogram17default_instance_E`, `__ZN3awd7metrics23FaceTimeAudioTierReport17default_instance_E`, `__ZN3awd7metrics23FaceTimeInterfaceStatus17default_instance_E`, `__ZN3awd7metrics23FaceTimeInterfaceStatus23_default_lastinterface_E`, `__ZN3awd7metrics23FaceTimeInterfaceStatus26_default_currentinterface_E`, `__ZN3awd7metrics23FaceTimePeerToPeerEnded17default_instance_E`, `__ZN3awd7metrics24AudioWindowLossHistogram17default_instance_E`, `__ZN3awd7metrics25FaceTimeCallUpgradedEvent17default_instance_E` *(+50 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufFacetimeiMessage.dylib` (`1.0.0 / 1.0.0`, **979** symbols: 0 classes, 602 functions, 271 text consts, 106 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufFacetimeiMessage.dylib`
  - **Functions:** `__ZN3awd7metrics14SMSSentMessage10SharedCtorEv`, `__ZN3awd7metrics14SMSSentMessage10SharedDtorEv`, `__ZN3awd7metrics14SMSSentMessage16default_instanceEv`, `__ZN3awd7metrics14SMSSentMessage21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics14SMSSentMessage21InitAsDefaultInstanceEv`, `__ZN3awd7metrics14SMSSentMessage27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics14SMSSentMessage4SwapEPS1_`, `__ZN3awd7metrics14SMSSentMessage5ClearEv`, `__ZN3awd7metrics14SMSSentMessage8CopyFromERKS1_`, `__ZN3awd7metrics14SMSSentMessage9MergeFromERKS1_`, `__ZN3awd7metrics14SMSSentMessageC1ERKS1_`, `__ZN3awd7metrics14SMSSentMessageC1Ev`, `__ZN3awd7metrics14SMSSentMessageC2ERKS1_`, `__ZN3awd7metrics14SMSSentMessageC2Ev`, `__ZN3awd7metrics14SMSSentMessageD0Ev` *(+587 more)*
  - **Constants (sample):** `__ZN3awd7metrics14SMSSentMessage14_default_guid_E`, `__ZN3awd7metrics14SMSSentMessage17default_instance_E`, `__ZN3awd7metrics17FaceTimeCallEnded14_default_guid_E`, `__ZN3awd7metrics17FaceTimeCallEnded17default_instance_E`, `__ZN3awd7metrics17IMessageDowngrade14_default_guid_E`, `__ZN3awd7metrics17IMessageDowngrade17default_instance_E`, `__ZN3awd7metrics18FaceTimeCallFailed14_default_guid_E`, `__ZN3awd7metrics18FaceTimeCallFailed17default_instance_E`, `__ZN3awd7metrics18SMSReceivedMessage14_default_guid_E`, `__ZN3awd7metrics18SMSReceivedMessage17default_instance_E`, `__ZN3awd7metrics19FaceTimeCallStarted14_default_guid_E`, `__ZN3awd7metrics19FaceTimeCallStarted17default_instance_E`, `__ZN3awd7metrics19IMessageSentMessage14_default_guid_E`, `__ZN3awd7metrics19IMessageSentMessage17default_instance_E`, `__ZN3awd7metrics20IMessageDeduplicated14_default_guid_E` *(+91 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufGCK.dylib` (`1.0.0 / 1.0.0`, **34** symbols: 0 classes, 25 functions, 5 text consts, 4 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufGCK.dylib`
  - **Functions:** `__ZN3awd7metrics19GCKLinkStatusReport10SharedCtorEv`, `__ZN3awd7metrics19GCKLinkStatusReport10SharedDtorEv`, `__ZN3awd7metrics19GCKLinkStatusReport16default_instanceEv`, `__ZN3awd7metrics19GCKLinkStatusReport21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics19GCKLinkStatusReport21InitAsDefaultInstanceEv`, `__ZN3awd7metrics19GCKLinkStatusReport27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics19GCKLinkStatusReport4SwapEPS1_`, `__ZN3awd7metrics19GCKLinkStatusReport5ClearEv`, `__ZN3awd7metrics19GCKLinkStatusReport8CopyFromERKS1_`, `__ZN3awd7metrics19GCKLinkStatusReport9MergeFromERKS1_`, `__ZN3awd7metrics19GCKLinkStatusReportC1ERKS1_`, `__ZN3awd7metrics19GCKLinkStatusReportC1Ev`, `__ZN3awd7metrics19GCKLinkStatusReportC2ERKS1_`, `__ZN3awd7metrics19GCKLinkStatusReportC2Ev`, `__ZN3awd7metrics19GCKLinkStatusReportD0Ev` *(+10 more)*
  - **Constants:** `__ZN3awd7metrics19GCKLinkStatusReport17default_instance_E`, `__ZN3awd7metrics42static_descriptor_initializer_GCK_2eproto_E`, `__ZTIN3awd7metrics19GCKLinkStatusReportE`, `__ZTVN3awd7metrics19GCKLinkStatusReportE`
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufIDS.dylib` (`1.0.0 / 1.0.0`, **359** symbols: 0 classes, 255 functions, 64 text consts, 40 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufIDS.dylib`
  - **Functions:** `__ZN3awd7metrics18IDSLocalMessageRTT10SharedCtorEv`, `__ZN3awd7metrics18IDSLocalMessageRTT10SharedDtorEv`, `__ZN3awd7metrics18IDSLocalMessageRTT16default_instanceEv`, `__ZN3awd7metrics18IDSLocalMessageRTT21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics18IDSLocalMessageRTT21InitAsDefaultInstanceEv`, `__ZN3awd7metrics18IDSLocalMessageRTT27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics18IDSLocalMessageRTT4SwapEPS1_`, `__ZN3awd7metrics18IDSLocalMessageRTT5ClearEv`, `__ZN3awd7metrics18IDSLocalMessageRTT8CopyFromERKS1_`, `__ZN3awd7metrics18IDSLocalMessageRTT9MergeFromERKS1_`, `__ZN3awd7metrics18IDSLocalMessageRTTC1ERKS1_`, `__ZN3awd7metrics18IDSLocalMessageRTTC1Ev`, `__ZN3awd7metrics18IDSLocalMessageRTTC2ERKS1_`, `__ZN3awd7metrics18IDSLocalMessageRTTC2Ev`, `__ZN3awd7metrics18IDSLocalMessageRTTD0Ev` *(+240 more)*
  - **Constants (sample):** `__ZN3awd7metrics18IDSLocalMessageRTT17default_instance_E`, `__ZN3awd7metrics19IDSMagnetCorruption17default_instance_E`, `__ZN3awd7metrics23IDSLocalMessageTimedOut17default_instance_E`, `__ZN3awd7metrics25IDSWiProxConnectionFailed17default_instance_E`, `__ZN3awd7metrics26IDSWiProxConnectionSuccess17default_instance_E`, `__ZN3awd7metrics27IDSLocalDeliveryMessageSent17_default_service_E`, `__ZN3awd7metrics27IDSLocalDeliveryMessageSent17default_instance_E`, `__ZN3awd7metrics28IDSLocalDeliverySocketClosed17_default_service_E`, `__ZN3awd7metrics28IDSLocalDeliverySocketClosed17default_instance_E`, `__ZN3awd7metrics28IDSLocalDeliverySocketOpened17_default_service_E`, `__ZN3awd7metrics28IDSLocalDeliverySocketOpened17default_instance_E`, `__ZN3awd7metrics31IDSClientProcessReceivedMessage17_default_service_E`, `__ZN3awd7metrics31IDSClientProcessReceivedMessage17default_instance_E`, `__ZN3awd7metrics31IDSLocalDeliveryMessageReceived17_default_service_E`, `__ZN3awd7metrics31IDSLocalDeliveryMessageReceived17default_instance_E` *(+25 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufLibnetcore.dylib` (`1.0.0 / 1.0.0`, **240** symbols: 0 classes, 143 functions, 72 text consts, 25 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufLibnetcore.dylib`
  - **Functions:** `__ZN3awd7metrics18LBConnectionReport10SharedCtorEv`, `__ZN3awd7metrics18LBConnectionReport10SharedDtorEv`, `__ZN3awd7metrics18LBConnectionReport16default_instanceEv`, `__ZN3awd7metrics18LBConnectionReport21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics18LBConnectionReport21InitAsDefaultInstanceEv`, `__ZN3awd7metrics18LBConnectionReport27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics18LBConnectionReport4SwapEPS1_`, `__ZN3awd7metrics18LBConnectionReport5ClearEv`, `__ZN3awd7metrics18LBConnectionReport8CopyFromERKS1_`, `__ZN3awd7metrics18LBConnectionReport9MergeFromERKS1_`, `__ZN3awd7metrics18LBConnectionReportC1ERKS1_`, `__ZN3awd7metrics18LBConnectionReportC1Ev`, `__ZN3awd7metrics18LBConnectionReportC2ERKS1_`, `__ZN3awd7metrics18LBConnectionReportC2Ev`, `__ZN3awd7metrics18LBConnectionReportD0Ev` *(+128 more)*
  - **Constants (sample):** `__ZN3awd7metrics18LBConnectionReport17default_instance_E`, `__ZN3awd7metrics21MPTCPConnectionReport17default_instance_E`, `__ZN3awd7metrics21MPTCPConnectionReport19_default_client_id_E`, `__ZN3awd7metrics21MPTCPConnectionReport38_default_establishment_interface_name_E`, `__ZN3awd7metrics22LBEndpointsFetchReport17default_instance_E`, `__ZN3awd7metrics24LBClientConnectionReport17default_instance_E`, `__ZN3awd7metrics27MPTCPSubflowSwitchingReport17default_instance_E`, `__ZN3awd7metrics27MPTCPSubflowSwitchingReport34_default_switch_to_interface_name_E`, `__ZN3awd7metrics27MPTCPSubflowSwitchingReport36_default_switch_from_interface_name_E`, `__ZN3awd7metrics30MPTCPConnectionInterfaceReport17default_instance_E`, `__ZN3awd7metrics30MPTCPConnectionInterfaceReport24_default_interface_name_E`, `__ZN3awd7metrics44static_descriptor_initializer_MPTCP_2eproto_E`, `__ZN3awd7metrics47static_descriptor_initializer_Ledbelly_2eproto_E`, `__ZTIN3awd7metrics18LBConnectionReportE`, `__ZTIN3awd7metrics21MPTCPConnectionReportE` *(+10 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufLocation.dylib` (`1.0.0 / 1.0.0`, **661** symbols: 0 classes, 417 functions, 173 text consts, 71 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufLocation.dylib`
  - **Functions:** `__ZN3awd7metrics11MotionState10SharedCtorEv`, `__ZN3awd7metrics11MotionState10SharedDtorEv`, `__ZN3awd7metrics11MotionState16default_instanceEv`, `__ZN3awd7metrics11MotionState21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics11MotionState21InitAsDefaultInstanceEv`, `__ZN3awd7metrics11MotionState27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics11MotionState4SwapEPS1_`, `__ZN3awd7metrics11MotionState5ClearEv`, `__ZN3awd7metrics11MotionState8CopyFromERKS1_`, `__ZN3awd7metrics11MotionState9MergeFromERKS1_`, `__ZN3awd7metrics11MotionStateC1ERKS1_`, `__ZN3awd7metrics11MotionStateC1Ev`, `__ZN3awd7metrics11MotionStateC2ERKS1_`, `__ZN3awd7metrics11MotionStateC2Ev`, `__ZN3awd7metrics11MotionStateD0Ev` *(+402 more)*
  - **Constants (sample):** `__ZN3awd7metrics11MotionState17default_instance_E`, `__ZN3awd7metrics11MotionState18_default_bundleid_E`, `__ZN3awd7metrics13MotionTrigger17default_instance_E`, `__ZN3awd7metrics13MotionTrigger18_default_bundleid_E`, `__ZN3awd7metrics14CompassSession17default_instance_E`, `__ZN3awd7metrics14CompassSession18_default_bundleid_E`, `__ZN3awd7metrics17LocationWifiUsage17default_instance_E`, `__ZN3awd7metrics17LocationWifiUsage18_default_bundleid_E`, `__ZN3awd7metrics17MotionGyroMiniCal17default_instance_E`, `__ZN3awd7metrics19LocationMapMatching17default_instance_E`, `__ZN3awd7metrics19LocationMapMatching18_default_bundleid_E`, `__ZN3awd7metrics19MotionDropDetection17default_instance_E`, `__ZN3awd7metrics21LocationServicesState17default_instance_E`, `__ZN3awd7metrics21LocationServicesState18_default_bundleid_E`, `__ZN3awd7metrics21LocationUpdateSession17default_instance_E` *(+56 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufMMCS.dylib` (`1.0.0 / 1.0.0`, **284** symbols: 0 classes, 140 functions, 112 text consts, 32 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufMMCS.dylib`
  - **Functions:** `__ZN3awd7metrics11MMCSTcpInfo10SharedCtorEv`, `__ZN3awd7metrics11MMCSTcpInfo10SharedDtorEv`, `__ZN3awd7metrics11MMCSTcpInfo16default_instanceEv`, `__ZN3awd7metrics11MMCSTcpInfo21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics11MMCSTcpInfo21InitAsDefaultInstanceEv`, `__ZN3awd7metrics11MMCSTcpInfo27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics11MMCSTcpInfo4SwapEPS1_`, `__ZN3awd7metrics11MMCSTcpInfo5ClearEv`, `__ZN3awd7metrics11MMCSTcpInfo8CopyFromERKS1_`, `__ZN3awd7metrics11MMCSTcpInfo9MergeFromERKS1_`, `__ZN3awd7metrics11MMCSTcpInfoC1ERKS1_`, `__ZN3awd7metrics11MMCSTcpInfoC1Ev`, `__ZN3awd7metrics11MMCSTcpInfoC2ERKS1_`, `__ZN3awd7metrics11MMCSTcpInfoC2Ev`, `__ZN3awd7metrics11MMCSTcpInfoD0Ev` *(+125 more)*
  - **Constants (sample):** `__ZN3awd7metrics11MMCSTcpInfo17default_instance_E`, `__ZN3awd7metrics12MMCSHttpInfo17default_instance_E`, `__ZN3awd7metrics12MMCSHttpInfo21_default_errordomain_E`, `__ZN3awd7metrics12MMCSHttpInfo23_default_locatorscheme_E`, `__ZN3awd7metrics12MMCSHttpInfo25_default_locatorhostname_E`, `__ZN3awd7metrics12MMCSHttpInfo28_default_locatorpeeraddress_E`, `__ZN3awd7metrics12MMCSHttpInfo29_default_interfaceidentifier_E`, `__ZN3awd7metrics16MMCSChunkingInfo17default_instance_E`, `__ZN3awd7metrics16MMCSChunkingInfo21_default_errordomain_E`, `__ZN3awd7metrics18MMCSGetRequestInfo17default_instance_E`, `__ZN3awd7metrics18MMCSGetRequestInfo18_default_clientid_E`, `__ZN3awd7metrics18MMCSGetRequestInfo28_default_requesterrordomain_E`, `__ZN3awd7metrics18MMCSGetRequestInfo30_default_cancellederrordomain_E`, `__ZN3awd7metrics18MMCSPutRequestInfo17default_instance_E`, `__ZN3awd7metrics18MMCSPutRequestInfo18_default_clientid_E` *(+17 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufSiri.dylib` (`1.0.0 / 1.0.0`, **311** symbols: 0 classes, 232 functions, 46 text consts, 33 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufSiri.dylib`
  - **Functions:** `__ZN3awd7metrics16SiriVoiceSendEnd10SharedCtorEv`, `__ZN3awd7metrics16SiriVoiceSendEnd10SharedDtorEv`, `__ZN3awd7metrics16SiriVoiceSendEnd16default_instanceEv`, `__ZN3awd7metrics16SiriVoiceSendEnd21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics16SiriVoiceSendEnd21InitAsDefaultInstanceEv`, `__ZN3awd7metrics16SiriVoiceSendEnd27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics16SiriVoiceSendEnd4SwapEPS1_`, `__ZN3awd7metrics16SiriVoiceSendEnd5ClearEv`, `__ZN3awd7metrics16SiriVoiceSendEnd8CopyFromERKS1_`, `__ZN3awd7metrics16SiriVoiceSendEnd9MergeFromERKS1_`, `__ZN3awd7metrics16SiriVoiceSendEndC1ERKS1_`, `__ZN3awd7metrics16SiriVoiceSendEndC1Ev`, `__ZN3awd7metrics16SiriVoiceSendEndC2ERKS1_`, `__ZN3awd7metrics16SiriVoiceSendEndC2Ev`, `__ZN3awd7metrics16SiriVoiceSendEndD0Ev` *(+217 more)*
  - **Constants (sample):** `__ZN3awd7metrics16SiriVoiceSendEnd17default_instance_E`, `__ZN3awd7metrics18SiriVoiceSendStart17default_instance_E`, `__ZN3awd7metrics20SiriSpeechRecognized17default_instance_E`, `__ZN3awd7metrics21SiriVoiceRecordingEnd17default_instance_E`, `__ZN3awd7metrics22SiriNetworkAnalyzerRun17default_instance_E`, `__ZN3awd7metrics22SiriSessionLoadTimeout17default_instance_E`, `__ZN3awd7metrics22SiriSessionLoadTimeout23_default_connectionurl_E`, `__ZN3awd7metrics23SiriVoiceRecordingStart17default_instance_E`, `__ZN3awd7metrics24SiriServerConnectionOpen17default_instance_E`, `__ZN3awd7metrics25SiriServerConnectionStart17default_instance_E`, `__ZN3awd7metrics26SiriServerConnectionFailed17default_instance_E`, `__ZN3awd7metrics26SiriServerConnectionFailed21_default_errordomain_E`, `__ZN3awd7metrics43static_descriptor_initializer_Siri_2eproto_E`, `__ZTIN3awd7metrics16SiriVoiceSendEndE`, `__ZTIN3awd7metrics18SiriVoiceSendStartE` *(+18 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufVPN.dylib` (`1.0.0 / 1.0.0`, **160** symbols: 0 classes, 30 functions, 125 text consts, 5 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufVPN.dylib`
  - **Functions:** `__ZN3awd7metrics10VPNSession10SharedCtorEv`, `__ZN3awd7metrics10VPNSession10SharedDtorEv`, `__ZN3awd7metrics10VPNSession16default_instanceEv`, `__ZN3awd7metrics10VPNSession21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics10VPNSession21InitAsDefaultInstanceEv`, `__ZN3awd7metrics10VPNSession27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics10VPNSession4SwapEPS1_`, `__ZN3awd7metrics10VPNSession5ClearEv`, `__ZN3awd7metrics10VPNSession8CopyFromERKS1_`, `__ZN3awd7metrics10VPNSession9MergeFromERKS1_`, `__ZN3awd7metrics10VPNSessionC1ERKS1_`, `__ZN3awd7metrics10VPNSessionC1Ev`, `__ZN3awd7metrics10VPNSessionC2ERKS1_`, `__ZN3awd7metrics10VPNSessionC2Ev`, `__ZN3awd7metrics10VPNSessionD0Ev` *(+15 more)*
  - **Constants:** `__ZN3awd7metrics10VPNSession17default_instance_E`, `__ZN3awd7metrics10VPNSession18_default_protocol_E`, `__ZN3awd7metrics42static_descriptor_initializer_VPN_2eproto_E`, `__ZTIN3awd7metrics10VPNSessionE`, `__ZTVN3awd7metrics10VPNSessionE`
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufWifi.dylib` (`1.0.0 / 1.0.0`, **820** symbols: 0 classes, 531 functions, 208 text consts, 81 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufWifi.dylib`
  - **Functions:** `__ZN3awd7metrics14WifiPowerState10SharedCtorEv`, `__ZN3awd7metrics14WifiPowerState10SharedDtorEv`, `__ZN3awd7metrics14WifiPowerState16default_instanceEv`, `__ZN3awd7metrics14WifiPowerState21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics14WifiPowerState21InitAsDefaultInstanceEv`, `__ZN3awd7metrics14WifiPowerState27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics14WifiPowerState4SwapEPS1_`, `__ZN3awd7metrics14WifiPowerState5ClearEv`, `__ZN3awd7metrics14WifiPowerState8CopyFromERKS1_`, `__ZN3awd7metrics14WifiPowerState9MergeFromERKS1_`, `__ZN3awd7metrics14WifiPowerStateC1ERKS1_`, `__ZN3awd7metrics14WifiPowerStateC1Ev`, `__ZN3awd7metrics14WifiPowerStateC2ERKS1_`, `__ZN3awd7metrics14WifiPowerStateC2Ev`, `__ZN3awd7metrics14WifiPowerStateD0Ev` *(+516 more)*
  - **Constants (sample):** `__ZN3awd7metrics14WifiPowerState17default_instance_E`, `__ZN3awd7metrics15WifiAssociation17default_instance_E`, `__ZN3awd7metrics15WifiAssociation18_default_security_E`, `__ZN3awd7metrics15WifiAssociation19_default_bssid_oui_E`, `__ZN3awd7metrics15WifiAssociation27_default_deauth_source_oui_E`, `__ZN3awd7metrics18WiFiMetricWowState17default_instance_E`, `__ZN3awd7metrics19WifiHardwareVersion17default_instance_E`, `__ZN3awd7metrics19WifiHardwareVersion25_default_hardwareversion_E`, `__ZN3awd7metrics20WifiMostUsedNetworks16_default_ap_oui_E`, `__ZN3awd7metrics20WifiMostUsedNetworks17default_instance_E`, `__ZN3awd7metrics21WiFiMetricRssiHistory17default_instance_E`, `__ZN3awd7metrics22WiFiMetricNetworkPrefs17default_instance_E`, `__ZN3awd7metrics24WiFiMetricInterfaceStats17default_instance_E`, `__ZN3awd7metrics24WiFiMetricLinkChangeData13_default_oui_E`, `__ZN3awd7metrics24WiFiMetricLinkChangeData17default_instance_E` *(+66 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufWirelessProximity.dylib` (`1.0.0 / 1.0.0`, **765** symbols: 0 classes, 531 functions, 119 text consts, 115 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDProtobufWirelessProximity.dylib`
  - **Functions:** `__ZN3awd7metrics18WiProxLeDeviceLost10SharedCtorEv`, `__ZN3awd7metrics18WiProxLeDeviceLost10SharedDtorEv`, `__ZN3awd7metrics18WiProxLeDeviceLost16default_instanceEv`, `__ZN3awd7metrics18WiProxLeDeviceLost21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7metrics18WiProxLeDeviceLost21InitAsDefaultInstanceEv`, `__ZN3awd7metrics18WiProxLeDeviceLost27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE`, `__ZN3awd7metrics18WiProxLeDeviceLost4SwapEPS1_`, `__ZN3awd7metrics18WiProxLeDeviceLost5ClearEv`, `__ZN3awd7metrics18WiProxLeDeviceLost8CopyFromERKS1_`, `__ZN3awd7metrics18WiProxLeDeviceLost9MergeFromERKS1_`, `__ZN3awd7metrics18WiProxLeDeviceLostC1ERKS1_`, `__ZN3awd7metrics18WiProxLeDeviceLostC1Ev`, `__ZN3awd7metrics18WiProxLeDeviceLostC2ERKS1_`, `__ZN3awd7metrics18WiProxLeDeviceLostC2Ev`, `__ZN3awd7metrics18WiProxLeDeviceLostD0Ev` *(+516 more)*
  - **Constants (sample):** `__ZN3awd7metrics18WiProxLeDeviceLost16_default_peerid_E`, `__ZN3awd7metrics18WiProxLeDeviceLost17default_instance_E`, `__ZN3awd7metrics18WiProxLeDeviceLost19_default_sessionid_E`, `__ZN3awd7metrics20WiProxBluetoothState17default_instance_E`, `__ZN3awd7metrics22WiProxLeScanStopResult17default_instance_E`, `__ZN3awd7metrics22WiProxLeScanStopResult19_default_sessionid_E`, `__ZN3awd7metrics22WiProxLeSendDataResult16_default_peerid_E`, `__ZN3awd7metrics22WiProxLeSendDataResult17default_instance_E`, `__ZN3awd7metrics22WiProxLeSendDataResult19_default_sessionid_E`, `__ZN3awd7metrics22WiProxLeSendDataResult22_default_resultstring_E`, `__ZN3awd7metrics23WiProxLeScanStartResult17default_instance_E`, `__ZN3awd7metrics23WiProxLeScanStartResult19_default_sessionid_E`, `__ZN3awd7metrics23WiProxLeScanStartResult22_default_resultstring_E`, `__ZN3awd7metrics23WiProxLeScanStopRequest17default_instance_E`, `__ZN3awd7metrics23WiProxLeScanStopRequest19_default_sessionid_E` *(+100 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupport.dylib` (`1.0.0 / 1.0.0`, **18** symbols: 0 classes, 16 functions, 2 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupport.dylib`
  - **Functions:** `__Z29_AWDgetDescriptionForFilenamePKc`, `__ZN3awd7reflect14getBuiltinTypeENS0_30DeviceConfiguration_TypeHandleE`, `__ZN3awd7reflect14sDumpMetricLogEPKvm`, `__ZN3awd7reflect15sDumpMetricFileEPKvm`, `__ZN3awd7reflect19DeviceConfiguration19getLabelForSubfieldENS0_30DeviceConfiguration_TypeHandleEj`, `__ZN3awd7reflect19DeviceConfiguration20getLabelForEnumValueENS0_30DeviceConfiguration_TypeHandleEjy`, `__ZN3awd7reflect19DeviceConfiguration24getTypeHandleForSubfieldENS0_30DeviceConfiguration_TypeHandleEj`, `__ZN3awd7reflect22sDumpMetricLogFromFileEi`, `__ZN3awd7reflect23sDumpMetricFileFromFileEi`, `__ZN3awd7reflect24sDumpDeviceConfigurationEPKvm`, `__ZN3awd7reflect32sDumpDeviceConfigurationFromFileEi`, `__ZN3awd7reflect9MetricLog19getLabelForSubfieldENS0_20MetricLog_TypeHandleEj`, `__ZN3awd7reflect9MetricLog20getLabelForEnumValueENS0_20MetricLog_TypeHandleEjy`, `_createDescriptionForMetriclogFile`, `_setupAWDConnection` *(+1 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportConfig.dylib` (`1.0.0 / 1.0.0`, **503** symbols: 0 classes, 365 functions, 87 text consts, 51 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportConfig.dylib`
  - **Functions:** `__ZN18VectorOutputStream4NextEPPvPi`, `__ZN18VectorOutputStream6BackUpEi`, `__ZN18VectorOutputStreamC1EPNSt3__16vectorIhNS0_9allocatorIhEEEE`, `__ZN18VectorOutputStreamC2EPNSt3__16vectorIhNS0_9allocatorIhEEEE`, `__ZN18VectorOutputStreamD0Ev`, `__ZN18VectorOutputStreamD1Ev`, `__ZN18VectorOutputStreamD2Ev`, `__ZN3awd24getTypeHandleForMetricIdEj`, `__ZN3awd28getTimestampFieldForMetricIdEj`, `__ZN3awd7profile11TypeVariant10SharedCtorEv`, `__ZN3awd7profile11TypeVariant10SharedDtorEv`, `__ZN3awd7profile11TypeVariant16default_instanceEv`, `__ZN3awd7profile11TypeVariant21CheckTypeAndMergeFromERKN6google8protobuf11MessageLiteE`, `__ZN3awd7profile11TypeVariant21InitAsDefaultInstanceEv`, `__ZN3awd7profile11TypeVariant27MergePartialFromCodedStreamEPN6google8protobuf2io16CodedInputStreamE` *(+350 more)*
  - **Constants (sample):** `__ZN3awd7profile11TypeVariant17default_instance_E`, `__ZN3awd7profile11TypeVariant21_default_value_bytes_E`, `__ZN3awd7profile11TypeVariant22_default_value_string_E`, `__ZN3awd7profile12LogParameter13_default_key_E`, `__ZN3awd7profile12LogParameter15_default_value_E`, `__ZN3awd7profile12LogParameter17default_instance_E`, `__ZN3awd7profile13TriggerSource17default_instance_E`, `__ZN3awd7profile13TriggerSource26_default_debug_menu_label_E`, `__ZN3awd7profile14MetricFileSpec17default_instance_E`, `__ZN3awd7profile14ProcessingRule17default_instance_E`, `__ZN3awd7profile15ConditionClause17default_instance_E`, `__ZN3awd7profile19DeviceConfiguration17default_instance_E`, `__ZN3awd7profile19DeviceConfiguration24_default_displaymessage_E`, `__ZN3awd7profile21TriggerProcessingRule17default_instance_E`, `__ZN3awd7profile22ComponentConfiguration17default_instance_E` *(+36 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportFramework.dylib` (`1.0.0 / 1.0.0`, **1733** symbols: 142 classes, 167 functions, 7 text consts, 5 data consts, 1270 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportFramework.dylib`
  - **ObjC classes:** `AWDAirPlayAudioSessionEndedOnClient`, `AWDAirPlayAudioSessionEndedOnServer`, `AWDAirPlayAudioSessionStartedOnClient`, `AWDAirPlayAudioSessionStartedOnServer`, `AWDAirPlayPhotoSessionEndedOnClient`, `AWDAirPlayPhotoSessionEndedOnServer`, `AWDAirPlayPhotoSessionStartedOnClient`, `AWDAirPlayPhotoSessionStartedOnServer`, `AWDAirPlayScreenSessionEndedOnClient`, `AWDAirPlayScreenSessionEndedOnServer`, `AWDAirPlayScreenSessionStartedOnClient`, `AWDAirPlayScreenSessionStartedOnServer`, `AWDAirPlaySessionEnded`, `AWDAirPlaySessionStarted`, `AWDAirPlaySlideshowSessionEndedOnClient`, `AWDAirPlaySlideshowSessionEndedOnServer`, `AWDAirPlaySlideshowSessionStartedOnClient`, `AWDAirPlaySlideshowSessionStartedOnServer`, `AWDAirPlayVideoSessionEndedOnClient`, `AWDAirPlayVideoSessionEndedOnServer` *(+122 more)*
  - **Functions:** `_AWDAirPlayAudioSessionEndedOnClientReadFrom`, `_AWDAirPlayAudioSessionEndedOnServerReadFrom`, `_AWDAirPlayAudioSessionStartedOnClientReadFrom`, `_AWDAirPlayAudioSessionStartedOnServerReadFrom`, `_AWDAirPlayPhotoSessionEndedOnClientReadFrom`, `_AWDAirPlayPhotoSessionEndedOnServerReadFrom`, `_AWDAirPlayPhotoSessionStartedOnClientReadFrom`, `_AWDAirPlayPhotoSessionStartedOnServerReadFrom`, `_AWDAirPlayScreenSessionEndedOnClientReadFrom`, `_AWDAirPlayScreenSessionEndedOnServerReadFrom`, `_AWDAirPlayScreenSessionStartedOnClientReadFrom`, `_AWDAirPlayScreenSessionStartedOnServerReadFrom`, `_AWDAirPlaySessionEndedReadFrom`, `_AWDAirPlaySessionStartedReadFrom`, `_AWDAirPlaySlideshowSessionEndedOnClientReadFrom` *(+152 more)*
  - **Constants:** `__ZN3awd7metrics12SimpleMetric17default_instance_E`, `__ZN3awd7metrics12SimpleMetric21_default_valuestring_E`, `__ZN3awd7metrics51static_descriptor_initializer_SimpleMetric_2eproto_E`, `__ZTIN3awd7metrics12SimpleMetricE`, `__ZTVN3awd7metrics12SimpleMetricE`
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportInfo.dylib` (`1.0.0 / 1.0.0`, **5** symbols: 0 classes, 5 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportInfo.dylib`
  - **Functions:** `__ZN3awd14sGetMetricTypeEj`, `__ZN3awd19getNameForComponentEj`, `__ZN3awd19sGetGenericMetricIdEv`, `__ZN3awd22getMetricsForComponentEj`, `__ZN3awd23getComponentForMetricIdEj`
- **Stub:** `WirelessDiagnostics.framework/Versions/A/Libraries/libprotobuf.dylib` (`1.0.0 / 1.0.0`, **1677** symbols: 0 classes, 1341 functions, 175 text consts, 161 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libprotobuf.dylib`
  - **Functions:** `__ZN6google8protobuf10ReflectionD0Ev`, `__ZN6google8protobuf10ReflectionD1Ev`, `__ZN6google8protobuf10ReflectionD2Ev`, `__ZN6google8protobuf10SimpleDtoaEd`, `__ZN6google8protobuf10SimpleFtoaEf`, `__ZN6google8protobuf10SimpleItoaEi`, `__ZN6google8protobuf10SimpleItoaEj`, `__ZN6google8protobuf10SimpleItoaEl`, `__ZN6google8protobuf10SimpleItoaEm`, `__ZN6google8protobuf10SimpleItoaEx`, `__ZN6google8protobuf10SimpleItoaEy`, `__ZN6google8protobuf10TextFormat13PrintToStringERKNS0_7MessageEPNSt3__112basic_stringIcNS5_11char_traitsIcEENS5_9allocatorIcEEEE`, `__ZN6google8protobuf10TextFormat15MergeFromStringERKNSt3__112basic_stringIcNS2_11char_traitsIcEENS2_9allocatorIcEEEEPNS0_7MessageE`, `__ZN6google8protobuf10TextFormat15ParseFromStringERKNSt3__112basic_stringIcNS2_11char_traitsIcEENS2_9allocatorIcEEEEPNS0_7MessageE`, `__ZN6google8protobuf10TextFormat18PrintUnknownFieldsERKNS0_15UnknownFieldSetEPNS0_2io20ZeroCopyOutputStreamE` *(+1326 more)*
  - **Constants (sample):** `__ZN6google8protobuf11EnumOptions17default_instance_E`, `__ZN6google8protobuf11FileOptions17default_instance_E`, `__ZN6google8protobuf11FileOptions22_default_java_package_E`, `__ZN6google8protobuf11FileOptions30_default_java_outer_classname_E`, `__ZN6google8protobuf12FieldOptions17default_instance_E`, `__ZN6google8protobuf12FieldOptions30_default_experimental_map_key_E`, `__ZN6google8protobuf13MethodOptions17default_instance_E`, `__ZN6google8protobuf14MessageOptions17default_instance_E`, `__ZN6google8protobuf14ServiceOptions17default_instance_E`, `__ZN6google8protobuf15DescriptorProto14_default_name_E`, `__ZN6google8protobuf15DescriptorProto17default_instance_E`, `__ZN6google8protobuf15FieldDescriptor11kTypeToNameE`, `__ZN6google8protobuf15FieldDescriptor12kLabelToNameE`, `__ZN6google8protobuf16EnumValueOptions17default_instance_E`, `__ZN6google8protobuf17FileDescriptorSet17default_instance_E` *(+146 more)*
- **Stub:** `WirelessDiagnostics.framework/Versions/A/WirelessDiagnostics` (`1.0.0 / 712.0.0`, **339** symbols: 3 classes, 279 functions, 13 text consts, 41 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/WirelessDiagnostics`
  - **Re-exports:** `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportFramework.dylib`, `/System/Library/PrivateFrameworks/WirelessDiagnostics.framework/Versions/A/Libraries/libAWDSupportInfo.dylib`
  - **ObjC classes:** `AWDMetricContainer`, `AWDMetricManager`, `AWDServerConnection`
  - **Functions:** `_AWDPostSimpleMetric`, `_AWDPostSimpleMetricWithBool`, `_AWDPostSimpleMetricWithInteger`, `_AWDPostSimpleMetricWithString`, `_AWDPostSimpleMetricWithUnsignedInteger`, `__Z29AWDPostSimpleMetricWithStringjNSt3__112basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEEE`, `__ZN15CSIStringStreamC1Ev`, `__ZN15CSIStringStreamC2Ev`, `__ZN15CSIStringStreamD1Ev`, `__ZN15CSIStringStreamD2Ev`, `__ZN3awd12MetricBuffer11setMaxCountEj`, `__ZN3awd12MetricBuffer16addTimeInSecondsENSt3__16chrono8durationIxNS1_5ratioILl1ELl1EEEEE`, `__ZN3awd12MetricBuffer17_deleteOldMetricsEv`, `__ZN3awd12MetricBuffer17lastTimeInSecondsEy`, `__ZN3awd12MetricBuffer19setMaxTimeInSecondsENSt3__16chrono8durationIxNS1_5ratioILl1ELl1EEEEE` *(+264 more)*
  - **Constants (sample):** `__ZN3awd13MetricFactory20fSharedMetricFactoryE`, `__ZN5ctLog11dummyStreamE`, `__ZN5ctLog14sSyntacticLockE`, `__ZN5ctLog2fdE`, `__ZN5ctLog6endlogE`, `__ZN5ctLog7csiout_E`, `__ZN5ctLog7logLockE`, `__ZN5ctLog7sClientE`, `__ZN5ctLog8alertLvlE`, `__ZN5ctLog9doLoggingE`, `__ZN8platform15kDaemonUsernameE`, `__ZN8platform16kDaemonPlistPathE`, `__ZN8platform18kDaemonLogFilenameE`, `__ZN8platform27kAnonChangeNotificationNameE`, `__ZN8platform29kConfigChangeNotificationNameE` *(+26 more)*

### `WirelessProximity.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires 10.10 AWDL/BLE/airportd Continuity kernel/daemon stack.
- **Stub:** `WirelessProximity.framework/Versions/A/WirelessProximity` (`1.0.0 / 1.0.0`, **46** symbols: 9 classes, 5 functions, 0 text consts, 23 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/WirelessProximity.framework/Versions/A/WirelessProximity`
  - **ObjC classes:** `WPAWDL`, `WPAdvertising`, `WPAirPlaySolo`, `WPContinuity`, `WPDeviceScanner`, `WPTransfer`, `WPZoneTracker`, `WirelessProximity`, `XPCClient`
  - **Functions:** `_WPLoggingInit`, `_WirelessProximityFileLogHelper`, `_WirelessProximityFileLogHelperFlushFileCache`, `_WirelessProximityLoggingStatusChanged`, `_isWPPoweredOn`
  - **Constants (sample):** `_WPBeaconAdvInterval`, `_WPBeaconTX`, `_WPBeaconType`, `_WPBeaconTypeATVSetup`, `_WPBeaconTypeAirPlayTargetPresence`, `_WPBeaconTypeAirPlayTargetPresencePayload`, `_WPBeaconTypeCompany`, `_WPBeaconTypeCompanyMajor`, `_WPBeaconTypeCompanyMinor`, `_WPBeaconTypeCompanyUUID`, `_WPBeaconTypeFindMyPhone`, `_WPBeaconTypeFindMyPhonePayload`, `_WPBeaconTypeFloor`, `_WPBeaconTypeGPSAccuracy`, `_WPBeaconTypeGPSAltitude` *(+8 more)*

### `XprotectFramework.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** System malware signature framework.
- **Stub:** `XprotectFramework.framework/Versions/A/XprotectFramework` (`1.0.0 / 1.0.0`, **37** symbols: 4 classes, 0 functions, 0 text consts, 19 data consts, 10 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/XprotectFramework.framework/Versions/A/XprotectFramework`
  - **ObjC classes:** `PatternMatch`, `PatternMatchingCheck`, `WorkerThreadClass`, `XProtectAnalysis`
  - **Constants (sample):** `_SignatureHexCharacters`, `_SignaturePatternSeparators`, `_XProtectAnalysisError`, `_XProtectCaspianContext`, `_XProtectDetectionType`, `_XProtectMalwareType`, `_XProtectMatchTypeMatch`, `_XProtectMatchTypeMatchAll`, `_XProtectMatchTypeMatchAny`, `_XProtectSignatureDescription`, `_XProtectSignatureFilter`, `_XProtectSignatureIdentity`, `_XProtectSignatureMatchFilter`, `_XProtectSignatureMatchType`, `_XProtectSignatureMatches` *(+4 more)*

### `acfs.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires Xsan / Apple Cluster File System kernel driver.
- **Stub:** `acfs.framework/Versions/A/acfs` (`1.0.0 / 1.0.0`, **63** symbols: 0 classes, 55 functions, 0 text consts, 8 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/acfs.framework/Versions/A/acfs`
  - **Functions:** `_GetXsanConfigEssentials`, `_buildRevisionStringFromConfig`, `_buildSanConfig`, `_buildSanConfigC`, `_buildSanConfigCF`, `_calculateMachineIPMap`, `_changeXsanIPAddr`, `_checkSanConfigChange`, `_checkSanConfigChangeWithServer`, `_configPlistIsController`, `_configPlistIsMaster`, `_configPlistIsZombie`, `_createNewXsanConfig`, `_createNewXsanConfigForConfig`, `_culSanConfig` *(+40 more)*
  - **Constants:** `_CFXsanErrorDomain`, `_cfgSuffix`, `_cfgpSuffix`, `_cfgxSuffix`, `_configKey`, `_controllersKey`, `_kXsanAttributeRevision`, `_mtimeKey`

### `kperfdata.framework`
- **Tier:** Tier 3 — Daemon / Kernel / Hardware
- **Notes:** Requires 10.10 XNU `kperf` kernel tracing ABI.
- **Stub:** `kperfdata.framework/Versions/A/kperfdata` (`1.0.0 / 1.0.0`, **40** symbols: 0 classes, 40 functions, 0 text consts, 0 data consts, 0 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/kperfdata.framework/Versions/A/kperfdata`
  - **Functions:** `_kpdecode_cursor_clearchunk`, `_kpdecode_cursor_create`, `_kpdecode_cursor_flush`, `_kpdecode_cursor_free`, `_kpdecode_cursor_get_stats`, `_kpdecode_cursor_next_record`, `_kpdecode_cursor_set_option`, `_kpdecode_cursor_setchunk`, `_kpdecode_record_free`, `_kpfile_add_header`, `_kpfile_close`, `_kpfile_fdopenin`, `_kpfile_fdopenout`, `_kpfile_get_bitwidth`, `_kpfile_get_chunk_length` *(+25 more)*

### `vCard.framework`
- **Tier:** Tier 1 — Pure Data Serialization
- **Notes:** vCard parsing/serialization; mostly Foundation/CoreFoundation userspace logic.
- **Stub:** `vCard.framework/Versions/A/vCard` (`1.0.0 / 1579.0.0`, **391** symbols: 63 classes, 0 functions, 2 text consts, 100 data consts, 163 ivars)
  - **Install name:** `/System/Library/PrivateFrameworks/vCard.framework/Versions/A/vCard`
  - **Matching removed 10.9 public symbols:** {'AddressBook.framework': 2}
  - **ObjC classes:** `ABvCardAlternateDateComponentsLineGenerator`, `ABvCardDataStorage`, `ABvCardDateComponentsLineGenerator`, `ABvCardEmailLineGenerator`, `ABvCardInstantMessagingLineGenerator`, `ABvCardLegacyInstantMessagingLineGenerator`, `ABvCardLine21SerializationStrategy`, `ABvCardLine30SerializationStrategy`, `ABvCardLineSerializationStrategy`, `ABvCardLineSerializationStrategyImpl`, `ABvCardLiteralLine`, `ABvCardPhoneLineGenerator`, `ABvCardSocialProfileLineGenerator`, `ABvCardStreetAddressLineGenerator`, `ABvCardStringStorage`, `ABvCardVersionPlaceholderLine`, `CNVCard30CardBuilder`, `CNVCardADRParser`, `CNVCardActivityAlertEscapingSerializationStrategy`, `CNVCardActivityAlertLineGenerator` *(+43 more)*
  - **Constants (sample):** `_ABvCardLineDelimiter`, `_CNUseVCard21Format`, `_CNVCard21Encoding`, `_CNVCardABImageProperty`, `_CNVCardABLargeImageProperty`, `_CNVCardABPersonFlagsProperty`, `_CNVCardActivityAlertCallKey`, `_CNVCardActivityAlertKey`, `_CNVCardActivityAlertSoundKey`, `_CNVCardActivityAlertTextKey`, `_CNVCardActivityAlertTypeKey`, `_CNVCardActivityAlertVibrationKey`, `_CNVCardAddressCityKey`, `_CNVCardAddressCountryCodeKey`, `_CNVCardAddressCountryKey` *(+85 more)*

## Removed Top-Level 10.9 PrivateFrameworks (6 Frameworks, 12 Stubs)

| Removed Stub | Symbols | Re-exports / Likely Replacement |
| --- | ---: | --- |
| `AOSNotification.framework/Versions/A/AOSNotification` | 86 | Replaced in part by `FindMyDevice.framework` |
| `Altitude.framework/Versions/A/Altitude` | 3219 | Removed / folded into Maps/GeoServices |
| `DeviceToDeviceKit.framework/Versions/A/DeviceToDeviceKit` | 192 | Removed / superseded by Continuity/Sharing |
| `IDSCore.framework/Versions/A/IDSCore` | 135 | Consolidated into `IDSFoundation.framework` / `IDS.framework` |
| `Install.framework/Frameworks/OSInstall.framework/Versions/A/OSInstall` | 423 | — |
| `Librarian.framework/Versions/A/Librarian` | 68 | Replaced by `CloudDocs.framework` (iCloud Drive) |
| `SleepServices.framework/Versions/A/SleepServices` | 3 | Removed |
| `SystemMigration.framework/Frameworks/AutoLoader.framework/Versions/A/AutoLoader` | 117 | — |
| `SystemMigration.framework/Frameworks/SlingShot+10_6.framework/Versions/A/SlingShot+10_6` | 403 | — |
| `WebKit2.framework/NetworkProcess.app/Contents/MacOS/SecItemShim.dylib` | 1 | — |
| `WebKit2.framework/PluginProcess.app/Contents/MacOS/PluginProcessShim.dylib` | 1 | — |
| `WebKit2.framework/WebProcess.app/Contents/MacOS/WebProcessShim.dylib` | 2 | — |

**Mission summary:** Documents all 78 added and 6 removed OS X 10.10 PrivateFrameworks (plus nested subframeworks) with exact symbol counts, splits, and Mavericks implementability tiers so future work targets real dependencies first.
