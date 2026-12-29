#!/usr/bin/env python3
"""Rewrites LC_LOAD_DYLIB / LC_REEXPORT_DYLIB paths in a Mach-O 64 shim in place.

Replaces an exact system install name (e.g.
'/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation') with a
non-colliding '@loader_path/...' symlink path whose byte length is <= the
original string, zero-padding the remainder without shifting any segments or
changing cmdsize. Never modifies LC_ID_DYLIB.
"""

import struct
import sys

MH_MAGIC_64 = 0xFEEDFACF
LC_LOAD_DYLIB = 0x0000000C
LC_REEXPORT_DYLIB = 0x8000001F
LC_LOAD_WEAK_DYLIB = 0x80000018
LC_LAZY_LOAD_DYLIB = 0x00000020
LC_LOAD_UPWARD_DYLIB = 0x80000023

PATCHABLE_CMDS = {
    LC_LOAD_DYLIB,
    LC_REEXPORT_DYLIB,
    LC_LOAD_WEAK_DYLIB,
    LC_LAZY_LOAD_DYLIB,
    LC_LOAD_UPWARD_DYLIB,
}


def patch_macho64_dylib_path(path: str, old_str: str, new_str: str) -> int:
    old_b = old_str.encode("utf-8")
    new_b = new_str.encode("utf-8")

    with open(path, "rb") as f:
        data = bytearray(f.read())

    if len(data) < 32:
        raise ValueError(f"{path}: file too small for Mach-O 64 header")

    magic, _cputype, _cpusubtype, _filetype, ncmds, sizeofcmds, _flags, _reserved = struct.unpack_from(
        "<IIIIIIII", data, 0
    )
    if magic != MH_MAGIC_64:
        raise ValueError(f"{path}: expected MH_MAGIC_64 (0xfeedfacf), got {hex(magic)}")

    offset = 32
    end = 32 + sizeofcmds
    if end > len(data):
        raise ValueError(f"{path}: sizeofcmds exceeds file size")

    replaced = 0
    for _ in range(ncmds):
        if offset + 8 > end:
            raise ValueError(f"{path}: truncated load command header at offset {offset}")
        cmd, cmdsize = struct.unpack_from("<II", data, offset)
        if cmdsize < 8 or offset + cmdsize > end:
            raise ValueError(f"{path}: invalid cmdsize {cmdsize} at offset {offset}")

        if cmd in PATCHABLE_CMDS and cmdsize >= 24:
            str_offset = struct.unpack_from("<I", data, offset + 8)[0]
            if 24 <= str_offset < cmdsize:
                slot_start = offset + str_offset
                slot_end = offset + cmdsize
                raw = bytes(data[slot_start:slot_end])
                nul = raw.find(b"\x00")
                current = raw if nul == -1 else raw[:nul]
                if current == old_b:
                    max_len = (slot_end - slot_start) - 1  # reserve trailing NUL
                    if len(new_b) > max_len:
                        raise ValueError(
                            f"{path}: replacement '{new_str}' ({len(new_b)}B) exceeds "
                            f"load command slot ({max_len}B) for '{old_str}'"
                        )
                    data[slot_start:slot_end] = new_b + b"\x00" * ((slot_end - slot_start) - len(new_b))
                    replaced += 1

        offset += cmdsize

    if replaced == 0:
        raise ValueError(f"{path}: no LC_LOAD/REEXPORT_DYLIB matching '{old_str}' found")

    with open(path, "wb") as f:
        f.write(data)
    return replaced


def main() -> int:
    if len(sys.argv) != 4:
        print(f"usage: {sys.argv[0]} <shim-macho64> <old-install-name> <new-loader-path>", file=sys.stderr)
        return 2
    path, old_str, new_str = sys.argv[1], sys.argv[2], sys.argv[3]
    count = patch_macho64_dylib_path(path, old_str, new_str)
    if count < 1:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
