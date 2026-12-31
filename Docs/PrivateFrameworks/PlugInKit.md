# `PlugInKit.framework` (OS X 10.10) Technical Specification

- **Path:** `/System/Library/PrivateFrameworks/PlugInKit.framework/Versions/A/PlugInKit`
- **Compatibility / Current Version:** `1.0.0 / 1.0.0`
- **Present in OS X 10.9:** No (introduced in OS X 10.10 Yosemite for App Extensions / Today Widgets / PlugIn discovery)
- **Total exported symbols in `MacOSX10.10.sdk` stub:** **139**

## Usage in Final Cut Pro Trial 10.2.3

`Contents/Frameworks/ProAppsFxSupport.framework/Versions/A/ProAppsFxSupport` hard-links `PlugInKit.framework` and triggers:
```
dyld: Library not loaded: /System/Library/PrivateFrameworks/PlugInKit.framework/Versions/A/PlugInKit
  Referenced from: /Users/atomtables/Downloads/Final Cut Pro Trial.app/Contents/Frameworks/ProAppsFxSupport.framework/Versions/A/ProAppsFxSupport
  Reason: image not found
```
Symbol & selector inspection of `ProAppsFxSupport` reveals:
- **Hard-imported symbol (1):** `_PKProtocolAttribute` (from `PlugInKit`)
- **Runtime ObjC references:** `PKHost` (discovery), `<PKPlugIn>` protocol, `scanForPlugInsInBundle:withPluginKitPlugIn:`, `InternalFiltersXPC.pluginkit`
- **Error handling:** `"PlugInKit discovery failed - error #%ld, %@: %@"`

## Complete Exported Symbol Inventory (139 Symbols by Mach-O Section)

### Section `(__DATA,__const)` — 81 symbols

These are `NSString * const` pointers (`extern NSString * const PK...;`):

```text
_PKAllowedPlugInsEntitlement
_PKAnnotationElectionKey
_PKAnnotationExtensionKey
_PKAnnotationsFormKey
_PKAttributesInfoKey
_PKAttributesInfoKey_L
_PKAutoElectEntitlement
_PKBookmarkFormKey
_PKBundleInfoFormKey
_PKCleanTimeoutInfoKey
_PKContainingPathFormKey
_PKDataAnnotationsKey
_PKDataProtocol
_PKDedicatedInfoKey
_PKDelegateInfoKey
_PKEmbeddedCodeInfoKey
_PKEmbeddedProtocolInfoKey
_PKErrorKeyBusyPlugIns
_PKExclusionsPreferenceKey
_PKExtensionsFormKey
_PKFormatAttribute
_PKHashFormKey
_PKHostEntitlementInfoKey
_PKHubProtocolVersionFormKey
_PKHubProtocolVersionInfoKey
_PKHybridFormat
_PKIdentifierAttribute
_PKIdentifierAttribute_L
_PKIdentifierFormKey
_PKInfoFormKey
_PKLastModifiedFormKey
_PKLocalizedContainingNameFormKey
_PKLocalizedNameFormKey
_PKLocalizedShortNameFormKey
_PKManagerContainingIdentifierKey
_PKManagerContainingPathKey
_PKManagerEntitlement
_PKManagerHostBundleIdentifierKey
_PKManagerHostPathKey
_PKManagerHostPidKey
_PKManagerPlugInBundleIdentifierKey
_PKManagerPlugInPathKey
_PKManagerPlugInVersionKey
_PKMultipleInfoKey
_PKOverrideEntitlement
_PKOverriderFormKey
_PKOverridingFormKey
_PKPassProxyInfoKey
_PKPathFormKey
_PKPlugInKitErrorDomain
_PKPlugInKitHostInfoKey
_PKPlugInKitInfoKey
_PKPlugInKitInfoKey_L
_PKPlugInsFormKey
_PKPreferenceDomain
_PKPrepareExtensionsKey
_PKPrepareHostProtocolKey
_PKPrepareIdentifierKey
_PKPrepareUUIDKey
_PKPrepareVersionKey
_PKPrincipalClassInfoKey
_PKProtocolAttribute
_PKProtocolAttribute_L
_PKProtocolInfoKey
_PKProtocolInfoKey_L
_PKRequirementFormKey
_PKSDKInfoKey
_PKSDKInfoKey_L
_PKSDKSpecInfoKey
_PKSharedResourcesInfoKey
_PKStandardFormat
_PKSubsystemsInfoKey
_PKSystemResidentFormKey
_PKURLFormKey
_PKUUIDAttribute
_PKUUIDFormKey
_PKUsesEmbeddedInfoKey
_PKVersionAnnotationsKey
_PKVersionAttribute
_PKVersionAttribute_L
_PKVersionFormKey
```

### Section `(__DATA,__objc_data)` — 26 symbols

Exported Objective-C classes and metaclasses (13 classes):

```text
_OBJC_CLASS_$_PKBundle
_OBJC_CLASS_$_PKDaemonClient
_OBJC_CLASS_$_PKDiscoveryDriver
_OBJC_CLASS_$_PKHost
_OBJC_CLASS_$_PKHostDefaults
_OBJC_CLASS_$_PKHostPlugIn
_OBJC_CLASS_$_PKManager
_OBJC_CLASS_$_PKPlugInCore
_OBJC_CLASS_$_PKSandboxExtension
_OBJC_CLASS_$_PKService
_OBJC_CLASS_$_PKServiceDefaults
_OBJC_CLASS_$_PKServicePersonality
_OBJC_CLASS_$_PKXPCObject
_OBJC_METACLASS_$_PKBundle
_OBJC_METACLASS_$_PKDaemonClient
_OBJC_METACLASS_$_PKDiscoveryDriver
_OBJC_METACLASS_$_PKHost
_OBJC_METACLASS_$_PKHostDefaults
_OBJC_METACLASS_$_PKHostPlugIn
_OBJC_METACLASS_$_PKManager
_OBJC_METACLASS_$_PKPlugInCore
_OBJC_METACLASS_$_PKSandboxExtension
_OBJC_METACLASS_$_PKService
_OBJC_METACLASS_$_PKServiceDefaults
_OBJC_METACLASS_$_PKServicePersonality
_OBJC_METACLASS_$_PKXPCObject
```

### Section `(__TEXT,__const)` — 24 symbols

These are C string arrays (`extern const char PK...[];`), **not** `NSString *` pointers:

```text
_PKDAccessRequest
_PKDAddRequest
_PKDAnnotateRequest
_PKDAnnotationsKey
_PKDBulkRequest
_PKDConflictsKey
_PKDDataKey
_PKDErrorCodeKey
_PKDErrorKey
_PKDExtensionsKey
_PKDFlagsKey
_PKDIdentifierKey
_PKDLockdownRequest
_PKDMatchRequest
_PKDMatchesKey
_PKDPathsKey
_PKDReadyRequest
_PKDReceiptRequest
_PKDRemoveRequest
_PKDRequestKey
_PKDRulesKey
_PKDUUIDKey
_PKDVersionKey
_PKNotifyAnnotationChange
```

### Section `(__TEXT,__text)` — 8 symbols

Exported C functions:

```text
_pkAugmentInterface
_pkError
_pkErrorf
_pkFindProtocol
_pkFindProtocols
_pkIssueSandboxExtension
_xpc_dictionary_get_array
_xpc_dictionary_get_dictionary
```

## OS X 10.9 Mavericks Implementation Design (`Sources/OSXFillinsPlugInKit/`)

1. **Modular library:** `libOSXFillinsPlugInKit.dylib` (`-lobjc -framework Foundation`) built by `Tools/build-macos-10.9.sh` and `Tools/build-linux.sh`.
2. **Two-level namespace shim:** `shims/Frameworks/PlugInKit.framework/Versions/A/PlugInKit` emitted by `Tools/build-shims.sh` re-exporting `libOSXFillinsPlugInKit.dylib` with `-rpath @loader_path/../../../../lib` (same pattern as `LocalAuthentication` and `NotificationCenter`).
3. **Exact ABI match:**
   - Export all 24 `const char []` symbols (`23 PKD*` + `PKNotifyAnnotationChange`) in `(__TEXT,__const)`.
   - Export all 81 `NSString * const` keys (including `PKProtocolAttribute = @"com.apple.protocol"`, `PKPlugInKitInfoKey = @"PlugInKit"`, `PKAttributesInfoKey = @"Attributes"`, `PKProtocolInfoKey = @"Protocol"`, `PKPlugInKitErrorDomain = @"PlugInKit"`, etc.) in `(__DATA,__const)`.
   - Export all 8 C functions (`pkError`, `pkErrorf`, `pkAugmentInterface`, `pkFindProtocol`, `pkFindProtocols`, `pkIssueSandboxExtension`, `xpc_dictionary_get_array`, `xpc_dictionary_get_dictionary`).
   - Export all 13 Objective-C classes (`PKBundle`, `PKDaemonClient`, `PKDiscoveryDriver`, `PKHost`, `PKHostDefaults`, `PKHostPlugIn`, `PKManager`, `PKPlugInCore`, `PKSandboxExtension`, `PKService`, `PKServiceDefaults`, `PKServicePersonality`, `PKXPCObject`).
4. **In-process bundle discovery for `*.pluginkit` / `*.appex`:** `pkd` (the Yosemite PlugInKit daemon) does not exist on OS X 10.9, so `PKHost` scans `[[NSBundle mainBundle] builtInPlugInsPath]` (and `Contents/PlugIns`) for embedded `*.pluginkit` / `*.appex` bundles, matches `PlugInKit.Attributes` (with `NSExtension` fallback), caches `PKHostPlugIn *` instances by canonical path, resolves `EmbeddedCode` (`Contents/PlugIns/<EmbeddedCode>`) into `embeddedBundle`, and succeeds asynchronously in `beginUsing:` when `embeddedBundle != nil`. Non-embedded plugins still honestly report that `pkd` is unavailable on OS X 10.9.

**Mission summary:** Complete ABI-accurate specification for OS X 10.10 `PlugInKit.framework` enabling clean Mavericks loading of `ProAppsFxSupport` and any other 10.10 app linking `PlugInKit`.
