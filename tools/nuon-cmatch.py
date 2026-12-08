#!/usr/bin/env python3
"""Compile a decompiled C file with the original SDK tools and compare each
function with the original program's code.

The C file is compiled to assembly with mgcc (--toolchain, --cflags), the
assembly is passed through --fixup if given (a Python file defining
fix(text) -> text, for differences between the compiler we have and the one
the program was built with), assembled with llama as mgcc would, and every
function in the object that is named in --symbols (lines "address name") is
compared with the program's bytes at that address, the fields its
relocations fill in left out. A function matches when everything else is
identical. With --show, the disassembly of each function that differs is
printed against the program's (--tools: nuon-llvm's bin directory).

usage: nuon-cmatch.py --sdk SDK --ref REF --program PROGRAM --symbols FILE
                      [--toolchain linux|win32] [--cflags "..."]
                      [--fixup FILE] [--show --tools DIR] SOURCE.c...
"""
import argparse
import difflib
import importlib.util
import os
import shlex
import subprocess
import sys
import tempfile


sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402


def program_bytes(coff, address, size):
    for sec in coff.sections:
        if sec.data and sec.vaddr <= address < sec.vaddr + sec.size:
            off = address - sec.vaddr
            return sec.data[off:off + size]
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--sdk", required=True)
    ap.add_argument("--ref", required=True)
    ap.add_argument("--program", required=True)
    ap.add_argument("--symbols", required=True)
    ap.add_argument("--toolchain", default="linux")
    ap.add_argument("--cflags", default="-O2")
    ap.add_argument("--fixup")
    ap.add_argument("--show", action="store_true")
    ap.add_argument("--tools")
    ap.add_argument("sources", nargs="+")
    args = ap.parse_args()
    if args.show and not args.tools:
        ap.error("--show needs --tools")
    sdk = nd.Sdk(os.path.abspath(args.sdk), os.path.abspath(args.ref))
    with open(args.program, "rb") as f:
        coff = nd.Coff(args.program, f.read())
    addresses = {}
    with open(args.symbols) as f:
        for line in f:
            parts = line.split("#")[0].split()
            if len(parts) >= 2:
                addresses["_" + parts[1]] = int(parts[0], 16)
    fix = None
    if args.fixup:
        spec = importlib.util.spec_from_file_location("fixup", args.fixup)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        fix = mod.fix
    total = matched = 0
    with tempfile.TemporaryDirectory() as work:
        for src in args.sources:
            cwd, name = os.path.split(os.path.abspath(src))
            asm = os.path.join(work, "out.s")
            rc, log = compile_to_asm(sdk, args.toolchain, name, asm,
                                     shlex.split(args.cflags), cwd)
            if rc:
                print("%s: %s" % (src, log.strip()))
                continue
            with open(asm) as f:
                text = f.read()
            if fix:
                text = fix(text)
            # llama -c pads packets so they don't cross 32-byte cache
            # lines, so a function assembles the same only at the same
            # place in a line: each function is assembled with filler bytes
            # just before it that put it where the program has it.
            got = assemble(sdk, args.toolchain, text, None, 0, work)
            if isinstance(got, str):
                print("%s: %s" % (src, got))
                continue
            funcs = []
            for fn0 in got:
                if fn0.name not in addresses:
                    continue
                fill = (addresses[fn0.name] - fn0.start) % 32
                placed = got if not fill else assemble(
                    sdk, args.toolchain, text, fn0.name, fill, work)
                if isinstance(placed, str):
                    print("%s: %s" % (src, placed))
                    continue
                fn = [f for f in placed if f.name == fn0.name]
                if fn and fn[0].start % 32 == addresses[fn0.name] % 32:
                    funcs.append(fn[0])
                else:
                    total += 1
                    print("%-8s %08x %-32s could not be placed" % (
                        "DIFFERS", addresses[fn0.name], fn0.name[1:]))
            for fn in funcs:
                total += 1
                body, mask = nd.masked(fn.body(), fn.relocs(), fn.start)
                # Zero padding after a function's last packet is alignment,
                # not code (the program has the next function there).
                while len(body) > 2 and body.endswith(b"\0\0") and \
                        mask.endswith(b"\xff\xff"):
                    body, mask = body[:-2], mask[:-2]
                want = program_bytes(coff, addresses[fn.name], len(body))
                ok = want is not None and all(
                    (w & m) == b for w, m, b in zip(want, mask, body))
                matched += ok
                print("%-8s %08x %-32s %d bytes" % (
                    "match" if ok else "DIFFERS", addresses[fn.name],
                    fn.name[1:], len(body)))
                if args.show and not ok:
                    show(os.path.abspath(args.tools), addresses[fn.name],
                         want or b"", fn.body()[:len(body)], work)
    print("%d of %d functions match" % (matched, total))
    sys.exit(0 if total and matched == total else 1)


def show(tools, address, want, got, work):
    """Prints the disassembly of got against want's (the program's)."""
    def lines(raw):
        return [l for _, _, t in nd.disassemble(tools, raw, address, work)
                for l in (t or "?").split("\n")]
    sys.stdout.writelines(difflib.unified_diff(
        [l + "\n" for l in lines(want)], [l + "\n" for l in lines(got)],
        "program", "rebuilt", n=3))


def assemble(sdk, toolchain, text, before, fill, work):
    """Assembles text, with fill zero bytes just before the function called
    before (its .alignlog line); returns its functions, or the error."""
    if before and fill:
        lines = text.split("\n")
        at = lines.index(before + ":")
        while at > 0 and not lines[at].strip().startswith(".alignlog"):
            at -= 1
        lines.insert(at, "\t.dc.b " + ",".join(["0"] * fill))
        text = "\n".join(lines)
    asm = os.path.join(work, "placed.s")
    obj = os.path.join(work, "placed.o")
    with open(asm, "w") as f:
        f.write(text)
    rc, log = sdk.assemble(asm, obj, ["-nologo", "-compiled", "-fcoff", "-c"],
                           work, toolchain)
    if rc:
        return log.strip()
    with open(obj, "rb") as f:
        return nd.functions(nd.Coff("placed", f.read()))


def compile_to_asm(sdk, toolchain, name, out, flags, cwd):
    """mgcc -S, as the SDK's mgcc wrapper runs it."""
    if toolchain == "win32":
        sdk._start_wine()
        import tempfile as tf
        fd, specs = tf.mkstemp(suffix=".specs")
        with os.fdopen(fd, "w") as f:
            f.write("*vmlabsdir:\n%s\n\n%s" % (
                nd.win_path(sdk.ref).replace("\\", "/"), sdk._specs))
        try:
            return sdk.run(sdk._tool("win32", "mgcc-real")
                           + ["-specs=" + nd.win_path(specs)]
                           + [nd.win_flag(f) for f in flags]
                           + ["-S", name, "-o", nd.win_path(out)],
                           cwd, "win32")
        finally:
            os.unlink(specs)
    return sdk.run([os.path.join(sdk.bindir("linux"), "mgcc")] + flags
                   + ["-S", name, "-o", out], cwd, "linux")


if __name__ == "__main__":
    main()
