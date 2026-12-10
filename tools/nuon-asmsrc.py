#!/usr/bin/env python3
"""Write llama source for a VM Labs assembly object (a member with no
source), as a starting point for its hand-written source.

The object's code is disassembled with nuon-llvm's llvm-objdump and its
symbols, equates and relocations put back: labels at their offsets (names
from a .module as module labels, equates of a module under it), branch
targets with no symbol as local (`) labels, relocated operands (jump
targets, load and store addresses, extended immediates, matched to the
relocation's kind in instruction order) as the symbols they refer to.
Long unconditional branches are written bra t,; a section with a run
address gets its .origin (and is disassembled there), one aligned more
than llama would align it gets its .align, and one of zeros with neither
the text nor the data flag only reserves space (.ds). Packets keep their
braces; the cache padding llama -c adds (pad, and the zeros that end a
code section) is left out, since llama adds it again. The flags to
assemble with are the original's: -c for cache-padded code.

With --verify LLAMA, the source is assembled (--flags) and compared with
the object; a packet the llama we have encodes differently (it shortens
some immediates the original kept long) is written as the original's
words, its instruction in a comment, until the code is the same.

usage: nuon-asmsrc.py --tools DIR [--verify LLAMA [--flags "..."]]
                      OBJECT|ARCHIVE(MEMBER) [-o OUT]
"""
import argparse
import os
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402

STYP_DATA = 0x40
TARGET = re.compile(r"\$([0-9a-f]{8})\b")
BRANCH = re.compile(r"^\s*(bra|jsr|jmp)\b")


def load(spec):
    m = re.match(r"^(.*)\((.*)\)$", spec)
    if m:
        with open(m.group(1), "rb") as f:
            members = dict(nd.read_archive(f.read()))
        return nd.Coff(m.group(2), members[m.group(2)])
    with open(spec, "rb") as f:
        return nd.Coff(os.path.basename(spec), f.read())


def hexval(v):
    return "$%x" % v if v > 9 else str(v)


def source(coff, tools, raw=(), marks=False, cache=True):
    out = []
    names = {}                  # (section, offset) -> [symbol]
    equates = []
    exported = []
    for s in coff.symbols:
        if s.secnum == nd.N_ABS:
            if s.sclass == nd.C_EXT:
                exported.append(s.name)
            equates.append("%s = %s" % (s.name, hexval(s.value)))
        elif s.secnum > 0 and not s.name.startswith("."):
            names.setdefault((s.secnum, s.value), []).append(s.name)
            if s.sclass == nd.C_EXT:
                exported.append(s.name)
    defined = {n for v in names.values() for n in v} | {
        s.name for s in coff.symbols if s.secnum == nd.N_ABS}
    imported = sorted({r.target for sec in coff.sections for r in sec.relocs
                       if not r.target.startswith("<")
                       and r.target not in defined})
    out += ["\t.import\t%s" % n for n in imported]
    out += ["\t.export\t%s" % n for n in exported]
    # Equates, those of a .module under it (llama prefixes their names).
    plain = [e for e in equates if "%" not in e.split(" = ")[0]]
    if plain:
        out += [""] + plain
    for mod in sorted({e.split("%")[0] for e in equates
                       if "%" in e.split(" = ")[0]}):
        out += ["", "\t.module\t%s" % mod]
        out += [e.split("%", 1)[1] for e in equates
                if e.split("%")[0] == mod and "%" in e.split(" = ")[0]]
        out += ["\t.module"]
    module = None

    def label(secnum, off):
        for n in names.get((secnum, off), []):
            return n.split("%")[-1]
        return None
    label.names = names

    with tempfile.TemporaryDirectory() as work:
        for sec in coff.sections:
            out += ["", "\t.segment\t%s" % sec.name]
            if not sec.size:
                # An empty section, there for its labels
                # (___EH_FRAME_BEGIN__ in crt0's exceptb).
                out += [""] + ["%s:" % n.split("%")[-1]
                               for n in names.get((sec.index, 0), [])]
                continue
            if sec.vaddr != sec.paddr:
                out.append("\t.origin\t$%x" % sec.vaddr)
            # The section's alignment, from its flags, when more than the
            # scalar alignment llama gives data.
            align = 1 << (sec.flags >> 16).bit_length() - 1 \
                if sec.flags >> 16 else 4
            # (Code gets 8 from llama, or 32 with -c: those need nothing.)
            if (align > 4 and not sec.is_text) or (
                    sec.is_text and align not in (8, 32 if cache else 8)):
                out.append({8: "\t.align.sv", 16: "\t.align.v"}.get(
                    align, "\t.align\t%d" % align))
            out.append("")
            # A section of zeros with neither the text nor the data flag only
            # reserves space (.ds), labels and all.
            if sec.data is None or (
                    not sec.flags & (nd.STYP_TEXT | STYP_DATA)
                    and not sec.relocs and not any(sec.data)):
                out += reserve(sec, names)
                continue
            # Code with a run address (.origin) is disassembled there, so
            # its absolute jumps within it become labels.
            base = sec.vaddr if sec.vaddr != sec.paddr else 0
            items = (by_label(sec, base, names, tools, work)
                     if sec.is_text
                     else [(o, 4, None) for o in range(0, sec.size, 4)])
            # The cache padding at the end.
            # (and junk in the last word that is no instruction: the VM
            # Labs tools padded with whatever was in memory).
            # (Not data after the last label: C's zeroed statics, in crt0.
            # And only for code assembled for the cache: a program linked
            # for an MPE ends its sections with the linker's zeros.)
            last = max([o for (n, o) in names
                        if n == sec.index and o < sec.size], default=None)
            keep = next((o for o, _, t in items if o == last and t is None),
                        sec.size)
            while cache and sec.is_text and items and (
                    not any(sec.data[items[-1][0]:])
                    or items[-1][2] is None
                    and items[-1][0] >= len(sec.data) - 4) and \
                    items[-1][0] >= len(sec.data) - 31 and \
                    items[-1][0] < keep:
                items.pop()
            locals_ = {}
            for off, size, text in items:
                for t in TARGET.findall(text or ""):
                    tgt = int(t, 16) - base
                    if 0 <= tgt <= sec.size and (sec.index, tgt) not in names:
                        locals_[tgt] = "`L%d_%x" % (sec.index, tgt)
            nocache = uncached(sec, items, base, names) if cache else {}
            cached = True
            for off, size, text in items:
                if off in nocache and nocache[off] == cached:
                    cached = not nocache[off]
                    out.append("\t.cache" if cached else "\t.nocache")
                for n in names.get((sec.index, off), []):
                    mod = n.split("%")[0] if "%" in n else None
                    if mod and mod != module:
                        out.append("\n\t.module\t%s" % mod)
                        module = mod
                    sep = "::" if False else ":"
                    out.append("%s%s" % (n.split("%")[-1], sep))
                if off in locals_:
                    out.append("%s:" % locals_[off])
                relocs = [r for r in sec.relocs
                          if off <= r.offset < off + size]
                if marks and text is not None:
                    out.append("\t; @%d:%x" % (sec.index, off))
                if text is None:
                    out.append(data_line(sec, off, min(size, sec.size - off),
                                         relocs, coff, label))
                    continue
                if (sec.index, off) in raw and not relocs:
                    # Written as the original's words: the llama we have
                    # encodes this packet differently.
                    words = sec.data[off:off + size]
                    out.append("\t.dc.w\t" + ",".join(
                        "$%04x" % int.from_bytes(words[i:i + 2], "big")
                        for i in range(0, len(words), 2)))
                    out += ["\t; " + l.strip() for l in text.split("\n")
                            if l.strip() not in ("", "}", "{")]
                    continue
                out += packet(text, relocs, sec, coff, label, locals_, base,
                              keep_pad=not cached)
            if not cached:
                out.append("\t.cache")
            # Labels at the end of the section.
            end = items[-1][0] + items[-1][1] if items else 0
            for off in sorted({o for (n, o) in names if n == sec.index
                               and o >= end} | {o for o in locals_
                                                 if o >= end}):
                out += ["%s:" % n.split("%")[-1]
                        for n in names.get((sec.index, off), [])]
                if off in locals_:
                    out.append("%s:" % locals_[off])
    return "\n".join(merge_data(out)) + "\n"


_DISASSEMBLY = {}


def disassemble(tools, data, base, work):
    """nd.disassemble, remembered (--verify writes the source many times)."""
    key = (bytes(data), base)
    if key not in _DISASSEMBLY:
        _DISASSEMBLY[key] = nd.disassemble(tools, data, base, work)
    return _DISASSEMBLY[key]


def by_label(sec, base, names, tools, work):
    """A code section's packets, (offset, size, text), from each label on:
    where a label falls inside a packet the code after it is disassembled
    from the label, and a labelled stretch that is no code (bytes that
    don't decode, or a word relocation where a packet would start, which
    no instruction's operand does: tables and C's static data) is words,
    text None."""
    items = disassemble(tools, sec.data, base, work)
    marks = sorted({o for (n, o) in names if n == sec.index} | {0})
    out = []
    for start, end in zip(marks, marks[1:] + [sec.size]):
        if start >= end:
            continue
        part = [it for it in items if start <= it[0] < end]
        if not part or part[0][0] != start or part[-1][0] + part[-1][1] > end:
            part = [(start + o, n, t) for o, n, t in disassemble(
                tools, sec.data[start:end], base + start, work)]
        starts = {o for o, _, _ in part}
        body = part
        while end == sec.size and body and not body[-1][2]:
            body = body[:-1]    # the padding at the end (dropped later)
        if not any(sec.data[start:end]) or any(
                not t for _, _, t in body) or any(
                r.kind == nd.RELOC_DATA32 and r.offset in starts
                for r in sec.relocs):
            part = []
            off = start
            while off < end:
                n = min(4 - off % 4, end - off)
                part.append((off, n, None))
                off += n
        out += part
    return out


def uncached(sec, items, base, names):
    """{offset: True or False} where code assembled with .nocache starts
    and ends (patch code that runs from MPE local memory, in crt0): the
    labelled stretches of code with a packet that crosses a 32-byte cache
    line, which llama only allows outside the cache, or with a padded
    packet that doesn't end a cache line, padding the cache doesn't
    explain, which the source must then have written."""
    if not sec.is_text:
        return {}
    code = [(off, size, text) for off, size, text in items if text]
    # Only code with a packet across a cache line was assembled outside the
    # cache; llama pads for other reasons too (branch delay slots).
    if not any((base + off) % 32 + size > 32 for off, size, _ in code):
        return {}
    odd = []
    for off, size, text in code:
        pads = sum(l.strip().lstrip("{").strip() == "pad"
                   for l in text.split("\n")) * 2
        # (llama pads a packet so that the next starts a cache line.)
        at = (base + off) % 32
        if at + size > 32 or pads and (at + size) % 32:
            odd.append(off)
    marks = sorted({o for (n, o) in names if n == sec.index} | {0})
    return {start: any(start <= o < end for o in odd)
            for start, end in zip(marks, marks[1:] + [sec.size])}


def reserve(sec, names):
    """.ds lines for a section that only reserves space, with its labels."""
    marks = sorted({off for (secnum, off) in names if secnum == sec.index}
                   | {0, sec.size})
    out = []
    for start, end in zip(marks, marks[1:]):
        out += ["%s:" % n.split("%")[-1] for n in names.get((sec.index, start),
                                                              [])]
        n = end - start
        out.append("\t.ds.s\t%d" % (n // 4) if n % 4 == 0 and start % 4 == 0
                   else "\t.ds.b\t%d" % n)
    out += ["%s:" % n.split("%")[-1] for n in names.get((sec.index, sec.size),
                                                          [])]
    return out


def merge_data(lines, per_line=8):
    """Consecutive .dc.s lines as one, up to per_line values."""
    res = []
    for line in lines:
        if line.startswith("\t.dc.s\t") and res and \
                res[-1].startswith("\t.dc.s\t") and \
                res[-1].count(",") < per_line - 1:
            res[-1] += "," + line[len("\t.dc.s\t"):]
        else:
            res.append(line)
    return res


def offset(n):
    return "" if not n else "+%s" % hexval(n) if n > 0 else "-%s" % hexval(-n)


def target_name(r, coff, label):
    if r.target.startswith("<"):
        # A label of that section: the one at the address, or the nearest,
        # plus the difference (llama refers to labels of the same file by
        # section either way).
        secnum = next(s.index for s in coff.sections
                      if "<%s>" % s.name == r.target)
        name = label(secnum, r.addend)
        if name:
            return name
        marks = sorted(o for (n, o) in label.names if n == secnum)
        if marks:
            near = min(marks, key=lambda o: (abs(r.addend - o), o))
            return label(secnum, near) + offset(r.addend - near)
        return "%s%s" % (r.target.strip("<>"), offset(r.addend))
    return r.target + offset(r.addend)


def data_line(sec, off, size, relocs, coff, label):
    if relocs:
        return "\t.dc.s\t%s" % target_name(relocs[0], coff, label)
    if size == 4 and off % 4 == 0:
        return "\t.dc.s\t%s" % hexval(int.from_bytes(sec.data[off:off + 4],
                                                     "big"))
    return "\t.dc.b\t" + ",".join(hexval(b) for b in sec.data[off:off + size])


# What each kind of relocation fills in: a jump target, a load or store
# address, or an immediate.
JUMP_KINDS = {1, 11}
MEM_KINDS = {3, 4, 5, 6, 7}
ADDRESS = re.compile(r"(?:^|(?<=[\s,]))\$([0-9a-f]+)\b")
IMMEDIATE = re.compile(r"(?<![<>])#(\$?-?[0-9a-f]+)\b")


def operand_class(line):
    """What a relocation could fill in in this instruction: a jump target,
    an absolute load or store address, or an extended (.x) immediate."""
    words = line.split()
    op = words[0].split(".")[0] if words else ""
    if op in ("jsr", "jmp", "bra"):
        return "jump" if TARGET.search(line) else None
    if op.startswith(("ld_", "st_")) and ADDRESS.search(line):
        return "mem"
    if words and words[0].endswith(".x") and IMMEDIATE.search(line):
        return "imm"
    return None


def long_immediate(line):
    """add and sub with a 32-bit immediate written so llama keeps it: llama
    gives the two-operand form the shortest encoding, the three-operand
    form (same register twice) the long one. The disassembly shows the long
    form as .x, or as a value no shorter form holds (0 to 1023 does)."""
    m = re.match(r"^(add|sub)(\.x)?\s+#(\$?-?[0-9a-f]+),(r\d+)$", line)
    if not m:
        return line
    v = m.group(3)
    try:
        n = int(v[1:], 16) if v.startswith("$") else int(v)
    except ValueError:
        return line
    if m.group(2) or not 0 <= n <= 1023:
        return "%s\t#%s,%s,%s" % (m.group(1), v, m.group(4), m.group(4))
    return line


def packet(text, relocs, sec, coff, label, locals_, base=0, keep_pad=False):
    """Source lines for one packet. Its pads are left to llama, which pads
    code that runs from the cache, except in .nocache code (keep_pad)."""
    lines = [l.strip().lstrip("{").strip() for l in text.split("\n")]
    lines = [l for l in lines
             if l and l != "}" and (keep_pad or l != "pad")]
    # Each relocation (in the order of the instructions it patches) goes to
    # the next instruction with an operand of its kind.
    owner = {}
    for r in sorted(relocs, key=lambda r: r.offset):
        want = ("jump" if r.kind in JUMP_KINDS else
                "mem" if r.kind in MEM_KINDS else "imm")
        for i, line in enumerate(lines):
            if i not in owner and operand_class(line) == want:
                owner[i] = r
                break
    res = []
    for i, line in enumerate(lines):
        kind = operand_class(line)
        line = long_immediate(line)
        line = re.sub(r"^(\w+)\.x\b", r"\1", line)
        r = owner.get(i)
        if r is not None:
            name = target_name(r, coff, label)
            pattern = {"jump": TARGET, "mem": ADDRESS,
                       "imm": IMMEDIATE}[kind]
            line = pattern.sub(("#" if pattern is IMMEDIATE else "")
                               + name.replace("\\", "\\\\"), line,
                               count=1)
        elif BRANCH.match(line) and TARGET.search(line):
            tgt = int(TARGET.search(line).group(1), 16) - base
            name = label(sec.index, tgt) or locals_.get(tgt)
            if name:
                line = TARGET.sub(name, line, count=1)
        if BRANCH.match(line):
            # The 32-bit form of an unconditional branch: llama only uses
            # it for one that names the condition t (true).
            line = re.sub(r"^bra\.l\s+(?![a-z0-9]+,)", "bra\tt,", line)
            line = re.sub(r"^(\w+)\.l\b", r"\1", line)
        res.append(line)
    if len(res) == 1:
        return ["\t" + res[0].replace(" ", "\t", 1)]
    return ["{\t" + res[0]] + ["\t" + l for l in res[1:]] + ["}"]


def first_difference(built, orig, tools, work):
    """(section number, packet offset) of the original's first packet that
    the built code encodes differently: the first whose size differs (later
    differences, such as branch displacements, follow from it), else the
    first whose bytes differ (relocated fields left out). None if none."""
    for sb in orig.sections:
        sa = built.section(sb.name)
        if not sb.is_text or sb.data is None or sa is None or sa.data is None:
            continue
        base = sb.vaddr if sb.vaddr != sb.paddr else 0
        pa = nd.disassemble(tools, sa.data, base, work)
        pb = nd.disassemble(tools, sb.data, base, work)
        for (oa, za, _), (ob, zb, _) in zip(pa, pb):
            if oa != ob:
                break
            if za != zb:
                return sb.index, ob
        _, mask = nd.masked(sb.data, sb.relocs, 0)
        for off, size, _ in pb:
            a = sa.data[off:off + size]
            b = sb.data[off:off + size]
            m = mask[off:off + size]
            if len(a) != len(b) or any((x ^ y) & z for x, y, z in
                                       zip(a, b, m)):
                return sb.index, off
    return None


def verify(coff, tools, llama, flags, tries=500):
    """Source for coff that llama (with flags) assembles to the same code:
    packets it encodes differently are written as the original's words."""
    raw = set()
    # Code assembled for the cache (-c) can have stretches that aren't.
    cache = any(re.match(r"-c\d*$", f) for f in flags)
    with tempfile.TemporaryDirectory() as work:
        for _ in range(tries):
            text = source(coff, tools, raw, marks=True, cache=cache)
            src = os.path.join(work, "v.s")
            obj = os.path.join(work, "v.o")
            with open(src, "w") as f:
                f.write(text)
            if os.path.exists(obj):
                os.unlink(obj)
            r = subprocess.run([llama] + flags + ["-o", obj, src], cwd=work,
                               capture_output=True, text=True)
            if r.returncode or not os.path.exists(obj):
                # Packets llama rejects (data in code, encodings it has no
                # syntax for, such as mv_s.l) become the original's words.
                bad = rejected(text, r.stdout + r.stderr) - raw
                if not bad:
                    return source(coff, tools, raw, cache=cache), \
                        "does not assemble"
                raw |= bad
                continue
            with open(obj, "rb") as f:
                built = nd.Coff("v", f.read())
            status = nd.compare(built, coff)[0]
            text = source(coff, tools, raw, cache=cache)
            if status in (nd.MATCH, nd.PAD, nd.FLAG):
                return text, status
            at = first_difference(built, coff, tools, work)
            if at is None or at in raw:
                return text, status
            raw.add(at)
        return source(coff, tools, raw, cache=cache), "differs"


def rejected(text, log):
    """The packets (section number, offset) at the lines llama's log reports
    errors on, from the "; @section:offset" marks before each packet."""
    lines = text.split("\n")
    found = set()
    for m in re.finditer(r":(\d+): ERROR", log):
        for i in range(int(m.group(1)) - 1, -1, -1):
            mark = re.match(r"\t; @(\d+):([0-9a-f]+)$", lines[i])
            if mark:
                found.add((int(mark.group(1)), int(mark.group(2), 16)))
                break
    return found


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tools", required=True)
    ap.add_argument("--verify", metavar="LLAMA",
                    help="check the source with this llama, writing packets "
                         "it encodes differently as the original's words")
    ap.add_argument("--flags", default="-fcoff -nologo -c -g",
                    help="llama's flags (for --verify, and -c: whether "
                         "code is assembled for the cache)")
    ap.add_argument("-o", dest="out")
    ap.add_argument("object")
    args = ap.parse_args()
    coff = load(args.object)
    tools = os.path.abspath(args.tools)
    if args.verify:
        text, status = verify(coff, tools, args.verify, args.flags.split())
        print("%s: %s" % (args.object, status), file=sys.stderr)
    else:
        text = source(coff, tools, cache=any(
            re.match(r"-c\d*$", f) for f in args.flags.split()))
    if args.out:
        with open(args.out, "w") as f:
            f.write(text)
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()
