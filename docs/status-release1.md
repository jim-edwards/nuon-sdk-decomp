# Library rebuild status: SDK release 1

Written by nuon-libmatch.py. match: identical; pad: identical but for junk in alignment padding; flag: identical but for the flag that says code also holds data (the source writes packets the llama we have encodes differently as words); diff: differs; nosrc: no source yet; error: the source didn't build.

| Library | Members | match | pad | flag | diff | nosrc | error | Functions matching |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| libAGLEffects.a | 17 | 7 | 4 | 0 | 6 | 0 | 0 | 222/249 |
| libAGL.a | 105 | 31 | 15 | 0 | 59 | 0 | 0 | 1538/1989 |
| libc_p.a | 244 | 239 | 4 | 0 | 1 | 0 | 0 | 344/347 |
| crt0.o | 4 | 1 | 3 | 0 | 0 | 0 | 0 | 460/460 |
| crtend.o | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0/0 |
| libc.a | 244 | 233 | 10 | 0 | 1 | 0 | 0 | 344/347 |
| libgcc.a | 77 | 77 | 0 | 0 | 0 | 0 | 0 | 296/296 |
| libiostream.a | 57 | 54 | 3 | 0 | 0 | 0 | 0 | 725/725 |
| libio.a | 49 | 45 | 4 | 0 | 0 | 0 | 0 | 145/145 |
| libjpeg.a | 47 | 44 | 3 | 0 | 0 | 0 | 0 | 340/340 |
| libm3dl.a | 42 | 26 | 1 | 7 | 8 | 0 | 0 | 374/405 |
| libmgl.a | 23 | 23 | 0 | 0 | 0 | 0 | 0 | 429/429 |
| libmltxt.a | 19 | 4 | 0 | 0 | 15 | 0 | 0 | 17/190 |
| libmml2d.a | 62 | 54 | 2 | 0 | 6 | 0 | 0 | 860/897 |
| libmml3d.a | 11 | 6 | 3 | 0 | 2 | 0 | 0 | 158/159 |
| libmovie.a | 1 | 0 | 0 | 0 | 1 | 0 | 0 | 1/8 |
| libm_p.a | 162 | 162 | 0 | 0 | 0 | 0 | 0 | 184/184 |
| libm.a | 162 | 162 | 0 | 0 | 0 | 0 | 0 | 184/184 |
| libmutil.a | 15 | 13 | 1 | 0 | 1 | 0 | 0 | 42/42 |
| libnise.a | 4 | 0 | 1 | 2 | 1 | 0 | 0 | 18/48 |
| libNuonAGL.a | 6 | 1 | 0 | 0 | 5 | 0 | 0 | 98/138 |
| libpe.a | 17 | 9 | 5 | 0 | 3 | 0 | 0 | 79/88 |
| librombios.a | 6 | 2 | 4 | 0 | 0 | 0 | 0 | 8/8 |
| libstdc++.a | 74 | 70 | 4 | 0 | 0 | 0 | 0 | 1139/1139 |
| libsynth.a | 6 | 3 | 1 | 0 | 2 | 0 | 0 | 76/76 |
| libterm.a | 2 | 1 | 0 | 0 | 1 | 0 | 0 | 0/11 |

Members marked match or nosrc aren't listed below.

## libAGLEffects.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| hsGEmbossMaskFilter.o | pad | 14/14 | rodata: padding differs |
| hsGShaderMaskFilter.o | pad | 13/13 | rodata: padding differs |
| hsGExtrude.o | pad | 11/11 | rodata: padding differs |
| hsGSparkleImageFilter.o | pad | 9/9 | rodata: padding differs |
| hsGCrackPathEffect.o | diff | 7/15 | text: relocations differ; text: size 1752, original 1784; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 14 of 15 functions match; Filter keeps the path length in a register where the original spills it (3 instructions short) |
| hsGGradientShader.o | diff | 25/26 | text: contents differ; 25 of 26 functions match; the linear shader's ShadeSpan blends the two stops' colors in another schedule (the same size) |
| hsGRadialGradientShader.o | diff | 16/17 | text: contents differ; 16 of 17 functions match; ShadeSpan blends the two stops' colors in another schedule and takes the mirror tile's absolute value in place (one instruction short) |
| hsGDistanceKernel.o | diff | 0/3 | text: relocations differ; text: size 1744, original 1752; data: relocations differ; data: contents differ; symbols differ; The constructor has the original's steps but one load delay slot the original fills with the next multiply; Apply converts the edge pixels' mask values to bytes in other registers (5 instructions short) |
| hsGEmboss.o | diff | 7/12 | text: relocations differ; text: size 4200, original 4232; data: relocations differ; data: size 620, original 604; exceptb: relocations differ; symbols differ; 9 of 12 functions have the original's instructions (libmatch: 7); PerformLighting spills and schedules differently (23 instructions short), AdrianBlur strength-reduces the box sums' indexes another way (one instruction longer) and Apply3x3Kernel derives the rows' pointers another way |
| hsGScatterMaskFilter.o | diff | 8/17 | text: relocations differ; text: size 1856, original 1868; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; symbols differ; 16 of 17 functions have the original's instructions (libmatch: 8); Filter compares each sample with the pixel's own coverage without the byte conversion the original does first (2 instructions short, which moves the functions after it) |

## libAGL.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| HSScan_Anti.o | pad | 15/15 | rodata: padding differs |
| hsGSbitContext.o | diff | 20/21 | text: contents differ; symbols differ; 20 of 21 functions have the original's instructions and the text is the original's size; LoadGlyphMetrics keeps the glyph and the glyph info in each other's registers. The symbols differ in their numbers: gcc numbers the exception regions' labels (LEHB/LEHE) and the two function-local static buffers (data___N, dataNumUInt32s___N) from a counter that runs 207 to 294 higher in the original, advanced by code we haven't identified |
| hsGScalerContextT2K.o | diff | 24/35 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 34 of 35 functions have the original's instructions (libmatch: 24, as the constructor's shorter code moves the functions after it); in the constructor gcc keeps the constant 0 stored to fRenderFlags (for fDoesKerning's false) and fEntry's address in registers, where the original loads the 0 and computes the address again. The exception labels are numbered from a counter that matches the original's (HSScan.h and hsGPathEffect.h at the top, hsGSBitContext.h before CreateContext) up to ConvertGlyphToPath, then runs 2 to 14 lower |
| HSScan_EdgeList.o | diff | 7/10 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; symbols differ; 9 of 10 functions have the original's instructions (FillEdgeList_NoClip, _RectClip, _RgnClip, FillEdgeList, UpdateCurveEdge, the static ComputeEdgeListBounds and the type-info functions); PrepareEdgeList's heap sort has the original's steps with its element addresses computed another way, and gcc names its static buffer gEdgePtrStorage___843 where the original has ___867 (gcc numbers it from a label counter that headers advance; polyEdge's header, HSScan_EdgeList.h here, isn't in the SDK) |
| HSScan_Hairline.o | diff | 5/11 | text: relocations differ; text: size 5752, original 5720; data: relocations differ; data: contents differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 9 of 11 functions have the original's instructions; HSScan::HairLine and HairRect have the original's steps with their variables in other callee-saved registers (HairRect one instruction longer) |
| HSScan_Path.o | diff | 5/16 | text: relocations differ; text: size 4320, original 4352; data: relocations differ; data: size 724, original 740; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; MakePolyEdge, CheckClip, RoundAndFilter, the HSScanHandler functions, Swap and the type-info functions have the original's instructions; MakeEdgeFromQuad and MakeEdgeFromCubic have the original's steps in other registers (the cubic four instructions shorter), MakeEdgeListFromPath other registers and one shared call tail kept apart, and FillPath one callee-saved register fewer, so the functions after them move |
| HSScan_Pen.o | diff | 3/3 | symbols differ |
| HSScan_Rect.o | diff | 3/6 | text: relocations differ; text: size 2040, original 1992; data: relocations differ; data: size 268, original 260; symbols differ; FrameRect doesn't match yet (the same steps, other registers and order); both FillRects do |
| HSScan_Stroke.o | diff | 2/16 | text: relocations differ; text: size 6384, original 6436; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 12 of 16 functions have the original's instructions; cap_to (the original clamps the arc cosine through other branches), frame_join (register allocation), frame_quad (the hsWide test for a sharp turn) and frame_cubic (register allocation) differ, and the text is 52 bytes shorter, which moves the functions after them |
| RawDraw.o | diff | 11/25 | text: relocations differ; text: size 15800, original 15832; data: relocations differ; data: contents differ; exceptb: relocations differ; symbols differ; 19 of 25 functions have the original's instructions (libmatch: 11); FastStrokeLine keeps the line's deltas in other registers and comes out 3 instructions short, which moves the functions after it; drawFull, drawBitmap and drawPath differ in scheduling and register allocation, and drawText and drawAsciiText each come out one instruction short. The blitter holders that skip the nil test, the glyph handler whose constructor calls SetContext before SetContext is defined (so the original has an out-of-line copy), and drawRect's rect pointer from Rectify all reproduce the original |
| hsCubic.o | diff | 6/9 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; symbols differ; 7 of 9 functions have the original's instructions; hsCubic::DivideAtMax has the original's steps but returns 0 through other shared blocks and comes out two instructions longer (which moves Subdivide), and DivideXMax has the original's steps in other registers |
| hsClipLine.o | diff | 0/1 | text: contents differ; four compares are the other way round (cmp r0,r13 / bra ge for cmp r13,r0 / bra le): written f > t, gcse folds t's first value (-1) into the first, which the original didn't |
| hsDebugging.o | diff | 3/3 | symbols differ |
| hsFixMath.o | diff | 13/14 | text: contents differ; hsFixDiv computes lo >> 31 before hi << 1 (and the result's shift after) where the original does the other way round; the other 13 functions match |
| hsFixedMatrix33.o | diff | 16/30 | text: relocations differ; text: size 7752, original 7912; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 26 of 30 functions have the original's instructions (libmatch: 16, as Map4Pt's shorter code moves the functions after it); Map4Pt compares \|x\| with \|y\| through a tree of branches where hsABS gives ours abs instructions (51 instructions shorter), and SetPolyToPoly, MapRect and MapPoints allocate other registers |
| hsGAttribute.o | diff | 52/90 | text: relocations differ; text: size 15452, original 15516; data: relocations differ; data: size 3704, original 3712; rodata: relocations differ; exceptb: relocations differ; symbols differ; 83 of 90 functions have the original's instructions (libmatch: 52); MakeStrikeDesc allocates other registers and comes out 10 instructions short, which moves the functions after it; GetTextContext, ReanimateObj, SetTextFace, SetTextSpacing, SetFontID and the stream constructor differ in register allocation and scheduling. #pragma implementation for hsGAttribute.h and hsGImageFilter.h emits their inline functions at the end, as the original has them |
| hsGBitmapBlitters.o | diff | 1/22 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 18 of 22 functions have the original's instructions (the inline constructors, destructors, type_info functions and BitmapXfer_16_Blitter); the three Dst16 Blit functions and ChooseBitmapBlitter differ in register allocation, and the perspective blitter's clamps, whose below-zero cases the original moves out of line, make it two instructions shorter, which moves the functions after it |
| hsGBitmapScroll.o | diff | 5/12 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; symbols differ; 10 of 12 functions have the original's instructions; the rectangle copies TL_2_BR and BR_2_TL keep the row pointers and the row size in each other's registers (BR_2_TL one instruction shorter) |
| hsGBitmapShaderWorkers.o | diff | 4/38 | text: relocations differ; text: size 8248, original 8320; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 31 of 38 functions have the original's instructions (libmatch: 4, as the ShadeSpans' sizes move everything after them); the seven ShadeSpans differ in register allocation, in the clamps (the original moves the below-zero case out of line, as in hsGBitmapBlitters) and in the scheduling of the bilinear sums. hsGBitmapCoreShader.h gains the class's data members |
| hsGBlitter.o | pad | 37/37 | rodata: padding differs |
| hsGColorTable.o | diff | 25/30 | text: relocations differ; text: size 3668, original 3700; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; symbols differ; 28 of 30 functions match; SetDefaultColorTable and Set332ColorTable fill the table with the original's steps in other registers; gExpand3To8's generated name is ___320 where the original has ___323 (the other two statics match) |
| hsGCursorHandler.o | pad | 19/19 | rodata: padding differs |
| hsGEmbossShader.o | diff | 1/4 | text: relocations differ; text: size 1072, original 1104; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; symbols differ; ShadeSpan doesn't match yet (the original keeps each color in registers and reads the mask as signed bytes); the constructor and destructor do |
| hsGFMFonts.o | diff | 0/0 | symbols differ |
| hsGFont.o | pad | 16/16 | rodata: padding differs |
| hsGFontList.o | pad | 32/32 | rodata: padding differs |
| hsGFontScaler.o | pad | 24/24 | rodata: padding differs |
| hsGFontT2K.o | diff | 38/38 | symbols differ; all code and data match; the function-local static is named _gNameTable___291 where the original has ___300 (gcc numbers it from a counter that the unshipped hsGFont_Internal.h and other headers advance) |
| hsGGlyphCache.o | diff | 52/52 | exceptb: relocations differ; all 53 functions and the data match; the exception regions' labels (LEHB/LEHE, named in exceptb's relocations) are numbered 41 lower than the original's: gcc numbers them from a counter that the inline functions of the headers a file includes advance, and the original included headers we haven't identified |
| hsGHitTestDevice.o | diff | 38/39 | text: contents differ; rodata: padding differs; 38 of 39 functions match; HitTestXferMode::ResolveAlpha (inline in its private class) tests the second loop at the top where ours tests it at the bottom |
| hsGIndex8Blitters.o | pad | 26/26 | rodata: padding differs |
| hsGMask.o | pad | 2/2 | text: padding differs |
| hsGMaskBlitters16.o | diff | 18/29 | text: relocations differ; text: size 9936, original 9776; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 22 of 29 functions have the original's instructions (libmatch: 18); D16_Opaque_Blitter::BlitMask, D16_Blend_Blitter's Blit, BlitTile, DoBWMask, BlitLCDMask and BlitMask, and BlitShader16 differ in register allocation and scheduling |
| hsGMaskBlitters24.o | diff | 3/3 | symbols differ |
| hsGMaskBlitters32.o | diff | 3/3 | symbols differ |
| hsGMaskBlittersA.o | diff | 21/25 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 21 of 25 functions match; DA_SrcOver_Opaque_Blitter::BlitMask schedules the stores of its unrolled bit tests differently (4 instructions shorter), DA_SrcOver_Blitter::DoBWMask allocates other registers (one instruction longer, which moves BlitMask after it) and DA_Shader_Blitter's constructor keeps the device and the mask type in each other's registers |
| hsGMaskFilter.o | diff | 6/17 | text: relocations differ; text: size 2516, original 2488; data: relocations differ; data: size 704, original 712; rodata: relocations differ; exceptb: relocations differ; symbols differ; FilterPath has the original's steps but keeps more values in registers (it saves v6) and tests the clip into a flag; it comes out 14 bytes shorter, which moves the functions after it; the other 16 functions have the original's instructions |
| hsGPostScriptDevice.o | pad | 29/29 | rodata: padding differs |
| hsGRasterDevice.o | diff | 49/50 | text: contents differ; rodata: padding differs; 49 of 50 functions match; hsGRasterLayer's constructor schedules the loads of the bounds and the stores of the origin and of the new image differently (same length). The header's inline getters come out global at the end only with #pragma implementation |
| hsGSVGDevice.o | diff | 12/26 | text: relocations differ; text: size 6400, original 6368; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 25 of 26 functions have the original's instructions; in PrintfPath gcse gives the moveto case the points' address the loop's Next call computes, which the original recomputes, 7 instructions longer, which moves the functions after it |
| hsGShader.o | pad | 19/19 | rodata: padding differs |
| hsGSpriteBlitters.o | diff | 35/46 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 35 of 46 functions match (cmp: 39); SPAN_SpriteBlit_Blend_Alpha_D16 and SPAN_SpriteBlit_Alpha_D16 load the device pixel sign-extended where ours zero-extends (and allocate other registers), SpriteBlit_Blend_D16's Blit and BlitTile allocate other registers, the SolidBlend and AlphaBlend shaders combine their byte inserts differently, and BlitSprite schedules two stores the other way round |
| hsGSpriteBlitters24.o | diff | 3/3 | symbols differ |
| hsGSpriteBlittersClut8.o | diff | 25/38 | text: relocations differ; text: size 6744, original 6712; data: relocations differ; data: contents differ; rodata: relocations differ; symbols differ; 25 of 38 functions match (cmp: 32 of 38 have the original's instructions); the two Xfer blitters' Blit test for a transparent index through a branch reorg fills from its target, where the original copies the flags and jumps over the -1, 5 instructions shorter, and the four Blend blits differ in register allocation and decode a color in another order. The text is 32 bytes longer, which moves the labels and vtables after them |
| hsGStdSizeable.o | pad | 13/13 | rodata: padding differs |
| hsGStreamDevice.o | pad | 34/34 | rodata: padding differs |
| hsGTextContext.o | diff | 14/20 | text: relocations differ; text: contents differ; data: relocations differ; data: size 916, original 924; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 17 of 20 functions have the original's instructions; the constructor keeps the underline's offset and thickness in other registers, ApplyExtraSpace allocates its registers differently (one more callee-saved register in the original), and GetPositions computes the glyphs' end in another order around the GetMetrics call (all the original's size) |
| hsGTextOnPath.o | diff | 1/5 | text: relocations differ; text: size 1984, original 2008; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; exceptb: size 176, original 164; symbols differ; Draw has the original's instructions; DoTextOnPath has the original's steps, but ours keeps the addresses of the text-path iterator and the point array in registers across its loop (the original recomputes them at each use) and comes out 13 instructions longer, which moves Draw |
| hsGXferMode.o | diff | 11/26 | text: relocations differ; text: size 3320, original 3400; data: relocations differ; data: contents differ; rodata: relocations differ; symbols differ; 22 of 26 functions match; hsGOpaqueMode::ResolveColors8 has the original's steps in other registers, and hsGAlphaMode's ResolveColors555, ResolveColors8 and ResolveAlpha differ more (the original reads the alpha bytes sign-extended, as if through a private helper with signed types) |
| hsMatrix33.o | diff | 3/3 | symbols differ |
| hsMemory.o | diff | 37/45 | text: relocations differ; text: contents differ; data: relocations differ; data: padding differs; symbols differ; 40 of 45 functions match; hsChunkAllocator::Allocate and the iterator's ResetToTail, Next, NextCount and Prev have the original's steps in other registers or order (the original reads a block's stop before the element size) |
| hsOffscreen.o | diff | 0/0 | symbols differ |
| hsOutputStream.o | pad | 23/23 | rodata: padding differs |
| hsPath.o | diff | 29/55 | text: relocations differ; text: size 16188, original 16380; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 45 of 55 functions have the original's instructions (libmatch: 29); UnionExactQuadBounds comes out 34 instructions short, which moves the functions after it; SubdivideCurveTo (3 longer), the two Subdivides, IsRect, the two Transforms and hsPathIterator's Next, NextContour and CloseContour differ in register allocation and block order |
| hsPathMath.o | diff | 1/5 | text: relocations differ; text: size 1952, original 1920; data: relocations differ; data: contents differ; symbols differ; not byte for byte yet: QuadSegment has the original's instructions but other registers; CubicSegment differs more |
| hsPathMeasure.o | diff | 12/24 | text: relocations differ; text: contents differ; data: relocations differ; data: size 1068, original 1060; exceptb: relocations differ; symbols differ; 19 of 23 functions have the original's instructions; CountSegments, AssureCache, FillPairs and hsPathSegment::GetPosTan differ in register allocation (and so in a delay slot and in how GetPosTan's tangent tails are shared) |
| hsPathUtils.o | diff | 13/15 | text: contents differ; 13 of 15 functions have the original's instructions; AddArc puts two spilled values in each other's stack slots, and AddQuadratic copies two points loading x before y where the original loads y first (both the original's size) |
| hsPrintf.o | pad | 33/33 | rodata: padding differs |
| hsRandom.o | diff | 0/0 | symbols differ |
| hsReadOnlyStream.o | pad | 16/16 | rodata: padding differs |
| hsRectangle.o | diff | 0/0 | symbols differ |
| hsRegion.o | diff | 27/55 | text: relocations differ; text: size 14452, original 14484; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 52 of 55 functions have the original's instructions (libmatch: 27); setPath keeps the path iterator's address in a register the original recomputes (2 instructions longer, which moves the functions after it), contains(const hsIntRect&) shares its return true the other way round, and Operator::operator() lays out its band loop differently (3 instructions longer). The span merge is an inline helper whose sentinel test returns, the empty-band sentinel's address is taken before the rectangle runs are declared, and Recterator::next calls the iterator's next in both a for loop's init and step, as the original's single call through a register needs |
| hsRegistry.o | diff | 10/21 | text: relocations differ; text: size 2544, original 2532; data: relocations differ; data: contents differ; exceptb: relocations differ; symbols differ; ReanimateIndex has the original's steps in other registers (14 bytes longer), which moves the functions after it; FindElem fills a delay slot the other way round; the rest match |
| hsSfnt.o | diff | 15/16 | text: contents differ; 15 of 16 functions match; ApplyCmap_Src16_Format2 (same size) keeps the character and its high byte in other registers: the original tests the high byte for zero, and ours, written that way, drops a copy of the character, so ours tests the character against 256 |
| hsWide.o | diff | 0/8 | text: relocations differ; text: size 2472, original 2492; data: relocations differ; data: contents differ; symbols differ; Div(const hsWide*) has the original's instructions; the other seven functions have the original's steps with registers allocated or instructions scheduled differently (Sqrt by one instruction's placement) |
| directDraw.o | diff | 1/6 | text: relocations differ; text: contents differ; data: relocations differ; data: contents differ; symbols differ; 5 of 6 functions have the original's instructions; movBsysBloc has the original's steps but allocates its registers differently and comes out one instruction longer, which moves the functions after it (so libmatch counts only movLlocBsys) |
| hsGNuonBlitters8.o | diff | 16/32 | text: relocations differ; text: size 13268, original 13364; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 25 of 32 functions have the original's instructions (libmatch: 16); NUON8_Blend_Blitter::DoBWMask spills other values (8 instructions short, which moves the functions after it), its Blit and BlitTile load each pixel zero-extended where the original sign-extends and masks it (4 instructions each), and the opaque and blend BlitMasks, AntiBlendSpan8 and BlitShader8 allocate other registers |
| autogrid.o | diff | 26/58 | text: relocations differ; text: size 20212, original 20244; symbols differ; 52 of 58 functions have the original's instructions at moved addresses; ag_FindPointPairs (two masks kept in registers in the original), ag_LINK (a conversion's registers), ag_ADJUSTSPACING (a delay slot), ag_FindLinks (the original keeps its swap temporary on the stack), ag_ProcessOutline (two parameters' registers) and ag_SetUpCvt (registers, and a copy of the rounded x height) differ; the text is 32 bytes shorter |
| glyph.o | diff | 5/8 | text: relocations differ; text: size 4568, original 4604; symbols differ; 5 of 8 functions have the original's instructions; ReadDeltaXYValue keeps x and y in each other's registers, New_EmptyGlyph computes the y array's address once where the original computes it twice, and New_GlyphClassT2K spills a field's address where the original spills the point count (14 instructions shorter) |
| hstrat97.o | diff | 0/4 | text: relocations differ; text: size 7228, original 7204; symbols differ; the original's steps throughout (the text 24 bytes longer): ag_DoGlyphProgram97 differs in register allocation and spills, isComplexChar in the scheduling of its polynomial, and downHeap's first loop is tested at the top and the bottom where ours jumps to one test at the bottom, which moves HeapSort (the same code) |
| shapet.o | diff | 2/3 | text: relocations differ; text: size 2012, original 2044; ComputeIntersection and tsi_SHAPET_BOLD_METRICS have the original's instructions; tsi_SHAPET_BOLD_GLYPH has the original's steps (offset each edge, meet the neighbours, collapse turned edges, average runs of one x, rewinding the index) but allocates registers and stack slots differently and comes out 8 instructions shorter |
| t1.o | diff | 29/30 | text: relocations differ; text: contents differ; 29 of 30 functions have the original's instructions; PSNameToCodeFromEncodingVector computes the address of t->decryptedData in its loop where the original computes it once before the loop (the same size, so the text is the original's size) |
| t2k.o | diff | 13/16 | text: relocations differ; text: contents differ; rodata: padding differs; 13 of 16 functions have the original's instructions; T2KDoGriddingSetUp, T2K_NewTransformation and T2K_RenderGlyphInternal have the original's steps with some values in other callee-saved registers (and so a few delay slots filled differently); the text is the original's size |
| t2ksc.o | diff | 6/11 | text: relocations differ; text: size 8084, original 8052; symbols differ; 6 of 11 functions have the original's instructions; MakeEdgeList and Make3rdDegreeBezierEdgeList have the original's steps with their variables in other callee-saved registers, MakeBits the original's steps with some temporaries in other registers (and so a few instructions scheduled differently), and tsi_NewScanConv and tsi_DeleteScanConv are the original's code at moved addresses (the object's text is 32 bytes longer) |

## libc_p.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| gmon.o | pad | 3/4 | rodata: padding differs |
| locale.o | pad | 4/4 | rodata: padding differs |
| profil2.o | diff | 0/2 | text: relocations differ; text: size 144, original 148; symbols differ; not byte for byte: an older compiler none of ours matches (it saves rz through r10 even in leaf functions, allocates from r0 up and leaves its delay slots empty) |
| puts.o | pad | 2/2 | rodata: padding differs |
| tmpnam.o | pad | 5/5 | rodata: padding differs |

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
| gmon.o | pad | 3/4 | rodata: padding differs |
| isprint.o | pad | 2/2 | text: padding differs |
| locale.o | pad | 4/4 | rodata: padding differs |
| profil2.o | diff | 0/2 | text: relocations differ; text: size 144, original 148; symbols differ; not byte for byte: an older compiler none of ours matches (it saves rz through r10 even in leaf functions, allocates from r0 up and leaves its delay slots empty) |
| puts.o | pad | 2/2 | rodata: padding differs |
| strchr.o | pad | 1/1 | text: padding differs |
| tmpnam.o | pad | 5/5 | rodata: padding differs |

## libiostream.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| iofscanf.o | pad | 1/1 | text: padding differs |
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
| ani.o | diff | 0/3 | text: relocations differ; text: size 1028, original 1000; symbols differ; written from the object; built without optimization by a 2000 compiler we don't have (calls through registers, saves rz in leaf functions) |
| nearclip.o | flag | 6/6 | text: marked as holding data (words in the code) |
| curve.o | diff | 0/3 | text: relocations differ; text: size 864, original 872; symbols differ; written from the object; built by a 2000 compiler we don't have (calls through registers, saves rz in leaf functions) |
| math.o | flag | 13/13 | text: marked as holding data (words in the code) |
| aabb.o | diff | 0/2 | text: relocations differ; text: size 468, original 520; symbols differ; AABB.C is C: the makefile names it aabb.c, which Windows finds |
| scrmode.o | diff | 0/15 | text: relocations differ; text: size 6856, original 12348; symbols differ |
| mprinltb.o | pad | 175/175 | inn061: padding differs; inn063: padding differs; inn1A1: padding differs |
| testcube.o | diff | 0/1 | text: relocations differ; text: size 3780, original 3732; written from the object; built without optimization by a 2000 compiler we don't have (calls through registers, saves rz in leaf functions) |

## libmltxt.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| autogrid.o | diff | 0/58 | text: relocations differ; text: size 20372, original 22400; symbols differ |
| ghints.o | diff | 0/5 | text: relocations differ; text: size 3996, original 5092; symbols differ |
| glyph.o | diff | 0/4 | text: relocations differ; text: size 4584, original 3556; symbols differ |
| hstrat97.o | diff | 0/4 | text: relocations differ; text: size 7304, original 9220; rodata: padding differs; symbols differ |
| shapet.o | diff | 0/0 | text: relocations differ; text: flags 200020, original 40000; text: size 2024, original 0; symbols differ |
| t1.o | diff | 0/0 | sections ['text', 'rodata'], original ['text']; text: relocations differ; text: flags 200020, original 40000; text: size 12480, original 0; symbols differ |
| t2k.o | diff | 0/12 | text: relocations differ; text: size 9172, original 8152; rodata: size 108, original 56; symbols differ |
| t2ksc.o | diff | 0/8 | text: relocations differ; text: size 8184, original 6420; rodata: size 144, original 44; symbols differ |
| t2kstrm.o | diff | 0/14 | text: relocations differ; text: size 2388, original 1888; symbols differ |
| truetype.o | diff | 0/43 | text: relocations differ; text: size 16060, original 14928; symbols differ |
| tsimem.o | diff | 0/7 | text: relocations differ; text: size 1760, original 1756; symbols differ |
| util.o | diff | 0/6 | text: relocations differ; text: size 1268, original 1312; symbols differ |
| m2txt.o | diff | 13/22 | text: contents differ |
| font.o | diff | 0/0 | data: size 91824, original 112828; symbols differ |
| ufnt.o | diff | 2/5 | text: contents differ |

## libmml2d.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| rsqrt.o | pad | 1/1 | text: padding differs |
| odma.o | pad | 1/1 | text: padding differs |
| m2d.o | diff | 7/16 | text: contents differ |
| mlpixmap.o | diff | 2/8 | text: contents differ |
| m2ddraw.o | diff | 1/13 | text: contents differ |
| mlseq.o | diff | 2/6 | text: contents differ; rodata: padding differs |
| execprim.o | diff | 2/3 | text: contents differ |
| quickbox.o | diff | 0/5 | text: contents differ |

## libmml3d.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| m3dbuf.o | pad | 18/18 | rodata: padding differs |
| m3djpeg.o | diff | 2/3 | text: contents differ; rodata: padding differs |
| m3dlite.o | pad | 2/2 | text: padding differs |
| load3d.o | pad | 3/3 | rodata: padding differs |
| version.o | diff | 0/0 | rodata: contents differ |

## libmovie.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| playClip.o | diff | 1/8 | text: relocations differ; text: size 1140, original 1112; symbols differ; not byte for byte: its llama kept addm/subm forms and its register allocation differs; closest -Os -mreopt (no flags or compiler of ours matches) |

## libmutil.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| mpedma.o | pad | 3/3 | text: padding differs |
| version.o | diff | 0/0 | rodata: contents differ |

## libnise.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| NISEcommbus.o | pad | 1/1 | text: padding differs |
| NISElib.o | diff | 17/47 | text: relocations differ; text: size 6140, original 6172; rodata: relocations differ; symbols differ; not byte for byte: NISECommRecvISRCore: the original shares one final store between two paths (cross-jumping), which shifts the cache padding after it; the other functions have the same instructions |
| NISEcore0.cof | flag | 0/0 | nised: marked as holding data (words in the code) |
| NISEcoreX.cof | flag | 0/0 | nisedx: marked as holding data (words in the code) |

## libNuonAGL.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| NuonRaster.o | diff | 33/49 | text: relocations differ; text: size 14876, original 14908; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; exceptb: relocations differ; symbols differ; 48 of 49 functions have the original's instructions (libmatch: 33, as the shorter Erase(UInt8) moves the functions after it); the original's Erase(UInt8) starts with three jumps around its body that g++ emits for some construct not reproduced here (the return and cleanup stubs of a scope), 12 bytes |
| NuonChannelManager.o | diff | 17/19 | text: contents differ; data: relocations differ; data: contents differ; rodata: relocations differ; rodata: padding differs; symbols differ; All but ConfigChannel match; it lays out its returns of 0 and -1 in another order |
| NuonPlatformChannelManager.o | diff | 22/23 | text: contents differ; rodata: padding differs; All but the 7-argument InitPixmaps match; it keeps the pixmap memory in another register |
| NuonGamesChannelManager.o | diff | 10/11 | text: relocations differ; text: contents differ; All but ConfigChannel match; it lays out its returns of 0 and -1 in another order |
| NuonYccColorTable.o | diff | 13/33 | text: relocations differ; text: size 10776, original 10848; data: relocations differ; data: contents differ; rodata: relocations differ; exceptb: relocations differ; symbols differ; 24 of 33 functions have the original's instructions (libmatch: 13): the constructor and destructor, SetCount, SetAlphaVals, both ColorToIndex, SetDefaultColorTable, the stub conversions and the header's inline methods; both SetColors, GetAglColorTable, MakeCaptureColorTable, SetDefaultColorTable1, PrintState, MapYccToRgb and MapRgbToYcc differ in scheduling and register allocation |

## libpe.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| DSIToStream.o | pad | 19/19 | rodata: padding differs |
| ESU_NV_PCK.o | diff | 8/14 | text: relocations differ; text: size 2652, original 2628; symbols differ; not byte for byte: Evaluate (the original tests the top-field phase after reading the VOBU's end time), Next and StartPTM (register allocation and scheduling) |
| HLI.o | pad | 1/1 | text: padding differs |
| PCIToStream.o | pad | 18/18 | rodata: padding differs |
| TM.o | diff | 3/4 | text: size 1736, original 1740; not byte for byte: operator= (the original copies the four bytes from fixed bases, ours through moving pointers) |
| tmVar.o | diff | 0/2 | text: relocations differ; text: size 360, original 356; rodata: padding differs; not byte for byte: print computes all of printf's arguments before it pushes them, and both functions clear the frame rate's bit with a rotated immediate (and #-2,<>#1) |
| printfBgnd.o | pad | 2/2 | rodata: padding differs |
| sprintf.o | pad | 3/3 | rodata: padding differs |

## librombios.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| biosvers.o | pad | 1/1 | text: padding differs |
| setvec.o | pad | 2/2 | text: padding differs |
| cachecfg.o | pad | 3/3 | text: padding differs |
| memloadcoff.o | pad | 2/2 | text: padding differs |

## libstdc++.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| peekc.o | pad | 1/1 | text: padding differs |
| osform.o | pad | 3/3 | rodata: padding differs |
| editbuf.o | pad | 47/47 | rodata: padding differs |
| strerror.o | pad | 4/4 | text: padding differs |

## libsynth.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| audioapi1.o | diff | 12/12 | rodata: contents differ |
| commisr.o | pad | 2/2 | text: padding differs |
| synth.cof | diff | 0/0 | MIDICode: relocations differ; MIDICode: flags 100040, original 100020; MIDICode: contents differ; NoteMod: flags 100040, original 100060; not byte for byte: the program was linked, and MIDICode refers to symbols its linker defines (_MIDIData_start, _MIDIData_size), so it and NoteMod are written as words; llama marks them as data, and the relocations take another form |

## libterm.a

| Member | Status | Functions | Notes |
|---|---|---:|---|
| termemu.o | diff | 0/11 | text: relocations differ; text: size 2592, original 1824; bss: size 52, original 48; symbols differ; not byte for byte: every function is written, but the original keeps the address of Font in a register where our compilers fold it into each add (add.x #_Font), and the allocation and scheduling around it differ; no build of ours, with any flags, does it |
