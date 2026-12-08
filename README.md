# nuon-sdk-decomp

Source code for the libraries of VM Labs' NUON SDK that rebuilds, with the
original SDK tools, to byte-identical copies of the original libraries.
Programs built with the SDK (games, demos) link these libraries, so this is
the first step towards rebuilding NUON games from source; each game will get
its own repository.

This repository holds no VM Labs code and no game code or assets; see
[NOTICE](NOTICE). You supply the SDK, and your own discs for the game scans.

## Status

[docs/status.md](docs/status.md) lists every member of every SDK release 2
library and whether it rebuilds exactly. In short (December 2026):

| Library | Rebuilt exactly | From |
|---|---|---|
| libjpeg, libmgl, libmml2d, libmml3d, libmutil | every member | the source VM Labs shipped with the SDK |
| libmltxt | the 4 members that have source | the source VM Labs shipped |
| libm3dl | 10 of 42 members | the source shipped with VM Labs' Linux SDK, an older version |
| libc, libm, libgcc, libio, libiostream, libstdc++ | not yet | newlib 1.7.0 and gcc 2.95.3, to be reconstructed |
| libAGL, libnise, libpe, librombios, libsprite, libsynth, libterm, libmovie | not yet | no source: to be decompiled |

"Exactly" allows one difference: the VM Labs tools pad sections with whatever
was in memory, so a few padding bytes hold junk that changes from build to
build (status `pad`).

[docs/games.md](docs/games.md) shows how much of each game on the discs
scanned so far is SDK library code, and which library builds it was linked
with.

## What was learned

- **SDK release 2's libraries were built with its Windows tools** (`cc1` of
  13 August 2001, `llama` of 20 September 2001), not with the Linux tools
  (`cc1` of 28 March 2001). With the Linux tools only 18 of libjpeg's 47
  members match; with the Windows tools all do. The Windows tools run under
  Wine.
- **Compile from the source's directory, with its bare file name.** The name
  goes into the object (`__FILE__` in `assert()` messages).
- **Makefile flags are not always what was used.** The flags are in each
  `libs/*.toml`; `nuon-libmatch.py --search` finds them when they're unknown.
  `-mreopt` makes `mgcc` run `llama`'s packet optimiser, and the MML2D
  assembly was built with `llama -O1`.
- **SDK release 2 and VM Labs' Linux SDK differ mostly by compiler.** The
  shipped libjpeg and libmgl source rebuilds SDK release 2's archives with
  the Windows tools, and nearly all of the Linux SDK's archives with the
  Linux tools (libjpeg 46 of 47 members, its `jidctint.o` being built from
  the C version; libmgl 20 of 23, the rest differing in version strings and
  one function).
- **Games use different SDK releases.** Ballistic, Crayon Shin-chan 3, Merlin
  Racing and Space Invaders XL link SDK release 2's libm3dl. Tempest 3000,
  Freefall 3050 A.D. and the Next Tetris sampler link MML2D and MGL code that
  matches neither SDK release 2 nor the Linux SDK: an older release, which
  will be needed to rebuild them exactly.

## Setting up

You need:

- a clone of [cubanismo/nuon-sdk](https://github.com/cubanismo/nuon-sdk) with
  its full history (`git fetch --unshallow` if it is shallow): the original
  SDK release 2 install is its first commit, and its Linux and Windows tools
  build everything;
- Wine, to run SDK release 2's Windows tools;
- a checkout of [nuon-llvm](https://github.com/jim-edwards/nuon-llvm), whose
  `utils` hold the matching tools (and whose build, for `--show`
  disassembly diffs).

Then make the reference trees the tools compare against (checked against
`tools/ref.sha1`):

```sh
make ref NUON_SDK=../nuon-sdk
```

## Checking

```sh
make status NUON_SDK=../nuon-sdk NUON_LLVM=../nuon-llvm
```

rebuilds every library member that has source and writes `docs/status.md`.
To see how one member differs:

```sh
python3 ../nuon-llvm/utils/nuon-libmatch.py --sdk ../nuon-sdk --ref ref/vmlabs \
    --tools ../nuon-llvm/build/llvm/bin --show vidset.o libs/mutil.toml
```

To scan programs from your own discs (`nuon.run` or `.cof` files):

```sh
make games GAMES="path/to/game1.run path/to/game2.run"
```

## Layout

- `libs/<name>.toml`: one per SDK library: the archive, where its source is,
  the toolchain and flags (see `nuon-libmatch.py` for the format).
- `src/<library>/`: source written here, for libraries VM Labs didn't ship
  source for (none yet).
- `tools/setup-ref.sh`, `tools/ref.sha1`: making and checking the reference
  trees.
- `docs/`: the generated reports.

## License

The work in this repository is dedicated to the public domain under
[CC0 1.0](LICENSE). That covers only the contributors' own work; see
[NOTICE](NOTICE).
