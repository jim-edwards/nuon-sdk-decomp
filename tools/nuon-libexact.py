#!/usr/bin/env python3
"""Put rebuilt library members together as archives identical to the SDK's.

    nuon-libexact.py [--markdown OUT] SDK_LIB REBUILT OUT

REBUILT is what nuon-libmatch.py --archive-dir wrote: an archive (or an
object, for crt0.o and the like) per configuration. For each, the archive
of the same name in SDK_LIB (your SDK's vmlabs/lib) is the original, and
OUT gets a copy of the rebuilt one put together the way the original is:

- Each member's alignment padding: the VM Labs tools left whatever was in
  memory where llama writes zeros. Where a rebuilt section differs from
  the original only there (libmatch's "pad"), the original's bytes are
  copied in. Nothing else in a member is touched.
- The members in the original's order, each with the original's ar header
  (its date, owner, group and mode, which the build can't know).
- The archive's symbol index, written from the rebuilt members (it is
  derived from them: every SDK archive's index comes out identical).
- For an object built without -g, the name in its .file symbol: llama
  names the file it assembled, which is the compiler's temporary file
  (/tmp/cceLA2xM.s), named at random. The original's name is copied in,
  and the symbol indexes after it in the relocations renumbered.

Then each member and archive is compared with the original, whole file:
"identical" (as built), "padding" (identical once its padding is copied),
"file name" (identical once the original's .file name is copied), or where
the first difference is (a section's contents, relocations, line
numbers, the symbol table or its strings, the headers). An archive is
identical when every member is and none is missing. Only padding, the
.file name and ar header fields come from your SDK; the code and
everything else is the rebuild's.
"""

import argparse
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd

C_EXT = 2


def raw_members(data):
    """[(ar header, body)] of an archive, the index and name tables too."""
    if data[:8] != b"!<arch>\n":
        raise ValueError("not an ar archive")
    out = []
    off = 8
    while off + 60 <= len(data):
        hdr = data[off:off + 60]
        size = int(hdr[48:58].decode("latin-1").strip())
        out.append((hdr, data[off + 60:off + 60 + size]))
        off += 60 + size + (size & 1)
    return out


def member_name(hdr, longnames=b""):
    name = hdr[:16].decode("latin-1").rstrip()
    if name.startswith("/") and name[1:].isdigit():
        start = int(name[1:])
        return longnames[start:longnames.index(b"\n", start)].decode(
            "latin-1").rstrip("/")
    return name.rstrip("/")


def long_names(members):
    for hdr, data in members:
        if hdr[:16].strip() == b"//":
            return data
    return b""


def index_symbols(obj):
    """The external symbols an archive index lists for an object, in its
    symbol table's order: defined, absolute and common ones."""
    (_, _, _, symptr, nsyms, _, _) = struct.unpack(">HHIIIHH", obj[:20])
    strtab = symptr + 18 * nsyms
    out = []
    i = 0
    while i < nsyms:
        p = symptr + 18 * i
        if struct.unpack(">I", obj[p:p + 4])[0] == 0:
            so = strtab + struct.unpack(">I", obj[p + 4:p + 8])[0]
            name = obj[so:obj.index(b"\0", so)]
        else:
            name = obj[p:p + 8].split(b"\0")[0]
        value, secnum = struct.unpack(">Ih", obj[p + 8:p + 14])
        sclass, numaux = obj[p + 16], obj[p + 17]
        if sclass == C_EXT and (secnum != 0 or value != 0):
            out.append(name)
        i += 1 + numaux
    return out


def regions(obj):
    """[(start, end, what)] of an object file's parts."""
    (_, nscns, _, symptr, nsyms, opthdr, _) = struct.unpack(
        ">HHIIIHH", obj[:20])
    hdrs = 20 + opthdr + 44 * nscns
    out = [(0, hdrs, "headers")]
    for i in range(nscns):
        o = 20 + opthdr + 44 * i
        (sname, _, _, size, scnptr, relptr, lnnoptr, nreloc, nlnno,
         _) = struct.unpack(">8sIIIIIIIII", obj[o:o + 44])
        sname = sname.split(b"\0")[0].decode("latin-1")
        if scnptr and size:
            out.append((scnptr, scnptr + size, sname + " contents"))
        if relptr and nreloc:
            out.append((relptr, relptr + 14 * nreloc, sname + " relocations"))
        if lnnoptr and nlnno:
            out.append((lnnoptr, lnnoptr + 10 * nlnno,
                        sname + " line numbers"))
    if nsyms:
        out.append((symptr, symptr + 18 * nsyms, "symbol table"))
        out.append((symptr + 18 * nsyms, len(obj), "symbol names"))
    return out


def first_difference(a, b):
    """Where two object files first differ."""
    n = min(len(a), len(b))
    i = next((i for i in range(n) if a[i] != b[i]), n)
    if i == n and len(a) == len(b):
        return None
    for start, end, what in regions(b):
        if start <= i < end:
            where = what
            break
    else:
        where = "offset %d" % i
    if len(a) != len(b):
        return "%s (size %d, original %d)" % (where, len(a), len(b))
    return where


def copy_padding(name, built, orig):
    """The rebuilt object with the original's bytes in each section that
    differs from it only in alignment padding."""
    a, b = nd.Coff(name, built), nd.Coff(name, orig)
    out = bytearray(built)
    for sa in a.sections:
        sb = b.section(sa.name)
        if (sb is None or sa.data is None or sb.data is None
                or sa.size != sb.size or sa.data == sb.data):
            continue
        if nd._pad_only(sa, sb):
            out[sa.offset:sa.offset + sa.size] = sb.data
    return bytes(out)


def symbol_classes(obj):
    """The storage classes in an object's symbol table, and its number
    of line number entries."""
    (_, nscns, _, symptr, nsyms, opthdr, _) = struct.unpack(
        ">HHIIIHH", obj[:20])
    classes = set()
    i = 0
    while i < nsyms:
        p = symptr + 18 * i
        classes.add(obj[p + 16])
        i += 1 + obj[p + 17]
    lines = sum(struct.unpack(">I", obj[o + 36:o + 40])[0] for o in
                (20 + opthdr + 44 * k for k in range(nscns)))
    return classes, lines


C_FILE = 103


def copy_file_name(built, orig):
    """The rebuilt object with the original's .file symbol: the name of
    the file llama assembled, which without -g is the compiler's temporary
    file (/tmp/cceLA2xM.s), named at random. Only for objects without
    debugging information, whose only symbol references to renumber are
    the relocations'. None if it doesn't apply."""
    for obj in (built, orig):
        classes, lines = symbol_classes(obj)
        if not classes <= {C_FILE, 2, 3, 6}:
            return None
    hdr = ">HHIIIHH"
    (magic, nscns, timdat, symptr, nsyms, opthdr, flags) = struct.unpack(
        hdr, built[:20])
    osymptr, onsyms = struct.unpack(">II", orig[8:16])
    if built[symptr + 16] != C_FILE or orig[osymptr + 16] != C_FILE:
        return None
    n_b = 1 + built[symptr + 17]
    n_o = 1 + orig[osymptr + 17]
    delta = n_o - n_b
    out = bytearray(built[:symptr])
    # Relocations refer to symbols by index: past the .file entry, they
    # move by delta.
    for k in range(nscns):
        o = 20 + opthdr + 44 * k
        relptr, _, nreloc, _ = struct.unpack(">IIII", built[o + 24:o + 40])
        for r in range(nreloc):
            p = relptr + 14 * r
            sym = struct.unpack(">I", built[p + 4:p + 8])[0]
            if sym >= n_b:
                out[p + 4:p + 8] = struct.pack(">I", sym + delta)
    out += orig[osymptr:osymptr + 18 * n_o]
    out += built[symptr + 18 * n_b:]
    out[:20] = struct.pack(hdr, magic, nscns, timdat, symptr,
                           nsyms + delta, opthdr, flags)
    return bytes(out)


def member_verdict(name, built, orig):
    """(verdict, bytes to use)."""
    if built == orig:
        return "identical", built
    padded = copy_padding(name, built, orig)
    if padded == orig:
        return "padding", padded
    named = copy_file_name(padded, orig)
    if named == orig:
        return "file name" if padded == built else "file name, padding", named
    return first_difference(named or padded, orig), named or padded


def write_archive(orig_members, objects):
    """The archive laid out as the original: its member order and ar
    headers, our objects, and an index written from them."""
    body = []
    longnames = long_names(orig_members)
    for hdr, data in orig_members:
        name = member_name(hdr, longnames)
        if hdr[:16].strip() == b"/":
            body.append([hdr, None])         # the index, filled in below
        elif hdr[:16].strip() == b"//":
            body.append([hdr, data])         # long names: ours are short
        else:
            body.append([hdr, objects[name]])
    # Offsets don't depend on the index's contents, only on its size,
    # which depends only on the symbols: write it once to size it.
    def layout(index):
        offs = []
        off = 8
        for hdr, data in body:
            offs.append(off)
            d = index if data is None else data
            off += 60 + len(d) + (len(d) & 1)
        return offs
    names = []
    owners = []
    for i, (hdr, data) in enumerate(body):
        if data is None or hdr[:16].strip() == b"//":
            continue
        for s in index_symbols(data):
            names.append(s)
            owners.append(i)
    def pad(index):
        # The SDK's ar pads its index with a zero to an even length.
        return index + b"\0" * (len(index) & 1)
    index = pad(struct.pack(">I", len(names)) + b"\0" * 4 * len(names)
                + b"".join(n + b"\0" for n in names))
    offs = layout(index)
    index = pad(struct.pack(">I", len(names))
                + b"".join(struct.pack(">I", offs[i]) for i in owners)
                + b"".join(n + b"\0" for n in names))
    out = bytearray(b"!<arch>\n")
    for hdr, data in body:
        d = index if data is None else data
        out += hdr[:48] + ("%-10d" % len(d)).encode() + hdr[58:60]
        out += d + (b"\n" if len(d) & 1 else b"")
    return bytes(out)


def exact_library(orig_path, rebuilt_path, out_path):
    """Returns {library, members: [(name, verdict)], archive: verdict}."""
    with open(orig_path, "rb") as f:
        orig = f.read()
    with open(rebuilt_path, "rb") as f:
        rebuilt = f.read()
    lib = os.path.basename(orig_path)
    if lib.endswith(".o"):
        verdict, data = member_verdict(lib, rebuilt, orig)
        with open(out_path, "wb") as f:
            f.write(data)
        return dict(library=lib, members=[(lib, verdict)],
                    archive="identical" if data == orig else verdict)
    orig_members = raw_members(orig)
    longnames = long_names(orig_members)
    built = dict(nd.read_archive(rebuilt))
    objects = {}
    members = []
    for hdr, data in orig_members:
        if hdr[:16].strip() in (b"/", b"//"):
            continue
        name = member_name(hdr, longnames)
        if name not in built:
            members.append((name, "not rebuilt"))
            objects[name] = data
            continue
        verdict, objects[name] = member_verdict(name, built[name], data)
        members.append((name, verdict))
    archive = write_archive(orig_members, objects)
    missing = [n for n, v in members if v == "not rebuilt"]
    if missing:
        verdict = "%d members not rebuilt" % len(missing)
    elif archive == orig:
        verdict = "identical"
    else:
        verdict = "differs"
    if not missing:
        with open(out_path, "wb") as f:
            f.write(archive)
    return dict(library=lib, members=members, archive=verdict)


SAME = ("identical", "padding", "file name", "file name, padding")


def count(verdicts):
    """(identical, padding, file name, differ)."""
    i = verdicts.count("identical")
    p = verdicts.count("padding")
    f = verdicts.count("file name") + verdicts.count("file name, padding")
    return i, p, f, len(verdicts) - i - p - f


def markdown(results):
    lines = ["# Identical archives", "",
             "Written by nuon-libexact.py: each rebuilt library put together "
             "as the SDK's archive (member order and ar headers from it, "
             "alignment padding copied where that is all that differs), "
             "compared whole file. identical: as built; padding: identical "
             "once the padding is copied; file name: identical once the "
             "name of the file the original's llama assembled (the "
             "compiler's temporary file, named at random) is copied.", "",
             "| Library | Archive | Members identical | padding | file name | differ |",
             "|---|---|---:|---:|---:|---:|"]
    for r in results:
        v = [v for _, v in r["members"]]
        c = count(v)
        lines.append("| %s | %s | %d | %d | %d | %d |" % (
            (r["library"], r["archive"]) + c))
    lines += ["", "Members that differ, and where the first difference "
              "is:", ""]
    for r in results:
        bad = [(n, v) for n, v in r["members"] if v not in SAME]
        if not bad:
            continue
        lines += ["## " + r["library"], "", "| Member | First difference |",
                  "|---|---|"]
        lines += ["| %s | %s |" % nv for nv in bad]
        lines.append("")
    return "\n".join(lines) + "\n"


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("sdk_lib")
    ap.add_argument("rebuilt")
    ap.add_argument("out")
    ap.add_argument("--markdown")
    args = ap.parse_args()
    os.makedirs(args.out, exist_ok=True)
    results = []
    for name in sorted(os.listdir(args.rebuilt)):
        orig = os.path.join(args.sdk_lib, name)
        if not os.path.exists(orig):
            print("%s: no original in %s" % (name, args.sdk_lib),
                  file=sys.stderr)
            continue
        r = exact_library(orig, os.path.join(args.rebuilt, name),
                          os.path.join(args.out, name))
        v = [v for _, v in r["members"]]
        print("%-16s %-24s identical %d padding %d file name %d differ %d"
              % ((r["library"], r["archive"][:24]) + count(v)))
        results.append(r)
    if args.markdown:
        with open(args.markdown, "w") as f:
            f.write(markdown(results))


if __name__ == "__main__":
    main()
