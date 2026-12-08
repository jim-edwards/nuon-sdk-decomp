#!/usr/bin/env python3
"""Extract an InstallShield 6 installer's files without running it.

VM Labs shipped the public NUON SDK releases as InstallShield 6 installers:
a self-extracting executable holding a cabinet (which 7-Zip and cabextract
open) of Disk1/data1.hdr, data1.cab, data2.cab and the installer itself.
This reads that set: data1.hdr's file table (directories, names, sizes,
where each file's data is), and the data, stored as chunks of a 16-bit
length and raw deflate, possibly running on from one data*.cab into the
next. Each file is checked against the MD5 in the table.

DISK is the directory with data1.hdr; with -e EXE, the installer itself is
unpacked first (with 7z). PREFIX extracts only the files under it
(vmlabs/lib, say).

usage: nuon-isx.py (DISK | -e EXE) OUT [PREFIX]
"""
import argparse
import hashlib
import os
import struct
import subprocess
import sys
import tempfile
import zlib

FILE_COMPRESSED = 4
FILE_INVALID = 8


def files(disk):
    """(path, data) for every file of the cabinet set in disk."""
    with open(os.path.join(disk, "data1.hdr"), "rb") as f:
        hdr = f.read()
    sig, version, _, cd, _ = struct.unpack_from("<5I", hdr, 0)
    if sig != 0x28635349:
        raise SystemExit("%s: no InstallShield header" % disk)
    major = ((version >> 12) & 0xf if version >> 24 == 1
             else (version & 0xffff) // 100)
    if major < 6:
        raise SystemExit("InstallShield %d: only 6 and later are read" % major)
    ft_off, = struct.unpack_from("<I", hdr, cd + 0x0c)
    dir_count, = struct.unpack_from("<I", hdr, cd + 0x1c)
    file_count, ft_off2 = struct.unpack_from("<2I", hdr, cd + 0x28)
    table = cd + ft_off

    def cstr(off):
        return hdr[off:hdr.index(b"\0", off)].decode("latin-1")

    dirs = [cstr(table + struct.unpack_from("<I", hdr, table + 4 * i)[0])
            for i in range(dir_count)]
    volumes = {}

    def volume(n):
        if n not in volumes:
            path = os.path.join(disk, "data%d.cab" % n)
            volumes[n] = (open(path, "rb").read() if os.path.exists(path)
                          else None)
        return volumes[n]

    for i in range(file_count):
        p = table + ft_off2 + i * 0x57
        flags, = struct.unpack_from("<H", hdr, p)
        if flags & FILE_INVALID:
            continue
        expanded, compressed, offset = struct.unpack_from("<3Q", hdr, p + 2)
        md5 = hdr[p + 0x1a:p + 0x2a]
        name_off, = struct.unpack_from("<I", hdr, p + 0x3a)
        dir_index, = struct.unpack_from("<H", hdr, p + 0x3e)
        vol, = struct.unpack_from("<H", hdr, p + 0x55)
        # The stored bytes, continuing into the next volume's data.
        raw = b""
        while len(raw) < compressed and volume(vol) is not None:
            raw += volume(vol)[offset:offset + compressed - len(raw)]
            vol, offset = vol + 1, 0x200
        if flags & FILE_COMPRESSED:
            data, q = b"", 0
            while q + 2 <= len(raw) and len(data) < expanded:
                n, = struct.unpack_from("<H", raw, q)
                data += zlib.decompressobj(-15).decompress(raw[q + 2:q + 2 + n])
                q += 2 + n
        else:
            data = raw
        path = os.path.join(dirs[dir_index].replace("\\", "/"), cstr(table + name_off))
        ok = len(data) == expanded and hashlib.md5(data).digest() == md5
        yield path.lstrip("/"), data, ok


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("-e", dest="exe")
    ap.add_argument("args", nargs="+")
    a = ap.parse_args()
    if a.exe:
        out, prefix = a.args[0], a.args[1] if len(a.args) > 1 else ""
    else:
        disk, out = a.args[:2]
        prefix = a.args[2] if len(a.args) > 2 else ""
    with tempfile.TemporaryDirectory() as tmp:
        if a.exe:
            subprocess.run(["7z", "x", "-y", "-o" + tmp, a.exe], check=True,
                           stdout=subprocess.DEVNULL)
            disk = os.path.join(tmp, "Disk1")
        n = bad = 0
        seen = set()
        for path, data, ok in files(disk):
            if not path.lower().startswith(prefix.lower()):
                continue
            if not ok:
                # (the installer's own files appear twice; the SDK's don't)
                if path.lower() in seen or "/" not in path:
                    continue
                print("%s: size or MD5 wrong" % path, file=sys.stderr)
                bad += 1
            seen.add(path.lower())
            dest = os.path.join(out, path)
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            with open(dest, "wb") as f:
                f.write(data)
            n += 1
    print("%d files in %s" % (n, out))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
