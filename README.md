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
| libmltxt | 7 of 19 members: the 4 VM Labs shipped source for, the fonts (their data from the SDK) and T2K's empty `orion` and `scoder` | the source VM Labs shipped; `src/t2k` for T2K (built by a compiler we don't have: see below) |
| libm, libm_p | every member | newlib 1.7.0, unchanged |
| libc, libc_p | every member but `profil2` (below) | newlib 1.7.0 with VM Labs' flags; VM Labs' own C and assembly in `src/libc` (bget, rand, the system calls, the sockets, memcpy, setjmp...), their `printf` with `long long` (`src/libc/vfprintf.c`), and the profiler, BSD's `gmon.c` as gcc has it with their changes (`src/libc/gmon`) |
| libgcc | all 77 members | gcc 2.95.3, with target headers rebuilt in `src/libgcc/config`; VM Labs' floating-point and division assembly in `src/libgcc/asm`. The May 2001 SDK's C++ runtime (setjmp exceptions, `src/libgcc/config-may2001`, and gcc 2.95.2's `exception.cc`) too, but for `tinfo` and `tinfo2` |
| libio, libiostream, libstdc++ | every member | gcc 2.95.3 (`strerror` against newlib's `errno.h`; two members named after the path and process ID their compiler had: `compile_as`, `nuon-ccpatch --pid`) |
| libm3dl | 34 of 42 members: all 33 assembly members (7 of them `flag`, below) and the version | `src/libm3dl`, written from SDK release 2's objects; its C (below), with `ani`, `curve` and `testcube` written from the objects |
| libnise | every member but `NISElib` (one function, below): `NISEcommbus` and the sound engine's two programs for an MPE (`NISEcore0`, `NISEcoreX`: `flag`) | `src/libnise`, decompiled here (and the games' version 1.54 in `src/libnise-may2001`: its sound engine byte for byte, 44 of 46 C functions) |
| librombios | every member | `src/librombios`: the BIOS entry points (`hooks.s`) and the C that works around older BIOS versions; the May 2001 SDK's `hooks.s` and `setvec.c` in `src/librombios-may2001` |
| crt0, gcrt0, crt0p, gcrt0p, crtend | every object | `src/crt/crt0.s`: the start-up code and the patches it applies to the player's BIOS, one source for all four start-up objects (`-DPROFILE`, `-DNO_PATCHES`), assembly written from the objects (its C part, `c_patches.c`, as compiled code); the May 2001 SDK's `crt0.o` in `src/crt-may2001` |
| libsynth | every member but the synthesizer's program (below): its C (`synthapi.c`, `audioapi1.c`, built `-O`), its assembly and the General MIDI player (`pcmrun2`, whose wavetable comes from the SDK) | `src/libsynth`, written from the objects |
| libpe | every member: its assembly (API table, `GetBitField`, DMA buffers) and its C++ (the DVD structures, their printers, the navigation pack, the disc device, `printf` and `sprintf`, built `-Os -fno-exceptions`); `TM`, `tmVar` and `ESU_NV_PCK` close (below) | `src/libpe`, written from the objects, with `dvd.h` for the DVD classes the SDK has no header for (named as their debugging information names them) |
| libsprite | its comm handler, the sprite interface (`libsprite.c`, built `-Os -g`) and the sprite engine's program for an MPE (`spriteX`) | `src/libsprite`, written from the objects; `queue.c` and `tga2.c` close (below) |
| libterm, libmovie | libterm's font (its data from the SDK); `termemu.c` and `playClip.c` are written but don't match (below) | `src/libterm`, `src/libmovie` |
| libAGL (AlphaMask's 2D graphics, C++, and the T2K font engine, C) | 57 of 105 members (41 exactly, 16 but for padding), among them `hsRefCnt`, `hsGMask`, `hsThread`, `hsString`, `hsUnicode`, the streams (`hsInputStream`, `hsOutputStream`, `hsRAMStream`, `hsReadOnlyStream`, `hsFileStream`), `hsGFont`, `hsGBilerp`'s table, the members NUON's configuration leaves empty, the fonts (their data from the SDK), the `hsGIndex8Blitters` blitters, `hsGFontScaler`'s scaler context, `hsGHitTestDevice`, and T2K's `tsimem`, `util`, `orion`, `scoder` and `truetype`. All of libAGL was built `-Os` (and without `HS_DEBUGGING`) by SDK release 2's compiler, so the rest can match too | `src/libAGL` (the SDK has AGL's headers, `include/impulse`; `hsGFont_Internal.h`, which it doesn't, is written here) and `src/t2k` (its `autogrid.h` and `t2k.h` from the debugging information of the members built with `-g`, which are all written); the other 48 written but not rebuilding exactly yet (1,539 of 1,989 functions match in all); libNuonAGL: `auxvid`, `NuonChannelManager` and `NuonGamesChannelManager` rebuild exactly, `NuonPlatformChannelManager`, `NuonYccColorTable` and `NuonRaster` (built without optimization) are written but don't yet (all but one of `NuonPlatformChannelManager`'s functions match, 24 of `NuonYccColorTable`'s 33 and 48 of `NuonRaster`'s 49) (`src/libNuonAGL`, built like libAGL) |
| libAGLEffects (AGL's shaders, mask filters, path effects and rasterizers, C++) | 11 of 17 members (7 exactly, 4 but for padding): `hsGTransparentShader`, `hsGSparkleImageFilter`, `hsGEmbossMaskFilter`, `hsGBlurMaskFilter`, `hsGShaderMaskFilter`, `hsGDashPathEffect`, `hsGWobblePathEffect`, `hsGExtrude`, `hsGBloaterizer`, `hsGExtruderizer` and `hsGRegisterAll`. Built like libAGL | `src/libAGLEffects` (the SDK has the headers); the other 6 written but not rebuilding exactly yet (222 of 249 functions match in all) |

"Exactly" allows one difference: the VM Labs tools pad sections with whatever
was in memory, so a few padding bytes hold junk that changes from build to
build (status `pad`). Status `flag` marks members identical but for one bit
of a section header: their source writes a few instruction packets as
`.dc.w` words, because the llama we have encodes them differently from the
one that built them, and llama then marks the code as also holding data.
Linking ignores that bit.

[docs/exact.md](docs/exact.md) goes further: each rebuilt library put
together as the SDK's archive file and compared whole, with every member's
debugging information, symbol table and file headers (`make exact`). Seven
come out byte for byte identical to the SDK's files: libm, libm_p, libjpeg,
libmgl, libmml2d, libmutil and `crtend.o`. Only bytes the build can't know
come from your SDK: the padding junk, the archive's member dates and
modes, and, for objects built without `-g`, the name of the temporary file
the original compiler happened to give llama.

[docs/games.md](docs/games.md) shows how much of each game on the discs
scanned so far is SDK library code, and which library builds it was linked
with.

Games have repositories of their own:
[nuon-space-invaders-xl](https://github.com/jim-edwards/nuon-space-invaders-xl)
(rebuilds byte for byte by linking its own objects, as generated assembly,
with the libraries: 103 of its 139 objects are linked from libraries, 76 of
them rebuilt from source here; its compiler is still missing) and
[nuon-iron-soldier-3](https://github.com/jim-edwards/nuon-iron-soldier-3)
(rebuilds byte for byte; its library code is named, and its sound library,
NISE 1.54, decompiled: 44 of its 46 functions match; its game code is also
from a compiler not found yet).

## What doesn't rebuild byte for byte

These have source that builds and does what the original does, but the
code it compiles to differs. In each case the cause is a tool we don't
have, or a detail of the source not yet found; `docs/status.md` has each
one's notes.

Built by compilers we don't have:

- libm3dl's C (`mbm`, `setup`, `rendobj`, `aabb`, `scrmode`, `ani`, `curve`
  and `testcube`), libmltxt's copy of T2K (`tsimem`, `util`,
  and the rest of T2K when written): a compiler of 2000 that calls through
  registers. `nuon-ccpatch -p
  '*call_direct'` makes ours do that too, but its register allocation and
  prologue still differ (T2K's `tsimem` comes within 4 bytes).
- libc's `profil2`: an older compiler (it saves `rz` through `r10` even in
  leaf functions, allocates registers from `r0` up and leaves delay slots
  empty).
- libterm's `termemu` and libmovie's `playClip`: every function is
  written; no compiler or flags of ours give the same allocation and
  scheduling (`termemu` keeps `Font`'s address in a register where ours fold
  it into each add).
- libsynth's synthesizer (`synth.cof`): a program linked by a linker we
  can't reproduce, whose MIDI code refers to symbols the linker defined.

Close, a detail not found yet:

- libnise's `NISElib`: `NISECommRecvISRCore`, where the original shares one
  final store between two paths (46 of 47 functions have the same
  instructions).
- libpe's `TM` (`operator=`, which copies four bytes from fixed bases) and
  `tmVar` (`print` computes all of `printf`'s arguments before it pushes
  them, and both functions clear the frame rate's bit with a rotated
  immediate) and `ESU_NV_PCK` (`Evaluate`, `Next` and `StartPTM`:
  scheduling and register allocation).
- libsprite's `queue` (`QInitMem`) and `tga2` (`ReadTGA` allocates two
  variables the other way round).
- libAGL:
  - `directDraw`: `movBsysBloc` (the original's steps in other registers,
    one instruction longer, which moves the functions after it).
  - `HSScan_Stroke`: `cap_to`, `frame_join`, `frame_quad` and `frame_cubic`
    (the stroker's geometry: register allocation, the branches clamping
    an arc cosine, and the 64-bit test for a sharp turn).
  - `hsClipLine`: four compares the other way round.
  - `hsGSbitContext`: `LoadGlyphMetrics` (two pointers in each other's
    registers); every other function matches, but the labels and the
    function-local statics are numbered from a counter the original's
    unidentified code advances further.
  - `hsGSVGDevice`: `PrintfPath` (gcse shares an address the original
    computes twice; 7 instructions longer, which moves the functions after
    it).
  - `hsGBitmapBlitters`: the three blitters that draw a 32-bit bitmap onto
    a 16-bit device and `ChooseBitmapBlitter` (register allocation; the
    perspective blitter clamps its source point in a different order, two
    instructions shorter, which moves the functions after it).
  - `hsGSpriteBlittersClut8`: the two `Xfer` blitters' `Blit` (the
    original tests for a transparent index through a branch ours fills
    from its target, 5 instructions shorter) and the four `Blend` blits
    (register allocation, and the original decodes a color blue first);
    the text is 32 bytes longer in all, which moves the functions after
    them.
  - `hsGScalerContextT2K`: the constructor (gcc keeps a zero and the
    entry's address in registers the original computes again, one
    instruction shorter, which moves the functions after it); the labels
    are numbered as the original's only as far as `ConvertGlyphToPath`.
  - `hsGMaskBlittersA`: the opaque blitter's `BlitMask` (the stores of
    its unrolled bit tests scheduled differently, 4 instructions
    shorter), `DA_SrcOver_Blitter::DoBWMask` (register allocation, one
    instruction longer) and `DA_Shader_Blitter`'s constructor (the device
    and the mask type in each other's registers).
  - `hsFixedMatrix33`: `Map4Pt` (the original compares the magnitudes
    through a tree of branches where ours computes `abs`, 51 instructions
    shorter, which moves the functions after it), `SetPolyToPoly`,
    `MapRect` and `MapPoints` (register allocation).
  - `hsGSpriteBlitters`: the two `SPAN_` functions and the 16-bit blend
    blitters (the original reads a 16-bit pixel sign-extended, and
    register allocation), the two blend shaders (gcc combines their
    byte inserts differently) and `BlitSprite` (two stores scheduled the
    other way round).
  - `hsGBitmapShaderWorkers`: the seven `ShadeSpan`s (register
    allocation, the clamps' below-zero cases the original moves out of
    line, and the bilinear sums scheduled differently); the shaders'
    other functions, `ChooseShader` and the classes' constructors,
    destructors and type_info functions match.
  - `hsGMaskBlitters16`: the opaque and blend blitters' `BlitMask`s,
    `DoBWMask`, the blend `Blit` and `BlitTile`, `BlitLCDMask` and
    `BlitShader16` (register allocation and scheduling; one or a few
    instructions apart, which moves the functions after them).
  - `hsGRasterDevice`: the layer's constructor (`hsGRasterLayer`, used
    by `SaveLayer`; a few loads and stores scheduled differently, same
    length). The other 49 functions match.
  - `hsGNuonBlitters8`: the opaque and blend blitters' `BlitMask`s, the
    blend blitter's `DoBWMask` (8 instructions short, which moves the
    functions after it), `Blit` and `BlitTile` (the original loads each
    pixel sign-extended and masks it, 4 instructions longer),
    `AntiBlendSpan8` and the shader blitter's `BlitShader8` (register
    allocation and scheduling); 25 of 32 functions have the original's
    instructions.
  - `hsGAttribute`: `MakeStrikeDesc` (register allocation, 10
    instructions short, which moves the functions after it),
    `GetTextContext`, `ReanimateObj`, `SetTextFace`, `SetTextSpacing`,
    `SetFontID` and the stream constructor (register allocation and
    scheduling); 83 of 90 functions have the original's instructions.
  - `hsPath`: `UnionExactQuadBounds` (34 instructions short, which moves
    the functions after it), `SubdivideCurveTo` (3 longer), the two
    `Subdivide`s, `IsRect`, the two `Transform`s and the iterator's
    `Next`, `NextContour` and `CloseContour` (register allocation and
    block order); 45 of 55 functions have the original's instructions.
  - `RawDraw`: `FastStrokeLine` (the line's deltas in other registers,
    3 instructions short, which moves the functions after it),
    `drawFull` and `drawBitmap` (scheduling and register allocation),
    `drawPath` (one address kept in a register the original recomputes),
    `drawText` (the half-pixel offset added as an immediate where the
    original loads it into a register, one instruction short) and
    `drawAsciiText` (the underline's stores scheduled into a branch's
    delay slots, one instruction short); 19 of 25 functions have the
    original's instructions.
  - `hsRegion`: `setPath` (the path iterator's address the original
    recomputes, 2 instructions longer, which moves the functions after
    it), `contains` for a rectangle (one shared `return true` placed
    the other way round) and the boolean operator's run merging
    (`Operator::operator()`, the band loop laid out differently, 3
    instructions longer); 52 of 55 functions have the original's
    instructions.
  - `glyph` (T2K): `ReadDeltaXYValue` (x and y in each other's
    registers), `New_EmptyGlyph` (one address the original computes
    twice) and `New_GlyphClassT2K` (the original's steps, with the point
    count spilled where ours spills a field's address; 14 instructions
    shorter).
  - `hsCubic`: `hsCubic::DivideAtMax` (two instructions longer: ours
    doesn't keep the negative test's result in a register, so the
    shared returns differ; its size moves `Subdivide`) and
    `DivideXMax` (the original's steps in other registers).
  - `hsGBitmapScroll`: the two rectangle copies, `TL_2_BR` and
    `BR_2_TL` (the original's steps, with the row pointers and the row
    size in each other's registers; `BR_2_TL` one instruction shorter).
  - `hsGColorTable`: `SetDefaultColorTable` and `Set332ColorTable` (the
    original's steps in other registers).
  - `hsFixMath`: `hsFixDiv` orders two shifts the other way.
  - `hsGEmbossShader`: `ShadeSpan` (the original keeps each color in
    registers and reads the mask as signed bytes).
  - `hsGFontT2K`: the code matches, but gcc numbers a function's static
    table differently, from a counter that headers the SDK doesn't ship
    advance.
  - `hsGTextContext`: the constructor (the underline's offset and
    thickness in other registers), `ApplyExtraSpace` (the original's
    steps in other registers, with one more callee-saved register) and
    `GetPositions` (the end of the glyphs computed in another order
    around a call); all the original's size.
  - `hsGTextOnPath`: `DoTextOnPath` (two frame addresses kept in
    registers that the original recomputes; its size moves `Draw`).
  - `hsGXferMode`: `hsGOpaqueMode::ResolveColors8` (other registers) and
    three of `hsGAlphaMode`'s functions (the original reads alpha bytes
    sign-extended, as if through a private helper).
  - `hsGGlyphCache`: the code and data match, but gcc numbers the
    exception regions' labels from a counter that unidentified headers
    advance (ours are 41 lower).
  - `hsGMaskFilter`: `FilterPath` (the original's steps, other registers;
    its size moves the functions after it).
  - `hsMemory`: `hsChunkAllocator::Allocate` and four of the appender
    iterator's functions (other registers or load order).
  - `hsPathMeasure`: `CountSegments` (the original's steps, one flag
    cleared in a branch's delay slot), `AssureCache` (other registers
    around the segment array's allocation), `FillPairs` (the original
    keeps the table's address in a register) and the segment's
    `GetPosTan` (one register, which changes how its two tangent tails
    are shared).
  - `hsPathMath`: `QuadSegment` has the original's instructions in other
    registers; `CubicSegment` differs more.
  - `hsPathUtils`: `AddArc` (two spilled values in each other's stack
    slots) and `AddQuadratic` (two point copies load y before x); both
    the original's size.
  - `hsRegistry`: `ReanimateIndex` (the same steps in other registers,
    which moves the functions after it) and `FindElem` (two instructions
    in a delay slot the other way round).
  - `HSScan_EdgeList`: `PrepareEdgeList`'s heap sort (the same size, the
    original's steps with addresses computed another way), and the name
    gcc gives its static buffer (`gEdgePtrStorage___843`, original
    `___867`, numbered from a counter that headers advance).
  - `HSScan_Hairline`: `HSScan::HairLine` and `HairRect` (the original's
    steps, with its variables in other callee-saved registers; `HairRect`
    one instruction longer).
  - `HSScan_Path`: `MakeEdgeFromQuad` and `MakeEdgeFromCubic` (the
    original's steps in other registers; the cubic is four instructions
    shorter), `MakeEdgeListFromPath` (other registers, and one shared call
    tail kept apart) and `FillPath` (one callee-saved register fewer); their
    sizes move the functions after them.
  - `hsSfnt`: the 16-bit format 2 cmap lookup (the same size; ours tests
    the character against 256 where the original tests its high byte,
    which keeps one more copy of the character).
  - `shapet` (T2K): `tsi_SHAPET_BOLD_GLYPH` (the original's three passes
    with other registers and spills, eight instructions shorter).
  - `hstrat97` (T2K's auto-hinting strategy, built with `-g`): the
    original's steps, with other registers and spills in
    `ag_DoGlyphProgram97`, the polynomial in `isComplexChar` scheduled
    differently, and `downHeap`'s first loop laid out with one test where
    the original tests at the top and the bottom (24 bytes longer in
    all).
  - `t2k` (T2K's interface, built with `-g`): `T2KDoGriddingSetUp`,
    `T2K_NewTransformation` and `T2K_RenderGlyphInternal` (the original's
    steps, with some values in other callee-saved registers; the
    original's size).
  - `autogrid` (T2K's auto-hinter, built with `-g`): `ag_FindPointPairs`
    (two masks the original keeps in registers), `ag_LINK` (a
    conversion's registers), `ag_ADJUSTSPACING` (a delay slot),
    `ag_FindLinks` (the original keeps its swap temporary on the stack),
    `ag_ProcessOutline` (two parameters in other registers) and
    `ag_SetUpCvt` (registers, and a copy of the rounded x height); the
    text is 32 bytes shorter, which moves the functions after them.
  - `t1` (T2K's Type 1 font reader, built with `-g`):
    `PSNameToCodeFromEncodingVector` (the original's steps, with the
    address of `t->decryptedData` computed in its loop where the original
    computes it once before; the original's size).
  - `t2ksc` (T2K's scan converter, built with `-g`): `MakeEdgeList` and
    `Make3rdDegreeBezierEdgeList` (the original's steps, with variables
    in other callee-saved registers) and `MakeBits` (some temporaries in
    other registers, so a few instructions scheduled differently); their
    sizes move `tsi_NewScanConv` and `tsi_DeleteScanConv`.
  - `hsWide`: all but `Div(const hsWide*)` (the original's steps in other
    registers or order).
  - `HSScan_Rect`: `FrameRect` (the same steps in other registers and
    order).
- libAGLEffects:
  - `hsGDistanceKernel`: the constructor (one load delay slot the
    original fills) and `Apply` (the edges' mask values converted to bytes
    in other registers, 5 instructions short).
  - `hsGCrackPathEffect`: `Filter` (the path length kept in a register the
    original spills, 3 instructions short).
  - `hsGScatterMaskFilter`: `Filter` (each sample's limit to the pixel's
    own coverage compares without the original's byte conversion, 2
    instructions short).
  - `hsGRadialGradientShader` and `hsGGradientShader`: `ShadeSpan` (the
    blend between two stops in another schedule; the radial shader's
    mirror tile also takes the absolute value in place, one instruction
    short).
  - `hsGEmboss`: `PerformLighting` (other spills and schedule, 23
    instructions short), `AdrianBlur` (the box sums' indexes strength
    reduced another way, one instruction longer) and `Apply3x3Kernel`
    (the rows' pointers derived another way).
- libNuonAGL:
  - `NuonPlatformChannelManager`: the 7-argument `InitPixmaps` (the
    pixmap memory in another register).
  - `NuonYccColorTable`: both `SetColors`, `GetAglColorTable`,
    `MakeCaptureColorTable`, `SetDefaultColorTable1`, `PrintState` and
    the conversions `MapYccToRgb` and `MapRgbToYcc` (their double-precision
    clamps, `hsMaximum(lo, hsMinimum(hi, x))`, reproduce the original's
    branches; the rest is scheduling, register allocation and how the
    static `gByte6` tables are initialized).
  - `NuonRaster`: `Erase(UInt8)` (the original starts with three jumps
    around its body, the stubs g++ emits for some construct not
    reproduced here; 12 bytes, which move the functions after it).

Every member of every library now has source.

The games link a few library objects that differ from SDK release 2's and
were built by the May 2001 SDK's tools (`dtoa`, `mprec`, the C++ runtime's
`tinfo`); their repositories list them.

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
- **The C runtime is stock upstream code with VM Labs' flags.** newlib was
  built with `-O2 -mreopt -fno-builtin -DMISSING_SYSCALL_NAMES` (no `-g`,
  which changes the packets `llama` makes); gcc's libgcc with its usual
  flags but without `-DCROSS_COMPILE`, and a target that uses collect2,
  DWARF 2 unwinding, 32 registers and a downward stack; libio and libstdc++
  with `-g -O2` (and `-fno-implicit-templates` for libstdc++).
- **Space Invaders XL and Iron Soldier 3 were built with an SDK of May 2001,**
  older than both SDKs we have: their programs carry `crtcore.s` 1.24 and
  `c_patches.c` 1.12.2.5 (May 2001), and NISE 1.54; their `VidDisplay` is
  the 36-byte one that SDK 0.86.2 (14 June 2001) grew to 40 bytes. Its
  sources differ from SDK release 2's in places, kept here as variants
  (`src/<library>-may2001`, `nuon-libmatch.py --variant may2001`): its
  `llama` encoded `dec rc0` together with an `addr #0,rx`, which the later
  `llama` only does when the source says so, and its C library has newlib
  1.7.0's `memset` where SDK release 2 took `memset` and `bsearch` from a
  later newlib, and its libgcc's C++ runtime unwinds exceptions with
  setjmp and longjmp (`-fsjlj-exceptions`, no DWARF 2 frame information)
  where SDK release 2's uses DWARF 2, and has gcc 2.95.2's `exception.cc`
  (which passes a cleanup the adjusted pointer, not the original). Its
  compiler lacks the pattern that ors a shifted register into another
  (`or r1,>>#-16,r10`: it shifts, then ors, and schedules what's around
  them accordingly), which `tools/nuon-ccpatch.py` removes from copies of
  our compilers. Its `BIGGEST_ALIGNMENT` was 32 bits where ours is 128
  (for `ld_v` and `st_v`): arrays and structures on the stack, switch
  tables and doubles are aligned to 4 bytes, not 16 and 8, and which unions
  and structures fit in registers follows (with `MAX_FIXED_MODE_SIZE` 64,
  gcc's default, where ours has 128). And it called `__nedf2` for every
  comparison of doubles (fp-bit's comparisons all return the same
  three-way result), as the games' own code does. `nuon-ccpatch.py` makes
  our Linux `cc1` and `cc1plus` do both, in their machine code. It adds a
  `nop` before `rts` in leaf functions, and loads a signed halfword as a
  word it masks, in the address register, copying the address first if
  it's needed after (`tools/fixup-may2001.py` does both to our compiler's
  output, the second where the code allows). The developer SDK of June 2001
  has some of the same: its libgcc's C++ operators (`new.o`, `opnew.o` and
  the rest) come out of the 32-bit alignment, but its `_fixunsdfsi` calls
  `__gedf2`. In other ways (register allocation, which instructions fill
  delay slots) the May 2001 compiler differs from every compiler we have,
  so the C it built that those differences touch (`tinfo`, `tinfo2`,
  `dtoa`, `mprec`) can't be rebuilt yet. Its `llama` was 2.74: where the
  optimizer moves an `add` past a compare it makes it an `addm` (which
  leaves the flags alone), and 2.74 then put back the shorter `add`
  whatever that did to the flags, which 2.75 stopped ("alternate forms ...
  which have side effects which are dangerous in that location");
  `nuon-ccpatch.py` takes that test out of our `llama` 2.80, and
  `vfprintf` then comes out as the games have it. The developer SDK of
  June 2001 has a C library built with the Linux tools: its `vfprintf` and
  `vfiprintf` are newlib 1.7.0's as they come out of them, where SDK
  release 2's have VM Labs' changes. The code a game's
  developers compiled themselves is from yet another: Space Invaders XL's
  own build of libmutil's `vidset` comes out byte for byte from SDK
  release 2's Windows `mgcc` with `fixup-may2001.py` (and the older
  36-byte `VidDisplay`), but its C++ saves `rz` in leaf functions and
  doesn't fold shifts into adds, which no compiler we have does.
- **NISE was built with `-Os`,** both SDK release 2's 1.552 and the games'
  1.54 (with the May 2001 compiler's `nop` before `rts`). Its source
  addresses the parameter block through a `long *` indexed with
  `<nuon/nise.h>`'s enums (`localBuffer[kNISEFilterType]`), so the compiler
  reloads the pointer after every store; 1.54's `PCMSetFilter` and
  `PCMSetLFO` still used the header's structures, which it doesn't.
- **VM Labs' assembly rebuilds from its disassembly.** `tools/nuon-asmsrc.py`
  writes `llama` source for an object: labels and `.module` names from its
  symbols, equates from its absolute symbols, local labels for other branch
  targets, relocated operands as the symbols they name, `bra t,` for the
  long form of an unconditional branch, `.origin` for code with a run
  address, the section's alignment, and `.ds` for sections that only
  reserve space; `add` and `sub` with a long immediate in their
  three-operand form, which llama doesn't shorten. libgcc's and libc's
  assembly and librombios's `hooks.o` rebuild from it exactly, and with
  `--verify` all 33 of libm3dl's (the MPE renderers, made of overlays):
  libm3dl was assembled in 2000 with a llama older than SDK 0.84's, which
  started choosing shorter forms for some immediates (`eor #5,<>#-5`
  for `eor #160`, `sub #1` for `add #-1`), so `--verify` writes the
  packets ours encodes differently as the original's words.
  `crt0.o` mixes kinds of code: start-up code for the cache, patch code
  that runs from MPE local memory (`.nocache`, with the pads its source
  spelled out; told apart by packets that cross a cache line), tables of
  byte sequences and C's static data in code sections. The generator
  splits code at its labels, writes stretches that are no code (bytes that
  don't decode, a word relocation where a packet would start, all zeros)
  as words, and with `--verify` writes packets llama rejects as words too.
- **SDK release 1 is release 2 with older libraries.** They have the same
  compilers, and the same C library, libgcc, C++ libraries, libm3dl and
  start-up objects; release 2 reassembled the rest with llama 2.84 and
  moved librombios, libpe (3.0.0.87 to .88), libmml2d (2.27 to 2.28) and
  libsynth on. Against release 1 the same sources rebuild the same members
  (librombios with `src/librombios-release1`), but for the libraries whose
  source it shipped: its libmml2d, libmltxt, libmml3d and libmutil were
  built from slightly older files than the ones in its `lib/src` (the line
  numbers in `assert` calls and the copyright years in the version strings
  differ), so 11 of their members don't match.
- **Games use different SDK releases.** Ballistic, Crayon Shin-chan 3, Merlin
  Racing and Space Invaders XL link the libm3dl that both SDK release 2 and
  VM Labs' developer SDK of June 2001 have; Space Invaders XL's libgcc is the
  developer SDK's. Tempest 3000, Freefall 3050 A.D. and the Next Tetris
  sampler link MML2D and MGL code older than either, from a release nobody
  has published.

- **How a C++ source was written shows in the code gcc makes from it.**
  An implicit constructor is emitted out of line unless the class declares
  an inline one; the arguments of a call are computed before any is pushed
  only when some of them are calls (an inline accessor counts); `x == k`
  materialized as a value (`eor`, `abs`, `sub`, `lsr`) is an inline
  predicate returning it; a loop left by `break` and by `return` tests its
  exit in different places; and a function that shares one `return 0`
  block at its end is written with guard clauses that return -1, not with
  a `return 0` in each branch.
- **Whole files need more than identical code.** The originals' debugging
  information has every declaration of the headers they included (libgcc's
  has the target's `enum reg_class`), and an object built without `-g`
  names the compiler's temporary file, a random name no build reproduces.

## Setting up

You need:

- a clone of [cubanismo/nuon-sdk](https://github.com/cubanismo/nuon-sdk) with
  its full history (`git fetch --unshallow` if it is shallow): the original
  SDK release 2 install is its first commit, and its Linux and Windows tools
  build everything;
- Wine, to run SDK release 2's Windows tools;
- for disassembling (the game repositories, and `--show` diffs here), a
  build of [nuon-llvm](https://github.com/jim-edwards/nuon-llvm): its
  `llvm-mc`, `llvm-objdump` and `nuon-cof2elf`.

Then make the reference trees the tools compare against (checked against
`tools/ref.sha1`), and fetch newlib 1.7.0 and gcc 2.95.3:

```sh
make ref NUON_SDK=../nuon-sdk
make upstream
```

For the game scan, the libraries of VM Labs' developer SDK of June 2001 can
be added: download `NUON_Tech_Data.zip` from the "NUON Tech Data" link on
[nuon-dome.com](https://www.nuon-dome.com/download.html) and run
`make ref NUON_SDK=../nuon-sdk OFFICIAL_ZIP=path/to/NUON_Tech_Data.zip`.

SDK release 1 (29 October 2001) can be added too, from its installer
`NUON_SDK.exe` (`tools/nuon-isx.py` unpacks it without running it; it
needs `7z`): `make ref ... RELEASE1_EXE=path/to/NUON_SDK.exe`, then
`make status-release1` rebuilds every library against it, with its llama
(2.83), and writes `docs/status-release1.md`.

## Checking

```sh
make status NUON_SDK=../nuon-sdk
```

rebuilds every library member that has source and writes `docs/status.md`.
To see how one member differs:

```sh
python3 tools/nuon-libmatch.py --sdk ../nuon-sdk --ref ref/vmlabs \
    --tools ../nuon-llvm/build/llvm/bin --show vidset.o libs/mutil.toml
```

To put the rebuilt libraries together as archives and compare them with
the SDK's whole file (`build/exact`, `docs/exact.md`):

```sh
make exact NUON_SDK=../nuon-sdk
```

To scan programs from your own discs (`nuon.run` or `.cof` files), after
`make exact` with the rebuilt libraries as a build of their own:

```sh
make games GAMES="path/to/game1.run path/to/game2.run"
```

## Layout

- `libs/<name>.toml`: one per SDK library: the archive, where its source is,
  the toolchain and flags (see `nuon-libmatch.py` for the format).
- `src/<library>/`: source written here, found before the upstream source
  of the same name: VM Labs' own C and assembly (`src/libc`: bget, rand,
  the system calls...; `src/libgcc/asm`: the floating-point and division
  routines; `src/librombios`; `src/libm3dl`: the renderers' assembly;
  `src/libnise/NISEcommbus.s`; `src/crt`: the start-up objects), the
  stand-ins for files that gcc's and libiberty's configure scripts
  generated for VM Labs' port (`src/libgcc/config`,
  `src/libiberty/config.h`), and decompiled libraries: `src/libnise`, NISE
  1.552 as SDK release 2 has it, with the sound engine's programs for an
  MPE; `src/libsynth`, `src/libsprite`, `src/libpe`, `src/libterm`,
  `src/libmovie`; `src/libAGL` and `src/t2k`, the T2K font engine that
  libAGL and libmltxt both have. Data assets (fonts, the wavetable) stay
  the SDK's: their sources `.binclude` files the build extracts from the
  SDK's objects (`binclude` in the library configurations).
- `src/<library>-may2001/`: the files that differ in the SDK release of May
  2001 those games were built with, among them NISE 1.54
  (`src/libnise-may2001/NISElib.c`, which each game's `make match` checks
  against the game, and its sound engine, which both games link).
- `tools/nuon-ccpatch.py`, `tools/fixup-may2001.py`: the differences
  between the SDK's `mgcc` and the compiler that built those games' NISE
  and some of their C library: copies of the compilers without the
  instruction patterns that one lacked, with its 32-bit
  `BIGGEST_ALIGNMENT` and its `__nedf2` comparisons, and a `llama` that
  shortens instructions as 2.74 did (an SDK tree to pass as `--sdk`), and
  changes to `mgcc`'s output (`--fixup`). `nuon-ccpatch.py --pid N` also
  makes the Windows compilers run as if their process ID were N, which is
  what gcc names a C++ file's frame information after when the file has
  nothing public to name it after (`__GLOBAL_$F$hsMatrix33.cpp4iaaaa`).
- `tools/setup-ref.sh`, `tools/ref.sha1`, `tools/official.sha1`,
  `tools/release1.sha1`, `tools/nuon-isx.py` (InstallShield 6): making and
  checking the reference trees; `tools/fetch-upstream.sh`: newlib and gcc
  (2.95.3, and 2.95.2 for the May 2001 SDK's C++ runtime).
- The matching tools, used here and by the game repositories (each
  explains itself with `--help`):
  - `tools/nuon-libmatch.py`: rebuilds library members with the SDK's tools
    and compares them with the originals (`make status`); with
    `--force-toolchain`, `--fixup` and `--archive-dir` it also builds the
    libraries the way a game's were built, as archives to search games for.
    A member's settings can give its compiler another path to name it by
    (`compile_as`), strip an assembled program to its exports (`strip`,
    with `vmstrip`), and extract the data a source `.binclude`s from the
    SDK's object (`binclude`).
  - `tools/nuon-libcover.py`: reports which library functions named in a
    program rebuild exactly from source.
  - `tools/nuon-sigscan.py`: finds library functions in programs and writes
    symbol files of them (`make games`).
  - `tools/nuon-split.py`, `tools/nuon-relink.py`: turn a program's code
    into assembly (labelled with its symbols and the library's) and its
    data into files, and put them back together.
  - `tools/nuon-objsplit.py`, `tools/nuon-objlink.py`: for a program that
    kept its symbol table, the same object by object: each object the
    linker read becomes relocatable assembly, or, when a library (rebuilt
    here, or the SDK's) has it, a reference to that archive member; then
    the objects are linked again with nuon-llvm's `nuon-ld` in the
    original order and checked against the program. A member that differs
    only in the junk the VM Labs tools left in its end padding is still
    that member; the padding is recorded and put back.
  - `tools/nuon-libplace.py`: for a program that kept no symbol table, finds
    where each library object `nuon-sigscan.py` named is (its code from its
    functions, its data and imports from its relocations) and checks it
    linked there byte for byte; `nuon-split.py --objects` and
    `nuon-relink.py --objects` then link those objects from the libraries
    in place of the program's own bytes (Iron Soldier 3's 328). Members
    that are a program for an MPE with no relocations (NISE's sound
    engine) are found by their bytes; `nuon-objsplit.py` links those too,
    when no object names them.
  - `tools/nuon-asmsrc.py`: writes `llama` source for an assembly object
    with no source.
  - `tools/nuon-mpesrc.py`: writes source for code a program keeps in main
    memory and copies to an MPE to run (an overlay): disassembled at the
    address it runs at, its branches and calls to labels, and checked
    against the bytes (Iron Soldier 3's MPE programs).
  - `tools/nuon-cmatch.py`: compiles decompiled C with the SDK's `mgcc`
    (with a project's fixups for compiler differences), assembles each
    function at its place in a cache line as `llama -c` would have, and
    compares it with the program's code at its address.
  - `tools/nuon-symmap.py`, `tools/nuon-coffdbg.py`: a program's functions
    by source file, and its debugging information as C declarations.
  - `tools/nuon-disc.py`: puts rebuilt files into a copy of a disc image.
  - `tools/nuondecomp.py`: the code they share.
- `docs/`: the generated reports.

## License

The work in this repository is dedicated to the public domain under
[CC0 1.0](LICENSE). That covers only the contributors' own work; see
[NOTICE](NOTICE).
