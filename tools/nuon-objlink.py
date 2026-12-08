#!/usr/bin/env python3
"""Assemble the objects nuon-objsplit.py wrote, link them with nuon-ld as
the original was linked, and compare the result with the original program.

Each OBJDIR/NNN-*.s is assembled with llvm-mc (-I DATADIR for the data its
.incbin reads), taken first from the --src directories if one of them has a
file of that name, so a project can replace objects one by one. Objects
link.json names LABEL/<archive>(<member>) or LABEL/<file>.o are library
objects, taken from the directory --libs LABEL=DIR gives; an entry
{"lib": ..., "pad": {SECTION: [OFFSET, HEX]}} is such an object with the
end padding of its sections replaced (the VM Labs tools padded with
whatever was in memory). The objects are linked in their order in
link.json, each section placed at its original load and run address, and
each section of the result is compared with the original's. The sections
then replace the contents of a copy of the original program, written to
OUT: its headers, symbol table and signature (bless_p, which the SDK adds
after linking) come from the original. The exit status is 1 if anything
differs.

usage: nuon-objlink.py --tools DIR --orig PROGRAM --objdir OBJDIR
                       --data DATADIR [--src DIR]... [--libs LABEL=DIR]...
                       -o OUT
"""
import argparse
import json
import os
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--tools", required=True)
    ap.add_argument("--orig", required=True)
    ap.add_argument("--objdir", required=True)
    ap.add_argument("--data", required=True)
    ap.add_argument("--src", action="append", default=[])
    ap.add_argument("--libs", action="append", default=[])
    ap.add_argument("--keep")
    ap.add_argument("--map", help="write the linker's map here")
    ap.add_argument("-o", dest="out", required=True)
    args = ap.parse_args()
    tools = os.path.abspath(args.tools)
    with open(os.path.join(args.objdir, "link.json")) as f:
        layout = json.load(f)
    libs = dict(spec.split("=", 1) for spec in args.libs)
    archives = {}
    work = os.path.abspath(args.keep or tempfile.mkdtemp(prefix="objlink-"))
    os.makedirs(work, exist_ok=True)
    inputs, failed = [], 0
    for k, name in enumerate(layout["objects"]):
        pad = {}
        if isinstance(name, dict):
            name, pad = name["lib"], name["pad"]
        if not name.endswith(".s"):
            label, _, rest = name.partition("/")
            if label not in libs:
                sys.exit("%s: no --libs %s=DIR" % (name, label))
            path = os.path.join(libs[label], rest.split("(")[0])
            if "(" in rest:
                if path not in archives:
                    with open(path, "rb") as f:
                        archives[path] = dict(nd.read_archive(f.read()))
                data = archives[path][rest.split("(")[1].rstrip(")")]
                path = os.path.join(work, "%03d-lib-%s" % (
                    k, rest.split("(")[1].rstrip(")")))
            elif pad:
                with open(path, "rb") as f:
                    data = f.read()
                path = os.path.join(work, "%03d-lib-%s" % (
                    k, os.path.basename(path)))
            if "(" in rest or pad:
                data = bytearray(data)
                coff = nd.Coff(name, bytes(data))
                for sname, (off, hexb) in pad.items():
                    sec = coff.section(sname)
                    at = sec.offset + off
                    data[at:at + len(hexb) // 2] = bytes.fromhex(hexb)
                with open(path, "wb") as f:
                    f.write(data)
            inputs.append(os.path.abspath(path))
            continue
        src = next((os.path.join(d, name) for d in args.src
                    if os.path.exists(os.path.join(d, name))),
                   os.path.join(args.objdir, name))
        obj = os.path.join(work, name[:-2] + ".o")
        r = subprocess.run([os.path.join(tools, "llvm-mc"), "-triple=nuon",
                            "-filetype=obj", "-nuon-exact-encoding",
                            "-I", os.path.abspath(args.data), "-o", obj,
                            os.path.abspath(src)], capture_output=True,
                           text=True)
        if r.returncode:
            failed += 1
            print("%s: %s" % (name, r.stderr.strip().splitlines()[0]))
            continue
        inputs.append(obj)
    if failed:
        sys.exit("%d objects did not assemble" % failed)
    linked = os.path.join(work, "linked.cof")
    cmd = [os.path.join(tools, "nuon-ld"), "-o", linked, "-e", "__start"]
    if args.map:
        cmd += ["-Map", os.path.abspath(args.map)]
    for s in layout["sections"]:
        if s["size"] == 0:
            continue
        cmd += ["-T", "%s=0x%x" % (s["name"], s["paddr"])]
        if s["vaddr"] != s["paddr"]:
            cmd += ["-R", "%s=0x%x" % (s["name"], s["vaddr"])]
    r = subprocess.run(cmd + inputs, capture_output=True, text=True,
                       cwd=work)
    if r.returncode:
        print(r.stdout[-3000:] + r.stderr[-3000:])
        sys.exit("nuon-ld failed")
    with open(args.orig, "rb") as f:
        data = f.read()
    orig = nd.Coff("orig", data)
    with open(linked, "rb") as f:
        new = nd.Coff("new", f.read())
    where = nd.section_file_offsets(data)
    out = bytearray(data)
    bad = 0
    for s in orig.sections:
        t = new.section(s.name)
        if s.size == 0 or (t is None and s.name == "bless_p"):
            continue
        if t is None:
            print("%-10s missing" % s.name)
            bad += 1
            continue
        same_place = (t.paddr, t.vaddr, t.size) == (s.paddr, s.vaddr, s.size)
        same = same_place and (s.data is None or t.data == s.data)
        if same_place and s.data is not None:
            off, size = where[s.name]
            out[off:off + size] = t.data
        if not same:
            bad += 1
            first = None
            if s.data and t.data:
                first = next((i for i in range(min(len(s.data), len(t.data)))
                              if s.data[i] != t.data[i]), None)
            print("%-10s differs: load %08x run %08x size %d, original %08x "
                  "%08x %d%s" % (s.name, t.paddr, t.vaddr, t.size, s.paddr,
                                 s.vaddr, s.size,
                                 "; first difference at $%08x" % (
                                     s.vaddr + first) if first is not None
                                 else ""))
    with open(args.out, "wb") as f:
        f.write(out)
    print("%s: %s" % (args.out, "identical" if not bad and out == data else
                      "%d sections differ" % bad))
    sys.exit(1 if bad or out != data else 0)


if __name__ == "__main__":
    main()
