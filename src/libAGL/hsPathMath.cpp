// hsPathMath: the piece of a quadratic or cubic curve between two of its
// parameter values (de Casteljau's subdivision, twice: at the first
// value, then the rest at the second).

#include "hsPathMath.h"
#include "hsExceptions.h"

// Chops the quadratic a, b, c (one coordinate) at t: dst = ab, abc, bc.
static inline void ChopQuadAt(hsScalar a, hsScalar b, hsScalar c, hsScalar t,
			      hsScalar dst[3])
{
	hsScalar ab = a + hsScalarMul(t, b - a);
	hsScalar bc = b + hsScalarMul(t, c - b);

	dst[0] = ab;
	dst[1] = ab + hsScalarMul(t, bc - ab);
	dst[2] = bc;
}

void hsPathMath::QuadSegment(const hsPoint* a, const hsPoint* b, const hsPoint* c,
			     const hsScalar tValues[2], hsPoint segment[3])
{
	hsThrowIfBadParam(tValues[0] < 0 || tValues[0] >= tValues[1] ||
			  tValues[1] > hsScalar1);

	hsScalar	x[6], y[6];

	ChopQuadAt(a->fX, b->fX, c->fX, tValues[0], x);
	ChopQuadAt(a->fY, b->fY, c->fY, tValues[0], y);

	hsScalar	t = hsScalarDiv(tValues[1] - tValues[0], hsScalar1 - tValues[0]);

	ChopQuadAt(x[1], x[2], c->fX, t, &x[3]);
	ChopQuadAt(y[1], y[2], c->fY, t, &y[3]);
	segment[0].Set(x[1], y[1]);
	segment[1].Set(x[3], y[3]);
	segment[2].Set(x[4], y[4]);
}

// Chops the cubic a, b, c, d (one coordinate) at t: dst = ab, abc, abcd,
// bcd, cd.
static inline void ChopCubicAt(hsScalar a, hsScalar b, hsScalar c, hsScalar d,
			       hsScalar t, hsScalar dst[5])
{
	hsScalar ab = a + hsScalarMul(t, b - a);
	hsScalar bc = b + hsScalarMul(t, c - b);
	hsScalar cd = c + hsScalarMul(t, d - c);
	hsScalar abc = ab + hsScalarMul(t, bc - ab);
	hsScalar bcd = bc + hsScalarMul(t, cd - bc);

	dst[0] = ab;
	dst[1] = abc;
	dst[2] = abc + hsScalarMul(t, bcd - abc);
	dst[3] = bcd;
	dst[4] = cd;
}

void hsPathMath::CubicSegment(const hsPoint* a, const hsPoint* b, const hsPoint* c,
			      const hsPoint* d, const hsScalar tValues[2],
			      hsPoint segment[4])
{
	hsThrowIfBadParam(tValues[0] < 0 || tValues[0] >= tValues[1] ||
			  tValues[1] > hsScalar1);

	hsScalar	x[10], y[10];

	ChopCubicAt(a->fX, b->fX, c->fX, d->fX, tValues[0], x);
	ChopCubicAt(a->fY, b->fY, c->fY, d->fY, tValues[0], y);

	hsScalar	t = hsScalarDiv(tValues[1] - tValues[0], hsScalar1 - tValues[0]);

	ChopCubicAt(x[2], x[3], x[4], d->fX, t, &x[5]);
	ChopCubicAt(y[2], y[3], y[4], d->fY, t, &y[5]);
	segment[0].Set(x[2], y[2]);
	segment[1].Set(x[5], y[5]);
	segment[2].Set(x[6], y[6]);
	segment[3].Set(x[7], y[7]);
}
