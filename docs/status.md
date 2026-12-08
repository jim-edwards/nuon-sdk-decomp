# Library rebuild status

Written by nuon-libmatch.py. match: identical; pad: identical but for junk in alignment padding; diff: differs; nosrc: no source yet; error: the source didn't build.

| Library | Members | match | pad | diff | nosrc | error | Functions matching |
|---|---:|---:|---:|---:|---:|---:|---:|
| libAGLEffects.a | 17 | 0 | 0 | 0 | 17 | 0 | 0/249 |
| libAGL.a | 105 | 0 | 0 | 0 | 105 | 0 | 0/1989 |
| libc_p.a | 244 | 174 | 3 | 19 | 48 | 0 | 266/347 |
| libc.a | 244 | 175 | 2 | 19 | 48 | 0 | 265/347 |
| libgcc.a | 77 | 55 | 0 | 0 | 22 | 0 | 195/296 |
| libiostream.a | 57 | 53 | 3 | 1 | 0 | 0 | 725/725 |
| libio.a | 49 | 45 | 4 | 0 | 0 | 0 | 145/145 |
| libjpeg.a | 47 | 44 | 3 | 0 | 0 | 0 | 340/340 |
| libm3dl.a | 42 | 10 | 0 | 27 | 5 | 0 | 253/405 |
| libmgl.a | 23 | 23 | 0 | 0 | 0 | 0 | 429/429 |
| libmltxt.a | 19 | 3 | 1 | 0 | 15 | 0 | 29/190 |
| libmml2d.a | 62 | 58 | 4 | 0 | 0 | 0 | 897/897 |
| libmml3d.a | 11 | 7 | 4 | 0 | 0 | 0 | 159/159 |
| libmovie.a | 1 | 0 | 0 | 0 | 1 | 0 | 0/8 |
| libm_p.a | 162 | 162 | 0 | 0 | 0 | 0 | 184/184 |
| libm.a | 162 | 162 | 0 | 0 | 0 | 0 | 184/184 |
| libmutil.a | 15 | 13 | 2 | 0 | 0 | 0 | 42/42 |
| libnise.a | 4 | 0 | 0 | 0 | 4 | 0 | 0/48 |
| libNuonAGL.a | 6 | 0 | 0 | 0 | 6 | 0 | 0/138 |
| libpe.a | 17 | 0 | 0 | 0 | 17 | 0 | 0/88 |
| librombios.a | 6 | 0 | 0 | 0 | 6 | 0 | 0/8 |
| libsprite.a | 5 | 0 | 0 | 0 | 5 | 0 | 0/34 |
| libstdc++.a | 74 | 68 | 3 | 3 | 0 | 0 | 1138/1139 |
| libsynth.a | 6 | 0 | 0 | 0 | 6 | 0 | 0/76 |
| libterm.a | 2 | 0 | 0 | 0 | 2 | 0 | 0/11 |

Members marked match or nosrc aren't listed below.

## libc_p.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| bcopy.o | diff | 0/1 | sections ['text', 'data'], original ['text']; text: relocations differ; text: size 92, original 16; symbols differ |
| bsearch.o | diff | 0/1 | text: size 228, original 192 |
| environ.o | diff | 0/0 | sections ['text', 'data'], original ['text']; symbols differ |
| execve.o | diff | 0/1 | sections ['text', 'data'], original ['text']; text: relocations differ; text: size 92, original 16; symbols differ |
| filer.o | diff | 2/5 | text: relocations differ; text: size 632, original 664; symbols differ |
| locale.o | pad | 4/4 | rodata: padding differs |
| malloc.o | diff | 0/0 | text: relocations differ; text: size 288, original 0; data: size 12, original 4; symbols differ |
| mallocr.o | diff | 0/3 | text: relocations differ; text: size 868, original 284; data: size 16, original 12; symbols differ |
| memcpy.o | diff | 0/1 | sections ['text', 'data'], original ['text']; text: relocations differ; text: size 128, original 372; symbols differ |
| memmove.o | diff | 0/1 | sections ['text', 'data'], original ['text']; text: relocations differ; text: size 204, original 324; symbols differ |
| memset.o | diff | 0/1 | text: size 224, original 212 |
| mstats.o | diff | 0/0 | sections ['text', 'data', 'rodata'], original ['text', 'data']; text: relocations differ; text: size 388, original 0; data: size 8, original 4; symbols differ |
| perror.o | diff | 0/1 | text: relocations differ; text: size 288, original 160; data: size 8, original 4; rodata: size 4, original 8; symbols differ |
| puts.o | pad | 2/2 | rodata: padding differs |
| rand.o | diff | 0/4 | text: relocations differ; text: size 384, original 448; symbols differ |
| reent.o | diff | 0/0 | text: relocations differ; text: size 492, original 0; data: size 812, original 804; symbols differ |
| sbrkr.o | diff | 0/0 | text: relocations differ; text: size 124, original 0; data: padding differs; symbols differ |
| signal.o | diff | 0/1 | sections ['text'], original ['text', 'data']; text: relocations differ; text: size 0, original 80; symbols differ |
| time.o | diff | 0/1 | sections ['text'], original ['text', 'data']; text: relocations differ; text: size 0, original 148; symbols differ |
| tmpnam.o | pad | 5/5 | rodata: padding differs |
| vfiprintf.o | diff | 3/4 | text: relocations differ; text: size 4448, original 4800; rodata: relocations differ; newlib builds it from vfprintf.c |
| vfprintf.o | diff | 5/6 | text: relocations differ; text: size 7924, original 8468; rodata: relocations differ; symbols differ |

## libc.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| bcopy.o | diff | 0/1 | text: relocations differ; text: size 36, original 16 |
| bsearch.o | diff | 0/1 | text: size 164, original 148 |
| environ.o | diff | 0/0 | sections ['text', 'data'], original ['text']; symbols differ |
| execve.o | diff | 0/1 | text: relocations differ; text: size 36, original 16 |
| filer.o | diff | 1/5 | text: relocations differ; text: size 372, original 380; symbols differ |
| malloc.o | diff | 0/0 | sections ['text'], original ['text', 'data']; text: relocations differ; text: size 132, original 0; symbols differ |
| mallocr.o | diff | 0/3 | text: relocations differ; text: size 660, original 100; symbols differ |
| memcpy.o | diff | 0/1 | text: size 76, original 372 |
| memmove.o | diff | 0/1 | text: relocations differ; text: size 152, original 324 |
| memset.o | diff | 0/1 | text: contents differ |
| mstats.o | diff | 0/0 | sections ['text', 'rodata'], original ['text', 'data']; text: relocations differ; text: size 280, original 0; symbols differ |
| perror.o | diff | 0/1 | text: relocations differ; text: size 184, original 96; rodata: size 4, original 8; symbols differ |
| puts.o | pad | 2/2 | rodata: padding differs |
| rand.o | diff | 0/4 | text: relocations differ; text: size 164, original 228; symbols differ |
| reent.o | diff | 0/0 | text: relocations differ; text: size 396, original 0; symbols differ |
| sbrkr.o | diff | 0/0 | sections ['text'], original ['text', 'data']; text: relocations differ; text: size 76, original 0; symbols differ |
| signal.o | diff | 0/1 | text: size 0, original 20; symbols differ |
| time.o | diff | 0/1 | text: relocations differ; text: size 0, original 100; symbols differ |
| tmpnam.o | pad | 5/5 | rodata: padding differs |
| vfiprintf.o | diff | 3/4 | text: relocations differ; text: size 4256, original 4608; rodata: relocations differ; newlib builds it from vfprintf.c |
| vfprintf.o | diff | 5/6 | text: relocations differ; text: size 7636, original 8180; rodata: relocations differ; symbols differ |

## libiostream.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| iofscanf.o | pad | 1/1 | text: padding differs |
| builtinbuf.o | diff | 0/0 | symbols differ; every function matches; gcc names the file's frame-info symbol after the source path and a suffix made from the time and process ID of the build (__GLOBAL_$F$.._.._.._egcs_libio_builtinbuf.ccSR30qa), which can't be reproduced |
| osform.o | pad | 3/3 | rodata: padding differs |
| editbuf.o | pad | 47/47 | rodata: padding differs |

## libio.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| iofscanf.o | pad | 1/1 | text: padding differs |
| iofprintf.o | pad | 1/1 | text: padding differs |
| iosprintf.o | pad | 1/1 | text: padding differs |
| iosscanf.o | pad | 1/1 | text: padding differs |

## libjpeg.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| jutils.o | pad | 5/5 | text: padding differs |
| jerror.o | pad | 6/6 | text: padding differs |
| jmemnobs.o | pad | 8/8 | text: padding differs |

## libm3dl.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| mpr.o | diff | 0/1 | mprc: size 1060, original 1076 |
| mprscrbf.o | diff | 0/1 | mprscrbf: relocations differ; mprscrbf: size 156, original 132 |
| mprimg.o | diff | 0/1 | mprimg: relocations differ; mprimg: size 1740, original 1748 |
| mprtile.o | diff | 0/1 | mprtile: relocations differ; mprtile: size 652, original 668 |
| mprsprc.o | diff | 0/1 | mprsprc: relocations differ; mprsprc: size 1180, original 1188 |
| mprsprca.o | diff | 0/1 | mprsprca: relocations differ; mprsprca: contents differ |
| mprsprcs.o | diff | 0/1 | mprsprcs: relocations differ; mprsprcs: contents differ |
| mprtri.o | diff | 0/1 | mprtri: contents differ |
| mprtria.o | diff | 0/1 | mprtria: contents differ |
| mprtris.o | diff | 0/1 | mprtris: contents differ |
| mprscrcv.o | diff | 0/1 | mprscrcv: relocations differ; mprscrcv: size 616, original 624 |
| mbm.o | diff | 0/2 | text: relocations differ; text: size 1004, original 1152; symbols differ |
| setup.o | diff | 0/3 | text: relocations differ; text: size 680, original 764; symbols differ |
| rendobj.o | diff | 0/2 | text: relocations differ; text: size 384, original 356; symbols differ |
| robjdata.o | diff | 9/23 | text: relocations differ; text: contents differ; symbols differ |
| robjdamb.o | diff | 9/23 | text: relocations differ; text: contents differ; symbols differ |
| setscbuf.o | diff | 0/1 | text: relocations differ; text: size 164, original 152 |
| scrconv.o | diff | 0/1 | text: relocations differ; text: size 248, original 268 |
| drawprim.o | diff | 2/7 | text: relocations differ; text: size 668, original 688; symbols differ |
| mpt.o | diff | 78/90 | text: contents differ |
| nearclip.o | diff | 4/6 | text: relocations differ; text: contents differ |
| light.o | diff | 6/7 | text: contents differ |
| math.o | diff | 11/13 | text: relocations differ; text: size 2128, original 2172; symbols differ |
| aabb.o | diff | 0/2 | text: relocations differ; text: size 468, original 520; symbols differ; AABB.C is C: the makefile names it aabb.c, which Windows finds |
| scrmode.o | diff | 0/15 | text: relocations differ; text: size 6856, original 12348; symbols differ |
| mprinltb.o | diff | 126/175 | dummy: contents differ; inn021: contents differ; inn026: contents differ; inn061: contents differ; inn073: contents differ; inn076: contents differ; inn080: contents differ; inn084: contents differ; inn0F3: contents differ; inn0F6: contents differ; inn121: contents differ; inn161: contents differ; inn173: contents differ; inn176: contents differ; inn180: contents differ; inn184: contents differ; inn1A1: padding differs; inn1F3: contents differ; inn1F6: contents differ; inn221: size 164, original 172; inn223: size 180, original 188; inn229: size 276, original 284; inn22B: size 308, original 316; inn22E: size 316, original 324; inn231: size 316, original 324; inn233: size 412, original 420; inn239: size 436, original 444; inn23B: size 476, original 484; inn261: size 284, original 292; inn263: size 316, original 324; inn26B: size 348, original 356; inn271: size 436, original 444; inn273: size 548, original 556; inn27B: size 488, original 496; inn280: contents differ; inn284: contents differ; inn2A1: size 188, original 196; inn2A3: size 212, original 220; inn2A9: size 292, original 300; inn2AB: size 324, original 332; inn2B1: size 332, original 340; inn2B3: size 420, original 428; inn2B9: size 460, original 468; inn2BB: size 512, original 520; inn2E1: size 308, original 316; inn2E3: size 348, original 356; inn2EB: size 332, original 340; inn2F1: size 452, original 460; inn2F3: size 556, original 564; inn2FB: size 520, original 528 |
| version.o | diff | 0/0 | rodata: contents differ |

## libmltxt.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| m2txt.o | pad | 22/22 | rodata: padding differs |

## libmml2d.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| rsqrt.o | pad | 1/1 | text: padding differs |
| odma.o | pad | 1/1 | text: padding differs |
| m2ddraw.o | pad | 13/13 | rodata: padding differs |
| mlseq.o | pad | 6/6 | rodata: padding differs |

## libmml3d.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| m3dbuf.o | pad | 18/18 | rodata: padding differs |
| m3djpeg.o | pad | 3/3 | rodata: padding differs |
| m3dlite.o | pad | 2/2 | text: padding differs |
| load3d.o | pad | 3/3 | rodata: padding differs |

## libmutil.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| msprintf.o | pad | 5/5 | rodata: padding differs |
| mpedma.o | pad | 3/3 | text: padding differs |

## libstdc++.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| cstringi.o | diff | 0/0 | symbols differ; no code; the frame-info symbol's name has a time-based suffix (see libiostream) |
| iofscanf.o | pad | 1/1 | text: padding differs |
| builtinbuf.o | diff | 0/0 | symbols differ; every function matches; the frame-info symbol's name has a time-based suffix (see libiostream) |
| osform.o | pad | 3/3 | rodata: padding differs |
| editbuf.o | pad | 47/47 | rodata: padding differs |
| strerror.o | diff | 3/4 | text: relocations differ; text: padding differs; rodata: relocations differ; rodata: size 3636, original 3436; the error message table is 200 bytes longer than the original: the SDK release 2 headers define more errno values than the build saw |
