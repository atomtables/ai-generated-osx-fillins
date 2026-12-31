# Modified OS X 10.9 → 10.10 Common PrivateFrameworks

Generated from [`diff_10.9_to_10.10.json`](diff_10.9_to_10.10.json) covering all **212 modified** common Mach-O stubs (out of 320 common stubs; 108 are unchanged).

## Final Cut Pro Trial 10.2.3 Referenced PrivateFrameworks

| Framework | 10.9 → 10.10 Status | Notes |
| --- | --- | --- |
| `AppleVA.framework` | Unchanged |  |
| `Bom.framework` | Unchanged |  |
| `CoreAUC.framework` | Unchanged |  |
| `CoreAVCHD.framework` | Version-only or metadata change (+0 / -0) | +0 classes, +0 functions |
| `FWAVC.framework` | Unchanged |  |
| `GraphicsAppSupport.framework` | Unchanged |  |
| `IntlPreferences.framework` | Modified (+5 / -0) | +0 classes, +0 functions |
| `Mangrove.framework` | Modified (+2 / -0) | +0 classes, +1 functions |
| `MediaControlSender.framework` | Modified (+25 / -1) | +0 classes, +22 functions |
| `MobileDevice.framework` | Modified (+634 / -31) | +1 classes, +325 functions |
| `NetworkStatistics.framework` | Modified (+20 / -0) | +0 classes, +3 functions |
| `PlugInKit.framework` | **NEW in 10.10 (139 symbols) — FCP Trial load blocker** | See [`PlugInKit.md`](PlugInKit.md) |
| `Symbolication.framework` | Modified (+48 / -119) | +0 classes, +1 functions |
| `XPCService.framework` | Unchanged |  |
| `iLifeMediaBrowser.framework` | Modified (+58 / -11) — **FCP Trial imports missing `_ILPhotosPluginIdentifier`** | +0 classes, +1 functions |
| `vmutils.framework` | Modified (+0 / -80) | +0 classes, +0 functions |

## Detailed Breakdown of Modified FCP-Referenced PrivateFrameworks

### `IntlPreferences.framework/Versions/A/IntlPreferences` (`+5 / -0`, 23 → 28)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 150.1.0`

### `Mangrove.framework/Versions/A/Mangrove` (`+2 / -0`, 17 → 19)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added functions (1):** `_CGXPC_RegisterCallbacksAndBringAirDisplayOnline`
- **Added constants (1):** `_kCGXPCClientPID`

### `MediaControlSender.framework/Versions/A/MediaControlSender` (`+25 / -1`, 211 → 235)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added functions (22):** `_AirPlayCreateModesDictionary`, `_MediaControlClient_Cancel`, `_MediaControlClient_CopyPlaybackInfo`, `_MediaControlClient_CopyProperty`, `_MediaControlClient_Create`, `_MediaControlClient_Delete`, `_MediaControlClient_DoAction`, `_MediaControlClient_DoAuthorize`, `_MediaControlClient_DoInsertPlaylistItem`, `_MediaControlClient_DoPlayLocal`, `_MediaControlClient_DoPlayRemote`, `_MediaControlClient_DoRate`, `_MediaControlClient_DoRemovePlaylistItem`, `_MediaControlClient_DoScrubSet`, `_MediaControlClient_DoStop`, `_MediaControlClient_EnsureConnected`, `_MediaControlClient_EnsureDisconnected`, `_MediaControlClient_Invalidate`, `_MediaControlClient_SetDispatchQueue`, `_MediaControlClient_SetEventHandler`, `_MediaControlClient_SetHost`, `_MediaControlClient_SetProperty`
- **Added constants (3):** `_gVideoPlugin_AddAWDLTrafficRegistration`, `_gVideoPlugin_RemoveAWDLTrafficRegistration`, `_kAVSystemControllerProperty_SelectionInProgress`

### `MobileDevice.framework/Versions/A/MobileDevice` (`+634 / -31`, 1646 → 2249)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added classes (1):** `AMSupportURLConnectionDelegate`
- **Added functions (325):** `_AMAuthInstallApApplyRequestRules`, `_AMAuthInstallApCopyParameters`, `_AMAuthInstallApImg4GetEntryNameForType`, `_AMAuthInstallApplyRequestEntries`, `_AMAuthInstallBasebandMAV10CopyNextComponentName`, `_AMAuthInstallBasebandMAV10FuseIfNecessary`, `_AMAuthInstallBasebandMAV10HandleLocalSigningRequest`, `_AMAuthInstallBasebandMAV10IsSnumValid`, `_AMAuthInstallBasebandMAV10LocalProvisionDevice`, `_AMAuthInstallBasebandMAV10MeasureFirmware`, `_AMAuthInstallBasebandMAV10StitchFirmware`, `_AMAuthInstallBasebandMAV10SupportsLocalSigning`, `_AMAuthInstallBasebandMAV10SupportsServerSigning`, `_AMAuthInstallBasebandSupportsFDR`, `_AMAuthInstallBundleFDRBasebandSupported`, `_AMAuthInstallBundleFDRSupported`, `_AMAuthInstallCryptoCreateDigestForData_SHA256`, `_AMAuthInstallFusingCreateProfileName`, `_AMAuthInstallMonetMeasureAcdb`, `_AMAuthInstallMonetMeasureBBCFG`, `_AMAuthInstallMonetMeasureMba`, `_AMAuthInstallMonetMeasureQdsp6`, `_AMAuthInstallMonetMeasureRpmElf`, `_AMAuthInstallMonetMeasureTz`, `_AMAuthInstallMonetMeasureWdt` *(+300 more)*
- **Added constants (158):** `_gSZDefaultLogLevel`, `_gSZLogPrefix`, `_gSZLogToSyslog`, `_kAMAuthInstallApRequestEntries`, `_kAMAuthInstallBasebandFDRSecurityKeyHash`, `_kAMAuthInstallBbRequestEntries`, `_kAMAuthInstallBuildIdentityApftap`, `_kAMAuthInstallBuildIdentityAprfta`, `_kAMAuthInstallBuildIdentityFDRSupport`, `_kAMAuthInstallBuildIdentityPersonalize`, `_kAMAuthInstallBuildIdentitySEPftsp`, `_kAMAuthInstallBuildIdentitySEPrfts`, `_kAMAuthInstallEntitlementBbProvisioningEnable`, `_kAMAuthInstallEntitlementFDRAllowIncomplete`, `_kAMAuthInstallEntitlementFDRAllowUnsealed`, `_kAMAuthInstallObjectRequestEntries`, `_kAMAuthInstallTagBbAcdbDownloadDigest`, `_kAMAuthInstallTagBbBBCFGDownloadDigest`, `_kAMAuthInstallTagBbFDRSecurityKeyHash`, `_kAMAuthInstallTagBbMbaDownloadDigest`, `_kAMAuthInstallTagBbMbaHashSectionDigest`, `_kAMAuthInstallTagBbQDSP6SWDownloadDigest`, `_kAMAuthInstallTagBbQDSP6SWHashSectionDigest`, `_kAMAuthInstallTagBbRpmHashSectionDigest`, `_kAMAuthInstallTagBbTzDownloadDigest` *(+133 more)*

### `NetworkStatistics.framework/Versions/A/NetworkStatistics` (`+20 / -0`, 84 → 104)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added functions (3):** `_NStatManagerCreateSysinfoSource`, `_NStatManagerSetQueuePriority`, `_NStatSourceSetEventsBlock`
- **Added constants (17):** `_kNStatProviderSysinfo`, `_kNStatSrcKeyRxWiredBytes`, `_kNStatSrcKeySysinfoIPv4AvgRTT`, `_kNStatSrcKeySysinfoIPv6AvgRTT`, `_kNStatSrcKeySysinfoMbuf256Total`, `_kNStatSrcKeySysinfoMbuf2KbTotal`, `_kNStatSrcKeySysinfoMbuf4KbTotal`, `_kNStatSrcKeySysinfoSocketAtLimit`, `_kNStatSrcKeySysinfoSocketBufCount`, `_kNStatSrcKeySysinfoTCPRTOLoss`, `_kNStatSrcKeySysinfoTCPRXLossRate`, `_kNStatSrcKeySysinfoTCPReorderRate`, `_kNStatSrcKeySysinfoTCPTXLossRate`, `_kNStatSrcKeyTCPCCAlgorithm`, `_kNStatSrcKeyTrafficMgtFlags`, `_kNStatSrcKeyTxWiredBytes`, `_kNStatSrcKeyVUUID`

### `Symbolication.framework/Versions/A/Symbolication` (`+48 / -119`, 206 → 135)
- **Versions:** `1.0.0 / 129.0.2` → `1.0.0 / 56045.0.0`
- **Removed classes (48):** `VMUAddressRange`, `VMUArchiveHeader`, `VMUDebugMapExtractor`, `VMUDwarfExtractor`, `VMUDyLibLoadCommand`, `VMUDyLinkerLoadCommand`, `VMUDySymTabLoadCommand`, `VMUDyld`, `VMUFatArch`, `VMUFatHeader`, `VMUFunctionNameDemangler`, `VMUHeader`, `VMULazySymbolOwner`, `VMULinkedList`, `VMULinkedListEntry`, `VMULoadCommand`, `VMUMachO32Header`, `VMUMachO64Header`, `VMUMachOHeader`, `VMUMachTaskContainer`, `VMUMemoryView_Native`, `VMUMemoryView_Native32`, `VMUMemoryView_Native64`, `VMUMemoryView_Swapped`, `VMUMemoryView_Swapped32`
- **Added functions (1):** `_VMURangeIntersectsOrAbutsRange`

### `iLifeMediaBrowser.framework/Versions/A/iLifeMediaBrowser` (`+58 / -11`, 921 → 968)
- **Versions:** `1.0.0 / 637.9.0` → `1.0.0 / 701.0.0`
- **Added functions (1):** `_darkBackgroundIconModeForBundleIdentifier`
- **Added constants (51):** `_ILMediaObjectImageVersionChangedNotification`, `_ILPhotosAlbumIDKey`, `_ILPhotosAlbumNameKey`, `_ILPhotosAlbumTypeIdentifier`, `_ILPhotosAlbumsGroupTypeIdentifier`, `_ILPhotosAllCollectionsGroupTypeIdentifier`, `_ILPhotosAllMomentsGroupTypeIdentifier`, `_ILPhotosAllPhotosAlbumTypeIdentifier`, `_ILPhotosAllYearsGroupTypeIdentifier`, `_ILPhotosBurstGroupTypeIdentifier`, `_ILPhotosCollectionGroupTypeIdentifier`, `_ILPhotosCommentKey`, `_ILPhotosDateAsTimerIntervalKey`, `_ILPhotosFacesAlbumTypeIdentifier`, `_ILPhotosFavoriteKey`, `_ILPhotosFavoritesGroupTypeIdentifier`, `_ILPhotosFolderTypeIdentifier`, `_ILPhotosHiddenKey`, `_ILPhotosImagePathKey`, `_ILPhotosKeyListKey`, `_ILPhotosKeyListStringKey`, `_ILPhotosKeyPhotoKey`, `_ILPhotosKeywordsKey`, `_ILPhotosLastImportGroupTypeIdentifier`, `_ILPhotosLatitudeKey` *(+26 more)*

### `vmutils.framework/Versions/A/vmutils` (`+0 / -80`, 147 → 67)
- **Versions:** `1.0.0 / 108.0.0` → `1.0.0 / 109.0.0`

## All 212 Modified Common PrivateFramework Stubs (Sorted by +Symbols)

| Stub Path | 10.9 Syms | 10.10 Syms | +Syms | -Syms | +Classes | +Funcs | Ver Δ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | :---: |
| `GeoServices.framework/Versions/A/GeoServices` | 1489 | 2276 | +999 | -212 | +203 | +269 | yes |
| `Safari.framework/Versions/A/Safari` | 106 | 826 | +745 | -25 | +0 | +87 | yes |
| `MobileDevice.framework/Versions/A/MobileDevice` | 1646 | 2249 | +634 | -31 | +1 | +325 | no |
| `CalendarUI.framework/Versions/A/CalendarUI` | 184 | 575 | +399 | -8 | +146 | +4 | yes |
| `Slideshows.framework/Versions/A/Slideshows` | 2964 | 3020 | +390 | -334 | +59 | +6 | yes |
| `PerformanceAnalysis.framework/Versions/A/PerformanceAnalysis` | 381 | 684 | +323 | -20 | +50 | +83 | no |
| `CoreMediaStream.framework/Versions/A/CoreMediaStream` | 229 | 540 | +314 | -3 | +38 | +27 | yes |
| `IDSFoundation.framework/Versions/A/IDSFoundation` | 155 | 434 | +283 | -4 | +30 | +28 | no |
| `SystemMigration.framework/Versions/A/SystemMigration` | 1263 | 956 | +249 | -556 | +59 | +10 | yes |
| `SpeechObjects.framework/Versions/A/Frameworks/DictationServices.framework/Versions/A/DictationServices` | 211 | 423 | +233 | -21 | +32 | +5 | no |
| `CalendarPersistence.framework/Versions/A/CalendarPersistence` | 2577 | 2602 | +184 | -159 | +20 | +2 | yes |
| `CalendarAgentLink.framework/Versions/A/CalendarAgentLink` | 112 | 260 | +173 | -25 | +30 | +9 | yes |
| `PackageKit.framework/Versions/A/PackageKit` | 837 | 983 | +147 | -1 | +3 | +117 | yes |
| `AOSUI.framework/Versions/A/AOSUI` | 269 | 409 | +144 | -4 | +11 | +4 | yes |
| `ShareKit.framework/Versions/A/ShareKit` | 207 | 223 | +142 | -126 | +42 | +17 | yes |
| `CoreUtils.framework/Versions/A/CoreUtils` | 531 | 558 | +129 | -102 | +4 | +111 | no |
| `ViewBridge.framework/Versions/A/ViewBridge` | 136 | 247 | +124 | -13 | +34 | +21 | no |
| `Symptoms.framework/Frameworks/SymptomEvaluator.framework/Versions/A/SymptomEvaluator` | 116 | 216 | +122 | -22 | +20 | +10 | no |
| `PhysicsKit.framework/Versions/A/PhysicsKit` | 24 | 145 | +122 | -1 | +14 | +68 | no |
| `Sharing.framework/Versions/A/Sharing` | 242 | 355 | +115 | -2 | +17 | +49 | yes |
| `CoreUI.framework/Versions/A/CoreUI` | 1067 | 1176 | +114 | -5 | +18 | +12 | yes |
| `SocialUI.framework/Versions/A/SocialUI` | 292 | 273 | +112 | -131 | +26 | +1 | yes |
| `AOSKit.framework/Versions/A/AOSKit` | 389 | 481 | +95 | -3 | +0 | +41 | yes |
| `IMCore.framework/Versions/A/IMCore` | 361 | 425 | +94 | -30 | +25 | +8 | no |
| `MailCore.framework/Versions/A/MailCore` | 636 | 676 | +92 | -52 | +22 | +10 | yes |
| `MultitouchSupport.framework/Versions/A/MultitouchSupport` | 413 | 504 | +91 | -0 | +0 | +84 | yes |
| `AOSAccounts.framework/Versions/A/AOSAccounts` | 239 | 310 | +90 | -19 | +4 | +29 | yes |
| `ExchangeWebServices.framework/Versions/A/ExchangeWebServices` | 1564 | 985 | +79 | -658 | +36 | +0 | yes |
| `MMCS.framework/Versions/A/MMCS` | 103 | 174 | +77 | -6 | +0 | +40 | yes |
| `IMFoundation.framework/Versions/A/IMFoundation` | 889 | 950 | +74 | -13 | +12 | +25 | no |
| `CoreDaemon.framework/Versions/B/CoreDaemon` | 172 | 244 | +73 | -1 | +0 | +15 | no |
| `InternetAccounts.framework/Versions/A/InternetAccounts` | 811 | 786 | +69 | -94 | +7 | +4 | no |
| `CoreChineseEngine.framework/Versions/A/CoreChineseEngine` | 417 | 459 | +68 | -26 | +11 | +18 | yes |
| `IDS.framework/Versions/A/IDS` | 52 | 119 | +67 | -0 | +4 | +28 | no |
| `SoftwareUpdate.framework/Versions/A/SoftwareUpdate` | 528 | 463 | +66 | -131 | +10 | +6 | yes |
| `StreamingZip.framework/Versions/A/StreamingZip` | 12 | 72 | +61 | -1 | +0 | +3 | no |
| `IASUtilities.framework/Versions/A/IASUtilities` | 33 | 94 | +61 | -0 | +4 | +27 | yes |
| `MailUI.framework/Versions/A/MailUI` | 119 | 163 | +59 | -15 | +10 | +2 | yes |
| `iLifeMediaBrowser.framework/Versions/A/iLifeMediaBrowser` | 921 | 968 | +58 | -11 | +0 | +1 | yes |
| `Symptoms.framework/Frameworks/ManagedEvent.framework/Versions/A/ManagedEvent` | 6 | 63 | +57 | -0 | +0 | +4 | no |
| `GenerationalStorage.framework/Versions/A/GenerationalStorage` | 133 | 109 | +56 | -80 | +7 | +12 | yes |
| `Symptoms.framework/Frameworks/SymptomPresentationFeed.framework/Versions/A/SymptomPresentationFeed` | 39 | 90 | +54 | -3 | +1 | +2 | no |
| `AVFoundationCF.framework/Versions/A/AVFoundationCF` | 825 | 872 | +49 | -2 | +0 | +36 | no |
| `Symbolication.framework/Versions/A/Symbolication` | 206 | 135 | +48 | -119 | +0 | +1 | yes |
| `Mail.framework/Versions/A/Mail` | 904 | 879 | +48 | -73 | +8 | +4 | yes |
| `CoreWLANKit.framework/Versions/A/CoreWLANKit` | 403 | 442 | +46 | -7 | +3 | +0 | no |
| `Symptoms.framework/Frameworks/SymptomAnalytics.framework/Versions/A/SymptomAnalytics` | 48 | 94 | +46 | -0 | +6 | +0 | no |
| `AssistiveControlSupport.framework/Versions/A/AssistiveControlSupport` | 376 | 418 | +45 | -3 | +2 | +32 | yes |
| `WebInspector.framework/Versions/A/WebInspector` | 120 | 134 | +42 | -28 | +4 | +0 | yes |
| `Heimdal.framework/Versions/A/Heimdal` | 1081 | 1122 | +42 | -1 | +0 | +35 | no |
| `LoginUIKit.framework/Versions/A/LoginUIKit` | 271 | 313 | +42 | -0 | +4 | +7 | no |
| `CloudServices.framework/Versions/A/CloudServices` | 78 | 117 | +39 | -0 | +0 | +4 | no |
| `DataDetectors.framework/Versions/A/DataDetectors` | 88 | 114 | +36 | -10 | +3 | +9 | yes |
| `CoreThemeDefinition.framework/Versions/A/CoreThemeDefinition` | 258 | 292 | +35 | -1 | +13 | +0 | yes |
| `PacketFilter.framework/Versions/A/PacketFilter` | 84 | 119 | +35 | -0 | +0 | +18 | no |
| `CorePDF.framework/Versions/A/CorePDF` | 1110 | 1143 | +34 | -1 | +6 | +1 | no |
| `RTCReporting.framework/Versions/A/RTCReporting` | 48 | 37 | +33 | -44 | +2 | +9 | no |
| `WirelessDiagnosticsSupport.framework/Versions/A/WirelessDiagnosticsSupport` | 108 | 139 | +31 | -0 | +0 | +29 | no |
| `SpeechObjects.framework/Versions/A/SpeechObjects` | 239 | 177 | +30 | -92 | +2 | +4 | no |
| `AccountsDaemon.framework/Versions/A/AccountsDaemon` | 100 | 107 | +30 | -23 | +9 | +2 | no |
| `AirTrafficHost.framework/Versions/A/AirTrafficHost` | 49 | 79 | +30 | -0 | +1 | +12 | no |
| `ProofReader.framework/Versions/A/ProofReader` | 693 | 723 | +30 | -0 | +3 | +0 | yes |
| `CalendarFoundation.framework/Versions/A/CalendarFoundation` | 159 | 130 | +27 | -56 | +6 | +10 | yes |
| `AppContainer.framework/Versions/A/AppContainer` | 74 | 100 | +27 | -1 | +3 | +9 | no |
| `AVConference.framework/Versions/A/AVConference` | 326 | 339 | +26 | -13 | +0 | +0 | no |
| `MediaControlSender.framework/Versions/A/MediaControlSender` | 211 | 235 | +25 | -1 | +0 | +22 | no |
| `PreferencePanesSupport.framework/Versions/A/PreferencePanesSupport` | 165 | 189 | +25 | -1 | +2 | +13 | no |
| `VectorKit.framework/Versions/A/VectorKit` | 278 | 159 | +24 | -143 | +6 | +4 | yes |
| `SocialUI.framework/Versions/A/Frameworks/IMRenderingFoundation.framework/Versions/A/IMRenderingFoundation` | 261 | 226 | +24 | -59 | +1 | +3 | no |
| `IMAP.framework/Versions/A/IMAP` | 298 | 319 | +24 | -3 | +8 | +0 | yes |
| `CommerceKit.framework/Versions/A/CommerceKit` | 1679 | 212 | +23 | -1490 | +10 | +0 | yes |
| `SocialAppsCore.framework/Versions/A/SocialAppsCore` | 80 | 101 | +23 | -2 | +1 | +1 | yes |
| `ProtocolBuffer.framework/Versions/A/ProtocolBuffer` | 89 | 112 | +23 | -0 | +1 | +20 | yes |
| `login.framework/Versions/A/login` | 255 | 278 | +23 | -0 | +0 | +22 | no |
| `ScreenReader.framework/Versions/A/Frameworks/ScreenReaderOutputServer.framework/Versions/A/ScreenReaderOutputServer` | 317 | 337 | +22 | -2 | +1 | +0 | yes |
| `ContactsFoundation.framework/Versions/A/ContactsFoundation` | 28 | 50 | +22 | -0 | +6 | +7 | yes |
| `UniversalAccess.framework/Versions/A/Frameworks/UAEHCommon.framework/Versions/A/Libraries/libUAEHZoom.dylib` | 39 | 50 | +21 | -10 | +2 | +0 | no |
| `AVConference.framework/Frameworks/ViceroyTrace.framework/Versions/A/ViceroyTrace` | 62 | 77 | +21 | -6 | +0 | +21 | no |
| `Calculate.framework/Versions/A/Calculate` | 3 | 24 | +21 | -0 | +2 | +1 | no |
| `NetworkStatistics.framework/Versions/A/NetworkStatistics` | 84 | 104 | +20 | -0 | +0 | +3 | no |
| `oncrpc.framework/Versions/A/oncrpc` | 202 | 222 | +20 | -0 | +0 | +14 | yes |
| `IMDPersistence.framework/Versions/A/IMDPersistence` | 149 | 165 | +19 | -3 | +0 | +19 | no |
| `FTServices.framework/Versions/A/FTServices` | 57 | 76 | +19 | -0 | +9 | +0 | no |
| `Suggestions.framework/Versions/A/Suggestions` | 101 | 120 | +19 | -0 | +3 | +2 | yes |
| `ScreenSharing.framework/Versions/A/ScreenSharing` | 127 | 140 | +18 | -5 | +2 | +8 | no |
| `AVConference.framework/Frameworks/ICE.framework/Versions/A/ICE` | 115 | 127 | +17 | -5 | +0 | +16 | no |
| `Install.framework/Versions/A/Install` | 1148 | 1162 | +17 | -3 | +1 | +1 | yes |
| `CrashReporterSupport.framework/Versions/A/CrashReporterSupport` | 154 | 167 | +16 | -3 | +0 | +8 | yes |
| `SCEP.framework/Versions/A/SCEP` | 116 | 132 | +16 | -0 | +0 | +4 | no |
| `CoreRecents.framework/Versions/A/CoreRecents` | 95 | 72 | +14 | -37 | +4 | +0 | no |
| `ScreenReader.framework/Versions/A/Frameworks/ScreenReaderCore.framework/Versions/A/ScreenReaderCore` | 649 | 656 | +12 | -5 | +1 | +1 | yes |
| `ContactsUI.framework/Versions/A/ContactsUI` | 92 | 101 | +12 | -3 | +5 | +0 | yes |
| `DebugSymbols.framework/Versions/A/DebugSymbols` | 29 | 41 | +12 | -0 | +0 | +11 | yes |
| `HDAInterface.framework/Versions/A/HDAInterface` | 32 | 43 | +11 | -0 | +3 | +0 | no |
| `iCalendar.framework/Versions/A/iCalendar` | 346 | 309 | +10 | -47 | +1 | +3 | yes |
| `LoginUIKit.framework/Versions/A/Frameworks/LoginUICore.framework/Versions/A/LoginUICore` | 115 | 108 | +10 | -17 | +0 | +3 | no |
| `DesktopServicesPriv.framework/Versions/A/DesktopServicesPriv` | 467 | 469 | +10 | -8 | +0 | +10 | yes |
| `CalendarDraw.framework/Versions/A/CalendarDraw` | 125 | 132 | +10 | -3 | +1 | +2 | yes |
| `UniversalAccess.framework/Versions/A/Frameworks/UniversalAccessCore.framework/Versions/A/UniversalAccessCore` | 119 | 128 | +10 | -1 | +0 | +10 | yes |
| `Install.framework/Frameworks/DistributionKit.framework/Versions/A/DistributionKit` | 95 | 105 | +10 | -0 | +3 | +1 | yes |
| `CalendarAgent.framework/Versions/A/CalendarAgent` | 90 | 72 | +9 | -27 | +2 | +2 | yes |
| `CalDAV.framework/Versions/A/CalDAV` | 652 | 651 | +9 | -10 | +1 | +0 | yes |
| `CaptiveNetwork.framework/Versions/A/CaptiveNetwork` | 67 | 75 | +9 | -1 | +0 | +6 | no |
| `DataDetectorsCore.framework/Versions/A/DataDetectorsCore` | 305 | 314 | +9 | -0 | +0 | +8 | yes |
| `ScreenReader.framework/Versions/A/Frameworks/ScreenReaderBrailleDriver.framework/Versions/A/ScreenReaderBrailleDriver` | 229 | 238 | +9 | -0 | +0 | +1 | yes |
| `AppSandbox.framework/Versions/A/AppSandbox` | 37 | 45 | +8 | -0 | +1 | +2 | no |
| `CoreHandwriting.framework/Versions/A/CoreHandwriting` | 7 | 15 | +8 | -0 | +4 | +0 | yes |
| `CoreRecognition.framework/Versions/A/CoreRecognition` | 13 | 21 | +8 | -0 | +2 | +1 | yes |
| `WeatherKit.framework/Versions/A/WeatherKit` | 37 | 45 | +8 | -0 | +1 | +0 | yes |
| `StoreUI.framework/Versions/A/StoreUI` | 461 | 396 | +7 | -72 | +0 | +1 | yes |
| `Shortcut.framework/Versions/A/Shortcut` | 294 | 297 | +7 | -4 | +1 | +0 | no |
| `MonitorPanel.framework/Versions/A/MonitorPanel` | 95 | 99 | +7 | -3 | +0 | +0 | no |
| `CoreSymbolication.framework/Versions/A/CoreSymbolication` | 272 | 278 | +7 | -1 | +0 | +7 | yes |
| `Notes.framework/Versions/A/Notes` | 142 | 125 | +6 | -23 | +0 | +0 | yes |
| `Lookup.framework/Versions/A/Lookup` | 87 | 91 | +6 | -2 | +2 | +0 | no |
| `PrintingPrivate.framework/Versions/A/PrintingPrivate` | 105 | 110 | +6 | -1 | +0 | +6 | yes |
| `ChunkingLibrary.framework/Versions/A/ChunkingLibrary` | 87 | 93 | +6 | -0 | +0 | +6 | yes |
| `ScreenReader.framework/Versions/A/Frameworks/ScreenReaderOutput.framework/Versions/A/ScreenReaderOutput` | 139 | 145 | +6 | -0 | +1 | +0 | yes |
| `VideoProcessing.framework/Versions/A/VideoProcessing` | 150 | 32 | +5 | -123 | +0 | +5 | no |
| `PasswordServer.framework/Versions/A/PasswordServer` | 283 | 222 | +5 | -66 | +0 | +5 | no |
| `NetAuth.framework/Versions/A/NetAuth` | 145 | 135 | +5 | -15 | +0 | +0 | no |
| `ScreenReader.framework/Versions/A/ScreenReader` | 284 | 281 | +5 | -8 | +0 | +0 | yes |
| `CoreDAV.framework/Versions/A/CoreDAV` | 929 | 931 | +5 | -3 | +0 | +0 | no |
| `IconServices.framework/Versions/A/IconServices` | 28 | 31 | +5 | -2 | +2 | +0 | yes |
| `IMDaemonCore.framework/Versions/A/IMDaemonCore` | 83 | 87 | +5 | -1 | +1 | +1 | no |
| `EAP8021X.framework/Versions/A/EAP8021X` | 235 | 240 | +5 | -0 | +0 | +3 | no |
| `IntlPreferences.framework/Versions/A/IntlPreferences` | 23 | 28 | +5 | -0 | +0 | +0 | yes |
| `TCC.framework/Versions/A/TCC` | 35 | 40 | +5 | -0 | +0 | +3 | no |
| `CommerceKit.framework/Versions/A/Frameworks/CommerceCore.framework/Versions/A/CommerceCore` | 101 | 102 | +4 | -3 | +1 | +2 | yes |
| `CoreServicesInternal.framework/Versions/A/CoreServicesInternal` | 59 | 62 | +4 | -1 | +0 | +4 | yes |
| `ConfigurationProfiles.framework/Versions/A/ConfigurationProfiles` | 85 | 89 | +4 | -0 | +1 | +2 | no |
| `UniversalAccess.framework/Versions/A/Libraries/libUAPreferences.dylib` | 113 | 117 | +4 | -0 | +0 | +0 | no |
| `kperf.framework/Versions/A/kperf` | 98 | 84 | +3 | -17 | +0 | +3 | no |
| `SystemAdministration.framework/Versions/A/SystemAdministration` | 142 | 137 | +3 | -8 | +1 | +1 | no |
| `CoreSDB.framework/Versions/A/CoreSDB` | 185 | 184 | +3 | -4 | +0 | +3 | no |
| `Symptoms.framework/Frameworks/SymptomReporter.framework/Versions/A/SymptomReporter` | 38 | 39 | +3 | -2 | +0 | +3 | no |
| `IOAccelerator.framework/Versions/A/IOAccelerator` | 136 | 138 | +3 | -1 | +0 | +3 | no |
| `BookKit.framework/Versions/A/BookKit` | 21 | 24 | +3 | -0 | +0 | +0 | yes |
| `CommonAuth.framework/Versions/A/CommonAuth` | 72 | 75 | +3 | -0 | +0 | +3 | no |
| `IMAVCore.framework/Versions/A/IMAVCore` | 92 | 95 | +3 | -0 | +0 | +0 | no |
| `IMDMessageServices.framework/Versions/A/IMDMessageServices` | 7 | 10 | +3 | -0 | +0 | +0 | no |
| `IMTransferServices.framework/Versions/A/IMTransferServices` | 3 | 6 | +3 | -0 | +1 | +0 | no |
| `SafariServices.framework/Versions/A/SafariServices` | 5 | 8 | +3 | -0 | +0 | +3 | yes |
| `GPUSupport.framework/Versions/A/Libraries/libGPUSupportMercury.dylib` | 148 | 149 | +2 | -1 | +0 | +2 | no |
| `AppleProfileFamily.framework/Versions/A/AppleProfileFamily` | 124 | 126 | +2 | -0 | +0 | +2 | no |
| `CharacterPicker.framework/Versions/A/CharacterPicker` | 21 | 23 | +2 | -0 | +1 | +0 | no |
| `DirectoryServer.framework/Frameworks/CFDirectoryServer.framework/Versions/A/CFDirectoryServer` | 107 | 109 | +2 | -0 | +0 | +1 | no |
| `DirectoryServer.framework/Versions/A/DirectoryServer` | 16 | 18 | +2 | -0 | +0 | +2 | no |
| `DisplayServices.framework/Versions/A/DisplayServices` | 198 | 200 | +2 | -0 | +0 | +1 | no |
| `HeimODAdmin.framework/Versions/A/HeimODAdmin` | 32 | 34 | +2 | -0 | +0 | +2 | no |
| `Mangrove.framework/Versions/A/Mangrove` | 17 | 19 | +2 | -0 | +0 | +1 | no |
| `MessageProtection.framework/Versions/A/MessageProtection` | 15 | 17 | +2 | -0 | +0 | +2 | yes |
| `NetworkMenusCommon.framework/NetworkMenusCommon` | 85 | 87 | +2 | -0 | +0 | +0 | no |
| `PackageKit.framework/Frameworks/PackageUIKit.framework/Versions/A/PackageUIKit` | 106 | 108 | +2 | -0 | +0 | +0 | yes |
| `PassKit.framework/Versions/A/PassKit` | 181 | 183 | +2 | -0 | +0 | +0 | yes |
| `XMPPCore.framework/Versions/A/XMPPCore` | 538 | 540 | +2 | -0 | +0 | +0 | no |
| `MessagesKit.framework/Versions/A/MessagesKit` | 139 | 127 | +1 | -13 | +0 | +0 | no |
| `AppleSystemInfo.framework/Versions/A/AppleSystemInfo` | 23 | 22 | +1 | -2 | +0 | +1 | no |
| `Backup.framework/Versions/A/Backup` | 115 | 115 | +1 | -1 | +0 | +1 | yes |
| `Admin.framework/Versions/A/Admin` | 93 | 94 | +1 | -0 | +0 | +1 | no |
| `Apple80211.framework/Versions/A/Apple80211` | 40 | 41 | +1 | -0 | +0 | +1 | no |
| `AppleGVA.framework/Versions/A/AppleGVA` | 24 | 25 | +1 | -0 | +0 | +1 | no |
| `DiskImages.framework/Versions/A/DiskImages` | 325 | 326 | +1 | -0 | +0 | +1 | yes |
| `FaceCore.framework/Versions/A/FaceCore` | 52 | 53 | +1 | -0 | +0 | +0 | yes |
| `GPUSupport.framework/Versions/A/Libraries/libGPUSupport.dylib` | 147 | 148 | +1 | -0 | +0 | +1 | no |
| `SMBClient.framework/Versions/A/SMBClient` | 46 | 47 | +1 | -0 | +0 | +1 | no |
| `ServerInformation.framework/Versions/A/ServerInformation` | 13 | 14 | +1 | -0 | +0 | +1 | no |
| `SpotlightIndex.framework/Versions/A/SpotlightIndex` | 147 | 148 | +1 | -0 | +0 | +1 | yes |
| `WiFiCloudSyncEngine.framework/Versions/A/WiFiCloudSyncEngine` | 25 | 26 | +1 | -0 | +0 | +1 | no |
| `WebKit2.framework/Versions/A/WebKit2` | 1151 | 0 | +0 | -1151 | +0 | +0 | yes |
| `vmutils.framework/Versions/A/vmutils` | 147 | 67 | +0 | -80 | +0 | +0 | yes |
| `EasyConfig.framework/Versions/A/EasyConfig` | 60 | 21 | +0 | -39 | +0 | +0 | no |
| `KerberosHelper.framework/Versions/A/KerberosHelper` | 92 | 77 | +0 | -15 | +0 | +0 | no |
| `AppleFSCompression.framework/Versions/A/AppleFSCompression` | 48 | 37 | +0 | -11 | +0 | +0 | yes |
| `MailService.framework/Versions/A/MailService` | 47 | 38 | +0 | -9 | +0 | +0 | yes |
| `MessagesHelperKit.framework/Versions/A/MessagesHelperKit` | 25 | 23 | +0 | -2 | +0 | +0 | no |
| `ConfigProfileHelper.framework/Versions/A/ConfigProfileHelper` | 9 | 8 | +0 | -1 | +0 | +0 | no |
| `ContactsAutocomplete.framework/Versions/A/ContactsAutocomplete` | 93 | 92 | +0 | -1 | +0 | +0 | yes |
| `CoreProfile.framework/Versions/A/CoreProfile` | 621 | 620 | +0 | -1 | +0 | +0 | yes |
| `SyncedDefaults.framework/Versions/A/SyncedDefaults` | 5 | 4 | +0 | -1 | +0 | +0 | no |
| `AccessibilityBundles.framework/Versions/A/AccessibilityBundles` | 48 | 48 | +0 | -0 | +0 | +0 | yes |
| `AppleLDAP.framework/Versions/A/AppleLDAP` | 55 | 55 | +0 | -0 | +0 | +0 | yes |
| `Assistant.framework/Versions/A/Assistant` | 38 | 38 | +0 | -0 | +0 | +0 | yes |
| `AssistiveControlSupport.framework/Frameworks/AccessibilityClient.framework/Versions/A/AccessibilityClient` | 126 | 126 | +0 | -0 | +0 | +0 | yes |
| `BezelServices.framework/Versions/A/BezelServices` | 83 | 83 | +0 | -0 | +0 | +0 | yes |
| `BrowserKit.framework/Versions/A/BrowserKit` | 326 | 326 | +0 | -0 | +0 | +0 | yes |
| `ContactsData.framework/Versions/A/ContactsData` | 14 | 14 | +0 | -0 | +0 | +0 | yes |
| `CoreADI.framework/Versions/A/CoreADI` | 2 | 2 | +0 | -0 | +0 | +0 | yes |
| `CoreAVCHD.framework/Versions/A/CoreAVCHD` | 73 | 73 | +0 | -0 | +0 | +0 | yes |
| `CoreFP.framework/Versions/A/CoreFP` | 6 | 6 | +0 | -0 | +0 | +0 | yes |
| `CoreKE.framework/Versions/A/CoreKE` | 2 | 2 | +0 | -0 | +0 | +0 | yes |
| `CoreLSKD.framework/Versions/A/CoreLSKD` | 2 | 2 | +0 | -0 | +0 | +0 | yes |
| `CoreLSKDMSE.framework/Versions/A/CoreLSKDMSE` | 2 | 2 | +0 | -0 | +0 | +0 | yes |
| `DCERPC.framework/Versions/A/DCERPC` | 440 | 440 | +0 | -0 | +0 | +0 | yes |
| `EmailAddressing.framework/Versions/A/EmailAddressing` | 13 | 13 | +0 | -0 | +0 | +0 | yes |
| `FileSync.framework/Versions/A/FileSync` | 106 | 106 | +0 | -0 | +0 | +0 | yes |
| `FinderKit.framework/Versions/A/FinderKit` | 18 | 18 | +0 | -0 | +0 | +0 | yes |
| `MediaKit.framework/Versions/A/MediaKit` | 127 | 127 | +0 | -0 | +0 | +0 | yes |
| `NetworkDiagnosticsUI.framework/Versions/A/NetworkDiagnosticsUI` | 186 | 186 | +0 | -0 | +0 | +0 | yes |
| `OfficeImport.framework/Versions/A/OfficeImport` | 16 | 16 | +0 | -0 | +0 | +0 | yes |
| `PSNormalizer.framework/Versions/A/PSNormalizer` | 2 | 2 | +0 | -0 | +0 | +0 | yes |
| `ProKit.framework/Versions/A/ProKit` | 579 | 579 | +0 | -0 | +0 | +0 | yes |
| `Restore.framework/Versions/A/Restore` | 16 | 16 | +0 | -0 | +0 | +0 | yes |
| `SecurityTokend.framework/Versions/A/SecurityTokend` | 1 | 1 | +0 | -0 | +0 | +0 | yes |
| `StoreJavaScript.framework/Versions/A/StoreJavaScript` | 0 | 0 | +0 | -0 | +0 | +0 | yes |
| `StoreXPCServices.framework/Versions/A/StoreXPCServices` | 2 | 2 | +0 | -0 | +0 | +0 | yes |
| `Ubiquity.framework/Versions/A/Ubiquity` | 154 | 154 | +0 | -0 | +0 | +0 | yes |
| `Uninstall.framework/Versions/A/Uninstall` | 59 | 59 | +0 | -0 | +0 | +0 | yes |
| `UniversalAccess.framework/Versions/A/Frameworks/UAEHCommon.framework/Versions/A/UAEHCommon` | 29 | 29 | +0 | -0 | +0 | +0 | yes |
| `UniversalAccess.framework/Versions/A/UniversalAccess` | 33 | 33 | +0 | -0 | +0 | +0 | yes |
| `WebInspectorUI.framework/Versions/A/WebInspectorUI` | 0 | 0 | +0 | -0 | +0 | +0 | yes |
| `nt.framework/Versions/A/nt` | 7 | 7 | +0 | -0 | +0 | +0 | yes |

## Top 20 High-Delta Common PrivateFrameworks (Added Classes & Functions)

### `GeoServices.framework/Versions/A/GeoServices` (+999 / -212)
- **Versions:** `1.0.0 / 702.15.12` → `1.0.0 / 1077.0.18`
- **Added ObjC classes (203):** `GEOABExperimentAssignment`, `GEOABExperimentRequest`, `GEOABExperimentResponse`, `GEOActionComponentMapEntry`, `GEOAnnouncement`, `GEOAutomobileOptions`, `GEOAvailableAnnouncements`, `GEOCacheInvalidationData`, `GEOCacheManager`, `GEOCarInfo`, `GEOCelestialEphemeris`, `GEOCompanionDriveStep`, `GEOCompanionFerryStep`, `GEOCompanionRouteDetails`, `GEOCompanionRouteStatus`, `GEOCompanionStep`, `GEOCompanionWalkStep`, `GEOComponentAction`, `GEOComposedBicycleRouteStep`, `GEOComposedDrivingRouteStep` *(+183 more)*
- **Added C functions (269):** `_GEOABExperimentAssignmentReadFrom`, `_GEOABExperimentRequestReadFrom`, `_GEOABExperimentResponseReadFrom`, `_GEOActionComponentMapEntryReadFrom`, `_GEOAnnouncementReadFrom`, `_GEOAutomobileOptionsReadFrom`, `_GEOAvailableAnnouncementsReadFrom`, `_GEOCarInfoReadFrom`, `_GEOClosestCoordinateOnLineSegmentFromCoordinate`, `_GEOCompanionDriveStepReadFrom`, `_GEOCompanionFerryStepReadFrom`, `_GEOCompanionRouteDetailsReadFrom`, `_GEOCompanionRouteStatusReadFrom`, `_GEOCompanionStepReadFrom`, `_GEOCompanionWalkStepReadFrom` *(+254 more)*

### `Safari.framework/Versions/A/Safari` (+745 / -25)
- **Versions:** `528.0.0 / 537.78.2` → `528.0.0 / 600.5.15`
- **Added C functions (87):** `_Fc3vhtJDvr`, `_IPaI1oem5iL`, `_Mib5yocT`, `__Z25safariDateOfLastActiveUsev`, `__Z31BrowserDataImportingServiceMainv`, `_cp2g1b9ro`, `_fp_dh_005a19204735b270dd6d11527e7492a4`, `_fp_dh_01fe574cae31c539d4b1285b56f8bfd5`, `_fp_dh_02899719ce8c49c77cb06d56e843512f`, `_fp_dh_052b19bf80497015b9edfaef5db20ee4`, `_fp_dh_0beadc59d1390865287e2355ed48c396`, `_fp_dh_155e266a7059c7d99324bc1338a3686a`, `_fp_dh_164b598b7858ea303917f51d20ff7e28`, `_fp_dh_18d12fba3a4130dd7ef02b0c54219478`, `_fp_dh_1ce65fbadd49258a4f3cb59a50d7b0ab` *(+72 more)*

### `MobileDevice.framework/Versions/A/MobileDevice` (+634 / -31)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (1):** `AMSupportURLConnectionDelegate`
- **Added C functions (325):** `_AMAuthInstallApApplyRequestRules`, `_AMAuthInstallApCopyParameters`, `_AMAuthInstallApImg4GetEntryNameForType`, `_AMAuthInstallApplyRequestEntries`, `_AMAuthInstallBasebandMAV10CopyNextComponentName`, `_AMAuthInstallBasebandMAV10FuseIfNecessary`, `_AMAuthInstallBasebandMAV10HandleLocalSigningRequest`, `_AMAuthInstallBasebandMAV10IsSnumValid`, `_AMAuthInstallBasebandMAV10LocalProvisionDevice`, `_AMAuthInstallBasebandMAV10MeasureFirmware`, `_AMAuthInstallBasebandMAV10StitchFirmware`, `_AMAuthInstallBasebandMAV10SupportsLocalSigning`, `_AMAuthInstallBasebandMAV10SupportsServerSigning`, `_AMAuthInstallBasebandSupportsFDR`, `_AMAuthInstallBundleFDRBasebandSupported` *(+310 more)*

### `CalendarUI.framework/Versions/A/CalendarUI` (+399 / -8)
- **Versions:** `1.0.0 / 120.0.0` → `1.0.0 / 306.9.0`
- **Added ObjC classes (146):** `CALSoundFile`, `CALSoundFileManager`, `CachedMenuElement`, `CalUIAlarmUtilities`, `CalUIBoxOccurrenceContentView`, `CalUIBoxOccurrenceTextField`, `CalUIBoxOccurrenceTravelTimeView`, `CalUIColorPicker`, `CalUIColorPickerButton`, `CalUIColorPickerButtonCell`, `CalUICustomRecurrenceWindowController`, `CalUIDayViewGadget`, `CalUIDayViewGadgetController`, `CalUIDayViewGadgetOccurrence`, `CalUIEventSuggestion`, `CalUIEventSuggestionsManager`, `CalUIFace`, `CalUIFaceCache`, `CalUIFontSmoothedTextField`, `CalUIIntegerFormatter` *(+126 more)*
- **Added C functions (4):** `_CalOffsetToCenterNumberWithFont`, `_CalRoundToScreenScale`, `_CalUIIsRunningInWidgetApplication`, `_directoryPathForCALSoundType`

### `Slideshows.framework/Versions/A/Slideshows` (+390 / -334)
- **Versions:** `1.0.0 / 1198.5.0` → `4.2.0 / 4.2.0`
- **Added ObjC classes (59):** `DDXMLDocument`, `DDXMLElement`, `DDXMLNode`, `MEAVComposition`, `MEAudioExporter`, `MEAudioSupport`, `MEExporter`, `MEExporterManager`, `MEImageExporter`, `MEJSONExporter`, `MELoader`, `MEPlugin`, `MEPluginHTML5`, `MEPluginPDF`, `MEPluginVideoAVFoundation`, `MEPluginVideoImageSequence`, `MERenderer`, `METimeVol`, `MRAssetPlayerOptions`, `MRAudioDucker` *(+39 more)*
- **Added C functions (6):** `_MRFitHeightToAspectRatio`, `_PerformAsynchronouslyOnRenderQueueIfNotOnRenderQueue`, `_PerformSynchronouslyOnRenderQueue`, `_RectToFitInRect`, `__GetImage`, `_strToChar`

### `PerformanceAnalysis.framework/Versions/A/PerformanceAnalysis` (+323 / -20)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (50):** `PAAggregatedDispatchQueue`, `PAAggregatedExecutable`, `PAAggregatedInstruction`, `PAAggregatedKernelInstruction`, `PAAggregatedMainThread`, `PAAggregatedProcessInstance`, `PAAggregatedStackshotTask`, `PAAggregatedThreadAndDispatchQueue`, `PABinaryLocator`, `PACSRefWrapper`, `PACSSymbolOwnerWrapper`, `PAContiguousThreadArray`, `PACountedFrame`, `PACountedSampleFrame`, `PACountedSampleTreeFrame`, `PAException`, `PAExecutableAggregator`, `PAFanSpeed`, `PAGenealogyBreadcrumb`, `PAGenealogyTimestampedMessage` *(+30 more)*
- **Added C functions (83):** `_CSSymbolOwnerGetRangeOfText_SP`, `_CopyMountStatusData`, `_CountedStateForSampleThread`, `_CreateDsymSymbolOwnerForUUID`, `_CreateSymbolOwnerForUUIDAtPath`, `_FreeMountStatusData`, `_MachToNano`, `_PACFBundleCopyStringForKey`, `_PAIsAppResponsive`, `_PAMachTimeForMachAbsTime`, `_PAMachTimeForNSNumberOfMachAbsTime`, `_PAMachTimeGetCurrent`, `_PAMarkOperationEndAndTruncateByDurationInSec`, `_PAMarkOperationEndAndTruncateByDurationInSecAndGetIntervalStats`, `_PAMessageUserAgent` *(+68 more)*

### `CoreMediaStream.framework/Versions/A/CoreMediaStream` (+314 / -3)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 496.0.0`
- **Added ObjC classes (38):** `MMCSEngine`, `MMCSRequestorContext`, `MSASAlbum`, `MSASAlbumChange`, `MSASAssetCollection`, `MSASAssetCollectionChange`, `MSASAssetDownloader`, `MSASAssetInfoToReauthForDownload`, `MSASAssetTransferer`, `MSASAssetUploader`, `MSASComment`, `MSASCommentChange`, `MSASCommentCheckOperation`, `MSASDaemonModel`, `MSASEnqueuedCommand`, `MSASGroupedQueue`, `MSASInvitation`, `MSASModelBase`, `MSASModelEnumerator`, `MSASPConnectionGate` *(+18 more)*
- **Added C functions (27):** `_MSASInitialize`, `_MSASPlatform`, `_MSASPlatformIsDebugLoggingEnabled`, `_MSLogSqliteError`, `_MSMMCSHashForFileAtPath`, `_MSObjectsAreEquivalent`, `_MSPathAlbumSharingAssetsDirForPersonID`, `_MSPathAlbumSharingDaemonPersistentStore`, `_MSPathAlbumSharingDir`, `_MSPathAlbumSharingDirForPersonID`, `_MSPathAlbumSharingModelForPersonID`, `_MSPathAlbumSharingPersistentStoreForPersonID`, `_MSPathAlbumSharingPublishMMCSLibraryForPersonID`, `_MSPathAlbumSharingSubscribeMMCSLibraryForPersonID`, `_MSPathPerfDB` *(+12 more)*

### `IDSFoundation.framework/Versions/A/IDSFoundation` (+283 / -4)
- **Versions:** `1.0.0 / 800.0.0` → `1.0.0 / 800.0.0`
- **Added ObjC classes (30):** `IDSBaseSocketPairConnection`, `IDSMessageContext`, `IDSProtobuf`, `IDSRemoteURLConnection`, `IDSSendParameters`, `IDSSockAddrWrapper`, `IDSSocketPairAckMessage`, `IDSSocketPairAppAckMessage`, `IDSSocketPairConnection`, `IDSSocketPairDataMessage`, `IDSSocketPairDictionaryMessage`, `IDSSocketPairEncryptedMessage`, `IDSSocketPairFragmentedMessage`, `IDSSocketPairHandshake`, `IDSSocketPairKeepAliveMessage`, `IDSSocketPairMessage`, `IDSSocketPairProtobufMessage`, `IDSSocketPairSMSDeliveryReceipt`, `IDSSocketPairSMSDownloadOutgoing`, `IDSSocketPairSMSFailure` *(+10 more)*
- **Added C functions (28):** `_IDSHC_Compress`, `_IDSHC_CreateContext`, `_IDSHC_DecompressSimple`, `_IDSHC_RemoveContext`, `_IDSIsAlternate`, `_IDSIsCentralAgent`, `_IDSIsMultiplex1RegistrationServiceType`, `_IDSIsScreenSharingRegistrationServiceType`, `_IDSIsValidAccountType`, `_IDSPrintedCapabilities`, `_IDSTransportThreadAddBlock`, `_IDSTransportThreadAddSocket`, `_IDSTransportThreadAddSyncBlock`, `_IDSTransportThreadInit`, `_IDSTransportThreadRemoveSocket` *(+13 more)*

### `SystemMigration.framework/Versions/A/SystemMigration` (+249 / -556)
- **Versions:** `1.0.0 / 685.0.0` → `1.0.0 / 874.0.0`
- **Added ObjC classes (59):** `ALConnection`, `ALSSLProvider`, `ALSession`, `ALStream`, `ALStreamMuxer`, `SMCustomizeTreeNode_Client`, `SMCustomizeTree_Client`, `SMCustomize_Client`, `SMEngineStateTransformer`, `SMFDEManagementViewController`, `SMFDETableDelegate`, `SMGroup_Client`, `SMGroup_Daemon`, `SMMigrateGuestAccountStep`, `SMMigrateUserAccountsStep`, `SMMigrateUserDataStep`, `SMMigrationEngineStep`, `SMMigrationFrom_Client`, `SMMigrationProgressViewController`, `SMPaths` *(+39 more)*
- **Added C functions (10):** `_ALDescriptionForInterface`, `_ALLog`, `_ALLogType`, `_ALSSLRead`, `_ALSSLWrite`, `_BSDNameIsThunderboltInterface`, `_UBItemIsFaultAtPath`, `_log_migration_spotlight_delay`, `_setCipherRestrictions`, `_setEnabledCiphers`

### `SpeechObjects.framework/Versions/A/Frameworks/DictationServices.framework/Versions/A/DictationServices` (+233 / -21)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (32):** `SOAddRemoveActionBar`, `SOAddRemoveActionBarCell`, `SOApplicationUtilities`, `SOClassicDictationBackgroundView`, `SOClassicDictationPlainBackgroundView`, `SOClassicDictationWindow`, `SOClassicDictationWindowController`, `SOCommandCustomizationViewController`, `SOCommandPreferencesViewController`, `SOCommandWithParameterValuesTableCellView`, `SOCommandsWindow`, `SOCommandsWindowCollapsingCell`, `SOCommandsWindowController`, `SODictationCommandGroup`, `SODictationCommandItem`, `SODictationCommandItemCell`, `SODictationCommandManager`, `SOExternalClientDownloadAlertController`, `SORecognitionFeedbackManager`, `SORecognitionTextBalloonBackgroundView` *(+12 more)*
- **Added C functions (5):** `_SODictationCommandPropertiesRegistered`, `_SODictationGetOpenCommandProperties`, `_SODictationGetURLForOpenFileCommandProperties`, `_SODictationSetOpenCommandProperties`, `_SODictationSynchronizeOpenFileCommandProperties`

### `CalendarPersistence.framework/Versions/A/CalendarPersistence` (+184 / -159)
- **Versions:** `1.0.0 / 138.4.0` → `1.0.0 / 321.7.0`
- **Added ObjC classes (20):** `CALTimeRangeSubstractionResult`, `CalDAVAccountInfoProvider`, `CalDAVCalendarSource`, `CalDAVResource`, `CalDAVSession`, `CalFreeBusyCacheManager`, `CalMDQuery`, `CalSessionStateCache`, `CaliCalendarAnonymizer`, `CaliMIPCancelOperation`, `CaliMIPOperation`, `CaliMIPPersistDetailsOperation`, `CaliMIPReplyOperation`, `CaliMIPRequestOperation`, `CaliMIPSession`, `EKProtocolCalendar_Shared`, `EKProtocolEventOccurrence_Shared`, `EKProtocolObject_Shared`, `EKProtocolParticipant_Shared`, `RBNode`
- **Added C functions (2):** `_generateFilenameForUID`, `_stringForRefreshType`

### `CalendarAgentLink.framework/Versions/A/CalendarAgentLink` (+173 / -25)
- **Versions:** `1.0.0 / 138.2.0` → `1.0.0 / 259.0.0`
- **Added ObjC classes (30):** `CalAgentLightweightClient`, `CalLink`, `CalStoreRemoteCALDailyRecurrence`, `CalStoreRemoteCALMonthlyRecurrence`, `CalStoreRemoteCALWeekDayNumber`, `CalStoreRemoteCALWeeklyRecurrence`, `CalStoreRemoteCALYearlyRecurrence`, `CalStoreRemoteCoreRecurrenceRule`, `CalStoreRemoteManagedAccount`, `CalStoreRemoteManagedAlarm`, `CalStoreRemoteManagedAttachment`, `CalStoreRemoteManagedAttendee`, `CalStoreRemoteManagedCalDAVAccount`, `CalStoreRemoteManagedCalDAVCalendar`, `CalStoreRemoteManagedCalDAVPrincipal`, `CalStoreRemoteManagedCalendar`, `CalStoreRemoteManagedCalendarItem`, `CalStoreRemoteManagedEvent`, `CalStoreRemoteManagedExchangeAccount`, `CalStoreRemoteManagedExchangePrincipal` *(+10 more)*
- **Added C functions (9):** `_BoolToString`, `_CalStoreLogActual`, `_IntegerToString`, `_PointerToString`, `_getStringUUID`, `_protocolForMachServiceName`, `_setupXPCWhitelistForCalendarAgentInterface`, `_setupXPCWhitelistForCalendarStoreInterface`, `_setupXPCWhitelistForInterface`

### `PackageKit.framework/Versions/A/PackageKit` (+147 / -1)
- **Versions:** `1.0.0 / 332.0.0` → `1.0.0 / 438.0.0`
- **Added ObjC classes (3):** `PKAddRestrictedRootFlagInstallOperation`, `PKStreamingProduct`, `PKStreamingXARArchive`
- **Added C functions (117):** `_LZ4_compress`, `_LZ4_compressBound`, `_LZ4_compressHC`, `_LZ4_compressHC2`, `_LZ4_compressHC2_continue`, `_LZ4_compressHC2_limitedOutput`, `_LZ4_compressHC2_limitedOutput_continue`, `_LZ4_compressHC2_limitedOutput_withStateHC`, `_LZ4_compressHC2_withStateHC`, `_LZ4_compressHC_continue`, `_LZ4_compressHC_limitedOutput`, `_LZ4_compressHC_limitedOutput_continue`, `_LZ4_compressHC_limitedOutput_withStateHC`, `_LZ4_compressHC_withStateHC`, `_LZ4_compress_continue` *(+102 more)*

### `AOSUI.framework/Versions/A/AOSUI` (+144 / -4)
- **Versions:** `1.0.0 / 273.0.0` → `1.0.0 / 360.91.0`
- **Added ObjC classes (11):** `MMAppDisplayUtilities`, `MMDeviceInfo`, `MMICAWebKitViewController`, `MMInfoCapacityBarCategory`, `MMInfoCapacityBarView`, `MMInfoCapacityPopoverViewController`, `MMKeychainOptionsController`, `MMKeychainService`, `MMPasswordChangeWebKitViewController`, `MMUpsellWebKitViewController`, `MMWebViewButtonBar`
- **Added C functions (4):** `__boldAttributedString`, `__centeredParagraphStyle`, `__smallAttributedString`, `__warningIconString`

### `ShareKit.framework/Versions/A/ShareKit` (+142 / -126)
- **Versions:** `1.0.0 / 185.2.0` → `1.0.0 / 329.0.0`
- **Added ObjC classes (42):** `NSSharingAccountConfigurationViewController`, `NSSharingAccountDelegate`, `NSSharingAddressBookNameExtractor`, `NSSharingAudience`, `NSSharingComposeViewController`, `NSSharingContainerViewController`, `NSSharingExtensionContext`, `NSSharingItem`, `NSSharingMachPortWrapper`, `NSSharingNoUIExtensionProvider`, `NSSharingPlugInComposeViewService`, `NSSharingPlugInHelper`, `NSSharingServiceDescription`, `NSSharingUIExtensionContext`, `SHKAutoLayoutConstraintPair`, `SHKBlockQueue`, `SHKBlockUUIDTuple`, `SHKBlurWindow`, `SHKBorderlessEffectWindow`, `SHKButtonContainerView` *(+22 more)*
- **Added C functions (17):** `_SHKExtractInformationFromText`, `_SHK_anyAncestorWindowIsFullscreen`, `_SHK_computeThumbnail`, `_SHK_convertSharingItemsToExtensionItem`, `_SHK_defaultMailApplicationBundle`, `_SHK_defaultMailApplicationBundleIdentifier`, `_SHK_defaultMailApplicationIsMailApp`, `_SHK_defaultMailApplicationSupportsSpecialAppleEvent`, `_SHK_defaultMailApplicationSupportsWebPageMailing`, `_SHK_defaultMailApplicationURL`, `_SHK_extractParametersFromAttributes`, `_SHK_internetRegionIsChina`, `_SHK_locationInClientWindow`, `_SHK_matchingDictionaryForSHKSharingItems`, `_SHK_messagesAppIcon` *(+2 more)*

### `CoreUtils.framework/Versions/A/CoreUtils` (+129 / -102)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (4):** `BTLEBrowser`, `BTLEClient`, `BTLEServer`, `WiFiScanner`
- **Added C functions (111):** `_AWDLTrafficRegister`, `_AsyncConnection_Connect`, `_AsyncConnection_Release`, `_AsyncOperationQueueComplete`, `_AsyncOperationQueueCreate`, `_AsyncOperationQueueSchedule_b`, `_AsyncOperationQueueSetDispatchQueue`, `_BonjourAdvertiserCreate`, `_BonjourAdvertiserSetDispatchQueue`, `_BonjourAdvertiserSetGUIDInfo`, `_BonjourAdvertiserSetLogging`, `_BonjourAdvertiserSetPort`, `_BonjourAdvertiserSetServiceType`, `_BonjourAdvertiserSetTXTRecord`, `_BonjourAdvertiserStart` *(+96 more)*

### `ViewBridge.framework/Versions/A/ViewBridge` (+124 / -13)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (34):** `NSCFRunLoopObserver`, `NSLayerCentricRemoteView`, `NSLayerCentricRemoteViewForChildWindow`, `NSRemoteViewBase`, `NSRendezvousAppModalSessionController`, `NSRendezvousChildPanelController`, `NSRendezvousChildWindowController`, `NSRendezvousChildWindowDelegate`, `NSRendezvousCorrectionPanelController`, `NSRendezvousPopoverController`, `NSRendezvousSheetController`, `NSSelfDestructingRemoteViewDelegate`, `NSServiceViewControllerUnifyingProxy`, `NSSuspensionRemoteViewDelegate`, `NSSuspensionWindow`, `NSVBNamedFault`, `NSVB_ProxyObject`, `NSVB_QueueingProxy`, `NSVB_TargetedProxy`, `NSVB_View` *(+14 more)*
- **Added C functions (21):** `_associateMouseAndMouseCursorPosition`, `_autolayoutHasBeenUsedInWindow`, `_caTransactionSeed`, `_classFromWindowBase`, `_deferNSXPCInvocationOntoMainThread`, `_describeException`, `_describeMachSendRight`, `_forEachProperty`, `_forceServiceToTrustRemoteKeyboardEvents`, `_getAnimationFenceContext`, `_isCurrentApp`, `_mediaTime`, `_registerLoggerToASL`, `_runAnimationGroup`, `_setWindowContentView` *(+6 more)*

### `Symptoms.framework/Frameworks/SymptomEvaluator.framework/Versions/A/SymptomEvaluator` (+122 / -22)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (20):** `AnalyticsEngineCore`, `AppTracker`, `BackgroundNetworkingTriggerHandler`, `ConfigurationHandler`, `CountDown`, `DailyMaintenanceActivity`, `DateRounder`, `FlowAnalyticsEngine`, `ImpoExpoService`, `IntervalTrackedFlowCounts`, `KernelEventMonitor`, `NetworkAnalyticsEngine`, `NetworkEpoch`, `Score`, `SimpleRuleEvaluator`, `StopWatch`, `SymptomToAnalyticsHandler`, `TrackedFlow`, `TrackedFlowCounts`, `WiFiTriggerHandler`
- **Added C functions (10):** `_combinedStats`, `_config_callback`, `_if_indextoname_cache`, `_if_nametobitmask_cache`, `_if_setup_nwi_notification`, `_internal_symptom_create`, `_internal_symptom_set_additional_qualifier`, `_primary_key_has_bssid`, `_resync_tether_state`, `_symptom_evaluator_shutdown`

### `PhysicsKit.framework/Versions/A/PhysicsKit` (+122 / -1)
- **Versions:** `1.0.0 / 1.0.0` → `1.0.0 / 1.0.0`
- **Added ObjC classes (14):** `PKPhysicsField`, `PKPhysicsFieldCustomBlock`, `PKPhysicsFieldDrag`, `PKPhysicsFieldElectric`, `PKPhysicsFieldLinearGravity`, `PKPhysicsFieldMagnetic`, `PKPhysicsFieldNoise`, `PKPhysicsFieldRadialGravity`, `PKPhysicsFieldSpring`, `PKPhysicsFieldTurbulence`, `PKPhysicsFieldVelocity`, `PKPhysicsFieldVortex`, `PKPhysicsGrid`, `PKRegion`
- **Added C functions (68):** `_PKArrayFromB2ChainShape`, `_PKArrayFromB2PolygonShape`, `_PKArrayFromPKPath`, `_PKPathCreateFromCGPath`, `_PKPathCreateFromCGPathWithOptions`, `_PKPathCreateFromSimplifiedCGPath`, `__ZN10PKCLineSeg11clipAgainstERKS_`, `__ZN10PKCLineSeg13mergeColinearERKS_`, `__ZN10PKCLineSeg19updateRelativeThetaEdd`, `__ZN10PKCLineSeg5splitERS_RPS_S2_`, `__ZN10PKCLineSeg9intersectERKS_`, `__ZN12QuadTreeNode3addEffa`, `__ZN12QuadTreeNode4findEffRPS_`, `__ZN12QuadTreeNodeC1Efffff`, `__ZN12QuadTreeNodeC2Efffff` *(+53 more)*

### `Sharing.framework/Versions/A/Sharing` (+115 / -2)
- **Versions:** `1.0.0 / 132.2.0` → `1.0.0 / 328.16.0`
- **Added ObjC classes (17):** `SFActivityAdvertisement`, `SFActivityAdvertiser`, `SFActivityScanner`, `SFAirDropDiscoveryController`, `SFCompanionAdvertiser`, `SFCompanionBrowser`, `SFCompanionConnection`, `SFCompanionDevice`, `SFCompanionInterface`, `SFCompanionManager`, `SFCompanionService`, `SFCompanionXPCManager`, `SFPeerDevice`, `SFRemoteHotspotDevice`, `SFRemoteHotspotInfo`, `SFRemoteHotspotSession`, `SFWirelessSettingsController`
- **Added C functions (49):** `_SFCompactStringFromCollection`, `_SFContentTypes`, `_SFDataFromHexString`, `_SFDateToStringRFC3339`, `_SFDeviceHasRestrictedRuntime`, `_SFDeviceSupportsAWDL`, `_SFDeviceSupportsAirDrop`, `_SFDeviceSupportsContinuity`, `_SFDeviceSupportsLegacyAirDrop`, `_SFDeviceSupportsRemoteDisc`, `_SFDeviceSupportsWAPI`, `_SFFakeFilesAndItemsArrayForURLs`, `_SFGenerateFileInfoForURL`, `_SFHexStringForData`, `_SFIsAppStoreLink` *(+34 more)*

**Mission summary:** Records every symbol, class, function, and version delta across all 212 modified OS X 10.9 → 10.10 common PrivateFrameworks, highlighting Final Cut Pro Trial 10.2.3 dependencies.
