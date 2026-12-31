#!/usr/bin/env bash
set -euo pipefail

# Native OS X 10.9 Mavericks (Xcode 5 / Command Line Tools) build, proxy-shim
# generator, and native C unit test runner for OSXFillins.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT_DIR"

SDK109="${SDKROOT:-$(xcrun --sdk macosx10.9 --show-sdk-path 2>/dev/null || xcrun --show-sdk-path)}"
if [ ! -d "$SDK109/System/Library/Frameworks" ]; then
    echo "error: OS X 10.9 SDK not found (SDK109='$SDK109')" >&2
    exit 1
fi

echo "Building OSXFillins natively on OS X 10.9 using SDK: $SDK109"

COMMON_C="-arch x86_64 -isysroot $SDK109 -mmacosx-version-min=10.9 -std=gnu99 -Wall -Wextra -Werror=implicit-function-declaration -ISources/OSXFillinsCommon"
COMMON_M="-arch x86_64 -isysroot $SDK109 -mmacosx-version-min=10.9 -fobjc-arc -Wall -Wextra -Werror=implicit-function-declaration -ISources/OSXFillinsCommon"

rm -rf build/obj build/lib build/native
mkdir -p build/obj/System build/obj/CF build/obj/Foundation build/obj/AppKit build/obj/SwiftSupport build/obj/Umbrella build/lib build/native

echo "[1/6] Building libOSXFillinsSystem.dylib ..."
clang $COMMON_C -ISources/OSXFillinsSystem -c Sources/OSXFillinsCommon/ATRuntimeSupport.c -o build/obj/System/ATRuntimeSupport.o
for f in Sources/OSXFillinsSystem/*.c; do
    clang $COMMON_C -ISources/OSXFillinsSystem -c "$f" -o "build/obj/System/$(basename "$f" .c).o"
done
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsSystem.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/System/*.o -lobjc -o build/lib/libOSXFillinsSystem.dylib

echo "[2/6] Building libOSXFillinsCoreFoundation.dylib ..."
for f in Sources/OSXFillinsCoreFoundation/*.c; do
    clang $COMMON_C -ISources/OSXFillinsCoreFoundation -c "$f" -o "build/obj/CF/$(basename "$f" .c).o"
done
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsCoreFoundation.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CF/*.o \
    -framework CoreFoundation -framework CoreServices -framework ApplicationServices \
    -framework CoreGraphics -framework CoreText -framework ImageIO -framework Security \
    -o build/lib/libOSXFillinsCoreFoundation.dylib

echo "[3/6] Building libOSXFillinsFoundation.dylib ..."
clang $COMMON_C -c Sources/OSXFillinsCommon/ATRuntimeSupport.c -o build/obj/Foundation/ATRuntimeSupport.o
clang $COMMON_M -c Sources/OSXFillinsCommon/ATRuntimeObjCSupport.m -o build/obj/Foundation/ATRuntimeObjCSupport.o
for f in Sources/OSXFillinsFoundation/*.m; do
    clang $COMMON_M -ISources/OSXFillinsFoundation -c "$f" -o "build/obj/Foundation/$(basename "$f" .m).o"
done
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsFoundation.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/Foundation/*.o -lobjc -framework Foundation -framework CoreFoundation -framework CoreServices \
    -o build/lib/libOSXFillinsFoundation.dylib

echo "[4/6] Building libOSXFillinsAppKit.dylib ..."
for f in Sources/OSXFillinsAppKit/*.m; do
    clang $COMMON_M -ISources/OSXFillinsFoundation -ISources/OSXFillinsAppKit -c "$f" -o "build/obj/AppKit/$(basename "$f" .m).o"
done
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsAppKit.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/AppKit/*.o build/obj/Foundation/ATRuntimeSupport.o build/obj/Foundation/ATRuntimeObjCSupport.o \
    build/lib/libOSXFillinsFoundation.dylib -lobjc -framework Foundation -framework AppKit -framework QuartzCore \
    -o build/lib/libOSXFillinsAppKit.dylib

echo "[5/6] Building secondary framework dylibs, SwiftSupport, umbrella, and 23 proxy shims ..."
build_fw() {
    local name="$1"; shift
    local dir="$1"; shift
    mkdir -p "build/obj/$name"
    for f in "$dir"/*.m; do
        clang $COMMON_M -I"$dir" -c "$f" -o "build/obj/$name/$(basename "$f" .m).o"
    done
    clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
        -install_name "@rpath/libOSXFillins${name}.dylib" -compatibility_version 1.0.0 -current_version 1.0.0 \
        "build/obj/$name"/*.o -lobjc -framework Foundation "$@" \
        -o "build/lib/libOSXFillins${name}.dylib"
}
build_fw CoreData Sources/OSXFillinsCoreData -framework CoreData
build_fw AVFoundation Sources/OSXFillinsAVFoundation -framework AVFoundation
mkdir -p build/obj/CoreMedia
clang $COMMON_C -ISources/OSXFillinsCoreMedia -c Sources/OSXFillinsCoreMedia/ATCoreMediaCompatibility.c -o build/obj/CoreMedia/ATCoreMediaCompatibility.o
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsCoreMedia.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CoreMedia/*.o -framework CoreFoundation -framework CoreMedia \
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
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsCoreVideo.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CoreVideo/*.o -framework CoreFoundation -framework CoreVideo \
    -o build/lib/libOSXFillinsCoreVideo.dylib

mkdir -p build/obj/Accelerate
clang $COMMON_C -ISources/OSXFillinsAccelerate -c Sources/OSXFillinsAccelerate/ATAccelerateVImageCompatibility.c -o build/obj/Accelerate/ATAccelerateVImageCompatibility.o
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsAccelerate.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/Accelerate/*.o -framework Accelerate -lm \
    -o build/lib/libOSXFillinsAccelerate.dylib

mkdir -p build/obj/AudioToolbox
clang $COMMON_C -ISources/OSXFillinsAudioToolbox -c Sources/OSXFillinsAudioToolbox/ATAudioToolboxCompatibility.c -o build/obj/AudioToolbox/ATAudioToolboxCompatibility.o
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsAudioToolbox.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/AudioToolbox/*.o -framework AudioToolbox \
    -o build/lib/libOSXFillinsAudioToolbox.dylib

mkdir -p build/obj/CFNetwork
clang $COMMON_C -ISources/OSXFillinsCFNetwork -c Sources/OSXFillinsCFNetwork/ATCFNetworkCompatibility.c -o build/obj/CFNetwork/ATCFNetworkCompatibility.o
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsCFNetwork.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/CFNetwork/*.o -framework Foundation \
    -Wl,-reexported_symbols_list,"$ROOT_DIR/Sources/OSXFillinsCFNetwork/CFNetworkReexports.exp" \
    -o build/lib/libOSXFillinsCFNetwork.dylib

clang $COMMON_C -ISources/OSXFillinsSwiftSupport -c Sources/OSXFillinsSwiftSupport/ATSwiftCompilerRT.c -o build/obj/SwiftSupport/ATSwiftCompilerRT.o
clang $COMMON_C -ISources/OSXFillinsSwiftSupport -c Sources/OSXFillinsSwiftSupport/ATLibCppTimeGetStorage.c -o build/obj/SwiftSupport/ATLibCppTimeGetStorage.o
clang $COMMON_M -ISources/OSXFillinsSwiftSupport -c Sources/OSXFillinsSwiftSupport/ATSwiftSupport.m -o build/obj/SwiftSupport/ATSwiftSupport.o
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillinsSwiftSupport.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    build/obj/SwiftSupport/*.o build/obj/System/ATRuntimeSupport.o \
    build/lib/libOSXFillinsSystem.dylib -lobjc -framework Foundation \
    -o build/lib/libOSXFillinsSwiftSupport.dylib

clang $COMMON_M -c Sources/OSXFillins/ATOSXFillinsUmbrella.m -o build/obj/Umbrella/ATOSXFillinsUmbrella.o
clang -arch x86_64 -isysroot "$SDK109" -mmacosx-version-min=10.9 -dynamiclib \
    -install_name @rpath/libOSXFillins.dylib -compatibility_version 1.0.0 -current_version 1.0.0 \
    -Wl,-rpath,@loader_path \
    build/obj/Umbrella/ATOSXFillinsUmbrella.o \
    -Wl,-reexport_library,build/lib/libOSXFillinsSystem.dylib \
    -Wl,-reexport_library,build/lib/libOSXFillinsCoreFoundation.dylib \
    -Wl,-reexport_library,build/lib/libOSXFillinsFoundation.dylib \
    -Wl,-reexport_library,build/lib/libOSXFillinsAppKit.dylib \
    -Wl,-reexport_library,build/lib/libOSXFillinsSwiftSupport.dylib \
    -lobjc -framework Foundation -framework CoreFoundation -framework CoreGraphics -framework CoreText \
    -o build/lib/libOSXFillins.dylib

clang $COMMON_C Tools/osxfillins-run/osxfillins_macho.c Tools/osxfillins-run/main.c \
    -o build/lib/osxfillins-run

SDKROOT="$SDK109" LD64=ld OTOOL=otool LIB_DIR="$ROOT_DIR/build/lib" OUT_DIR="$ROOT_DIR/shims" \
    bash Tools/build-shims.sh

echo "[6/6] Running native OS X 10.9 C & launcher tests ..."
clang $COMMON_C -ISources/OSXFillinsSystem -ISources/OSXFillinsSwiftSupport \
    Tests/NativeTests/test_system_c.c \
    build/lib/libOSXFillinsSystem.dylib build/lib/libOSXFillinsSwiftSupport.dylib \
    -Wl,-rpath,"$ROOT_DIR/build/lib" \
    -lm -lpthread -o build/native/test_system_c
(unset DYLD_INSERT_LIBRARIES DYLD_FORCE_FLAT_NAMESPACE; ./build/native/test_system_c)

clang $COMMON_C -ITools/osxfillins-run \
    Tests/NativeTests/test_osxfillins_run.c \
    Tools/osxfillins-run/osxfillins_macho.c \
    -o build/native/test_osxfillins_run
(unset DYLD_INSERT_LIBRARIES DYLD_FORCE_FLAT_NAMESPACE; ./build/native/test_osxfillins_run ./build/lib/osxfillins-run)

clang $COMMON_C -ISources/OSXFillinsAccelerate \
    Tests/NativeTests/test_vimage_ypcbcr.c \
    build/lib/libOSXFillinsAccelerate.dylib \
    -Wl,-rpath,"$ROOT_DIR/build/lib" \
    -framework Accelerate -lm -o build/native/test_vimage_ypcbcr
(unset DYLD_INSERT_LIBRARIES DYLD_FORCE_FLAT_NAMESPACE; ./build/native/test_vimage_ypcbcr)

echo ""
echo "OS X 10.9 BUILD & NATIVE TESTS COMPLETE!"
echo "Next steps:"
echo "  1. Run the full Xcode 5 XCTest suite:"
echo "       xcodebuild -project OSXFillins.xcodeproj -scheme OSXFillins test"
echo "  2. Run OS X 10.10 apps via osxfillins-run:"
echo "       ./build/lib/osxfillins-run --patch-min-os --shims-dir ./shims --lib-dir ./build/lib /path/to/10.10-App.app"
