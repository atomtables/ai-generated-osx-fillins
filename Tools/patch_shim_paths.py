#!/usr/bin/env python
"""Rewrites LC_LOAD_DYLIB / LC_REEXPORT_DYLIB paths in a Mach-O 64 shim in place.

Compatible with both Python 2.7 (stock OS X 10.9 Mavericks /usr/bin/python)
and Python 3.x.

Replaces an exact system install name (e.g.
'/System/Library/Frameworks/Foundation.framework/Versions/C/Foundation') with a
non-colliding '@loader_path/...' symlink path whose byte length is <= the
original string, zero-padding the remainder without shifting any segments or
changing cmdsize. Never modifies LC_ID_DYLIB.
"""

from __future__ import print_function
import struct
import sys

MH_MAGIC_64 = 0xFEEDFACF
LC_LOAD_DYLIB = 0x0000000C
LC_REEXPORT_DYLIB = 0x8000001F
LC_LOAD_WEAK_DYLIB = 0x80000018
LC_LAZY_LOAD_DYLIB = 0x00000020
LC_LOAD_UPWARD_DYLIB = 0x80000023

PATCHABLE_CMDS = set([
    LC_LOAD_DYLIB,
    LC_REEXPORT_DYLIB,
    LC_LOAD_WEAK_DYLIB,
    LC_LAZY_LOAD_DYLIB,
    LC_LOAD_UPWARD_DYLIB,
])


def patch_macho64_dylib_path(path, old_str, new_str):
    old_b = old_str.encode("utf-8") if not isinstance(old_str, bytes) else old_str
    new_b = new_str.encode("utf-8") if not isinstance(new_str, bytes) else new_str

    with open(path, "rb") as f:
        data = bytearray(f.read())

    if len(data) < 32:
        raise ValueError("%s: file too small for Mach-O 64 header" % path)

    magic, _cputype, _cpusubtype, _filetype, ncmds, sizeofcmds, _flags, _reserved = struct.unpack_from(
        "<IIIIIIII", data, 0
    )
    if magic != MH_MAGIC_64:
        raise ValueError("%s: expected MH_MAGIC_64 (0xfeedfacf), got %s" % (path, hex(magic)))

    offset = 32
    end = 32 + sizeofcmds
    if end > len(data):
        raise ValueError("%s: sizeofcmds exceeds file size" % path)

    replaced = 0
    for _ in range(ncmds):
        if offset + 8 > end:
            raise ValueError("%s: truncated load command header at offset %d" % (path, offset))
        cmd, cmdsize = struct.unpack_from("<II", data, offset)
        if cmdsize < 8 or offset + cmdsize > end:
            raise ValueError("%s: invalid cmdsize %d at offset %d" % (path, cmdsize, offset))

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
                            "%s: replacement '%s' (%dB) exceeds load command slot (%dB) for '%s'"
                            % (path, new_str, len(new_b), max_len, old_str)
                        )
                    padded = new_b + (b"\x00" * ((slot_end - slot_start) - len(new_b)))
                    data[slot_start:slot_end] = bytearray(padded)
                    replaced += 1

        offset += cmdsize

    if replaced == 0:
        raise ValueError("%s: no LC_LOAD/REEXPORT_DYLIB matching '%s' found" % (path, old_str))

    with open(path, "wb") as f:
        f.write(data)
    return replaced


def main():
    if len(sys.argv) != 4:
        print("usage: %s <shim-macho64> <old-install-name> <new-loader-path>" % sys.argv[0],
              file=sys.stderr)
        return 2
    path, old_str, new_str = sys.argv[1], sys.argv[2], sys.argv[3]
    count = patch_macho64_dylib_path(path, old_str, new_str)
    if count < 1:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
