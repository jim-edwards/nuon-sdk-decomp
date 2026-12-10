#!/usr/bin/env python3
"""Rebuild the members of a NUON SDK library with the original SDK tools and
compare each with the original object.

Each library is described by a TOML file:

    archive = "lib/libmutil.a"          # in the reference SDK tree (or
                                        # "tools:lib/..." in the tools SDK);
                                        # an object (lib/crtend.o) is its
                                        # own only member, and a list of
                                        # objects their members
    source = "sdk:lib/src/mutil"        # "sdk:" = in the reference tree,
                                        # "tools:" = in the tools SDK's
                                        # vmlabs, "upstream:" = in the
                                        # --upstream directory, otherwise
                                        # relative to this file; may be a
                                        # list of directories
    cflags = ["-Os", "-fomit-frame-pointer"]
    asflags = ["-fcoff", "-nologo", "-c", "-g"]
    include = ["sdk:include/nuon"]      # optional extra -I directories
    toolchain = "win32"                 # optional: "linux" or "win32"

    [dirs."sdk:lib/src/MML2D/src/mrplib"]   # optional settings for the
    cflags = ["-O3", "-mreopt"]             # sources under a directory

    [[groups]]                          # optional: members built from one
    source = "upstream:gcc-2.95.3/gcc/libgcc2.c"    # source, each with its
    members = ["_muldi3.o", "_divdi3.o"]            # own define ({stem} is
    define = "-DL{stem}"                            # the member's name
    cflags = ["-O2"]                                # without .o)

    [members."vidset.o"]                # optional per-member settings
    source = "vidset.c"                 # relative to the first source
                                        # directory, or with a prefix
    cflags = ["-O2"]
    include = ["../src/libiberty"]      # extra -I directories, first
    toolchain = "linux"
    ccpatch = ["-f", "align32"]         # built with the Linux tools of a
                                        # copy of the SDK that
                                        # nuon-ccpatch.py made with these
                                        # options (a compiler we don't
                                        # have, emulated; with only
                                        # --pid, of the toolchain set)
    binclude = { "GMIDIWaveTable.bin" = "wavetabl" }   # assembly: files
                                        # its .binclude reads, each the
                                        # contents of a section of the
                                        # original, or "sec:start:end"
                                        # (hex) of part of one (data
                                        # assets, which come from the SDK)
    strip = ["-E"]                      # assembly: then vmstrip with these
                                        # options (programs for an MPE,
                                        # which keep only their exports)
    compile_as = "../../../egcs/libio/builtinbuf.cc"   # the name to give
                                        # the compiler (gcc names some
                                        # symbols after it), relative to
                                        # where it runs
    note = "why it differs"

A flag can name a file with the same prefixes as source ("-include",
"sdk:include/fcntl.h").

A member's source is the file in the source directories (searched
recursively) with the member's name and a .c, .cpp, .cc or .s extension, in
any case. When several directories have one, the first listed wins, so
source written for the project can replace an upstream file.

Every member gets one status:
    match   identical sections, relocations and symbols
    pad     identical except junk in a section's end padding, which llama
            writes as zeros (the original tools left whatever was in memory)
    diff    differs; the report lists which functions still match
    nosrc   no source for this member
    error   the source did not build

With --search, members whose source builds but doesn't match are rebuilt
with other flags: C with each combination of -O0..-O3/-Os,
-fomit-frame-pointer and -mreopt/-mreopt-more (keeping the -D, -I and -m
options), assembly with and without -c, -g and llama's -O1/-O2. The flags
that match are reported, for both toolchains.

The toolchain is the build of the SDK tools to use: "linux" (VM Labs' Linux
SDK, cc1 of March 2001) or "win32" (SDK release 2, cc1 of August 2001, run
with Wine). The default is --toolchain, itself "linux" by default.

--force-toolchain uses that toolchain whatever the configurations say.
--fixup FILE compiles C to assembly, passes it through fix(text) -> text
from FILE (differences between our tools and the ones that built a
program), and assembles it as mgcc would. --archive-dir DIR writes the
members rebuilt from each configuration as DIR/<library>, an archive
nuon-sigscan can search programs for. --variant NAME searches DIR-NAME
before each source or include directory DIR that has one: the sources as
another SDK release had them (src/libgcc/asm-may2001: the release of May
2001 that Space Invaders XL and Iron Soldier 3 were built with), and adds
the configuration's variant_cflags for NAME, and a member's settings for
NAME replace its others:

    variant_cflags = { may2001 = ["-fsjlj-exceptions"] }

    [members."exception.o"]
    source = "upstream:gcc-2.95.3/gcc/cp/exception.cc"
    variants.may2001.source = "upstream:gcc-2.95.2/gcc/cp/exception.cc"

With --keep DIR, each member that doesn't match is saved as
DIR/<library>/<member>.rebuilt.o and .orig.o. With --show MEMBER, only that
member is rebuilt and the difference between the two disassemblies is
printed (needs --tools, the nuon-llvm bin directory).

usage: nuon-libmatch.py --sdk SDK --ref REF [--upstream DIR] [--search]
                        [--json OUT]
                        [--markdown OUT] [--keep DIR]
                        [--show MEMBER --tools DIR] [--toolchain T]
                        [--force-toolchain T] [--fixup FILE]
                        [--archive-dir DIR] [--variant NAME] library.toml...

SDK is a nuon-sdk checkout with Linux tools (cubanismo/nuon-sdk); REF is the
reference SDK tree whose libraries and headers are matched (the vmlabs
directory of the original SDK2 install, with SDK/vmlabs/lib/specs copied into
its lib directory). DIR holds unpacked upstream sources (newlib-1.7.0,
gcc-2.95.3) that "upstream:" paths refer to.
"""
import argparse
import difflib
import itertools
import json
import os
import shutil
import subprocess
import sys
import tempfile
import tomllib

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import nuondecomp as nd  # noqa: E402

SOURCE_EXTS = (".c", ".cpp", ".cc", ".s")


def resolve(path, sdk, base):
    if path.startswith("sdk:"):
        return os.path.join(sdk.ref, path[4:])
    if path.startswith("tools:"):
        return os.path.join(sdk.tools_vmlabs, path[6:])
    if path.startswith("upstream:"):
        if not getattr(sdk, "upstream", None):
            raise SystemExit("%s needs --upstream" % path)
        return os.path.join(sdk.upstream, path[9:])
    return os.path.normpath(os.path.join(base, path))


def find_sources(root):
    """Maps lower-case stem -> [paths] for every source file under root."""
    found = {}
    for dirpath, _, files in os.walk(root):
        for f in files:
            stem, ext = os.path.splitext(f)
            if ext.lower() in SOURCE_EXTS:
                found.setdefault(stem.lower(), []).append(
                    os.path.join(dirpath, f))
    return found


def search_asflags(base):
    plain = [f for f in base if f not in ("-c", "-g", "-O1", "-O2")]
    for c, g, opt in itertools.product([[], ["-c"]], [[], ["-g"]],
                                       [[], ["-O1"], ["-O2"]]):
        yield plain + c + g + opt


def search_flags(base):
    keep = [f for f in base if f.startswith(("-D", "-I", "-U", "-m"))
            and not f.startswith("-mreopt")]
    for opt, fp, reopt in itertools.product(
            ["-O0", "-O1", "-O2", "-O3", "-Os"],
            [[], ["-fomit-frame-pointer"]],
            [[], ["-mreopt"], ["-mreopt-more"]]):
        yield keep + [opt] + fp + reopt


FIX = None


def build(sdk, src, out, cflags, asflags, incs, toolchain, compile_as=None,
          tmp=None):
    # Build from the source's directory with its bare name, as the SDK
    # makefiles did: the name ends up in the object (__FILE__ in assert()).
    ext = os.path.splitext(src)[1]
    cwd, name = os.path.split(src)
    if compile_as:
        # Or as compile_as from a directory where that path leads to the
        # source's directory (a tree of links in tmp).
        up = compile_as.count("../")
        rel = os.path.dirname(compile_as[3 * up:])
        root = os.path.join(tmp, "as")
        if os.path.lexists(root):
            shutil.rmtree(root)
        cwd = os.path.join(root, *["d"] * up)
        os.makedirs(cwd)
        link = os.path.join(root, rel)
        os.makedirs(os.path.dirname(link), exist_ok=True)
        os.symlink(os.path.dirname(os.path.abspath(src)), link)
        name = compile_as
    if ext.lower() == ".s":
        return sdk.assemble(name, out, asflags, cwd, toolchain)
    # gcc compiles .C (upper case) as C++.
    flags = cflags + ["-I" + d for d in incs]
    cxx = ext in (".cpp", ".cc", ".C")
    if FIX:
        return sdk.compile_c_fixup(name, out, flags, cwd, FIX, cxx, toolchain)
    return sdk.compile_c(name, out, flags, cwd, cxx=cxx, toolchain=toolchain)


OVERLAYS = {}


def overlay(sdk, opts, tmp):
    """An Sdk for a copy of sdk's tools made by nuon-ccpatch.py with opts
    (made once per run)."""
    key = tuple(opts)
    if key not in OVERLAYS:
        out = os.path.join(tmp, "ccpatch-%d" % len(OVERLAYS))
        here = os.path.dirname(os.path.abspath(__file__))
        subprocess.run([sys.executable, os.path.join(here, "nuon-ccpatch.py")]
                       + list(opts)
                       + [os.path.dirname(sdk.tools_vmlabs), out],
                       check=True, stdout=subprocess.DEVNULL)
        o = nd.Sdk(out, sdk.ref)
        o.upstream = sdk.upstream
        OVERLAYS[key] = o
    return OVERLAYS[key]


def match_library(sdk, cfg_path, search, tmp, keep=None, only=None,
                  toolchain="linux", force=None, rebuilt=None, variant=None):
    with open(cfg_path, "rb") as f:
        cfg = tomllib.load(f)
    base = os.path.dirname(os.path.abspath(cfg_path))
    # One archive, or objects (crt0.o, crtend.o: each its own member).
    objs = cfg["archive"]
    objs = [resolve(a if a.startswith("tools:") else "sdk:" + a, sdk, base)
            for a in ([objs] if isinstance(objs, str) else objs)]
    archive = objs[0]
    roots = cfg.get("source", [])
    roots = [resolve(r, sdk, base)
             for r in ([roots] if isinstance(roots, str) else roots)]
    srcroot = roots[0] if roots else None
    if variant:
        roots = [d for r in roots for d in (r.rstrip("/") + "-" + variant, r)
                 if d == r or os.path.isdir(d)]
    sources = {}
    for r in roots:
        for stem, paths in find_sources(r).items():
            sources.setdefault(stem, paths)
    incs = [resolve(d, sdk, base) for d in cfg.get("include", [])]
    if variant:
        incs = [d for i in incs for d in (i.rstrip("/") + "-" + variant, i)
                if d == i or os.path.isdir(d)]
    variant_flags = cfg.get("variant_cflags", {}).get(variant, [])
    dirs = sorted(((resolve(d, sdk, base), v)
                   for d, v in cfg.get("dirs", {}).items()),
                  key=lambda dv: -len(dv[0]))
    overrides = cfg.get("members", {})
    grouped = {}
    for g in cfg.get("groups", []):
        for m in g["members"]:
            grouped[m] = g
    results = []
    members = []
    for path in objs:
        with open(path, "rb") as f:
            data = f.read()
        members += ([(os.path.basename(path), data)] if path.endswith(".o")
                    else nd.read_archive(data))
    for name, data in members:
        if only and name != only:
            continue
        over = dict(grouped.get(name, {}))
        over.update(overrides.get(name, {}))
        # A member's settings for a variant ([members.x.variants.may2001]).
        over.update(over.pop("variants", {}).get(variant, {}))
        res = dict(member=name, status=None, source=None, notes=[],
                   functions={}, flags=None, note=over.get("note"))
        results.append(res)
        orig = nd.Coff(name, data)
        stem = os.path.splitext(name)[0].lower()
        if "source" in over:
            cands = [resolve(over["source"], sdk, srcroot)]
        else:
            cands = sources.get(stem, [])
        if not cands:
            res["status"] = "nosrc"
            res["functions"] = {fn.name: False for fn in nd.functions(orig)}
            continue
        if len(cands) > 1:
            res["status"] = "error"
            res["notes"].append("several sources: %s" % ", ".join(
                os.path.relpath(c, srcroot) for c in cands))
            continue
        src = cands[0]
        res["source"] = src
        group = next((v for d, v in dirs
                      if src.startswith(d.rstrip("/") + "/")), {})
        cflags = over.get("cflags", group.get("cflags", cfg.get("cflags", [])))
        asflags = over.get("asflags",
                           group.get("asflags", cfg.get("asflags", [])))
        tc = force or over.get("toolchain", group.get(
            "toolchain", cfg.get("toolchain", toolchain)))
        cc = over.get("ccpatch", group.get("ccpatch", cfg.get("ccpatch")))
        msdk = sdk
        if cc:
            # (all but --pid change only the Linux tools)
            msdk = overlay(sdk, cc, tmp)
            if set(cc) - {"--pid"} - {c for c in cc if c.isdigit()}:
                tc = "linux"
        cflags = cflags + variant_flags
        # A flag may name a file in a tree ("-include", "sdk:include/x.h").
        cflags = [resolve(f, sdk, base) if f.startswith(
            ("sdk:", "tools:", "upstream:")) else f for f in cflags]
        if "define" in over:
            cflags = cflags + [over["define"].format(
                stem=os.path.splitext(name)[0])]
        idirs = ([os.path.dirname(src)]
                 + [resolve(d, sdk, base) for d in over.get("include", [])]
                 + roots + incs)
        out = os.path.join(tmp, "rebuilt.o")
        if os.path.exists(out):
            os.unlink(out)
        if "binclude" in over:
            bdir = os.path.join(tmp, "binclude")
            os.makedirs(bdir, exist_ok=True)
            for fname, sec in over["binclude"].items():
                # "section", or "section:start:end" (hex) for part of it
                sec, *span = sec.split(":")
                piece = orig.section(sec).data
                if span:
                    piece = piece[int(span[0], 16):int(span[1], 16)]
                with open(os.path.join(bdir, fname), "wb") as f:
                    f.write(piece)
            asflags = asflags + ["-I" + bdir]
        rc, log = build(msdk, src, out, cflags, asflags, idirs, tc,
                        over.get("compile_as"), tmp)
        if not rc and "strip" in over and os.path.exists(out):
            os.rename(out, out + ".unstripped")
            rc, slog = msdk.run(msdk._tool(tc, "vmstrip") + over["strip"]
                                + ["-o", nd.win_path(out) if tc == "win32"
                                   else out,
                                   nd.win_path(out + ".unstripped")
                                   if tc == "win32" else out + ".unstripped"],
                                tmp, tc)
            log += slog
        if rc or not os.path.exists(out):
            res["status"] = "error"
            res["notes"].append(log.strip().splitlines()[-1:] and
                                log.strip().splitlines()[-1] or "failed")
            continue
        with open(out, "rb") as f:
            built = f.read()
        if rebuilt is not None:
            rebuilt.append((name, built))
        status, notes, funcs = nd.compare(nd.Coff(name, built), orig)
        res.update(status=status, notes=notes, functions=funcs, toolchain=tc,
                   flags=cflags if not src.lower().endswith(".s") else asflags)
        if keep and status != nd.MATCH:
            d = os.path.join(keep, os.path.basename(archive))
            os.makedirs(d, exist_ok=True)
            stem = os.path.join(d, os.path.splitext(name)[0])
            shutil.copy(out, stem + ".rebuilt.o")
            with open(stem + ".orig.o", "wb") as f:
                f.write(data)
            res["kept"] = stem
        if search and status == nd.DIFF:
            hits = []
            is_asm = src.lower().endswith(".s")
            for stc, flags in itertools.product(
                    ["linux", "win32"],
                    list(search_asflags(asflags) if is_asm
                         else search_flags(cflags))):
                os.path.exists(out) and os.unlink(out)
                rc, _ = build(sdk, src, out, cflags if is_asm else flags,
                              flags if is_asm else asflags, idirs, stc)
                if rc or not os.path.exists(out):
                    continue
                with open(out, "rb") as f:
                    st, _, _ = nd.compare(nd.Coff(name, f.read()), orig)
                if st != nd.DIFF:
                    hits.append("%s: %s" % (stc, " ".join(flags)))
            res["search"] = hits
    return dict(library=os.path.basename(archive), config=cfg_path,
                members=results)


def summary(lib):
    counts = {}
    nf = mf = 0
    for m in lib["members"]:
        counts[m["status"]] = counts.get(m["status"], 0) + 1
        nf += len(m["functions"])
        mf += sum(m["functions"].values())
    return counts, nf, mf


def markdown(libs):
    lines = ["# Library rebuild status", "",
             "Written by nuon-libmatch.py. match: identical; pad: identical "
             "but for junk in alignment padding; flag: identical but for "
             "the flag that says code also holds data (the source writes "
             "packets the llama we have encodes differently as words); "
             "diff: differs; nosrc: no source yet; error: the source "
             "didn't build.", "",
             "| Library | Members | match | pad | flag | diff | nosrc "
             "| error | Functions matching |",
             "|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
    for lib in libs:
        c, nf, mf = summary(lib)
        lines.append("| %s | %d | %s | %d/%d |" % (
            lib["library"], len(lib["members"]),
            " | ".join(str(c.get(k, 0)) for k in
                       ("match", "pad", "flag", "diff", "nosrc", "error")),
            mf, nf))
    lines += ["", "Members marked match or nosrc aren't listed below."]
    for lib in libs:
        rows = [m for m in lib["members"]
                if m["status"] not in ("match", "nosrc")]
        if not rows:
            continue
        lines += ["", "## %s" % lib["library"], "",
                  "| Member | Status | Functions | Notes |",
                  "|---|---|---:|---|"]
        for m in rows:
            notes = "; ".join(m["notes"])
            if m.get("note"):
                notes = (notes + "; " if notes else "") + m["note"]
            if m.get("search"):
                notes += "; matches with `%s`" % "`, `".join(m["search"])
            elif "search" in m:
                notes += "; no flag combination matches"
            lines.append("| %s | %s | %d/%d | %s |" % (
                m["member"], m["status"], sum(m["functions"].values()),
                len(m["functions"]), notes.replace("|", "\\|")))
    return "\n".join(lines) + "\n"


def disassemble(tools, obj, tmp):
    elf = os.path.join(tmp, "show.elf")
    subprocess.run([os.path.join(tools, "nuon-cof2elf"), obj, "-o", elf],
                   check=True)
    out = subprocess.run([os.path.join(tools, "llvm-objdump"), "-d", "-r",
                          elf], capture_output=True, text=True,
                         check=True).stdout
    return out.splitlines(keepends=True)[2:]


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--sdk", required=True)
    ap.add_argument("--ref", required=True)
    ap.add_argument("--upstream")
    ap.add_argument("--search", action="store_true")
    ap.add_argument("--json")
    ap.add_argument("--markdown")
    ap.add_argument("--keep")
    ap.add_argument("--show")
    ap.add_argument("--tools")
    ap.add_argument("--toolchain", choices=["linux", "win32"],
                    default="linux")
    ap.add_argument("--force-toolchain", choices=["linux", "win32"])
    ap.add_argument("--fixup")
    ap.add_argument("--archive-dir")
    ap.add_argument("--variant")
    ap.add_argument("configs", nargs="+")
    args = ap.parse_args()
    if args.show and not args.tools:
        ap.error("--show needs --tools")
    sdk = nd.Sdk(os.path.abspath(args.sdk), os.path.abspath(args.ref))
    sdk.upstream = args.upstream and os.path.abspath(args.upstream)
    global FIX
    if args.fixup:
        import importlib.util
        spec = importlib.util.spec_from_file_location("fixup", args.fixup)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        FIX = mod.fix
    libs = []
    with tempfile.TemporaryDirectory(prefix="libmatch-") as tmp:
        for cfg in args.configs:
            rebuilt = [] if args.archive_dir else None
            lib = match_library(sdk, cfg, args.search, tmp,
                                keep=args.keep or (args.show and tmp),
                                only=args.show, toolchain=args.toolchain,
                                force=args.force_toolchain, rebuilt=rebuilt,
                                variant=args.variant)
            if rebuilt:
                os.makedirs(args.archive_dir, exist_ok=True)
                path = os.path.join(args.archive_dir, lib["library"])
                if path.endswith(".o"):
                    for name, data in rebuilt:
                        with open(os.path.join(args.archive_dir, name),
                                  "wb") as f:
                            f.write(data)
                else:
                    nd.write_archive(path, rebuilt)
            libs.append(lib)
            if args.show:
                for m in lib["members"]:
                    print("%s: %s %s" % (m["member"], m["status"],
                                         "; ".join(m["notes"])))
                    if m.get("kept"):
                        sys.stdout.writelines(difflib.unified_diff(
                            disassemble(args.tools, m["kept"] + ".orig.o",
                                        tmp),
                            disassemble(args.tools, m["kept"] + ".rebuilt.o",
                                        tmp),
                            "original", "rebuilt", lineterm="\n", n=2))
                continue
            c, nf, mf = summary(lib)
            print("%-14s %s  functions %d/%d" % (
                lib["library"], " ".join("%s %d" % kv for kv in
                                         sorted(c.items())), mf, nf))
    sdk.close()
    if args.json:
        with open(args.json, "w") as f:
            json.dump(libs, f, indent=1)
    if args.markdown:
        with open(args.markdown, "w") as f:
            f.write(markdown(libs))


if __name__ == "__main__":
    main()
