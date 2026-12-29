#!/usr/bin/env bash
set -euo pipefail

# Builds two-level namespace Mach-O proxy framework and library shims for OS X 10.9.
# Uses non-colliding symlinks under shims/orig/ to avoid DYLD_FRAMEWORK_PATH /
# DYLD_LIBRARY_PATH self-recursion traps.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

SDKROOT="${SDKROOT:-}"
if [ -z "$SDKROOT" ]; then
    echo "error: set SDKROOT to a MacOSX10.9.sdk directory" >&2
    exit 1
fi

LD64="${LD64:-ld64.lld-19}"
if ! command -v "$LD64" >/dev/null 2>&1; then
    LD64="ld"
fi

OUT_DIR="${OUT_DIR:-$ROOT_DIR/shims}"
LIB_DIR="${LIB_DIR:-$ROOT_DIR/build/lib}"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/orig" "$OUT_DIR/lib" "$OUT_DIR/Frameworks"

# Helper: link a non-colliding symlink to the real 10.9 binary path and build a
# thin Mach-O re-export proxy shim combining the real 10.9 binary + our fillin dylib.
make_lib_shim() {
    local shim_name="$1"
    local orig_rel="$2"
    local install_name="$3"
    local fillin_dylib="$4"
    local compat_ver="$5"
    local curr_ver="$6"
    local safe_orig="$OUT_DIR/orig/real_${shim_name}"

    ln -sf "$SDKROOT/$orig_rel" "$safe_orig"
    local extra=()
    if [ -n "$fillin_dylib" ] && [ -f "$fillin_dylib" ]; then
        extra+=("-reexport_library" "$fillin_dylib")
    fi

    "$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDKROOT" \
        -install_name "$install_name" \
        -compatibility_version "$compat_ver" -current_version "$curr_ver" \
        -reexport_library "$safe_orig" \
        "${extra[@]}" \
        -o "$OUT_DIR/lib/$shim_name"
    echo "  [lib shim] $shim_name -> $orig_rel"
}

make_fw_shim() {
    local fw_name="$1"
    local version_letter="$2"
    local orig_rel="$3"
    local fillin_dylib="$4"
    local compat_ver="$5"
    local curr_ver="$6"

    local fw_dir="$OUT_DIR/Frameworks/${fw_name}.framework/Versions/${version_letter}"
    local safe_orig="$OUT_DIR/orig/real_fw_${fw_name}.dylib"
    mkdir -p "$fw_dir"
    ln -sf "$version_letter" "$OUT_DIR/Frameworks/${fw_name}.framework/Versions/Current"
    ln -sf "Versions/Current/${fw_name}" "$OUT_DIR/Frameworks/${fw_name}.framework/${fw_name}"
    ln -sf "$SDKROOT/$orig_rel" "$safe_orig"

    local extra=()
    if [ -n "$fillin_dylib" ] && [ -f "$fillin_dylib" ]; then
        extra+=("-reexport_library" "$fillin_dylib")
    fi

    "$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDKROOT" \
        -install_name "/System/Library/Frameworks/${fw_name}.framework/Versions/${version_letter}/${fw_name}" \
        -compatibility_version "$compat_ver" -current_version "$curr_ver" \
        -reexport_library "$safe_orig" \
        "${extra[@]}" \
        -o "$fw_dir/${fw_name}"
    echo "  [fw shim]  ${fw_name}.framework -> $orig_rel"
}

echo "Building OSXFillins two-level namespace proxy shims in $OUT_DIR ..."

# System / C / ObjC / relocated 10.10 libraries
make_lib_shim "libSystem.B.dylib" \
    "usr/lib/libSystem.B.dylib" \
    "/usr/lib/libSystem.B.dylib" \
    "$LIB_DIR/libOSXFillinsSystem.dylib" \
    "1.0.0" "1213.0.0"

make_lib_shim "libsystem_coreservices.dylib" \
    "usr/lib/system/libsystem_c.dylib" \
    "/usr/lib/system/libsystem_coreservices.dylib" \
    "" \
    "1.0.0" "9.0.0"

make_lib_shim "libobjc.A.dylib" \
    "usr/lib/libobjc.A.dylib" \
    "/usr/lib/libobjc.A.dylib" \
    "$LIB_DIR/libOSXFillinsSystem.dylib" \
    "1.0.0" "228.0.0"

# libextension.dylib (new in 10.10; hosts NSExtensionItem / NSItemProvider)
if [ -f "$LIB_DIR/libOSXFillinsFoundation.dylib" ]; then
    "$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDKROOT" \
        -install_name "/usr/lib/libextension.dylib" \
        -compatibility_version 1.0.0 -current_version 1.0.0 \
        -reexport_library "$LIB_DIR/libOSXFillinsFoundation.dylib" \
        -o "$OUT_DIR/lib/libextension.dylib"
    echo "  [lib shim] libextension.dylib -> libOSXFillinsFoundation.dylib"
fi

# Framework shims
make_fw_shim "CoreFoundation"     "A" "System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation" "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "150.0.0" "1151.16.0"
make_fw_shim "Foundation"         "C" "System/Library/Frameworks/Foundation.framework/Versions/C/Foundation"         "$LIB_DIR/libOSXFillinsFoundation.dylib"     "300.0.0" "1151.16.0"
make_fw_shim "AppKit"             "C" "System/Library/Frameworks/AppKit.framework/Versions/C/AppKit"                 "$LIB_DIR/libOSXFillinsAppKit.dylib"         "45.0.0"  "1343.16.0"
make_fw_shim "CoreData"           "A" "System/Library/Frameworks/CoreData.framework/Versions/A/CoreData"             "$LIB_DIR/libOSXFillinsCoreData.dylib"       "1.0.0"   "509.0.0"
make_fw_shim "AVFoundation"       "A" "System/Library/Frameworks/AVFoundation.framework/Versions/A/AVFoundation"     "$LIB_DIR/libOSXFillinsAVFoundation.dylib"   "1.0.0"   "2.0.0"
make_fw_shim "CoreLocation"       "A" "System/Library/Frameworks/CoreLocation.framework/Versions/A/CoreLocation"     "$LIB_DIR/libOSXFillinsCoreLocation.dylib"   "1.0.0"   "1613.5.1"
make_fw_shim "CoreWLAN"           "A" "System/Library/Frameworks/CoreWLAN.framework/Versions/A/CoreWLAN"             "$LIB_DIR/libOSXFillinsCoreWLAN.dylib"       "1.0.0"   "1.0.0"
make_fw_shim "SpriteKit"          "A" "System/Library/Frameworks/SpriteKit.framework/Versions/A/SpriteKit"           "$LIB_DIR/libOSXFillinsSpriteKit.dylib"      "1.0.0"   "1.0.0"
make_fw_shim "SceneKit"           "A" "System/Library/Frameworks/SceneKit.framework/Versions/A/SceneKit"             "$LIB_DIR/libOSXFillinsSceneKit.dylib"       "1.0.0"   "1.0.0"
make_fw_shim "Security"           "A" "System/Library/Frameworks/Security.framework/Versions/A/Security"             "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0"   "57031.1.35"

# CoreBluetooth relocated from IOBluetooth/Frameworks/CoreBluetooth in OS X 10.10!
make_fw_shim "CoreBluetooth"      "A" "System/Library/Frameworks/IOBluetooth.framework/Versions/A/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth" "" "1.0.0" "1.0.0"

# New 10.10 frameworks with compatibility implementations
for fw in LocalAuthentication NotificationCenter; do
    src_lib=""
    if [ "$fw" = "LocalAuthentication" ]; then src_lib="$LIB_DIR/libOSXFillinsLocalAuth.dylib"; fi
    if [ "$fw" = "NotificationCenter" ]; then src_lib="$LIB_DIR/libOSXFillinsNotificationCenter.dylib"; fi
    fw_dir="$OUT_DIR/Frameworks/${fw}.framework/Versions/A"
    mkdir -p "$fw_dir"
    ln -sf "A" "$OUT_DIR/Frameworks/${fw}.framework/Versions/Current"
    ln -sf "Versions/Current/${fw}" "$OUT_DIR/Frameworks/${fw}.framework/${fw}"
    "$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDKROOT" \
        -install_name "/System/Library/Frameworks/${fw}.framework/Versions/A/${fw}" \
        -compatibility_version 1.0.0 -current_version 1.0.0 \
        -reexport_library "$src_lib" \
        -o "$fw_dir/${fw}"
    echo "  [fw shim]  ${fw}.framework -> $(basename "$src_lib")"
done

echo "Done. Shims written to $OUT_DIR"
