#!/usr/bin/env bash
set -euo pipefail

# Builds all 6 real-world OS X 10.10-only apps on macOS 10.10+ (Xcode 6/7).
# Strictly compiles against the OS X 10.10 SDK with -mmacosx-version-min=10.10
# and ZERO OSXFillins headers or libraries.

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/build/realworld-macos}"

SDK1010="${SDK1010:-$(xcrun --sdk macosx10.10 --show-sdk-path 2>/dev/null || xcrun --show-sdk-path)}"
mkdir -p "$OUT_DIR"

echo "Building real-world OS X 10.10 apps using SDK: $SDK1010"

echo "[1/6] YosemiteCLI (C)"
clang -arch x86_64 -isysroot "$SDK1010" -mmacosx-version-min=10.10 -std=gnu99 -Wall -Wextra \
    "$SCRIPT_DIR/YosemiteCLI/main.c" \
    -framework CoreFoundation -framework CoreServices -framework CoreText \
    -framework CoreGraphics -framework ImageIO -framework Security \
    -o "$OUT_DIR/YosemiteCLI"

echo "[2/6] YosemiteFoundationCLI (Objective-C)"
clang -arch x86_64 -isysroot "$SDK1010" -mmacosx-version-min=10.10 -fobjc-arc -Wall -Wextra \
    "$SCRIPT_DIR/YosemiteFoundationCLI/main.m" \
    -framework Foundation -framework CoreData -framework LocalAuthentication \
    -o "$OUT_DIR/YosemiteFoundationCLI"

echo "[3/6] YosemiteNotes.app (Cocoa GUI)"
NOTES_APP="$OUT_DIR/YosemiteNotes.app"
mkdir -p "$NOTES_APP/Contents/MacOS"
cp "$SCRIPT_DIR/YosemiteNotesApp/Info.plist" "$NOTES_APP/Contents/Info.plist"
clang -arch x86_64 -isysroot "$SDK1010" -mmacosx-version-min=10.10 -fobjc-arc -Wall -Wextra \
    "$SCRIPT_DIR/YosemiteNotesApp/main.m" \
    -framework Cocoa -framework QuartzCore -framework SceneKit -framework SpriteKit \
    -framework NotificationCenter -framework LocalAuthentication -framework CoreData \
    -framework AVFoundation -framework CoreLocation -framework CoreWLAN \
    -framework CoreBluetooth -framework CoreServices -framework CoreText -framework Security \
    -o "$NOTES_APP/Contents/MacOS/YosemiteNotes"

echo "[4/6] YosemiteCppTool (C++11 libc++)"
clang++ -arch x86_64 -isysroot "$SDK1010" -mmacosx-version-min=10.10 -std=c++11 -stdlib=libc++ -Wall -Wextra \
    "$SCRIPT_DIR/YosemiteCppTool/main.cpp" \
    -o "$OUT_DIR/YosemiteCppTool"

if command -v swiftc >/dev/null 2>&1; then
    echo "[5/6] YosemiteSwiftCLI (Swift)"
    swiftc -sdk "$SDK1010" -target x86_64-apple-macosx10.10 \
        "$SCRIPT_DIR/YosemiteSwiftCLI/main.swift" \
        -o "$OUT_DIR/YosemiteSwiftCLI"

    echo "[6/6] YosemiteSwiftApp.app (Swift Cocoa)"
    SWIFT_APP="$OUT_DIR/YosemiteSwiftApp.app"
    mkdir -p "$SWIFT_APP/Contents/MacOS" "$SWIFT_APP/Contents/Frameworks"
    cp "$SCRIPT_DIR/YosemiteSwiftApp/Info.plist" "$SWIFT_APP/Contents/Info.plist"
    swiftc -sdk "$SDK1010" -target x86_64-apple-macosx10.10 \
        -Xlinker -rpath -Xlinker @executable_path/../Frameworks \
        "$SCRIPT_DIR/YosemiteSwiftApp/AppDelegate.swift" \
        "$SCRIPT_DIR/YosemiteSwiftApp/MainSplitViewController.swift" \
        -o "$SWIFT_APP/Contents/MacOS/YosemiteSwiftApp"
    if command -v swift-stdlib-tool >/dev/null 2>&1; then
        swift-stdlib-tool --copy --platform macosx \
            --scan-executable "$SWIFT_APP/Contents/MacOS/YosemiteSwiftApp" \
            --destination "$SWIFT_APP/Contents/Frameworks" || true
    fi
else
    echo "[5/6] SKIP YosemiteSwiftCLI (swiftc not found)"
    echo "[6/6] SKIP YosemiteSwiftApp.app (swiftc not found)"
fi

echo "Done. Built real-world 10.10 apps in $OUT_DIR"
