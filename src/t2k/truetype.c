/* truetype: T2K's sfnt reader: the TrueType tables (cmap, kern, head,
   hhea, hmtx, maxp, loca and the glyphs, plain or composite), and the
   sfntClass that holds a font, TrueType, T2K or Type 1. (Written from
   libAGL's truetype.o, which was built with -g: the names are its
   debugging information's, and its asserts are on the original's
   lines.) */

#include <assert.h>
#include <setjmp.h>
#include "t2k.h"

typedef long int32;

#define ONE16Dot16	0x10000

#define tag_FontHeader		0x68656164	/* 'head' */
#define tag_HoriHeader		0x68686561	/* 'hhea' */
#define tag_MaxProfile		0x6d617870	/* 'maxp' */
#define tag_HorizontalMetrics	0x686d7478	/* 'hmtx' */
#define tag_IndexToLoc		0x6c6f6361	/* 'loca' */
#define tag_GlyphData		0x676c7966	/* 'glyf' */
#define tag_CharToIndexMap	0x636d6170	/* 'cmap' */
#define tag_Kerning		0x6b65726e	/* 'kern' */
#define tag_FontVariation	0x66766172	/* 'fvar' */
#define tag_TTCollectionID	0x74746366	/* 'ttcf' */

#define FONT_TYPE_1		1
#define FONT_TYPE_TT_OR_T2K	2

#define NUM_FIGURES	10

#define MAX_STYLE_PARAMS	4

/* A composite glyph's component flags */
#define ARG_1_AND_2_ARE_WORDS		0x0001
#define ARGS_ARE_XY_VALUES		0x0002
#define ROUND_XY_TO_GRID		0x0004
#define WE_HAVE_A_SCALE			0x0008
#define MORE_COMPONENTS			0x0020
#define WE_HAVE_AN_X_AND_Y_SCALE	0x0040
#define WE_HAVE_A_TWO_BY_TWO		0x0080
#define WE_HAVE_INSTRUCTIONS		0x0100
#define USE_MY_METRICS			0x0200

/* A simple glyph's point flags */
#define ONCURVE			0x01
#define XSHORT			0x02
#define YSHORT			0x04
#define REPEAT_FLAGS		0x08
#define SHORT_X_IS_POS		0x10
#define NEXT_X_IS_ZERO		0x10
#define SHORT_Y_IS_POS		0x20
#define NEXT_Y_IS_ZERO		0x20

#define false	0
#define true	1

#define T2K_ERR_BAD_CMAP_FORMAT	10021

/* t2kstrm.c */
extern long ReadInt32(InputStream *t);
extern short ReadInt16(InputStream *t);
extern void Read(InputStream *t, unsigned char *dataOut, long numBytes);
extern unsigned long SizeInStream(InputStream *stream);
extern unsigned char *GetEntireStreamIntoMemory(InputStream *stream);
extern InputStream *New_InputStream2(tsiMemObject *mem, InputStream *in, unsigned long offset, unsigned long length, int *errCode);
extern void Rewind_InputStream(InputStream *t);
extern void Seek_InputStream(InputStream *t, unsigned long offset);

/* An unsigned byte, without the check of the stream's end */
#define ReadUnsignedByteMacro(t) ((t)->privateBase != NULL ? (t)->privateBase[(t)->pos++] : \
	((t)->ReadToRamFunc((t)->nonRamID, &(t)->tmp_ch, (t)->pos++, 1), (t)->tmp_ch))

/* tsimem.c */
extern void *tsi_ReAllocMem(tsiMemObject *t, void *p, size_t size);

/* glyph.c */
extern GlyphClass *New_EmptyGlyph(tsiMemObject *mem, short lsb, unsigned short aw);
extern GlyphClass *New_GlyphClassT2K(tsiMemObject *mem, InputStream *in, char readHints, short lsb, unsigned short aw, void *model);

/* t1.c */
extern T1Class *tsi_NewT1Class(tsiMemObject *mem, unsigned char *data, long dataLen);
extern void tsi_DeleteT1Class(T1Class *t);
extern unsigned short tsi_T1GetGlyphIndex(T1Class *t, unsigned short charCode);
extern GlyphClass *tsi_T1GetGlyphByIndex(T1Class *t, unsigned short index, unsigned short *aw);
extern GlyphClass *tsi_T1GetGlyphByCharCode(T1Class *t, unsigned short charCode, unsigned short *aw);

/* util.c */
extern F16Dot16 util_FixSin(F16Dot16 angle);

hmtxClass *New_hmtxEmptyClass(tsiMemObject *mem, long numGlyphs, long numberOfHMetrics);
void Delete_hmtxClass(hmtxClass *t);

static int IsFigure_cmapClass( cmapClass *t, unsigned short gIndex )
{
	int i;

#line 80
	assert( t != NULL );
	for ( i = 0; i < NUM_FIGURES; i++ ) {
		if ( t->figIndex[i] == gIndex ) {
			return true;
		}
	}
	return false;
}

static unsigned short Compute_cmapClass_Index0( cmapClass *t, unsigned short charCode )
{
	unsigned short index;
	unsigned char *charP;

	index = 0;
	if ( charCode < 256 ) {
		charP = &t->cmapData[t->platform[t->preferedEncodingTable]->offset];
		charP += 6; /* skip format, length and version */

		index = charP[charCode];
	}
	return index;
}

static unsigned short Compute_cmapClass_Index4( cmapClass *t, unsigned short charCode )
{
	unsigned short segCountX2, offset, idDelta, index, uTmp;
	unsigned char *charP;

	charP = &t->cmapData[t->platform[t->preferedEncodingTable]->offset];
	charP += 6; /* skip format, length and version */

	segCountX2 = *charP++; segCountX2 <<= 8; segCountX2 |= *charP;
	charP += 7; /* to the end codes */

	do {
		uTmp = *charP++; uTmp <<= 8; uTmp |= *charP++;
	} while ( charCode > uTmp );

	charP += segCountX2;
	uTmp = charP[0]; uTmp <<= 8; uTmp |= charP[1];
	index = 0;
	if ( charCode >= uTmp ) {
		offset = charCode - uTmp;
		charP += segCountX2;
		idDelta = charP[0]; idDelta <<= 8; idDelta |= charP[1];
		charP += segCountX2;
		uTmp = charP[0]; uTmp <<= 8; uTmp |= charP[1];
		if ( uTmp == 0 ) {
			index = charCode + idDelta;
		} else {
			charP += uTmp + offset + offset;
			uTmp = charP[0]; uTmp <<= 8; uTmp |= charP[1];
			index = uTmp + idDelta;
		}
	}
	return index;
}

static unsigned short Compute_cmapClass_Index6( cmapClass *t, unsigned short charCode )
{
	unsigned short index;
	unsigned char *charP;

	charP = &t->cmapData[t->platform[t->preferedEncodingTable]->offset];
	charP += 6; /* skip format, length and version */

	index = *charP++;
	index <<= 8;
	index |= *charP++;
	charCode -= index; /* the first code */
	{
		unsigned short entryCount;

		entryCount = *charP++;
		entryCount <<= 8;
		entryCount |= *charP++;
		index = 0;
		if ( charCode < entryCount ) {
		charP += charCode + charCode;
		index = *charP++;
		index <<= 8;
		index |= *charP;
		}
	}
	return index;
}

static unsigned short Compute_cmapClass_GlyphIndex( cmapClass *t, unsigned short charCode )
{
	unsigned short gIndex = 0;

	if ( t->preferedFormat == 0 ) {
		gIndex = Compute_cmapClass_Index0( t, charCode );
	} else if ( t->preferedFormat == 6 ) {
		gIndex = Compute_cmapClass_Index6( t, charCode );
	} else if ( t->preferedFormat == 4 ) {
		gIndex = Compute_cmapClass_Index4( t, charCode );
	}
	return gIndex;
}

static cmapClass *New_cmapClass( tsiMemObject *mem, unsigned short preferedPlatformID, unsigned short preferedPlatformSpecificID, InputStream *in )
{
	long i, pass;
	unsigned short format;
	unsigned char *charP;
	cmapClass *t;

	t = (cmapClass *)tsi_AllocMem( mem, sizeof( cmapClass ) );
	t->mem = mem;

	t->version = ReadInt16( in );
	t->numEncodingTables = ReadInt16( in );

	t->platform = (sfnt_platformEntry **)tsi_AllocMem( mem, t->numEncodingTables * sizeof( sfnt_platformEntry * ) );

	for ( i = 0; i < t->numEncodingTables; i++ ) {
		t->platform[i] = (sfnt_platformEntry *)tsi_AllocMem( mem, sizeof( sfnt_platformEntry ) );
		t->platform[i]->platformID = ReadInt16( in );
		t->platform[i]->specificID = ReadInt16( in );
		t->platform[i]->offset = ReadInt32( in );
	}

	Rewind_InputStream( in );
	t->length = SizeInStream( in );
	t->cmapData = (unsigned char *)tsi_AllocMem( mem, t->length );
	Read( in, t->cmapData, t->length );

	/* Microsoft's Unicode table first, whatever the caller prefers */
	preferedPlatformID = 3;
	preferedPlatformSpecificID = 1;

	t->preferedEncodingTable = 0;
	for ( pass = 0; pass <= 3; pass++ ) {
		for ( i = 0; i < t->numEncodingTables; i++ ) {
			charP = &t->cmapData[t->platform[i]->offset];
			format = *charP++;
			format <<= 8;
			format |= *charP;

			if ( pass == 0 && (format == 0 || format == 4 || format == 6) ) {
				int platformMatch = t->platform[i]->platformID == preferedPlatformID;
				int specificMatch = t->platform[i]->specificID == preferedPlatformSpecificID;

				if ( (platformMatch && (specificMatch || preferedPlatformSpecificID == 0xffff)) || (specificMatch && (platformMatch || preferedPlatformID == 0xffff)) ) {
					t->preferedEncodingTable = (short)i; pass = 999; break;
				}
			} else if ( pass == 1 && format == 0 ) {
				t->preferedEncodingTable = (short)i; pass = 999; break;
			} else if ( pass == 2 && format == 6 ) {
				t->preferedEncodingTable = (short)i; pass = 999; break;
			} else if ( pass == 3 && format == 4 ) {
				t->preferedEncodingTable = (short)i; pass = 999; break;
			}
		}
	}

	charP = &t->cmapData[t->platform[t->preferedEncodingTable]->offset];
	format = *charP++;
	format <<= 8;
	format |= *charP;
	t->preferedFormat = format;
	if ( !(t->preferedFormat == 0 || t->preferedFormat == 6 || t->preferedFormat == 4) ) {
		tsi_Error( mem, T2K_ERR_BAD_CMAP_FORMAT );
	}
	{
		char c;

		i = 0;
		for ( c = '0'; c <= '9'; c++, i++ ) {
#line 270
			assert( i < NUM_FIGURES );
			t->figIndex[i] = Compute_cmapClass_GlyphIndex( t, (unsigned short)c );
			if ( t->figIndex[i] == 0 ) t->figIndex[i] = 0xffff;
		}
	}
	return t;
}

static void Delete_cmapClass( cmapClass *t )
{
	if ( t != NULL ) {
		long i;

		for ( i = 0; i < t->numEncodingTables; i++ ) {
			tsi_DeAllocMem( t->mem, t->platform[i] );
		}
		tsi_DeAllocMem( t->mem, t->platform );
		tsi_DeAllocMem( t->mem, t->cmapData );
		tsi_DeAllocMem( t->mem, t );
	}
}

static kernSubTable0Data *New_kernSubTable0Data( tsiMemObject *mem, InputStream *in )
{
	int i;
	kernSubTable0Data *t = (kernSubTable0Data *)tsi_AllocMem( mem, sizeof( kernSubTable0Data ) );

	t->mem = mem;
	t->nPairs = ReadInt16( in );
	t->searchRange = ReadInt16( in );
	t->entrySelector = ReadInt16( in );
	t->rangeShift = ReadInt16( in );

	t->pairs = (kernPair0Struct *)tsi_AllocMem( mem, t->nPairs * sizeof( kernPair0Struct ) );
	for ( i = 0; i < t->nPairs; i++ ) {
		t->pairs[i].leftRightIndex = ReadInt32( in );
		t->pairs[i].value = ReadInt16( in );
	}
	return t;
}

static short GetKernSubTable0Value( kernSubTable0Data *t, unsigned short left, unsigned short right )
{
	int low, mid, high;
	unsigned long leftRightIndex, mid_leftRightIndex;
	short value;

	value = 0;

	leftRightIndex = left;
	leftRightIndex <<= 16;
	leftRightIndex |= right;

	low = 0;
	high = t->nPairs - 1;
	do {
		mid = (low + high) >> 1;
		mid_leftRightIndex = t->pairs[mid].leftRightIndex;
		if ( leftRightIndex > mid_leftRightIndex ) {
			low = mid + 1;
		} else if ( leftRightIndex < mid_leftRightIndex ) {
			high = mid - 1;
		} else {
			value = t->pairs[mid].value;
			break;
		}
	} while ( high >= low );
	return value;
}

static void Delete_kernSubTable0Data( kernSubTable0Data *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t->pairs );
		tsi_DeAllocMem( t->mem, t );
	}
}

static kernSubTable *New_kernSubTable( tsiMemObject *mem, int appleFormat, InputStream *in )
{
	kernSubTable *t = (kernSubTable *)tsi_AllocMem( mem, sizeof( kernSubTable ) );

	t->mem = mem;
	if ( appleFormat ) {
		t->length = ReadInt32( in );
		t->coverage = ReadInt16( in );
		ReadInt16( in ); /* the tuple index */
		t->version = (unsigned short)(t->coverage & 0xff);
	} else {
		t->version = ReadInt16( in );
		t->length = (unsigned short)ReadInt16( in );
		t->coverage = ReadInt16( in );
	}

	t->data = NULL;
	if ( t->version == 0 && t->length > 0 ) {
		t->data = New_kernSubTable0Data( mem, in );
	}
	return t;
}

static void Delete_kernSubTable( kernSubTable *t )
{
	if ( t->version == 0 ) {
		Delete_kernSubTable0Data( (kernSubTable0Data *)t->data );
	}
	tsi_DeAllocMem( t->mem, t );
}

static kernClass *New_kernClass( tsiMemObject *mem, InputStream *in )
{
	int i, appleFormat = 0;
	kernClass *t = (kernClass *)tsi_AllocMem( mem, sizeof( kernClass ) );

	t->mem = mem;
	t->version = ReadInt16( in );
	t->nTables = ReadInt16( in );

	if ( t->version == 1 && t->nTables == 0 ) {
		t->nTables = ReadInt32( in );
		appleFormat = 1;
	}

	t->table = (kernSubTable **)tsi_AllocMem( mem, t->nTables * sizeof( kernSubTable * ) );
	for ( i = 0; i < t->nTables; i++ ) {
		t->table[i] = New_kernSubTable( mem, appleFormat, in );
	}
	return t;
}

static short GetKernValue( kernClass *t, unsigned short left, unsigned short right )
{
	short value = 0;

	if ( t->nTables > 0 && t->table[0]->version == 0 ) {
		value = GetKernSubTable0Value( (kernSubTable0Data *)t->table[0]->data, left, right );
	}
	return value;
}

static void Delete_kernClass( kernClass *t )
{
	if ( t != NULL ) {
		int i;

		for ( i = 0; i < t->nTables; i++ ) {
			Delete_kernSubTable( t->table[i] );
		}
		tsi_DeAllocMem( t->mem, t->table );
		tsi_DeAllocMem( t->mem, t );
	}
}

void GetSfntClassKernValue( sfntClass *t, unsigned short leftGIndex, unsigned short rightGIndex, short *xKern, short *yKern )
{
	*xKern = 0;
	*yKern = 0;
	if ( t->kern != NULL ) {
		*xKern = GetKernValue( t->kern, leftGIndex, rightGIndex );
	}
}

static sfnt_DirectoryEntry *New_sfnt_DirectoryEntry( tsiMemObject *mem, InputStream *in )
{
	sfnt_DirectoryEntry *t = (sfnt_DirectoryEntry *)tsi_AllocMem( mem, sizeof( sfnt_DirectoryEntry ) );

	t->mem = mem;
	t->tag = ReadInt32( in );
	t->checkSum = ReadInt32( in );
	t->offset = ReadInt32( in );
	t->length = ReadInt32( in );
	return t;
}

static void Delete_sfnt_DirectoryEntry( sfnt_DirectoryEntry *t )
{
	tsi_DeAllocMem( t->mem, t );
}

static sfnt_OffsetTable *New_sfnt_OffsetTable( tsiMemObject *mem, InputStream *in )
{
	long i;
	sfnt_OffsetTable *t = (sfnt_OffsetTable *)tsi_AllocMem( mem, sizeof( sfnt_OffsetTable ) );

	t->mem = mem;
	t->version = ReadInt32( in );
	t->numOffsets = ReadInt16( in );
	t->searchRange = ReadInt16( in );
	t->entrySelector = ReadInt16( in );
	t->rangeShift = ReadInt16( in );

	t->table = (sfnt_DirectoryEntry **)tsi_AllocMem( mem, t->numOffsets * sizeof( sfnt_DirectoryEntry * ) );
	for ( i = 0; i < t->numOffsets; i++ ) {
		t->table[i] = New_sfnt_DirectoryEntry( mem, in );
	}
	return t;
}

static void Delete_sfnt_OffsetTable( sfnt_OffsetTable *t )
{
	if ( t != NULL ) {
		long i;

		for ( i = 0; i < t->numOffsets; i++ ) {
			Delete_sfnt_DirectoryEntry( t->table[i] );
		}
		tsi_DeAllocMem( t->mem, t->table );
		tsi_DeAllocMem( t->mem, t );
	}
}

static hheaClass *New_hheaClass( tsiMemObject *mem, InputStream *in )
{
	hheaClass *t = (hheaClass *)tsi_AllocMem( mem, sizeof( hheaClass ) );

	t->mem = mem;
	t->version = ReadInt32( in );
	t->Ascender = ReadInt16( in );
	t->Descender = ReadInt16( in );
	t->LineGap = ReadInt16( in );
	t->advanceWidthMax = ReadInt16( in );
	t->minLeftSideBearing = ReadInt16( in );
	t->minRightSideBearing = ReadInt16( in );
	t->xMaxExtent = ReadInt16( in );
	t->caretSlopeRise = ReadInt16( in );
	t->caretSlopeRun = ReadInt16( in );
	t->reserved1 = ReadInt16( in );
	t->reserved2 = ReadInt16( in );
	t->reserved3 = ReadInt16( in );
	t->reserved4 = ReadInt16( in );
	t->reserved5 = ReadInt16( in );
	t->metricDataFormat = ReadInt16( in );
	t->numberOfHMetrics = ReadInt16( in );

	return t;
}

static void Delete_hheaClass( hheaClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t );
	}
}

hmtxClass *New_hmtxEmptyClass( tsiMemObject *mem, long numGlyphs, long numberOfHMetrics )
{
	hmtxClass *t = (hmtxClass *)tsi_AllocMem( mem, sizeof( hmtxClass ) );

	t->mem = mem;
	t->numGlyphs = numGlyphs;
	t->numberOfHMetrics = numberOfHMetrics;

#line 986
	t->lsb = (short *)tsi_AllocMem( mem, numGlyphs * sizeof( short ) ); assert( t->lsb != NULL );
	t->aw = (unsigned short *)tsi_AllocMem( mem, numGlyphs * sizeof( unsigned short ) ); assert( t->aw != NULL );

	return t;
}

static hmtxClass *New_hmtxClass( tsiMemObject *mem, InputStream *in, long numGlyphs, long numberOfHMetrics )
{
	long i;
	unsigned short last_aw;
	hmtxClass *t = New_hmtxEmptyClass( mem, numGlyphs, numberOfHMetrics );

	for ( i = 0; i < numberOfHMetrics; i++ ) {
		t->aw[i] = ReadInt16( in );
		t->lsb[i] = ReadInt16( in );
	}
	for ( last_aw = t->aw[i-1]; i < numGlyphs; i++ ) {
		t->aw[i] = last_aw;
		t->lsb[i] = ReadInt16( in );
	}
	return t;
}

void Delete_hmtxClass( hmtxClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t->lsb );
		tsi_DeAllocMem( t->mem, t->aw );
		tsi_DeAllocMem( t->mem, t );
	}
}

static ttcfClass *New_ttcfClass( tsiMemObject *mem, InputStream *in )
{
	ttcfClass *t = NULL;
	unsigned long i;
	long tag;

	tag = ReadInt32( in );
	if ( tag == tag_TTCollectionID ) {
		t = (ttcfClass *)tsi_AllocMem( mem, sizeof( ttcfClass ) );
		t->mem = mem;
		t->version = ReadInt32( in );
		t->directoryCount = ReadInt32( in );
		t->tableOffsets = (unsigned long *)tsi_AllocMem( mem, t->directoryCount * sizeof( unsigned long ) );
		for ( i = 0; i < t->directoryCount; i++ ) {
			t->tableOffsets[i] = ReadInt32( in );
		}
	}
	Rewind_InputStream( in );
	return t;
}

static void Delete_ttcfClass( ttcfClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t->tableOffsets );
		tsi_DeAllocMem( t->mem, t );
	}
}

static headClass *New_headClass( tsiMemObject *mem, InputStream *in )
{
	headClass *t = (headClass *)tsi_AllocMem( mem, sizeof( headClass ) );

	t->mem = mem;
	t->version = ReadInt32( in );
	t->fontRevision = ReadInt32( in );
	t->checkSumAdjustment = ReadInt32( in );
	t->magicNumber = ReadInt32( in );

	t->flags = ReadInt16( in );
	t->unitsPerEm = ReadInt16( in );

	t->created_bc = ReadInt32( in );
	t->created_ad = ReadInt32( in );
	t->modified_bc = ReadInt32( in );
	t->modified_ad = ReadInt32( in );

	t->xMin = ReadInt16( in );
	t->yMin = ReadInt16( in );
	t->xMax = ReadInt16( in );
	t->yMax = ReadInt16( in );

	t->macStyle = ReadInt16( in );
	t->lowestRecPPEM = ReadInt16( in );
	t->fontDirectionHint = ReadInt16( in );
	t->indexToLocFormat = ReadInt16( in );
	t->glyphDataFormat = ReadInt16( in );

	return t;
}

static void Delete_headClass( headClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t );
	}
}

static maxpClass *New_maxpClass( tsiMemObject *mem, InputStream *in )
{
	maxpClass *t = (maxpClass *)tsi_AllocMem( mem, sizeof( maxpClass ) );

	t->mem = mem;
	t->version = ReadInt32( in );
	t->numGlyphs = ReadInt16( in );
	t->maxPoints = ReadInt16( in );
	t->maxContours = ReadInt16( in );
	t->maxCompositePoints = ReadInt16( in );
	t->maxCompositeContours = ReadInt16( in );
	t->maxElements = ReadInt16( in );
	t->maxTwilightPoints = ReadInt16( in );
	t->maxStorage = ReadInt16( in );
	t->maxFunctionDefs = ReadInt16( in );
	t->maxInstructionDefs = ReadInt16( in );
	t->maxStackElements = ReadInt16( in );
	t->maxSizeOfInstructions = ReadInt16( in );
	t->maxComponentElements = ReadInt16( in );
	t->maxComponentDepth = ReadInt16( in );

	return t;
}

static void Delete_maxpClass( maxpClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t );
	}
}

static locaClass *New_locaClass( tsiMemObject *mem, InputStream *in, int numGlyphs, short indexToLocFormat )
{
	long i, n;
	locaClass *t = (locaClass *)tsi_AllocMem( mem, sizeof( locaClass ) );

	t->mem = mem;
	n = numGlyphs + 1;
	t->n = n;
	t->indexToLocFormat = indexToLocFormat;
	t->offsets = (long *)tsi_AllocMem( mem, n * sizeof( long ) );

	if ( indexToLocFormat == 1 ) {
		for ( i = 0; i < n; i++ ) {
			t->offsets[i] = ReadInt32( in );
		}
	} else if ( indexToLocFormat == 0 ) {
		for ( i = 0; i < n; i++ ) {
			unsigned short uTmp;

			uTmp = ReadInt16( in );
			t->offsets[i] = (long)uTmp << 1;
		}
	} else {
#line 1303
		assert( false );
	}
	return t;
}

static void Delete_locaClass( locaClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t->offsets );
		tsi_DeAllocMem( t->mem, t );
	}
}

/* Reads a glyph in the TrueType format: its contours and points, or a
   composite glyph's components. The outline is moved to put its least x
   at lsb, and the phantom points added. */
static GlyphClass *New_GlyphClass( tsiMemObject *mem, InputStream *in, char readHints, short lsb, unsigned short aw )
{
	long i, j;
	short *oox, *ooy;
	unsigned char *onCurve;
	int pointCount;
	GlyphClass *t;

	t = (GlyphClass *)tsi_AllocMem( mem, sizeof( GlyphClass ) );


	t->mem = mem;
	oox = ooy = NULL;
	t->sp = t->ep = NULL;
	onCurve = NULL;
	t->hintFragment = NULL;
	t->componentData = NULL;
	t->x = t->y = NULL;


	t->contourCount = ReadInt16( in );
	t->xmin = ReadInt16( in );
	t->ymin = ReadInt16( in );
	t->xmax = ReadInt16( in );
	t->ymax = ReadInt16( in );
	pointCount = 0;
	t->componentSize = 0;
	t->hintLength = 0;
	t->hintFragment = NULL;

	t->contourCountMax = 0;
	t->curveType = 2;
	t->pointCountMax = 0;
#line 1422
	assert( t->contourCount != 0 );
	if ( t->contourCount < 0 ) {
		short flags;
		int glyphIndex, weHaveInstructions;
		short *componentData;
		long componentSize;

		componentSize = 0;
		t->componentSizeMax = 1024;
		componentData = (short *)tsi_AllocMem( t->mem, t->componentSizeMax * sizeof( short ) );
		do {
			if ( componentSize >= t->componentSizeMax - 10 ) {
				t->componentSizeMax += t->componentSizeMax/2;
				componentData = (short *)tsi_ReAllocMem( t->mem, componentData, t->componentSizeMax * sizeof( short ) );
#line 1438
				assert( componentData != NULL );
			}
			flags = ReadInt16( in );
			weHaveInstructions = (flags & WE_HAVE_INSTRUCTIONS) != 0;
			componentData[componentSize++] = flags;
			glyphIndex = ReadInt16( in );
#line 1445
			assert( glyphIndex >= 0 );
			componentData[componentSize++] = (short)glyphIndex;
			if ( flags & ARG_1_AND_2_ARE_WORDS ) {
				/* arg1, arg2 */
				componentData[componentSize++] = ReadInt16( in );
				componentData[componentSize++] = ReadInt16( in );
			} else {
				/* arg1 and arg2 */
				componentData[componentSize++] = ReadInt16( in );
			}

			if ( flags & WE_HAVE_A_SCALE ) {
				/* scale */
				componentData[componentSize++] = ReadInt16( in );
			} else if ( flags & WE_HAVE_AN_X_AND_Y_SCALE ) {
				/* xscale, yscale */
				componentData[componentSize++] = ReadInt16( in );
				componentData[componentSize++] = ReadInt16( in );
			} else if ( flags & WE_HAVE_A_TWO_BY_TWO ) {
				/* xscale, scale01, scale10, yscale */
				componentData[componentSize++] = ReadInt16( in );
				componentData[componentSize++] = ReadInt16( in );
				componentData[componentSize++] = ReadInt16( in );
				componentData[componentSize++] = ReadInt16( in );
			}
		} while ( flags & MORE_COMPONENTS );
		t->hintLength = 0;
		if ( weHaveInstructions ) {
			t->hintLength = ReadInt16( in );
			if ( readHints ) {
				if ( t->hintLength > 0 ) {
					t->hintFragment = (unsigned char *)tsi_AllocMem( t->mem, t->hintLength );
					Read( in, t->hintFragment, t->hintLength );
				}
			} else {
				in->pos += t->hintLength; t->hintLength = 0;
			}
		}
		oox = (short *)tsi_AllocMem( t->mem, (pointCount + 2) * 2 * sizeof( short ) );
		ooy = &oox[pointCount + 2];
		t->componentData = componentData;
		t->componentSize = componentSize;
	} else if ( t->contourCount > 0 ) {
		unsigned char flag;
		short stmp;

		stmp = 0;

		t->sp = (short *)tsi_AllocMem( t->mem, t->contourCount * 2 * sizeof( short ) );
		t->ep = &t->sp[t->contourCount];
		for ( i = 0; i < t->contourCount; i++ ) {
			t->sp[i] = stmp;
			t->ep[i] = ReadInt16( in );
			stmp = (short)(t->ep[i] + 1);
		}
		pointCount = stmp;
#line 1499
		assert( pointCount > 0 );

		t->hintLength = ReadInt16( in );
		if ( readHints ) {
			if ( t->hintLength > 0 ) {
				t->hintFragment = (unsigned char *)tsi_AllocMem( t->mem, t->hintLength );
				Read( in, t->hintFragment, t->hintLength );
			}
		} else {
			in->pos += t->hintLength; t->hintLength = 0;
		}

		/* the two phantom points at the end */
		oox = (short *)tsi_AllocMem( t->mem, (pointCount + 2) * (sizeof( short ) + sizeof( short ) + sizeof( unsigned char )) );
		ooy = &oox[pointCount + 2];
		onCurve = (unsigned char *)&ooy[pointCount + 2];

		t->contourCountMax = t->contourCount;
		t->pointCountMax = (short)pointCount;
		for ( i = 0; i < pointCount; ) {
			onCurve[i++] = flag = ReadUnsignedByteMacro( in );
			if ( flag & REPEAT_FLAGS ) {
				j = ReadUnsignedByteMacro( in );
				while ( j-- > 0 && i < pointCount ) {
					onCurve[i++] = flag;
				}
			}
		}

		stmp = 0;
		for ( i = 0; i < pointCount; i++ ) {
			flag = onCurve[i];
			if ( flag & XSHORT ) {
				if ( flag & SHORT_X_IS_POS ) {
					stmp = (short)(stmp + ReadUnsignedByteMacro( in ));
				} else {
					stmp = (short)(stmp - ReadUnsignedByteMacro( in ));
				}
			} else if ( !(flag & NEXT_X_IS_ZERO) ) {
				stmp = (short)(stmp + ReadInt16( in ));
			}
			oox[i] = stmp;
		}

		stmp = 0;
		for ( i = 0; i < pointCount; i++ ) {
			flag = onCurve[i];
			if ( flag & YSHORT ) {
				if ( flag & SHORT_Y_IS_POS ) {
					stmp = (short)(stmp + ReadUnsignedByteMacro( in ));
				} else {
					stmp = (short)(stmp - ReadUnsignedByteMacro( in ));
				}
			} else if ( !(flag & NEXT_Y_IS_ZERO) ) {
				stmp = (short)(stmp + ReadInt16( in ));
			}
			ooy[i] = stmp;
			onCurve[i] = (unsigned char)(flag & ONCURVE);
		}
#line 1559
		assert( onCurve != NULL );

		if ( t->xmin != lsb ) {
			short error = t->xmin - lsb;

			for ( i = 0; i < pointCount; i++ ) {
				oox[i] = oox[i] - error;
			}
			t->xmin = lsb;
		}
	}

	ooy[pointCount] = 0;
	oox[pointCount] = t->xmin - lsb;

	ooy[pointCount + 1] = 0;
	oox[pointCount + 1] = oox[pointCount] + aw;

	t->oox = oox;
	t->ooy = ooy;
	t->onCurve = onCurve;
	t->pointCount = pointCount;

	return t;
}

/* Adds a composite glyph's component to *tPtr, its glyph so far (moved
   by the arguments, or by the difference between the two points they
   name) */
void Add_GlyphClass( GlyphClass **tPtr, GlyphClass *addMe, unsigned short flags, long arg1, long arg2 )
{
	int i, j;
	GlyphClass *t;
	int pointCount, n, contourCount;
	short *sp, *ep;
	short *oox, *ooy;
	unsigned char *onCurve;
	long *x, *y;
	long xDelta, yDelta;

#line 1815
	assert( addMe != NULL );
	t = *tPtr;
	if ( t == NULL ) {
		if ( flags & ARGS_ARE_XY_VALUES ) {
			xDelta = arg1; yDelta = arg2;

			if ( flags & ROUND_XY_TO_GRID ) {
				xDelta = (xDelta + 32) & ~63;
				yDelta = (yDelta + 32) & ~63;
			}
			if ( xDelta != 0 || yDelta != 0 ) {
				j = addMe->pointCount;
				for ( i = 0; i < j; i++ ) {
					addMe->x[i] += xDelta;
					addMe->y[i] += yDelta;
				}
			}
		}
		*tPtr = addMe;
	} else {
		pointCount = t->pointCount + addMe->pointCount;
		n = pointCount + 2;
		contourCount = t->contourCount + addMe->contourCount;

		x = (long *)tsi_AllocMem( t->mem, n * 2 * sizeof( long ) );
		y = &x[n];
		oox = (short *)tsi_AllocMem( t->mem, n * (sizeof( short ) + sizeof( short ) + sizeof( unsigned char )) );
		ooy = &oox[n];
		onCurve = (unsigned char *)&ooy[n];
		sp = (short *)tsi_AllocMem( t->mem, contourCount * 2 * sizeof( short ) );
		ep = &sp[contourCount];

		t->pointCountMax = (short)pointCount;
		t->contourCountMax = contourCount;

		for ( i = 0; i < t->pointCount; i++ ) {
			x[i] = t->x[i];
			y[i] = t->y[i];
			onCurve[i] = t->onCurve[i];
		}
		if ( !(flags & USE_MY_METRICS) ) {
			x[pointCount] = t->x[t->pointCount];
			y[pointCount] = t->y[t->pointCount];
			x[pointCount+1] = t->x[t->pointCount+1];
			y[pointCount+1] = t->y[t->pointCount+1];
		}
		if ( flags & ARGS_ARE_XY_VALUES ) {
			xDelta = arg1; yDelta = arg2;

			if ( flags & ROUND_XY_TO_GRID ) {
				xDelta = (xDelta + 32) & ~63;
				yDelta = (yDelta + 32) & ~63;
			}
		} else {
			xDelta = t->x[arg1] - addMe->x[arg2];
			yDelta = t->y[arg1] - addMe->y[arg2];
		}

		for ( i = t->pointCount, j = 0; i < pointCount; i++, j++ ) {
			x[i] = addMe->x[j] + xDelta;
			y[i] = addMe->y[j] + yDelta;
			onCurve[i] = addMe->onCurve[j];
		}
#line 1956
		assert( t->ep[t->contourCount-1] == t->pointCount-1 );
		for ( i = 0; i < t->contourCount; i++ ) {
			sp[i] = t->sp[i];
			ep[i] = t->ep[i];
		}
		for ( i = t->contourCount, j = 0; i < contourCount; i++, j++ ) {
			sp[i] = addMe->sp[j] + t->pointCount;
			ep[i] = addMe->ep[j] + t->pointCount;
		}

		t->pointCount = pointCount;
		t->contourCount = contourCount;

		tsi_DeAllocMem( t->mem, t->oox ); t->oox = NULL; t->ooy = NULL;
		tsi_DeAllocMem( t->mem, t->x );
		tsi_DeAllocMem( t->mem, t->sp );

		t->x = x;
		t->y = y;
		t->oox = oox;
		t->ooy = ooy;
		t->onCurve = onCurve;
		t->sp = sp;
		t->ep = ep;

		t->curveType = addMe->curveType;
	}
}

void Delete_GlyphClass( GlyphClass *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t->oox );
		tsi_DeAllocMem( t->mem, t->x );
		tsi_DeAllocMem( t->mem, t->sp );
		tsi_DeAllocMem( t->mem, t->hintFragment );
		tsi_DeAllocMem( t->mem, t->componentData );
		tsi_DeAllocMem( t->mem, t );
	}
}

static sfnt_DirectoryEntry *GetTableDirEntry_sfntClass( sfntClass *t, long tag )
{
	long i;

	for ( i = 0; i < t->offsetTable0->numOffsets; i++ ) {
		if ( t->offsetTable0->table[i]->tag == tag ) {
			return t->offsetTable0->table[i];
		}
	}
	return NULL;
}

InputStream *GetStreamForTable( sfntClass *t, long tag )
{
	InputStream *stream = NULL;
	sfnt_DirectoryEntry *dirEntry;

	dirEntry = GetTableDirEntry_sfntClass( t, tag );
	if ( dirEntry != NULL ) {
		stream = New_InputStream2( t->mem, t->in, dirEntry->offset, dirEntry->length, NULL );
	}
	return stream;
}

static void CacheKeyTables_sfntClass( sfntClass *t, InputStream *in, long logicalFontNumber )
{
	InputStream *stream;
	sfnt_DirectoryEntry *dirEntry;

	Delete_ttcfClass( t->ttcf );
	Delete_sfnt_OffsetTable( t->offsetTable0 );
	Delete_headClass( t->head );
	Delete_hheaClass( t->hhea );
	Delete_hmtxClass( t->hmtx );
	Delete_maxpClass( t->maxp );
	Delete_locaClass( t->loca );
	Delete_kernClass( t->kern );

	t->ttcf = New_ttcfClass( t->mem, t->in );
	if ( t->ttcf != NULL ) {
#line 2056
		assert( logicalFontNumber >=0 && logicalFontNumber < (int32)t->ttcf->directoryCount );
		Seek_InputStream( in, t->ttcf->tableOffsets[logicalFontNumber] );
	}

	t->offsetTable0 = New_sfnt_OffsetTable( t->mem, in );

	dirEntry = GetTableDirEntry_sfntClass( t, tag_FontHeader );
	stream = New_InputStream2( t->mem, in, dirEntry->offset, dirEntry->length, NULL );
	t->head = New_headClass( t->mem, stream );
	Delete_InputStream( stream, NULL );

	dirEntry = GetTableDirEntry_sfntClass( t, tag_HoriHeader );
	stream = New_InputStream2( t->mem, in, dirEntry->offset, dirEntry->length, NULL );
	t->hhea = New_hheaClass( t->mem, stream );
	Delete_InputStream( stream, NULL );

	dirEntry = GetTableDirEntry_sfntClass( t, tag_MaxProfile );
	stream = New_InputStream2( t->mem, in, dirEntry->offset, dirEntry->length, NULL );
	t->maxp = New_maxpClass( t->mem, stream );
	Delete_InputStream( stream, NULL );

	dirEntry = GetTableDirEntry_sfntClass( t, tag_HorizontalMetrics );
	stream = New_InputStream2( t->mem, in, dirEntry->offset, dirEntry->length, NULL );
	t->hmtx = New_hmtxClass( t->mem, stream, t->maxp->numGlyphs, t->hhea->numberOfHMetrics );
	Delete_InputStream( stream, NULL );
	if ( t->StyleMetricsFunc != NULL ) {
		t->StyleMetricsFunc( t->hmtx, t->mem, GetUPEM( t ), t->params );
	}

	dirEntry = GetTableDirEntry_sfntClass( t, tag_IndexToLoc );
	stream = New_InputStream2( t->mem, in, dirEntry->offset, dirEntry->length, NULL );
	t->loca = New_locaClass( t->mem, stream, t->maxp->numGlyphs, t->head->indexToLocFormat );
	Delete_InputStream( stream, NULL );

	dirEntry = GetTableDirEntry_sfntClass( t, tag_Kerning );
	/* No kerning for a font with variations */
	if ( dirEntry != NULL && GetTableDirEntry_sfntClass( t, tag_FontVariation ) != NULL ) {
		dirEntry = NULL;
	}
	t->kern = NULL;
	if ( dirEntry != NULL ) {
		stream = New_InputStream2( t->mem, in, dirEntry->offset, dirEntry->length, NULL );
		t->kern = New_kernClass( t->mem, stream );
		Delete_InputStream( stream, NULL );
	}
}

long GetNumGlyphs_sfntClass( sfntClass *t )
{
	if ( t->T1 != NULL ) {
		return t->T1->NumCharStrings;
	} else {
		return t->maxp->numGlyphs;
	}
}

GlyphClass *GetGlyphByIndex( sfntClass *t, long index, char readHints, unsigned short *aw )
{
	GlyphClass *glyph = NULL;
	sfnt_DirectoryEntry *dirEntry;

	if ( t->T1 != NULL ) {
		glyph = tsi_T1GetGlyphByIndex( t->T1, (unsigned short)index, aw );
		if ( t->StyleFunc != NULL ) {
			t->StyleFunc( glyph, t->mem, GetUPEM( t ), t->params );
		}
		return glyph;
	}

	dirEntry = GetTableDirEntry_sfntClass( t, tag_GlyphData );
#line 2199
	assert( t->hmtx != 0 );
	if ( index >= 0 && index < GetNumGlyphs_sfntClass( t ) ) {
		InputStream *stream;
		unsigned long offset, length;

		offset = t->loca->offsets[index];
		length = t->loca->offsets[index+1] - offset;

		if ( length != 0 ) {
			stream = New_InputStream2( t->mem, t->in, dirEntry->offset + offset, length, NULL );

			if ( t->head->glyphDataFormat == 2000 ) {
				glyph = New_GlyphClassT2K( t->mem, stream, readHints, t->hmtx->lsb[index], t->hmtx->aw[index], t->model );
			} else {
#line 2211
				assert( t->head->glyphDataFormat == 0 );
				glyph = New_GlyphClass( t->mem, stream, readHints, t->hmtx->lsb[index], t->hmtx->aw[index] );
			}

			Delete_InputStream( stream, NULL );
#line 2216
			assert( glyph != NULL );

			if ( t->StyleFunc != NULL ) {
				t->StyleFunc( glyph, t->mem, GetUPEM( t ), t->params );
			}
		} else {
			glyph = New_EmptyGlyph( t->mem, t->hmtx->lsb[index], t->hmtx->aw[index] );
		}
		*aw = t->hmtx->aw[index];
	} else {
#line 2229
		assert( false );
	}
	return glyph;
}

static void LoadCMAP( sfntClass *t )
{
	if ( t->cmap == NULL ) {
		InputStream *stream;
		sfnt_DirectoryEntry *dirEntry;

		dirEntry = GetTableDirEntry_sfntClass( t, tag_CharToIndexMap );
		stream = New_InputStream2( t->mem, t->in, dirEntry->offset, dirEntry->length, NULL );
		t->cmap = New_cmapClass( t->mem, t->preferedPlatformID, t->preferedPlatformSpecificID, stream );
		Delete_InputStream( stream, NULL );
	}
}

unsigned short GetSfntClassGlyphIndex( sfntClass *t, unsigned short charCode )
{
	if ( t->T1 != NULL ) {
		return tsi_T1GetGlyphIndex( t->T1, charCode );
	}
	LoadCMAP( t );
	return Compute_cmapClass_GlyphIndex( t->cmap, charCode );
}

int IsFigure( sfntClass *t, unsigned short gIndex )
{
	if ( t->T1 != NULL ) {
		unsigned short charCode = t->T1->charCode[gIndex];
		return charCode >= '0' && charCode <= '9';
	}
	LoadCMAP( t );
	return IsFigure_cmapClass( t->cmap, gIndex );
}

GlyphClass *GetGlyphByCharCode( sfntClass *t, long charCode, char readHints, unsigned short *aw )
{
	long index;
	GlyphClass *glyph;

	if ( t->T1 != NULL ) {
		glyph = tsi_T1GetGlyphByCharCode( t->T1, (unsigned short)charCode, aw );
		if ( t->StyleFunc != NULL ) {
			t->StyleFunc( glyph, t->mem, GetUPEM( t ), t->params );
		}
		return glyph;
	}
	LoadCMAP( t );
	index = Compute_cmapClass_GlyphIndex( t->cmap, (unsigned short)charCode );
	return GetGlyphByIndex( t, index, readHints, aw );
}

static void SetStyling( sfntClass *t, T2K_AlgStyleDescriptor *styling )
{
	int i;

	if ( styling != NULL ) {
#line 2333
		assert( styling->StyleFunc != NULL );
		t->StyleFunc = styling->StyleFunc;
		t->StyleMetricsFunc = styling->StyleMetricsFunc;
		for ( i = 0; i < MAX_STYLE_PARAMS; i++ ) {
			t->params[i] = styling->params[i];
		}
	} else {
		t->StyleFunc = NULL;
		t->StyleMetricsFunc = NULL;
	}
}

sfntClass *New_sfntClassLogical( tsiMemObject *mem, short fontType, long fontNum, InputStream *in, T2K_AlgStyleDescriptor *styling, int *errCode )
{
	sfntClass *t;

#line 2366
	assert( mem != NULL );
	assert( in != NULL );

	if ( errCode == NULL || (*errCode = setjmp( mem->env )) == 0 ) {
		t = (sfntClass *)tsi_AllocMem( mem, sizeof( sfntClass ) );
		t->mem = mem;
		t->in = in;
		t->out = NULL;

		t->offsetTable0 = NULL;
		t->head = NULL;
		t->hhea = NULL;
		t->hmtx = NULL;
		t->maxp = NULL;
		t->loca = NULL;
		t->cmap = NULL;
		t->kern = NULL;

		t->model = NULL;

		SetStyling( t, styling );
		t->globalHintsCache = NULL;

		t->T1 = NULL;
		t->ttcf = NULL;
		if ( fontType == FONT_TYPE_TT_OR_T2K ) {
			CacheKeyTables_sfntClass( t, t->in, fontNum );
		} else if ( fontType == FONT_TYPE_1 ) {
			t->T1 = tsi_NewT1Class( mem, GetEntireStreamIntoMemory( in ), SizeInStream( in ) );
			t->hmtx = t->T1->hmtx;
			t->T1->hmtx = NULL;
			if ( t->StyleMetricsFunc != NULL ) {
				t->StyleMetricsFunc( t->hmtx, t->mem, GetUPEM( t ), t->params );
			}
		} else {
#line 2426
			assert( false );
		}
	} else {
		tsi_EmergencyShutDown( mem );
		t = NULL;
	}
	return t;
}

short GetUPEM( sfntClass *t )
{
#line 2953
	assert( t != NULL );
	if ( t->T1 != NULL ) {
		return (short)t->T1->upem;
	}
#line 2965
	assert( t->head != NULL );
	return t->head->unitsPerEm;
}

short GetMaxPoints( sfntClass *t )
{
#line 2971
	assert( t != NULL );
	if ( t->T1 != NULL ) {
		return (short)t->T1->maxPointCount;
	}
#line 2982
	assert( t->maxp != NULL );
	return t->maxp->maxPoints;
}

void GetLineSpacing( sfntClass *font, short *Ascender, short *Descender, short *LineGap, unsigned short *maxAW, long *caretDx, long *caretDy )
{
	int i;
	long angle;

	if ( font->T1 != NULL ) {
		*Ascender = (short)font->T1->ascent;
		*Descender = (short)font->T1->descent;
		*LineGap = (short)font->T1->lineGap;
		*maxAW = (unsigned short)font->T1->advanceWidthMax;
		angle = font->T1->italicAngle;
		*caretDx = 0;
		*caretDy = 1;
		if ( angle != 0 ) {
			if ( angle < 0 ) angle = -angle;
			*caretDx = util_FixSin( angle );
			*caretDy = util_FixSin( (90L << 16) - angle );
		}
	} else {
#line 3027
		assert( font->hhea != NULL );
		*Ascender = font->hhea->Ascender;
		*Descender = font->hhea->Descender;
		*LineGap = font->hhea->LineGap;
		*maxAW = font->hhea->advanceWidthMax;
		*caretDx = font->hhea->caretSlopeRun;
		*caretDy = font->hhea->caretSlopeRise;

		for ( i = 0; i < 16; i++ ) {
			if ( *caretDx < -0xffff || *caretDx > 0xffff ) break;
			if ( *caretDy < -0xffff || *caretDy > 0xffff ) break;
			*caretDx <<= 1;
			*caretDy <<= 1;
		}
	}
}

void Purge_cmapMemory( sfntClass *t )
{
	Delete_cmapClass( t->cmap );
	t->cmap = NULL;
}

void Delete_sfntClass( sfntClass *t, int *errCode )
{
	if ( errCode == NULL || (*errCode = setjmp( t->mem->env )) == 0 ) {
		Delete_ttcfClass( t->ttcf );
		Delete_sfnt_OffsetTable( t->offsetTable0 );
		Delete_headClass( t->head );
		Delete_hheaClass( t->hhea );
		Delete_hmtxClass( t->hmtx );
		Delete_maxpClass( t->maxp );
		Delete_locaClass( t->loca );
		Delete_cmapClass( t->cmap );
		Delete_kernClass( t->kern );
		tsi_DeleteT1Class( t->T1 );
		tsi_DeAllocMem( t->mem, t );
	} else {
		tsi_EmergencyShutDown( t->mem );
	}
}
