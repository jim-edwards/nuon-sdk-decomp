#!/usr/bin/env python3
"""Report which library functions in programs are rebuilt exactly from
source.

Each program comes with a symbol file of its library functions (as
nuon-sigscan.py --symbols writes, "address name # library(member) ...").
Each --rebuilt LABEL=DIR is a directory of archives rebuilt from source
(nuon-libmatch.py --archive-dir), for example with the SDK's own tools and
flags, or with a game's compiler fixups. A library function is rebuilt from
source when one of those archives has a function of that name whose code is
the program's at that address, relocated fields aside.

usage: nuon-libcover.py --rebuilt LABEL=DIR [--rebuilt ...]
                        [--markdown OUT] PROGRAM=SYMBOLS...
"""
import argparse
import collections
import contextlib
import importlib.util
import io
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402


def load_sigscan():
    spec = importlib.util.spec_from_file_location(
        "sigscan", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                "nuon-sigscan.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def section_at(coff, address):
    for sec in coff.sections:
        if sec.data and sec.vaddr <= address < sec.vaddr + sec.size:
            return sec
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--rebuilt", action="append", required=True)
    ap.add_argument("--markdown")
    ap.add_argument("programs", nargs="+", metavar="PROGRAM=SYMBOLS")
    args = ap.parse_args()
    with contextlib.redirect_stderr(io.StringIO()):
        sigs = load_sigscan().Signatures(args.rebuilt, 16)
    rows = []
    for spec in args.programs:
        program, _, symbols = spec.partition("=")
        with open(program, "rb") as f:
            coff = nd.Coff(program, f.read())
        by_lib = collections.defaultdict(lambda: [0, 0])
        missing = collections.defaultdict(list)
        with open(symbols) as f:
            for line in f:
                if line.startswith("#") or "absolute" in line:
                    continue
                parts = line.split()
                address, name = int(parts[0], 16), parts[1]
                lib = parts[3].split("(")[0] if len(parts) > 3 else "?"
                sec = section_at(coff, address)
                cands = sigs.named.get("_" + name, []) + \
                    sigs.named.get(name, [])
                ok = sec is not None and any(
                    sig.matches(sec.data, address - sec.vaddr)
                    for _, sig in cands)
                by_lib[lib][0] += 1
                by_lib[lib][1] += ok
                if not ok:
                    missing[lib].append(name)
        total = [sum(v[0] for v in by_lib.values()),
                 sum(v[1] for v in by_lib.values())]
        print("%-28s %4d of %4d library functions rebuilt from source" % (
            os.path.basename(program), total[1], total[0]))
        rows.append((os.path.basename(program), total, dict(by_lib),
                     dict(missing)))
    if args.markdown:
        libs = sorted({lib for _, _, b, _ in rows for lib in b})
        lines = ["# Library code rebuilt from source", "",
                 "Written by nuon-libcover.py: of the library functions "
                 "named in each program, how many rebuild exactly from "
                 "source (builds: %s)." % ", ".join(
                     s.partition("=")[0] for s in args.rebuilt), "",
                 "| Program | All | " + " | ".join(libs) + " |",
                 "|---|---:|" + "---:|" * len(libs)]
        for name, total, by_lib, _ in rows:
            lines.append("| %s | %d/%d | %s |" % (
                name, total[1], total[0], " | ".join(
                    "%d/%d" % (by_lib[l][1], by_lib[l][0])
                    if l in by_lib else "-" for l in libs)))
        gone = collections.defaultdict(set)
        for _, _, _, missing in rows:
            for lib, names in missing.items():
                gone[lib].update(names)
        if gone:
            lines += ["", "Not rebuilt yet (in any program):", ""]
            for lib in sorted(gone):
                lines.append("- %s: %s" % (lib, ", ".join(
                    "`%s`" % n for n in sorted(gone[lib]))))
        with open(args.markdown, "w") as f:
            f.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
