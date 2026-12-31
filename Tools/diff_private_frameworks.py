#!/usr/bin/env python3
"""Diffs /System/Library/PrivateFrameworks between MacOSX10.9.sdk and MacOSX10.10.sdk.

Scans all non-symlink Mach-O stubs in both SDK PrivateFrameworks directories,
classifies every exported symbol by Mach-O section, records LC_ID_DYLIB versions
and LC_REEXPORT_DYLIB targets, computes added/removed/modified frameworks and
stubs, cross-checks symbols absorbed from 10.9 Frameworks/PrivateFrameworks, and
writes structured JSON to Docs/PrivateFrameworks/diff_10.9_to_10.10.json.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from collections import defaultdict

DEFAULT_SDK9 = "/Users/atomtables/Downloads/macos-sdk/MacOSX10.9.sdk"
DEFAULT_SDK10 = "/Users/atomtables/Downloads/macos-sdk/MacOSX10.10.sdk"
REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_OUT = os.path.join(REPO_ROOT, "Docs", "PrivateFrameworks", "diff_10.9_to_10.10.json")

MACHO_MAGICS = (
    b"\xcf\xfa\xed\xfe",
    b"\xce\xfa\xed\xfe",
    b"\xca\xfe\xba\xbe",
    b"\xbe\xba\xfe\xca",
    b"\xfe\xed\xfa\xcf",
    b"\xfe\xed\xfa\xce",
)


def is_macho(path: str) -> bool:
    try:
        with open(path, "rb") as f:
            magic = f.read(4)
        return magic in MACHO_MAGICS
    except OSError:
        return False


def top_level_framework(rel_path: str) -> str:
    return rel_path.split(os.sep, 1)[0]


def inspect_stub(path: str) -> dict:
    info = {
        "install_name": "",
        "compatibility_version": "",
        "current_version": "",
        "reexports": [],
        "loads": [],
        "symbols": {
            "objc_classes": [],
            "objc_metaclasses": [],
            "objc_ivars": [],
            "functions": [],
            "c_strings": [],
            "constants": [],
            "other": [],
        },
        "all_symbols": [],
    }

    # Parse otool -l for LC_ID_DYLIB, LC_REEXPORT_DYLIB, LC_LOAD_DYLIB
    try:
        out_l = subprocess.check_output(
            ["otool", "-l", path], stderr=subprocess.DEVNULL
        ).decode("utf-8", "replace")
    except subprocess.CalledProcessError:
        out_l = ""

    cur_cmd = None
    for raw in out_l.splitlines():
        line = raw.strip()
        if line.startswith("cmd "):
            cur_cmd = line.split()[1]
        elif cur_cmd == "LC_ID_DYLIB":
            if line.startswith("name "):
                info["install_name"] = line[5:].split(" (offset")[0].strip()
            elif line.startswith("current version "):
                info["current_version"] = line[len("current version "):].strip()
            elif line.startswith("compatibility version "):
                info["compatibility_version"] = line[len("compatibility version "):].strip()
        elif cur_cmd == "LC_REEXPORT_DYLIB" and line.startswith("name "):
            info["reexports"].append(line[5:].split(" (offset")[0].strip())
        elif cur_cmd in ("LC_LOAD_DYLIB", "LC_LOAD_WEAK_DYLIB") and line.startswith("name "):
            info["loads"].append(line[5:].split(" (offset")[0].strip())

    # Parse nm -gU -m for exported symbols and their Mach-O sections
    try:
        out_nm = subprocess.check_output(
            ["nm", "-gU", "-m", path], stderr=subprocess.DEVNULL
        ).decode("utf-8", "replace")
    except subprocess.CalledProcessError:
        out_nm = ""

    sym_map = {}
    nm_re = re.compile(r"^[0-9a-fA-F]+\s+\(([^)]+)\)\s+external\s+(\S+)")
    nm_alt_re = re.compile(r"^[0-9a-fA-F]+\s+([A-Za-z])\s+(\S+)")
    for line in out_nm.splitlines():
        s = line.strip()
        if not s:
            continue
        m = nm_re.match(s)
        if m:
            section, name = m.group(1), m.group(2)
            sym_map[name] = section
            continue
        # Handle "(undefined)" or alternate formats gracefully
        m2 = nm_alt_re.match(s)
        if m2:
            code, name = m2.group(1), m2.group(2)
            if code in ("T", "t"):
                sym_map[name] = "__TEXT,__text"
            elif code in ("D", "d", "S", "s", "C"):
                sym_map[name] = "__DATA,__const"
            else:
                sym_map[name] = code

    buckets = info["symbols"]
    for name in sorted(sym_map):
        sec = sym_map[name]
        if name.startswith("_OBJC_CLASS_$_"):
            buckets["objc_classes"].append(name[len("_OBJC_CLASS_$_"):])
        elif name.startswith("_OBJC_METACLASS_$_"):
            buckets["objc_metaclasses"].append(name[len("_OBJC_METACLASS_$_"):])
        elif name.startswith("_OBJC_IVAR_$_"):
            buckets["objc_ivars"].append(name[len("_OBJC_IVAR_$_"):])
        elif sec == "__TEXT,__text" or sec.startswith("__TEXT,__stubs"):
            buckets["functions"].append(name)
        elif sec in ("__TEXT,__const", "__TEXT,__cstring"):
            buckets["c_strings"].append(name)
        elif sec in ("__DATA,__const", "__DATA,__data", "__DATA,__common", "__DATA,__bss", "__DATA,__cfstring"):
            buckets["constants"].append(name)
        else:
            buckets["other"].append(name)

    info["all_symbols"] = sorted(sym_map.keys())
    return info


def scan_private_frameworks(pf_root: str) -> tuple[list[str], dict[str, dict]]:
    top_fws = sorted(
        e for e in os.listdir(pf_root)
        if e.endswith(".framework") and os.path.isdir(os.path.join(pf_root, e))
    )
    stubs = {}
    for root, dirs, files in os.walk(pf_root):
        dirs.sort()
        files.sort()
        for fn in files:
            p = os.path.join(root, fn)
            if os.path.islink(p):
                continue
            if is_macho(p):
                rel = os.path.relpath(p, pf_root)
                stubs[rel] = inspect_stub(p)
    return top_fws, stubs


def collect_removed_public_symbols(sdk9: str, sdk10: str) -> dict[str, str]:
    """Quick index of symbols removed from 10.9 public Frameworks to detect relocations/splits."""
    fw9_root = os.path.join(sdk9, "System", "Library", "Frameworks")
    fw10_root = os.path.join(sdk10, "System", "Library", "Frameworks")
    if not (os.path.isdir(fw9_root) and os.path.isdir(fw10_root)):
        return {}

    def nm_set(p: str) -> set[str]:
        try:
            out = subprocess.check_output(["nm", "-gU", p], stderr=subprocess.DEVNULL).decode("utf-8", "replace")
        except subprocess.CalledProcessError:
            return set()
        syms = set()
        for line in out.splitlines():
            parts = line.split()
            if len(parts) >= 3:
                syms.add(parts[2])
        return syms

    removed = {}
    for fw in sorted(os.listdir(fw9_root)):
        if not fw.endswith(".framework"):
            continue
        base = fw[:-len(".framework")]
        c9 = os.path.join(fw9_root, fw, base)
        c10 = os.path.join(fw10_root, fw, base)
        if os.path.exists(c9) and os.path.exists(c10):
            s9 = nm_set(os.path.realpath(c9))
            s10 = nm_set(os.path.realpath(c10))
            for sym in (s9 - s10):
                removed[sym] = fw
    return removed


def symbol_bucket_map(stub_info: dict) -> dict[str, str]:
    m = {}
    for bucket, items in stub_info["symbols"].items():
        for item in items:
            if bucket == "objc_classes":
                m["_OBJC_CLASS_$_" + item] = bucket
            elif bucket == "objc_metaclasses":
                m["_OBJC_METACLASS_$_" + item] = bucket
            elif bucket == "objc_ivars":
                m["_OBJC_IVAR_$_" + item] = bucket
            else:
                m[item] = bucket
    return m


def summarize_added_stub(rel: str, info: dict, removed_pub: dict[str, str], removed_priv: dict[str, str]) -> dict:
    pub_origins = defaultdict(int)
    priv_origins = defaultdict(int)
    for sym in info["all_symbols"]:
        if sym in removed_pub:
            pub_origins[removed_pub[sym]] += 1
        if sym in removed_priv:
            priv_origins[removed_priv[sym]] += 1

    b = info["symbols"]
    return {
        "stub_path": rel,
        "framework": top_level_framework(rel),
        "is_subframework": ("/Frameworks/" in rel or "/PlugIns/" in rel or "/Support/" in rel or "/XPCServices/" in rel),
        "install_name": info["install_name"],
        "compatibility_version": info["compatibility_version"],
        "current_version": info["current_version"],
        "reexports": info["reexports"],
        "symbol_count": len(info["all_symbols"]),
        "counts": {k: len(v) for k, v in b.items()},
        "objc_classes": b["objc_classes"],
        "functions": b["functions"],
        "c_strings": b["c_strings"],
        "constants": b["constants"],
        "other": b["other"],
        "absorbed_from_10_9_public": dict(sorted(pub_origins.items(), key=lambda kv: -kv[1])[:5]),
        "absorbed_from_10_9_private": dict(sorted(priv_origins.items(), key=lambda kv: -kv[1])[:5]),
    }


def main() -> None:
    sdk9 = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_SDK9
    sdk10 = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_SDK10
    out_path = sys.argv[3] if len(sys.argv) > 3 else DEFAULT_OUT

    pf9 = os.path.join(sdk9, "System", "Library", "PrivateFrameworks")
    pf10 = os.path.join(sdk10, "System", "Library", "PrivateFrameworks")

    print(f"Scanning 10.9 PrivateFrameworks: {pf9}", file=sys.stderr)
    top9, stubs9 = scan_private_frameworks(pf9)
    print(f"  -> {len(top9)} frameworks, {len(stubs9)} Mach-O stubs", file=sys.stderr)

    print(f"Scanning 10.10 PrivateFrameworks: {pf10}", file=sys.stderr)
    top10, stubs10 = scan_private_frameworks(pf10)
    print(f"  -> {len(top10)} frameworks, {len(stubs10)} Mach-O stubs", file=sys.stderr)

    set_top9, set_top10 = set(top9), set(top10)
    added_top = sorted(set_top10 - set_top9)
    removed_top = sorted(set_top9 - set_top10)
    common_top = sorted(set_top9 & set_top10)

    set_s9, set_s10 = set(stubs9), set(stubs10)
    added_stub_paths = sorted(set_s10 - set_s9)
    removed_stub_paths = sorted(set_s9 - set_s10)
    common_stub_paths = sorted(set_s9 & set_s10)

    # Index symbols removed from 10.9 public & private frameworks
    print("Indexing removed 10.9 public framework symbols for split detection...", file=sys.stderr)
    removed_pub = collect_removed_public_symbols(sdk9, sdk10)
    removed_priv = {}
    for rel in removed_stub_paths:
        for sym in stubs9[rel]["all_symbols"]:
            removed_priv[sym] = rel
    for rel in common_stub_paths:
        for sym in set(stubs9[rel]["all_symbols"]) - set(stubs10[rel]["all_symbols"]):
            removed_priv[sym] = rel

    # Added stubs
    added_stubs = [summarize_added_stub(rel, stubs10[rel], removed_pub, removed_priv) for rel in added_stub_paths]

    # Removed stubs
    removed_stubs = [
        {
            "stub_path": rel,
            "framework": top_level_framework(rel),
            "install_name": stubs9[rel]["install_name"],
            "symbol_count": len(stubs9[rel]["all_symbols"]),
            "objc_classes": stubs9[rel]["symbols"]["objc_classes"],
            "reexports": stubs9[rel]["reexports"],
        }
        for rel in removed_stub_paths
    ]

    # Common stubs diff
    modified_stubs = []
    unchanged_stub_count = 0
    total_common_added_syms = 0
    total_common_removed_syms = 0

    for rel in common_stub_paths:
        i9, i10 = stubs9[rel], stubs10[rel]
        s9, s10 = set(i9["all_symbols"]), set(i10["all_symbols"])
        add_syms = sorted(s10 - s9)
        rem_syms = sorted(s9 - s10)
        b9, b10 = symbol_bucket_map(i9), symbol_bucket_map(i10)
        reexp_added = sorted(set(i10["reexports"]) - set(i9["reexports"]))
        reexp_removed = sorted(set(i9["reexports"]) - set(i10["reexports"]))
        ver_changed = (
            i9["compatibility_version"] != i10["compatibility_version"]
            or i9["current_version"] != i10["current_version"]
        )

        if not add_syms and not rem_syms and not reexp_added and not reexp_removed and not ver_changed:
            unchanged_stub_count += 1
            continue

        total_common_added_syms += len(add_syms)
        total_common_removed_syms += len(rem_syms)

        add_by_bucket = defaultdict(list)
        for sym in add_syms:
            k = b10.get(sym, "other")
            if k == "objc_classes":
                add_by_bucket[k].append(sym[len("_OBJC_CLASS_$_"):])
            elif k == "objc_metaclasses":
                add_by_bucket[k].append(sym[len("_OBJC_METACLASS_$_"):])
            elif k == "objc_ivars":
                add_by_bucket[k].append(sym[len("_OBJC_IVAR_$_"):])
            else:
                add_by_bucket[k].append(sym)

        rem_by_bucket = defaultdict(list)
        for sym in rem_syms:
            k = b9.get(sym, "other")
            if k == "objc_classes":
                rem_by_bucket[k].append(sym[len("_OBJC_CLASS_$_"):])
            elif k == "objc_metaclasses":
                rem_by_bucket[k].append(sym[len("_OBJC_METACLASS_$_"):])
            elif k == "objc_ivars":
                rem_by_bucket[k].append(sym[len("_OBJC_IVAR_$_"):])
            else:
                rem_by_bucket[k].append(sym)

        modified_stubs.append({
            "stub_path": rel,
            "framework": top_level_framework(rel),
            "install_name": i10["install_name"] or i9["install_name"],
            "version_10_9": f"{i9['compatibility_version']} / {i9['current_version']}",
            "version_10_10": f"{i10['compatibility_version']} / {i10['current_version']}",
            "version_changed": ver_changed,
            "symbols_10_9": len(s9),
            "symbols_10_10": len(s10),
            "added_count": len(add_syms),
            "removed_count": len(rem_syms),
            "added_classes": add_by_bucket["objc_classes"],
            "removed_classes": rem_by_bucket["objc_classes"],
            "added_functions": add_by_bucket["functions"],
            "removed_functions": rem_by_bucket["functions"],
            "added_c_strings": add_by_bucket["c_strings"],
            "added_constants": add_by_bucket["constants"],
            "added_ivars_count": len(add_by_bucket["objc_ivars"]),
            "removed_ivars_count": len(rem_by_bucket["objc_ivars"]),
            "reexports_added": reexp_added,
            "reexports_removed": reexp_removed,
        })

    modified_stubs.sort(key=lambda d: (-d["added_count"], -d["removed_count"], d["stub_path"]))

    result = {
        "summary": {
            "sdk_10_9": sdk9,
            "sdk_10_10": sdk10,
            "top_level_frameworks_10_9": len(top9),
            "top_level_frameworks_10_10": len(top10),
            "added_top_level_frameworks": len(added_top),
            "removed_top_level_frameworks": len(removed_top),
            "common_top_level_frameworks": len(common_top),
            "stubs_10_9": len(stubs9),
            "stubs_10_10": len(stubs10),
            "added_stubs": len(added_stubs),
            "removed_stubs": len(removed_stubs),
            "common_stubs": len(common_stub_paths),
            "modified_common_stubs": len(modified_stubs),
            "unchanged_common_stubs": unchanged_stub_count,
            "total_symbols_in_added_stubs": sum(x["symbol_count"] for x in added_stubs),
            "total_symbols_in_removed_stubs": sum(x["symbol_count"] for x in removed_stubs),
            "total_added_symbols_in_common_stubs": total_common_added_syms,
            "total_removed_symbols_in_common_stubs": total_common_removed_syms,
            "public_headers_in_private_frameworks": 0,
        },
        "added_top_level_frameworks": added_top,
        "removed_top_level_frameworks": removed_top,
        "added_stubs": added_stubs,
        "removed_stubs": removed_stubs,
        "modified_common_stubs": modified_stubs,
    }

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(result, f, indent=2)
    print(f"Wrote diff JSON to {out_path}", file=sys.stderr)
    print(json.dumps(result["summary"], indent=2))


if __name__ == "__main__":
    main()
