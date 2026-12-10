// hsWide: 64-bit arithmetic for the fixed-point code: multiplication (with
// the result pinned to infinity when it overflows), division one bit at a
// time, the fixed-point and fraction quotients of two wides, and square
// and cube roots.

#include "hsWide.h"

hsWide* hsWide::Mul(Int32 a, Int32 b)
{
	int	neg = 0;

	if (a < 0) {
		a = -a;
		neg = -1;
	}
	if (b < 0) {
		b = -b;
		neg = ~neg;
	}

	UInt32	aHi = a >> 16;
	UInt32	aLo = UInt16(a);
	UInt32	bHi = b >> 16;
	UInt32	bLo = UInt16(b);
	UInt32	lo = aLo * bLo;
	UInt32	mid = aHi * bLo + bHi * aLo;
	UInt32	hi = aHi * bHi;
	UInt32	carry = (lo >> 16) + UInt16(mid);

	hi += mid >> 16;
	lo += mid << 16;
	carry >>= 16;
	fLo = lo;
	fHi = hi + carry;
	if (neg)
		WIDE_NEGATE(fHi, fLo);
	return this;
}

hsWide* hsWide::Mul(Int32 src)
{
	int		neg = 0;
	Int32	hi = fHi;
	UInt32	lo = fLo;

	if (src < 0) {
		src = -src;
		neg = -1;
	}
	if (hi < 0) {
		WIDE_NEGATE(hi, lo);
		neg = ~neg;
	}

	UInt32	srcHi = src >> 16;
	UInt32	hiHi = hi >> 16;

	if (srcHi && hiHi)
		goto overflow;

	{
		UInt32	srcLo = UInt16(src);
		UInt32	hiLo = UInt16(hi);
		UInt32	a = srcLo * hiLo;

		if (Int32(a) < 0)
			goto overflow;

		UInt32	loHi = lo >> 16;
		UInt32	loLo = UInt16(lo);
		UInt32	b = srcLo * loHi;
		UInt32	c = srcLo * loLo;
		UInt32	carry = (c >> 16) + UInt16(b);
		UInt32	newHi = a + (b >> 16) + (carry >> 16);

		if (newHi >> 31)
			goto overflow;
		fLo = c + (b << 16);
		fHi = newHi;

		if (hiHi) {
			UInt32	d = hiHi * srcLo;

			if (d >> 15)
				goto overflow;
			if (((Int32(newHi) >> 16) + UInt16(d)) >> 15)
				goto overflow;
			fHi = (d << 16) + newHi;
		} else {
			UInt32	e = srcHi * hiLo;

			if (e >> 16)
				goto overflow;

			UInt32	f = srcHi * loHi;

			if (Int32(f) < 0)
				goto overflow;

			UInt32	g = srcHi * loLo;
			hsWide	tmp;

			tmp.fLo = g << 16;
			tmp.fHi = f + (g >> 16);
			if (UInt32(tmp.fHi) >> 31)
				goto overflow;
			if (((tmp.fHi >> 16) + UInt16(e)) >> 15)
				goto overflow;
			tmp.fHi = (e << 16) + tmp.fHi;
			this->Add(&tmp);
		}
	}
	if (neg)
		this->Negate();
	return this;

overflow:
	*this = neg ? kNegInfinity64 : kPosInfinity64;
	return this;
}

hsWide* hsWide::Div(Int32 denom)
{
	if (denom == 0) {
		*this = this->IsNeg() ? kNegInfinity64 : kPosInfinity64;
		return this;
	}

	int		neg = 0;
	Int32	hi = fHi;
	UInt32	lo = fLo;
	UInt32	resHi = 0;
	UInt32	resLo = 0;
	UInt32	rem;

	if (denom < 0) {
		denom = -denom;
		neg = -1;
	}
	if (hi < 0) {
		WIDE_NEGATE(hi, lo);
		neg = ~neg;
	}
	WIDE_ADDPOS(hi, lo, denom >> 1);	// round
	rem = UInt32(hi) >> 31;
	for (int i = 63; i >= 0; i--) {
		WIDE_SHIFTLEFT(resHi, resLo, resHi, resLo, 1);
		if (rem >= UInt32(denom)) {
			resLo |= 1;
			rem -= denom;
		}
		WIDE_SHIFTLEFT(hi, lo, hi, lo, 1);
		rem = (rem << 1) | (UInt32(hi) >> 31);
	}
	if (neg)
		WIDE_NEGATE(resHi, resLo);
	fHi = resHi;
	fLo = resLo;
	return this;
}

hsWide* hsWide::Div(const hsWide* src)
{
	hsWide	denom = *src;
	int		shift = 0;

	while (denom.IsWide()) {
		denom.ShiftRight(1);
		shift += 1;
	}
	if (shift) {
		denom = *src;
		this->RoundRight(shift);
		denom.RoundRight(shift);
	}
	return this->Div(denom.fLo);
}

hsFixed hsWide::FixDiv(const hsWide* src) const
{
	hsWide	num = *this;
	hsWide	denom = *src;
	int		shift;

	if (num.fHi == 0)
		shift = 31;
	else {
		Int32	hi = num.fHi;

		shift = -1;
		if (hi < 0)
			hi = -hi;
		do {
			hi <<= 1;
			shift += 1;
		} while (hi > 0);
	}
	if (shift > 15)
		num.ShiftLeft(16);
	else {
		num.ShiftLeft(shift);
		denom.RoundRight(16 - shift);
	}
	return num.Div(&denom)->AsLong();
}

hsFract hsWide::FracDiv(const hsWide* src) const
{
	hsWide	num = *this;
	hsWide	denom = *src;
	int		shift;

	if (num.fHi == 0)
		shift = 31;
	else {
		Int32	hi = num.fHi;

		shift = -1;
		if (hi < 0)
			hi = -hi;
		do {
			hi <<= 1;
			shift += 1;
		} while (hi > 0);
	}
	if (shift > 29)
		num.ShiftLeft(30);
	else {
		num.ShiftLeft(shift);
		denom.RoundRight(30 - shift);
	}
	return num.Div(&denom)->AsLong();
}

Int32 hsWide::Sqrt() const
{
	UInt32	root = 0;
	UInt32	remHi = 0;
	UInt32	remLo = 0;
	UInt32	valueHi = fHi;
	UInt32	valueLo = fLo;

	for (int i = 32; i != 0; i--) {
		WIDE_SHIFTLEFT(remHi, remLo, remHi, remLo, 2);
		remLo |= TOP2BITS(valueHi);
		WIDE_SHIFTLEFT(valueHi, valueLo, valueHi, valueLo, 2);

		UInt32	testHi = root >> 30;
		UInt32	testLo = root << 2;

		root <<= 1;
		if (WIDE_LESSTHAN(testHi, testLo, remHi, remLo)) {
			WIDE_ADDPOS(testHi, testLo, 1);
			WIDE_SUBWIDE(remHi, remLo, testHi, testLo);
			root |= 1;
		}
	}
	return root;
}

Int32 hsWide::CubeRoot() const
{
	Int32	valueHi = fHi;
	UInt32	valueLo = fLo;
	Int32	root = 0;
	int		neg = 0;
	UInt32	remHi = 0;
	UInt32	remLo = 0;

	if (valueHi < 0) {
		WIDE_NEGATE(valueHi, valueLo);
		neg = 1;
	}
	WIDE_SHIFTLEFT(valueHi, valueLo, valueHi, valueLo, 1);
	for (int i = 21; i != 0; i--) {
		WIDE_SHIFTLEFT(remHi, remLo, remHi, remLo, 3);
		remLo |= TOP3BITS(valueHi);
		WIDE_SHIFTLEFT(valueHi, valueLo, valueHi, valueLo, 3);
		root <<= 1;

		hsWide	test, t;

		test.Mul(root, root)->Add(root);
		t = test;
		test.ShiftLeft(1)->Add(&t);
		if (WIDE_LESSTHAN(UInt32(test.fHi), test.fLo, remHi, remLo)) {
			UInt32	testHi = test.fHi;
			UInt32	testLo = test.fLo;

			WIDE_ADDPOS(testHi, testLo, 1);
			WIDE_SUBWIDE(remHi, remLo, testHi, testLo);
			root |= 1;
		}
	}
	if (neg)
		root = -root;
	return root;
}
