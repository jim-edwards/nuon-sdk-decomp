#!/usr/bin/env python3
"""Find where the library objects in a program without a symbol table are,
and check that each one, linked there, is byte for byte the original.

nuon-sigscan.py --symbols names the library functions it finds in a program
and the archive member each comes from. For each member, this works out
where all of its sections were linked: its code from where its functions
are, and its other sections (data, rodata, bss...) and the external
symbols it uses from its relocations, by linking it once at known places
(the others at made-up ones) and comparing each relocated field with the
original's. It then links the member where it found everything with
nuon-ld and compares every section with the program's bytes there.

The members whose every section comes out identical are written to OUT
(JSON): for each, the archive and member, its sections' addresses and
sizes, and the addresses of the symbols it imports, which is what
nuon-relink.py needs to link it into the program in place of the
original's bytes.

Members with no relocations at all, whose code section has a run address
of its own (programs for an MPE, assembled where they run, like NISE's
sound engine), have no functions sigscan names: each is placed where every
one of its sections with contents is found in the program, once each.

usage: nuon-libplace.py --tools DIR --libs LABEL=DIR... --symbols SYM
                        [--markdown OUT.md] PROGRAM OUT.json
"""
import argparse
import collections
import json
import os
import re
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402

DUMMY = 0x10000000      # where unknown sections and symbols go at first
NUMBER = re.compile(r"\$[0-9a-f]+|#-?[0-9]+")


def number(tok):
    tok = tok.lstrip("#")
    return int(tok[1:], 16) if tok.startswith("$") else int(tok)


def read_symbols(path):
    """{(archive, member): [(name, address, label)]} from a .sym file."""
    members = collections.defaultdict(list)
    for line in open(path):
        if line.startswith("#") or "#" not in line:
            continue
        head, _, note = line.partition("#")
        parts, note = head.split(), note.split()
        if len(parts) < 2 or not note or "(" not in note[0]:
            continue
        lib, member = note[0].rstrip(")").split("(")
        label = note[1].rstrip(",") if len(note) > 1 else "?"
        members[(lib, member)].append((parts[1], int(parts[0], 16), label))
    return members


def numbers(tools, raw, vaddr, work):
    """{offset: [numbers]} of each instruction in raw, disassembled at
    vaddr."""
    return {o: [number(t) for t in NUMBER.findall(text or "")]
            for o, _, text in nd.disassemble(tools, raw, vaddr, work)}


def place(prog, obj, funcs, tools, work):
    """(places, symbols, note): where obj's sections and imports are in
    prog, from the functions found at funcs [(name, address)]."""
    coff = nd.Coff("m", obj)
    text = coff.section("text")
    if text is None or not text.size:
        return None, None, "no code"
    at = {f.name[1:] if f.name.startswith("_") else f.name: f.start
          for f in nd.functions(coff)}
    bases = collections.Counter(a - at[n] for n, a in funcs if n in at)
    if not bases:
        return None, None, "none of its functions found"
    base = bases.most_common(1)[0][0]
    others = [s for s in coff.sections if s is not text and s.size]
    places = {text.name: base}
    dummy = {}
    for k, s in enumerate(others):
        dummy[s.name] = DUMMY * (k + 1)
    ext = sorted({r.target for s in coff.sections for r in s.relocs
                  if not r.target.startswith("<")})
    for k, s in enumerate(ext):
        dummy[s] = DUMMY * (len(others) + 1) + 0x100000 * k
    trial = nd.link_at(tools, work, os.path.join(work, "m.o"),
                       dict(places, **{s.name: dummy[s.name]
                                       for s in others}),
                       {s: dummy[s] for s in ext}, "trial")
    if trial is None:
        return None, None, "did not link"
    psec = section_at(prog, base)
    if psec is None:
        return None, None, "code outside the program"
    orig = psec.data[base - psec.vaddr:base - psec.vaddr + text.size]
    tnums = numbers(tools, trial.section(text.name).data, base, work)
    onums = numbers(tools, orig, base, work)
    starts = sorted(tnums)
    votes = collections.defaultdict(collections.Counter)
    for r in text.relocs:
        tgt = r.target.strip("<>") if r.target.startswith("<") else r.target
        if tgt == text.name:
            continue
        ins = max((o for o in starts if o <= r.offset), default=None)
        if ins is None or ins not in onums:
            continue
        diffs = [(o, t) for o, t in zip(onums[ins], tnums[ins]) if o != t]
        if len(diffs) == 1 and tgt in dummy:
            o, t = diffs[0]
            votes[tgt][(o - t + dummy[tgt]) & 0xffffffff] += 1
        elif not diffs and tgt in dummy:
            votes[tgt][dummy[tgt]] += 1
    found = {t: c.most_common(1)[0][0] for t, c in votes.items()}
    # 32-bit words in the other sections, once those are placed.
    for s in others:
        if s.name not in found or not s.relocs:
            continue
        p = section_at(prog, found[s.name])
        t = trial.section(s.name)
        if p is None or t is None or t.data is None:
            continue
        for r in s.relocs:
            tgt = r.target.strip("<>") if r.target.startswith("<") \
                else r.target
            if tgt not in dummy or r.kind != nd.RELOC_DATA32:
                continue
            o = found[s.name] - p.vaddr + r.offset
            ov = int.from_bytes(p.data[o:o + 4], "big")
            tv = int.from_bytes(t.data[r.offset:r.offset + 4], "big")
            votes[tgt][(ov - tv + dummy[tgt]) & 0xffffffff] += 1
    found = {t: c.most_common(1)[0][0] for t, c in votes.items()}
    for s in others:
        if s.name not in found:
            return None, None, "no reference to its %s" % s.name
        places[s.name] = found[s.name]
    symbols = {}
    for s in ext:
        if s not in found:
            return None, None, "no reference to %s" % s
        symbols[s] = found[s]
    final = nd.link_at(tools, work, os.path.join(work, "m.o"), places,
                       symbols, "final")
    if final is None:
        return None, None, "did not link at the places found"
    for s in [text] + others:
        got = final.section(s.name)
        if s.name == "bss" or got.data is None:
            continue
        p = section_at(prog, places[s.name])
        if p is None:
            return None, None, "%s outside the program" % s.name
        o = places[s.name] - p.vaddr
        if p.data[o:o + len(got.data)] != got.data:
            return None, None, "%s differs" % s.name
    return places, symbols, None


def place_whole(prog, coff):
    """{section: address} for a member with no relocations whose code runs
    at its own address, from where its sections' bytes are in prog; None if
    it isn't such a member or isn't there exactly once."""
    secs = [x for x in coff.sections if x.data is not None and x.size]
    if not secs or any(x.relocs for x in coff.sections) or \
            not any(x.is_text and x.vaddr for x in secs):
        return None
    places = {}
    for x in secs:
        found = []
        for ps in prog.sections:
            if ps.data is None:
                continue
            i = ps.data.find(x.data)
            while i >= 0 and len(found) < 2:
                found.append(ps.vaddr + i)
                i = ps.data.find(x.data, i + 1)
        if len(found) != 1:
            return None
        places[x.name] = found[0]
    return places


def section_at(coff, address):
    for s in coff.sections:
        if s.data and s.vaddr <= address < s.vaddr + s.size:
            return s
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tools", required=True)
    ap.add_argument("--libs", action="append", default=[])
    ap.add_argument("--symbols", required=True)
    ap.add_argument("--markdown")
    ap.add_argument("program")
    ap.add_argument("out")
    args = ap.parse_args()
    tools = os.path.abspath(args.tools)
    libs = dict(s.split("=", 1) for s in args.libs)
    with open(args.program, "rb") as f:
        prog = nd.Coff(args.program, f.read())
    archives = {}
    placed, missed = [], []
    with tempfile.TemporaryDirectory(prefix="libplace-") as work:
        for (lib, member), funcs in sorted(
                read_symbols(args.symbols).items(),
                key=lambda kv: min(a for _, a, _ in kv[1])):
            # Each build that has the member, those the functions were
            # found in first.
            labels = [l for l in dict.fromkeys(l for _, _, l in funcs)
                      if l in libs]
            labels += [l for l in libs if l not in labels]
            why = "in no --libs build"
            for label in labels:
                path = os.path.join(libs[label], lib)
                if path not in archives:
                    archives[path] = {}
                    if os.path.exists(path):
                        with open(path, "rb") as f:
                            archives[path] = dict(nd.read_archive(f.read()))
                data = archives[path].get(member)
                if data is None:
                    continue
                with open(os.path.join(work, "m.o"), "wb") as f:
                    f.write(data)
                places, symbols, why = place(
                    prog, data, [(n, a) for n, a, _ in funcs], tools, work)
                if not why:
                    break
            if why:
                missed.append((lib, member, why))
                continue
            coff = nd.Coff(member, data)
            placed.append({"lib": "%s/%s(%s)" % (label, lib, member),
                           "sections": {s.name: [places[s.name], s.size]
                                        for s in coff.sections
                                        if s.name in places},
                           "symbols": symbols})
        # Programs for an MPE, found by their bytes.
        done = {p["lib"].split("/", 1)[1] for p in placed}
        for label, d in libs.items():
            for lib in sorted(os.listdir(d)) if os.path.isdir(d) else []:
                path = os.path.join(d, lib)
                if not lib.endswith(".a"):
                    continue
                if path not in archives:
                    with open(path, "rb") as f:
                        archives[path] = dict(nd.read_archive(f.read()))
                for member, data in archives[path].items():
                    if "%s(%s)" % (lib, member) in done:
                        continue
                    try:
                        coff = nd.Coff(member, data)
                    except Exception:
                        continue
                    places = place_whole(prog, coff)
                    if not places:
                        continue
                    done.add("%s(%s)" % (lib, member))
                    placed.append({"lib": "%s/%s(%s)" % (label, lib, member),
                                   "sections": {n: [a, coff.section(n).size]
                                                for n, a in places.items()},
                                   "symbols": {}})
    with open(args.out, "w") as f:
        json.dump({"objects": placed}, f, indent=1)
    print("%s: %d library objects placed, %d not" % (
        os.path.basename(args.program), len(placed), len(missed)))
    if args.markdown:
        with open(args.markdown, "w") as f:
            f.write("# Library objects\n\nWritten by nuon-libplace.py.\n\n"
                    "| Object | Code at | Sections |\n|---|---|---|\n")
            for p in placed:
                f.write("| `%s` | $%08x | %s |\n" % (
                    p["lib"], p["sections"].get("text", min(
                        p["sections"].values()))[0], ", ".join(
                        "%s $%08x" % (n, a) for n, (a, _) in
                        sorted(p["sections"].items()))))
            if missed:
                f.write("\nNot placed:\n\n")
                for lib, member, why in missed:
                    f.write("- `%s(%s)`: %s\n" % (lib, member, why))


if __name__ == "__main__":
    main()
