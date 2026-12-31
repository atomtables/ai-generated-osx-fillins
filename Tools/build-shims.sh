#!/usr/bin/env bash
set -euo pipefail

# Builds two-level namespace Mach-O proxy framework and library shims for OS X 10.9.
# Works natively on both OS X 10.9 Mavericks (Xcode 5 ld, otool, Python 2.7/3)
# and Linux cross-compilation hosts (ld64.lld-19, llvm-otool-19, python3).
#
# To avoid DYLD_FRAMEWORK_PATH / DYLD_LIBRARY_PATH self-recursion traps on real
# OS X 10.9 dyld:
#   1. shims/o/<short_id>.d symlinks to the real OS X 10.9 system binary (e.g.
#      /System/Library/Frameworks/Foundation.framework/Versions/C/Foundation).
#   2. Tools/patch_shim_paths.py rewrites each shim's LC_LOAD_DYLIB and
#      LC_REEXPORT_DYLIB entries (never LC_ID_DYLIB) from the system install name
#      to @loader_path/../o/<short_id>.d (lib shims) or
#      @loader_path/../../../../o/<short_id>.d (framework shims).
#   3. shims/lib/ contains symlinks to libOSXFillins*.dylib and shims embed
#      LC_RPATH entries pointing to shims/lib/ so @rpath/libOSXFillins*.dylib
#      resolves cleanly without manual DYLD_LIBRARY_PATH guesswork.
#   4. shims/o/manifest.json maps each <short_id>.d to its relative 10.9 SDK path
#      so Linux cross-verification (Tools/verify_dyld_resolution.py) can resolve
#      the exact same shim graph against MacOSX10.9.sdk.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

SDKROOT="${SDKROOT:-}"
if [ -z "$SDKROOT" ] && command -v xcrun >/dev/null 2>&1; then
    SDKROOT="$(xcrun --sdk macosx10.9 --show-sdk-path 2>/dev/null || xcrun --show-sdk-path 2>/dev/null || true)"
fi
if [ -z "$SDKROOT" ]; then
    echo "error: set SDKROOT to a MacOSX10.9.sdk directory" >&2
    exit 1
fi

if [ -z "${LD64:-}" ]; then
    if command -v ld64.lld-19 >/dev/null 2>&1; then
        LD64="ld64.lld-19"
    else
        LD64="ld"
    fi
fi

if [ -z "${OTOOL:-}" ]; then
    if command -v llvm-otool-19 >/dev/null 2>&1; then
        OTOOL="llvm-otool-19"
    else
        OTOOL="otool"
    fi
fi

if [ -z "${PYTHON:-}" ]; then
    if command -v python3 >/dev/null 2>&1; then
        PYTHON="python3"
    else
        PYTHON="python"
    fi
fi

# ld64.lld uses -platform_version; Apple Xcode 5 ld uses -macosx_version_min.
case "$LD64" in
    *lld*)
        LD_MIN_VER_FLAGS=(-platform_version macos 10.9 10.9)
        ;;
    *)
        LD_MIN_VER_FLAGS=(-macosx_version_min 10.9)
        ;;
esac

OUT_DIR="${OUT_DIR:-$ROOT_DIR/shims}"
LIB_DIR="${LIB_DIR:-$ROOT_DIR/build/lib}"
ORIG_ROOT="${ORIG_ROOT:-}"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/o" "$OUT_DIR/lib" "$OUT_DIR/Frameworks"

MANIFEST_TMP="$OUT_DIR/o/.manifest_entries"
: > "$MANIFEST_TMP"

# Symlink all built libOSXFillins*.dylib files into shims/lib/ for @rpath resolution
if [ -d "$LIB_DIR" ]; then
    for dylib in "$LIB_DIR"/libOSXFillins*.dylib; do
        [ -f "$dylib" ] || continue
        ln -sf "$dylib" "$OUT_DIR/lib/$(basename "$dylib")"
    done
fi

record_manifest() {
    local short_id="$1"
    local orig_rel="$2"
    printf '%s\t%s\n' "$short_id" "$orig_rel" >> "$MANIFEST_TMP"
}

get_install_name() {
    local sdk_bin="$1"
    "$OTOOL" -D "$sdk_bin" | awk '!/:/ && /^[[:space:]]*[\/@]/ {print $1; exit}'
}

make_lib_shim() {
    local shim_name="$1"
    local short_id="$2"
    local orig_rel="$3"
    local install_name="$4"
    local fillin_dylib="$5"
    local compat_ver="$6"
    local curr_ver="$7"
    local umbrella="${8:-}"

    local link_target="/${orig_rel}"
    if [ -n "$ORIG_ROOT" ]; then
        link_target="${ORIG_ROOT}/${orig_rel}"
    fi
    ln -sf "$link_target" "$OUT_DIR/o/${short_id}.d"
    record_manifest "${short_id}.d" "$orig_rel"

    local orig_install_name
    orig_install_name="$(get_install_name "$SDKROOT/$orig_rel")"

    local extra=()
    if [ -n "$umbrella" ]; then
        extra+=("-umbrella" "$umbrella")
    fi
    if [ -n "$fillin_dylib" ]; then
        local _old_ifs="$IFS"
        IFS=','
        for _flib in $fillin_dylib; do
            if [ -n "$_flib" ] && [ -f "$_flib" ]; then
                extra+=("-reexport_library" "$_flib")
            fi
        done
        IFS="$_old_ifs"
    fi

    "$LD64" -dylib -arch x86_64 "${LD_MIN_VER_FLAGS[@]}" -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_${short_id}" \
        -rpath "@loader_path" \
        -compatibility_version "$compat_ver" -current_version "$curr_ver" \
        -reexport_library "$SDKROOT/$orig_rel" \
        ${extra[@]+"${extra[@]}"} \
        -o "$OUT_DIR/lib/$shim_name"

    "$PYTHON" "$SCRIPT_DIR/patch_shim_paths.py" \
        "$OUT_DIR/lib/$shim_name" \
        "$orig_install_name" \
        "@loader_path/../o/${short_id}.d"

    echo "  [lib shim] $shim_name -> @loader_path/../o/${short_id}.d ($orig_rel)"
}

make_fw_shim() {
    local fw_name="$1"
    local short_id="$2"
    local version_letter="$3"
    local orig_rel="$4"
    local fillin_dylib="$5"
    local compat_ver="$6"
    local curr_ver="$7"
    local umbrella="${8:-}"

    local fw_dir="$OUT_DIR/Frameworks/${fw_name}.framework/Versions/${version_letter}"
    mkdir -p "$fw_dir"
    ln -sf "$version_letter" "$OUT_DIR/Frameworks/${fw_name}.framework/Versions/Current"
    ln -sf "Versions/Current/${fw_name}" "$OUT_DIR/Frameworks/${fw_name}.framework/${fw_name}"

    local link_target="/${orig_rel}"
    if [ -n "$ORIG_ROOT" ]; then
        link_target="${ORIG_ROOT}/${orig_rel}"
    fi
    ln -sf "$link_target" "$OUT_DIR/o/${short_id}.d"
    record_manifest "${short_id}.d" "$orig_rel"

    local orig_install_name
    orig_install_name="$(get_install_name "$SDKROOT/$orig_rel")"

    local extra=()
    if [ -n "$umbrella" ]; then
        extra+=("-umbrella" "$umbrella")
    fi
    if [ -n "$fillin_dylib" ]; then
        local _old_ifs="$IFS"
        IFS=','
        for _flib in $fillin_dylib; do
            if [ -n "$_flib" ] && [ -f "$_flib" ]; then
                extra+=("-reexport_library" "$_flib")
            fi
        done
        IFS="$_old_ifs"
    fi

    "$LD64" -dylib -arch x86_64 "${LD_MIN_VER_FLAGS[@]}" -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_${short_id}" \
        -rpath "@loader_path/../../../../lib" \
        -compatibility_version "$compat_ver" -current_version "$curr_ver" \
        -reexport_library "$SDKROOT/$orig_rel" \
        ${extra[@]+"${extra[@]}"} \
        -o "$fw_dir/${fw_name}"

    "$PYTHON" "$SCRIPT_DIR/patch_shim_paths.py" \
        "$fw_dir/${fw_name}" \
        "$orig_install_name" \
        "@loader_path/../../../../o/${short_id}.d"

    echo "  [fw shim]  ${fw_name}.framework -> @loader_path/../../../../o/${short_id}.d ($orig_rel)"
}

echo "Building OSXFillins two-level namespace proxy shims in $OUT_DIR ..."

# System / C / C++ / ObjC / relocated 10.10 libraries
make_lib_shim "libSystem.B.dylib" "sys" \
    "usr/lib/libSystem.B.dylib" \
    "/usr/lib/libSystem.B.dylib" \
    "$LIB_DIR/libOSXFillinsSystem.dylib" \
    "1.0.0" "1213.0.0"

make_lib_shim "libsystem_coreservices.dylib" "c" \
    "usr/lib/system/libsystem_c.dylib" \
    "/usr/lib/system/libsystem_coreservices.dylib" \
    "" \
    "1.0.0" "9.0.0" \
    "System"

make_lib_shim "libobjc.A.dylib" "obj" \
    "usr/lib/libobjc.A.dylib" \
    "/usr/lib/libobjc.A.dylib" \
    "$LIB_DIR/libOSXFillinsSystem.dylib" \
    "1.0.0" "228.0.0"

make_lib_shim "libc++.1.dylib" "cxx" \
    "usr/lib/libc++.1.dylib" \
    "/usr/lib/libc++.1.dylib" \
    "$LIB_DIR/libOSXFillinsSwiftSupport.dylib" \
    "1.0.0" "120.0.0"

# libextension.dylib (new in 10.10; hosts NSExtensionItem / NSItemProvider)
if [ -f "$LIB_DIR/libOSXFillinsFoundation.dylib" ]; then
    "$LD64" -dylib -arch x86_64 "${LD_MIN_VER_FLAGS[@]}" -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_ext" \
        -rpath "@loader_path" \
        -compatibility_version 1.0.0 -current_version 1.0.0 \
        -reexport_library "$LIB_DIR/libOSXFillinsFoundation.dylib" \
        -o "$OUT_DIR/lib/libextension.dylib"
    echo "  [lib shim] libextension.dylib -> libOSXFillinsFoundation.dylib"
fi

# Framework shims (including CoreServices/CoreText/CoreGraphics/ImageIO/QuartzCore)
make_fw_shim "CoreFoundation" "cf"   "A" "System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation" "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "150.0.0" "1151.16.0"
make_fw_shim "CoreServices"   "cs"   "A" "System/Library/Frameworks/CoreServices.framework/Versions/A/CoreServices"     "$LIB_DIR/libOSXFillinsCoreFoundation.dylib,$LIB_DIR/libOSXFillinsFoundation.dylib" "1.0.0"   "62.0.0"
make_fw_shim "CoreText"       "ct"   "A" "System/Library/Frameworks/CoreText.framework/Versions/A/CoreText"             "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0"   "1.0.0"
make_fw_shim "CoreGraphics"   "cg"   "A" "System/Library/Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics"     "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "64.0.0"  "600.0.0"
make_fw_shim "ImageIO"        "iio"  "A" "System/Library/Frameworks/ImageIO.framework/Versions/A/ImageIO"               "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0"   "1.0.0"
make_fw_shim "QuartzCore"     "qc"   "A" "System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore"         "$LIB_DIR/libOSXFillinsAppKit.dylib"         "1.2.0"   "1.10.0"
make_fw_shim "Foundation"     "fnd"  "C" "System/Library/Frameworks/Foundation.framework/Versions/C/Foundation"         "$LIB_DIR/libOSXFillinsFoundation.dylib"     "300.0.0" "1151.16.0"
make_fw_shim "AppKit"         "ak"   "C" "System/Library/Frameworks/AppKit.framework/Versions/C/AppKit"                 "$LIB_DIR/libOSXFillinsAppKit.dylib"         "45.0.0"  "1343.16.0"
make_fw_shim "CoreData"       "cd"   "A" "System/Library/Frameworks/CoreData.framework/Versions/A/CoreData"             "$LIB_DIR/libOSXFillinsCoreData.dylib"       "1.0.0"   "509.0.0"
make_fw_shim "CoreMedia"      "cm"   "A" "System/Library/Frameworks/CoreMedia.framework/Versions/A/CoreMedia"           "$LIB_DIR/libOSXFillinsCoreMedia.dylib"      "1.0.0"   "1.0.0"
make_fw_shim "CoreVideo"      "cv"   "A" "System/Library/Frameworks/CoreVideo.framework/Versions/A/CoreVideo"           "$LIB_DIR/libOSXFillinsCoreVideo.dylib"      "1.2.0"   "1.8.0"
make_fw_shim "Accelerate"     "acc"  "A" "System/Library/Frameworks/Accelerate.framework/Versions/A/Accelerate"         "$LIB_DIR/libOSXFillinsAccelerate.dylib"     "1.0.0"   "4.0.0"
make_fw_shim "AudioToolbox"   "atb"  "A" "System/Library/Frameworks/AudioToolbox.framework/Versions/A/AudioToolbox"     "$LIB_DIR/libOSXFillinsAudioToolbox.dylib"   "1.0.0"   "492.0.0"
make_fw_shim "CFNetwork"      "cfn"  "A" "System/Library/Frameworks/CFNetwork.framework/Versions/A/CFNetwork"           "$LIB_DIR/libOSXFillinsCoreFoundation.dylib,$LIB_DIR/libOSXFillinsCFNetwork.dylib" "1.0.0"   "720.0.4"
make_fw_shim "MediaLibrary"   "ml"   "A" "System/Library/Frameworks/MediaLibrary.framework/Versions/A/MediaLibrary"     "$LIB_DIR/libOSXFillinsMediaLibrary.dylib"   "1.0.0"   "1.0.0"
make_fw_shim "iLifeMediaBrowser" "ilmb" "A" "System/Library/PrivateFrameworks/iLifeMediaBrowser.framework/Versions/A/iLifeMediaBrowser" "$LIB_DIR/libOSXFillinsMediaLibrary.dylib" "1.0.0" "675.0.0"
make_fw_shim "AVFoundation"   "avf"  "A" "System/Library/Frameworks/AVFoundation.framework/Versions/A/AVFoundation"     "$LIB_DIR/libOSXFillinsAVFoundation.dylib"   "1.0.0"   "2.0.0"
make_fw_shim "CoreLocation"   "cl"   "A" "System/Library/Frameworks/CoreLocation.framework/Versions/A/CoreLocation"     "$LIB_DIR/libOSXFillinsCoreLocation.dylib"   "1.0.0"   "1613.5.1"
make_fw_shim "CoreWLAN"       "cw"   "A" "System/Library/Frameworks/CoreWLAN.framework/Versions/A/CoreWLAN"             "$LIB_DIR/libOSXFillinsCoreWLAN.dylib"       "1.0.0"   "1.0.0"
make_fw_shim "SpriteKit"      "sk"   "A" "System/Library/Frameworks/SpriteKit.framework/Versions/A/SpriteKit"           "$LIB_DIR/libOSXFillinsSpriteKit.dylib"      "1.0.0"   "1.0.0"
make_fw_shim "SceneKit"       "scn"  "A" "System/Library/Frameworks/SceneKit.framework/Versions/A/SceneKit"             "$LIB_DIR/libOSXFillinsSceneKit.dylib"       "1.0.0"   "1.0.0"
make_fw_shim "Security"       "sec"  "A" "System/Library/Frameworks/Security.framework/Versions/A/Security"             "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0"   "57031.1.35"

# CoreBluetooth relocated from IOBluetooth/Frameworks/CoreBluetooth in OS X 10.10
make_fw_shim "CoreBluetooth"  "cb"   "A" "System/Library/Frameworks/IOBluetooth.framework/Versions/A/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth" "" "1.0.0" "1.0.0" "IOBluetooth"

# New 10.10 frameworks with compatibility implementations
for fw in LocalAuthentication NotificationCenter PlugInKit; do
    src_lib=""
    if [ "$fw" = "LocalAuthentication" ]; then src_lib="$LIB_DIR/libOSXFillinsLocalAuth.dylib"; fi
    if [ "$fw" = "NotificationCenter" ]; then src_lib="$LIB_DIR/libOSXFillinsNotificationCenter.dylib"; fi
    if [ "$fw" = "PlugInKit" ]; then src_lib="$LIB_DIR/libOSXFillinsPlugInKit.dylib"; fi
    fw_dir="$OUT_DIR/Frameworks/${fw}.framework/Versions/A"
    mkdir -p "$fw_dir"
    ln -sf "A" "$OUT_DIR/Frameworks/${fw}.framework/Versions/Current"
    ln -sf "Versions/Current/${fw}" "$OUT_DIR/Frameworks/${fw}.framework/${fw}"
    "$LD64" -dylib -arch x86_64 "${LD_MIN_VER_FLAGS[@]}" -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_${fw}" \
        -rpath "@loader_path/../../../../lib" \
        -compatibility_version 1.0.0 -current_version 1.0.0 \
        -reexport_library "$src_lib" \
        -o "$fw_dir/${fw}"
    echo "  [fw shim]  ${fw}.framework -> $(basename "$src_lib")"
done

# Emit JSON manifest mapping shims/o/<id>.d -> relative path inside MacOSX10.9.sdk
"$PYTHON" - "$MANIFEST_TMP" "$OUT_DIR/o/manifest.json" <<'PY'
import json, sys
mapping = {}
with open(sys.argv[1], "r") as f:
    for line in f:
        line = line.strip()
        if not line:
            continue
        k, v = line.split("\t", 1)
        mapping[k] = v
with open(sys.argv[2], "w") as f:
    json.dump(mapping, f, indent=2, sort_keys=True)
    f.write("\n")
PY
rm -f "$MANIFEST_TMP"

# Mirror shims/lib/ without libc++.1.dylib so non-C++/non-Swift apps do not
# hijack private framework libc++.1.dylib copies (e.g. WebKit/JavaScriptCore).
mkdir -p "$OUT_DIR/lib-no-cxx"
for entry in "$OUT_DIR/lib"/*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    base="$(basename "$entry")"
    if [ "$base" = "libc++.1.dylib" ]; then
        continue
    fi
    ln -sf "../lib/$base" "$OUT_DIR/lib-no-cxx/$base"
done

echo "Done. Shims written to $OUT_DIR"
