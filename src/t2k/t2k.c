/* t2k: T2K's interface: a scaler for one font at one transformation,
   which renders glyphs (hinted by the autogridder and scan converted, or
   as outlines), measures text and lays out a line. Errors longjmp back to
   the setjmp in each entry point. (Written from libAGL's t2k.o, which was
   built with -g: the names are its debugging information's, and its
   asserts are on the original's lines.) */

#include <assert.h>
#include "t2k.h"

#define ONE16Dot16	0x10000

#define T2K_MAGIC1	0x5a1234a5
#define T2K_MAGIC2	0xa5fedc5a
#define T2K_STATE_ALIVE	0xaa005501

/* T2K_RenderGlyph's cmd */
#define T2K_GRID_FIT		0x01
#define T2K_SCAN_CONVERT	0x02
#define T2K_RETURN_OUTLINES	0x04
#define T2K_CODE_IS_GINDEX	0x08
#define T2K_USE_FRAC_PEN	0x10
#define T2K_SKIP_SCAN_BM	0x20

/* Errors */
#define T2K_ERR_MEM_IS_NULL		10000
#define T2K_ERR_TRANS_IS_NULL		10001
#define T2K_ERR_RES_IS_NOT_POS		10002
#define T2K_ERR_BAD_GRAY_CMD		10003
#define T2K_ERR_BAD_FRAC_PEN		10004
#define T2K_ERR_GOT_NULL_GLYPH		10005
#define T2K_ERR_TOO_MANY_POINTS		10006
#define T2K_ERR_BAD_T2K_STAMP		10007
#define T2K_ERR_USE_PAST_DEATH		10019

/* A composite glyph's component flags, as in TrueType */
#define ARG_1_AND_2_ARE_WORDS		0x0001
#define ARGS_ARE_XY_VALUES		0x0002
#define WE_HAVE_A_SCALE			0x0008
#define MORE_COMPONENTS			0x0020
#define WE_HAVE_AN_X_AND_Y_SCALE	0x0040
#define WE_HAVE_A_TWO_BY_TWO		0x0080
#define USE_MY_METRICS			0x0200

#define tag_T2KG	0x54324b47	/* 'T2KG', T2K's global hints */

T2K *NewT2K( tsiMemObject *mem, sfntClass *font, int *errCode )
{
	register T2K *t;
	int i;

#line 35
	assert( errCode != NULL );
	if ( mem == NULL ) {
		*errCode = T2K_ERR_MEM_IS_NULL;
	} else if ( (*errCode = setjmp( mem->env )) == 0 ) {
		/* try */
		t = (T2K *)tsi_AllocMem( mem, sizeof( T2K ) );
		t->mem = mem;
		t->stamp1 = T2K_MAGIC1;
		t->font = font;
		t->stamp2 = T2K_MAGIC2;
		t->glyph = NULL;
		t->hintHandle = NULL;
		t->baseAddr = NULL;
		t->ag_xPixelsPerEm = t->ag_yPixelsPerEm = -1;
		for ( i = 0; i < T2K_CACHE_SIZE; i++ )
			t->tag[i] = 0xffffffff;
		t->font->preferedPlatformID = 0xffff;
		t->font->preferedPlatformSpecificID = 0xffff;
		return t;
	} else {
		/* catch */
		tsi_EmergencyShutDown( mem );
	}
	return NULL;
}

/* Sets up the autogridder for the font, with its global hints (from the
   font, or computed once), and for the scale */
static void T2KDoGriddingSetUp( T2K *t )
{
	int err, maxPointCount, fontCat;
	InputStream *in;
	ag_GlobalDataType globalHints;

	if ( t->hintHandle == NULL ) {
		maxPointCount = GetMaxPoints( t->font );
		err = ag_HintInit( t->mem, maxPointCount, GetUPEM( t->font ), &t->hintHandle );
		if ( err ) tsi_Error( t->mem, err );
		fontCat = GetNumGlyphs_sfntClass( t->font ) <= 999 ? 1 : 2;
		if ( t->font->globalHintsCache == NULL ) {
			in = NULL;
			if ( t->font->T1 == NULL ) {
				if ( t->font->StyleFunc == NULL )
					in = GetStreamForTable( t->font, tag_T2KG );
			}
			if ( in != NULL ) {
				ReadGHints( &globalHints, in );
				Delete_InputStream( in, NULL );
			} else {
				ComputeGlobalHints( t->font, t->hintHandle, &globalHints, fontCat == 2 );
			}
			t->font->globalHintsCache = tsi_AllocMem( t->mem, sizeof( ag_GlobalDataType ) );
			*(ag_GlobalDataType *)t->font->globalHintsCache = globalHints;
		}
		err = ag_SetHintInfo( t->hintHandle, t->font->globalHintsCache, fontCat );
		if ( err ) tsi_Error( t->mem, err );
	}
	if ( t->ag_xPixelsPerEm != t->xPixelsPerEm || t->ag_yPixelsPerEm != t->yPixelsPerEm ) {
		err = ag_SetScale( t->hintHandle, t->xPixelsPerEm, t->yPixelsPerEm, &t->xWeightIsOne );
		t->ag_xPixelsPerEm = t->xPixelsPerEm;
		t->ag_yPixelsPerEm = t->yPixelsPerEm;
		if ( err ) tsi_Error( t->mem, err );
	}
}

static void T2K_NewTransformationInternal( T2K *t, int doSetUpNow, long xPixelsPerEm, long yPixelsPerEm, T2K_TRANS_MATRIX *trans )
{
	t->t00 = trans->t00;
	t->t01 = trans->t01;
	t->t10 = trans->t10;
	t->t11 = trans->t11;
	t->is_Identity = t->t00 == ONE16Dot16 && t->t01 == 0 && t->t10 == 0 && t->t11 == ONE16Dot16;
	t->xPixelsPerEm = xPixelsPerEm;
	t->yPixelsPerEm = yPixelsPerEm;
	if ( doSetUpNow )
		T2KDoGriddingSetUp( t );
}

/* A horizontal distance in font units, scaled and transformed */
void T2K_TransformXFunits( T2K *t, short xValueInFUnits, long *x, long *y )
{
	long x16Dot16, y16Dot16, tmpX;

	y16Dot16 = 0;
	x16Dot16 = util_FixMul( (long)xValueInFUnits << 16, t->xMul );
	if ( !t->is_Identity ) {
		tmpX = x16Dot16;
		x16Dot16 = util_FixMul( t->t00, tmpX );
		y16Dot16 = util_FixMul( t->t10, tmpX );
	}
	*x = x16Dot16;
	*y = y16Dot16;
}

/* A vertical one */
void T2K_TransformYFunits( T2K *t, short yValueInFUnits, long *x, long *y )
{
	long x16Dot16, y16Dot16;

	x16Dot16 = 0;
	y16Dot16 = util_FixMul( (long)yValueInFUnits << 16, t->yMul );
	if ( !t->is_Identity ) {
		x16Dot16 = util_FixMul( t->t01, y16Dot16 );
		y16Dot16 = util_FixMul( t->t11, y16Dot16 );
	}
	*x = x16Dot16;
	*y = y16Dot16;
}

/* Sets the transformation (in points) and the resolution (dots per inch),
   and the font's line metrics there */
void T2K_NewTransformation( T2K *t, int doSetUpNow, long xRes, long yRes, T2K_TRANS_MATRIX *trans, int *errCode )
{
	long xPointSize, yPointSize;
	long xPixelsPerEm, yPixelsPerEm;
	short Ascender, Descender, LineGap;
	unsigned short maxAW;
	long tmpX, tmpY;

#line 212
	assert( errCode != NULL );
	if ( (*errCode = setjmp( t->mem->env )) == 0 ) {
		/* try */
		if ( trans == NULL ) tsi_Error( t->mem, T2K_ERR_TRANS_IS_NULL );
		if ( xRes <= 0 || yRes <= 0 ) tsi_Error( t->mem, T2K_ERR_RES_IS_NOT_POS );
		tmpX = GetUPEM( t->font );

		xPointSize = util_EuclidianDistance( trans->t00, trans->t10 );
		yPointSize = util_EuclidianDistance( trans->t01, trans->t11 );

		xPixelsPerEm = (xRes << 16) / 72;
		yPixelsPerEm = (yRes << 16) / 72;

		xPixelsPerEm = util_FixMul( xPointSize, xPixelsPerEm );
		yPixelsPerEm = util_FixMul( yPointSize, yPixelsPerEm );
		t->xPixelsPerEm16Dot16 = xPixelsPerEm;
		t->yPixelsPerEm16Dot16 = yPixelsPerEm;
		tmpX <<= 16;
		t->xMul = util_FixDiv( t->xPixelsPerEm16Dot16, tmpX );
		t->yMul = util_FixDiv( t->yPixelsPerEm16Dot16, tmpX );

		xPixelsPerEm = (xPixelsPerEm + 0x8000) >> 16;
		yPixelsPerEm = (yPixelsPerEm + 0x8000) >> 16;

		/* The matrix without the point size */
		if ( xPixelsPerEm > 0 && yPixelsPerEm > 0 ) {
			trans->t00 = util_FixDiv( trans->t00, xPointSize );
			trans->t10 = util_FixDiv( trans->t10, xPointSize );
			trans->t11 = util_FixDiv( trans->t11, yPointSize );
			trans->t01 = util_FixDiv( trans->t01, yPointSize );
		} else {
			trans->t00 = 0;
			trans->t10 = 0;
			trans->t11 = 0;
			trans->t01 = 0;
		}
		T2K_NewTransformationInternal( t, doSetUpNow, xPixelsPerEm, yPixelsPerEm, trans );
#line 261
		assert( t != NULL && t->font != NULL );
		GetLineSpacing( t->font, &Ascender, &Descender, &LineGap, &maxAW, &t->caretDx, &t->caretDy );
		if ( !t->is_Identity ) {
			tmpX = t->caretDx;
			tmpY = t->caretDy;
			t->caretDx = util_FixMul( t->t00, tmpX ) + util_FixMul( t->t01, tmpY );
			t->caretDy = util_FixMul( t->t10, tmpX ) + util_FixMul( t->t11, tmpY );
		}
		T2K_TransformYFunits( t, Ascender, &t->xAscender, &t->yAscender );
		T2K_TransformYFunits( t, Descender, &t->xDescender, &t->yDescender );
		T2K_TransformYFunits( t, LineGap, &t->xLineGap, &t->yLineGap );
		T2K_TransformXFunits( t, maxAW, &t->xMaxLinearAdvanceWidth, &t->yMaxLinearAdvanceWidth );
		t->numGlyphs = GetNumGlyphs_sfntClass( t->font );
	} else {
		/* catch */
		tsi_EmergencyShutDown( t->mem );
	}
}

/* A distance in font units, in 26.6 pixels at ppem */
static long scaleValue( T2K *t, long value, long ppem )
{
	short UPEM = GetUPEM( t->font );

	value = (value << 6) * ppem;
	value += UPEM >> 1;
	return value / UPEM;
}

/* Frees the last glyph, and at level 1 its bitmap, at 2 the autogridder */
static void T2K_PurgeMemoryInternal( T2K *t, int level )
{
	int err;

	Delete_GlyphClass( t->glyph );
	t->glyph = NULL;
	if ( level > 0 ) {
		tsi_DeAllocMem( t->mem, t->baseAddr );
		t->baseAddr = NULL;
		if ( level > 1 ) {
			err = ag_HintEnd( t->hintHandle );
			t->hintHandle = NULL;
			t->ag_xPixelsPerEm = t->ag_yPixelsPerEm = -1;
			if ( err ) tsi_Error( t->mem, err );
		}
	}
}

void T2K_PurgeMemory( T2K *t, int level, int *errCode )
{
#line 317
	assert( errCode != NULL );
	if ( (*errCode = setjmp( t->mem->env )) == 0 ) {
		/* try */
		T2K_PurgeMemoryInternal( t, level );
	} else {
		/* catch */
		tsi_EmergencyShutDown( t->mem );
	}
}

/* Renders a glyph: a composite one from its components (each rendered by
   index under its own transformation), a simple one hinted by the
   autogridder or just scaled, then transformed and scan converted. The
   outline (in 26.6 pixels, with the two phantom points after it) and the
   bitmap stay in t. */
static void T2K_RenderGlyphInternal( T2K *t, long code, char xFracPenDelta, char yFracPenDelta, unsigned char greyScaleLevel, unsigned char cmd )
{
	long *xPtr, *yPtr;
	int err, pointCount;
	long i, n;
	tsiScanConv *sc;
	GlyphClass *glyph;
	int isFigure = 0;
	unsigned short aw;
	short UPEM;

	if ( greyScaleLevel > 5 ) tsi_Error( t->mem, T2K_ERR_BAD_GRAY_CMD );
	if ( xFracPenDelta < 0 || xFracPenDelta > 63 || yFracPenDelta < 0 || yFracPenDelta > 63 ) tsi_Error( t->mem, T2K_ERR_BAD_FRAC_PEN );

	UPEM = GetUPEM( t->font );
	T2K_PurgeMemoryInternal( t, 1 );

	if ( cmd & T2K_CODE_IS_GINDEX ) {
		glyph = GetGlyphByIndex( t->font, code, 0, &aw );
		isFigure = IsFigure( t->font, (unsigned short)code );
	} else {
		glyph = GetGlyphByCharCode( t->font, code, 0, &aw );
		if ( code >= '0' && code <= '9' ) isFigure = 1;
	}
	if ( glyph == NULL ) tsi_Error( t->mem, T2K_ERR_GOT_NULL_GLYPH );
	t->glyph = glyph;
	if ( glyph->contourCount < 0 ) {
		GlyphClass *base = NULL;
		unsigned char comp_cmd;
		unsigned short flags, oredFlags;
		T2K_TRANS_MATRIX save, newbie;
		long save_XPPEM, save_YPPEM;
		int newT;
		short *componentData;

		oredFlags = 0;
		componentData = glyph->componentData;
		glyph->componentData = NULL;
		/* The transformation the components return to */
		save.t00 = t->t00;
		save.t01 = t->t01;
		save.t10 = t->t10;
		save.t11 = t->t11;
		save_XPPEM = t->xPixelsPerEm;
		save_YPPEM = t->yPixelsPerEm;
		comp_cmd = cmd & (T2K_GRID_FIT | T2K_USE_FRAC_PEN);
		comp_cmd |= T2K_RETURN_OUTLINES | T2K_CODE_IS_GINDEX;
		i = 0;
		do {
			int gIndex;
			long arg1, arg2;

			flags = componentData[i++];
			oredFlags |= flags;
			gIndex = componentData[i++];
			if ( flags & ARG_1_AND_2_ARE_WORDS ) {
				arg1 = componentData[i++];
				arg2 = componentData[i++];
			} else {
				arg1 = componentData[i++];
				arg2 = arg1 & 0xff;
				arg1 >>= 8;
			}
			newT = 0;
			if ( flags & ARGS_ARE_XY_VALUES ) {
				arg1 = scaleValue( t, arg1, t->xPixelsPerEm );
				arg2 = scaleValue( t, arg2, t->yPixelsPerEm );
			}
			if ( flags & WE_HAVE_A_SCALE ) {
				newbie.t00 = (long)componentData[i] << 2;
				newbie.t01 = 0;
				newbie.t10 = 0;
				newbie.t11 = (long)componentData[i++] << 2;
				newT = 1;
			} else if ( flags & WE_HAVE_AN_X_AND_Y_SCALE ) {
				newbie.t00 = (long)componentData[i++] << 2;
				newbie.t01 = 0;
				newbie.t10 = 0;
				newbie.t11 = (long)componentData[i++] << 2;
				newT = 1;
			} else if ( flags & WE_HAVE_A_TWO_BY_TWO ) {
				newbie.t00 = (long)componentData[i++] << 2;
				newbie.t01 = (long)componentData[i++] << 2;
				newbie.t10 = (long)componentData[i++] << 2;
				newbie.t11 = (long)componentData[i++] << 2;
				newT = 1;
			}
			if ( newT ) {
				T2K_NewTransformationInternal( t, 0, t->xPixelsPerEm, t->yPixelsPerEm, &newbie );
			}
			T2K_RenderGlyphInternal( t, gIndex, xFracPenDelta, yFracPenDelta, 0, comp_cmd );
			if ( newT ) {
				T2K_NewTransformationInternal( t, 0, save_XPPEM, save_YPPEM, &save );
			}
			Add_GlyphClass( &base, t->glyph, flags, arg1, arg2 );
			if ( base != t->glyph ) {
				Delete_GlyphClass( t->glyph );
			}
			t->glyph = NULL;
		} while ( flags & MORE_COMPONENTS );
		t->glyph = glyph = base;
		tsi_DeAllocMem( t->mem, componentData );
		xPtr = glyph->x;
		yPtr = glyph->y;
		pointCount = glyph->pointCount;
		n = pointCount + 2;
		if ( !(oredFlags & USE_MY_METRICS) ) {
			/* The phantom points from the composite's own advance width */
			glyph->oox[glyph->pointCount] = 0;
			glyph->oox[glyph->pointCount + 1] = glyph->oox[t->glyph->pointCount] + aw;
			glyph->x[glyph->pointCount + 1] = scaleValue( t, glyph->oox[glyph->pointCount + 1], t->xPixelsPerEm );
			if ( cmd & T2K_GRID_FIT ) {
				glyph->x[glyph->pointCount + 1] += 32;
				glyph->x[glyph->pointCount + 1] &= ~63;
			}
			glyph->x[glyph->pointCount] = 0;
		}
	} else {
		pointCount = glyph->pointCount;
		n = pointCount + 2;
		xPtr = (long *)tsi_AllocMem( t->mem, n * 2 * sizeof( long ) );
		yPtr = xPtr + n;
		glyph->x = xPtr;
		glyph->y = yPtr;
		if ( (cmd & T2K_GRID_FIT) && !(cmd & T2K_USE_FRAC_PEN) && pointCount > 0 ) {
			ag_ElementType elem;

			T2KDoGriddingSetUp( t );
			elem.contourCount = glyph->contourCount;
			if ( pointCount > 32000 ) tsi_Error( t->mem, T2K_ERR_TOO_MANY_POINTS );
			elem.pointCount = pointCount;
			elem.sp = glyph->sp;
			elem.ep = glyph->ep;
			elem.oox = glyph->oox;
			elem.ooy = glyph->ooy;
			elem.onCurve = glyph->onCurve;
			elem.x = xPtr;
			elem.y = yPtr;
			err = ag_AutoGridOutline( t->hintHandle, &elem, isFigure, 2, greyScaleLevel > 0 );
			if ( err ) tsi_Error( t->mem, err );
		} else {
			long xMultiplier = t->xPixelsPerEm << 6;
			long yMultiplier = t->yPixelsPerEm << 6;
			long tmpX, tmpY;

			for ( i = 0; i < n; i++ ) {
				tmpX = glyph->oox[i];
				tmpY = glyph->ooy[i];
				tmpX *= xMultiplier;
				tmpY *= yMultiplier;
				tmpX += UPEM >> 1;
				tmpY += UPEM >> 1;
				tmpX /= UPEM;
				tmpY /= UPEM;
				xPtr[i] = tmpX + xFracPenDelta;
				yPtr[i] = tmpY - yFracPenDelta;
			}
			/* Not for the phantom points */
			i--; xPtr[i] -= xFracPenDelta;
			yPtr[i] += yFracPenDelta;
			i--; xPtr[i] -= xFracPenDelta;
			yPtr[i] += yFracPenDelta;
		}
		if ( !(cmd & T2K_USE_FRAC_PEN) ) {
			/* Whole pixels for the left side bearing and advance width */
			long A, W;

			A = xPtr[pointCount];
			W = xPtr[pointCount + 1] - A;
			A = (A + 32) & ~63;
			W = (W + 32) & ~63;
			xPtr[pointCount] = A;
			xPtr[pointCount + 1] = A + W;
		}
	}

	t->xLinearAdvanceWidth16Dot16 = (long)aw << 16;
	t->yLinearAdvanceWidth16Dot16 = 0;
	if ( t->font->T1 != NULL && t->font->T1->m01 != 0 ) {
		/* A Type 1 font's slant */
		long m01 = t->font->T1->m01;

		for ( i = 0; i < n; i++ ) {
			xPtr[i] += util_FixMul( m01, yPtr[i] );
		}
	}
	t->xLinearAdvanceWidth16Dot16 = util_FixMul( t->xLinearAdvanceWidth16Dot16, t->xMul );

	/* The phantom points in 16.16 while they're transformed */
	xPtr[pointCount] <<= 10;
	yPtr[pointCount] <<= 10;
	xPtr[pointCount + 1] <<= 10;
	yPtr[pointCount + 1] <<= 10;

	if ( !t->is_Identity ) {
		long t00, t01, t10, t11;
		long tmpX, tmpY;

		t00 = t->t00;
		t01 = t->t01;
		t10 = t->t10;
		t11 = t->t11;

		if ( t01 == 0 && t10 == 0 ) {
			for ( i = 0; i < n; i++ ) {
				tmpY = yPtr[i];
				xPtr[i] = util_FixMul( t00, xPtr[i] );
				yPtr[i] = util_FixMul( t11, tmpY );
			}
		} else {
			for ( i = 0; i < n; i++ ) {
				tmpX = xPtr[i]; tmpY = yPtr[i];
				xPtr[i] = util_FixMul( t00, tmpX ) + util_FixMul( t01, tmpY );
				yPtr[i] = util_FixMul( t10, tmpX ) + util_FixMul( t11, tmpY );
			}
		}
		tmpX = t->xLinearAdvanceWidth16Dot16;
		t->xLinearAdvanceWidth16Dot16 = util_FixMul( t00, tmpX );
		t->yLinearAdvanceWidth16Dot16 = util_FixMul( t10, tmpX );
	}
	t->xAdvanceWidth16Dot16 = xPtr[pointCount + 1] - xPtr[pointCount];
	t->yAdvanceWidth16Dot16 = yPtr[pointCount + 1] - yPtr[pointCount];

	xPtr[pointCount] >>= 10;
	yPtr[pointCount] >>= 10;
	xPtr[pointCount + 1] >>= 10;
	yPtr[pointCount + 1] >>= 10;

	t->baseAddr = NULL; t->rowBytes = 0;
	t->height = t->width = 0;
	t->fLeft26Dot6 = t->fTop26Dot6 = 0;
	if ( (cmd & T2K_SCAN_CONVERT) && glyph->pointCount > 0 ) {
		sc = tsi_NewScanConv( t->mem, glyph->contourCount, glyph->sp, glyph->ep, xPtr, yPtr,
			(char *)glyph->onCurve, greyScaleLevel, (char)glyph->curveType );
		MakeBits( sc, greyScaleLevel, t->xWeightIsOne && (cmd & T2K_GRID_FIT) && t->ag_xPixelsPerEm <= 24, cmd & T2K_SKIP_SCAN_BM );
		t->width = sc->right - sc->left;
		t->height = sc->bottom - sc->top;
		t->fTop26Dot6 = sc->fTop26Dot6;
		t->fLeft26Dot6 = sc->fLeft26Dot6;
		t->rowBytes = sc->rowBytes;
		t->baseAddr = sc->baseAddr; sc->baseAddr = NULL;
		if ( (i = xPtr[pointCount]) != 0 ) {
			t->fLeft26Dot6 -= i;
		}
		if ( (i = yPtr[pointCount]) != 0 ) {
			t->fTop26Dot6 -= i;
		}
		t->fLeft26Dot6 &= ~63;
		t->fTop26Dot6 &= ~63;
		tsi_DeleteScanConv( sc );
	}
	if ( !(cmd & T2K_RETURN_OUTLINES) ) {
		T2K_PurgeMemoryInternal( t, 0 );
	}
}

void T2K_RenderGlyph( T2K *t, long code, char xFracPenDelta, char yFracPenDelta, unsigned char greyScaleLevel, unsigned char cmd, int *errCode )
{
#line 642
	assert( errCode != NULL );
	if ( (*errCode = setjmp( t->mem->env )) == 0 ) {
		/* try */
		if ( t->mem->state != T2K_STATE_ALIVE ) tsi_Error( t->mem, T2K_ERR_USE_PAST_DEATH );
		T2K_RenderGlyphInternal( t, code, xFracPenDelta, yFracPenDelta, greyScaleLevel, cmd );
	} else {
		/* catch */
		tsi_EmergencyShutDown( t->mem );
	}
}

void DeleteT2K( T2K *t, int *errCode )
{
#line 659
	assert( errCode != NULL );
	if ( (*errCode = setjmp( t->mem->env )) == 0 ) {
		/* try */
		if ( t->stamp1 != T2K_MAGIC1 || t->stamp2 != T2K_MAGIC2 ) tsi_Error( t->mem, T2K_ERR_BAD_T2K_STAMP );
		T2K_PurgeMemoryInternal( t, 2 );
		tsi_DeAllocMem( t->mem, t->font->globalHintsCache );
		tsi_DeAllocMem( t->mem, t );
	} else {
		/* catch */
		tsi_EmergencyShutDown( t->mem );
	}
}

unsigned short T2K_GetGlyphIndex( T2K *t, unsigned short charCode )
{
	return GetSfntClassGlyphIndex( t->font, charCode );
}

/* The width of a string in 16.16 pixels, with each pair's kerning (in
   font units) in xKernValuesInFUnits; pairs are cached in t */
unsigned long T2K_MeasureTextInX( T2K *t, unsigned short *text, short *xKernValuesInFUnits, unsigned long numChars )
{
	unsigned long i, totalWidth, thisWidth;
	unsigned short glyphIndex, prevGlyphIndex;
	unsigned short charCode, prevCharCode;
	unsigned short *awArr;
	unsigned long cachePos, cacheTag;
	short xKern, yKern;

#line 696
	assert( t != NULL );
	assert( t->font != NULL );
	assert( t->font->hmtx != NULL );
	totalWidth = 0;
	awArr = t->font->hmtx->aw;

	prevCharCode = ' ';
	prevGlyphIndex = 0xffff;
	for ( i = 0; i < numChars; i++ ) {
		charCode = text[i];

		/* The cache */
		cachePos = (unsigned long)prevCharCode << 4;
		cachePos = (cachePos ^ charCode) % T2K_CACHE_SIZE;

		cacheTag = (unsigned long)prevCharCode << 16;
		cacheTag |= charCode;
		if ( t->tag[cachePos] == cacheTag ) {
			thisWidth = t->kernAndAdvanceWidth[cachePos];
			xKern = t->kern[cachePos];
			glyphIndex = 0xffff;
		} else {
			glyphIndex = GetSfntClassGlyphIndex( t->font, charCode );
			thisWidth = awArr[glyphIndex];

			if ( prevGlyphIndex == 0xffff ) {
				prevGlyphIndex = GetSfntClassGlyphIndex( t->font, prevCharCode );
			}
			GetSfntClassKernValue( t->font, prevGlyphIndex, glyphIndex, &xKern, &yKern );
			thisWidth += xKern;

			t->tag[cachePos] = cacheTag;
			t->kernAndAdvanceWidth[cachePos] = thisWidth;
			t->kern[cachePos] = xKern;
		}
		xKernValuesInFUnits[i] = xKern;
		totalWidth += thisWidth;
		prevGlyphIndex = glyphIndex;
		prevCharCode = charCode;
	}
	return util_FixMul( totalWidth, t->xMul );
}

/* The width of a line of cArr (ended by a charCode of 0) in whole pixels,
   with each character's advance width, kerned, in out */
void T2K_GetIdealLineWidth( T2K *t, T2KCharInfo *cArr, long *lineWidth, T2KLayout *out )
{
	int i;
	T2KCharInfo *cd;
	long totalIntWidthX, totalIntWidthY;
	long totSumX, totSumY;
	unsigned short prevIndex;
	short xKern, yKern;
	long delta;

	totalIntWidthY = 0;
	prevIndex = 0;
	totalIntWidthX = totalIntWidthY;
	totSumX = totSumY = 0;
	for ( i = 0; (cd = &cArr[i])->charCode != 0; i++ ) {
		totSumX += cd->LinearAdvanceWidth16Dot16[0];
		totSumY += cd->LinearAdvanceWidth16Dot16[1];

		out[i].BestAdvanceWidth16Dot16[0] = cd->AdvanceWidth16Dot16[0];
		out[i].BestAdvanceWidth16Dot16[1] = cd->AdvanceWidth16Dot16[1];

		if ( i != 0 ) {
			GetSfntClassKernValue( t->font, prevIndex, cd->glyphIndex, &xKern, &yKern );
			if ( xKern != 0 ) {
				delta = util_FixMul( (long)xKern << 16, t->xMul );
				totSumX += delta;
				delta &= 0xffff0000;
				out[i].BestAdvanceWidth16Dot16[0] += delta;
			}
			if ( yKern != 0 ) {
				delta = util_FixMul( (long)yKern << 16, t->yMul );
				totSumY += delta;
				delta &= 0xffff0000;
				out[i].BestAdvanceWidth16Dot16[1] += delta;
			}
		}
		totalIntWidthX += totSumX >> 16; totSumX &= 0xffff;
		totalIntWidthY += totSumY >> 16; totSumY &= 0xffff;
		prevIndex = cd->glyphIndex;
	}
	lineWidth[0] = totalIntWidthX;
	lineWidth[1] = totalIntWidthY;
}

/* Adjusts the advance widths in out so the line is LineWidthGoal wide in
   its main direction: the spaces first, within limits, then all the
   characters, then the error spread evenly; the other direction scales
   along */
void T2K_LayoutString( T2KCharInfo *cArr, long *LineWidthGoal, T2KLayout *out )
{
	int i, j, MY_INDEX;
	T2KCharInfo *cd;
	long totalIntWidth, fracSum, spaceAdvance = 0;
	long error, goal, delta, deltaI;
	long spaceCount, strLen;
	long tmp, minSpace, maxSpace;
	int mul, absError, inc;
	long scaleFactor;

	if ( LineWidthGoal[0] >= LineWidthGoal[1] ) {
		goal = LineWidthGoal[0];
		MY_INDEX = 0;
	} else {
		goal = LineWidthGoal[1];
		MY_INDEX = 1;
	}
	cd = cArr;
	totalIntWidth = fracSum = 0;
	for ( i = spaceCount = strLen = 0; cd->charCode != 0; strLen++, cd = &cArr[++i] ) {
		fracSum += out[i].BestAdvanceWidth16Dot16[MY_INDEX];
		totalIntWidth += fracSum >> 16;
		fracSum &= 0xffff;
		if ( cd->charCode == ' ' ) {
			spaceCount++;
			spaceAdvance = cd->LinearAdvanceWidth16Dot16[MY_INDEX];
		}
	}
	error = totalIntWidth - goal;
	if ( strLen != 0 ) {
		if ( error > 0 ) {
			deltaI = -1;
			delta = -ONE16Dot16;
		} else {
			deltaI = 1;
			delta = ONE16Dot16;
		}
		if ( spaceCount > 0 ) {
			tmp = spaceAdvance;
			minSpace = tmp / 2 + 1;
			maxSpace = tmp * 4;
			while ( error != 0 && tmp >= minSpace && tmp <= maxSpace ) {
				for ( i = 0; i < strLen; i++ ) {
					cd = &cArr[i];
					if ( cd->charCode == ' ' ) {
						tmp = out[i].BestAdvanceWidth16Dot16[MY_INDEX] + delta;
						if ( tmp < minSpace || tmp > maxSpace ) break;
						out[i].BestAdvanceWidth16Dot16[MY_INDEX] = tmp;
						error += deltaI;
						if ( error == 0 ) break;
					}
				}
			}
		}
		if ( error >= strLen || error <= -strLen ) {
			mul = error / strLen;
			if ( mul < 0 ) mul = -mul;
			for ( i = 0; i < strLen; i++ ) {
				cd = &cArr[i];
				out[i].BestAdvanceWidth16Dot16[MY_INDEX] += delta * mul;
				error += deltaI * mul;
			}
		}
		if ( error != 0 ) {
			absError = error < 0 ? -error : error;
			inc = strLen / (absError + 1);
			for ( i = inc >> 1; error != 0; i = i % strLen ) {
				cd = &cArr[i];
				if ( out[i].BestAdvanceWidth16Dot16[MY_INDEX] > 0 ) {
					out[i].BestAdvanceWidth16Dot16[MY_INDEX] += delta;
					error += deltaI;
					i += inc;
				} else {
					i++;
				}
			}
		}
		/* The other direction, scaled along */
		for ( j = 0; j < 2; j++ ) {
			if ( j == MY_INDEX ) continue;
			for ( i = 0; i < strLen; i++ ) {
				if ( cd->AdvanceWidth16Dot16[j] > 0 ) {
					scaleFactor = util_FixDiv( out[i].BestAdvanceWidth16Dot16[MY_INDEX], cd->AdvanceWidth16Dot16[MY_INDEX] );
				} else {
					scaleFactor = 0;
				}
				out[i].BestAdvanceWidth16Dot16[j] = util_FixMul( out[i].BestAdvanceWidth16Dot16[j], scaleFactor );
			}
		}
	}
}
