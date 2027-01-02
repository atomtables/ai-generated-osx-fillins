#!/bin/bash

#  build_proxy_shims.sh
#  OSXFillins
#
#  Created by Adithiya Venkatakrishnan on 31/12/2026.
#  Copyright (c) 2026 atomtables. All rights reserved.
set -euo pipefail

ROOT_DIR="${SRCROOT}"
LIB_DIR="${BUILT_PRODUCTS_DIR}"
OUT_DIR="${SRCROOT}/shims"
PATCH_SCRIPT="${SRCROOT}/Tools/patch_shim_paths.py"

LD64="$(xcrun --find ld)"
OTOOL="$(xcrun --find otool)"
PYTHON="$(command -v python3 || command -v python)"

if [ ! -d "${SDKROOT}/System/Library/Frameworks" ]; then
    echo "error: OS X 10.9 SDK not found at SDKROOT='${SDKROOT}'" >&2
    exit 1
fi

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR/o" "$OUT_DIR/lib" "$OUT_DIR/Frameworks"

MANIFEST_TMP="$OUT_DIR/o/.manifest_entries"
: > "$MANIFEST_TMP"

# Symlink all built libOSXFillins*.dylib files into shims/lib/ for @rpath resolution
for dylib in "$LIB_DIR"/libOSXFillins*.dylib; do
    [ -f "$dylib" ] || continue
    ln -sf "$dylib" "$OUT_DIR/lib/$(basename "$dylib")"
done

record_manifest() {
    printf '%s\t%s\n' "$1" "$2" >> "$MANIFEST_TMP"
}

get_install_name() {
    "$OTOOL" -D "$1" | awk '!/:/ && /^[[:space:]]*[\/@]/ {print $1; exit}'
}

make_lib_shim() {
    local shim_name="$1" short_id="$2" orig_rel="$3"
    local fillin_dylib="$4" compat_ver="$5" curr_ver="$6" umbrella="${7:-}"

    ln -sf "/${orig_rel}" "$OUT_DIR/o/${short_id}.d"
    record_manifest "${short_id}.d" "$orig_rel"

    local orig_install_name
    orig_install_name="$(get_install_name "$SDKROOT/$orig_rel")"

    local extra=()
    [ -n "$umbrella" ] && extra+=("-umbrella" "$umbrella")
    if [ -n "$fillin_dylib" ]; then
        local _old_ifs="$IFS"; IFS=','
        for _flib in $fillin_dylib; do
            [ -n "$_flib" ] && [ -f "$_flib" ] && extra+=("-reexport_library" "$_flib")
        done
        IFS="$_old_ifs"
    fi

    "$LD64" -dylib -arch x86_64 -macosx_version_min 10.9 -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_${short_id}" \
        -rpath "@loader_path" \
        -compatibility_version "$compat_ver" -current_version "$curr_ver" \
        -reexport_library "$SDKROOT/$orig_rel" \
        ${extra[@]+"${extra[@]}"} \
        -o "$OUT_DIR/lib/$shim_name"

    "$PYTHON" "$PATCH_SCRIPT" \
        "$OUT_DIR/lib/$shim_name" \
        "$orig_install_name" \
        "@loader_path/../o/${short_id}.d"
}

make_fw_shim() {
    local fw_name="$1" short_id="$2" version_letter="$3" orig_rel="$4"
    local fillin_dylib="$5" compat_ver="$6" curr_ver="$7" umbrella="${8:-}"

    local fw_dir="$OUT_DIR/Frameworks/${fw_name}.framework/Versions/${version_letter}"
    mkdir -p "$fw_dir"
    ln -sf "$version_letter" "$OUT_DIR/Frameworks/${fw_name}.framework/Versions/Current"
    ln -sf "Versions/Current/${fw_name}" "$OUT_DIR/Frameworks/${fw_name}.framework/${fw_name}"

    ln -sf "/${orig_rel}" "$OUT_DIR/o/${short_id}.d"
    record_manifest "${short_id}.d" "$orig_rel"

    local orig_install_name
    orig_install_name="$(get_install_name "$SDKROOT/$orig_rel")"

    local extra=()
    [ -n "$umbrella" ] && extra+=("-umbrella" "$umbrella")
    if [ -n "$fillin_dylib" ]; then
        local _old_ifs="$IFS"; IFS=','
        for _flib in $fillin_dylib; do
            [ -n "$_flib" ] && [ -f "$_flib" ] && extra+=("-reexport_library" "$_flib")
        done
        IFS="$_old_ifs"
    fi

    "$LD64" -dylib -arch x86_64 -macosx_version_min 10.9 -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_${short_id}" \
        -rpath "@loader_path/../../../../lib" \
        -compatibility_version "$compat_ver" -current_version "$curr_ver" \
        -reexport_library "$SDKROOT/$orig_rel" \
        ${extra[@]+"${extra[@]}"} \
        -o "$fw_dir/${fw_name}"

    "$PYTHON" "$PATCH_SCRIPT" \
        "$fw_dir/${fw_name}" \
        "$orig_install_name" \
        "@loader_path/../../../../o/${short_id}.d"
}

echo "Building OSXFillins proxy shims in $OUT_DIR ..."

# Library shims
make_lib_shim "libSystem.B.dylib"            "sys" "usr/lib/libSystem.B.dylib"        "$LIB_DIR/libOSXFillinsSystem.dylib"       "1.0.0" "1213.0.0"
make_lib_shim "libsystem_coreservices.dylib" "c"   "usr/lib/system/libsystem_c.dylib" ""                                         "1.0.0" "9.0.0" "System"
make_lib_shim "libobjc.A.dylib"              "obj" "usr/lib/libobjc.A.dylib"          "$LIB_DIR/libOSXFillinsSystem.dylib"       "1.0.0" "228.0.0"
make_lib_shim "libc++.1.dylib"               "cxx" "usr/lib/libc++.1.dylib"           "$LIB_DIR/libOSXFillinsSwiftSupport.dylib" "1.0.0" "120.0.0"

if [ -f "$LIB_DIR/libOSXFillinsFoundation.dylib" ]; then
    "$LD64" -dylib -arch x86_64 -macosx_version_min 10.9 -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_ext" \
        -rpath "@loader_path" \
        -compatibility_version 1.0.0 -current_version 1.0.0 \
        -reexport_library "$LIB_DIR/libOSXFillinsFoundation.dylib" \
        -o "$OUT_DIR/lib/libextension.dylib"
fi

# Framework shims
make_fw_shim "CoreFoundation"    "cf"   "A" "System/Library/Frameworks/CoreFoundation.framework/Versions/A/CoreFoundation" "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "150.0.0" "1151.16.0"
make_fw_shim "CoreServices"      "cs"   "A" "System/Library/Frameworks/CoreServices.framework/Versions/A/CoreServices"     "$LIB_DIR/libOSXFillinsCoreFoundation.dylib,$LIB_DIR/libOSXFillinsFoundation.dylib" "1.0.0" "62.0.0"
make_fw_shim "CoreText"          "ct"   "A" "System/Library/Frameworks/CoreText.framework/Versions/A/CoreText"             "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0" "1.0.0"
make_fw_shim "CoreGraphics"      "cg"   "A" "System/Library/Frameworks/CoreGraphics.framework/Versions/A/CoreGraphics"     "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "64.0.0" "600.0.0"
make_fw_shim "ImageIO"           "iio"  "A" "System/Library/Frameworks/ImageIO.framework/Versions/A/ImageIO"               "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0" "1.0.0"
make_fw_shim "QuartzCore"        "qc"   "A" "System/Library/Frameworks/QuartzCore.framework/Versions/A/QuartzCore"         "$LIB_DIR/libOSXFillinsAppKit.dylib"         "1.2.0" "1.10.0"
make_fw_shim "Foundation"        "fnd"  "C" "System/Library/Frameworks/Foundation.framework/Versions/C/Foundation"         "$LIB_DIR/libOSXFillinsFoundation.dylib"     "300.0.0" "1151.16.0"
make_fw_shim "AppKit"            "ak"   "C" "System/Library/Frameworks/AppKit.framework/Versions/C/AppKit"                 "$LIB_DIR/libOSXFillinsAppKit.dylib"         "45.0.0" "1343.16.0"
make_fw_shim "CoreData"          "cd"   "A" "System/Library/Frameworks/CoreData.framework/Versions/A/CoreData"             "$LIB_DIR/libOSXFillinsCoreData.dylib"       "1.0.0" "509.0.0"
make_fw_shim "CoreMedia"         "cm"   "A" "System/Library/Frameworks/CoreMedia.framework/Versions/A/CoreMedia"           "$LIB_DIR/libOSXFillinsCoreMedia.dylib"      "1.0.0" "1.0.0"
make_fw_shim "CoreVideo"         "cv"   "A" "System/Library/Frameworks/CoreVideo.framework/Versions/A/CoreVideo"           "$LIB_DIR/libOSXFillinsCoreVideo.dylib"      "1.2.0" "1.8.0"
make_fw_shim "Accelerate"        "acc"  "A" "System/Library/Frameworks/Accelerate.framework/Versions/A/Accelerate"         "$LIB_DIR/libOSXFillinsAccelerate.dylib"     "1.0.0" "4.0.0"
make_fw_shim "ApplicationServices" "aps" "A" "System/Library/Frameworks/ApplicationServices.framework/Versions/A/ApplicationServices"         "$LIB_DIR/libOSXFillinsApplicationServices.dylib"     "1.0.0" "4.0.0"
make_fw_shim "AudioToolbox"      "atb"  "A" "System/Library/Frameworks/AudioToolbox.framework/Versions/A/AudioToolbox"     "$LIB_DIR/libOSXFillinsAudioToolbox.dylib"   "1.0.0" "492.0.0"
make_fw_shim "CFNetwork"         "cfn"  "A" "System/Library/Frameworks/CFNetwork.framework/Versions/A/CFNetwork"           "$LIB_DIR/libOSXFillinsCoreFoundation.dylib,$LIB_DIR/libOSXFillinsCFNetwork.dylib" "1.0.0" "720.0.4"
make_fw_shim "MediaLibrary"      "ml"   "A" "System/Library/Frameworks/MediaLibrary.framework/Versions/A/MediaLibrary"     "$LIB_DIR/libOSXFillinsMediaLibrary.dylib"   "1.0.0" "1.0.0"
make_fw_shim "iLifeMediaBrowser" "ilmb" "A" "System/Library/PrivateFrameworks/iLifeMediaBrowser.framework/Versions/A/iLifeMediaBrowser" "$LIB_DIR/libOSXFillinsMediaLibrary.dylib" "1.0.0" "675.0.0"
make_fw_shim "AVFoundation"      "avf"  "A" "System/Library/Frameworks/AVFoundation.framework/Versions/A/AVFoundation"     "$LIB_DIR/libOSXFillinsAVFoundation.dylib"   "1.0.0" "2.0.0"
make_fw_shim "CoreLocation"      "cl"   "A" "System/Library/Frameworks/CoreLocation.framework/Versions/A/CoreLocation"     "$LIB_DIR/libOSXFillinsCoreLocation.dylib"   "1.0.0" "1613.5.1"
make_fw_shim "CoreWLAN"          "cw"   "A" "System/Library/Frameworks/CoreWLAN.framework/Versions/A/CoreWLAN"             "$LIB_DIR/libOSXFillinsCoreWLAN.dylib"       "1.0.0" "1.0.0"
make_fw_shim "SpriteKit"         "sk"   "A" "System/Library/Frameworks/SpriteKit.framework/Versions/A/SpriteKit"           "$LIB_DIR/libOSXFillinsSpriteKit.dylib"      "1.0.0" "1.0.0"
make_fw_shim "SceneKit"          "scn"  "A" "System/Library/Frameworks/SceneKit.framework/Versions/A/SceneKit"             "$LIB_DIR/libOSXFillinsSceneKit.dylib"       "1.0.0" "1.0.0"
make_fw_shim "Security"          "sec"  "A" "System/Library/Frameworks/Security.framework/Versions/A/Security"             "$LIB_DIR/libOSXFillinsCoreFoundation.dylib" "1.0.0" "57031.1.35"
make_fw_shim "CoreBluetooth"     "cb"   "A" "System/Library/Frameworks/IOBluetooth.framework/Versions/A/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth" "" "1.0.0" "1.0.0" "IOBluetooth"

# New 10.10 frameworks
for fw in LocalAuthentication NotificationCenter PlugInKit; do
    case "$fw" in
        LocalAuthentication) src_lib="$LIB_DIR/libOSXFillinsLocalAuth.dylib" ;;
        NotificationCenter)  src_lib="$LIB_DIR/libOSXFillinsNotificationCenter.dylib" ;;
        PlugInKit)           src_lib="$LIB_DIR/libOSXFillinsPlugInKit.dylib" ;;
    esac
    fw_dir="$OUT_DIR/Frameworks/${fw}.framework/Versions/A"
    mkdir -p "$fw_dir"
    ln -sf "A" "$OUT_DIR/Frameworks/${fw}.framework/Versions/Current"
    ln -sf "Versions/Current/${fw}" "$OUT_DIR/Frameworks/${fw}.framework/${fw}"
    "$LD64" -dylib -arch x86_64 -macosx_version_min 10.9 -syslibroot "$SDKROOT" \
        -install_name "@loader_path/osxfillins_shim_${fw}" \
        -rpath "@loader_path/../../../../lib" \
        -compatibility_version 1.0.0 -current_version 1.0.0 \
        -reexport_library "$src_lib" \
        -o "$fw_dir/${fw}"
done

# Emit shims/o/manifest.json
"$PYTHON" - "$MANIFEST_TMP" "$OUT_DIR/o/manifest.json" <<'PY'
import json, sys
mapping = {}
with open(sys.argv[1], "r") as f:
    for line in f:
        line = line.strip()
        if line:
            k, v = line.split("\t", 1)
            mapping[k] = v
with open(sys.argv[2], "w") as f:
    json.dump(mapping, f, indent=2, sort_keys=True)
    f.write("\n")
PY
rm -f "$MANIFEST_TMP"

# Mirror shims/lib/ without libc++.1.dylib
mkdir -p "$OUT_DIR/lib-no-cxx"
for entry in "$OUT_DIR/lib"/*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    base="$(basename "$entry")"
    [ "$base" = "libc++.1.dylib" ] && continue
    ln -sf "../lib/$base" "$OUT_DIR/lib-no-cxx/$base"
done

echo "Done. Shims written to $OUT_DIR"