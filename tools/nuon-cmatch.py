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
identical.

It uses nuon-llvm's utils/nuondecomp.py, from --nuon-llvm (or $NUON_LLVM,
or ../nuon-llvm next to this repository).

usage: nuon-cmatch.py --sdk SDK --ref REF --program PROGRAM --symbols FILE
                      [--toolchain linux|win32] [--cflags "..."]
                      [--fixup FILE] [--nuon-llvm DIR] SOURCE.c...
"""
import argparse
import importlib.util
import os
import shlex
import subprocess
import sys
import tempfile


def nuon_llvm_utils():
    """nuon-llvm's utils directory, from --nuon-llvm, $NUON_LLVM or next to
    this repository."""
    root = None
    for i, a in enumerate(sys.argv):
        if a == "--nuon-llvm" and i + 1 < len(sys.argv):
            root = sys.argv[i + 1]
        elif a.startswith("--nuon-llvm="):
            root = a.split("=", 1)[1]
    root = root or os.environ.get("NUON_LLVM") or os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "..", "..", "nuon-llvm")
    return os.path.join(root, "utils")


sys.path.insert(0, nuon_llvm_utils())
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
    ap.add_argument("--nuon-llvm")
    ap.add_argument("sources", nargs="+")
    args = ap.parse_args()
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
            # place in a line: the file is assembled shifted by each even
            # number of bytes until every function lands where the program
            # has it.
            funcs, failed = [], False
            wanted = {n for n in addresses}
            for shift in range(0, 32, 2):
                got = assemble(sdk, args.toolchain, text, shift, work)
                if isinstance(got, str):
                    print("%s: %s" % (src, got))
                    failed = True
                    break
                for fn in got:
                    if fn.name in wanted and \
                            fn.start % 32 == addresses[fn.name] % 32:
                        funcs.append(fn)
                        wanted.discard(fn.name)
                if not any(fn.name in wanted for fn in got):
                    break
            if failed:
                continue
            for fn in funcs:
                total += 1
                body, mask = nd.masked(fn.body(), fn.relocs(), fn.start)
                want = program_bytes(coff, addresses[fn.name], len(body))
                ok = want is not None and all(
                    (w & m) == b for w, m, b in zip(want, mask, body))
                matched += ok
                print("%-8s %08x %-32s %d bytes" % (
                    "match" if ok else "DIFFERS", addresses[fn.name],
                    fn.name[1:], len(body)))
    print("%d of %d functions match" % (matched, total))
    sys.exit(0 if total and matched == total else 1)


def assemble(sdk, toolchain, text, shift, work):
    """Assembles text, shifted by shift bytes in its code section; returns
    its functions, or the error."""
    if shift:
        text = text.replace("\t.text\n", "\t.text\n\t.dc.b %s\n" % ",".join(
            ["0"] * shift), 1)
    asm = os.path.join(work, "shifted.s")
    obj = os.path.join(work, "shifted.o")
    with open(asm, "w") as f:
        f.write(text)
    rc, log = sdk.assemble(asm, obj, ["-nologo", "-compiled", "-fcoff", "-c"],
                           work, toolchain)
    if rc:
        return log.strip()
    with open(obj, "rb") as f:
        return nd.functions(nd.Coff("shifted", f.read()))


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
