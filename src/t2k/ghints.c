/* ghints: T2K's global hints, the heights and stem widths the autogridder
   aligns to. They are read from a font, or computed from it: each height
   from the median top or bottom of a set of letters, each overlap (how
   far round letters pass flat ones) matched to the others when they are
   close, and the stem widths from the 'o' or from a sample of the glyphs.
   (Written from libAGL's ghints.o; its asserts are on the original's
   lines.) */

#include <stddef.h>
#include <assert.h>

typedef struct tsiMemObject tsiMemObject;
typedef struct InputStream InputStream;

extern void tsi_DeAllocMem(tsiMemObject *t, void *p);
extern short ReadInt16(InputStream *t);
extern void util_SortShortArray(short *a, long n);

/* The parts of a glyph (glyph.c) this uses */
typedef struct {
	long reserved[3];
	short contourCount;
	short pointCount;
	short *sp;
	short *ep;
	short *oox;
	short *ooy;
	unsigned char *onCurve;
	long reserved2[2];
	short *componentData;
} GlyphClass;

/* The parts of a font this uses */
typedef struct {
	long reserved[20];
	tsiMemObject *mem;
} sfntClass;

extern GlyphClass *GetGlyphByCharCode(sfntClass *t, unsigned short charCode, char readHints, unsigned short *aw);
extern GlyphClass *GetGlyphByIndex(sfntClass *t, long index, char readHints, unsigned short *aw);
extern void Delete_GlyphClass(GlyphClass *t);
extern long GetNumGlyphs_sfntClass(sfntClass *t);
extern void Purge_cmapMemory(sfntClass *t);

/* An outline, as the autogridder takes it */
typedef struct {
	short contourCount;
	short pointCount;
	short *sp;
	short *ep;
	short *oox;
	short *ooy;
	unsigned char *onCurve;
	long reserved[4];
} ag_ElementType;

extern int ag_AutoFindStems(void *hintHandle, ag_ElementType *elem, int isFigure, int curveType,
							short **xDist, long *xDistCount, short **yDist, long *yDistCount);

#define MAX_AG_HEIGHTS	10
#define MAX_AG_STEMS	12

typedef struct {
	short flat;			/* the height of flat letters */
	short round;		/* and of round ones */
	short overLap;		/* round - flat */
	short reserved;
} ag_HeightType;

typedef struct {
	ag_HeightType heights[MAX_AG_HEIGHTS];
	short xStem[MAX_AG_STEMS];
	short yStem[MAX_AG_STEMS];
} ag_GlobalDataType;

/* The highest point of the glyph */
static short GetYMax(GlyphClass *glyph)
{
	short *ooy = glyph->ooy;
	short max = -32768;
	int ctr, point, start, end;

	for (ctr = 0; ctr < glyph->contourCount; ctr++) {
		start = glyph->sp[ctr];
		end = glyph->ep[ctr];
		if (start < end)
			for (point = start; point <= end; point++)
				if (ooy[point] > max)
					max = ooy[point];
	}
	return max;
}

/* The lowest */
static short GetYMin(GlyphClass *glyph)
{
	short *ooy = glyph->ooy;
	short min = 0x7fff;
	int ctr, point, start, end;

	for (ctr = 0; ctr < glyph->contourCount; ctr++) {
		start = glyph->sp[ctr];
		end = glyph->ep[ctr];
		if (start < end)
			for (point = start; point <= end; point++)
				if (ooy[point] < min)
					min = ooy[point];
	}
	return min;
}

/* (The original's line numbers, which its asserts record) */
#line 69
void ReadGHints(ag_GlobalDataType *gData, InputStream *in)
{
	int i;
	short version;

	version = ReadInt16(in);
	assert(version == 0);
	for (i = 0; i < MAX_AG_HEIGHTS; i++) {
		gData->heights[i].flat = ReadInt16(in);
		gData->heights[i].overLap = ReadInt16(in);
		gData->heights[i].round = gData->heights[i].flat + gData->heights[i].overLap;
	}
	for (i = 0; i < MAX_AG_STEMS; i++) {
		gData->xStem[i] = ReadInt16(in);
		gData->yStem[i] = ReadInt16(in);
	}
}

/* The median top (or bottom) of the letters in str */
static short MedianHeight(sfntClass *font, unsigned char *str, short doMax)
{
	short heights[32];
	unsigned short aw;
	short i, n = 0;
	GlyphClass *glyph;

	for (i = 0; i < 32 && str[i] != 0; i++) {
		glyph = GetGlyphByCharCode(font, str[i], 0, &aw);
		if (glyph->contourCount < 0) {
			unsigned short index = glyph->componentData[1];

			Delete_GlyphClass(glyph);
			glyph = GetGlyphByIndex(font, index, 0, &aw);
		}
		if (glyph->contourCount != 0)
			heights[n++] = doMax ? GetYMax(glyph) : GetYMin(glyph);
		Delete_GlyphClass(glyph);
	}
	if (n == 0)
		return 0;
	util_SortShortArray(heights, n);
	return heights[i >> 1];
}

/* (The original's line numbers) */
#line 154
void ComputeGlobalHints(sfntClass *font, void *hintHandle, ag_GlobalDataType *gData, int sampleAll)
{
	short overLaps[8];
	short median, avg, value, d1, d2;
	int i, j, k, a, b;
	ag_HeightType *h = gData->heights;
	GlyphClass *glyph;
	unsigned short aw;
	ag_ElementType elem;
	short *xDist, *yDist;
	long xCount, yCount;
	int needStems, err;

	h[0].flat = MedianHeight(font, (unsigned char *)"bdhkl", 1);
	h[0].round = MedianHeight(font, (unsigned char *)"f", 1);
	h[1].flat = MedianHeight(font, (unsigned char *)"EFHIL", 1);
	h[1].round = MedianHeight(font, (unsigned char *)"CGOQ", 1);
	h[2].flat = MedianHeight(font, (unsigned char *)"7", 1);
	h[2].round = MedianHeight(font, (unsigned char *)"089", 1);
	h[3].flat = MedianHeight(font, (unsigned char *)"z", 1);
	h[3].round = MedianHeight(font, (unsigned char *)"eco", 1);
	h[4].flat = MedianHeight(font, (unsigned char *)"AFHILTZ", 0);
	h[4].round = MedianHeight(font, (unsigned char *)"CJOSU", 0);
	h[5].flat = MedianHeight(font, (unsigned char *)"r", 0);
	h[5].round = MedianHeight(font, (unsigned char *)"ceos", 0);
	h[6].flat = MedianHeight(font, (unsigned char *)"1247", 0);
	h[6].round = MedianHeight(font, (unsigned char *)"035689", 0);
	h[7].flat = MedianHeight(font, (unsigned char *)"pq", 0);
	h[7].round = MedianHeight(font, (unsigned char *)"g", 0);
	h[8].flat = MedianHeight(font, (unsigned char *)"[]", 1);
	h[8].round = MedianHeight(font, (unsigned char *)"{}()", 1);
	h[9].flat = MedianHeight(font, (unsigned char *)"[]", 0);
	h[9].round = MedianHeight(font, (unsigned char *)"{}()", 0);
	for (i = 0; i < MAX_AG_HEIGHTS; i++)
		h[i].overLap = h[i].round - h[i].flat;

	/* Round tops pass flat ones upwards, and round bottoms downwards */
	if (h[0].overLap < 0) h[0].overLap = 0;
	if (h[1].overLap < 0) h[1].overLap = 0;
	if (h[2].overLap < 0) h[2].overLap = 0;
	if (h[3].overLap < 0) h[3].overLap = 0;
	if (h[8].overLap < 0) h[8].overLap = 0;
	if (h[4].overLap > 0) h[4].overLap = 0;
	if (h[5].overLap > 0) h[5].overLap = 0;
	if (h[6].overLap > 0) h[6].overLap = 0;
	if (h[7].overLap > 0) h[7].overLap = 0;
	if (h[9].overLap > 0) h[9].overLap = 0;

	/* Overlaps near the median, or near the other end's, are set to it */
	overLaps[0] = h[1].overLap;
	overLaps[1] = h[3].overLap;
	overLaps[2] = h[2].overLap;
	overLaps[3] = -h[4].overLap;
	overLaps[4] = -h[5].overLap;
	overLaps[5] = -h[6].overLap;
	overLaps[6] = -h[7].overLap;
	util_SortShortArray(overLaps, 7);
	median = overLaps[3];
	for (j = 0; j < 4; j++) {
		if (j == 0) {
			a = 1;
			b = 4;
		} else if (j == 1) {
			a = 3;
			b = 5;
		} else if (j == 2) {
			a = 2;
			b = 6;
		} else {
			a = 8;
			b = 9;
		}
		avg = (gData->heights[a].overLap - gData->heights[b].overLap + 1) >> 1;
		for (i = 0; i < 2; i++) {
			value = i == 0 ? median : avg;
			d1 = value - gData->heights[a].overLap;
			if (d1 < 0)
				d1 = -d1;
			d2 = gData->heights[b].overLap + value;
			if (d2 < 0)
				d2 = -d2;
			if (d1 <= 2 && d2 <= 2) {
				gData->heights[a].overLap = value;
				gData->heights[b].overLap = -value;
				break;
			}
		}
	}
	{
		short delta = median - h[0].overLap;

		if (delta < 0)
			delta = -delta;
		if (delta <= 2)
			h[0].overLap = median;
	}
	{
		short delta = h[7].overLap + median;

		if (delta < 0)
			delta = -delta;
		if (delta <= 2)
			h[7].overLap = -median;
	}
	for (i = 0; i < MAX_AG_HEIGHTS; i++)
		h[i].round = h[i].flat + h[i].overLap;

	/* The stems: the 'o''s, or the medians of a sample of the glyphs */
	for (i = 0; i < MAX_AG_STEMS; i++) {
		gData->xStem[i] = 0;
		gData->yStem[i] = 0;
	}
	needStems = 1;
	if (!sampleAll) {
		glyph = GetGlyphByCharCode(font, 'o', 0, &aw);
		if (glyph->contourCount > 0) {
			elem.contourCount = glyph->contourCount;
			elem.pointCount = glyph->pointCount;
			elem.sp = glyph->sp;
			elem.ep = glyph->ep;
			elem.oox = glyph->oox;
			elem.ooy = glyph->ooy;
			elem.onCurve = glyph->onCurve;
			elem.reserved[0] = 0;
			elem.reserved[1] = 0;
			err = ag_AutoFindStems(hintHandle, &elem, 0, 2, &xDist, &xCount, &yDist, &yCount);
			assert(err == 0);
			assert(xDist != NULL && yDist != NULL);
			util_SortShortArray(xDist, xCount);
			util_SortShortArray(yDist, yCount);
			gData->xStem[0] = xDist[xCount >> 1];
			gData->yStem[0] = yDist[yCount >> 1];
			tsi_DeAllocMem(font->mem, xDist);
			xDist = NULL;
			tsi_DeAllocMem(font->mem, yDist);
			yDist = NULL;
			needStems = 0;
		}
		Delete_GlyphClass(glyph);
	}
	if (sampleAll || needStems) {
		short xStems[32], yStems[32];
		long numGlyphs = GetNumGlyphs_sfntClass(font);
		j = 0;
		for (i = numGlyphs / 64; i < numGlyphs; i += numGlyphs / 32) {
			k = 0;
			do {
				glyph = GetGlyphByIndex(font, i + k, 0, &aw);
				if (glyph->contourCount > 0) {
					elem.contourCount = glyph->contourCount;
					elem.pointCount = glyph->pointCount;
					elem.sp = glyph->sp;
					elem.ep = glyph->ep;
					elem.oox = glyph->oox;
					elem.ooy = glyph->ooy;
					elem.onCurve = glyph->onCurve;
					elem.reserved[0] = 0;
					elem.reserved[1] = 0;
					err = ag_AutoFindStems(hintHandle, &elem, 0, 2, &xDist, &xCount, &yDist, &yCount);
					assert(err == 0);
					assert(xDist != NULL && yDist != NULL);
					util_SortShortArray(xDist, xCount);
					util_SortShortArray(yDist, yCount);
					xStems[j] = xDist[xCount >> 1];
					yStems[j] = yDist[yCount >> 1];
					assert(j < 32);
					tsi_DeAllocMem(font->mem, xDist);
					xDist = NULL;
					tsi_DeAllocMem(font->mem, yDist);
					yDist = NULL;
					j++;
					k = 999;
				}
				Delete_GlyphClass(glyph);
			} while (k++ < 4);
		}
		util_SortShortArray(xStems, j);
		util_SortShortArray(yStems, j);
		gData->xStem[0] = xStems[j >> 1];
		gData->yStem[0] = yStems[j >> 1];
		{
			short min, max;

			if (xStems[j >> 1] < yStems[j >> 1]) {
				min = xStems[j >> 1];
				max = yStems[j >> 1];
			} else {
				min = yStems[j >> 1];
				max = xStems[j >> 1];
			}
			if (max - min <= 1)
				gData->yStem[0] = gData->xStem[0] = min;
		}
	}
	Purge_cmapMemory(font);
}
