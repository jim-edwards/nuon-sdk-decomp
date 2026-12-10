// hsClipLine: pulling the end of a line that's outside a rectangle back
// along the line, towards its other end, inside, to the rectangle's edge.

#include "hsRect.h"
#include "hsFixedTypes.h"

// How far back from pt towards inside (as a fraction, *t) one edge needs:
// p, e and in are pt's, the edge's and inside's coordinate across it.
#define CLIP_EDGE(p, e, in)					\
	do {							\
		hsFixed d = (p) - (e);				\
		hsFixed dd = (p) - (in);			\
		if (d < 0) {					\
			d = -d;					\
			dd = -dd;				\
		}						\
		if (d < dd) {					\
			hsFixed f = hsFixDiv(d, dd);		\
			if (t < f)				\
				t = f;				\
		}						\
		clipped = true;					\
	} while (0)

// Moves pt, outside r, back towards inside, within it, onto r's edge.
// False if it can't (the two are on the same side of r).
hsBool hsClipPoint(const hsFixedPoint* inside, const hsFixedRect* r,
		   hsFixedPoint* pt)
{
	hsFixed	t = -1;
	hsBool	clipped = false;

	if (pt->fX < r->fLeft)
		CLIP_EDGE(pt->fX, r->fLeft, inside->fX);
	if (pt->fY < r->fTop)
		CLIP_EDGE(pt->fY, r->fTop, inside->fY);
	if (pt->fX > r->fRight)
		CLIP_EDGE(pt->fX, r->fRight, inside->fX);
	if (pt->fY > r->fBottom)
		CLIP_EDGE(pt->fY, r->fBottom, inside->fY);
	if (!clipped)
		return true;
	if (t >= 0) {
		pt->fX += hsFixMul(inside->fX - pt->fX, t);
		pt->fY += hsFixMul(inside->fY - pt->fY, t);

		// (within 1/256 of the edge)
		return pt->fX >= r->fLeft - 256 && pt->fX <= r->fRight + 256 &&
		       pt->fY >= r->fTop - 256 && pt->fY <= r->fBottom + 256;
	}
	return false;
}
