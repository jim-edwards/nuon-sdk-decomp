// HSScan_Quadralateral: filling a quadrilateral. Its four edges are
// turned into lists of left and right edges, which are walked down the
// scanlines together, the spans between them going to the blitter.

#include "HSScan.h"
#include "hsExceptions.h"

struct cheapPolyEdge {
	hsFixed	fX;			// at the center of the edge's first scanline
	hsFixed	fDX;		// per scanline
	int		fFirstY;
	int		fCount;		// of scanlines
};

// The edge's scanlines within clip's top and bottom, or false if there
// are none
static inline hsBool ClipEdge(cheapPolyEdge* edge, const hsIntRect* clip)
{
	int	top = edge->fFirstY;
	int	bottom = top + edge->fCount;

	if (top < clip->fTop) {
		edge->fX += edge->fDX * (clip->fTop - top);
		top = clip->fTop;
	}
	if (bottom > clip->fBottom)
		bottom = clip->fBottom;
	if (top < bottom) {
		edge->fFirstY = top;
		edge->fCount = bottom - top;
		return true;
	}
	return false;
}

// The edges of the quadrilateral pts that cross a scanline's center (and
// clip, if there is one); returns their count
static int MakeCheapPolyEdgeList(const hsPoint pts[4], cheapPolyEdge edges[], const hsIntRect* clip)
{
	cheapPolyEdge*	edge = edges;
	hsFixed			x0 = pts[0].fX;
	hsFixed			y0 = pts[0].fY;

	for (int i = 1; i <= 4; i++) {
		hsFixed	x1 = pts[i & 3].fX;
		hsFixed	y1 = pts[i & 3].fY;
		int		top = hsFixedRound(y0);
		int		bottom = hsFixedRound(y1);

		if (top != bottom) {
			hsFixed	slope = hsFixDiv(x1 - x0, y1 - y0);

			edge->fDX = slope;
			if (top < bottom) {
				edge->fFirstY = top;
				edge->fCount = bottom - top;
				edge->fX = x0 + hsFixMul(hsIntToFixed(top) + 0x8000 - y0, slope);
			} else {
				edge->fFirstY = bottom;
				edge->fCount = top - bottom;
				edge->fX = x1 + hsFixMul(hsIntToFixed(bottom) + 0x8000 - y1, slope);
			}
			edge->fX += 0x8000;
			if (clip == nil || ClipEdge(edge, clip))
				edge++;
		}
		x0 = x1;
		y0 = y1;
	}
	return edge - edges;
}

void HSScan::FillQuad(const hsPoint quad[], const hsScanRegion* clip, hsGBlitter* blitter)
{
	cheapPolyEdge	edges[4];
	cheapPolyEdge	*leftList[3], *rightList[3];
	hsBool			isRect = false;

	if (clip) {
		hsFixedRect	r;
		hsIntRect	ir;

		r.Set(4, quad);
		r.Round(&ir);
		// (hsScanRegion's Contains for a rectangle always says no)
		if (clip->Contains(&ir))
			clip = nil;
	}

	hsIntRect	clipRect;

	if (clip)
		isRect = clip->GetRect(&clipRect);

	int	count = MakeCheapPolyEdgeList(quad, edges, clip ? &clipRect : nil);

	if (count <= 1)
		return;

	cheapPolyEdge*	list[4] = { &edges[0], &edges[1], &edges[2], &edges[3] };
	cheapPolyEdge**	left = leftList;
	cheapPolyEdge**	right = rightList;
	int				i, j;

	// sort the edges by their first scanline
	for (i = 0; i < count - 1; i++)
		for (j = count - 1; j > i; j--)
			if (list[j]->fFirstY < list[j - 1]->fFirstY) {
				cheapPolyEdge*	tmp = list[j];

				list[j] = list[j - 1];
				list[j - 1] = tmp;
			}

	// the first two start together, the left one to the left
	cheapPolyEdge*	a = list[0];
	cheapPolyEdge*	b = list[1];
	cheapPolyEdge**	l = left;
	cheapPolyEdge**	r = right;

	if (a->fX == b->fX && a->fDX < b->fDX || a->fX < b->fX) {
		*l++ = a;
		*r++ = b;
	} else {
		*l++ = b;
		*r++ = a;
	}
	// a third edge goes on the side that ends first; a third and fourth
	// go left and right by x
	if (count > 2) {
		int	leftCount = l[-1]->fCount;
		int	rightCount = r[-1]->fCount;

		if (count == 3) {
			if (leftCount < rightCount)
				*l++ = list[2];
			else
				*r++ = list[2];
		} else {
			a = list[2];
			b = list[3];
			if (a->fX < b->fX) {
				*l++ = a;
				*r++ = b;
			} else {
				*l++ = b;
				*r++ = a;
			}
		}
	}
	*l = nil;
	*r = nil;

	int	y = list[0]->fFirstY;

	if (clip == nil)
		for (;;) {
			cheapPolyEdge*	L = *left;
			cheapPolyEdge*	R = *right;
			int				yy = y;
			int				n = L->fCount <= R->fCount ? L->fCount : R->fCount;

			L->fCount -= n;
			R->fCount -= n;

			int		stop = y + n;
			hsFixed	ldx = L->fDX, rdx = R->fDX;
			hsFixed	lx = L->fX, rx = R->fX;

			do {
				int	x = hsFixedToInt(lx);
				int	width = hsFixedToInt(rx) - x;

				if (width > 0)
					blitter->Blit(yy, x, width);
				lx += ldx;
				rx += rdx;
			} while (++yy < stop);
			L->fX = lx;
			R->fX = rx;
			y = stop;
			if ((*left)->fCount == 0 && *++left == nil)
				break;
			if ((*right)->fCount == 0)
				right++;
		}
	else if (isRect)
		for (;;) {
			const hsIntRect*	bounds = &clipRect;
			cheapPolyEdge*	L = *left;
			cheapPolyEdge*	R = *right;
			int				yy = y;
			int				n = L->fCount <= R->fCount ? L->fCount : R->fCount;

			L->fCount -= n;
			R->fCount -= n;

			int		stop = y + n;
			hsFixed	ldx = L->fDX, rdx = R->fDX;
			hsFixed	lx = L->fX, rx = R->fX;

			do {
				int	x = hsFixedToInt(lx);
				int	xr = hsFixedToInt(rx);

				if (x < bounds->fLeft)
					x = bounds->fLeft;
				if (xr > bounds->fRight)
					xr = bounds->fRight;

				int	width = xr - x;

				if (width > 0)
					blitter->Blit(yy, x, width);
				lx += ldx;
				rx += rdx;
			} while (++yy < stop);
			L->fX = lx;
			R->fX = rx;
			y = stop;
			if ((*left)->fCount == 0 && *++left == nil)
				break;
			if ((*right)->fCount == 0)
				right++;
		}
	else
		for (;;) {
			cheapPolyEdge*	L = *left;
			cheapPolyEdge*	R = *right;
			int				yy = y;
			int				n = L->fCount <= R->fCount ? L->fCount : R->fCount;

			L->fCount -= n;
			R->fCount -= n;

			int		stop = y + n;
			hsFixed	ldx = L->fDX, rdx = R->fDX;
			hsFixed	lx = L->fX, rx = R->fX;

			do {
				Int32	x = hsFixedToInt(lx);
				Int32	stopX = hsFixedToInt(rx);
				Int32	xr = stopX;

				while (x < xr && clip->ClipSpan(yy, &x, &xr)) {
					blitter->Blit(yy, x, xr - x);
					x = xr + 1;
					xr = stopX;
				}
				lx += ldx;
				rx += rdx;
			} while (++yy < stop);
			L->fX = lx;
			R->fX = rx;
			y = stop;
			if ((*left)->fCount == 0 && *++left == nil)
				break;
			if ((*right)->fCount == 0)
				right++;
		}
}
