#!/usr/bin/env python3
"""Make a copy of an SDK tree whose compilers lack some instruction patterns,
for building code as an older VM Labs compiler did.

The compilers we have (cc1 and cc1plus of March 2001 for Linux, of August
2001 for Windows) know instruction patterns the May 2001 SDK's didn't. With
-p NAME (a pattern name as -dp prints it), recog, which matches an
instruction against the patterns, never matches NAME: combine then can't
form that instruction, and the compiler does what one without the pattern
would. The rest of the compiler is unchanged.

By default it removes *iorshft_li, which ors a shifted register into
another (or r1,>>#-16,r10): the May 2001 compiler shifts first and ors
after (asl #16,r1; or r1,r10), which also changes how it schedules what's
around them.

OUT is made of links to SDK, with real copies of the compilers in
vmlabs/bin/linux and vmlabs/bin/win32. Give it to nuon-libmatch.py and
nuon-cmatch.py as --sdk.

usage: nuon-ccpatch.py [-p NAME]... SDK OUT
"""
import argparse
import collections
import os
import shutil
import struct
import sys

COMPILERS = {"linux": ["cc1", "cc1plus"], "win32": ["cc1.exe", "cc1plus.exe"]}
DEFAULT = ["*iorshft_li"]


def sections(d):
    """{name: (address, file offset, size)} of an ELF or PE executable."""
    out = {}
    if d[:2] == b"MZ":
        pe, = struct.unpack_from("<I", d, 0x3c)
        nsec, = struct.unpack_from("<H", d, pe + 6)
        optsize, = struct.unpack_from("<H", d, pe + 20)
        base, = struct.unpack_from("<I", d, pe + 24 + 28)
        for i in range(nsec):
            h = pe + 24 + optsize + 40 * i
            name = d[h:h + 8].rstrip(b"\0").decode()
            vsize, vaddr, rsize, roff = struct.unpack_from("<4I", d, h + 8)
            out[name] = (base + vaddr, roff, min(vsize, rsize))
        return out
    shoff, = struct.unpack_from("<I", d, 32)
    shentsize, shnum, shstrndx = struct.unpack_from("<HHH", d, 46)
    secs = [struct.unpack_from("<10I", d, shoff + i * shentsize)
            for i in range(shnum)]
    names = secs[shstrndx][4]
    for s in secs:
        name = d[names + s[0]:d.index(b"\0", names + s[0])].decode()
        out[name] = (s[3], s[4], s[5])
    return out


def patch(d, drop):
    """Patches the compiler image d (a bytearray) in place so that recog
    never matches the patterns named in drop; returns what it did."""
    secs = [s for s in sections(d).values() if s[0]]

    def off(va):
        for a, o, n in secs:
            if a <= va < a + n:
                return o + va - a

    def va(o):
        for a, oo, n in secs:
            if oo <= o < oo + n:
                return a + o - oo

    # insn_name[], the pattern names by insn code, starts with movdf.
    t = d.index(struct.pack("<I", va(d.index(b"\0movdf\0") + 1)))
    names = []
    while True:
        p = off(struct.unpack_from("<I", d, t + 4 * len(names))[0])
        s = p is not None and bytes(d[p:d.index(b"\0", p)])
        if not s or not all(32 < c < 127 for c in s):
            break
        names.append(s.decode())
    # recog returns an insn code with "mov $code,%eax; jmp ret", and fails
    # with "mov $-1,%eax" just before ret. Its ret labels are the ones
    # that many codes reach.
    ta, to, tn = sections(d)[".text"]
    sites = collections.defaultdict(list)
    for code in range(len(names)):
        pat = b"\xb8" + struct.pack("<I", code)
        o = to
        while (o := d.find(pat, o, to + tn)) >= 0:
            j = o + 5
            if d[j] == 0xe9:
                ret = va(j + 5) + struct.unpack_from("<i", d, j + 1)[0]
            elif d[j] == 0xeb:
                ret = va(j + 2) + struct.unpack_from("<b", d, j + 1)[0]
            else:
                o += 1
                continue
            if d[off(ret) - 5:off(ret)] == b"\xb8\xff\xff\xff\xff":
                sites[ret].append((code, o))
            o += 5
    recog = [r for r, s in sites.items() if len({c for c, _ in s}) > 20]
    done = []
    for name in drop:
        if name not in names:
            raise SystemExit("no pattern %s" % name)
        code = names.index(name)
        hits = [(r, o) for r in recog for c, o in sites[r] if c == code]
        if not hits:
            raise SystemExit("recog never returns %s (%d)" % (name, code))
        for r, o in hits:
            # jmp to the failure path in place of the mov.
            d[o] = 0xe9
            struct.pack_into("<i", d, o + 1, r - 5 - va(o + 5))
            done.append("%s (%d) at %x" % (name, code, va(o)))
    return done


def link_tree(src, dst, keep):
    """dst mirrors src with symbolic links, except the directories on the
    way to the paths in keep, which are made for real."""
    os.makedirs(dst, exist_ok=True)
    for name in os.listdir(src):
        s, t = os.path.join(src, name), os.path.join(dst, name)
        if any(k == s or k.startswith(s + os.sep) for k in keep) \
                and os.path.isdir(s):
            link_tree(s, t, keep)
        elif not os.path.lexists(t):
            os.symlink(os.path.abspath(s), t)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("-p", dest="drop", action="append")
    ap.add_argument("sdk")
    ap.add_argument("out")
    args = ap.parse_args()
    drop = args.drop or DEFAULT
    args.sdk = os.path.abspath(args.sdk)
    bins = {tc: os.path.join(args.sdk, "vmlabs", "bin", tc)
            for tc in COMPILERS}
    if os.path.lexists(args.out):
        shutil.rmtree(args.out)
    link_tree(args.sdk, args.out, list(bins.values()))
    for tc, files in COMPILERS.items():
        for name in files:
            src = os.path.join(bins[tc], name)
            dst = os.path.join(args.out, "vmlabs", "bin", tc, name)
            with open(src, "rb") as f:
                d = bytearray(f.read())
            for line in patch(d, drop):
                print("%s/%s: %s" % (tc, name, line))
            os.unlink(dst)
            with open(dst, "wb") as f:
                f.write(d)
            shutil.copymode(src, dst)


if __name__ == "__main__":
    sys.exit(main())
