# OS X 10.10 C, POSIX, Darwin & Core System Compatibility Reference

Every namespace below documents the exact OS X 10.10 symbols added over 10.9,
how OSXFillins implements them (or honestly marks them infeasible), and ends
with a mission summary.

## Namespace: `qos` / `pthread_qos` (`<sys/qos.h>`, `<pthread/qos.h>`, `<pthread/spawn.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATQoSCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

| Symbol | Status | 10.9 Implementation |
| --- | --- | --- |
| `qos_class_t` (`0x21`, `0x19`, `0x15`, `0x11`, `0x09`, `0x00`) | Implemented | Exact 10.10 enum values + `QOS_MIN_RELATIVE_PRIORITY (-15)` |
| `qos_class_self()` / `qos_class_main()` | Implemented | Thread-specific storage (`pthread_key_t`); main thread returns `QOS_CLASS_USER_INTERACTIVE` |
| `pthread_attr_set_qos_class_np` / `get_qos_class_np` | Implemented | Mutex-protected attribute table with strict class/priority validation (`EINVAL`) |
| `pthread_set_qos_class_self_np` / `pthread_set_qos_class_np` / `pthread_get_qos_class_np` | Implemented | TSD + thread table + best-effort `setpriority(PRIO_DARWIN_THREAD, ...)` & `THREAD_PRECEDENCE_POLICY` |
| `pthread_override_qos_class_start_np` / `end_np` | Implemented | Tracked override list recomputing max effective QoS per thread |
| `posix_spawnattr_set_qos_class_np` / `get_qos_class_np` | Implemented | Validates `UTILITY`/`BACKGROUND`; stores in attribute table (kernel clamp unavailable on 10.9) |

**Known gaps:** Kernel-enforced QoS clamping (`SYS_bsdthread_ctl`) and XPC QoS
voucher propagation do not exist in the 10.9 XNU kernel.

**Mission summary:** Provides complete userspace QoS state tracking,
validation, override nesting, and best-effort Darwin scheduling hints for
10.10 libraries and Swift code running on Mavericks.

## Namespace: `dispatch_block` / `dispatch_queue` / `os_object` (`<dispatch/block.h>`, `<dispatch/queue.h>`, `<os/object.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATDispatchBlockCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

| Symbol | Status | 10.9 Implementation |
| --- | --- | --- |
| `dispatch_block_flags_t` (`0x1`..`0x20`) | Implemented | Exact 10.10 bitmask values |
| `dispatch_block_create` / `create_with_qos_class` / `create_with_voucher*` | Implemented | `Block_copy` wrapper + heap state struct + `dispatch_group_t` + atomic flags |
| `dispatch_block_perform` | Implemented | Executes wrapper state (or plain block) synchronously with QoS save/restore |
| `dispatch_block_wait` / `dispatch_block_notify` | Implemented | Backed by `dispatch_group_wait` / `dispatch_group_notify` |
| `dispatch_block_cancel` / `dispatch_block_testcancel` | Implemented | Atomic cancellation flag; cancelled blocks still release waiters/notifiers |
| `dispatch_queue_attr_make_with_qos_class` | Partial | Returns underlying 10.9 `attr` safely so 10.9 `dispatch_queue_create` never crashes |
| `dispatch_queue_get_qos_class` | Implemented | Recognizes main and global queues; maps priority ↔ QoS |
| `os_retain` / `os_release` | Implemented | Forwards to `objc_retain` / `objc_release` |
| `voucher_*` (17 SPI symbols) | Infeasible | 10.9 XNU lacks Mach voucher kernel objects |

**Mission summary:** Delivers real cancelable/waitable/notifiable
`dispatch_block_*` semantics and safe QoS queue adapters over 10.9 GCD without
crashing 10.9's `dispatch_queue_create`.

## Namespace: POSIX `*at` / `fdopendir` / `getattrlist*` / Thermal (`<sys/unistd.h>`, `<sys/stat.h>`, `<dirent.h>`, `<libkern/OSThermalNotification.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATPosixAtCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

| Symbol | Status | 10.9 Implementation |
| --- | --- | --- |
| `openat`, `faccessat`, `fchmodat`, `fchownat`, `fstatat`, `linkat`, `mkdirat`, `readlinkat`, `renameat`, `symlinkat`, `unlinkat` | Implemented | Userspace `F_GETPATH` path resolution with `ENOTDIR`/`EBADF` validation and POSIX flags (`AT_SYMLINK_NOFOLLOW`, `AT_SYMLINK_FOLLOW`, `AT_REMOVEDIR`, `AT_EACCESS`) |
| `getattrlistat` | Implemented | Resolves path via `F_GETPATH` and calls 10.9 `getattrlist` |
| `getattrlistbulk` | Implemented | Iterates directory with `opendir`/`readdir`, calls `getattrlist`, packs 8-byte aligned entries |
| `fdopendir` | Implemented | Validates `S_ISDIR`, resolves path via `F_GETPATH`, opens `DIR *`, closes `fd` |
| `kOSThermalNotificationPressureLevelName` | Implemented | Constant `"com.apple.system.thermalpressurelevel"` (no daemon posts events on 10.9) |
| XNU syscalls 456–489 (`coalition_*`, `sfi_*`, `csr_*`, `guarded_*_np`, `necp_match_policy`, `recvmsg_x`/`sendmsg_x`) | Infeasible | Require 10.10 kernel syscalls absent in 10.9 XNU |

**Known gaps:** Userspace `F_GETPATH` emulation is not atomic against concurrent
directory renames and cannot open unlinked directories. Note that `mkfifoat`,
`mknodat`, `utimensat`, `futimens`, and `setattrlistat` were **not** added in
OS X 10.10.

**Mission summary:** Brings the full set of OS X 10.10 public POSIX `*at`,
`fdopendir`, and `getattrlist*` calls to Mavericks while explicitly documenting
non-atomicity and kernel-only syscall limits.

## Namespace: `CommonRandom` / `xattr_flags` / `notify` / `OSAtomic`

**Implemented in:** `Sources/OSXFillinsSystem/ATCommonCryptoAndXattrCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

| Symbol | Status | 10.9 Implementation |
| --- | --- | --- |
| `CCRandomGenerateBytes`, `kCCOverflow`, `kCCRNGFailure` | Implemented | Reads `/dev/urandom` directly (no circular dependency on `Security.framework`) |
| `xattr_preserve_for_intent`, `xattr_name_with_flags`, `xattr_name_without_flags`, `xattr_flags_from_name`, `xattr_intent_with_flags` | Implemented | Full `#N`/`#C`/`#P`/`#S` suffix encoding, built-in Apple EA table, 127-byte `ENAMETOOLONG` check |
| `notify_is_valid_token` | Implemented | Non-mutating `notify_get_state` probe |
| `OSAtomic{Increment,Decrement}{32,64}{,Barrier}` | Implemented | Exported atomic `__sync_add_and_fetch` / `__sync_sub_and_fetch` wrappers |

**Mission summary:** Provides cryptographically strong randomness, exact
extended-attribute flag handling, token validation, and exported atomic symbols
with zero external framework dependencies.

## Namespace: `os_activity` / `os_trace` (`<os/activity.h>`, `<os/trace.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATTraceActivityCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

- Implemented: `_os_activity_start`, `os_activity_end`, `os_activity_get_active`,
  `_os_activity_initiate`, `_os_activity_initiate_f`, `_os_activity_set_breadcrumb`,
  `_os_trace_with_buffer`, `os_trace_debug_enabled`.
- Uses a thread-local activity ID stack (`pthread_key_t`); `os_trace_debug_enabled`
  returns `false`; fault messages log to `stderr`.

**Mission summary:** Supplies lightweight thread-local activity tracking and
safe trace entry points without requiring the 10.10 `diagnosticd`/voucher pipeline.

## Namespace: `mach-o` & `simd` (`<mach-o/getsect.h>`, `<mach-o/swap.h>`, `<simd/matrix.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATMachOSwapAndSimdCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

- Implemented: `getsectbynamefromheaderwithswap_64` and all 10 `swap_*_command`
  helpers (`dyld_info`, `encryption`, `encryption_64`, `entry_point`,
  `linkedit_data`, `linker_option`, `rpath`, `source_version`, `twolevel_hints`,
  `version_min`).
- Implemented: `__sin_f4`, `__cos_f4`, `__sin_d2`, `__cos_d2`,
  `__invert_{f,d}{2,3,4}` (Gauss-Jordan double-precision inversion), and all 6
  `matrix_identity_{float,double}{2x2,3x3,4x4}` constants.

**Mission summary:** Delivers exact Mach-O command byte-swapping and portable
SIMD trigonometry and matrix inversion routines verified by native unit tests.

## Namespace: `asl` (`<asl.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATASLCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

- Implemented: `asl_open_path`, `asl_fetch_key_val_op`, `asl_log_message`,
  `asl_retain`, `asl_release`, `asl_get_type`, `asl_append`, `asl_prepend`,
  `asl_count`, `asl_get_index`, `asl_format`, `asl_next`, `asl_prev`,
  `asl_reset_iteration`, `asl_match`.
- Note: `asl_add_output_file` and `asl_set_output_file_filter` already exist in
  10.9 `asl.h` and are intentionally **not** overridden.

**Mission summary:** Bridges the 10.10 object-style ASL logging calls onto
10.9's `aslclient`/`aslmsg` primitives with mutex-guarded retain/release tracking.

## Namespace: `objc` (`<objc/runtime.h>`)

**Implemented in:** `Sources/OSXFillinsSystem/ATObjCRuntimeCompatibility.{h,c}` (`libOSXFillinsSystem.dylib`)

- `object_isClass(id obj)` — exact implementation using `class_isMetaClass(object_getClass(obj))`.
- `objc_readClassPair(Class cls, const struct objc_image_info *info)` — critical
  for Swift 1.x/2.x runtimes; probes `dlsym(RTLD_NEXT, ...)` and falls back to
  class lookup / `objc_registerClassPair`.
- `objc_debug_isa_class_mask`, `objc_debug_isa_magic_mask`,
  `objc_debug_isa_magic_value` — match x86_64 `objc4-646` metadata.

**Mission summary:** Supplies the missing Objective-C runtime entry points
required by both Objective-C frameworks and Swift 1.x/2.x apps on Mavericks.

## Namespace: `CoreFoundation`

**Implemented in:** `Sources/OSXFillinsCoreFoundation/ATCoreFoundationCompatibility.{h,c}` (`libOSXFillinsCoreFoundation.dylib`)

- `CFBundleCopyLocalizedStringForLocalization` — resolves localized `.strings`
  files using `CFBundleCopyResourceURLForLocalization` and `CFPropertyListCreateWithStream`.
- `CFStringTokenizerCopyBestStringLanguageWithHints` — delegates to 10.9
  `CFStringTokenizerCopyBestStringLanguage`.
- All 22 public `kCFCalendarIdentifierIslamic*`, `kCFIslamic*`, `kCFURL*`, and
  `kCFThumbnail1024x1024SizeKey` constants.

**Mission summary:** Backports 10.10 CoreFoundation localization lookup and
exports all public 10.10 calendar and URL resource constants.

## Namespace: `LaunchServices` & `UTType`

**Implemented in:** `Sources/OSXFillinsCoreFoundation/ATLaunchServicesCompatibility.{h,c}` (`libOSXFillinsCoreFoundation.dylib`)

- Implemented: `LSCopyDefaultApplicationURLForURL`,
  `LSCopyDefaultApplicationURLForContentType`,
  `LSCopyApplicationURLsForBundleIdentifier`,
  `LSSharedFileListItemCopyResolvedURL`, `UTTypeCopyAllTagsWithClass`,
  `UTTypeIsDeclared`, `UTTypeIsDynamic`.
- Exported **all 56 new `kUTType*` constants** extracted verbatim from
  `MacOSX10.10.sdk`'s `UTCoreTypes.h` (including `kUTTypeJSON`,
  `kUTTypePropertyList`, `kUTTypeXMLPropertyList`, `kUTTypeBinaryPropertyList`,
  `kUTTypeScript`, `kUTTypeZipArchive`, `kUTTypeBzip2Archive`, etc.).
- Infeasible: `LSUserActivity*` / `LSBestAppSuggestion*` (require 10.10 Handoff daemon).

**Mission summary:** Closes the entire public 10.10 LaunchServices and UTI
gap over 10.9's existing `LSGetApplicationFor*` and `UTTypeCopyDeclaration` APIs.

## Namespace: `CoreText`, `CoreGraphics` & `ImageIO`

**Implemented in:** `Sources/OSXFillinsCoreFoundation/ATCoreTextAndGraphicsCompatibility.{h,c}` (`libOSXFillinsCoreFoundation.dylib`)

- Full `CTRubyAnnotation` CFType API (`GetTypeID`, `Create`, `CreateCopy`,
  `GetAlignment`, `GetOverhang`, `GetSizeFactor`, `GetTextForPosition`,
  `kCTRubyAnnotationAttributeName`). Note: 10.9 CoreText does not render ruby
  glyph positioning above base text automatically.
- CoreText constants: `kCTFontOpenTypeFeatureTag`, `kCTFontOpenTypeFeatureValue`,
  `kCTFontTrackAttribute`, `kCTFontUIFontDesignDefault`/`Trait`, all 9
  `kCTFontWeight*`, all 3 `kCTFontWidth*`, and `CTFontDescriptorCreateWithTextStyle`.
- CoreGraphics utility SPIs: `CGAffineTransformIsSingular`, `CGCFArrayApplyBlock`,
  `CGCFDictionaryApplyBlock`, `CGCFDictionaryGet{Boolean,Float,Integer}WithDefault`.
  WindowServer `CGSWindowBackdrop*` and Force Touch SPIs are infeasible on 10.9.
- ImageIO constants: all 9 public `kCGImage*` additions plus
  `kCGImageDestinationICCProfile` and `kCGImagePropertyPNGCompressionFilter`.
  APNG encoding/decoding and hardware-acceleration keys are not honored by 10.9 ImageIO.

**Mission summary:** Exports all public 10.10 CoreText, CoreGraphics utility,
and ImageIO symbols while clearly noting rendering and codec limits of 10.9.

## Namespace: `Security` (`SecAccessControl`)

**Implemented in:** `Sources/OSXFillinsCoreFoundation/ATSecurityCompatibility.{h,c}` (`libOSXFillinsCoreFoundation.dylib`)

- Implemented: `SecAccessControlGetTypeID`, `SecAccessControlCreateWithFlags`
  (`CFMutableDictionaryRef`-backed so `CFRetain`/`CFRelease` are safe on 10.9),
  `kSecAttrAccessControl`, `kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly`,
  `kSecUseNoAuthenticationUI`, `kSecUseOperationPrompt`,
  `kSecUseCredentialReference`, `errSecCSWeakResourceEnvelope`, `errSecCSCancelled`.
- Limitation: OS X 10.9 does not enforce Touch ID / Secure Enclave access-control flags.

**Mission summary:** Prevents link and creation failures for 10.10 keychain
access-control objects while honestly documenting the lack of Touch ID enforcement.
