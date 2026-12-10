// HSScan_Hairline: one-pixel-wide lines, rectangle frames and paths.
// Lines are stepped a pixel at a time along their longer axis, written
// straight into 16- and 8-bit bitmaps when the blitter is an opaque color;
// curves are stepped as edges by forward differences.

#include "HSScan_EdgeList.h"
#include "hsCubic.h"
#include "hsExceptions.h"

extern hsBool	hsClipPoint(const hsFixedPoint* inside, const hsFixedRect* r, hsFixedPoint* pt);
extern void		MakeEdgeFromQuad(polyEdge* edge, const hsPoint& a, const hsPoint& b, const hsPoint& c);
extern void		MakeEdgeFromCubic(polyEdge* edge, const hsPoint& a, const hsPoint& b, const hsPoint& c,
								  const hsPoint& d);

void HSScan::HairLine(const hsPoint* p0, const hsPoint* p1, const hsScanRegion* clip, hsGBlitter* blitter)
{
	hsGRectClipBlitter	rectBlitter;
	hsGRgnClipBlitter	rgnBlitter;

	if (clip) {
		hsIntRect	r;
		int			x0 = hsFixedRound(p0->fX);
		int			y0 = hsFixedRound(p0->fY);
		int			x1 = hsFixedRound(p1->fX);
		int			y1 = hsFixedRound(p1->fY);

		if (x0 < x1) {
			r.fLeft = x0 - 1;
			r.fRight = x1 + 1;
		} else {
			r.fLeft = x1 - 1;
			r.fRight = x0 + 1;
		}
		if (y0 < y1) {
			r.fTop = y0 - 1;
			r.fBottom = y1 + 1;
		} else {
			r.fTop = y1 - 1;
			r.fBottom = y0 + 1;
		}
		if (clip->rgn().contains(r))
			clip = nil;
		else {
			hsBool		isRect = clip->GetRect(&r);
			hsFixedRect	fr;
			hsPoint		pts[2];

			fr.fLeft = hsIntToFixed(r.fLeft);
			fr.fTop = hsIntToFixed(r.fTop);
			fr.fRight = hsIntToFixed(r.fRight);
			fr.fBottom = hsIntToFixed(r.fBottom);
			pts[0] = *p0;
			pts[1] = *p1;

			bool	inside0 = hsClipPoint(p1, &fr, &pts[0]);
			bool	inside1 = hsClipPoint(p0, &fr, &pts[1]);

			if ((inside0 | inside1) == false)
				return;
			p0 = &pts[0];
			p1 = &pts[1];
			if (isRect)
				blitter = rectBlitter.set(blitter, clip->rgn().getBounds());
			else
				blitter = rgnBlitter.set(blitter, clip->rgn());
		}
	}

	// (The cases below all leave through done, so the clip blitters are
	// destroyed in one place)
	hsFixed	dx = p1->fX - p0->fX;
	hsFixed	dy = p1->fY - p0->fY;

	if (dx < 0)
		dx = -dx;
	if (dy < 0)
		dy = -dy;

	if (dx == 0) {
		if (dy == 0) {
			int	x = p0->fX >> 16;
			int	y = p0->fY >> 16;

			if (clip == nil || clip->Contains(x, y))
				blitter->Blit(y, x, 1);
		} else {
			Int32	top = hsFixedRound(p0->fY);
			Int32	bottom = hsFixedRound(p1->fY);
			int		x = p0->fX >> 16;

			if (top > bottom)
				hsSwap(top, bottom);
			if (top >= bottom)
				goto done;
			if (clip) {
				hsIntRect	cr;
				hsBool		isRect = clip->GetRect(&cr);

				if (x < cr.fLeft || x >= cr.fRight)
					goto done;
				if (top < cr.fTop)
					top = cr.fTop;
				if (bottom > cr.fBottom)
					bottom = cr.fBottom;
				if (top >= bottom)
					goto done;
				if (isRect == false) {
					for (int y = top; y < bottom; y++) {
						Int32	left = x;
						Int32	right = x + 1;

						if (clip->ClipSpan(y, &left, &right))
							blitter->Blit(y, left, 1);
					}
					goto done;
				}
			}
			blitter->BlitTile(top, x, 1, bottom - top);
		}
	} else if (dy == 0) {
		Int32	left = hsFixedRound(p0->fX);
		Int32	right = hsFixedRound(p1->fX);
		int		y = p0->fY >> 16;

		if (left > right)
			hsSwap(left, right);
		if (left >= right)
			goto done;
		if (clip) {
			hsIntRect	cr;
			hsBool		isRect = clip->GetRect(&cr);

			if (y < cr.fTop || y >= cr.fBottom)
				goto done;
			if (left < cr.fLeft)
				left = cr.fLeft;
			if (right > cr.fRight)
				right = cr.fRight;
			if (left >= right)
				goto done;
			if (isRect == false) {
				Int32	spanLeft = left;
				Int32	spanRight = right;

				while (clip->ClipSpan(y, &spanLeft, &spanRight)) {
					blitter->Blit(y, spanLeft, spanRight - spanLeft);
					if (spanRight + 1 >= right)
						break;
					spanLeft = spanRight + 1;
					spanRight = right;
				}
				goto done;
			}
		}
		blitter->Blit(y, left, right - left);
	} else {
		UInt32		color;
		hsGBitmap*	bm = blitter->JustAnOpaqueColor(&color);

		if (bm) {
			if (bm->GetPixelSize() == 16) {
				if (dx > dy) {
					UInt32	rowBytes = bm->fRowBytes;
					UInt16	c = color;
					UInt8*	image = (UInt8*)bm->fImage;
					hsFixed	x0 = p0->fX, y0 = p0->fY, x1 = p1->fX, y1 = p1->fY;

					if (x0 > x1) {
						hsSwap(x0, x1);
						hsSwap(y0, y1);
					}

					hsFixed	slope = hsFixDiv(y1 - y0, x1 - x0);
					hsFixed	center = (x0 & 0xFFFF0000) + 0x8000;
					int		stop = (x1 + 0xFFFF) >> 16;
					int		x = center >> 16;

					if (x >= stop)
						goto done;

					hsFixed	y = hsFixMul(slope, center - x0) + y0;

					do {
						((UInt16*)(image + (y >> 16) * rowBytes))[x] = c;
						y += slope;
					} while (++x < stop);
				} else {
					UInt16	c = color;
					UInt32	rowBytes = bm->fRowBytes;
					UInt8*	image = (UInt8*)bm->fImage;
					hsFixed	x0 = p0->fX, y0 = p0->fY, x1 = p1->fX, y1 = p1->fY;

					if (y0 > y1) {
						hsSwap(x0, x1);
						hsSwap(y0, y1);
					}

					hsFixed	slope = hsFixDiv(x1 - x0, y1 - y0);
					hsFixed	center = (y0 & 0xFFFF0000) + 0x8000;
					int		stop = (y1 + 0xFFFF) >> 16;
					int		y = center >> 16;

					if (y >= stop)
						goto done;

					hsFixed	x = hsFixMul(slope, center - y0) + x0;
					UInt16*	row = (UInt16*)(image + y * rowBytes);

					do {
						row[x >> 16] = c;
						row = (UInt16*)((UInt8*)row + rowBytes);
						x += slope;
					} while (++y < stop);
				}
			} else if (bm->GetPixelSize() == 8) {
				if (dx > dy) {
					UInt32	rowBytes = bm->fRowBytes;
					UInt8	c = color;
					UInt8*	image = (UInt8*)bm->fImage;
					hsFixed	x0 = p0->fX, y0 = p0->fY, x1 = p1->fX, y1 = p1->fY;

					if (x0 > x1) {
						hsSwap(x0, x1);
						hsSwap(y0, y1);
					}

					hsFixed	slope = hsFixDiv(y1 - y0, x1 - x0);
					hsFixed	center = (x0 & 0xFFFF0000) + 0x8000;
					int		stop = (x1 + 0xFFFF) >> 16;
					int		x = center >> 16;

					if (x >= stop)
						goto done;

					hsFixed	y = hsFixMul(slope, center - x0) + y0;

					do {
						(image + (y >> 16) * rowBytes)[x] = c;
						y += slope;
					} while (++x < stop);
				} else {
					UInt8	c = color;
					UInt32	rowBytes = bm->fRowBytes;
					UInt8*	image = (UInt8*)bm->fImage;
					hsFixed	x0 = p0->fX, y0 = p0->fY, x1 = p1->fX, y1 = p1->fY;

					if (y0 > y1) {
						hsSwap(x0, x1);
						hsSwap(y0, y1);
					}

					hsFixed	slope = hsFixDiv(x1 - x0, y1 - y0);
					hsFixed	center = (y0 & 0xFFFF0000) + 0x8000;
					int		stop = (y1 + 0xFFFF) >> 16;
					int		y = center >> 16;

					if (y >= stop)
						goto done;

					hsFixed	x = hsFixMul(slope, center - y0) + x0;
					UInt8*	row = image + y * rowBytes;

					do {
						row[x >> 16] = c;
						row += rowBytes;
						x += slope;
					} while (++y < stop);
				}
			}
		} else if (dx > dy) {
			hsFixed	x0 = p0->fX, y0 = p0->fY, x1 = p1->fX, y1 = p1->fY;

			if (x0 > x1) {
				hsSwap(x0, x1);
				hsSwap(y0, y1);
			}

			hsFixed	slope = hsFixDiv(y1 - y0, x1 - x0);
			hsFixed	center = (x0 & 0xFFFF0000) + 0x8000;
			int		stop = (x1 + 0xFFFF) >> 16;
			int		x = center >> 16;

			if (x >= stop)
				goto done;

			hsFixed	y = hsFixMul(slope, center - x0) + y0;

			do {
				blitter->Blit(y >> 16, x, 1);
				y += slope;
			} while (++x < stop);
		} else {
			hsFixed	x0 = p0->fX, y0 = p0->fY, x1 = p1->fX, y1 = p1->fY;

			if (y0 > y1) {
				hsSwap(x0, x1);
				hsSwap(y0, y1);
			}

			hsFixed	slope = hsFixDiv(x1 - x0, y1 - y0);
			hsFixed	center = (y0 & 0xFFFF0000) + 0x8000;
			int		stop = (y1 + 0xFFFF) >> 16;
			int		y = center >> 16;

			if (y >= stop)
				goto done;

			hsFixed	x = hsFixMul(slope, center - y0) + x0;

			do {
				blitter->Blit(y, x >> 16, 1);
				x += slope;
			} while (++y < stop);
		}
	}
done:
	;
}

void HSScan::HairRect(const hsRect* rect, const hsScanRegion* clip, hsGBlitter* blitter)
{
	int	left = (Int16)hsFixedToInt(rect->fLeft);
	int	top = (Int16)hsFixedToInt(rect->fTop);
	int	right = (Int16)hsFixedToInt(rect->fRight) + 1;
	int	bottom = (Int16)hsFixedToInt(rect->fBottom) + 1;
	int	width = right - left;

	if (width <= 0)
		return;

	int	height = bottom - top;

	if (height <= 0)
		return;

	int		clipLeft, clipTop, clipRight, clipBottom;
	hsBool	isRect;

	if (clip) {
		if (clip->IsEmpty())
			return;
		clipLeft = clip->rgn().getBounds().fLeft;
		clipTop = clip->rgn().getBounds().fTop;
		clipRight = clip->rgn().getBounds().fRight;
		clipBottom = clip->rgn().getBounds().fBottom;
		isRect = clip->IsRect();
		if (isRect && clipLeft <= left && clipTop <= top && clipRight >= right && clipBottom >= bottom)
			clip = nil;
		else if (clipLeft >= right || clipTop >= bottom || clipRight <= left || clipBottom <= top)
			return;
	}

	if (clip == nil) {
		blitter->Blit(top, left, width);
		if (height > 1) {
			blitter->Blit(bottom - 1, left, width);
			if (height > 2) {
				right -= 1;
				if (right == left)
					blitter->BlitTile(top + 1, left, 1, bottom - 1 - (top + 1));
				else {
					blitter->BlitTile(top + 1, left, 1, bottom - 1 - (top + 1));
					blitter->BlitTile(top + 1, right, 1, bottom - 1 - (top + 1));
				}
			}
		}
	} else if (isRect) {
		if (top >= clipTop && top < clipBottom) {
			int	l = left, r = right;

			if (l < clipLeft)
				l = clipLeft;
			if (r > clipRight)
				r = clipRight;
			blitter->Blit(top, l, r - l);
		}
		if (height > 1) {
			int	y = bottom - 1;

			if (y >= clipTop && y < clipBottom) {
				int	l = left, r = right;

				if (l < clipLeft)
					l = clipLeft;
				if (r > clipRight)
					r = clipRight;
				blitter->Blit(y, l, r - l);
			}
			if (height > 2) {
				int	y0 = top + 1;
				int	l = left;

				right -= 1;
				if (y0 < clipTop)
					y0 = clipTop;
				if (y > clipBottom)
					y = clipBottom;
				if (y0 >= y)
					return;
				if (right >= clipRight)
					right = left;
				if (left < clipLeft) {
					if (right == left)
						return;
					l = right;
				}
				if (right == l)
					blitter->BlitTile(y0, right, 1, y - y0);
				else {
					blitter->BlitTile(y0, l, 1, y - y0);
					blitter->BlitTile(y0, right, 1, y - y0);
				}
			}
		}
	} else {
		Int32	spanLeft = left;
		Int32	spanRight = right;

		while (clip->ClipSpan(top, &spanLeft, &spanRight)) {
			blitter->Blit(top, spanLeft, spanRight - spanLeft);
			if (spanRight + 1 >= right)
				break;
			spanLeft = spanRight + 1;
			spanRight = right;
		}
		if (height > 1) {
			int		y = bottom - 1;
			Int32	spanLeft = left;
			Int32	spanRight = right;

			while (clip->ClipSpan(y, &spanLeft, &spanRight)) {
				blitter->Blit(y, spanLeft, spanRight - spanLeft);
				if (spanRight + 1 >= right)
					break;
				spanLeft = spanRight + 1;
				spanRight = right;
			}
			if (height > 2) {
				hsScanRegion_RectBlit(clip, left, top + 1, left + 1, y, blitter);
				if (right - 1 != left)
					hsScanRegion_RectBlit(clip, right - 1, top + 1, right, y, blitter);
			}
		}
	}
}

// Draws the lines of a quad edge
static void Hair_QuadEdge(polyEdge* edge, const hsScanRegion* clip, hsGBlitter* blitter)
{
	int		count = edge->fCurveCount;
	hsFixed	x = edge->fCurveX;
	hsFixed	y = edge->fCurveY;
	int		shift = edge->fCurveShift;
	hsPoint	p0, p1;

	do {
		p0.Set(x, y);
		if (count > 1) {
			hsFixed	dx = edge->fCurveDX;

			edge->fCurveDX = dx + (edge->fCurveDDX >> shift);
			x += dx >> shift;
			p1.fX = x;

			hsFixed	dy = edge->fCurveDY;

			edge->fCurveDY = dy + (edge->fCurveDDY >> shift);
			y += dy >> shift;
			p1.fY = y;
		} else {
			p1.fX = edge->fCurveLastX;
			p1.fY = edge->fCurveLastY;
		}
		HSScan::HairLine(&p0, &p1, clip, blitter);
	} while (--count);
}

// Draws the lines of a cubic edge (whose count is negative)
static void Hair_CubicEdge(polyEdge* edge, const hsScanRegion* clip, hsGBlitter* blitter)
{
	int		count = edge->fCurveCount;
	hsFixed	x = edge->fCurveX;
	hsFixed	y = edge->fCurveY;
	int		shift = edge->fCurveShift;
	hsPoint	p0, p1;

	do {
		p0.Set(x, y);
		if (count < -1) {
			hsFixed	dx = edge->fCurveDX;

			edge->fCurveDX = dx + (edge->fCurveDDX >> shift);
			x += dx >> shift;
			edge->fCurveDDX += edge->fCurveDDDX;

			hsFixed	dy = edge->fCurveDY;

			edge->fCurveDY = dy + (edge->fCurveDDY >> shift);
			y += dy >> shift;
			edge->fCurveDDY += edge->fCurveDDDY;
			p1.Set(x, y);
		} else {
			p1.fX = edge->fCurveLastX;
			p1.fY = edge->fCurveLastY;
		}
		HSScan::HairLine(&p0, &p1, clip, blitter);
	} while (++count);
}

void HSScan::HairPath(const hsPath* path, const hsScanRegion* clip, hsGBlitter* blitter)
{
	hsThrowIfNilParam(path);
	hsThrowIfNilParam(blitter);

	if (clip && clip->IsEmpty())
		return;

	hsPoint			pts[4];
	hsPoint			tmp[8];
	polyEdge		edge;
	hsPathIterator	iter(path, false);
	hsPath::Verb	verb;

	while ((verb = iter.Next(pts)) != hsPath::kDone_PathVerb) {
		if (verb == hsPath::kLineTo_PathVerb)
			HSScan::HairLine(&pts[0], &pts[1], clip, blitter);
		else if (verb == hsPath::kQuadTo_PathVerb) {
			if (hsQuad::DivideYMax(pts, tmp) == false)
				MakeEdgeFromQuad(&edge, pts[0], pts[1], pts[2]);
			else {
				MakeEdgeFromQuad(&edge, pts[0], tmp[0], tmp[1]);
				Hair_QuadEdge(&edge, clip, blitter);
				MakeEdgeFromQuad(&edge, tmp[1], tmp[2], pts[2]);
			}
			Hair_QuadEdge(&edge, clip, blitter);
		} else if (verb == hsPath::kCurveTo_PathVerb) {
			int	splits = hsCubic::DivideYMax(pts, tmp);

			if (splits == 0)
				MakeEdgeFromCubic(&edge, pts[0], pts[1], pts[2], pts[3]);
			else {
				MakeEdgeFromCubic(&edge, pts[0], tmp[0], tmp[1], tmp[2]);
				Hair_CubicEdge(&edge, clip, blitter);
				if (splits == 1)
					MakeEdgeFromCubic(&edge, tmp[2], tmp[3], tmp[4], pts[3]);
				else {
					MakeEdgeFromCubic(&edge, tmp[2], tmp[3], tmp[4], tmp[5]);
					Hair_CubicEdge(&edge, clip, blitter);
					MakeEdgeFromCubic(&edge, tmp[5], tmp[6], tmp[7], pts[3]);
				}
			}
			Hair_CubicEdge(&edge, clip, blitter);
		}
	}
}
