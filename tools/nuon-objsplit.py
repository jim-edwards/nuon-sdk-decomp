#!/usr/bin/env python3
"""Split a NUON program that kept its symbol table back into its objects,
as relocatable assembly, for linking again.

The COFF symbol table lists each object the linker read (a .file entry),
with a section symbol for each of its sections giving where that object's
part of the section starts and how long it is. For each object this writes
OUTDIR/NNN-<file>.s holding all its parts:

- code: disassembly in which every branch inside the part goes to a label,
  and every other address in main memory (a call, a branch elsewhere, an
  address loaded) is a symbol reference, so the linker relocates it. Each
  part exports a label at its start (__oNNN_<section>) for other objects
  to refer to it by. MPE code (run addresses below $80000000) keeps
  .origin at its run address and numbers for local addresses, since many
  overlays share them;
- initialized data: its symbols as labels, the bytes from <section>.bin
  (nuon-split.py --data-only) with .incbin, so no data is in the source;
- uninitialized data: its symbols as labels, and .space.

With --libs LABEL=DIR (any number, searched in order), an object that is
a member of an archive (or an .o file) in DIR is linked from there instead:
the member must define the same global symbols, have sections of the same
sizes, and hold the same bytes but for its relocated fields. No source is
written for it, and link.json names it LABEL/<archive>(<member>). So is a
member that no .file names, being sections of its own that no object
holds (an MPE program assembled where it runs, like NISE's sound engine):
all its sections, with the same bytes and no relocations; it is linked
after the objects.

OUTDIR/link.json lists the objects in link order and every section of the
program with its load and run addresses, for nuon-objlink.py.

usage: nuon-objsplit.py --tools DIR [--libs LABEL=DIR]... PROGRAM OUTDIR
"""
import argparse
import bisect
import collections
import json
import os
import re
import struct
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402

C_EXT, C_STAT, C_LABEL, C_FILE = 2, 3, 6, 103
ADDRESS = re.compile(r"\$([0-9a-f]{8})\b")
PLAIN = re.compile(r"^[A-Za-z_][A-Za-z0-9_.]*$")


def quote(name):
    return name if PLAIN.match(name) else '"%s"' % name


def read_objects(data):
    """[{file, parts: {section: (start, length)}, symbols: [(name, address,
    section number, global)]}] in symbol table order."""
    _, img = nd.coff_image(data)
    _, _, _, symptr, nsyms, _, _ = struct.unpack(">HHIIIHH", img[:20])
    strtab = symptr + 18 * nsyms
    objects = []
    i = 0
    while i < nsyms:
        p = symptr + 18 * i
        if struct.unpack(">I", img[p:p + 4])[0] == 0:
            so = strtab + struct.unpack(">I", img[p + 4:p + 8])[0]
            name = img[so:img.index(b"\0", so)].decode("latin-1")
        else:
            name = img[p:p + 8].split(b"\0")[0].decode("latin-1")
        value, secnum = struct.unpack(">Ih", img[p + 8:p + 14])
        sclass, numaux = img[p + 16], img[p + 17]
        aux = img[p + 18:p + 36] if numaux else b""
        if sclass == C_FILE:
            fname = aux.split(b"\0")[0].decode("latin-1") if aux[:4] != \
                b"\0\0\0\0" else img[strtab + struct.unpack(
                    ">I", aux[4:8])[0]:].split(b"\0")[0].decode("latin-1")
            objects.append(dict(file=fname, parts={}, symbols=[]))
        elif objects and secnum > 0:
            if sclass == C_STAT and name.startswith(".") and numaux:
                length = struct.unpack(">I", aux[:4])[0]
                if length:
                    objects[-1]["parts"][(secnum, name[1:])] = (value, length)
            elif sclass in (C_EXT, C_STAT, C_LABEL) and \
                    not nd.INTERNAL_LABEL.match(name):
                objects[-1]["symbols"].append(
                    (name, value, secnum, sclass == C_EXT))
        i += 1 + numaux
    # Some .file entries (crt0.s...) have no section symbols: their code is
    # inside another object's part. A symbol goes to the object whose part
    # holds it, if that isn't the one it follows.
    def holds(ob, addr, secnum):
        return any(sn == secnum and st <= addr < st + ln
                   for (sn, _), (st, ln) in ob["parts"].items())
    moved = []
    for ob in objects:
        keep = []
        for sym in ob["symbols"]:
            if holds(ob, sym[1], sym[2]):
                keep.append(sym)
            else:
                moved.append(sym)
        ob["symbols"] = keep
    orphans = []
    for sym in moved:
        owner = next((ob for ob in objects if holds(ob, sym[1], sym[2])),
                     None) or next((ob for ob in objects if any(
                         sn == sym[2] and st + ln == sym[1]
                         for (sn, _), (st, ln) in ob["parts"].items())), None)
        if owner is not None:
            owner["symbols"].append(sym)
        else:
            orphans.append(sym)
    # Function-local statics can share a name within an object: number the
    # later ones, as labels must be unique.
    for ob in objects:
        seen = collections.Counter()
        renamed = []
        for name, addr, secnum, glob in ob["symbols"]:
            seen[name] += 1
            if seen[name] > 1 and not glob:
                name = "%s.%d" % (name, seen[name])
            renamed.append((name, addr, secnum, glob))
        ob["symbols"] = renamed
    return objects, orphans


class Namer:
    """Names for main-memory addresses: an exported symbol at the address,
    or the nearest symbol below it in the same object part, as the
    referring object can see it."""

    def __init__(self, objects, sections, absolute=None, libs=()):
        self.absolute = absolute or {}  # address -> absolute symbol
        self.libs = set(libs)   # objects linked from libraries
        self.needed = set()     # those of them a part label was needed for
        self.parts = []     # (start, end, object index, section number)
        # (object, section number) -> [(address, name, global)]
        self.syms = collections.defaultdict(list)
        for k, ob in enumerate(objects):
            for (secnum, sname), (start, length) in ob["parts"].items():
                if start >= 0x80000000:
                    self.parts.append((start, start + length, k, secnum))
            for name, addr, secnum, glob in ob["symbols"]:
                self.syms[(k, secnum)].append((addr, name, glob))
        self.parts.sort()
        self.starts = [p[0] for p in self.parts]
        for v in self.syms.values():
            v.sort()

    def part_of(self, addr):
        i = bisect.bisect_right(self.starts, addr) - 1
        if i >= 0 and self.parts[i][0] <= addr < self.parts[i][1]:
            return self.parts[i]
        # The end of a part (one past its last byte).
        if i >= 0 and addr == self.parts[i][1]:
            return self.parts[i]
        return None

    def name(self, addr, me):
        part = self.part_of(addr)
        if part is None:
            return None
        start, _, k, secnum = part
        best = None
        for a, n, g in self.syms[(k, secnum)]:
            if a > addr:
                break
            if k in me or g:
                best = (a, n)
        if best is None or (k not in me and best[0] < start):
            best = None
        if (best is None or best[0] != addr) and addr in self.absolute:
            return quote(self.absolute[addr])
        if best is None and addr < 0x80010000:
            # The BIOS's fixed addresses: a number if nothing names them.
            return None
        if best is None:
            # A library object has only its own symbols: no part label.
            if k in self.libs:
                self.needed.add(k)
            best = (start, "__o%03d_%s" % (k, secnum))
        a, n = best
        return quote(n) + ("+%d" % (addr - a) if addr != a else "")


BRANCH = re.compile(r"^[{\s]*bra(\.[a-z])?\s.*?\$([0-9a-f]{8})\b")


def packets(tools, sec, start, length, cuts, work):
    """Disassembly of a part of a code section, started afresh at each
    address in cuts (its symbols) and at every branch target in the part,
    so that data in a code section neither hides labels nor misaligns the
    code after it."""
    raw = sec.data[start - sec.vaddr:start - sec.vaddr + length]
    cuts = {a for a in cuts if start < a < start + length}
    for _ in range(4):
        bounds = sorted({0, length} | {a - start for a in cuts})
        items = []
        for b0, b1 in zip(bounds, bounds[1:]):
            items += [(b0 + off, size, text) for off, size, text in
                      nd.disassemble(tools, raw[b0:b1], start + b0, work)]
        starts = {start + off for off, _, _ in items}
        more = set()
        for _, _, text in items:
            for line in (text or "").split("\n"):
                m = BRANCH.match(line)
                if m:
                    a = int(m.group(2), 16)
                    if start < a < start + length and a not in starts:
                        more.add(a)
        if not more - cuts:
            break
        cuts |= more
    return raw, items


def code_part(tools, group, k, sec, start, length, namer, work, cuts=()):
    """The packets of a part of a code section, with references named."""
    raw, items = packets(tools, sec, start, length, cuts, work)
    local = start < 0x80000000
    inside = {start + off for off, _, _ in items}
    targets = set()
    out = []
    for off, size, text in items:
        pkt = start + off
        if text is None:
            out.append(("dc", pkt, "\t.dc.b " + ",".join(
                "$%02x" % b for b in raw[off:off + size])))
            continue
        lines = []
        raw_pkt = False
        for line in text.split("\n"):
            line = line if line.startswith(("{", "}", "\t")) else "\t" + line
            m = re.match(r"^([{\s]*)([a-z_]+)(\.[a-z])?(\s.*)?$", line)
            op = m.group(2) if m else ""
            marker = m.group(3) or "" if m else ""

            def repl(mt):
                a = int(mt.group(1), 16)
                if op in ("bra", "jmp") and a in inside:
                    targets.add(a)
                    return "L%d_%08x" % (sec.index, a)
                if local or a < 0x80000000:
                    return mt.group(0)
                n = namer.name(a, group)
                return n if n else mt.group(0)

            if op == "bra" and marker != ".x" and not local:
                a = int(ADDRESS.search(line).group(1), 16)
                if a not in inside:
                    # A PC-relative branch out of the part has no
                    # relocation: it was data, or a jump to code the
                    # linker put at a fixed distance. Keep its bytes.
                    raw_pkt = True
            new = ADDRESS.sub(repl, line)
            if new != line and m and not local:
                if op == "bra" and not marker:
                    a = int(ADDRESS.search(line).group(1), 16)
                    if not line.rstrip().endswith(",nop"):
                        # The 16-bit form reaches -128..126 bytes from the
                        # packet for a condition, -1024..1022 without.
                        cond = re.match(r"^[{\s]*bra\s+([a-z]+),", line)
                        lo, hi = (-128, 126) if cond and \
                            cond.group(1) != "t" else (-1024, 1022)
                        if not lo <= a - pkt <= hi:
                            new = new.replace(op, op + ".l", 1)
                elif op in ("jsr", "jmp") and not marker:
                    new = new.replace(op, op + ".x", 1)
            lines.append(new)
        if raw_pkt:
            out.append(("dc", pkt, "\t.dc.b " + ",".join(
                "$%02x" % b for b in raw[off:off + size]) + "\t; " +
                " ".join(l.strip() for l in text.split("\n"))))
            continue
        out.append(("code", pkt, "\n".join(lines)))
    return out, targets


def write_part(text, k, sec, start, length, symbols, namer, tools, work,
               exported, group=None):
    """Appends the source of object k's part of sec at [start, start +
    length) to text."""
    secnum = sec.index
    group = group or {k}
    syms = sorted((a, n, g) for n, a, s, g in symbols
                  if s == secnum and start <= a <= start + length)
    text.append("\n\t.section %s" % sec.name)
    # The linker starts each object's part on its alignment: as much of
    # the start address's alignment as a cache line.
    # The linker aligns both the load and the run address, and a section
    # starts on the largest alignment of its parts: no part is aligned more
    # than its section's start.
    load = sec.paddr + (start - sec.vaddr)
    align = 1
    while align < 5 and not (load | start | sec.paddr | sec.vaddr) & \
            ((2 << align) - 1):
        align += 1
    text.append("\t.alignlog %d" % align)
    if start < 0x80000000 and sec.is_text:
        text.append("\t.origin $%08x" % start)
    label = "__o%03d_%d" % (k, secnum)
    if label in exported:
        label += "_%x" % start
    text += ["\t.export %s" % label, "%s:" % label]
    exported.add(label)
    for a, n, g in syms:
        if g and n not in exported:
            text.append("\t.export %s" % quote(n))
            exported.add(n)
    at = {}
    for a, n, g in syms:
        at.setdefault(a, []).append(n)
    if sec.is_text and sec.data is not None:
        body, targets = code_part(tools, group, k, sec, start, length,
                                  namer, work, [a for a, _, _ in syms])
        for kind, pkt, line in body:
            for n in at.pop(pkt, []):
                text.append("%s:" % quote(n))
            if pkt in targets:
                text.append("L%d_%08x:" % (secnum, pkt))
            text.append(line)
        for n in at.pop(start + length, []):
            text.append("%s:" % quote(n))
    elif sec.data is not None:
        pos = start
        for a in sorted(at) + [start + length]:
            if a > pos:
                text.append('\t.incbin "%s.bin",%d,%d' % (
                    sec.name, pos - sec.vaddr, a - pos))
                pos = a
            for n in at.pop(a, []):
                text.append("%s:" % quote(n))
    else:
        pos = start
        for a in sorted(at) + [start + length]:
            if a > pos:
                text.append("\t.space %d" % (a - pos))
                pos = a
            for n in at.pop(a, []):
                text.append("%s:" % quote(n))
    for a, ns in at.items():
        for n in ns:
            text.append("; %s at $%08x is not at a packet" % (n, a))


class Members:
    """The members of the archives and objects in some directories, by
    their sections' sizes."""

    def __init__(self, dirs):
        self.index = collections.defaultdict(list)
        self.by_ref = {}
        self.by_glob = {}
        for label, d in dirs:
            for f in sorted(os.listdir(d)):
                path = os.path.join(d, f)
                if not f.endswith((".a", ".o")):
                    continue
                with open(path, "rb") as fh:
                    members = nd.read_archive(fh.read()) if f.endswith(
                        ".a") else [(None, fh.read())]
                for name, data in members:
                    try:
                        c = nd.Coff(name or f, data)
                    except ValueError:
                        continue
                    if not c.is_object:
                        continue
                    key = tuple(sorted((s.name, s.size) for s in c.sections
                                       if s.size))
                    glob = frozenset(s.name for s in c.defined_symbols()
                                     if s.sclass == C_EXT)
                    ref = "%s/%s" % (label, f) + ("(%s)" % name if name
                                                  else "")
                    self.index[key].append((ref, glob, c))
                    self.by_ref[ref] = c
                    if glob:
                        self.by_glob.setdefault(glob, ref)

    def coff(self, ref):
        return self.by_ref[ref]

    def like(self, ob):
        """A member defining the same global symbols as object ob."""
        return self.by_glob.get(frozenset(n for n, _, _, g in ob["symbols"]
                                          if g))

    def find(self, ob, coff):
        """The member that object ob of coff is, or None, and the padding
        the object has where the member differs: {section: (offset, hex
        bytes)}, or None.

        The VM Labs tools padded a section's end with whatever was in
        memory, so a member that differs from the object only there, one of
        the two holding zeros, is the same build."""
        key = tuple(sorted((sname, ln) for (_, sname), (_, ln)
                           in ob["parts"].items()))
        glob = frozenset(n for n, _, _, g in ob["symbols"] if g)
        for ref, g, c in self.index.get(key, []):
            if g != glob:
                continue
            pads = {}
            for (secnum, sname), (st, ln) in ob["parts"].items():
                sec = coff.sections[secnum - 1]
                mine = c.section(sname)
                if sec.data is None:
                    continue
                if mine.data is None:
                    break
                _, mask = nd.masked(mine.data, mine.relocs, 0)
                got = sec.data[st - sec.vaddr:st - sec.vaddr + ln]
                diffs = [i for i, (a, b, m) in enumerate(
                    zip(got, mine.data, mask)) if (a ^ b) & m]
                if not diffs:
                    continue
                lo = diffs[0]
                # (or junk in code's last halfword, where llama leaves junk
                # too)
                if lo < ln - 16 or not (not any(got[lo:])
                                        or not any(mine.data[lo:])
                                        or mine.is_text and lo >= ln - 2):
                    break
                pads[sname] = (lo, got[lo:].hex())
            else:
                # The libraries in the order given: a rebuilt one before the
                # SDK's own, even if it differs in end padding.
                return ref, pads or None
        return None, None


    def whole(self, coff, objects):
        """Members that are whole sections of coff no object holds: an MPE
        program assembled where it runs, stripped of its .file (NISE's
        sound engine). Their every section is a section of coff of the same
        name and size (one without contents rounded up to 16 bytes, as vmld
        does) with the same bytes, and they have no relocations. Returns
        [(ref, parts)], parts as read_objects gives them."""
        held = {sn for ob in objects for (sn, _) in ob["parts"]}
        free = {s.name: s for s in coff.sections
                if s.size and s.index not in held}
        out, taken = [], set()
        for entries in self.index.values():
            for ref, _, c in entries:
                secs = [x for x in c.sections if x.size]
                if any(x.relocs for x in c.sections) or not any(
                        x.is_text for x in secs):
                    continue
                parts = {}
                for x in secs:
                    p = free.get(x.name)
                    if p is None or p.name in taken:
                        break
                    if x.data is None:
                        if p.data is not None or \
                                p.size != (x.size + 15) // 16 * 16:
                            break
                    elif p.data != x.data:
                        break
                    parts[(p.index, p.name)] = (p.vaddr, p.size)
                else:
                    taken.update(n for _, n in parts)
                    out.append((ref, parts))
                    break
        return out


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tools", required=True)
    ap.add_argument("--libs", action="append", default=[])
    ap.add_argument("--markdown", help="write a list of the objects here")
    ap.add_argument("program")
    ap.add_argument("outdir")
    args = ap.parse_args()
    tools = os.path.abspath(args.tools)
    with open(args.program, "rb") as f:
        data = f.read()
    coff = nd.Coff(args.program, data)
    objects, orphans = read_objects(data)
    members = Members([spec.split("=", 1) for spec in args.libs])
    found = {k: members.find(ob, coff) for k, ob in enumerate(objects)
             if ob["parts"]}
    libs = {k: ref for k, (ref, _) in found.items()}
    pads = {k: pad for k, (_, pad) in found.items() if pad}
    # Sections of their own that a member is, after the objects.
    for ref, parts in members.whole(coff, objects):
        libs[len(objects)] = ref
        objects.append(dict(file=ref, parts=parts, symbols=[]))
    # vmld rounds a section without contents (bss...) up to 16 bytes: the
    # last part of one takes the rest.
    for sec in coff.sections:
        if sec.data is not None or not sec.size:
            continue
        last = max(((ob, key) for ob in objects for key in ob["parts"]
                    if key[0] == sec.index),
                   key=lambda okey: okey[0]["parts"][okey[1]][0],
                   default=None)
        if last:
            ob, key = last
            st, ln = ob["parts"][key]
            if 0 < sec.vaddr + sec.size - (st + ln) < 16:
                ob["parts"][key] = (st, sec.vaddr + sec.size - st)
    # Absolute symbols other objects can be linked against: those library
    # members define, and the linker's _<section>_start and _<section>_rta.
    used = {}
    for ref in libs.values():
        if ref:
            used[ref] = members.coff(ref)
    defined = {s.name for c in used.values() for s in c.symbols
               if s.secnum == -1 and s.sclass == C_EXT}
    sections = {s.name for s in coff.sections}
    absolute = {}
    for sym in sorted((s for s in coff.symbols
                       if s.secnum == -1 and s.sclass == C_EXT),
                      key=lambda s: (s.name not in defined,
                                     not s.name.endswith("_start"))):
        m = re.match(r"^_(.+)_(start|rta)$", sym.name)
        if sym.name in defined or (m and m.group(1) in sections):
            absolute.setdefault(sym.value, sym.name)
    while True:
        namer = Namer(objects, coff.sections, absolute,
                      [k for k, v in libs.items() if v])
        write_objects(args, tools, coff, objects, orphans, libs, pads,
                      namer)
        if not namer.needed:
            break
        for k in namer.needed:
            print("%s: other objects refer into it, so it is split too"
                  % libs[k])
            libs[k] = None
    if args.markdown:
        write_markdown(args, objects, libs, pads, members)


def write_markdown(args, objects, libs, pads, members):
    rows = []
    for k, ob in enumerate(objects):
        if not ob["parts"]:
            continue
        size = sum(ln for _, ln in ob["parts"].values())
        if libs[k]:
            where, note = "`%s`" % libs[k], ""
            if k in pads:
                note = "end padding: %s" % ", ".join(
                    "%s `%s`" % (sname, hexb)
                    for sname, (_, hexb) in sorted(pads[k].items()))
        else:
            where = "source"
            like = members.like(ob)
            note = "another build of `%s`" % like if like else ""
        rows.append("| %d | `%s` | %d | %s | %s |" % (
            k, ob["file"].replace("|", "\\|"), size, where, note))
    linked = sum(1 for v in libs.values() if v)
    with open(args.markdown, "w") as f:
        f.write("# Objects\n\nThe objects of `%s` in link order, from its "
                "symbol table (`nuon-objsplit.py`): %d linked from "
                "libraries, %d assembled from source.\n\n"
                "| # | File | Bytes | From | Notes |\n"
                "|---|---|---|---|---|\n" % (
                    os.path.basename(args.program), linked,
                    len(rows) - linked))
        f.write("\n".join(rows) + "\n")


def write_objects(args, tools, coff, objects, orphans, libs, pads,
                      namer):
    os.makedirs(args.outdir, exist_ok=True)
    names = []
    with tempfile.TemporaryDirectory() as work:
        for k, ob in enumerate(objects):
            if not ob["parts"]:
                continue
            if libs[k] and k in pads:
                names.append({"lib": libs[k], "pad": pads[k]})
                continue
            if libs[k]:
                names.append(libs[k])
                continue
            base = re.sub(r"[^A-Za-z0-9_.-]", "_",
                          os.path.basename(ob["file"].replace("\\", "/")))
            fname = "%03d-%s.s" % (k, base)
            names.append(fname)
            text = ["; %s (object %d of the link)" % (ob["file"], k)]
            exported = set()
            for (secnum, sname), (start, length) in sorted(
                    ob["parts"].items(), key=lambda kv: kv[1][0]):
                write_part(text, k, coff.sections[secnum - 1], start, length,
                           ob["symbols"], namer, tools, work, exported)
            with open(os.path.join(args.outdir, fname), "w") as f:
                f.write("\n".join(text) + "\n")
        # What no object holds: sections of their own (NISE's MPE code),
        # common symbols, and other stretches longer than alignment.
        k = len(objects)
        text = ["; parts of the program no object's section symbols cover"]
        exported = set()
        found = False
        for sec in coff.sections:
            if sec.size == 0:
                continue
            covered = sorted((st, st + ln) for ob in objects
                             for (sn, _), (st, ln) in ob["parts"].items()
                             if sn == sec.index)
            pos = sec.vaddr
            gaps = []
            for st, en in covered + [(sec.vaddr + sec.size,) * 2]:
                if st - pos >= 32 or (st > pos and any(
                        pos <= a < st for _, a, sn, _ in orphans
                        if sn == sec.index)):
                    gaps.append((pos, st - pos))
                pos = max(pos, en)
            for start, length in gaps:
                found = True
                write_part(text, k, sec, start, length, orphans, namer,
                           tools, work, exported)
        if found:
            names.append("%03d-unowned.s" % k)
            with open(os.path.join(args.outdir, names[-1]), "w") as f:
                f.write("\n".join(text) + "\n")
    for f in os.listdir(args.outdir):
        if f.endswith(".s") and f not in names:
            os.unlink(os.path.join(args.outdir, f))
    layout = dict(objects=names, sections=[
        dict(name=s.name, paddr=s.paddr, vaddr=s.vaddr, size=s.size,
             flags=s.flags, nobits=s.data is None) for s in coff.sections])
    with open(os.path.join(args.outdir, "link.json"), "w") as f:
        json.dump(layout, f, indent=1)
    print("%d objects, %d of them from libraries" % (
        len(names), sum(1 for v in libs.values() if v)))


if __name__ == "__main__":
    main()
