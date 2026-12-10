// HSScan_Path: filling a path. Its lines become polyEdges, and its curves,
// split where they turn in y, curve edges that step down them by forward
// differences; HSScan_EdgeList fills them. Also the default HSScanHandler,
// which reports a shape's device bounds.

#include "HSScan_EdgeList.h"
#include "hsCubic.h"
#include "hsGMaskFilter.h"
#include "hsTemplates.h"
#include "hsExceptions.h"

// A coordinate rounded to 1/256 of a pixel
#define SnapToSubPixel(value)	(((value) + 0x80) & ~0xFF)

int MakePolyEdge(polyEdge* edge, hsFixed x0, hsFixed y0, hsFixed x1, hsFixed y1, int winding, const hsIntRect* clip)
{
	y0 = SnapToSubPixel(y0);
	y1 = SnapToSubPixel(y1);

	Int32	top = hsFixedRound(y0);
	Int32	bottom = hsFixedRound(y1);

	if (top == bottom)
		return false;

	x0 = SnapToSubPixel(x0);
	x1 = SnapToSubPixel(x1);
	if (top > bottom) {
		hsSwap(top, bottom);
		winding = -winding;
		hsSwap(x0, x1);
		hsSwap(y0, y1);
	}
	if (clip) {
		Int32	clipTop = clip->fTop;
		Int32	clipBottom = clip->fBottom;

		if (top < clipTop || bottom > clipBottom) {
			if (top >= clipBottom || bottom <= clipTop)
				return false;
			if (top < clipTop)
				top = clipTop;
			if (bottom > clipBottom)
				bottom = clipBottom;
		}
	}

	hsFixed	slope = hsFixDiv(x1 - x0, y1 - y0);
	hsFixed	x = hsFixMul(hsIntToFixed(top) + 0x8000 - y0, slope) + x0;

	edge->fDX = slope;
	edge->fFirstY = top;
	edge->fCount = bottom - top;
	edge->fX = x + 0x8000;
	edge->fWinding = winding;
	return true;
}

template <class T> static void Swap(T& a, T& b)
{
	T	tmp = a;

	a = b;
	b = tmp;
}

// The number of lines (as a power of 2) to step a curve by, from how far
// it bends
static inline int CurveShift(int dist)
{
	int	shift;

	if (dist <= 1)
		shift = 1;
	else if (dist <= 3)
		shift = 2;
	else if (dist <= 15)
		shift = 3;
	else if (dist <= 63)
		shift = 4;
	else
		shift = 5;
	return shift;
}

void MakeEdgeFromQuad(polyEdge* edge, const hsPoint& a, const hsPoint& b, const hsPoint& c)
{
	const hsPoint*	p0 = &a;
	const hsPoint*	p2 = &c;

	edge->fCurveWinding = 1;
	if (p0->fY > p2->fY) {
		Swap(p0, p2);
		edge->fCurveWinding = -1;
	}

	hsFixed	x0 = p0->fX, y0 = p0->fY;
	hsFixed	x1 = b.fX, y1 = b.fY;
	hsFixed	x2 = p2->fX, y2 = p2->fY;
	hsFixed	dx = (x1 << 1) - x0 - x2;
	hsFixed	dy = (y1 << 1) - y0 - y2;

	if (dx < 0)
		dx = -dx;
	if (dy < 0)
		dy = -dy;

	int	shift = CurveShift((dx >= dy ? dx : dy) + 0x20000 >> 18);

	hsFixed	A = x0 - (x1 << 1) + x2;
	hsFixed	B = y0 - (y1 << 1) + y2;

	edge->fCurveDX = (A >> shift) + ((x1 - x0) << 1);
	edge->fCurveDDX = A >> (shift - 1);
	edge->fCurveDY = (B >> shift) + ((y1 - y0) << 1);
	edge->fCurveDDY = B >> (shift - 1);
	edge->fCurveShift = shift;
	edge->fCurveX = x0;
	edge->fCurveY = y0;
	edge->fCurveCount = 1 << shift;
	edge->fCurveLastX = p2->fX;
	edge->fCurveLastY = p2->fY;
}

void MakeEdgeFromCubic(polyEdge* edge, const hsPoint& a, const hsPoint& b, const hsPoint& c, const hsPoint& d)
{
	const hsPoint*	p0 = &a;
	const hsPoint*	p1 = &b;
	const hsPoint*	p2 = &c;
	const hsPoint*	p3 = &d;

	edge->fCurveWinding = 1;
	if (p0->fY > p3->fY) {
		Swap(p0, p3);
		Swap(p1, p2);
		edge->fCurveWinding = -1;
	}

	hsFixed	x0 = p0->fX, y0 = p0->fY;
	hsFixed	x1 = p1->fX, y1 = p1->fY;
	hsFixed	x2 = p2->fX, y2 = p2->fY;
	hsFixed	x3 = p3->fX, y3 = p3->fY;

	// how far the control points are from the chord, as areas
	int	dist2 = hsFixedToInt(x0 - x2) * hsFixedToInt(y3 - y2) - hsFixedToInt(x3 - x2) * hsFixedToInt(y0 - y2);
	int	dist = hsFixedToInt(x0 - x1) * hsFixedToInt(y3 - y1) - hsFixedToInt(x3 - x1) * hsFixedToInt(y0 - y1);

	if (dist < 0)
		dist = -dist;
	if (dist2 < 0)
		dist2 = -dist2;
	if (dist < dist2)
		dist = dist2;

	int	shift = CurveShift(dist);

	hsFixed	C = x0 - x1 - x1 + x2;
	hsFixed	D = x3 - x0 + 3 * (x1 - x2);
	hsFixed	D3 = D >> (shift - 1);

	edge->fCurveDX = (D3 + 6 * C >> shift + 1) + 3 * (x1 - x0);
	edge->fCurveDDX = 3 * D3 + 6 * C;
	edge->fCurveDDDX = 3 * D3;

	C = y0 - y1 - y1 + y2;
	D = y3 - y0 + 3 * (y1 - y2);
	D3 = D >> (shift - 1);

	edge->fCurveDY = (D3 + 6 * C >> shift + 1) + 3 * (y1 - y0);
	edge->fCurveDDY = 3 * D3 + 6 * C;
	edge->fCurveDDDY = 3 * D3;
	edge->fCurveShift = shift;
	edge->fCurveX = x0;
	edge->fCurveY = y0;
	edge->fCurveCount = -(1 << shift);
	edge->fCurveLastX = p3->fX;
	edge->fCurveLastY = p3->fY;
}

// The path's edges, clipped to clip's top and bottom; a curve entirely
// left or right of clip becomes a line
static polyEdge* MakeEdgeListFromPath(const hsPath* path, UInt32* count, const hsIntRect* clip)
{
	hsPathIterator	iter(path, true);
	hsPoint			pts[4];
	hsPath::Verb	verb;
	UInt32			n = 0;

	while ((verb = iter.Next(nil)) != hsPath::kDone_PathVerb)
		if (verb == hsPath::kLineTo_PathVerb)
			n += 1;
		else if (verb == hsPath::kQuadTo_PathVerb)
			n += 2;
		else if (verb == hsPath::kCurveTo_PathVerb)
			n += 3;

	polyEdge*	edges = new polyEdge[n];
	polyEdge*	edge = edges;
	hsFixed		left, right, bottom;

	if (clip) {
		left = hsIntToFixed(clip->fLeft - 1);
		right = hsIntToFixed(clip->fRight + 1);
		bottom = hsIntToFixed(clip->fBottom + 1);
	} else
		left = right = bottom = 0;

	iter.Reset(path, true);
	while ((verb = iter.Next(pts)) != hsPath::kDone_PathVerb) {
		hsPoint	tmp[8];

		if (verb == hsPath::kLineTo_PathVerb) {
			if (MakePolyEdge(edge, pts[0].fX, pts[0].fY, pts[1].fX, pts[1].fY, 1, clip)) {
				edge->fCurveCount = 0;
				edge++;
			}
		} else if (verb == hsPath::kQuadTo_PathVerb) {
			if (clip) {
				if (pts[0].fY <= 100 && pts[1].fY <= 100 && pts[2].fY <= 100)
					continue;
				if (pts[0].fY >= bottom && pts[1].fY >= bottom && pts[2].fY >= bottom)
					continue;
			}
			if (clip && (pts[0].fX <= left && pts[1].fX <= left && pts[2].fX <= left ||
						pts[0].fX >= right && pts[1].fX >= right && pts[2].fX >= right)) {
				if (MakePolyEdge(edge, pts[0].fX, pts[0].fY, pts[2].fX, pts[2].fY, 1, clip)) {
					edge->fCurveCount = 0;
					edge++;
				}
			} else if (hsQuad::DivideYMax(pts, tmp)) {
				MakeEdgeFromQuad(edge, pts[0], tmp[0], tmp[1]);
				edge += UpdateCurveEdge(edge, clip);
				MakeEdgeFromQuad(edge, tmp[1], tmp[2], pts[2]);
				edge += UpdateCurveEdge(edge, clip);
			} else {
				MakeEdgeFromQuad(edge, pts[0], pts[1], pts[2]);
				edge += UpdateCurveEdge(edge, clip);
			}
		} else if (verb == hsPath::kCurveTo_PathVerb) {
			if (clip) {
				if (pts[0].fY <= 100 && pts[1].fY <= 100 && pts[2].fY <= 100 && pts[3].fY <= 100)
					continue;
				if (pts[0].fY >= bottom && pts[1].fY >= bottom && pts[2].fY >= bottom && pts[3].fY >= bottom)
					continue;
			}
			if (clip && (pts[0].fX <= left && pts[1].fX <= left && pts[2].fX <= left && pts[3].fX <= left ||
						pts[0].fX >= right && pts[1].fX >= right && pts[2].fX >= right && pts[3].fX >= right)) {
				if (MakePolyEdge(edge, pts[0].fX, pts[0].fY, pts[3].fX, pts[3].fY, 1, clip)) {
					edge->fCurveCount = 0;
					edge++;
				}
			} else {
				int	splits = hsCubic::DivideYMax(pts, tmp);

				if (splits == 0) {
					MakeEdgeFromCubic(edge, pts[0], pts[1], pts[2], pts[3]);
					edge += UpdateCurveEdge(edge, clip);
				} else {
					MakeEdgeFromCubic(edge, pts[0], tmp[0], tmp[1], tmp[2]);
					edge += UpdateCurveEdge(edge, clip);
					if (splits == 1) {
						MakeEdgeFromCubic(edge, tmp[2], tmp[3], tmp[4], pts[3]);
						edge += UpdateCurveEdge(edge, clip);
					} else {
						MakeEdgeFromCubic(edge, tmp[2], tmp[3], tmp[4], tmp[5]);
						edge += UpdateCurveEdge(edge, clip);
						MakeEdgeFromCubic(edge, tmp[5], tmp[6], tmp[7], pts[3]);
						edge += UpdateCurveEdge(edge, clip);
					}
				}
			}
		}
	}
	*count = edge - edges;
	return edges;
}

// The clip, unless it holds all of the path; its bounds go in clipRect
static const hsScanRegion* CheckClip(const hsPath* path, const hsScanRegion* clip, hsIntRect* clipRect)
{
	hsFixedRect	r;
	hsIntRect	ir;

	path->GetBounds(&r, false);
	r.Round(&ir);
	clip->GetRect(clipRect);
	// (hsScanRegion's Contains for a rectangle always says no)
	if (clip->Contains(&ir))
		return nil;
	return clip;
}

void HSScan::FillPath(const hsPath* path, const hsScanRegion* clip, hsGBlitter* blitter)
{
	hsThrowIfNilParam(path);
	hsThrowIfNilParam(blitter);
	if (path->IsEmpty() || clip && clip->IsEmpty())
		return;

	hsIntRect			clipRect;
	const hsIntRect*	rect = nil;

	if (clip && (clip = CheckClip(path, clip, &clipRect)) != nil)
		rect = &clipRect;

	UInt32					count;
	hsTempArray<polyEdge>	edges(MakeEdgeListFromPath(path, &count, rect));

	if (count) {
		polyEdge*	list = PrepareEdgeList(count, edges);

		FillEdgeList(count, list, path->IsWindingFill(), clip, blitter);
	}
}

hsBool HSScanHandler::HandleIntRect(const hsIntRect*, const hsScanRegion* clip)
{
	return false;
}

static hsBool RoundAndFilter(HSScanHandler* handler, const hsRect* r, const hsMatrix* matrix,
								const hsScanRegion* clip, hsGMaskFilter* filter, hsBool hairline)
{
	hsIntRect	ir;

	r->RoundOut(&ir);
	if (filter)
		filter->FilterBounds(matrix, &ir);
	if (hairline) {
		ir.fRight += 1;
		ir.fBottom += 1;
	}
	return handler->HandleIntRect(&ir, clip);
}

hsBool HSScanHandler::HandleRect(const hsRect* r, const hsMatrix* matrix, const hsScanRegion* clip,
									hsGMaskFilter* filter, hsBool hairline)
{
	return RoundAndFilter(this, r, matrix, clip, filter, hairline);
}

hsBool HSScanHandler::HandlePath(const hsPath* path, const hsMatrix* matrix, const hsScanRegion* clip,
									hsGMaskFilter* filter, hsBool hairline)
{
	hsRect	bounds;

	path->GetBounds(&bounds, true);
	return RoundAndFilter(this, &bounds, matrix, clip, filter, hairline);
}
