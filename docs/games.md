# SDK library code in programs

Written by nuon-sigscan.py. Code is the size of the programs' code sections (of everything loaded, for a program packed by coffpack); library code is the part matching an SDK library function. Library builds: sdk2, linux-sdk, extra.

| Program | Code | Library code | Functions found | Symbols |
|---|---:|---:|---:|---:|
| ballistic.run | 3477 KB (packed: whole image) | 2.4% | 289 | stripped |
| freefall-3050-a.d..run | 779 KB | 0.6% | 100 | stripped |
| iron-soldier-3.run | 59 KB (packed: whole image) | 12.7% | 78 | stripped |
| jjangguneun-monmallyeo-3---doraon-jjanggu.run | 283 KB | 26.7% | 237 | stripped |
| merlin-racing.run | 486 KB | 20.2% | 365 | stripped |
| space-invaders-xl.run | 463 KB | 19.5% | 344 | 1962 |
| tempest-3000.run | 254 KB | 1.4% | 78 | stripped |
| the-next-tetris---toshiba-sampler.run | 816 KB | 9.2% | 204 | stripped |

## ballistic.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libgcc.a | 5/9 | - | - |
| libm3dl.a | 18/21 | - | - |
| libmutil.a | 2/2 | - | - |

## freefall-3050-a.d..run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libc.a | 2/2 | - | - |
| libc_p.a | 2/2 | - | - |
| libgcc.a | 14/18 | - | - |
| libmgl.a | 0/2 | 0/2 | - |
| libmml2d.a | 2/13 | - | - |
| libmutil.a | 3/4 | - | - |

## iron-soldier-3.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libc.a | 17/24 | - | - |
| libc_p.a | 1/1 | - | - |
| libgcc.a | 9/11 | - | - |
| libm.a | 1/1 | - | - |

## jjangguneun-monmallyeo-3---doraon-jjanggu.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libc.a | 1/1 | - | - |
| libc_p.a | 1/1 | - | - |
| libgcc.a | 6/10 | - | - |
| libm3dl.a | 20/21 | - | - |

## merlin-racing.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libc.a | 1/1 | - | - |
| libc_p.a | 1/1 | - | - |
| libgcc.a | 6/10 | - | - |
| libm3dl.a | 35/38 | - | - |
| libmutil.a | 3/3 | - | - |

## space-invaders-xl.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libAGL.a | 0/1 | - | - |
| libImpulse.a | - | - | 0/1 |
| libc.a | 32/38 | - | - |
| libc_p.a | 5/5 | - | - |
| libgcc.a | 9/15 | - | - |
| libm.a | 1/1 | - | - |
| libm3dl.a | 24/24 | - | - |
| libmutil.a | 1/1 | - | - |
| libnise.a | 0/1 | - | - |

Library functions named in the symbol table, by the builds whose code is at the symbol:

| Library | Builds matching | Differs |
|---|---|---|
| libc.a | sdk2 87 | 19: `___mdiff`, `__b2d`, `__dtoa_r`, `__fwalk`, `__localeconv_r`, `__lshift`, `__mprec_log10`, `__mult`, `__pow5mult`, `__ratio`, `__srand_r`, `__ulp` and 7 more |
| libgcc.a | sdk2 35 | 79: `__$_10bad_typeid`, `__$_13bad_exception`, `__$_8bad_cast`, `__$_9bad_alloc`, `__$_9exception`, `___10bad_typeid`, `___13bad_exception`, `___14__si_type_infoPCcRC16__user_type_info`, `___16__user_type_infoPCc`, `___17__class_type_infoPCcPCQ217__class_type_info9base_infoUl`, `___8bad_cast`, `___9exception` and 67 more |
| libm3dl.a | sdk2 29 | - |
| libmutil.a | sdk2 4 | 1: `_VidSetup` |
| libnise.a | sdk2 12 | 35: `_AUDIOGetStreamingAudioInfo`, `_AUDIOInitStreamingAudio`, `_AUDIOSetStreamingAudioLooping`, `_AUDIOSetupExternalStreamFeeder`, `_AUDIOSetupStreamingAudio`, `_AUDIOStartStreamingAudio`, `_AUDIOStopStreamingAudio`, `_AUDIOStreamingAudioStatus`, `_ClearSemaphore`, `_FooLinkIt`, `_GetFreeVoice`, `_MyMediaRead` and 23 more |
| librombios.a | - | 1: `__IntSetVector` |

## tempest-3000.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libc.a | 2/2 | - | - |
| libc_p.a | 2/2 | - | - |
| libgcc.a | 5/9 | - | - |
| libmml2d.a | 2/13 | - | - |

## the-next-tetris---toshiba-sampler.run

Members used, and for each build the members whose functions all match:

| Library | sdk2 | linux-sdk | extra |
|---|---:|---:|---:|
| libc.a | 2/3 | - | - |
| libc_p.a | 2/3 | - | - |
| libgcc.a | 14/18 | - | - |
| libmltxt.a | 10/10 | - | - |
| libmml2d.a | 0/7 | - | - |
| libmutil.a | 0/1 | - | - |
| libpe.a | 1/1 | - | - |
