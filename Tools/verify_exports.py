#!/usr/bin/env python3
"""Verifies exported symbols and LC_REEXPORT_DYLIB links in built OSXFillins dylibs & shims."""

import os
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB_DIR = os.path.join(ROOT, "build", "lib")
SHIM_DIR = os.path.join(ROOT, "shims")

REQUIRED_EXPORTS = {
    "libOSXFillinsSystem.dylib": [
        "_qos_class_self", "_qos_class_main", "_pthread_set_qos_class_self_np",
        "_pthread_get_qos_class_np", "_pthread_override_qos_class_start_np",
        "_pthread_override_qos_class_end_np", "_posix_spawnattr_set_qos_class_np",
        "_dispatch_block_create", "_dispatch_block_create_with_qos_class",
        "_dispatch_block_perform", "_dispatch_block_wait", "_dispatch_block_notify",
        "_dispatch_block_cancel", "_dispatch_block_testcancel",
        "_dispatch_queue_attr_make_with_qos_class", "_dispatch_queue_get_qos_class",
        "_os_retain", "_os_release",
        "_openat", "_fstatat", "_fstatat$INODE64", "_unlinkat", "_mkdirat", "_renameat",
        "_fdopendir", "_fdopendir$INODE64",
        "_getattrlistat", "_getattrlistbulk", "_kOSThermalNotificationPressureLevelName",
        "_CCRandomGenerateBytes", "_xattr_name_with_flags", "_xattr_flags_from_name",
        "_xattr_preserve_for_intent", "_notify_is_valid_token",
        "_OSAtomicIncrement32", "_OSAtomicDecrement64Barrier",
        "__os_activity_start", "_os_activity_end", "_os_activity_get_active",
        "_abort_report_np",
        "_getsectbynamefromheaderwithswap_64", "_swap_version_min_command",
        "___invert_f4", "___invert_d4", "_matrix_identity_float4x4",
        "_asl_log_message", "_asl_retain", "_asl_release",
        "_object_isClass", "_objc_readClassPair",
    ],
    "libOSXFillinsCoreFoundation.dylib": [
        "_CFBundleCopyLocalizedStringForLocalization",
        "_CFStringTokenizerCopyBestStringLanguageWithHints",
        "_kCFCalendarIdentifierIslamicTabular",
        "_kCFURLQuarantinePropertiesKey",
        "_NSURLQuarantinePropertiesKey",
        "_LSCopyDefaultApplicationURLForURL",
        "_LSCopyDefaultApplicationURLForContentType",
        "_LSCopyApplicationURLsForBundleIdentifier",
        "_UTTypeCopyAllTagsWithClass", "_UTTypeIsDeclared", "_UTTypeIsDynamic",
        "_kUTTypeJSON", "_kUTTypeYAML" if False else "_kUTTypePropertyList",
        "_CTRubyAnnotationCreate", "_CTRubyAnnotationGetAlignment",
        "_kCTFontWeightRegular", "_kCTFontWidthStandard",
        "_CGAffineTransformIsSingular",
        "_kCGImageDestinationImageMaxPixelSize", "_kCGImagePropertyAPNGLoopCount",
        "_kCGSSessionOnConsoleKey", "__CFURLRequestSetAllowedProtocolTypes",
        "_SecAccessControlCreateWithFlags", "_SecAccessControlGetTypeID",
    ],
    "libOSXFillinsFoundation.dylib": [
        "_OBJC_CLASS_$_NSURLQueryItem",
        "_OBJC_CLASS_$_NSDateComponentsFormatter",
        "_OBJC_CLASS_$_NSDateIntervalFormatter",
        "_OBJC_CLASS_$_NSLengthFormatter",
        "_OBJC_CLASS_$_NSMassFormatter",
        "_OBJC_CLASS_$_NSEnergyFormatter",
        "_OBJC_CLASS_$_NSBackgroundActivityScheduler",
        "_OBJC_CLASS_$_NSFileAccessIntent",
        "_OBJC_CLASS_$_NSUserActivity",
        "_OBJC_CLASS_$_NSUserNotificationAction",
        "_OBJC_CLASS_$_NSExtensionItem",
        "_OBJC_CLASS_$_NSItemProvider",
        "_NSEdgeInsetsZero", "_NSEdgeInsetsEqual",
        "_NSProcessInfoThermalStateDidChangeNotification",
        "_NSURLSessionTaskPriorityDefault",
    ],
    "libOSXFillinsAppKit.dylib": [
        "_OBJC_CLASS_$_NSVisualEffectView",
        "_OBJC_CLASS_$_NSGestureRecognizer",
        "_OBJC_CLASS_$_NSClickGestureRecognizer",
        "_OBJC_CLASS_$_NSPanGestureRecognizer",
        "_OBJC_CLASS_$_NSSplitViewController",
        "_OBJC_CLASS_$_NSSplitViewItem",
        "_OBJC_CLASS_$_NSTabViewController",
        "_OBJC_CLASS_$_NSTitlebarAccessoryViewController",
        "_OBJC_CLASS_$_NSStoryboard",
        "_OBJC_CLASS_$_NSStoryboardSegue",
        "_OBJC_CLASS_$_NSPathControlItem",
        "_OBJC_CLASS_$_NSAccessibilityElement",
        "_OBJC_CLASS_$_CIQRCodeFeature",
        "_OBJC_CLASS_$_CIRectangleFeature",
        "_NSAccessibilityFrameInView",
        "_NSFontWeightBold",
        "_NSAppearanceNameVibrantDark",
    ],
    "libOSXFillinsCoreData.dylib": [
        "_OBJC_CLASS_$_NSBatchUpdateRequest",
        "_OBJC_CLASS_$_NSBatchUpdateResult",
        "_OBJC_CLASS_$_NSAsynchronousFetchRequest",
        "_OBJC_CLASS_$_NSAsynchronousFetchResult",
        "_OBJC_CLASS_$_NSPersistentStoreResult",
    ],
    "libOSXFillinsAVFoundation.dylib": [
        "_AVMetadataCommonIdentifierTitle",
        "_AVMetadataKeySpaceIcy",
    ],
    "libOSXFillinsCoreMedia.dylib": [
        "_CMSampleBufferCreateReady",
        "_CMSampleBufferCreateReadyWithImageBuffer",
        "_CMAudioSampleBufferCreateReadyWithPacketDescriptions",
    ],
    "libOSXFillinsCoreVideo.dylib": [
        "_kCVPixelBufferPoolNameKey",
        "_kCVPixelFormatContainsYCbCr",
        "_CVPixelBufferPoolFlush",
    ],
    "libOSXFillinsAccelerate.dylib": [
        "_kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4",
        "_kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2",
        "_kvImage_YpCbCrToARGBMatrix_ITU_R_601_4",
        "_kvImage_YpCbCrToARGBMatrix_ITU_R_709_2",
        "_vImageConvert_ARGBToYpCbCr_GenerateConversion",
        "_vImageConvert_YpCbCrToARGB_GenerateConversion",
        "_vImageConvert_420Yp8_Cb8_Cr8ToARGB8888",
        "_vImageConvert_ARGB8888To420Yp8_Cb8_Cr8",
        "_vImageConvert_420Yp8_CbCr8ToARGB8888",
        "_vImageConvert_ARGB8888To420Yp8_CbCr8",
        "_vImageConvert_422CbYpCrYp8ToARGB8888",
        "_vImageConvert_ARGB8888To422CbYpCrYp8",
        "_vImageConvert_422YpCbYpCr8ToARGB8888",
        "_vImageConvert_ARGB8888To422YpCbYpCr8",
        "_vImageConvert_422CrYpCbYpCbYpCbYpCrYpCrYp10ToARGB8888",
        "_vImageConvert_ARGB8888To422CrYpCbYpCbYpCbYpCrYpCrYp10",
    ],
    "libOSXFillinsAudioToolbox.dylib": [
        "_AudioQueueConvertToScaledSampleTime",
        "_AudioQueueConvertToUnscaledSampleTime",
        "_AudioQueueProcessingTapGetQueueTime_CM2",
    ],
    "libOSXFillinsMediaLibrary.dylib": [
        "_MLMediaSourcePhotosIdentifier",
        "_MLPhotosRootGroupTypeIdentifier",
        "_ILPhotosPluginIdentifier",
    ],
    "libOSXFillinsCoreLocation.dylib": [
        "_OBJC_CLASS_$_CLCircularRegion",
    ],
    "libOSXFillinsCoreWLAN.dylib": [
        "_OBJC_CLASS_$_CWWiFiClient",
    ],
    "libOSXFillinsSceneKit.dylib": [
        "_OBJC_CLASS_$_SCNAction",
        "_SCNMatrix4Identity",
        "_SCNMatrix4Mult",
    ],
    "libOSXFillinsLocalAuth.dylib": [
        "_OBJC_CLASS_$_LAContext",
        "_LAErrorDomain",
    ],
    "libOSXFillinsNotificationCenter.dylib": [
        "_OBJC_CLASS_$_NCWidgetController",
        "_OBJC_CLASS_$_NCWidgetListViewController",
        "_OBJC_CLASS_$_NCWidgetSearchViewController",
    ],
    "libOSXFillinsPlugInKit.dylib": [
        "_PKProtocolAttribute",
        "_PKPlugInKitErrorDomain",
        "_PKDRequestKey",
        "_PKNotifyAnnotationChange",
        "_pkError",
        "_pkErrorf",
        "_xpc_dictionary_get_array",
        "_xpc_dictionary_get_dictionary",
        "_OBJC_CLASS_$_PKHost",
        "_OBJC_CLASS_$_PKHostPlugIn",
        "_OBJC_CLASS_$_PKManager",
        "_OBJC_CLASS_$_PKBundle",
        "_OBJC_CLASS_$_PKPlugInCore",
        "_OBJC_CLASS_$_PKService",
        "_OBJC_CLASS_$_PKXPCObject",
    ],
    "libOSXFillinsSwiftSupport.dylib": [
        "___isOSVersionAtLeast",
        "___isPlatformVersionAtLeast",
        "_OBJC_CLASS_$_ATSwiftSupport",
        "__ZGVZNKSt3__120__time_get_c_storageIcE3__XEvE1s",
        "__ZZNKSt3__120__time_get_c_storageIcE3__XEvE1s",
        "__ZGVZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months",
        "__ZZNKSt3__120__time_get_c_storageIwE8__monthsEvE6months",
    ],
}

def nm_exports(path):
    if shutil.which("llvm-nm"):
        cmd = ["llvm-nm", "-g", "--defined-only", path]
    else:
        cmd = ["nm", "-gU", path]
    out = subprocess.check_output(cmd, text=True)
    syms = set()
    for line in out.splitlines():
        parts = line.split()
        if len(parts) >= 3:
            syms.add(parts[2])
    return syms

def otool_bin():
    return shutil.which("llvm-otool-19") or shutil.which("otool") or "otool"

def otool_libs(path):
    return subprocess.check_output([otool_bin(), "-L", path], text=True)

def otool_reexports(path):
    out = subprocess.check_output([otool_bin(), "-l", path], text=True)
    reexports = []
    cur_cmd = None
    for raw in out.splitlines():
        line = raw.strip()
        if line.startswith("cmd "):
            cur_cmd = line.split()[1]
        elif cur_cmd == "LC_REEXPORT_DYLIB" and line.startswith("name "):
            reexports.append(line.split()[1])
    return reexports

def main():
    failures = 0
    for lib_name, required in REQUIRED_EXPORTS.items():
        path = os.path.join(LIB_DIR, lib_name)
        if not os.path.isfile(path):
            print(f"[FAIL] Missing dylib: {path}")
            failures += 1
            continue
        syms = nm_exports(path)
        missing = [s for s in required if s not in syms]
        if missing:
            print(f"[FAIL] {lib_name} missing exports: {missing}")
            failures += 1
        else:
            print(f"[PASS] {lib_name}: all {len(required)} required exports present ({len(syms)} total)")

    # Verify umbrella re-exports
    umbrella = os.path.join(LIB_DIR, "libOSXFillins.dylib")
    if os.path.isfile(umbrella):
        reexports = otool_reexports(umbrella)
        ok = True
        for dep in ["System", "CoreFoundation", "Foundation", "AppKit", "SwiftSupport"]:
            if not any(f"libOSXFillins{dep}.dylib" in r for r in reexports):
                print(f"[FAIL] Umbrella missing reexport for {dep}")
                failures += 1
                ok = False
        if ok:
            print("[PASS] libOSXFillins.dylib umbrella re-exports verified")
    else:
        print("[FAIL] Missing umbrella libOSXFillins.dylib")
        failures += 1

    # Verify key proxy shims if built
    if os.path.isdir(SHIM_DIR):
        shim_checks = [
            ("lib/libSystem.B.dylib", "@loader_path/../o/sys.d", "/usr/lib/libSystem.B.dylib"),
            ("lib/libsystem_coreservices.dylib", "@loader_path/../o/c.d", "/usr/lib/system/libsystem_c.dylib"),
            ("lib/libobjc.A.dylib", "@loader_path/../o/obj.d", "/usr/lib/libobjc.A.dylib"),
            ("lib/libc++.1.dylib", "@loader_path/../o/cxx.d", "/usr/lib/libc++.1.dylib"),
            ("lib/libextension.dylib", "libOSXFillinsFoundation.dylib", None),
            ("Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation", "@loader_path/../../../../o/cf.d", "/System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation"),
            ("Frameworks/CoreServices.framework/Versions/A/CoreServices", "@loader_path/../../../../o/cs.d", "/System/Library/Frameworks/CoreServices.framework/Versions/A/CoreServices"),
            ("Frameworks/CoreText.framework/Versions/A/CoreText", "@loader_path/../../../../o/ct.d", "/System/Library/Frameworks/CoreText.framework/Versions/A/CoreText"),
            ("Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics", "@loader_path/../../../../o/cg.d", "/System/Library/Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics"),
            ("Frameworks/ImageIO.framework/Versions/A/ImageIO", "@loader_path/../../../../o/iio.d", "/System/Library/Frameworks/ImageIO.framework/Versions/A/ImageIO"),
            ("Frameworks/QuartzCore.framework/Versions/A/QuartzCore", "@loader_path/../../../../o/qc.d", "/System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore"),
            ("Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth", "@loader_path/../../../../o/cb.d", "/System/Library/Frameworks/IOBluetooth.framework/Versions/A/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth"),
            ("Frameworks/Foundation.framework/Versions/C/Foundation", "@loader_path/../../../../o/fnd.d", "/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation"),
            ("Frameworks/CoreMedia.framework/Versions/A/CoreMedia", "@loader_path/../../../../o/cm.d", "/System/Library/Frameworks/CoreMedia.framework/Versions/A/CoreMedia"),
            ("Frameworks/CoreVideo.framework/Versions/A/CoreVideo", "@loader_path/../../../../o/cv.d", "/System/Library/Frameworks/CoreVideo.framework/Versions/A/CoreVideo"),
            ("Frameworks/Accelerate.framework/Versions/A/Accelerate", "@loader_path/../../../../o/acc.d", "/System/Library/Frameworks/Accelerate.framework/Versions/A/Accelerate"),
            ("Frameworks/AudioToolbox.framework/Versions/A/AudioToolbox", "@loader_path/../../../../o/atb.d", "/System/Library/Frameworks/AudioToolbox.framework/Versions/A/AudioToolbox"),
            ("Frameworks/CFNetwork.framework/Versions/A/CFNetwork", "@loader_path/../../../../o/cfn.d", "/System/Library/Frameworks/CFNetwork.framework/Versions/A/CFNetwork"),
            ("Frameworks/MediaLibrary.framework/Versions/A/MediaLibrary", "@loader_path/../../../../o/ml.d", "/System/Library/Frameworks/MediaLibrary.framework/Versions/A/MediaLibrary"),
            ("Frameworks/iLifeMediaBrowser.framework/Versions/A/iLifeMediaBrowser", "@loader_path/../../../../o/ilmb.d", "/System/Library/PrivateFrameworks/iLifeMediaBrowser.framework/Versions/A/iLifeMediaBrowser"),
            ("Frameworks/AppKit.framework/Versions/C/AppKit", "@loader_path/../../../../o/ak.d", "/System/Library/Frameworks/AppKit.framework/Versions/C/AppKit"),
            ("Frameworks/LocalAuthentication.framework/Versions/A/LocalAuthentication", "libOSXFillinsLocalAuth.dylib", None),
            ("Frameworks/NotificationCenter.framework/Versions/A/NotificationCenter", "libOSXFillinsNotificationCenter.dylib", None),
            ("Frameworks/PlugInKit.framework/Versions/A/PlugInKit", "libOSXFillinsPlugInKit.dylib", None),
        ]
        for shim_rel, expect, forbidden_reexport in shim_checks:
            sp = os.path.join(SHIM_DIR, shim_rel)
            if not os.path.isfile(sp):
                print(f"[FAIL] Missing shim: {sp}")
                failures += 1
                continue
            libs = otool_libs(sp)
            if expect not in libs:
                print(f"[FAIL] Shim {shim_rel} missing expected '{expect}' in otool -L")
                failures += 1
                continue
            # Ensure LC_REEXPORT_DYLIB never self-recurses back to the real system path
            if forbidden_reexport is not None:
                load_lines = libs.splitlines()[2:]  # skip header + LC_ID_DYLIB
                bad = [ln for ln in load_lines if ln.strip().startswith(forbidden_reexport + " ")]
                if bad:
                    print(f"[FAIL] Shim {shim_rel} self-recurses to {forbidden_reexport}: {bad}")
                    failures += 1
                    continue
            print(f"[PASS] Shim {shim_rel} verified (non-recursive)")

    if failures:
        print(f"FAILED ({failures} checks failed)")
        sys.exit(1)
    print("ALL EXPORT & SHIM CHECKS PASSED!")

if __name__ == "__main__":
    main()
