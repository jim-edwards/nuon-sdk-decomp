// HSScan_EdgeList.h: the edges the scan converter fills paths with
// (HSScan_EdgeList.cpp, HSScan_Path.cpp, HSScan_Hairline.cpp). The SDK
// doesn't ship this header; it is written from libAGL's objects.

#ifndef HSScan_EdgeList_DEFINED
#define HSScan_EdgeList_DEFINED

#include "HSScan.h"

// A line from one scanline to another, or the current line of a quadratic
// or cubic curve, stepped by forward differences
struct polyEdge {
	polyEdge*	fNext;
	int			fWinding;		// +1 or -1
	hsFixed		fX;				// at the center of the current scanline
	hsFixed		fDX;			// per scanline
	Int16		fFirstY;
	Int16		fCount;			// scanlines left

	hsFixed		fCurveX, fCurveY;		// the end of the current line
	hsFixed		fCurveDX, fCurveDY;		// and the differences for the next
	hsFixed		fCurveDDX, fCurveDDY;
	hsFixed		fCurveDDDX, fCurveDDDY;	// (cubics only)
	int			fCurveShift;
	hsFixed		fCurveLastX, fCurveLastY;
	Int16		fCurveCount;	// lines left: > 0 for a quadratic, < 0 for a cubic
	Int16		fCurveWinding;
};

// Sorts count edges by their first scanline and x, links them, and returns
// the first
polyEdge*	PrepareEdgeList(long count, polyEdge edges[]);

// Fills the sorted edges, by the nonzero winding rule or the even-odd one
void		FillEdgeList(int count, polyEdge* list, bool winding, const hsScanRegion* clip, hsGBlitter* blitter);

// Makes edge the line from (x0, y0) to (x1, y1), within clip's top and
// bottom; returns false if the line crosses no scanline center there
int			MakePolyEdge(polyEdge* edge, hsFixed x0, hsFixed y0, hsFixed x1, hsFixed y1,
							int winding, const hsIntRect* clip);

// Steps a curve edge to its next line that crosses a scanline center;
// returns false if the curve has none left
int			UpdateCurveEdge(polyEdge* edge, const hsIntRect* clip);

#endif
