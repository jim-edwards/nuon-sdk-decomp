#!/usr/bin/env python3
"""Make a copy of an SDK tree whose compilers and assembler are made to work as
the May 2001 SDK's did, for building code as those older VM Labs tools did.

The compilers we have (cc1 and cc1plus of March 2001 for Linux, of August
2001 for Windows) differ from the May 2001 SDK's in three ways that this
undoes, each in the machine code, the rest of the compiler unchanged:

 - They know instruction patterns the May 2001 SDK's didn't. With -p NAME
   (a pattern name as -dp prints it), recog, which matches an instruction
   against the patterns, never matches NAME: combine then can't form that
   instruction, and the compiler does what one without the pattern would.
   By default it removes *iorshft_li, which ors a shifted register into
   another (or r1,>>#-16,r10): the May 2001 compiler shifts first and ors
   after (asl #16,r1; or r1,r10), which also changes how it schedules what's
   around them. This is done to all four compilers. (-p '*call_direct'
   -p '*call_value_direct' makes every call go through a register, as
   the compiler of libm3dl 3.05's C and T2K did: gcc puts each callee's
   address in a register and combine folds it back into a direct call only
   where a pattern takes one. That alone doesn't make their code: their
   register allocation differs too.)

 - Their BIGGEST_ALIGNMENT is 128 bits (for ld_v and st_v); the May 2001
   compiler's was 32. It shows wherever the target's largest alignment
   counts: arrays and structures on the stack, the alignment of switch
   tables and of doubles (4 bytes, not 16 and 8), and which unions and
   structures fit in registers (and, with MAX_FIXED_MODE_SIZE 64 as it
   then was, that no 16-byte one does). -f align32 makes it 32 in the Linux
   compilers (in cc1plus at the same places as in cc1, found by the code
   around them).

 - They call __eqdf2, __ltdf2 and so on to compare doubles; the May 2001
   compiler called __nedf2 for every comparison (fp-bit's comparison
   functions all return the same three-way result). -f nedf2 renames the
   other five in the Linux compilers, each still its own symbol as before
   (otherwise CSE would merge calls it didn't).

The Windows compilers also have --pid N, which isn't a difference between
compilers but the one thing in their output that depends on where they ran:
gcc names a C++ file's frame information, when the file defines nothing
public to name it after, after the source file and six characters made
from the time and the compiler's process ID; the Windows build, without
gettimeofday, from the process ID alone (__GLOBAL_$F$hsMatrix33.cpp4iaaaa:
ID 552). With --pid N they make those characters as if they ran as
process N.

And its llama was 2.74, which llama 2.75 changed: "Fixed a bug in the
optimizer where it would sometimes select alternate forms of instructions
which are shorter but which have side effects which are dangerous in that
location." Where llama moves an add past a compare it makes it an addm
(which leaves the flags alone); its pass that then puts back shorter
equivalent forms only does so, since 2.75, when the two write the same
registers and flags, so the addm stays where 2.74 made it an add again.
-f llama274 takes that test out of the Linux llama (llama 2.80).

By default all of this but --pid is done; with -p, -f or --pid, only what
they name.

OUT is made of links to SDK, with real copies of the compilers in
vmlabs/bin/linux and vmlabs/bin/win32, and ccpatch.json, which records
how it was made: given such a tree as SDK, this starts again from its
SDK, with both sets of options. Give it to nuon-libmatch.py and
nuon-cmatch.py as --sdk.

usage: nuon-ccpatch.py [-p NAME]... [-f align32|nedf2|llama274]... [--pid N]
                       SDK OUT
"""
import argparse
import collections
import hashlib
import json
import os
import shutil
import struct
import sys

COMPILERS = {"linux": ["cc1", "cc1plus"], "win32": ["cc1.exe", "cc1plus.exe"]}
DEFAULT = ["*iorshft_li"]
FIXES = ["align32", "nedf2", "llama274"]

# llama 2.80 for Linux (sha1 below): in the pass that replaces an instruction
# by a shorter equivalent, the jne taken when the two's written registers
# and flags differ.
LLAMA_SHA1 = "d1cd158f271cdcb379b93398e6593ee6fc71f5dd"
LLAMA_SAME_EFFECTS = 0x805e850

# The Linux cc1 (sha1 below) with BIGGEST_ALIGNMENT 32: each instruction
# that has 128 (or 127, 16 and the like, the host compiler having folded
# them) for it, as address, bytes, new bytes. They are, from gcc 2.95's
# sources: GET_MODE_ALIGNMENT, MIN (BIGGEST_ALIGNMENT, unit size), at each
# of its uses, with the code the host compiler specialised for its being
# 128; function.c's alignment of BLKmode stack slots and its check of it;
# stor-layout.c's tests for whether an array, record or union gets an
# integer mode, get_best_mode, and FILE_TYPE; get_inner_reference's
# starting alignment; final.c's alignment of jump tables and the profiling
# block. One use is a test, MIN (BIGGEST_ALIGNMENT, x) > 32, that is never
# true now: its two jumps (7f xx) go where false went. And the first,
# mode_for_size's MAX_FIXED_MODE_SIZE, is 64, gcc's default, for 128 (TImode
# came with the 128-bit alignment: structures of 16 bytes, now aligned
# enough for an integer mode, would otherwise get one the port can't move).
CC1_SHA1 = "a07b8034078a5992aa7c6d68241f6becde42fd51"
ALIGN32 = """  # address old new
805439b 81f980000000 81f940000000
80546b3 81fa80000000 81fa20000000
80546d5 a87f a81f
80546f4 81fa80000000 81fa20000000
8054710 83f97f 83f91f
8054729 81fa80000000 81fa20000000
8054740 ba80000000 ba20000000
80550ab 83fa7f 83fa1f
80551d1 83fa7f 83fa1f
8055244 83f87f 83f81f
8055369 c7412480000000 c7412420000000
80553c0 3d80000000 3d20000000
80553d2 b880000000 b820000000
80557f9 81f980000000 81f920000000
8055801 be80000000 be20000000
805588d 81fb80000000 81fb20000000
8055895 c745e480000000 c745e420000000
805ef8f 3d80000000 3d20000000
805efa3 bb80000000 bb20000000
805efae bb80000000 bb20000000
805efd5 bb10000000 bb04000000
805efda 83c60f 83c603
805efdd 83e6f0 83e6fc
805f0b2 3d80000000 3d20000000
805f0c6 bb80000000 bb20000000
805f0d0 bb80000000 bb20000000
805f0f5 bb10000000 bb04000000
805f0fa 83c60f 83c603
805f0fd 83e6f0 83e6fc
805f1ec 3d80000000 3d20000000
805f203 c745fc80000000 c745fc20000000
805f210 c745fc80000000 c745fc20000000
805f397 837dfc7f 837dfc1f
8063688 7f0f 7f16
8063691 7f06 7f0d
806c3d4 3d80000000 3d20000000
806c3e6 b880000000 b820000000
806c470 3d80000000 3d20000000
806c487 bb0c000000 bb00000000
806c49e 3d80000000 3d20000000
806c4b0 83c310 83c304
806ed37 81fe80000000 81fe20000000
806ed60 83fa7f 83fa1f
806ed7f 81fe80000000 81fe20000000
806ed96 f6c278 f6c218
806f0c8 81fe80000000 81fe20000000
806f0e6 83fa7f 83fa1f
806f102 81fb80000000 81fb20000000
806f120 f6c278 f6c218
80709e9 81fa80000000 81fa20000000
8070a0a a87f a81f
8070a2a 81ff80000000 81ff20000000
8070a47 81fa80000000 81fa20000000
80726e3 3d80000000 3d20000000
8072700 83fa7f 83fa1f
8072a73 c745f080000000 c745f020000000
8074ced 3d80000000 3d20000000
8074d10 f6c17f f6c11f
8074d31 81fb80000000 81fb20000000
8074d50 81f980000000 81f920000000
8074f4c 81fe80000000 81fe20000000
8074f70 83bd40ffffff7f 83bd40ffffff1f
8074f87 81f980000000 81f920000000
8074fb0 f645e47f f645e41f
80797e3 81f980000000 81f920000000
8079800 c745f010000000 c745f004000000
80799ab 81f980000000 81f920000000
80799d0 c745f010000000 c745f004000000
8079aae 81f980000000 81f920000000
8079ad0 c745f410000000 c745f404000000
8079cb4 81f980000000 81f920000000
8079cd0 c745e410000000 c745e404000000
8079f65 81ff80000000 81ff20000000
8079f80 bf10000000 bf04000000
8080451 3d80000000 3d20000000
8080464 b810000000 b804000000
8086e7a 3d80000000 3d20000000
8086e90 bb80000000 bb20000000
80db4d3 3d80000000 3d20000000
80db4f0 f7c77f000000 f7c71f000000
8114f5b 6a10 6a04
8116686 6a10 6a04
"""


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
            # (some patterns, the calls among them, are matched by one of
            # recog's smaller helpers)
            hits = [(r, o) for r, s in sites.items() for c, o in s
                    if c == code]
        if not hits:
            raise SystemExit("recog never returns %s (%d)" % (name, code))
        for r, o in hits:
            # jmp to the failure path in place of the mov.
            d[o] = 0xe9
            struct.pack_into("<i", d, o + 1, r - 5 - va(o + 5))
            done.append("%s (%d) at %x" % (name, code, va(o)))
    return done


def text_range(d):
    a, o, n = sections(d)[".text"]
    return a, o, n


def masked_window(d, o, before=24, after=24):
    """The bytes around file offset o, and a mask that leaves out what
    differs between two builds of the same code: absolute addresses, and
    call and jump displacements."""
    lo, hi = 0x08048000, 0x08400000
    # (looked at with 5 bytes more each side, for what crosses the edges)
    w = bytes(d[o - before - 5:o + after + 5])
    mask = bytearray(b"\xff" * len(w))
    for i in range(len(w)):
        if i + 4 <= len(w) and lo <= struct.unpack_from("<I", w, i)[0] < hi:
            mask[i:i + 4] = b"\0\0\0\0"
        if w[i] in (0xe8, 0xe9) or (w[i] == 0x0f and i + 1 < len(w)
                                    and 0x80 <= w[i + 1] <= 0x8f):
            j = i + (2 if w[i] == 0x0f else 1)
            mask[j:j + 4] = b"\0" * len(mask[j:j + 4])
    return w[5:-5], bytes(mask[5:-5])


def locate(ref, o, d):
    """The file offset in d of the code at file offset o of ref."""
    _, to, tn = text_range(d)
    for before, after in ((24, 24), (48, 48), (96, 96)):
        w, mask = masked_window(ref, o, before, after)
        # Search for the longest run of bytes kept, then check the rest.
        runs, i = [], 0
        while i < len(w):
            j = i
            while j < len(w) and mask[j]:
                j += 1
            runs.append((j - i, i))
            i = j + 1
        n, k = max(runs)
        hits = []
        p = to
        while (p := d.find(w[k:k + n], p, to + tn)) >= 0:
            s = p - k
            if all(d[s + i] == w[i] for i in range(len(w)) if mask[i]):
                hits.append(s + before)
            p += 1
        if len(hits) == 1:
            return hits[0]
    raise SystemExit("no unique match for the code at %x" % o)


def align32(d, ref=None):
    """Patches the compiler image d to have BIGGEST_ALIGNMENT 32: the Linux
    cc1 the table is for, or with ref that cc1, the cc1plus beside it."""
    if ref is None:
        ref = d
    if hashlib.sha1(ref).hexdigest() != CC1_SHA1:
        raise SystemExit("align32: not the cc1 of 28 Mar 2001")
    ra, ro, _ = text_range(ref)
    sites = []
    for line in ALIGN32.split("\n")[1:]:
        if line:
            va, old, new = line.split()
            o = int(va, 16) - ra + ro
            old, new = bytes.fromhex(old), bytes.fromhex(new)
            assert ref[o:o + len(old)] == old, va
            # (all found before any is changed)
            sites.append((o if d is ref else locate(ref, o, d), old, new))
    for t, old, new in sites:
        if d[t:t + len(old)] != old:
            raise SystemExit("align32: unexpected code at %x" % t)
        d[t:t + len(new)] = new
    return ["BIGGEST_ALIGNMENT 32 (%d instructions)" % len(sites)]


def nedf2(d):
    """Names every DFmode comparison libcall __nedf2."""
    for name in (b"eq", b"gt", b"ge", b"lt", b"le"):
        o = d.index(b"\0__" + name + b"df2\0") + 3
        d[o:o + 2] = b"ne"
    return ["__eqdf2, __gtdf2, __gedf2, __ltdf2, __ledf2: __nedf2"]


def llama274(d):
    """Makes llama 2.80 replace instructions by shorter equivalents whatever
    their side effects, as llama 2.74 did."""
    if hashlib.sha1(d).hexdigest() != LLAMA_SHA1:
        raise SystemExit("llama274: not llama 2.80 for Linux")
    a, o, _ = text_range(d)
    t = LLAMA_SAME_EFFECTS - a + o
    if d[t] != 0x75:
        raise SystemExit("llama274: unexpected code at %x" % t)
    d[t:t + 2] = b"\x90\x90"
    return ["shorter forms whatever their side effects (llama 2.74)"]


def pid(d, n):
    """Makes the Windows compiler's append_random_chars take n for the
    process ID: "value += getpid ()" is a call just after a strlen."""
    o = d.find(b"\x8d\x74\x0e\xff\xe8")
    if o < 0 or d.find(b"\x8d\x74\x0e\xff\xe8", o + 1) >= 0 \
            or d[o + 9:o + 13] != b"\x89\xc1\x03\x0d":
        raise SystemExit("pid: no single getpid call in append_random_chars")
    d[o + 4:o + 9] = b"\xb8" + struct.pack("<I", n)
    return ["getpid () is %d" % n]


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
    ap.add_argument("-f", dest="fixes", action="append", choices=FIXES)
    ap.add_argument("--pid", type=int)
    ap.add_argument("sdk")
    ap.add_argument("out")
    args = ap.parse_args()
    if args.drop or args.fixes or args.pid is not None:
        drop, fixes = args.drop or [], args.fixes or []
    else:
        drop, fixes = DEFAULT, FIXES
    args.sdk = os.path.abspath(args.sdk)
    # A tree this made already: start again from its SDK, with what it
    # was made with and what is asked for now.
    record = os.path.join(args.sdk, "ccpatch.json")
    if os.path.exists(record):
        with open(record) as f:
            made = json.load(f)
        args.sdk = made["sdk"]
        drop = list(dict.fromkeys(made["drop"] + list(drop)))
        fixes = list(dict.fromkeys(made["fixes"] + list(fixes)))
        if args.pid is None:
            args.pid = made["pid"]
    bins = {tc: os.path.join(args.sdk, "vmlabs", "bin", tc)
            for tc in COMPILERS}
    if os.path.lexists(args.out):
        shutil.rmtree(args.out)
    link_tree(args.sdk, args.out, list(bins.values()))
    with open(os.path.join(bins["linux"], "cc1"), "rb") as f:
        ref = bytes(f.read())
    for tc, files in COMPILERS.items():
        for name in files:
            src = os.path.join(bins[tc], name)
            dst = os.path.join(args.out, "vmlabs", "bin", tc, name)
            with open(src, "rb") as f:
                d = bytearray(f.read())
            done = []
            if tc == "linux":
                # (before recog's patch, which changes the code around a
                # few of the sites the table finds in cc1plus)
                if "align32" in fixes:
                    done += align32(d, ref if name == "cc1plus" else None)
                if "nedf2" in fixes:
                    done += nedf2(d)
            done += patch(d, drop)
            if tc == "win32" and args.pid is not None:
                done += pid(d, args.pid)
            for line in done:
                print("%s/%s: %s" % (tc, name, line))
            os.unlink(dst)
            with open(dst, "wb") as f:
                f.write(d)
            shutil.copymode(src, dst)
    if "llama274" in fixes:
        src = os.path.join(bins["linux"], "llama")
        dst = os.path.join(args.out, "vmlabs", "bin", "linux", "llama")
        with open(src, "rb") as f:
            d = bytearray(f.read())
        for line in llama274(d):
            print("linux/llama: %s" % line)
        os.unlink(dst)
        with open(dst, "wb") as f:
            f.write(d)
        shutil.copymode(src, dst)
    with open(os.path.join(args.out, "ccpatch.json"), "w") as f:
        json.dump(dict(sdk=args.sdk, drop=list(drop), fixes=list(fixes),
                       pid=args.pid), f)


if __name__ == "__main__":
    sys.exit(main())
