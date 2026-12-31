#!/usr/bin/env bash
set -euo pipefail

# End-to-end Linux cross-compilation, Mach-O linking, XCTest compile-check,
# native Linux unit test runner, and verification pipeline for OSXFillins.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT_DIR"

SCRATCH="${SCRATCH:-/home/atomtables/.gemini/antigravity-cli/brain/28023b8e-069c-469f-b66c-d52d4de23e71/scratch}"
SDK109="${SDKROOT:-$SCRATCH/sdks/MacOSX10.9.sdk/MacOSX10.9.sdk}"
LD64="${LD64:-ld64.lld-19}"

if [ ! -d "$SDK109/System/Library/Frameworks" ]; then
    echo "error: MacOSX10.9.sdk not found at $SDK109" >&2
    exit 1
fi

COMMON_C="-target x86_64-apple-darwin13 -isysroot $SDK109 -mmacosx-version-min=10.9 -std=gnu99 -Wall -Wextra -Werror=implicit-function-declaration -ISources/OSXFillinsCommon"
COMMON_M="-target x86_64-apple-darwin13 -isysroot $SDK109 -mmacosx-version-min=10.9 -fobjc-arc -fobjc-runtime=macosx-10.9 -Wall -Wextra -Werror=implicit-function-declaration -Werror=objc-protocol-method-implementation -ISources/OSXFillinsCommon"

rm -rf build/obj build/lib build/native
mkdir -p build/obj/System build/obj/CF build/obj/Foundation build/obj/AppKit build/obj/SwiftSupport build/obj/Umbrella build/lib build/native

echo "[1/7] Building libOSXFillinsSystem.dylib ..."
clang $COMMON_C -ISources/OSXFillinsSystem -c Sources/OSXFillinsCommon/ATRuntimeSupport.c -o build/obj/System/ATRuntimeSupport.o
for f in Sources/OSXFillinsSystem/*.c; do
    clang $COMMON_C -ISources/OSXFillinsSystem -c "$f" -o "build/obj/System/$(basename "$f" .c).o"
done
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsSystem.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/System/*.o -lSystem -lobjc -o build/lib/libOSXFillinsSystem.dylib

echo "[2/7] Building libOSXFillinsCoreFoundation.dylib ..."
for f in Sources/OSXFillinsCoreFoundation/*.c; do
    clang $COMMON_C -ISources/OSXFillinsCoreFoundation -c "$f" -o "build/obj/CF/$(basename "$f" .c).o"
done
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsCoreFoundation.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CF/*.o -lSystem \
    -framework CoreFoundation -framework CoreServices -framework ApplicationServices \
    -framework CoreGraphics -framework CoreText -framework ImageIO -framework Security \
    -o build/lib/libOSXFillinsCoreFoundation.dylib

echo "[3/7] Building libOSXFillinsFoundation.dylib ..."
clang $COMMON_C -c Sources/OSXFillinsCommon/ATRuntimeSupport.c -o build/obj/Foundation/ATRuntimeSupport.o
clang $COMMON_M -c Sources/OSXFillinsCommon/ATRuntimeObjCSupport.m -o build/obj/Foundation/ATRuntimeObjCSupport.o
for f in Sources/OSXFillinsFoundation/*.m; do
    clang $COMMON_M -ISources/OSXFillinsFoundation -c "$f" -o "build/obj/Foundation/$(basename "$f" .m).o"
done
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsFoundation.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/Foundation/*.o -lSystem -lobjc -framework Foundation -framework CoreFoundation -framework CoreServices \
    -o build/lib/libOSXFillinsFoundation.dylib

echo "[4/7] Building libOSXFillinsAppKit.dylib ..."
for f in Sources/OSXFillinsAppKit/*.m; do
    clang $COMMON_M -ISources/OSXFillinsFoundation -ISources/OSXFillinsAppKit -c "$f" -o "build/obj/AppKit/$(basename "$f" .m).o"
done
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsAppKit.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/AppKit/*.o build/obj/Foundation/ATRuntimeSupport.o build/obj/Foundation/ATRuntimeObjCSupport.o \
    build/lib/libOSXFillinsFoundation.dylib -lSystem -lobjc -framework Foundation -framework AppKit -framework QuartzCore \
    -o build/lib/libOSXFillinsAppKit.dylib

echo "[5/7] Building secondary framework dylibs, SwiftSupport, and umbrella ..."
build_fw() {
    local name="$1"; shift
    local dir="$1"; shift
    mkdir -p "build/obj/$name"
    for f in "$dir"/*.m; do
        clang $COMMON_M -I"$dir" -c "$f" -o "build/obj/$name/$(basename "$f" .m).o"
    done
    "$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
        -install_name "@rpath/libOSXFillins${name}.dylib" -compatibility_version 1.0.0 -current_version 1.0.0 \
        "build/obj/$name"/*.o -lSystem -lobjc -framework Foundation "$@" \
        -o "build/lib/libOSXFillins${name}.dylib"
}
build_fw CoreData Sources/OSXFillinsCoreData -framework CoreData
build_fw AVFoundation Sources/OSXFillinsAVFoundation -framework AVFoundation
mkdir -p build/obj/CoreMedia
clang $COMMON_C -ISources/OSXFillinsCoreMedia -c Sources/OSXFillinsCoreMedia/ATCoreMediaCompatibility.c -o build/obj/CoreMedia/ATCoreMediaCompatibility.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsCoreMedia.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CoreMedia/*.o -lSystem -framework CoreFoundation -framework CoreMedia \
    -o build/lib/libOSXFillinsCoreMedia.dylib
build_fw CoreLocation Sources/OSXFillinsCoreLocation -framework CoreLocation
build_fw CoreWLAN Sources/OSXFillinsCoreWLAN -framework CoreWLAN
build_fw SpriteKit Sources/OSXFillinsSpriteKit -framework SpriteKit -framework CoreGraphics
build_fw SceneKit Sources/OSXFillinsSceneKit -framework SceneKit -framework QuartzCore
build_fw LocalAuth Sources/OSXFillinsLocalAuth
build_fw NotificationCenter Sources/OSXFillinsNotificationCenter -framework AppKit
build_fw PlugInKit Sources/OSXFillinsPlugInKit
build_fw MediaLibrary Sources/OSXFillinsMediaLibrary

mkdir -p build/obj/CoreVideo
clang $COMMON_C -ISources/OSXFillinsCoreVideo -c Sources/OSXFillinsCoreVideo/ATCoreVideoCompatibility.c -o build/obj/CoreVideo/ATCoreVideoCompatibility.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsCoreVideo.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CoreVideo/*.o -lSystem -framework CoreFoundation -framework CoreVideo \
    -o build/lib/libOSXFillinsCoreVideo.dylib

mkdir -p build/obj/Accelerate
clang $COMMON_C -ISources/OSXFillinsAccelerate -c Sources/OSXFillinsAccelerate/ATAccelerateVImageCompatibility.c -o build/obj/Accelerate/ATAccelerateVImageCompatibility.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsAccelerate.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/Accelerate/*.o -lSystem -framework Accelerate \
    -o build/lib/libOSXFillinsAccelerate.dylib

mkdir -p build/obj/AudioToolbox
clang $COMMON_C -ISources/OSXFillinsAudioToolbox -c Sources/OSXFillinsAudioToolbox/ATAudioToolboxCompatibility.c -o build/obj/AudioToolbox/ATAudioToolboxCompatibility.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsAudioToolbox.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/AudioToolbox/*.o -lSystem -framework AudioToolbox \
    -o build/lib/libOSXFillinsAudioToolbox.dylib

mkdir -p build/obj/CFNetwork
clang $COMMON_C -ISources/OSXFillinsCFNetwork -c Sources/OSXFillinsCFNetwork/ATCFNetworkCompatibility.c -o build/obj/CFNetwork/ATCFNetworkCompatibility.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsCFNetwork.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CFNetwork/*.o -lSystem -framework Foundation \
    -reexported_symbols_list "$ROOT_DIR/Sources/OSXFillinsCFNetwork/CFNetworkReexports.exp" \
    -o build/lib/libOSXFillinsCFNetwork.dylib

clang $COMMON_C -ISources/OSXFillinsSwiftSupport -c Sources/OSXFillinsSwiftSupport/ATSwiftCompilerRT.c -o build/obj/SwiftSupport/ATSwiftCompilerRT.o
clang $COMMON_C -ISources/OSXFillinsSwiftSupport -c Sources/OSXFillinsSwiftSupport/ATLibCppTimeGetStorage.c -o build/obj/SwiftSupport/ATLibCppTimeGetStorage.o
clang $COMMON_M -ISources/OSXFillinsSwiftSupport -c Sources/OSXFillinsSwiftSupport/ATSwiftSupport.m -o build/obj/SwiftSupport/ATSwiftSupport.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillinsSwiftSupport.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/SwiftSupport/*.o build/obj/System/ATRuntimeSupport.o \
    build/lib/libOSXFillinsSystem.dylib -lSystem -lobjc -framework Foundation \
    -o build/lib/libOSXFillinsSwiftSupport.dylib

clang $COMMON_M -c Sources/OSXFillins/ATOSXFillinsUmbrella.m -o build/obj/Umbrella/ATOSXFillinsUmbrella.o
"$LD64" -dylib -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    -install_name @rpath/libOSXFillins.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/Umbrella/ATOSXFillinsUmbrella.o \
    -reexport_library build/lib/libOSXFillinsSystem.dylib \
    -reexport_library build/lib/libOSXFillinsCoreFoundation.dylib \
    -reexport_library build/lib/libOSXFillinsFoundation.dylib \
    -reexport_library build/lib/libOSXFillinsAppKit.dylib \
    -reexport_library build/lib/libOSXFillinsSwiftSupport.dylib \
    -lSystem -lobjc -framework Foundation -framework CoreFoundation -framework CoreGraphics -framework CoreText \
    -o build/lib/libOSXFillins.dylib

# Build two-level namespace proxy shims
SDKROOT="$SDK109" LD64="$LD64" LIB_DIR="$ROOT_DIR/build/lib" OUT_DIR="$ROOT_DIR/shims" bash Tools/build-shims.sh

echo "[6/7] Building osxfillins-run (native + Mach-O) and running native unit tests ..."
clang -std=gnu99 -Wall -Wextra -Werror \
    Tools/osxfillins-run/osxfillins_macho.c Tools/osxfillins-run/main.c \
    -o build/native/osxfillins-run
clang $COMMON_C Tools/osxfillins-run/osxfillins_macho.c -c -o build/obj/Umbrella/osxfillins_macho.o
clang $COMMON_C Tools/osxfillins-run/main.c -c -o build/obj/Umbrella/osxfillins_run_main.o
"$LD64" -arch x86_64 -platform_version macos 10.9 10.9 -syslibroot "$SDK109" \
    build/obj/Umbrella/osxfillins_macho.o build/obj/Umbrella/osxfillins_run_main.o \
    -lSystem -o build/lib/osxfillins-run

if [ -f Tests/NativeTests/test_system_c.c ]; then
    clang -std=gnu99 -Wall -Wextra -Werror \
        -ISources/OSXFillinsCommon -ISources/OSXFillinsSystem -ISources/OSXFillinsSwiftSupport \
        Tests/NativeTests/test_system_c.c \
        Sources/OSXFillinsCommon/ATRuntimeSupport.c \
        Sources/OSXFillinsSystem/ATQoSCompatibility.c \
        Sources/OSXFillinsSystem/ATPosixAtCompatibility.c \
        Sources/OSXFillinsSystem/ATCommonCryptoAndXattrCompatibility.c \
        Sources/OSXFillinsSystem/ATTraceActivityCompatibility.c \
        Sources/OSXFillinsSystem/ATMachOSwapAndSimdCompatibility.c \
        Sources/OSXFillinsSwiftSupport/ATSwiftCompilerRT.c \
        -lm -lpthread -o build/native/test_system_c
    ./build/native/test_system_c
fi

if [ -f Tests/NativeTests/test_osxfillins_run.c ]; then
    clang -std=gnu99 -Wall -Wextra -Werror -ITools/osxfillins-run \
        Tests/NativeTests/test_osxfillins_run.c \
        Tools/osxfillins-run/osxfillins_macho.c \
        -o build/native/test_osxfillins_run
    ./build/native/test_osxfillins_run ./build/native/osxfillins-run
fi

echo "[7/7] Compile-verifying XCTest suite, Mach-O exports, and project.pbxproj ..."
if [ -f "$SCRATCH/xctest_stub/XCTest/XCTest.h" ]; then
    XCTEST_INC="-I$SCRATCH/xctest_stub -ISources/OSXFillins -ISources/OSXFillinsCommon -ISources/OSXFillinsSystem -ISources/OSXFillinsCoreFoundation -ISources/OSXFillinsFoundation -ISources/OSXFillinsAppKit -ISources/OSXFillinsCoreData -ISources/OSXFillinsAVFoundation -ISources/OSXFillinsCoreLocation -ISources/OSXFillinsCoreWLAN -ISources/OSXFillinsSpriteKit -ISources/OSXFillinsSceneKit -ISources/OSXFillinsLocalAuth -ISources/OSXFillinsNotificationCenter -ISources/OSXFillinsSwiftSupport"
    for f in Tests/OSXFillinsTests/*.m; do
        clang $COMMON_M $XCTEST_INC -fsyntax-only "$f"
    done
    echo "[PASS] All XCTest files compile-verified against MacOSX10.9.sdk"
fi

python3 Tools/verify_exports.py
python3 Tools/validate_pbxproj.py

SDK1010="${SDK1010:-$SCRATCH/sdks/MacOSX10.10.sdk/MacOSX10.10.sdk}"
if [ -d "$SDK1010/System/Library/Frameworks" ]; then
    echo "[8/8] Building real-world OS X 10.10 apps (strictly MacOSX10.10.sdk) & verifying dyld bindings ..."
    rm -rf build/realworld
    mkdir -p build/realworld/YosemiteNotes.app/Contents/MacOS

    RW_C="-target x86_64-apple-darwin14 -isysroot $SDK1010 -mmacosx-version-min=10.10 -std=gnu99 -Wall -Wextra"
    RW_M="-target x86_64-apple-darwin14 -isysroot $SDK1010 -mmacosx-version-min=10.10 -fobjc-arc -Wall -Wextra"

    clang $RW_C -c Tests/RealWorldApps/YosemiteCLI/main.c -o build/realworld/YosemiteCLI.o
    "$LD64" -arch x86_64 -platform_version macos 10.10 10.10 -syslibroot "$SDK1010" \
        build/realworld/YosemiteCLI.o -lSystem \
        -framework CoreFoundation -framework CoreServices -framework CoreText \
        -framework CoreGraphics -framework ImageIO -framework Security \
        -o build/realworld/YosemiteCLI

    clang $RW_M -c Tests/RealWorldApps/YosemiteFoundationCLI/main.m -o build/realworld/YosemiteFoundationCLI.o
    "$LD64" -arch x86_64 -platform_version macos 10.10 10.10 -syslibroot "$SDK1010" \
        build/realworld/YosemiteFoundationCLI.o -lSystem -lobjc \
        -framework Foundation -framework CoreData -framework LocalAuthentication \
        -o build/realworld/YosemiteFoundationCLI

    cp Tests/RealWorldApps/YosemiteNotesApp/Info.plist build/realworld/YosemiteNotes.app/Contents/Info.plist
    clang $RW_M -c Tests/RealWorldApps/YosemiteNotesApp/main.m -o build/realworld/YosemiteNotes.o
    "$LD64" -arch x86_64 -platform_version macos 10.10 10.10 -syslibroot "$SDK1010" \
        build/realworld/YosemiteNotes.o -lSystem -lobjc \
        -framework Cocoa -framework QuartzCore -framework SceneKit -framework SpriteKit \
        -framework NotificationCenter -framework LocalAuthentication -framework CoreData \
        -framework AVFoundation -framework CoreLocation -framework CoreWLAN \
        -framework CoreBluetooth -framework CoreServices -framework CoreText -framework Security \
        -o build/realworld/YosemiteNotes.app/Contents/MacOS/YosemiteNotes

    clang $RW_C -c Tests/RealWorldApps/YosemiteCppTool/libcpp_abi_probe.c -o build/realworld/YosemiteCppProbe.o
    "$LD64" -arch x86_64 -platform_version macos 10.10 10.10 -syslibroot "$SDK1010" \
        build/realworld/YosemiteCppProbe.o -lSystem -lc++ \
        -o build/realworld/YosemiteCppProbe

    clang $RW_M -c Tests/RealWorldApps/YosemiteSwiftApp/swift_runtime_probe.m -o build/realworld/YosemiteSwiftRuntimeProbe.o
    "$LD64" -arch x86_64 -platform_version macos 10.10 10.10 -syslibroot "$SDK1010" \
        -rpath @executable_path/../Frameworks \
        build/realworld/YosemiteSwiftRuntimeProbe.o -lSystem -lobjc -lc++ \
        -framework Cocoa -framework CoreServices -framework Security -framework LocalAuthentication \
        -o build/realworld/YosemiteSwiftRuntimeProbe

    SCRATCH="$SCRATCH" SDK109="$SDK109" python3 Tools/verify_dyld_resolution.py
else
    echo "[8/8] SKIP real-world 10.10 app verification (MacOSX10.10.sdk not found at $SDK1010)"
fi

echo "BUILD & VERIFICATION COMPLETE."
