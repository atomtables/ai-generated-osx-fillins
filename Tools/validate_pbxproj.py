#!/usr/bin/env python3
"""Validates Xcode 5 OSXFillins.xcodeproj/project.pbxproj integrity."""

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PBXPROJ = os.path.join(ROOT, "OSXFillins.xcodeproj", "project.pbxproj")

def main():
    text = open(PBXPROJ, "r", encoding="utf-8").read()
    errors = []

    # 1. Brace balance
    depth = 0
    for ch in text:
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth < 0:
                errors.append("Unbalanced closing brace '}' in project.pbxproj")
                break
    if depth != 0:
        errors.append(f"Unbalanced braces in project.pbxproj (final depth={depth})")

    # 2. Xcode 5 compatibility checks
    for needle in [
        "objectVersion = 46;",
        'compatibilityVersion = "Xcode 3.2";',
        "MACOSX_DEPLOYMENT_TARGET = 10.9;",
        "SDKROOT = macosx10.9;",
    ]:
        if needle not in text:
            errors.append(f"Missing required Xcode 5 setting: {needle}")

    # 3. Every PBXBuildFile fileRef must exist in PBXFileReference section
    file_refs = set(re.findall(r"^\s*([0-9A-F]{24})\s*/\*.*?\*/\s*=\s*\{isa = PBXFileReference;", text, re.M))
    build_refs = re.findall(r"isa = PBXBuildFile;\s*fileRef = ([0-9A-F]{24})", text)
    for ref in build_refs:
        if ref not in file_refs:
            errors.append(f"PBXBuildFile references missing PBXFileReference {ref}")

    # 4. Every non-product source/header PBXFileReference path should resolve on disk
    for m in re.finditer(r"^\s*([0-9A-F]{24})\s*/\*.*?\*/\s*=\s*\{isa = PBXFileReference;[^}]*\};", text, re.M):
        line = m.group(0)
        if "sourceTree = BUILT_PRODUCTS_DIR" in line or "sourceTree = SDKROOT" in line or "sourceTree = DEVELOPER_DIR" in line:
            continue
        pm = re.search(r"path = ([^;]+);", line)
        if pm:
            p = pm.group(1).strip('"')
            full = os.path.join(ROOT, p)
            if not os.path.exists(full):
                errors.append(f"Missing file on disk for PBXFileReference: {p}")

    # 5. Every Sources/*.{h,m,c} and Tests/OSXFillinsTests/*.m must appear in project.pbxproj
    for base_dir in ["Sources", "Tests/OSXFillinsTests"]:
        for root, _, files in os.walk(os.path.join(ROOT, base_dir)):
            for fn in sorted(files):
                if fn.endswith((".h", ".m", ".c")):
                    if fn not in text:
                        errors.append(f"File not registered in project.pbxproj: {os.path.relpath(os.path.join(root, fn), ROOT)}")

    # 6. Every xcscheme BlueprintIdentifier must exist as a PBXNativeTarget ID
    target_ids = set(re.findall(r"^\s*([0-9A-F]{24})\s*/\*.*?\*/\s*=\s*\{\s*isa = PBXNativeTarget;", text, re.M))
    schemes_dir = os.path.join(ROOT, "OSXFillins.xcodeproj", "xcshareddata", "xcschemes")
    scheme_refs = 0
    if os.path.isdir(schemes_dir):
        for fn in sorted(os.listdir(schemes_dir)):
            if not fn.endswith(".xcscheme"):
                continue
            scheme_path = os.path.join(schemes_dir, fn)
            scheme_text = open(scheme_path, "r", encoding="utf-8").read()
            for bid in re.findall(r'BlueprintIdentifier="([0-9A-F]{24})"', scheme_text):
                scheme_refs += 1
                if bid not in target_ids:
                    errors.append(f"Scheme {fn} BlueprintIdentifier {bid} not found in PBXNativeTarget section")

    # 7. Ensure no space-separated quoted items inside OpenStep (...) arrays
    if re.search(r'"\s+"', text):
        errors.append("Found space-separated quoted array items (missing commas) in project.pbxproj")

    if errors:
        print(f"FAIL ({len(errors)} issues):")
        for e in errors:
            print(f"  - {e}")
        sys.exit(1)
    print(f"PASS: project.pbxproj valid ({len(file_refs)} file refs, {len(build_refs)} build refs, {len(target_ids)} targets, {scheme_refs} scheme refs, Xcode 5 compatible)")

if __name__ == "__main__":
    main()
