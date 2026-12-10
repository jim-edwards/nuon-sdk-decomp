/* glyph: T2K's glyphs, outlines of contours of on- and off-curve points
   in font units, with the two phantom points for the left side bearing
   and advance width at the end. They are read from T2K's own compressed
   format, or built a point at a time. (Written from libAGL's glyph.o;
   its asserts are on the original's lines.) */

#include <stddef.h>
#include <setjmp.h>
#include <assert.h>

typedef struct { long stamp1, numPointers, maxPointers; void **base; jmp_buf env; } tsiMemObject; /* (its start) */

extern void *tsi_AllocMem(tsiMemObject *t, size_t size);
extern void *tsi_ReAllocMem(tsiMemObject *t, void *p, size_t size);
extern void tsi_DeAllocMem(tsiMemObject *t, void *p);

typedef void (*PF_READ_TO_RAM)(void *id, unsigned char *dataOut, unsigned long offset, long numBytes);

typedef struct {
	unsigned char *privateBase;
	PF_READ_TO_RAM ReadToRamFunc;
	void *nonRamID;
	unsigned char tmp_ch;
	unsigned long pos, maxPos;
	unsigned long posZero;
	char constructorType;
	tsiMemObject *mem;
	unsigned long bitBuffer;
	long bitCount;
} InputStream;

extern short ReadInt16(InputStream *t);
extern unsigned long ReadUnsignedNumber(InputStream *t);

/* An unsigned byte, without the check of the stream's end */
#define READ_UNSIGNED_BYTE(t) ((t)->privateBase != NULL ? (t)->privateBase[(t)->pos++] : \
	((t)->ReadToRamFunc((t)->nonRamID, &(t)->tmp_ch, (t)->pos++, 1), (t)->tmp_ch))

typedef struct {
	tsiMemObject *mem;
	short curveType;		/* 2 for quadratic */
	short contourCountMax;		/* the room in sp and ep */
	long pointCountMax;		/* the room in oox, ooy and onCurve, less the phantom points */
	short contourCount;		/* < 0 for a composite glyph */
	short pointCount;
	short *sp;			/* each contour's first point */
	short *ep;			/* and last */
	short *oox;
	short *ooy;
	unsigned char *onCurve;
	void *reserved36, *reserved40;
	short *componentData;		/* a composite glyph's components, as in a TrueType glyph */
	long componentSize;
	long componentSizeMax;
	void *reserved56, *reserved60;
	short xmin;			/* the outline's least x, the left side bearing */
	short reserved66;
	void *reserved68;
} GlyphClass;

/* A component's flags, as in TrueType */
#define ARG_1_AND_2_ARE_WORDS	0x0001
#define WE_HAVE_A_SCALE		0x0008
#define MORE_COMPONENTS		0x0020
#define WE_HAVE_AN_X_AND_Y_SCALE	0x0040
#define WE_HAVE_A_TWO_BY_TWO	0x0080

/* Reads a point's offset from the one before, in one to four bytes: two
   bits of quadrant and a number from which the offset's size is decoded,
   or after a zero, the offset itself in two 16-bit numbers. The low bit of
   x is the point's off-curve flag; returns whether it's on the curve */
int ReadDeltaXYValue(InputStream *in, short *dxPtr, short *dyPtr)
{
	unsigned long value;
	int quadrant;
	int dx, dy, x, y;

	value = READ_UNSIGNED_BYTE(in);
	value = (value << 8) | READ_UNSIGNED_BYTE(in);
	quadrant = value >> 14;
	value &= 0x3fff;
	if (value < 2200) {
		if (value == 0 && quadrant <= 1) {
			short sx, sy;

			sx = READ_UNSIGNED_BYTE(in);
			sx <<= 8;
			sx |= READ_UNSIGNED_BYTE(in);
			sy = READ_UNSIGNED_BYTE(in);
			sy <<= 8;
			sy |= READ_UNSIGNED_BYTE(in);
			*dxPtr = sx;
			*dyPtr = sy;
			return quadrant == 0;
		}
		dx = value;
		dy = 0;
	} else if (value < 12604) {
		value -= 2200;
		dx = value / 102 + 1;
		dy = value % 102 + 1;
	} else if (value < 14652) {
		value -= 12604;
		value = (value << 8) | READ_UNSIGNED_BYTE(in);
		dx = value / 724 + 1;
		dy = value % 724 + 1;
	} else {
		value -= 14652;
		value = (value << 8) | READ_UNSIGNED_BYTE(in);
		value = (value << 8) | READ_UNSIGNED_BYTE(in);
		dx = value / 10650;
		dy = value % 10650;
	}

	x = y = 0;
	switch (quadrant) {
	case 0:
		x = dx;
		y = dy;
		break;
	case 1:
		x = -dy;
		y = dx;
		break;
	case 2:
		x = -dx;
		y = -dy;
		break;
	case 3:
		x = dy;
		y = -dx;
		break;
	}
	*dxPtr = x >> 1;
	*dyPtr = y;
	return 1 - (x & 1);
}

void TEST_T2K_GLYPH(void)
{
}

/* Makes room for n contours */
static void glyph_AllocContours(GlyphClass *t, short n)
{
	short i, *sp, *ep;

	if (t->contourCountMax < n) {
		t->contourCountMax = n;
		sp = (short *)tsi_AllocMem(t->mem, n * 2 * sizeof(short));
		ep = sp + n;
		for (i = 0; i < t->contourCount; i++) {
			sp[i] = t->sp[i];
			ep[i] = t->ep[i];
		}
		tsi_DeAllocMem(t->mem, t->sp);
		t->sp = sp;
		t->ep = ep;
	}
}

/* Ends the contour at the last point added, dropping that point if it
   repeats the contour's first */
void glyph_CloseContour(GlyphClass *t)
{
	short i, start;

	glyph_AllocContours(t, t->contourCount + 2);
	if (t->pointCount <= 0)
		t->ep[t->contourCount] = 0;
	else
		t->ep[t->contourCount] = t->pointCount - 1;
	t->contourCount++;
	for (start = 0, i = 0; i < t->contourCount; i++) {
		t->sp[i] = start;
		start = t->ep[i] + 1;
	}
	if (t->pointCount > 0) {
		short first = t->sp[t->contourCount - 1];
		short last = t->ep[t->contourCount - 1];

		if (t->oox[first] == t->oox[last] && t->ooy[first] == t->ooy[last] &&
			t->onCurve[first] == t->onCurve[last]) {
			t->pointCount--;
			t->ep[t->contourCount - 1] = t->pointCount - 1;
		}
	}
}

/* Adds a point to the contour, making room for half as many again (and 32)
   when it's full */
void glyph_AddPoint(GlyphClass *t, long x, long y, char onCurveBit)
{
	int i;

	if (t->pointCount >= t->pointCountMax) {
		short *oox, *ooy;
		unsigned char *onCurve;
		int n;

		t->pointCountMax = t->pointCountMax + (t->pointCountMax >> 1) + 32;
		oox = (short *)tsi_AllocMem(t->mem, (t->pointCountMax + 2) * (sizeof(short) * 2 + sizeof(char)));
		ooy = &oox[t->pointCountMax + 2];
		onCurve = (unsigned char *)&ooy[t->pointCountMax + 2];
		n = t->pointCount + 2;
		for (i = 0; i < n; i++) {
			oox[i] = t->oox[i];
			ooy[i] = t->ooy[i];
			onCurve[i] = t->onCurve[i];
		}
		tsi_DeAllocMem(t->mem, t->oox);
		t->oox = oox;
		t->ooy = ooy;
		t->onCurve = onCurve;
	}
	i = t->pointCount;
	t->oox[i] = x;
	t->ooy[i] = y;
	t->onCurve[i] = onCurveBit;
	t->pointCount = i + 1;
}

/* Starts a line at (x, y), unless the last point is already there */
void glyph_StartLine(GlyphClass *t, long x, long y)
{
	int last = t->pointCount - 1;

	if (last < 0 || t->oox[last] != x || t->ooy[last] != y)
		glyph_AddPoint(t, x, y, 1);
}

/* An empty glyph with its phantom points: no contours, and aw wide */
GlyphClass *New_EmptyGlyph(tsiMemObject *mem, short lsb, unsigned short aw)
{
	GlyphClass *t = (GlyphClass *)tsi_AllocMem(mem, sizeof(GlyphClass));
	short *oox, *ooy;
	unsigned char *onCurve;

	t->mem = mem;
	t->ep = NULL;
	t->sp = NULL;
	t->reserved56 = NULL;
	t->componentData = NULL;
	t->reserved40 = NULL;
	t->reserved36 = NULL;
	t->curveType = 2;
	t->contourCountMax = 0;
	t->pointCountMax = 0;
	t->componentSizeMax = 0;
	t->contourCount = 0;
	t->xmin = 0;
	t->reserved66 = 0;
	t->reserved68 = NULL;
	t->componentSize = 0;
	t->reserved60 = NULL;
	t->reserved56 = NULL;

	oox = (short *)tsi_AllocMem(t->mem, 2 * (sizeof(short) * 2 + sizeof(char)));
	ooy = oox + 2;
	onCurve = (unsigned char *)(ooy + 2);
	ooy[0] = 0;
	oox[0] = 0;
	ooy[1] = 0;
	oox[1] = oox[0] + aw;
	t->oox = oox;
	t->ooy = ooy;
	t->onCurve = onCurve;
	t->pointCount = 0;
	return t;
}

/* (The original's line numbers, which its asserts record) */
#line 413
/* Reads a glyph in T2K's format: its contours' ends and its points, each
   from the one before, or a composite glyph's components. The outline is
   moved to put its least x at lsb, and the phantom points added. */
GlyphClass *New_GlyphClassT2K(tsiMemObject *mem, InputStream *in, char readHints, short lsb, unsigned short aw)
{
	GlyphClass *t = (GlyphClass *)tsi_AllocMem(mem, sizeof(GlyphClass));
	long i;
	short pointCount;
	short *oox = NULL, *ooy = NULL;
	unsigned char *onCurve = NULL;

	t->mem = mem;
	t->ep = NULL;
	t->sp = NULL;
	pointCount = 0;
	t->reserved56 = NULL;
	t->componentData = NULL;
	t->reserved40 = NULL;
	t->reserved36 = NULL;
	t->curveType = 2;
	t->contourCountMax = 0;
	t->pointCountMax = 0;
	t->contourCount = ReadInt16(in);
	t->xmin = 0;
	t->reserved66 = 0;
	t->reserved68 = NULL;
	t->componentSize = 0;
	t->reserved60 = NULL;
	t->reserved56 = NULL;

	if (t->contourCount < 0) {
		short *componentData;
		short flags, glyphIndex;

		t->componentSizeMax = 1024;
		componentData = (short *)tsi_AllocMem(t->mem, t->componentSizeMax * sizeof(short));
		i = 0;
		do {
			if (i >= t->componentSizeMax - 10) {
				t->componentSizeMax += t->componentSizeMax / 2;
				componentData = (short *)tsi_ReAllocMem(t->mem, componentData, t->componentSizeMax * sizeof(short));
				assert(componentData != NULL);
			}

			flags = ReadInt16(in);
			componentData[i++] = flags;

			glyphIndex = ReadInt16(in);
			assert(glyphIndex >= 0);
			componentData[i++] = glyphIndex;
			if (flags & ARG_1_AND_2_ARE_WORDS) {
				componentData[i++] = ReadInt16(in);
				componentData[i++] = ReadInt16(in);
			} else
				componentData[i++] = ReadInt16(in);
			if (flags & WE_HAVE_A_SCALE)
				componentData[i++] = ReadInt16(in);
			else if (flags & WE_HAVE_AN_X_AND_Y_SCALE) {
				componentData[i++] = ReadInt16(in);
				componentData[i++] = ReadInt16(in);
			} else if (flags & WE_HAVE_A_TWO_BY_TWO) {
				componentData[i++] = ReadInt16(in);
				componentData[i++] = ReadInt16(in);
				componentData[i++] = ReadInt16(in);
				componentData[i++] = ReadInt16(in);
			}
		} while (flags & MORE_COMPONENTS);
		t->reserved60 = NULL;
		oox = (short *)tsi_AllocMem(t->mem, (pointCount + 2) * sizeof(short) * 2);
		t->componentData = componentData;
		t->componentSize = i;
		ooy = oox + pointCount + 2;
	} else if (t->contourCount > 0) {
		short x, y, dx, dy;

		t->sp = (short *)tsi_AllocMem(t->mem, t->contourCount * 2 * sizeof(short));
		t->ep = t->sp + t->contourCount;
		for (i = 0; i < t->contourCount; i++) {
			t->sp[i] = pointCount;
			t->ep[i] = pointCount + ReadUnsignedNumber(in);
			pointCount = t->ep[i] + 1;
		}
		t->reserved60 = NULL;
		oox = (short *)tsi_AllocMem(t->mem, (pointCount + 2) * (sizeof(short) * 2 + sizeof(char)));
		t->contourCountMax = t->contourCount;
		t->pointCountMax = pointCount;
		ooy = oox + pointCount + 2;
		onCurve = (unsigned char *)(ooy + pointCount + 2);
		x = y = 0;
		t->xmin = 0x7fff;
		for (i = 0; i < pointCount; i++) {
			onCurve[i] = ReadDeltaXYValue(in, &dx, &dy);
			x += dx;
			y += dy;
			if (x < t->xmin)
				t->xmin = x;
			oox[i] = x;
			ooy[i] = y;
		}
		if (t->xmin != lsb) {
			short delta = t->xmin - lsb;

			for (i = 0; i < pointCount; i++)
				oox[i] -= delta;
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
