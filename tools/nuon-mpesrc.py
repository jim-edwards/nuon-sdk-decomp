#!/usr/bin/env python3
"""Write assembly source for code that runs somewhere other than where it is
loaded: an MPE program kept in a program's main-memory image and copied to
an MPE's local memory to run, for a matching-decompilation project.

The bytes at OFFSET (SIZE of them) of the program's section are
disassembled at ORIGIN, the address they run at, with nuon-llvm's
llvm-objdump. Every address an instruction uses that is one of the block's
own instructions gets a label (from --names, else L_<address>), and the
instruction refers to the label; so does a table of such addresses that an
instruction loads the address of (a jump table), written as .dc.l.
Addresses --names gives outside the block (another program's entry
points, variables in data RAM) are referred to by name too, the names
defined as equates at the top. Bytes that aren't instructions are written
as .dc.b, runs of zeros as .space. The source is in the syntax llvm-mc
reads (-nuon-exact-encoding), with .origin ORIGIN.

--names FILE: lines "address name", # starting a comment, or equates
("name = $address"); a name given twice is the first. With --include
FILE, the equates for the names outside the block are left to FILE
(.include'd) instead.

With --verify, the source is assembled and compared with the bytes.

usage: nuon-mpesrc.py --tools DIR [--names FILE]... [--include FILE]
                      [--section NAME] [--verify] PROGRAM OFFSET SIZE ORIGIN
                      [-o OUT]
"""
import argparse
import os
import re
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402

ADDRESS = re.compile(r"\$([0-9a-f]{8})\b")
LABEL = re.compile(r"^[A-Za-z_][A-Za-z0-9_.]*$")


EQUATE = re.compile(r"^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\$([0-9a-fA-F]+)\s*(;.*)?$")


def read_names(paths):
    """{address: name} from files of "address name" lines (# starting a
    comment) or of equates ("name = $address", as an .include has them)."""
    names = {}
    for path in paths:
        with open(path) as f:
            for line in f:
                m = EQUATE.match(line.strip())
                if m:
                    names.setdefault(int(m.group(2), 16), m.group(1))
                    continue
                parts = line.split("#")[0].split()
                if len(parts) >= 2 and LABEL.match(parts[1]):
                    try:
                        names.setdefault(int(parts[0], 16), parts[1])
                    except ValueError:
                        pass
    return names


def disassemble(tools, data, origin, tables):
    """[(offset, size, text)] for data run at origin, the stretches in
    tables (offset ranges) left as None, the code around each disassembled
    from where it starts."""
    items = []
    cuts = sorted(tables) + [(len(data), len(data))]
    at = 0
    with tempfile.TemporaryDirectory() as work:
        for ts, te in cuts:
            if ts > at:
                # (llvm-objdump reads past a truncated last instruction)
                part = nd.disassemble(tools, data[at:ts] + bytes(8),
                                      origin + at, work)
                items += [(at + o, n, t) for o, n, t in part if o < ts - at]
            if te > ts:
                items.append((ts, te - ts, None))
            at = te
    return items


def find_tables(tools, data, origin):
    """Offset ranges of tables of code addresses in the code: what an
    instruction loads the address of (mv_s #address) without jumping
    there, when it holds two or more longs in a row that are addresses of
    the block's instructions (or 0)."""
    end = origin + len(data)
    items = disassemble(tools, data, origin, [])
    starts = {off for off, _, text in items if text is not None}
    jumped, loaded = set(), set()
    for off, _, text in items:
        for line in (text or "").split("\n"):
            for a in ADDRESS.findall(line):
                a = int(a, 16)
                if not origin <= a < end:
                    continue
                if re.match(r"^\{?\s*(bra|jmp|jsr)\b", line):
                    jumped.add(a)
                elif re.search(r"\bmv_s\s+#\$", line):
                    loaded.add(a)
    tables = []
    for a in sorted(loaded - jumped):
        off = a - origin
        n, real = off, 0
        while n + 4 <= len(data):
            w = int.from_bytes(data[n:n + 4], "big")
            if w and not (origin <= w < end and w - origin in starts):
                break
            real += bool(w)
            n += 4
        if real >= 2:
            tables.append((off, n))
    return tables


def source(tools, data, origin, names, include=None, title=None):
    """The source for data, run at origin, as a list of lines."""
    tables = find_tables(tools, data, origin)
    items = disassemble(tools, data, origin, tables)
    starts = {off for off, _, text in items if text is not None}
    table_at = dict(tables)
    end = origin + len(data)
    labels = {}
    used = set()
    refs = [a for off, _, text in items for a in ADDRESS.findall(text or "")]
    for ts, te in tables:
        labels[origin + ts] = None
        refs += ["%08x" % int.from_bytes(data[o:o + 4], "big")
                 for o in range(ts, te, 4)]
    for a in refs:
        a = int(a, 16)
        if origin <= a < end and (a - origin in starts or
                                  a - origin in table_at):
            labels[a] = names.get(a, "L_%04x" % (a & 0xffff))
        elif a in names and not origin <= a < end:
            used.add(a)
    for a, name in names.items():
        if origin <= a < end and a - origin in starts:
            labels[a] = name

    def refer(line):
        def sub(m):
            a = int(m.group(1), 16)
            if a in labels:
                return labels[a]
            if a in used:
                return names[a]
            return m.group(0)
        return ADDRESS.sub(sub, line)

    lines = ["; %s" % title] if title else []
    if include:
        lines.append("\t.include \"%s\"" % include)
    else:
        for a in sorted(used):
            lines.append("%s = $%08x" % (names[a], a))
    lines += ["", "\t.section code", "\t.origin $%08x" % origin, ""]
    zeros = 0
    for i, (off, size, text) in enumerate(items):
        if origin + off in labels:
            lines.append("%s:" % labels[origin + off])
        if off in table_at:
            # A table of code addresses: the labels, a long each.
            for o in range(off, off + size, 4):
                w = int.from_bytes(data[o:o + 4], "big")
                lines.append("\t.dc.l\t%s" % (labels.get(w) or w))
            continue
        # A run of zeros (padding, or space the program fills) is .space,
        # not that many `add r0,r0`.
        if data[off:off + size] == bytes(size):
            zeros += size
            if i + 1 < len(items):
                nxt, nsize, _ = items[i + 1]
                if data[nxt:nxt + nsize] == bytes(nsize) and \
                        origin + nxt not in labels:
                    continue
            if zeros >= 8:
                lines.append("\t.space %d" % zeros)
            else:
                lines += ["\tadd\tr0,r0"] * (zeros // 2)
            zeros = 0
            continue
        if text is None:
            lines.append("\t.dc.b " + ",".join(
                "$%02x" % b for b in data[off:off + size]))
            continue
        for t in text.split("\n"):
            lines.append(refer(t if t.startswith(("{", "}", "\t"))
                               else "\t" + t))
    return lines


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tools", required=True,
                    help="nuon-llvm bin directory (llvm-mc, llvm-objdump)")
    ap.add_argument("--names", action="append", default=[])
    ap.add_argument("--include")
    ap.add_argument("--section")
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("program")
    ap.add_argument("offset")
    ap.add_argument("size")
    ap.add_argument("origin")
    ap.add_argument("-o", dest="out")
    args = ap.parse_args()
    tools = os.path.abspath(args.tools)
    with open(args.program, "rb") as f:
        coff = nd.Coff(args.program, f.read())
    sec = coff.section(args.section) if args.section else next(
        s for s in coff.sections if s.data is not None)
    off, size, origin = (int(v, 0) for v in (args.offset, args.size,
                                              args.origin))
    data = sec.data[off:off + size]
    lines = source(tools, data, origin, read_names(args.names), args.include,
                   "%s +$%x: %d bytes, run at $%08x (loaded at $%08x)"
                   % (sec.name, off, size, origin, sec.vaddr + off))
    text = "\n".join(lines) + "\n"
    if args.out:
        with open(args.out, "w") as f:
            f.write(text)
    else:
        sys.stdout.write(text)
    if args.verify:
        path = os.path.abspath(args.out) if args.out else None
        with tempfile.TemporaryDirectory() as work:
            if path is None:
                path = os.path.join(work, "src.s")
                with open(path, "w") as f:
                    f.write(text)
            got = nd.assemble_section(tools, path, work)
        if got == data:
            print("%s: identical" % (args.out or "source"), file=sys.stderr)
        else:
            n = min(len(got), len(data))
            first = next((i for i in range(n) if got[i] != data[i]), n)
            print("differs: %d bytes, original %d; first difference at "
                  "$%08x" % (len(got), len(data), origin + first),
                  file=sys.stderr)
            sys.exit(1)


if __name__ == "__main__":
    main()
