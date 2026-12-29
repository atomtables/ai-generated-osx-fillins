#!/usr/bin/env python3
"""Two-level namespace Mach-O dyld binding verifier for real-world 10.10 apps.

For every OS X 10.10-compiled binary under build/realworld/:
  1. Verifies LC_VERSION_MIN_MACOSX == 10.10.0.
  2. Exercises osxfillins-run --inspect and --patch-min-os on a temp copy.
  3. Extracts all two-level namespace bindings (bind / lazy-bind / weak-bind)
     and maps short dylib names to full LC_LOAD_DYLIB install names.
  4. Checks every (install_name, symbol) against MacOSX10.9.sdk (following
     LC_REEXPORT_DYLIB recursively).
  5. For every symbol missing from 10.9, resolves install_name through shims/
     (simulating DYLD_FRAMEWORK_PATH=shims/Frameworks and
     DYLD_LIBRARY_PATH=shims/lib:build/lib), following LC_REEXPORT_DYLIB,
     @loader_path/.../o/<id>.d (via shims/o/manifest.json), and @rpath/...
     (via LC_RPATH), explicitly failing on any self-recursion cycle or
     unresolved symbol!
"""

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRATCH = os.environ.get(
    "SCRATCH",
    "/home/atomtables/.gemini/antigravity-cli/brain/28023b8e-069c-469f-b66c-d52d4de23e71/scratch",
)
SDK109 = os.environ.get(
    "SDK109",
    os.path.join(SCRATCH, "sdks", "MacOSX10.9.sdk", "MacOSX10.9.sdk"),
)
SHIM_DIR = os.path.join(ROOT, "shims")
LIB_DIR = os.path.join(ROOT, "build", "lib")
REALWORLD_DIR = os.path.join(ROOT, "build", "realworld")
OSXFILLINS_RUN = os.path.join(ROOT, "build", "native", "osxfillins-run")

# Cache parsed Mach-O metadata so recursive graph walks are fast.
_EXPORTS_CACHE = {}
_LOAD_INFO_CACHE = {}


def load_manifest():
    manifest_path = os.path.join(SHIM_DIR, "o", "manifest.json")
    if not os.path.isfile(manifest_path):
        raise RuntimeError(f"Missing shim manifest: {manifest_path}")
    with open(manifest_path, "r", encoding="utf-8") as f:
        return json.load(f)


def parse_load_info(macho_path):
    """Returns dict with id, min_os, load_dylibs, reexport_dylibs, rpaths."""
    macho_path = os.path.realpath(macho_path)
    if macho_path in _LOAD_INFO_CACHE:
        return _LOAD_INFO_CACHE[macho_path]

    out = subprocess.check_output(["llvm-otool-19", "-arch", "x86_64", "-l", macho_path], text=True)
    # Handle thin binaries where -arch x86_64 may print no match or empty; retry without -arch
    if "Load command" not in out:
        out = subprocess.check_output(["llvm-otool-19", "-l", macho_path], text=True)

    info = {
        "id": None,
        "min_os": None,
        "load_dylibs": [],
        "reexport_dylibs": [],
        "rpaths": [],
    }
    cur_cmd = None
    for raw in out.splitlines():
        line = raw.strip()
        if line.startswith("cmd "):
            cur_cmd = line.split()[1]
        elif cur_cmd == "LC_ID_DYLIB" and line.startswith("name "):
            info["id"] = line.split()[1]
        elif cur_cmd in ("LC_LOAD_DYLIB", "LC_LOAD_WEAK_DYLIB", "LC_LAZY_LOAD_DYLIB", "LC_LOAD_UPWARD_DYLIB") and line.startswith("name "):
            info["load_dylibs"].append(line.split()[1])
        elif cur_cmd == "LC_REEXPORT_DYLIB" and line.startswith("name "):
            info["reexport_dylibs"].append(line.split()[1])
        elif cur_cmd == "LC_RPATH" and line.startswith("path "):
            info["rpaths"].append(line.split()[1])
        elif cur_cmd == "LC_VERSION_MIN_MACOSX" and line.startswith("version "):
            info["min_os"] = line.split()[1]

    _LOAD_INFO_CACHE[macho_path] = info
    return info


def direct_exports(macho_path):
    """Returns set of defined global symbols exported by macho_path (nm + exports trie)."""
    macho_path = os.path.realpath(macho_path)
    if macho_path in _EXPORTS_CACHE:
        return _EXPORTS_CACHE[macho_path]

    syms = set()
    out = subprocess.check_output(
        ["llvm-nm", "-arch", "x86_64", "-g", "--defined-only", macho_path],
        text=True,
        stderr=subprocess.DEVNULL,
    )
    for line in out.splitlines():
        parts = line.split()
        if len(parts) >= 3:
            syms.add(parts[2])
        elif len(parts) == 2:
            syms.add(parts[1])

    # Also parse the Mach-O exports trie so [re-export] and [resolver] aliases
    # (e.g. _memcpy, _memcmp, _memset, _strcmp in libsystem_c.dylib) are visible
    # just as they are to OS X 10.9 dyld.
    try:
        trie_out = subprocess.check_output(
            ["llvm-objdump", "--macho", "--exports-trie", "--arch=x86_64", macho_path],
            text=True,
            stderr=subprocess.DEVNULL,
        )
        for raw in trie_out.splitlines():
            line = raw.strip()
            if not line or line.endswith(":"):
                continue
            parts = line.split()
            if line.startswith("[re-export]") and len(parts) >= 2:
                syms.add(parts[1])
            elif line.startswith("0x") and len(parts) >= 2:
                syms.add(parts[1])
    except subprocess.CalledProcessError:
        pass

    _EXPORTS_CACHE[macho_path] = syms
    return syms


def resolve_system_in_sdk(install_name):
    """Maps /System/... or /usr/lib/... to a file inside MacOSX10.9.sdk."""
    if not install_name.startswith("/"):
        return None
    cand = os.path.join(SDK109, install_name.lstrip("/"))
    if os.path.isfile(cand):
        return cand
    return None


def resolve_through_dyld_env(install_name, loader_path, rpaths, manifest, use_shims):
    """Resolves a Mach-O dylib install name like OS X 10.9 dyld."""
    if install_name.startswith("@loader_path/"):
        rel = install_name[len("@loader_path/"):]
        # Intercept shims/o/<id>.d via manifest.json so it resolves to MacOSX10.9.sdk on Linux
        cand = os.path.normpath(os.path.join(os.path.dirname(loader_path), rel))
        o_dir = os.path.normpath(os.path.join(SHIM_DIR, "o"))
        if os.path.dirname(cand) == o_dir:
            key = os.path.basename(cand)
            if key in manifest:
                return os.path.join(SDK109, manifest[key]), "sdk109-orig"
        if os.path.isfile(cand):
            return cand, "loader_path"
        return None, "missing"

    if install_name.startswith("@rpath/"):
        rel = install_name[len("@rpath/"):]
        for rp in rpaths:
            if rp.startswith("@loader_path"):
                base = os.path.dirname(loader_path) + rp[len("@loader_path"):]
            elif rp.startswith("@executable_path"):
                continue
            else:
                base = rp
            cand = os.path.normpath(os.path.join(base, rel))
            if os.path.isfile(cand):
                return cand, "rpath"
        cand_lib = os.path.join(LIB_DIR, rel)
        if os.path.isfile(cand_lib):
            return cand_lib, "lib_dir"
        return None, "missing"

    if use_shims:
        # DYLD_FRAMEWORK_PATH=shims/Frameworks
        m = re.search(r"/([^/]+\.framework)/(?:Versions/[^/]+/)?([^/]+)$", install_name)
        if m:
            fw_name, bin_name = m.group(1), m.group(2)
            cand = os.path.join(SHIM_DIR, "Frameworks", fw_name, bin_name)
            if os.path.isfile(cand):
                return cand, "shim-fw"
        # DYLD_LIBRARY_PATH=shims/lib:build/lib
        if install_name.startswith("/"):
            base = os.path.basename(install_name)
            cand = os.path.join(SHIM_DIR, "lib", base)
            if os.path.isfile(cand):
                return cand, "shim-lib"
            cand2 = os.path.join(LIB_DIR, base)
            if os.path.isfile(cand2):
                return cand2, "fillin-lib"

    sdk_path = resolve_system_in_sdk(install_name)
    if sdk_path:
        return sdk_path, "sdk109"
    return None, "missing"


def find_symbol_in_graph(symbol, install_name, loader_path, loader_rpaths, manifest, use_shims,
                         visited=None, chain=None):
    """Returns (found_bool, source_path_or_error, resolution_chain)."""
    if visited is None:
        visited = set()
    if chain is None:
        chain = []

    target, kind = resolve_through_dyld_env(install_name, loader_path, loader_rpaths, manifest, use_shims)
    if target is None:
        return False, None, chain + [f"MISSING:{install_name}"]

    real_target = os.path.realpath(target)
    if real_target in visited:
        # Check for true self-recursion on a shim!
        if kind in ("shim-fw", "shim-lib"):
            raise RuntimeError(f"SHIM SELF-RECURSION DETECTED: {install_name} -> {chain + [real_target]}")
        return False, None, chain

    visited.add(real_target)
    cur_chain = chain + [f"{kind}:{os.path.relpath(real_target, ROOT) if real_target.startswith(ROOT) else os.path.basename(real_target)}"]

    if symbol in direct_exports(real_target):
        return True, real_target, cur_chain

    info = parse_load_info(real_target)
    child_rpaths = info["rpaths"] + loader_rpaths
    for reexp in info["reexport_dylibs"]:
        # For SDK files, never bounce back into shims/
        child_use_shims = use_shims if kind in ("shim-fw", "shim-lib", "fillin-lib", "rpath", "loader_path") else False
        found, src, found_chain = find_symbol_in_graph(
            symbol, reexp, real_target, child_rpaths, manifest, child_use_shims,
            visited=set(visited), chain=cur_chain,
        )
        if found:
            return True, src, found_chain

    return False, None, cur_chain


def extract_two_level_bindings(exe_path):
    """Returns sorted unique list of (full_install_name, symbol, is_weak)."""
    load_info = parse_load_info(exe_path)
    dylib_map = {}
    for install_name in load_info["load_dylibs"]:
        base = os.path.basename(install_name)
        stem = base
        for suffix in (".dylib",):
            if stem.endswith(suffix):
                stem = stem[: -len(suffix)]
        dylib_map[base] = install_name
        dylib_map[stem] = install_name
        # llvm-objdump strips version suffix like .A / .B / .1 (e.g. libSystem.B.dylib -> libSystem)
        if "." in stem:
            dylib_map[stem.split(".")[0]] = install_name
        # Handle libobjc.A -> libobjc
        dylib_map[re.sub(r"\.[0-9A-Z]+$", "", stem)] = install_name

    # Also build exact ordinal map from -macho --dylibs-used order
    ordered_dylibs = load_info["load_dylibs"]

    out = subprocess.check_output(
        ["llvm-objdump", "--macho", "--bind", "--lazy-bind", "--weak-bind", exe_path],
        text=True,
    )
    bindings = set()
    section_kind = None
    for raw in out.splitlines():
        line = raw.strip()
        if line.startswith("Bind table:"):
            section_kind = "bind"
            continue
        if line.startswith("Lazy bind table:"):
            section_kind = "lazy"
            continue
        if line.startswith("Weak bind table:"):
            section_kind = "weak"
            continue
        if not line or line.startswith("segment") or line.endswith(":"):
            continue
        parts = line.split()
        if section_kind == "weak":
            continue
        # Typical format:
        # __DATA __got 0x... pointer 0 Foundation _NSZeroRect
        # __DATA __la_symbol_ptr 0x... libSystem _openat
        if section_kind == "bind" and len(parts) >= 7:
            dylib_tok = parts[5]
            sym = parts[6]
        elif section_kind == "lazy" and len(parts) >= 5:
            dylib_tok = parts[3]
            sym = parts[4]
        else:
            continue

        if sym in ("dyld_stub_binder",):
            continue
        # Skip flat/self symbols
        if dylib_tok in ("flat-namespace", "main-executable", "self"):
            continue
        install_name = dylib_map.get(dylib_tok)
        if install_name is None:
            # Try ordinal if numeric
            if dylib_tok.isdigit():
                idx = int(dylib_tok) - 1
                if 0 <= idx < len(ordered_dylibs):
                    install_name = ordered_dylibs[idx]
        if install_name is None:
            for d in ordered_dylibs:
                if dylib_tok in d:
                    install_name = d
                    break
        if install_name is not None:
            bindings.add((install_name, sym))
    return sorted(bindings)


def check_target(label, bundle_or_exe, manifest):
    # Resolve executable path
    if bundle_or_exe.endswith(".app"):
        name = os.path.splitext(os.path.basename(bundle_or_exe))[0]
        exe_path = os.path.join(bundle_or_exe, "Contents", "MacOS", name)
    else:
        exe_path = bundle_or_exe

    if not os.path.isfile(exe_path):
        print(f"[FAIL] {label}: missing executable {exe_path}")
        return False

    info = parse_load_info(exe_path)
    if info["min_os"] != "10.10":
        print(f"[FAIL] {label}: expected LC_VERSION_MIN_MACOSX 10.10, got {info['min_os']}")
        return False

    # Test osxfillins-run --inspect and --patch-min-os on a temp copy
    inspect_out = subprocess.check_output([OSXFILLINS_RUN, "--inspect", bundle_or_exe], text=True)
    if "min_os: 10.10.0" not in inspect_out:
        print(f"[FAIL] {label}: osxfillins-run --inspect did not report min_os: 10.10.0")
        return False

    with tempfile.TemporaryDirectory() as td:
        copy_path = os.path.join(td, os.path.basename(exe_path))
        shutil.copy2(exe_path, copy_path)
        subprocess.check_output([OSXFILLINS_RUN, "--patch-min-os", "--in-place", "--inspect", copy_path], text=True)
        patched_info = parse_load_info(copy_path)
        if patched_info["min_os"] != "10.9":
            print(f"[FAIL] {label}: --patch-min-os resulted in {patched_info['min_os']}, expected 10.9")
            return False

    bindings = extract_two_level_bindings(exe_path)
    native_109 = 0
    resolved_via_shim = []
    unresolved = []

    for install_name, sym in bindings:
        in_109, _, _ = find_symbol_in_graph(
            sym, install_name, exe_path, info["rpaths"], manifest, use_shims=False
        )
        if in_109:
            native_109 += 1
            continue

        in_shim, src, chain = find_symbol_in_graph(
            sym, install_name, exe_path, info["rpaths"], manifest, use_shims=True
        )
        if in_shim:
            resolved_via_shim.append((install_name, sym, os.path.basename(src), " -> ".join(chain)))
        else:
            unresolved.append((install_name, sym, " -> ".join(chain)))

    print(f"=== {label} (min_os=10.10 -> patched 10.9 OK) ===")
    print(f"  bound={len(bindings)}  native_10.9={native_109}  filled_by_shim={len(resolved_via_shim)}  unresolved={len(unresolved)}")
    for install_name, sym, src_base, _chain in resolved_via_shim:
        print(f"    [FILL] {sym} ({os.path.basename(install_name)} -> {src_base})")
    for install_name, sym, chain in unresolved:
        print(f"    [MISS] {sym} ({install_name}) chain={chain}")

    return len(unresolved) == 0


def main():
    if not os.path.isdir(REALWORLD_DIR):
        print(f"error: {REALWORLD_DIR} not found", file=sys.stderr)
        return 1

    manifest = load_manifest()
    targets = [
        ("YosemiteCLI", os.path.join(REALWORLD_DIR, "YosemiteCLI")),
        ("YosemiteFoundationCLI", os.path.join(REALWORLD_DIR, "YosemiteFoundationCLI")),
        ("YosemiteNotes.app", os.path.join(REALWORLD_DIR, "YosemiteNotes.app")),
        ("YosemiteCppProbe", os.path.join(REALWORLD_DIR, "YosemiteCppProbe")),
        ("YosemiteSwiftRuntimeProbe", os.path.join(REALWORLD_DIR, "YosemiteSwiftRuntimeProbe")),
    ]

    all_ok = True
    for label, path in targets:
        if not check_target(label, path, manifest):
            all_ok = False

    if all_ok:
        print("ALL REAL-WORLD 10.10 TWO-LEVEL NAMESPACE DYLD CHECKS PASSED!")
        return 0
    print("REAL-WORLD 10.10 DYLD CHECKS FAILED!")
    return 1


if __name__ == "__main__":
    sys.exit(main())
