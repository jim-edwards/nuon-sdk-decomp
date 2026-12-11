/* autogrid.h: T2K's auto-hinter, autogrid.c, and the strategy that drives
   it, hstrat97.c. The SDK doesn't have T2K's headers; these declarations
   are from the debugging information of libAGL's autogrid.o and
   hstrat97.o, which were built with -g. */

#ifndef autogrid_DEFINED
#define autogrid_DEFINED

#include <stddef.h>
#include <setjmp.h>

typedef struct {
	unsigned long stamp1;
	long numPointers;
	long maxPointers;
	void **base;
	jmp_buf env;
	unsigned long state;
	unsigned long stamp2;
} tsiMemObject;

extern void *tsi_AllocMem(tsiMemObject *t, size_t size);
extern void tsi_DeAllocMem(tsiMemObject *t, void *p);

typedef struct {
	short flat;
	short round;
	short overLap;
} ag_HeightType;

typedef int ag_FontCategory;

typedef struct {
	ag_HeightType heights[10];
	short xWeight[12];
	short yWeight[12];
} ag_GlobalDataType;

typedef struct {
	unsigned short maxZones;
	unsigned short maxTwilightPoints;
	unsigned short maxStorage;
	unsigned short maxFunctionDefs;
	unsigned short maxInstructionDefs;
	unsigned short maxStackElements;
	unsigned short maxSizeOfInstructions;
} ag_HintMaxInfoType;

typedef struct {
	short contourCount;
	short pointCount;
	short *sp;
	short *ep;
	short *oox;
	short *ooy;
	unsigned char *onCurve;
	long *x;
	long *y;
	long advanceWidth26Dot6;
	long advanceWidthInt;
} ag_ElementType;

typedef void *ag_HintHandleType;

typedef struct {
	unsigned char type;
	unsigned char direction;
	unsigned char forwardTo;
	unsigned char priority;
	short from;
	short to;
} tp_LinkType;

typedef struct {
	unsigned long magic0xA5A0F5A5;
	short numberOfContours;
	short *startPoint;
	short *endPoint;
	unsigned char *onCurve;
	short *oox;
	short *ooy;
	short isFigure;
	short *nextPt;
	short *prevPt;
	short *searchPoints;
	unsigned short *flags;
	short *realX;
	short *realY;
	short *forwardAngleOrthogonalPair;
	short *backwardAngleOrthogonalPair;
	short *pointToLineMap;
	long *cos_f;
	long *sin_f;
	long *cos_b;
	long *sin_b;
	int linkCount;
	int maxLinks;
	tp_LinkType *links;
	long cvt[96];
	short ocvt[96];
	short unitsPerEm;
	long xPixelsPerEm;
	long yPixelsPerEm;
	int fontType;
	int maxPointCount;
	ag_GlobalDataType gData;
	ag_HintMaxInfoType maxInfo;
	long *ox;
	long *oy;
	unsigned char *f;
	long ttCodeBaseMaxLength;
	unsigned char *ttCodeBase;
	unsigned char *ttcode;
	long ttDataBaseMaxElements;
	short *ttDataBase;
	short *ttdata;
	long hintFragmentMaxLength;
	unsigned char *hintFragment;
	long hintFragmentLength;
	short RP0;
	short RP1;
	short RP2;
	long storage[16];
	short inX;
	short inY;
	char cvtHasBeenSetUp;
	char hintInfoHasBeenSetUp;
	tsiMemObject *mem;
	int strat98;
	unsigned long magic0x0FA55AF0;
} ag_DataType;

short ag_Height(ag_DataType *hData, int pt);
void ag_LINK(ag_DataType *hData, ag_ElementType *elem, short *ooz, short doX, short doY, short minDist, short round, char c1, char c2, int from, int to);
void ag_ADJUST(ag_DataType *hData, ag_ElementType *elem, short doX, short doY, short anchor, short from, short to);
void ag_ADJUSTSPACING(ag_DataType *hData, ag_ElementType *elem, long lsbPoint, long minPoint, long maxPoint, long rsbPoint);
void ag_INIT_STORE(ag_DataType *hData);
void AG_CHECK_AND_TWEAK(ag_DataType *hData, ag_ElementType *elem, short doX, short cvtNumber, short ptA);
void ag_ASSURE_AT_LEAST_EQUAL(ag_DataType *hData, ag_ElementType *elem, short doX, short prev, short point);
void ag_ASSURE_AT_MOST_EQUAL(ag_DataType *hData, ag_ElementType *elem, short doX, short prev, short point);
void ag_ASSURE_AT_MOST_EQUAL2(ag_DataType *hData, ag_ElementType *elem, short doX, short prev, short point1, short point2);
void ag_SVTCA_X(ag_DataType *hData);
void ag_SVTCA_Y(ag_DataType *hData);
void ag_MDRPX(ag_DataType *hData, ag_ElementType *elem, short cvtNumber, short move, short minDist, short round, char c1, char c2, int ptA, int ptB);
void ag_MDRPY(ag_DataType *hData, ag_ElementType *elem, short cvtNumber, short move, short minDist, short round, char c1, char c2, int ptA, int ptB);
void ag_MDAPX(ag_DataType *hData, ag_ElementType *elem, short round, int point);
void ag_MDAPY(ag_DataType *hData, ag_ElementType *elem, short round, int point);
void ag_MIAPX(ag_DataType *hData, ag_ElementType *elem, short round, int point, short cvtNumber);
void ag_MIAPY(ag_DataType *hData, ag_ElementType *elem, short round, int point, short cvtNumber);
void ag_IPPointX(ag_DataType *hData, ag_ElementType *elem, int A, int B, int C);
void ag_IPPointY(ag_DataType *hData, ag_ElementType *elem, int A, int B, int C);
void ag_XSmooth(ag_DataType *hData, ag_ElementType *elem);
void ag_YSmooth(ag_DataType *hData, ag_ElementType *elem);
short ag_GetXMaxCvtVal(ag_DataType *hData);
short ag_GetYMaxCvtVal(ag_DataType *hData);

int ag_DoGlyphProgram97(ag_ElementType *elem, ag_DataType *hData);

#endif
