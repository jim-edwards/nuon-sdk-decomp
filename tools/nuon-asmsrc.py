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

usage: nuon-asmsrc.py --tools DIR OBJECT|ARCHIVE(MEMBER) [-o OUT]
"""
import argparse
import os
import re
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


def source(coff, tools):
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

    with tempfile.TemporaryDirectory() as work:
        for sec in coff.sections:
            if not sec.size:
                continue
            out += ["", "\t.segment\t%s" % sec.name]
            if sec.vaddr != sec.paddr:
                out.append("\t.origin\t$%x" % sec.vaddr)
            # The section's alignment, from its flags, when more than the
            # scalar alignment llama gives data.
            align = 1 << (sec.flags >> 16).bit_length() - 1 \
                if sec.flags >> 16 else 4
            # (Code gets 8 from llama, or 32 with -c: those need nothing.)
            if (align > 4 and not sec.is_text) or (
                    sec.is_text and align not in (8, 32)):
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
            items = (nd.disassemble(tools, sec.data, base, work)
                     if sec.is_text
                     else [(o, 4, None) for o in range(0, sec.size, 4)])
            # The cache padding at the end.
            while sec.is_text and items and \
                    not any(sec.data[items[-1][0]:]) and \
                    items[-1][0] >= len(sec.data) - 31:
                items.pop()
            locals_ = {}
            for off, size, text in items:
                for t in TARGET.findall(text or ""):
                    tgt = int(t, 16) - base
                    if 0 <= tgt <= sec.size and (sec.index, tgt) not in names:
                        locals_[tgt] = "`L%d_%x" % (sec.index, tgt)
            for off, size, text in items:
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
                if text is None:
                    out.append(data_line(sec, off, min(size, sec.size - off),
                                         relocs, coff, label))
                    continue
                out += packet(text, relocs, sec, coff, label, locals_, base)
            # Labels at the end of the section.
            end = items[-1][0] + items[-1][1] if items else 0
            for off in sorted({o for (n, o) in names if n == sec.index
                               and o >= end}):
                out += ["%s:" % n.split("%")[-1]
                        for n in names[(sec.index, off)]]
    return "\n".join(merge_data(out)) + "\n"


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


def target_name(r, coff, label):
    if r.target.startswith("<"):
        secnum = next(s.index for s in coff.sections
                      if "<%s>" % s.name == r.target)
        name = label(secnum, r.addend)
        return name or "%s+%s" % (r.target.strip("<>"), hexval(r.addend))
    return r.target + ("+%s" % hexval(r.addend) if r.addend else "")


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


def packet(text, relocs, sec, coff, label, locals_, base=0):
    lines = [l.strip().lstrip("{").strip() for l in text.split("\n")]
    lines = [l for l in lines if l and l != "}" and l != "pad"]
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


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tools", required=True)
    ap.add_argument("-o", dest="out")
    ap.add_argument("object")
    args = ap.parse_args()
    text = source(load(args.object), os.path.abspath(args.tools))
    if args.out:
        with open(args.out, "w") as f:
            f.write(text)
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()
