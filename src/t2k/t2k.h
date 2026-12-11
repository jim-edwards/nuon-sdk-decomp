/* t2k.h: T2K's classes and the functions t2k.c calls, from the debugging
   information of libAGL's members built with -g (t2k.o, truetype.o,
   t1.o). The SDK doesn't have T2K's headers. */

#ifndef t2k_DEFINED
#define t2k_DEFINED

#include "autogrid.h"

typedef long F16Dot16;

extern void tsi_Error(tsiMemObject *t, int errcode);
extern void tsi_EmergencyShutDown(tsiMemObject *t);

typedef void (*PF_READ_TO_RAM)();

typedef struct {
	unsigned char *privateBase;
	PF_READ_TO_RAM ReadToRamFunc;
	void *nonRamID;
	unsigned char tmp_ch;
	unsigned long pos;
	unsigned long maxPos;
	unsigned long posZero;
	char constructorType;
	tsiMemObject *mem;
	unsigned long bitBufferIn;
	unsigned long bitCountIn;
} InputStream;

typedef struct {
	unsigned char *base;
	unsigned long maxPos;
	unsigned long pos;
	unsigned long maxLength;
	tsiMemObject *mem;
	unsigned long bitBufferOut;
	unsigned long bitCountOut;
} OutputStream;

typedef struct {
	unsigned long leftRightIndex;
	short value;
} kernPair0Struct;

typedef struct {
	tsiMemObject *mem;
	unsigned short nPairs;
	unsigned short searchRange;
	unsigned short entrySelector;
	unsigned short rangeShift;
	kernPair0Struct *pairs;
} kernSubTable0Data;

typedef struct {
	tsiMemObject *mem;
	unsigned short version;
	long length;
	unsigned short coverage;
	void *data;
} kernSubTable;

typedef struct {
	tsiMemObject *mem;
	unsigned short version;
	long nTables;
	kernSubTable **table;
} kernClass;

typedef struct {
	tsiMemObject *mem;
	long tag;
	long checkSum;
	long offset;
	long length;
} sfnt_DirectoryEntry;

typedef struct {
	tsiMemObject *mem;
	int version;
	short numOffsets;
	short searchRange;
	short entrySelector;
	short rangeShift;
	sfnt_DirectoryEntry **table;
} sfnt_OffsetTable;

typedef struct {
	unsigned short platformID;
	unsigned short specificID;
	unsigned long offset;
} sfnt_platformEntry;

typedef struct {
	tsiMemObject *mem;
	short version;
	short numEncodingTables;
	sfnt_platformEntry **platform;
	unsigned char *cmapData;
	long length;
	short preferedEncodingTable;
	unsigned short preferedFormat;
	unsigned short figIndex[10];
} cmapClass;

typedef struct {
	tsiMemObject *mem;
	unsigned long version;
	unsigned long directoryCount;
	unsigned long *tableOffsets;
} ttcfClass;

typedef struct {
	tsiMemObject *mem;
	long version;
	long fontRevision;
	long checkSumAdjustment;
	long magicNumber;
	short flags;
	short unitsPerEm;
	long created_bc;
	long created_ad;
	long modified_bc;
	long modified_ad;
	short xMin;
	short yMin;
	short xMax;
	short yMax;
	short macStyle;
	short lowestRecPPEM;
	short fontDirectionHint;
	short indexToLocFormat;
	short glyphDataFormat;
} headClass;

typedef struct {
	tsiMemObject *mem;
	long version;
	short Ascender;
	short Descender;
	short LineGap;
	unsigned short advanceWidthMax;
	short minLeftSideBearing;
	short minRightSideBearing;
	short xMaxExtent;
	short caretSlopeRise;
	short caretSlopeRun;
	short reserved1;
	short reserved2;
	short reserved3;
	short reserved4;
	short reserved5;
	short metricDataFormat;
	unsigned short numberOfHMetrics;
} hheaClass;

typedef struct {
	tsiMemObject *mem;
	long numGlyphs;
	long numberOfHMetrics;
	short *lsb;
	unsigned short *aw;
} hmtxClass;

typedef struct {
	tsiMemObject *mem;
	long version;
	short numGlyphs;
	short maxPoints;
	short maxContours;
	short maxCompositePoints;
	short maxCompositeContours;
	short maxElements;
	short maxTwilightPoints;
	short maxStorage;
	short maxFunctionDefs;
	short maxInstructionDefs;
	short maxStackElements;
	short maxSizeOfInstructions;
	short maxComponentElements;
	short maxComponentDepth;
} maxpClass;

typedef struct {
	tsiMemObject *mem;
	long *offsets;
	int n;
	short indexToLocFormat;
} locaClass;

typedef struct {
	tsiMemObject *mem;
	short curveType;		/* 2 for quadratic, 3 for cubic */
	short contourCountMax;
	long pointCountMax;
	short contourCount;		/* < 0 for a composite glyph */
	short pointCount;
	short *sp;
	short *ep;
	short *oox;
	short *ooy;
	unsigned char *onCurve;
	long *x;
	long *y;
	short *componentData;		/* a composite glyph's components */
	long componentSize;
	long componentSizeMax;
	unsigned char *hintFragment;
	long hintLength;
	short xmin;
	short ymin;
	short xmax;
	short ymax;
} GlyphClass;

typedef struct {
	tsiMemObject *mem;
} SHAPETClass;

typedef struct {
	tsiMemObject *mem;
	unsigned char *dataInPtr;
	unsigned char *decryptedData;
	long dataLen;
	long eexecGO;
	long charstringsGO;
	long x;
	long y;
	long flexOn;
	long flexCount;
	short lenIV;
	unsigned char *encoding;
	short NumCharStrings;
	unsigned short *charCode;
	unsigned short *adobeCode;
	unsigned char **charData;
	short numSubrs;
	unsigned char **subrsData;
	short gNumStackValues;
	long gStackValues[32];
	int numMasters;
	int numAxes;
	long WeightVector[16];
	GlyphClass *glyph;
	hmtxClass *hmtx;
	long lsbx;
	long lsby;
	long awx;
	long awy;
	long upem;
	long maxPointCount;
	long ascent;
	long descent;
	long lineGap;
	long advanceWidthMax;
	long italicAngle;
	long m00;
	long m01;
	long m10;
	long m11;
} T1Class;

typedef void (*StyleFuncPtr)();
typedef void (*StyleMetricsFuncPtr)();

typedef struct {
	sfnt_OffsetTable *offsetTable0;
	T1Class *T1;
	ttcfClass *ttcf;
	headClass *head;
	maxpClass *maxp;
	locaClass *loca;
	hheaClass *hhea;
	hmtxClass *hmtx;
	cmapClass *cmap;
	kernClass *kern;
	unsigned short preferedPlatformID;
	unsigned short preferedPlatformSpecificID;
	void *globalHintsCache;
	StyleFuncPtr StyleFunc;
	StyleMetricsFuncPtr StyleMetricsFunc;
	long params[4];
	InputStream *in;
	OutputStream *out;
	tsiMemObject *mem;
	void *model;
} sfntClass;

typedef struct {
	StyleFuncPtr StyleFunc;
	StyleMetricsFuncPtr StyleMetricsFunc;
	long params[4];
} T2K_AlgStyleDescriptor;

typedef struct {
	long t00, t01;
	long t10, t11;
} T2K_TRANS_MATRIX;

#define T2K_CACHE_SIZE	149

typedef struct {
	long stamp1;
	tsiMemObject *mem;
	long t00, t01, t10, t11;
	int is_Identity;
	long xAscender, yAscender;
	long xDescender, yDescender;
	long xLineGap, yLineGap;
	long xMaxLinearAdvanceWidth, yMaxLinearAdvanceWidth;
	long numGlyphs;
	long caretDx, caretDy;
	GlyphClass *glyph;		/* the last glyph rendered */
	long xAdvanceWidth16Dot16, yAdvanceWidth16Dot16;
	long xLinearAdvanceWidth16Dot16, yLinearAdvanceWidth16Dot16;
	long width, height;		/* its bitmap */
	long fTop26Dot6, fLeft26Dot6;
	long rowBytes;
	unsigned char *baseAddr;
	long xPixelsPerEm, yPixelsPerEm;
	long xPixelsPerEm16Dot16, yPixelsPerEm16Dot16;
	long xMul, yMul;		/* font units to 16.16 pixels */
	long ag_xPixelsPerEm, ag_yPixelsPerEm;	/* the autogridder's scale */
	char xWeightIsOne;
	sfntClass *font;
	void *hintHandle;
	unsigned long tag[T2K_CACHE_SIZE];	/* T2K_MeasureTextInX's cache */
	short kernAndAdvanceWidth[T2K_CACHE_SIZE];
	short kern[T2K_CACHE_SIZE];
	long stamp2;
} T2K;

typedef struct {
	unsigned short charCode;
	unsigned short glyphIndex;
	long AdvanceWidth16Dot16[2];
	long LinearAdvanceWidth16Dot16[2];
	long Corner[2];
	long Dimension[2];
} T2KCharInfo;

typedef struct {
	long BestAdvanceWidth16Dot16[2];
} T2KLayout;

/* The scan converter, t2ksc.c */
typedef struct {
	long left, right, top, bottom;
	long fTop26Dot6, fLeft26Dot6;
	long rowBytes;
	unsigned char *baseAddr;
	long *xEdge;
	long *yEdge;
	char *edgeData;
	long numEdges;
	long maxEdges;
	short gMul;
	short *startPoint;
	short *endPoint;
	short numberOfContours;
	long *x;
	long *y;
	char *onCurve;
	tsiMemObject *mem;
} tsiScanConv;

extern tsiScanConv *tsi_NewScanConv(tsiMemObject *mem, short numberOfContours, short *startPtr, short *endPtr,
	long *xPtr, long *yPtr, char *onCurvePtr, char greyScaleLevel, char curveType);
extern void MakeBits(tsiScanConv *t, char greyScaleLevel, char xWeightIsOne, char omitBitMap);
extern void tsi_DeleteScanConv(tsiScanConv *t);

/* util.c */
extern F16Dot16 util_FixMul(F16Dot16 a, F16Dot16 b);
extern F16Dot16 util_FixDiv(F16Dot16 a, F16Dot16 b);
extern F16Dot16 util_EuclidianDistance(F16Dot16 dx, F16Dot16 dy);

/* t2kstrm.c */
extern void Delete_InputStream(InputStream *t, int *errCode);

/* ghints.c */
extern void ReadGHints(ag_GlobalDataType *gData, InputStream *in);
extern void ComputeGlobalHints(sfntClass *font, void *hintHandle, ag_GlobalDataType *gData, int sampleAll);

/* glyph.c */
extern void Delete_GlyphClass(GlyphClass *t);

/* truetype.c */
extern short GetMaxPoints(sfntClass *t);
extern short GetUPEM(sfntClass *t);
extern long GetNumGlyphs_sfntClass(sfntClass *t);
extern InputStream *GetStreamForTable(sfntClass *t, long tag);
extern void GetLineSpacing(sfntClass *font, short *Ascender, short *Descender, short *LineGap, unsigned short *maxAW, long *caretDx, long *caretDy);
extern GlyphClass *GetGlyphByIndex(sfntClass *t, long index, char readHints, unsigned short *aw);
extern GlyphClass *GetGlyphByCharCode(sfntClass *t, long charCode, char readHints, unsigned short *aw);
extern int IsFigure(sfntClass *t, unsigned short gIndex);
extern unsigned short GetSfntClassGlyphIndex(sfntClass *t, unsigned short charCode);
extern void GetSfntClassKernValue(sfntClass *t, unsigned short leftGIndex, unsigned short rightGIndex, short *xKern, short *yKern);
extern void Add_GlyphClass(GlyphClass **tPtr, GlyphClass *addMe, unsigned short flags, long arg1, long arg2);

/* autogrid.c */
extern int ag_HintInit(tsiMemObject *mem, int maxPointCount, short unitsPerEm, ag_HintHandleType *hintHandle);
extern int ag_HintEnd(ag_HintHandleType hintHandle);
extern int ag_SetHintInfo(ag_HintHandleType hintHandle, ag_GlobalDataType *gDataIn, int fontType);
extern int ag_SetScale(ag_HintHandleType hintHandle, long xPixelsPerEm, long yPixelsPerEm, char *xWeightIsOne);
extern int ag_AutoGridOutline(ag_HintHandleType hintHandle, ag_ElementType *elem, short isFigure, short curveType, short grayScale);

#endif
