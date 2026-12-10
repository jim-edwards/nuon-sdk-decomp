// hsCubic and hsQuad: Bezier curves split where they turn in x or y, so
// that each piece is monotonic, and quadratics raised to cubics.

#include "hsCubic.h"
#include "hsWide.h"

// numer / denom, when it is strictly between 0 and 1
static inline int ValidUnitDivide(hsScalar numer, hsScalar denom, hsScalar* ratio)
{
	if (numer < 0) {
		numer = -numer;
		denom = -denom;
	}
	if (denom <= numer || numer == 0)
		return 0;

	hsScalar	r = hsFixDiv(numer, denom);

	if (r <= 0 || r >= hsScalar1)
		return 0;
	*ratio = r;
	return 1;
}

// The point t of the way from a to b
static inline hsScalar Interp(hsScalar a, hsScalar b, hsScalar t)
{
	return a + hsFixMul(t, b - a);
}

// The roots of A t^2 + B t + C that are strictly between 0 and 1, in
// increasing order
static inline int FindUnitQuadRoots(hsScalar A, hsScalar B, hsScalar C, hsScalar roots[2])
{
	if (A == 0)
		return ValidUnitDivide(-C, B, roots);

	hsWide	w, tmp;

	if (w.Mul(B, B)->Sub(tmp.Mul(A, C)->ShiftLeft(2))->IsNeg())
		return 0;

	hsScalar	R = w.Sqrt();

	if (R == 0)
		return ValidUnitDivide(-B, A << 1, roots);

	hsScalar	Q = -((B < 0 ? B - R : B + R) >> 1);

	if (Q == 0)
		return 0;

	int	count = ValidUnitDivide(Q, A, roots);

	count += ValidUnitDivide(C, Q, roots + count);
	if (count == 2) {
		if (roots[0] > roots[1]) {
			hsScalar	tmp = roots[0];

			roots[0] = roots[1];
			roots[1] = tmp;
		} else if (roots[0] == roots[1])
			count = 1;
	}
	return count;
}

// The t values (in increasing order) where the cubic with the coordinates
// a, b, c and d turns: the roots of its derivative
int hsCubic::DivideAtMax(hsScalar a, hsScalar b, hsScalar c, hsScalar d, hsScalar tValues[])
{
	if (a <= b && b <= c && c <= d || a >= b && b >= c && c >= d)
		return 0;

	hsScalar	A = 3 * (c - b) + a - d;
	hsScalar	B = (b + b - a - c) << 1;
	hsScalar	C = a - b;

	return FindUnitQuadRoots(A, B, C, tValues);
}

void hsCubic::Subdivide(const hsPoint src[4], hsPoint dst[7], hsScalar t)
{
	dst[0] = src[0];
	dst[6] = src[3];

	hsScalar	ab = Interp(src[0].fX, src[1].fX, t);
	hsScalar	bc = Interp(src[1].fX, src[2].fX, t);
	hsScalar	cd = Interp(src[2].fX, src[3].fX, t);
	hsScalar	abc = Interp(ab, bc, t);
	hsScalar	bcd = Interp(bc, cd, t);
	hsScalar	abcd;

	abcd = Interp(abc, bcd, t);
	dst[1].fX = ab;
	dst[2].fX = abc;
	dst[3].fX = abcd;
	dst[4].fX = bcd;
	dst[5].fX = cd;

	ab = Interp(src[0].fY, src[1].fY, t);
	bc = Interp(src[1].fY, src[2].fY, t);
	cd = Interp(src[2].fY, src[3].fY, t);
	abc = Interp(ab, bc, t);
	bcd = Interp(bc, cd, t);

	abcd = Interp(abc, bcd, t);
	dst[1].fY = ab;
	dst[2].fY = abc;
	dst[3].fY = abcd;
	dst[4].fY = bcd;
	dst[5].fY = cd;
}

// dst gets the points after src[0], up to src[3]; at each split, the
// three points around it get the same y
int hsCubic::DivideYMax(const hsPoint src[4], hsPoint dst[8])
{
	hsScalar	tValues[2];
	int			count = DivideAtMax(src[0].fY, src[1].fY, src[2].fY, src[3].fY, tValues);

	if (count > 0) {
		hsScalar	t = tValues[0];
		hsScalar	ab = Interp(src[0].fX, src[1].fX, t);
		hsScalar	bc = Interp(src[1].fX, src[2].fX, t);
		hsScalar	cd = Interp(src[2].fX, src[3].fX, t);
		hsScalar	abc = Interp(ab, bc, t);
		hsScalar	bcd = Interp(bc, cd, t);
		hsScalar	abcd;

		abcd = Interp(abc, bcd, t);
		dst[0].fX = ab;
		dst[1].fX = abc;
		dst[2].fX = abcd;
		dst[3].fX = bcd;
		dst[4].fX = cd;

		ab = Interp(src[0].fY, src[1].fY, t);
		bc = Interp(src[1].fY, src[2].fY, t);
		cd = Interp(src[2].fY, src[3].fY, t);
		dst[0].fY = ab;
		abc = Interp(ab, bc, t);
		dst[1].fY = dst[2].fY = dst[3].fY = abc;
		dst[4].fY = cd;

		if (count == 2) {
			t = hsFixDiv(tValues[1] - t, hsScalar1 - t);

			ab = Interp(dst[2].fX, dst[3].fX, t);
			bc = Interp(dst[3].fX, dst[4].fX, t);
			cd = Interp(dst[4].fX, src[3].fX, t);
			abc = Interp(ab, bc, t);
			bcd = Interp(bc, cd, t);

			abcd = Interp(abc, bcd, t);
			dst[3].fX = ab;
			dst[4].fX = abc;
			dst[5].fX = abcd;
			dst[6].fX = bcd;
			dst[7].fX = cd;

			ab = Interp(dst[2].fY, dst[3].fY, t);
			bc = Interp(dst[3].fY, dst[4].fY, t);
			cd = Interp(dst[4].fY, src[3].fY, t);
			dst[3].fY = ab;
			abc = Interp(ab, bc, t);
			dst[4].fY = dst[5].fY = dst[6].fY = abc;
			dst[7].fY = cd;
		}
	}
	return count;
}

int hsCubic::DivideXMax(const hsPoint src[4], hsPoint dst[8])
{
	hsScalar	tValues[2];
	int			count = DivideAtMax(src[0].fX, src[1].fX, src[2].fX, src[3].fX, tValues);

	if (count > 0) {
		hsScalar	t = tValues[0];
		hsScalar	ab = Interp(src[0].fY, src[1].fY, t);
		hsScalar	bc = Interp(src[1].fY, src[2].fY, t);
		hsScalar	cd = Interp(src[2].fY, src[3].fY, t);
		hsScalar	abc = Interp(ab, bc, t);
		hsScalar	bcd = Interp(bc, cd, t);
		hsScalar	abcd;

		abcd = Interp(abc, bcd, t);
		dst[0].fY = ab;
		dst[1].fY = abc;
		dst[2].fY = abcd;
		dst[3].fY = bcd;
		dst[4].fY = cd;

		ab = Interp(src[0].fX, src[1].fX, t);
		bc = Interp(src[1].fX, src[2].fX, t);
		cd = Interp(src[2].fX, src[3].fX, t);
		dst[0].fX = ab;
		abc = Interp(ab, bc, t);
		dst[1].fX = dst[2].fX = dst[3].fX = abc;
		dst[4].fX = cd;

		if (count == 2) {
			t = hsFixDiv(tValues[1] - t, hsScalar1 - t);

			ab = Interp(dst[2].fY, dst[3].fY, t);
			bc = Interp(dst[3].fY, dst[4].fY, t);
			cd = Interp(dst[4].fY, src[3].fY, t);
			abc = Interp(ab, bc, t);
			bcd = Interp(bc, cd, t);

			abcd = Interp(abc, bcd, t);
			dst[3].fY = ab;
			dst[4].fY = abc;
			dst[5].fY = abcd;
			dst[6].fY = bcd;
			dst[7].fY = cd;

			ab = Interp(dst[2].fX, dst[3].fX, t);
			bc = Interp(dst[3].fX, dst[4].fX, t);
			cd = Interp(dst[4].fX, src[3].fX, t);
			dst[3].fX = ab;
			abc = Interp(ab, bc, t);
			dst[4].fX = dst[5].fX = dst[6].fX = abc;
			dst[7].fX = cd;
		}
	}
	return count;
}

// The t where the quadratic with the coordinates a, b and c turns
hsBool hsQuad::DivideAtMax(hsScalar a, hsScalar b, hsScalar c, hsScalar* t)
{
	hsScalar	numer = a - b;

	return ValidUnitDivide(numer, numer - b + c, t);
}

void hsQuad::Subdivide(const hsPoint src[3], hsPoint dst[5], hsScalar t)
{
	dst[0] = src[0];
	dst[4] = src[2];

	hsScalar	ab = Interp(src[0].fX, src[1].fX, t);
	hsScalar	bc = Interp(src[1].fX, src[2].fX, t);

	hsScalar	abc = Interp(ab, bc, t);

	dst[1].fX = ab;
	dst[2].fX = abc;
	dst[3].fX = bc;

	ab = Interp(src[0].fY, src[1].fY, t);
	bc = Interp(src[1].fY, src[2].fY, t);

	abc = Interp(ab, bc, t);
	dst[1].fY = ab;
	dst[2].fY = abc;
	dst[3].fY = bc;
}

// dst gets the three points between src[0] and src[2], with the y of the
// split
hsBool hsQuad::DivideYMax(const hsPoint src[3], hsPoint dst[3])
{
	hsScalar	t;

	if (DivideAtMax(src[0].fY, src[1].fY, src[2].fY, &t)) {
		hsScalar	ab = Interp(src[0].fX, src[1].fX, t);
		hsScalar	bc = Interp(src[1].fX, src[2].fX, t);

		hsScalar	abc = Interp(ab, bc, t);

		dst[0].fX = ab;
		dst[1].fX = abc;
		dst[2].fX = bc;

		ab = Interp(src[0].fY, src[1].fY, t);
		bc = Interp(src[1].fY, src[2].fY, t);
		dst[0].fY = dst[1].fY = dst[2].fY = Interp(ab, bc, t);
		return true;
	}
	return false;
}

hsBool hsQuad::DivideXMax(const hsPoint src[3], hsPoint dst[3])
{
	hsScalar	t;

	if (DivideAtMax(src[0].fX, src[1].fX, src[2].fX, &t)) {
		hsScalar	ab = Interp(src[0].fY, src[1].fY, t);
		hsScalar	bc = Interp(src[1].fY, src[2].fY, t);

		hsScalar	abc = Interp(ab, bc, t);

		dst[0].fY = ab;
		dst[1].fY = abc;
		dst[2].fY = bc;

		ab = Interp(src[0].fX, src[1].fX, t);
		bc = Interp(src[1].fX, src[2].fX, t);
		dst[0].fX = dst[1].fX = dst[2].fX = Interp(ab, bc, t);
		return true;
	}
	return false;
}

void hsQuad::ToCubic(const hsPoint src[3], hsPoint dst[4])
{
	const hsScalar	twoThirds = hsScalar1 * 2 / 3;

	dst[0] = src[0];
	dst[1].Set(src[0].fX + hsFixMul(twoThirds, src[1].fX - src[0].fX),
				src[0].fY + hsFixMul(twoThirds, src[1].fY - src[0].fY));
	dst[2].Set(src[2].fX + hsFixMul(twoThirds, src[1].fX - src[2].fX),
				src[2].fY + hsFixMul(twoThirds, src[1].fY - src[2].fY));
	dst[3] = src[2];
}
