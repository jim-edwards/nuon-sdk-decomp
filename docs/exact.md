# Identical archives

Written by nuon-libexact.py: each rebuilt library put together as the SDK's archive (member order and ar headers from it, alignment padding copied where that is all that differs), compared whole file. identical: as built; padding: identical once the padding is copied; file name: identical once the name of the file the original's llama assembled (the compiler's temporary file, named at random) is copied.

| Library | Archive | Members identical | padding | file name | differ |
|---|---|---:|---:|---:|---:|
| crt0.o | headers (size 64648, original 57218) | 0 | 0 | 0 | 1 |
| crt0p.o | headers (size 2143, original 2175) | 0 | 0 | 0 | 1 |
| crtend.o | identical | 1 | 0 | 0 | 0 |
| gcrt0.o | headers (size 65686, original 58256) | 0 | 0 | 0 | 1 |
| gcrt0p.o | headers (size 3169, original 3201) | 0 | 0 | 0 | 1 |
| libAGL.a | differs | 0 | 0 | 22 | 83 |
| libAGLEffects.a | differs | 0 | 0 | 1 | 16 |
| libNuonAGL.a | differs | 0 | 0 | 0 | 6 |
| libc.a | differs | 0 | 0 | 230 | 14 |
| libc_p.a | differs | 0 | 0 | 230 | 14 |
| libgcc.a | differs | 55 | 0 | 0 | 22 |
| libio.a | differs | 41 | 0 | 0 | 8 |
| libiostream.a | differs | 46 | 1 | 0 | 10 |
| libjpeg.a | identical | 1 | 0 | 46 | 0 |
| libm.a | identical | 0 | 0 | 162 | 0 |
| libm3dl.a | differs | 0 | 0 | 1 | 41 |
| libm_p.a | identical | 0 | 0 | 162 | 0 |
| libmgl.a | identical | 11 | 0 | 12 | 0 |
| libmltxt.a | differs | 4 | 0 | 0 | 15 |
| libmml2d.a | identical | 60 | 2 | 0 | 0 |
| libmml3d.a | differs | 3 | 0 | 7 | 1 |
| libmovie.a | differs | 0 | 0 | 0 | 1 |
| libmutil.a | identical | 6 | 0 | 9 | 0 |
| libnise.a | differs | 0 | 0 | 0 | 4 |
| libpe.a | differs | 0 | 0 | 0 | 17 |
| librombios.a | differs | 0 | 0 | 0 | 6 |
| libsprite.a | differs | 0 | 0 | 0 | 5 |
| libstdc++.a | differs | 61 | 2 | 0 | 11 |
| libsynth.a | differs | 0 | 0 | 0 | 6 |
| libterm.a | differs | 0 | 0 | 0 | 2 |

Members that differ, and where the first difference is:

## crt0.o

| Member | First difference |
|---|---|
| crt0.o | headers (size 64648, original 57218) |

## crt0p.o

| Member | First difference |
|---|---|
| crt0p.o | headers (size 2143, original 2175) |

## gcrt0.o

| Member | First difference |
|---|---|
| gcrt0.o | headers (size 65686, original 58256) |

## gcrt0p.o

| Member | First difference |
|---|---|
| gcrt0p.o | headers (size 3169, original 3201) |

## libAGL.a

| Member | First difference |
|---|---|
| HSScan_Anti.o | data relocations (size 26341, original 26343) |
| hsGSbitContext.o | text contents (size 36254, original 36266) |
| hsGScalerContextT2K.o | headers (size 43139, original 43149) |
| HSScan_EdgeList.o | text contents |
| HSScan_Hairline.o | headers (size 29716, original 29682) |
| HSScan_Path.o | headers (size 24559, original 24533) |
| HSScan_Rect.o | headers (size 11005, original 10839) |
| HSScan_Stroke.o | headers (size 34021, original 34277) |
| NuonFontlist.o | data relocations |
| RawDraw.o | headers (size 84661, original 84733) |
| hsCubic.o | headers (size 17784, original 17842) |
| hsClipLine.o | text contents |
| hsFiles.o | data relocations |
| hsFixMath.o | text contents |
| hsFixedMatrix33.o | headers (size 43577, original 44303) |
| hsGAlphaCompositXferModes.o | data relocations |
| hsGAttribute.o | headers (size 96056, original 96228) |
| hsGBitmapBlitters.o | headers (size 35326, original 35386) |
| hsGBitmapScroll.o | headers (size 25758, original 25768) |
| hsGBitmapShader.o | data relocations |
| hsGBitmapShaderWorkers.o | headers (size 50744, original 50850) |
| hsGBlitter.o | data relocations |
| hsGBounder.o | data relocations |
| hsGColorTable.o | headers (size 24997, original 25089) |
| hsGCursorHandler.o | data relocations |
| hsGDevice.o | data relocations |
| hsGEmbossShader.o | headers (size 7669, original 7861) |
| hsGFontList.o | data relocations |
| hsGFontScaler.o | data relocations (size 32170, original 32174) |
| hsGFontT2K.o | data relocations |
| hsGGlyphCache.o | data relocations (size 49358, original 49364) |
| hsGHitTestDevice.o | data relocations (size 38924, original 38928) |
| hsGIndex8Blitters.o | data relocations |
| hsGMaskBlitters16.o | headers (size 53252, original 53062) |
| hsGMaskBlittersA.o | headers (size 40226, original 40236) |
| hsGMaskFilter.o | headers (size 19068, original 19098) |
| hsGOffscreenDevice.o | data relocations |
| hsGPathEffect.o | data relocations |
| hsGPostScriptDevice.o | data relocations |
| hsGRasterBlitter.o | data relocations |
| hsGRasterDevice.o | text contents |
| hsGSVGDevice.o | headers (size 39778, original 39678) |
| hsGShader.o | data relocations |
| hsGSpriteBlitters.o | text contents |
| hsGSpriteBlittersClut8.o | headers (size 41027, original 41085) |
| hsGStdSizeable.o | data relocations (size 11650, original 11646) |
| hsGStreamDevice.o | data relocations |
| hsGStreamPlayback.o | data relocations |
| hsGTextContext.o | headers (size 28965, original 28963) |
| hsGTextOnPath.o | headers (size 13335, original 13123) |
| hsGView.o | data relocations |
| hsGXferMode.o | headers (size 22792, original 23102) |
| hsMemory.o | headers (size 39335, original 39325) |
| hsOutputStream.o | data relocations |
| hsPath.o | headers (size 87104, original 87696) |
| hsPathMath.o | headers (size 10082, original 9990) |
| hsPathMeasure.o | headers (size 29537, original 29439) |
| hsPathUtils.o | text contents |
| hsPrintf.o | data relocations |
| hsRAMStream.o | data relocations |
| hsReadOnlyStream.o | data relocations |
| hsRegion.o | headers (size 87109, original 87089) |
| hsRegistry.o | headers (size 18843, original 18831) |
| hsSfnt.o | text contents |
| hsWide.o | headers (size 13951, original 14011) |
| hsXMLWriter.o | data relocations |
| directDraw.o | headers (size 8794, original 8784) |
| hsGNuonBlitters8.o | headers (size 69052, original 69332) |
| autogrid.o | headers (size 67916, original 71939) |
| ghints.o | headers (size 18014, original 28178) |
| glyph.o | headers (size 20407, original 18872) |
| hstrat97.o | headers (size 24639, original 28219) |
| orion.o | headers (size 257, original 14959) |
| scoder.o | headers (size 257, original 5526) |
| shapet.o | headers (size 9246, original 19491) |
| t1.o | headers (size 73425, original 70281) |
| t2k.o | headers (size 44547, original 47157) |
| t2ksc.o | headers (size 28582, original 31798) |
| t2kstrm.o | headers (size 11558, original 14582) |
| truetype.o | headers (size 65931, original 65520) |
| tsimem.o | headers (size 8448, original 10223) |
| util.o | headers (size 6911, original 9497) |
| font.o | headers (size 107907, original 107925) |

## libAGLEffects.a

| Member | First difference |
|---|---|
| hsGEmbossMaskFilter.o | data relocations |
| hsGShaderMaskFilter.o | data relocations |
| hsGBloaterizer.o | data relocations |
| hsGExtrude.o | data relocations |
| hsGBlurMaskFilter.o | data relocations |
| hsGExtruderizer.o | data relocations |
| hsGTransparentShader.o | data relocations |
| hsGCrackPathEffect.o | headers (size 14376, original 14438) |
| hsGGradientShader.o | text contents |
| hsGWobblePathEffect.o | data relocations |
| hsGDashPathEffect.o | data relocations |
| hsGRadialGradientShader.o | headers (size 24159, original 24169) |
| hsGDistanceKernel.o | headers (size 9117, original 9155) |
| hsGRegisterAll.o | data relocations |
| hsGEmboss.o | headers (size 23130, original 23406) |
| hsGScatterMaskFilter.o | headers (size 15202, original 15234) |

## libNuonAGL.a

| Member | First difference |
|---|---|
| NuonRaster.o | headers (size 130470, original 130617) |
| NuonChannelManager.o | headers (size 75168, original 74736) |
| NuonPlatformChannelManager.o | headers (size 82784, original 82648) |
| NuonGamesChannelManager.o | headers (size 74317, original 74232) |
| NuonYccColorTable.o | headers (size 61313, original 73495) |
| auxvid.o | text line numbers |

## libc.a

| Member | First difference |
|---|---|
| bcopy.o | text line numbers |
| dprintf.o | text relocations |
| execve.o | text line numbers |
| _exit.o | text line numbers |
| fork.o | text line numbers |
| getpid.o | text line numbers |
| gmon.o | headers (size 7421, original 7411) |
| kill.o | text line numbers |
| memcpy.o | headers (size 1290, original 1010) |
| memmove.o | headers (size 1313, original 993) |
| profil2.o | headers (size 1081, original 1245) |
| sbrk.o | text line numbers |
| setjmp.o | text line numbers |
| wait.o | text line numbers |

## libc_p.a

| Member | First difference |
|---|---|
| bcopy.o | text line numbers |
| dprintf.o | text relocations |
| execve.o | text line numbers |
| _exit.o | text line numbers |
| fork.o | text line numbers |
| getpid.o | text line numbers |
| gmon.o | headers (size 7421, original 7411) |
| kill.o | text line numbers |
| memcpy.o | headers (size 1290, original 1010) |
| memmove.o | headers (size 1313, original 993) |
| profil2.o | headers (size 1081, original 1245) |
| sbrk.o | text line numbers |
| setjmp.o | text line numbers |
| wait.o | text line numbers |

## libgcc.a

| Member | First difference |
|---|---|
| _adddf3.o | headers (size 2621, original 3023) |
| _addsf3.o | headers (size 1224, original 1424) |
| _cmpdf2.o | headers (size 1314, original 1465) |
| _cmpsf2.o | headers (size 898, original 1006) |
| _divdf3.o | headers (size 1760, original 2293) |
| _divsf3.o | headers (size 1455, original 1759) |
| _divsi3.o | headers (size 582, original 828) |
| _extendsfdf2.o | headers (size 1013, original 1155) |
| _fixdfsi.o | headers (size 1238, original 1381) |
| _fixsfsi.o | headers (size 1149, original 1265) |
| _floatsidf.o | headers (size 1075, original 1197) |
| _floatsisf.o | headers (size 970, original 1065) |
| _muldf3.o | headers (size 1773, original 2196) |
| _mulsf3.o | headers (size 1013, original 1312) |
| _negdf2.o | headers (size 590, original 668) |
| _negsf2.o | headers (size 580, original 663) |
| _subdf3.o | headers (size 749, original 921) |
| _subsf3.o | headers (size 712, original 819) |
| _truncdfsf2.o | headers (size 944, original 1085) |
| _udivsi3.o | headers (size 810, original 1122) |
| _writebyte.o | headers (size 295, original 285) |
| _writehalf.o | headers (size 295, original 285) |

## libio.a

| Member | First difference |
|---|---|
| iovfprintf.o | headers (size 20714, original 20741) |
| iovfscanf.o | headers (size 23343, original 23370) |
| iofscanf.o | headers (size 10073, original 10100) |
| ioprintf.o | headers (size 10083, original 10110) |
| iofprintf.o | headers (size 10075, original 10102) |
| ioscanf.o | headers (size 10080, original 10107) |
| iosprintf.o | headers (size 10061, original 10088) |
| iosscanf.o | headers (size 10059, original 10086) |

## libiostream.a

| Member | First difference |
|---|---|
| iovfprintf.o | headers (size 20714, original 20741) |
| iovfscanf.o | headers (size 23343, original 23370) |
| iofscanf.o | headers (size 10073, original 10100) |
| ioprintf.o | headers (size 10083, original 10110) |
| isscan.o | headers (size 19963, original 19990) |
| osform.o | headers (size 20935, original 20962) |
| sbform.o | headers (size 14629, original 14656) |
| sbscan.o | headers (size 15610, original 15637) |
| stream.o | headers (size 29602, original 29629) |
| streambuf.o | headers (size 89467, original 89494) |

## libm3dl.a

| Member | First difference |
|---|---|
| extra.o | headers (size 884, original 919) |
| mpr.o | headers (size 18636, original 19291) |
| mprdata.o | headers (size 1628, original 1903) |
| mprbrkdr.o | headers (size 4554, original 5419) |
| mprscrbf.o | headers (size 4638, original 5362) |
| mprsncdr.o | headers (size 4520, original 4957) |
| mprxtrcl.o | headers (size 4614, original 5084) |
| mprtmode.o | headers (size 5104, original 5739) |
| mprimg.o | headers (size 11007, original 12719) |
| mprtile.o | headers (size 6494, original 6881) |
| mprsprc.o | headers (size 9023, original 10696) |
| mprsprca.o | headers (size 9071, original 10746) |
| mprsprcs.o | headers (size 9067, original 10742) |
| mprtri.o | headers (size 15862, original 18262) |
| mprtria.o | headers (size 15918, original 18320) |
| mprtris.o | headers (size 15910, original 18312) |
| mprscrcv.o | headers (size 7032, original 7483) |
| mbm.o | headers (size 3977, original 4815) |
| setup.o | headers (size 3426, original 3984) |
| removmpr.o | headers (size 3130, original 3246) |
| rendobj.o | headers (size 1852, original 1996) |
| robjdata.o | headers (size 12564, original 13526) |
| robjdamb.o | headers (size 13031, original 13812) |
| ani.o | headers (size 4840, original 4732) |
| aniasm.o | headers (size 5408, original 6101) |
| setscbuf.o | headers (size 3340, original 3486) |
| setcolor.o | headers (size 3037, original 3183) |
| settrans.o | headers (size 3040, original 3186) |
| scrconv.o | headers (size 3663, original 4067) |
| drawprim.o | headers (size 5147, original 5293) |
| drawsync.o | headers (size 3123, original 3239) |
| mpt.o | headers (size 38942, original 39538) |
| nearclip.o | headers (size 5243, original 5460) |
| light.o | headers (size 4846, original 5080) |
| curve.o | headers (size 3138, original 3286) |
| math.o | headers (size 6548, original 6700) |
| rand.o | text line numbers |
| aabb.o | headers (size 1928, original 2390) |
| scrmode.o | headers (size 22790, original 40602) |
| mprinltb.o | headers (size 172135, original 183951) |
| testcube.o | headers (size 15525, original 15587) |

## libmltxt.a

| Member | First difference |
|---|---|
| autogrid.o | headers (size 88272, original 76407) |
| ghints.o | headers (size 18418, original 28365) |
| glyph.o | headers (size 20623, original 15741) |
| hstrat97.o | headers (size 33439, original 30230) |
| orion.o | headers (size 239, original 13309) |
| scoder.o | headers (size 239, original 5405) |
| shapet.o | headers (size 9350, original 12791) |
| t1.o | headers (size 73511, original 12456) |
| t2k.o | headers (size 41032, original 39412) |
| t2ksc.o | headers (size 35895, original 24865) |
| t2kstrm.o | headers (size 11792, original 12966) |
| truetype.o | headers (size 74228, original 58335) |
| tsimem.o | headers (size 8628, original 10149) |
| util.o | headers (size 7047, original 9609) |
| font.o | headers (size 92200, original 92218) |

## libmml3d.a

| Member | First difference |
|---|---|
| m3dbuf.o | text relocations |

## libmovie.a

| Member | First difference |
|---|---|
| playClip.o | headers (size 5867, original 5809) |

## libnise.a

| Member | First difference |
|---|---|
| NISEcommbus.o | text line numbers |
| NISElib.o | headers (size 31668, original 31700) |
| NISEcore0.cof | headers (size 4893, original 5391) |
| NISEcoreX.cof | headers (size 4894, original 5392) |

## libpe.a

| Member | First difference |
|---|---|
| C_PBIT.o | headers (size 1087, original 8711) |
| DSI.o | headers (size 265, original 11632) |
| DSIToStream.o | headers (size 28563, original 81153) |
| DVDEntity.o | headers (size 2053, original 7906) |
| ESU_NV_PCK.o | headers (size 12074, original 88095) |
| HLI.o | headers (size 776, original 12696) |
| PCIToStream.o | headers (size 34912, original 105466) |
| TM.o | headers (size 8009, original 12840) |
| tmVar.o | headers (size 2094, original 7963) |
| VOBU_SRI.o | headers (size 6267, original 42826) |
| DVDDeviceBgnd.o | headers (size 2845, original 13500) |
| printfBgnd.o | headers (size 2344, original 10171) |
| sprintf.o | headers (size 6827, original 5669) |
| dvdJumpTable.o | symbol table |
| BitStreamBgnd.o | text line numbers |
| ozBitStream.o | headers (size 2574, original 4405) |
| gr_res.o | headers (size 5416, original 5536) |

## librombios.a

| Member | First difference |
|---|---|
| hooks.o | symbol table |
| version.o | headers (size 509, original 7430) |
| biosvers.o | headers (size 694, original 7598) |
| setvec.o | headers (size 1275, original 8006) |
| cachecfg.o | headers (size 1143, original 8132) |
| memloadcoff.o | headers (size 1446, original 8256) |

## libsprite.a

| Member | First difference |
|---|---|
| libsprite.o | headers (size 33244, original 33084) |
| tga2.o | headers (size 22529, original 17812) |
| queue.o | headers (size 2327, original 3227) |
| comm.o | text line numbers |
| spriteX.o | headers (size 7528, original 7990) |

## libstdc++.a

| Member | First difference |
|---|---|
| iovfprintf.o | headers (size 20714, original 20741) |
| iovfscanf.o | headers (size 23343, original 23370) |
| iofscanf.o | headers (size 10073, original 10100) |
| ioprintf.o | headers (size 10083, original 10110) |
| isscan.o | headers (size 19963, original 19990) |
| osform.o | headers (size 20935, original 20962) |
| sbform.o | headers (size 14629, original 14656) |
| sbscan.o | headers (size 15610, original 15637) |
| stream.o | headers (size 29602, original 29629) |
| streambuf.o | headers (size 89467, original 89494) |
| strerror.o | symbol table |

## libsynth.a

| Member | First difference |
|---|---|
| pcmrun2.o | headers (size 1571734, original 1572375) |
| pcmlib_synth.o | headers (size 3884, original 3997) |
| synthapi.o | headers (size 13155, original 20523) |
| audioapi1.o | headers (size 7767, original 18048) |
| commisr.o | text relocations |
| synth.cof | headers (size 22271, original 24917) |

## libterm.a

| Member | First difference |
|---|---|
| termemu.o | headers (size 13102, original 33138) |
| font.o | symbol table |

