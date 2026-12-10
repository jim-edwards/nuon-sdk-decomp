// HSScan_EdgeList: filling a list of edges. The edges are sorted by their
// first scanline and x; each scanline, the active ones (kept in x order)
// are walked, counting the winding, and the spans inside go to the
// blitter. Curve edges step to their next line as each line runs out.

#include "HSScan_EdgeList.h"
#include "hsExceptions.h"

// The first scanline of the edges, and the one after their last
static void ComputeEdgeListBounds(const polyEdge* edge, int* top, int* bottom)
{
	hsFixed	maxCurveY = 0x80000000;
	int		maxY = -0x8000;
	int		minY = 0x7FFF;

	for (; edge; edge = edge->fNext) {
		if (minY > edge->fFirstY)
			minY = edge->fFirstY;
		if (edge->fCurveCount == 0) {
			if (maxY < edge->fFirstY + edge->fCount)
				maxY = edge->fFirstY + edge->fCount;
		} else if (maxCurveY < edge->fCurveLastY)
			maxCurveY = edge->fCurveLastY;
	}

	int	curveBottom = hsFixedRound(maxCurveY);

	*top = minY;
	if (curveBottom < maxY)
		curveBottom = maxY;
	*bottom = curveBottom;
}

// Whether edge a comes before edge b: by first scanline, then by x
#define EDGE_LESS(a, b)	((a)->fFirstY < (b)->fFirstY || (a)->fFirstY == (b)->fFirstY && (a)->fX < (b)->fX)

polyEdge* PrepareEdgeList(long count, polyEdge edges[])
{
	static polyEdge*	gEdgePtrStorage[64];
	polyEdge*			first = edges;

	if (count > 0) {
		polyEdge**	list;
		int			i;

		if (count > 64)
			list = new polyEdge*[count];
		else
			list = gEdgePtrStorage;
		for (i = 0; i < count; i++)
			list[i] = &edges[i];

		// heap sort, with 1-based indices
		if (count > 1) {
			int	l = count / 2 + 1;
			int	ir = count;

			for (;;) {
				polyEdge*	tmp;

				if (l > 1)
					l--;
				else {
					ir--;
					tmp = list[l - 1];
					list[l - 1] = list[ir];
					list[ir] = tmp;
					if (ir == 1)
						goto sorted;	// (a break here would have gcc move the test to the loop's end)
				}

				int			j = l;
				int			k;
				polyEdge**	child = &list[j - 1];

				while ((k = j << 1) <= ir) {
					polyEdge**	parent = child;

					child = &list[k - 1];
					j = k;
					if (k < ir && EDGE_LESS(child[0], child[1])) {
						j++;
						child++;
					}
					if (!EDGE_LESS(*parent, *child))
						break;
					tmp = *parent;
					*parent = *child;
					*child = tmp;
				}
			}
		sorted:
			;
		}

		for (i = 0; i < count - 1; i++)
			list[i]->fNext = list[i + 1];
		list[count - 1]->fNext = nil;
		first = list[0];
		if (list != gEdgePtrStorage)
			delete[] list;
	}
	return first;
}

static void FillEdgeList_NoClip(int count, polyEdge* list, hsGBlitter* blitter, int windingMask)
{
	int			top, bottom;
	polyEdge	head;

	ComputeEdgeListBounds(list, &top, &bottom);
	head.fNext = list;
	head.fX = -hsScalarMax;

	for (int y = top; y < bottom; ) {
		hsFixed		prevX = -hsScalarMax;
		hsBool		needSort = false;
		polyEdge*	edge = head.fNext;
		polyEdge*	prev = &head;
		int			left = -hsScalarMax;
		int			winding = 0;

		do {
			if (y < edge->fFirstY)
				break;
			if ((winding & windingMask) == 0) {
				left = hsFixedToInt(edge->fX);
				winding += edge->fWinding;
			} else {
				winding += edge->fWinding;
				if ((winding & windingMask) == 0) {
					int	right = hsFixedToInt(edge->fX);

					if (left < right)
						blitter->Blit(y, left, right - left);
				}
			}
			edge->fX += edge->fDX;
			if (--edge->fCount == 0 && (edge->fCurveCount == 0 || !UpdateCurveEdge(edge, nil)))
				prev->fNext = edge->fNext;
			else {
				if (edge->fX < prevX)
					needSort = true;
				prevX = edge->fX;
				prev = edge;
			}
		} while ((edge = edge->fNext) != nil);

		// bubble the active edges back into x order
		hsBool	swapped = needSort;

		while (swapped) {
			polyEdge*	pp = nil;
			polyEdge*	a = &head;
			polyEdge*	b = a->fNext;

			swapped = false;
			while (b != edge)
				if (a->fX > b->fX) {
					a->fNext = b->fNext;
					b->fNext = a;
					pp->fNext = b;
					if (pp->fX > b->fX)
						swapped = true;
					pp = b;
					b = a->fNext;
				} else {
					pp = a;
					a = b;
					b = b->fNext;
				}
		}

		// merge the edges that start on the next scanline in by x
		int	nextY = y + 1;

		if (edge && edge->fFirstY <= nextY) {
			polyEdge*	p = &head;
			polyEdge*	newEdge = edge;
			polyEdge*	active = head.fNext;

			while (active != edge) {
				if (newEdge == nil || newEdge->fFirstY > nextY) {
					p->fNext = active;
					while (active->fNext != edge)
						active = active->fNext;
					active->fNext = newEdge;
					goto merged;
				}
				if (active->fX < newEdge->fX) {
					p->fNext = active;
					active = active->fNext;
				} else {
					p->fNext = newEdge;
					newEdge = newEdge->fNext;
				}
				p = p->fNext;
			}
			p->fNext = newEdge;
		merged:
			;
		}
		y = nextY;
	}
}

static void FillEdgeList_RectClip(int count, polyEdge* list, hsGBlitter* blitter, int windingMask, const hsIntRect* clip)
{
	int			top, bottom;
	polyEdge	head;

	ComputeEdgeListBounds(list, &top, &bottom);

	int	clipTop = clip->fTop;

	if (bottom <= clipTop)
		return;
	if (bottom > clip->fBottom)
		bottom = clip->fBottom;
	head.fNext = list;
	head.fX = -hsScalarMax;

	for (int y = top; y < bottom; ) {
		hsBool		needSort = false;
		polyEdge*	edge = head.fNext;
		polyEdge*	prev = &head;
		int			left = -hsScalarMax;
		int			winding = 0;

		do {
			if (y < edge->fFirstY)
				break;
			if (y >= clipTop)
				if ((winding & windingMask) == 0) {
					left = hsFixedToInt(edge->fX);
					winding += edge->fWinding;
				} else {
					winding += edge->fWinding;
					if ((winding & windingMask) == 0) {
						int	right = hsFixedToInt(edge->fX);

						if (right >= clip->fLeft && left <= clip->fRight) {
							if (left < clip->fLeft)
								left = clip->fLeft;
							if (right > clip->fRight)
								right = clip->fRight;
							if (left < right)
								blitter->Blit(y, left, right - left);
						}
					}
				}
			edge->fX += edge->fDX;
			if (--edge->fCount == 0 && (edge->fCurveCount == 0 || !UpdateCurveEdge(edge, clip)))
				prev->fNext = edge->fNext;
			else {
				if (prev->fX > edge->fX)
					needSort = true;
				prev = edge;
			}
		} while ((edge = edge->fNext) != nil);

		hsBool	swapped = needSort;

		while (swapped) {
			polyEdge*	pp = nil;
			polyEdge*	a = &head;
			polyEdge*	b = a->fNext;

			swapped = false;
			while (b != edge)
				if (a->fX > b->fX) {
					a->fNext = b->fNext;
					b->fNext = a;
					pp->fNext = b;
					if (pp->fX > b->fX)
						swapped = true;
					pp = b;
					b = a->fNext;
				} else {
					pp = a;
					a = b;
					b = b->fNext;
				}
		}

		int	nextY = y + 1;

		if (edge && edge->fFirstY <= nextY) {
			polyEdge*	p = &head;
			polyEdge*	newEdge = edge;
			polyEdge*	active = head.fNext;

			while (active != edge) {
				if (newEdge == nil || newEdge->fFirstY > nextY) {
					p->fNext = active;
					while (active->fNext != edge)
						active = active->fNext;
					active->fNext = newEdge;
					goto merged;
				}
				if (active->fX < newEdge->fX) {
					p->fNext = active;
					active = active->fNext;
				} else {
					p->fNext = newEdge;
					newEdge = newEdge->fNext;
				}
				p = p->fNext;
			}
			p->fNext = newEdge;
		merged:
			;
		}
		y = nextY;
	}
}

static void FillEdgeList_RgnClip(int count, polyEdge* list, hsGBlitter* blitter, int windingMask, const hsScanRegion* clip)
{
	hsIntRect	bounds;
	int			top, bottom;
	polyEdge	head;

	clip->GetRect(&bounds.fLeft, &bounds.fTop, &bounds.fRight, &bounds.fBottom);
	ComputeEdgeListBounds(list, &top, &bottom);

	int	clipTop = bounds.fTop;

	if (bottom <= clipTop)
		return;
	if (bottom > bounds.fBottom)
		bottom = bounds.fBottom;
	head.fNext = list;
	head.fX = -hsScalarMax;

	for (int y = top; y < bottom; ) {
		hsFixed		prevX = -hsScalarMax;
		hsBool		needSort = false;
		polyEdge*	edge = head.fNext;
		polyEdge*	prev = &head;
		Int32		left = -hsScalarMax;
		int			winding = 0;

		do {
			if (y < edge->fFirstY)
				break;
			if (y >= clipTop)
				if ((winding & windingMask) == 0) {
					left = hsFixedToInt(edge->fX);
					winding += edge->fWinding;
				} else {
					winding += edge->fWinding;
					if ((winding & windingMask) == 0) {
						Int32	stopX = hsFixedToInt(edge->fX);
						Int32	right = stopX;

						while (left < stopX && clip->ClipSpan(y, &left, &right)) {
							blitter->Blit(y, left, right - left);
							left = right + 1;
							right = stopX;
						}
					}
				}
			edge->fX += edge->fDX;
			if (--edge->fCount == 0 && (edge->fCurveCount == 0 || !UpdateCurveEdge(edge, &bounds)))
				prev->fNext = edge->fNext;
			else {
				if (edge->fX < prevX)
					needSort = true;
				prevX = edge->fX;
				prev = edge;
			}
		} while ((edge = edge->fNext) != nil);

		hsBool	swapped = needSort;

		while (swapped) {
			polyEdge*	pp = nil;
			polyEdge*	a = &head;
			polyEdge*	b = a->fNext;

			swapped = false;
			while (b != edge)
				if (a->fX > b->fX) {
					a->fNext = b->fNext;
					b->fNext = a;
					pp->fNext = b;
					if (pp->fX > b->fX)
						swapped = true;
					pp = b;
					b = a->fNext;
				} else {
					pp = a;
					a = b;
					b = b->fNext;
				}
		}

		int	nextY = y + 1;

		if (edge && edge->fFirstY <= nextY) {
			polyEdge*	p = &head;
			polyEdge*	newEdge = edge;
			polyEdge*	active = head.fNext;

			while (active != edge) {
				if (newEdge == nil || newEdge->fFirstY > nextY) {
					p->fNext = active;
					while (active->fNext != edge)
						active = active->fNext;
					active->fNext = newEdge;
					goto merged;
				}
				if (active->fX < newEdge->fX) {
					p->fNext = active;
					active = active->fNext;
				} else {
					p->fNext = newEdge;
					newEdge = newEdge->fNext;
				}
				p = p->fNext;
			}
			p->fNext = newEdge;
		merged:
			;
		}
		y = nextY;
	}
}

void FillEdgeList(int count, polyEdge* list, bool winding, const hsScanRegion* clip, hsGBlitter* blitter)
{
	int	windingMask = winding ? -1 : 1;

	if (clip == nil)
		FillEdgeList_NoClip(count, list, blitter, windingMask);
	else if (!clip->IsEmpty()) {
		hsIntRect	r;

		if (clip->GetRect(&r.fLeft, &r.fTop, &r.fRight, &r.fBottom))
			FillEdgeList_RectClip(count, list, blitter, windingMask, &r);
		else
			FillEdgeList_RgnClip(count, list, blitter, windingMask, clip);
	}
}

int UpdateCurveEdge(polyEdge* edge, const hsIntRect* clip)
{
	hsFixed	oldx = edge->fCurveX;
	int		count = edge->fCurveCount;
	hsFixed	oldy = edge->fCurveY;
	int		shift = edge->fCurveShift;
	int		success = 0;

	while (count != 0) {
		hsFixed	newx, newy;

		if (count < 0) {
			if (++count == 0)
				goto last;
			newx = oldx + (edge->fCurveDX >> shift);
			edge->fCurveDX += edge->fCurveDDX >> shift;
			edge->fCurveDDX += edge->fCurveDDDX;
			newy = oldy + (edge->fCurveDY >> shift);
			edge->fCurveDY += edge->fCurveDDY >> shift;
			edge->fCurveDDY += edge->fCurveDDDY;
		} else {
			if (--count == 0)
				goto last;
			newx = oldx + (edge->fCurveDX >> shift);
			edge->fCurveDX += edge->fCurveDDX;
			newy = oldy + (edge->fCurveDY >> shift);
			edge->fCurveDY += edge->fCurveDDY;
		}
		goto make;
	last:
		newx = edge->fCurveLastX;
		newy = edge->fCurveLastY;
	make:
		success = MakePolyEdge(edge, oldx, oldy, newx, newy, edge->fCurveWinding, clip);
		if (success) {
			edge->fCurveX = newx;
			edge->fCurveY = newy;
			break;
		}
		oldx = newx;
		oldy = newy;
	}
	edge->fCurveCount = count;
	return success;
}
