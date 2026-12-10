# Library rebuild status

Written by nuon-libmatch.py. match: identical; pad: identical but for junk in alignment padding; flag: identical but for the flag that says code also holds data (the source writes packets the llama we have encodes differently as words); diff: differs; nosrc: no source yet; error: the source didn't build.

| Library | Members | match | pad | flag | diff | nosrc | error | Functions matching |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| libAGLEffects.a | 17 | 0 | 0 | 0 | 0 | 17 | 0 | 0/249 |
| libAGL.a | 105 | 20 | 2 | 0 | 1 | 82 | 0 | 101/1989 |
| libc_p.a | 244 | 237 | 3 | 0 | 3 | 1 | 0 | 339/347 |
| crt0.o | 4 | 1 | 3 | 0 | 0 | 0 | 0 | 460/460 |
| crtend.o | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0/0 |
| libc.a | 244 | 232 | 8 | 0 | 3 | 1 | 0 | 339/347 |
| libgcc.a | 77 | 77 | 0 | 0 | 0 | 0 | 0 | 296/296 |
| libiostream.a | 57 | 53 | 3 | 0 | 1 | 0 | 0 | 725/725 |
| libio.a | 49 | 45 | 4 | 0 | 0 | 0 | 0 | 145/145 |
| libjpeg.a | 47 | 44 | 3 | 0 | 0 | 0 | 0 | 340/340 |
| libm3dl.a | 42 | 26 | 1 | 7 | 5 | 3 | 0 | 374/405 |
| libmgl.a | 23 | 23 | 0 | 0 | 0 | 0 | 0 | 429/429 |
| libmltxt.a | 19 | 6 | 0 | 0 | 2 | 11 | 0 | 29/190 |
| libmml2d.a | 62 | 60 | 2 | 0 | 0 | 0 | 0 | 897/897 |
| libmml3d.a | 11 | 7 | 4 | 0 | 0 | 0 | 0 | 159/159 |
| libmovie.a | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 1/8 |
| libm_p.a | 162 | 162 | 0 | 0 | 0 | 0 | 0 | 184/184 |
| libm.a | 162 | 162 | 0 | 0 | 0 | 0 | 0 | 184/184 |
| libmutil.a | 15 | 14 | 1 | 0 | 0 | 0 | 0 | 42/42 |
| libnise.a | 4 | 0 | 1 | 0 | 1 | 2 | 0 | 18/48 |
| libNuonAGL.a | 6 | 0 | 0 | 0 | 0 | 6 | 0 | 0/138 |
| libpe.a | 17 | 4 | 0 | 0 | 2 | 11 | 0 | 9/88 |
| librombios.a | 6 | 2 | 4 | 0 | 0 | 0 | 0 | 8/8 |
| libsprite.a | 5 | 1 | 0 | 0 | 2 | 2 | 0 | 5/34 |
| libstdc++.a | 74 | 68 | 3 | 0 | 3 | 0 | 0 | 1138/1139 |
| libsynth.a | 6 | 3 | 1 | 0 | 0 | 2 | 0 | 55/76 |
| libterm.a | 2 | 0 | 0 | 0 | 1 | 1 | 0 | 1/11 |

Members marked match or nosrc aren't listed below.

## libAGL.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| hsClipLine.o | diff | 0/1 | text: contents differ; four compares are the other way round (cmp r0,r13 / bra ge for cmp r13,r0 / bra le): written f > t, gcse folds t's first value (-1) into the first, which the original didn't |
| hsGMask.o | pad | 2/2 | text: padding differs |
| hsOutputStream.o | pad | 23/23 | rodata: padding differs |

## libc_p.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| getopt.o | pad | 1/1 | rodata: padding differs |
| profil2.o | diff | 0/2 | sections ['text', 'data'], original ['text']; text: relocations differ; text: size 264, original 148; symbols differ |
| puts.o | pad | 2/2 | rodata: padding differs |
| tmpnam.o | pad | 5/5 | rodata: padding differs |
| vfiprintf.o | diff | 3/4 | text: relocations differ; text: size 4448, original 4800; rodata: relocations differ; newlib builds it from vfprintf.c |
| vfprintf.o | diff | 5/6 | text: relocations differ; text: size 7924, original 8468; rodata: relocations differ; symbols differ |

## crt0.o

| Member | Status | Functions | Notes |
|---|---|---:|---|
| gcrt0.o | pad | 224/224 | data: padding differs |
| crt0p.o | pad | 6/6 | data: padding differs |
| gcrt0p.o | pad | 9/9 | text: padding differs |

## libc.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| calloc.o | pad | 1/1 | text: padding differs |
| callocr.o | pad | 1/1 | text: padding differs |
| fgetc.o | pad | 1/1 | text: padding differs |
| getc.o | pad | 1/1 | text: padding differs |
| getopt.o | pad | 1/1 | rodata: padding differs |
| isprint.o | pad | 2/2 | text: padding differs |
| profil2.o | diff | 0/2 | text: relocations differ; text: size 144, original 148; symbols differ |
| puts.o | pad | 2/2 | rodata: padding differs |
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
| mprscrbf.o | flag | 1/1 | mprscrbf: marked as holding data (words in the code) |
| mprtile.o | flag | 1/1 | mprtile: marked as holding data (words in the code) |
| mprscrcv.o | flag | 1/1 | mprscrcv: marked as holding data (words in the code) |
| mbm.o | diff | 0/2 | text: relocations differ; text: size 1004, original 1152; symbols differ |
| setup.o | diff | 0/3 | text: relocations differ; text: size 708, original 764; symbols differ |
| rendobj.o | diff | 0/2 | text: relocations differ; text: size 384, original 356; symbols differ |
| robjdata.o | flag | 23/23 | text: marked as holding data (words in the code) |
| robjdamb.o | flag | 23/23 | text: marked as holding data (words in the code) |
| nearclip.o | flag | 6/6 | text: marked as holding data (words in the code) |
| math.o | flag | 13/13 | text: marked as holding data (words in the code) |
| aabb.o | diff | 0/2 | text: relocations differ; text: size 468, original 520; symbols differ; AABB.C is C: the makefile names it aabb.c, which Windows finds |
| scrmode.o | diff | 0/15 | text: relocations differ; text: size 6856, original 12348; symbols differ |
| mprinltb.o | pad | 175/175 | inn061: padding differs; inn063: padding differs; inn1A1: padding differs |

## libmltxt.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| tsimem.o | diff | 0/7 | text: relocations differ; text: size 1760, original 1756; symbols differ |
| util.o | diff | 0/6 | text: relocations differ; text: size 1268, original 1312; symbols differ |

## libmml2d.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| rsqrt.o | pad | 1/1 | text: padding differs |
| odma.o | pad | 1/1 | text: padding differs |

## libmml3d.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| m3dbuf.o | pad | 18/18 | rodata: padding differs |
| m3djpeg.o | pad | 3/3 | rodata: padding differs |
| m3dlite.o | pad | 2/2 | text: padding differs |
| load3d.o | pad | 3/3 | rodata: padding differs |

## libmovie.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| playClip.o | diff | 1/8 | text: relocations differ; text: size 1144, original 1112; symbols differ |

## libmutil.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| mpedma.o | pad | 3/3 | text: padding differs |

## libnise.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| NISEcommbus.o | pad | 1/1 | text: padding differs |
| NISElib.o | diff | 17/47 | text: relocations differ; text: size 6140, original 6172; rodata: relocations differ; symbols differ |

## libpe.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| HLI.o | diff | 0/1 | text: relocations differ; text: size 80, original 84 |
| ozBitStream.o | diff | 3/5 | text: size 480, original 484; symbols differ |

## librombios.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| biosvers.o | pad | 1/1 | text: padding differs |
| setvec.o | pad | 2/2 | text: padding differs |
| cachecfg.o | pad | 3/3 | text: padding differs |
| memloadcoff.o | pad | 2/2 | text: padding differs |

## libsprite.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| tga2.o | diff | 3/4 | text: contents differ; symbols differ; built -Os by a compiler with BIGGEST_ALIGNMENT 32 (as the May 2001 SDK's) but per-comparison double libcalls; ReadTGA allocates base and xoff the other way round |
| queue.o | diff | 1/7 | text: size 372, original 368; symbols differ |

## libstdc++.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| cstringi.o | diff | 0/0 | symbols differ; no code; the frame-info symbol's name has a time-based suffix (see libiostream) |
| peekc.o | pad | 1/1 | text: padding differs |
| builtinbuf.o | diff | 0/0 | symbols differ; every function matches; the frame-info symbol's name has a time-based suffix (see libiostream) |
| osform.o | pad | 3/3 | rodata: padding differs |
| editbuf.o | pad | 47/47 | rodata: padding differs |
| strerror.o | diff | 3/4 | text: relocations differ; text: padding differs; rodata: relocations differ; rodata: size 3636, original 3436; the error message table is 200 bytes longer than the original: the SDK release 2 headers define more errno values than the build saw |

## libsynth.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| commisr.o | pad | 2/2 | text: padding differs |

## libterm.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| termemu.o | diff | 1/11 | text: relocations differ; text: contents differ; symbols differ |
