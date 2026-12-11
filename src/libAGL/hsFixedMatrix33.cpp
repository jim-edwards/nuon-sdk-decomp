// hsFixedMatrix33: the fixed-point 3x3 matrix (HS_MATRIX33.inc's
// hsFixedMatrix), which NUON's build uses for hsMatrix. The first two rows
// are 16.16 fixed point and the third (perspective) row 2.30 fractions.

#include "hsMatrix33.h"
#include "hsFixedTypes.h"
#include "hsWide.h"
#include "hsStream.h"
#include "hsMemory.h"
#include "hsExceptions.h"

hsMatrixType hsFixedMatrix::GetType() const
{
	hsMatrixType	type = kIdentityMatrixType;

	if (fMap[0][2] != 0 || fMap[1][2] != 0)
		type = kTranslateMatrixType;
	if (fMap[0][0] != hsFixed1 || fMap[1][1] != hsFixed1)
		type |= kScaleMatrixType;
	if (fMap[0][1] != 0 || fMap[1][0] != 0)
		type |= kRotateMatrixType;
	if (fMap[2][0] != 0 || fMap[2][1] != 0 || fMap[2][2] != hsFract1)
		type |= kPerspectiveMatrixType;
	return type;
}

hsFixedMatrix* hsFixedMatrix::Reset()
{
	fMap[0][0] = hsFixed1;	fMap[0][1] = 0;			fMap[0][2] = 0;
	fMap[1][0] = 0;			fMap[1][1] = hsFixed1;	fMap[1][2] = 0;
	fMap[2][0] = 0;			fMap[2][1] = 0;			fMap[2][2] = hsFract1;
	return this;
}

hsFixedMatrix* hsFixedMatrix::SetTranslate(hsFixed x, hsFixed y)
{
	this->Reset();
	fMap[0][2] = x;
	fMap[1][2] = y;
	return this;
}

hsFixedMatrix* hsFixedMatrix::Translate(hsFixed dx, hsFixed dy)
{
	hsFract	px = fMap[2][0];
	hsFract	py = fMap[2][1];

	if (px || py) {
		fMap[0][0] += hsFracMul(px, dx);
		fMap[0][1] += hsFracMul(py, dx);
		fMap[1][0] += hsFracMul(px, dy);
		fMap[1][1] += hsFracMul(py, dy);
	}
	fMap[0][2] += dx;
	fMap[1][2] += dy;
	return this;
}

hsFixedMatrix* hsFixedMatrix::SetScale(hsFixed sx, hsFixed sy, hsFixed px, hsFixed py)
{
	fMap[0][0] = sx;
	fMap[0][1] = 0;
	fMap[0][2] = px - hsFixMul(px, sx);
	fMap[1][0] = 0;
	fMap[1][1] = sy;
	fMap[1][2] = py - hsFixMul(py, sy);
	fMap[2][0] = fMap[2][1] = 0;
	fMap[2][2] = hsFract1;
	return this;
}

hsFixedMatrix* hsFixedMatrix::Scale(hsFixed sx, hsFixed sy, hsFixed px, hsFixed py)
{
	hsFixedMatrix	m;

	return this->SetConcat(m.SetScale(sx, sy, px, py), this);
}

#define kDegreesToRadians	0x011DF469		// pi/180, a 2.30 fraction

hsFixedMatrix* hsFixedMatrix::SetRotate(hsFixed degrees, hsFixed px, hsFixed py)
{
	hsFixed	radians = hsFracMul(degrees, kDegreesToRadians);

	return this->SetRotate(hsFixedCos(radians), hsFixedSin(radians), px, py);
}

hsFixedMatrix* hsFixedMatrix::SetRotate(hsFixed cosValue, hsFixed sinValue, hsFixed px, hsFixed py)
{
	fMap[0][0] = cosValue;
	fMap[0][1] = -sinValue;
	fMap[0][2] = hsFixMul(-cosValue, px) + hsFixMul(sinValue, py) + px;
	fMap[1][0] = sinValue;
	fMap[1][1] = cosValue;
	fMap[1][2] = hsFixMul(-sinValue, px) - hsFixMul(cosValue, py) + py;
	fMap[2][0] = fMap[2][1] = 0;
	fMap[2][2] = hsFract1;
	return this;
}

hsFixedMatrix* hsFixedMatrix::Rotate(hsFixed degrees, hsFixed px, hsFixed py)
{
	hsFixedMatrix	m;

	return this->SetConcat(m.SetRotate(degrees, px, py), this);
}

hsFixedMatrix* hsFixedMatrix::Rotate(hsFixed cosValue, hsFixed sinValue, hsFixed px, hsFixed py)
{
	hsFixedMatrix	m;

	return this->SetConcat(m.SetRotate(cosValue, sinValue, px, py), this);
}

hsFixedMatrix* hsFixedMatrix::SetSkew(hsFixed sx, hsFixed sy, hsFixed px, hsFixed py)
{
	fMap[0][0] = hsFixed1;
	fMap[0][1] = sx;
	fMap[0][2] = -hsFixMul(sx, py);
	fMap[1][0] = sy;
	fMap[1][1] = hsFixed1;
	fMap[1][2] = -hsFixMul(sy, px);
	fMap[2][0] = fMap[2][1] = 0;
	fMap[2][2] = hsFract1;
	return this;
}

hsFixedMatrix* hsFixedMatrix::Skew(hsFixed sx, hsFixed sy, hsFixed px, hsFixed py)
{
	hsFixedMatrix	m;

	return this->SetConcat(m.SetSkew(sx, sy, px, py), this);
}

hsFixedRect* hsFixedMatrix::MapRect(const hsFixedRect* src, hsFixedRect* dst, hsMatrixType matType) const
{
	if (matType == kUnknownMatrixType)
		matType = this->GetType();

	if (matType & (kRotateMatrixType | kPerspectiveMatrixType)) {
		hsFixedPoint	quad[4];

		return dst->Set(4, this->MapPoints(4, src->ToQuad(quad), quad, matType));
	} else {
		hsFixed	sx = fMap[0][0];
		hsFixed	tx = fMap[0][2];
		hsFixed	ty = fMap[1][2];
		hsFixed	sy = fMap[1][1];
		hsFixed	left = hsFixMul(sx, src->fLeft) + tx;
		hsFixed	right = hsFixMul(sx, src->fRight) + tx;

		if (left > right)
			hsSwap(left, right);
		dst->fLeft = left;
		dst->fRight = right;

		hsFixed	top = hsFixMul(sy, src->fTop) + ty;
		hsFixed	bottom = hsFixMul(sy, src->fBottom) + ty;

		if (top > bottom)
			hsSwap(top, bottom);
		dst->fTop = top;
		dst->fBottom = bottom;
		return dst;
	}
}

hsFixedPoint* hsFixedMatrix::MapPoints(UInt32 count, const hsFixedPoint src[], hsFixedPoint dst[],
										hsMatrixType matType) const
{
	hsFixedPoint*	result = dst;

	if (matType == kUnknownMatrixType)
		matType = this->GetType();

	if (matType == kIdentityMatrixType) {
		if (src != dst)
			HSMemory::Copy(dst, src, count * sizeof(hsFixedPoint));
	} else {
		hsFixed	tx = fMap[0][2];
		hsFixed	ty = fMap[1][2];

		if (matType & kPerspectiveMatrixType) {
			hsFixed	w2 = fMap[2][2] >> 14;

			while ((Int32)--count >= 0) {
				hsFixed	x = hsFixMul(fMap[0][0], src->fX) + hsFixMul(fMap[0][1], src->fY) + tx;
				hsFixed	y = hsFixMul(fMap[1][0], src->fX) + hsFixMul(fMap[1][1], src->fY) + ty;
				hsFixed	w = hsFracMul(src->fX, fMap[2][0]) + hsFracMul(src->fY, fMap[2][1]) + w2;

				if (w != 0) {
					dst->fX = hsFixDiv(x, w);
					dst->fY = hsFixDiv(y, w);
				}
				src++;
				dst++;
			}
		} else if (matType & kRotateMatrixType) {
			while ((Int32)--count >= 0) {
				hsFixed	x = hsFixMul(fMap[0][0], src->fX) + hsFixMul(fMap[0][1], src->fY) + tx;
				hsFixed	y = hsFixMul(fMap[1][0], src->fX) + hsFixMul(fMap[1][1], src->fY) + ty;

				dst->fX = x;
				dst->fY = y;
				src++;
				dst++;
			}
		} else if (matType & kScaleMatrixType) {
			while ((Int32)--count >= 0) {
				dst->fX = hsFixMul(fMap[0][0], src->fX) + tx;
				dst->fY = hsFixMul(fMap[1][1], src->fY) + ty;
				src++;
				dst++;
			}
		} else {
			while ((Int32)--count >= 0) {
				dst->fX = src->fX + tx;
				dst->fY = src->fY + ty;
				src++;
				dst++;
			}
		}
	}
	return result;
}

//	The perspective row of an inverse comes out 16.16; make it 2.30
static void Normalize(hsFixedMatrix* m)
{
	m->fMap[2][0] <<= 14;
	m->fMap[2][1] <<= 14;
	m->fMap[2][2] <<= 14;
}

static inline hsFixed Determinant(const hsFixedMatrix* m)
{
	if (m->GetType() & kPerspectiveMatrixType)
		return hsFixMul(m->fMap[0][0], m->fMap[1][1])
			 + hsFixMul(hsFracMul(m->fMap[0][1], m->fMap[1][2]), m->fMap[2][0])
			 + hsFixMul(hsFracMul(m->fMap[0][2], m->fMap[1][0]), m->fMap[2][1])
			 - hsFixMul(hsFracMul(m->fMap[0][2], m->fMap[1][1]), m->fMap[2][0])
			 - hsFixMul(hsFracMul(m->fMap[0][0], m->fMap[1][2]), m->fMap[2][1])
			 - hsFixMul(m->fMap[0][1], m->fMap[1][0]);
	return hsFixMul(m->fMap[0][0], m->fMap[1][1]) - hsFixMul(m->fMap[0][1], m->fMap[1][0]);
}

hsBool hsFixedMatrix::Invert(hsFixedMatrix* inverse) const
{
	hsMatrixType	type = this->GetType();

	if ((type & ~kTranslateMatrixType) == 0) {
		inverse->Reset();
		inverse->fMap[0][2] = -fMap[0][2];
		inverse->fMap[1][2] = -fMap[1][2];
	} else if ((type & ~(kTranslateMatrixType | kScaleMatrixType)) == 0) {
		inverse->Reset();
		inverse->fMap[0][0] = hsFixDiv(hsFixed1, fMap[0][0]);
		inverse->fMap[0][2] = -hsFixMul(fMap[0][2], inverse->fMap[0][0]);
		inverse->fMap[1][1] = hsFixDiv(hsFixed1, fMap[1][1]);
		inverse->fMap[1][2] = -hsFixMul(fMap[1][2], inverse->fMap[1][1]);
	} else {
		hsFixed	det = Determinant(this);

		if (det == 0)
			return false;

		det = hsFixDiv(hsFixed1, det);
		if ((type & kPerspectiveMatrixType) == 0) {
			inverse->fMap[0][0] = hsFixMul(fMap[1][1], det);
			inverse->fMap[0][1] = -hsFixMul(fMap[0][1], det);
			inverse->fMap[0][2] = hsFixMul(hsFixMul(fMap[0][1], fMap[1][2]) - hsFixMul(fMap[0][2], fMap[1][1]), det);
			inverse->fMap[1][0] = -hsFixMul(fMap[1][0], det);
			inverse->fMap[1][1] = hsFixMul(fMap[0][0], det);
			inverse->fMap[1][2] = hsFixMul(hsFixMul(fMap[1][0], fMap[0][2]) - hsFixMul(fMap[1][2], fMap[0][0]), det);
			inverse->fMap[2][0] = 0;
			inverse->fMap[2][1] = 0;
			inverse->fMap[2][2] = hsFract1;
		} else {
			inverse->fMap[0][0] = hsFixMul(hsFracMul(fMap[1][1], fMap[2][2]) - hsFracMul(fMap[1][2], fMap[2][1]), det);
			inverse->fMap[1][0] = hsFixMul(hsFracMul(fMap[1][2], fMap[2][0]) - hsFracMul(fMap[1][0], fMap[2][2]), det);
			inverse->fMap[2][0] = hsFixMul(hsFracMul(fMap[1][0], fMap[2][1]) - hsFracMul(fMap[1][1], fMap[2][0]), det);
			inverse->fMap[0][1] = hsFixMul(hsFracMul(fMap[0][2], fMap[2][1]) - hsFracMul(fMap[0][1], fMap[2][2]), det);
			inverse->fMap[1][1] = hsFixMul(hsFracMul(fMap[0][0], fMap[2][2]) - hsFracMul(fMap[0][2], fMap[2][0]), det);
			inverse->fMap[2][1] = hsFixMul(hsFracMul(fMap[0][1], fMap[2][0]) - hsFracMul(fMap[0][0], fMap[2][1]), det);
			inverse->fMap[0][2] = hsFixMul(hsFixMul(fMap[0][1], fMap[1][2]) - hsFixMul(fMap[0][2], fMap[1][1]), det);
			inverse->fMap[1][2] = hsFixMul(hsFixMul(fMap[0][2], fMap[1][0]) - hsFixMul(fMap[0][0], fMap[1][2]), det);
			inverse->fMap[2][2] = hsFixMul(hsFixMul(fMap[0][0], fMap[1][1]) - hsFixMul(fMap[0][1], fMap[1][0]), det);
			Normalize(inverse);
		}
	}
	return true;
}

//	The matrices from the unit square (scaled) to 2, 3 or 4 points

static void Map2Pt(const hsFixedPoint pt[], hsFixedMatrix* m, hsFixed scale)
{
	m->fMap[0][0] = hsFixDiv(pt[1].fY - pt[0].fY, scale);
	m->fMap[1][0] = hsFixDiv(pt[0].fX - pt[1].fX, scale);
	m->fMap[2][0] = 0;
	m->fMap[0][1] = hsFixDiv(pt[1].fX - pt[0].fX, scale);
	m->fMap[1][1] = hsFixDiv(pt[1].fY - pt[0].fY, scale);
	m->fMap[2][1] = 0;
	m->fMap[0][2] = pt[0].fX;
	m->fMap[1][2] = pt[0].fY;
	m->fMap[2][2] = hsFract1;
}

static void Map3Pt(const hsFixedPoint pt[], hsFixedMatrix* m, hsFixed scaleX, hsFixed scaleY)
{
	m->fMap[0][0] = hsFixDiv(pt[2].fX - pt[0].fX, scaleX);
	m->fMap[1][0] = hsFixDiv(pt[2].fY - pt[0].fY, scaleX);
	m->fMap[2][0] = 0;
	m->fMap[0][1] = hsFixDiv(pt[1].fX - pt[0].fX, scaleY);
	m->fMap[1][1] = hsFixDiv(pt[1].fY - pt[0].fY, scaleY);
	m->fMap[2][1] = 0;
	m->fMap[0][2] = pt[0].fX;
	m->fMap[1][2] = pt[0].fY;
	m->fMap[2][2] = hsFract1;
}

static void Map4Pt(const hsFixedPoint pt[], hsFixedMatrix* m, hsFixed scaleX, hsFixed scaleY)
{
	hsFixed	x0 = pt[2].fX - pt[3].fX;
	hsFixed	y0 = pt[2].fY - pt[3].fY;
	hsFixed	x1 = pt[2].fX - pt[0].fX;
	hsFixed	y1 = pt[2].fY - pt[0].fY;
	hsFixed	x2 = pt[2].fX - pt[1].fX;
	hsFixed	y2 = pt[2].fY - pt[1].fY;
	hsFixed	a, b;

	if (hsABS(x0) > hsABS(y0))
		a = hsFixDiv(hsMulDiv32(x1 - x2, y0, x0) - y1 + y2, hsMulDiv32(x2, y0, x0) - y2);
	else
		a = hsFixDiv(x1 - x2 - hsMulDiv32(y1 - y2, x0, y0), x2 - hsMulDiv32(y2, x0, y0));

	if (hsABS(x2) > hsABS(y2))
		b = hsFracDiv(y1 - y0 - hsMulDiv32(x1 - x0, y2, x2), y0 - hsMulDiv32(x0, y2, x2));
	else
		b = hsFracDiv(hsMulDiv32(y1 - y0, x2, y2) - x1 + x0, hsMulDiv32(y0, x2, y2) - x0);

	m->fMap[0][0] = hsFixDiv(hsFixMul(b, pt[3].fX) + pt[3].fX - pt[0].fX, scaleX);
	m->fMap[1][0] = hsFixDiv(hsFixMul(b, pt[3].fY) + pt[3].fY - pt[0].fY, scaleX);
	m->fMap[2][0] = hsFixDiv(b, scaleX);
	m->fMap[0][1] = hsFixDiv(hsFixMul(a, pt[1].fX) + pt[1].fX - pt[0].fX, scaleY);
	m->fMap[1][1] = hsFixDiv(hsFixMul(a, pt[1].fY) + pt[1].fY - pt[0].fY, scaleY);
	m->fMap[2][1] = hsFixDiv(a, scaleY);
	m->fMap[0][2] = pt[0].fX;
	m->fMap[1][2] = pt[0].fY;
	m->fMap[2][2] = hsFract1;
}

hsBool hsFixedMatrix::SetPolyToPoly(int count, const hsFixedPoint src[], const hsFixedPoint dst[])
{
	if ((unsigned)count > 4)
		return false;

	hsFixed	scale[2];

	scale[0] = scale[1] = hsFixed1;
	if (count > 1) {
		hsFixed	dx = src[1].fX - src[0].fX;
		hsFixed	dy = src[1].fY - src[0].fY;

		scale[1] = hsMagnitude32(dx, dy);
		if (count != 2) {
			hsFixed	ex, ey;
			hsWide	a, b;

			if (count == 3) {
				ey = src[0].fY - src[2].fY;
				ex = src[2].fX - src[0].fX;
			} else {
				ey = src[0].fY - src[3].fY;
				ex = src[3].fX - src[0].fX;
			}
			scale[0] = a.Mul(dx, ey)->Add(b.Mul(dy, ex))->Div(scale[1])->AsLong();
		}
	}

	hsFixedMatrix	m;

	switch (count) {
	case 0:
		this->Reset();
		break;
	case 1:
		this->SetTranslate(dst[0].fX - src[0].fX, dst[0].fY - src[0].fY);
		break;
	case 2:
		Map2Pt(src, &m, scale[1]);
		if (m.Invert(this) == false)
			return false;
		Map2Pt(dst, &m, scale[1]);
		this->SetConcat(&m, this);
		break;
	case 3:
		Map3Pt(src, &m, scale[0], scale[1]);
		if (m.Invert(this) == false)
			return false;
		Map3Pt(dst, &m, scale[0], scale[1]);
		this->SetConcat(&m, this);
		break;
	default:
		Map4Pt(src, &m, scale[0], scale[1]);
		if (m.Invert(this) == false)
			return false;
		Map4Pt(dst, &m, scale[0], scale[1]);
		this->SetConcat(&m, this);
		break;
	}
	return true;
}

hsFixedMatrix* hsFixedMatrix::SetConcat(const hsFixedMatrix* a, const hsFixedMatrix* b)
{
	hsFixedMatrix	tmp;
	hsFixedMatrix*	c;
	hsMatrixType	aType = a->GetType();

	if (aType == kIdentityMatrixType)
		c = (hsFixedMatrix*)b;
	else {
		hsMatrixType	bType = b->GetType();

		if (bType == kIdentityMatrixType)
			c = (hsFixedMatrix*)a;
		else {
			c = this;
			if (this == a || this == b)
				c = &tmp;

			c->fMap[0][0] = hsFixMul(a->fMap[0][0], b->fMap[0][0]) + hsFixMul(a->fMap[0][1], b->fMap[1][0]) + hsFracMul(a->fMap[0][2], b->fMap[2][0]);
			c->fMap[0][1] = hsFixMul(a->fMap[0][0], b->fMap[0][1]) + hsFixMul(a->fMap[0][1], b->fMap[1][1]) + hsFracMul(a->fMap[0][2], b->fMap[2][1]);
			c->fMap[0][2] = hsFixMul(a->fMap[0][0], b->fMap[0][2]) + hsFixMul(a->fMap[0][1], b->fMap[1][2]) + hsFracMul(a->fMap[0][2], b->fMap[2][2]);
			c->fMap[1][0] = hsFixMul(a->fMap[1][0], b->fMap[0][0]) + hsFixMul(a->fMap[1][1], b->fMap[1][0]) + hsFracMul(a->fMap[1][2], b->fMap[2][0]);
			c->fMap[1][1] = hsFixMul(a->fMap[1][0], b->fMap[0][1]) + hsFixMul(a->fMap[1][1], b->fMap[1][1]) + hsFracMul(a->fMap[1][2], b->fMap[2][1]);
			c->fMap[1][2] = hsFixMul(a->fMap[1][0], b->fMap[0][2]) + hsFixMul(a->fMap[1][1], b->fMap[1][2]) + hsFracMul(a->fMap[1][2], b->fMap[2][2]);

			if ((aType | bType) & kPerspectiveMatrixType) {
				c->fMap[2][0] = hsFracMul(a->fMap[2][0], b->fMap[0][0]) + hsFracMul(a->fMap[2][1], b->fMap[1][0]) + (hsFracMul(a->fMap[2][2], b->fMap[2][0]) >> 14);
				c->fMap[2][1] = hsFracMul(a->fMap[2][0], b->fMap[0][1]) + hsFracMul(a->fMap[2][1], b->fMap[1][1]) + (hsFracMul(a->fMap[2][2], b->fMap[2][1]) >> 14);
				c->fMap[2][2] = hsFracMul(a->fMap[2][0], b->fMap[0][2]) + hsFracMul(a->fMap[2][1], b->fMap[1][2]) + (hsFracMul(a->fMap[2][2], b->fMap[2][2]) >> 14);
				Normalize(c);
			} else {
				c->fMap[2][0] = 0;
				c->fMap[2][1] = 0;
				c->fMap[2][2] = hsFract1;
			}
		}
	}
	if (this != c)
		*this = *c;
	return this;
}

hsFixedMatrix operator*(const hsFixedMatrix& a, const hsFixedMatrix& b)
{
	hsFixedMatrix	c;

	c.SetConcat(&a, &b);
	return c;
}

hsFixedPoint* hsFixedMatrix::MapVectors(UInt32 count, const hsFixedPoint src[], hsFixedPoint dst[],
										 hsMatrixType matType) const
{
	if (matType == kUnknownMatrixType)
		matType = this->GetType();

	if ((matType & kPerspectiveMatrixType) || (fMap[0][2] == 0 && fMap[1][2] == 0))
		return this->MapPoints(count, src, dst, matType);

	hsFixedMatrix	m = *this;

	m.fMap[0][2] = m.fMap[1][2] = 0;
	return m.MapPoints(count, src, dst, matType & ~kTranslateMatrixType);
}

void hsFixedMatrix::Read(hsInputStream* stream)
{
	UInt32	data[6];

	switch (stream->ReadByte()) {
	case kIdentityStream:
		this->Reset();
		break;
	case kTranslateStream:
		stream->ReadSwap32(2, data);
		this->SetTranslate(data[0], data[1]);
		break;
	case kScaleStream:
		stream->ReadSwap32(4, data);
		this->Reset();
		fMap[0][0] = data[0];
		fMap[1][1] = data[1];
		fMap[0][2] = data[2];
		fMap[1][2] = data[3];
		break;
	case kLinearStream:
		stream->ReadSwap32(6, data);
		fMap[0][0] = data[0];
		fMap[0][1] = data[1];
		fMap[1][0] = data[2];
		fMap[1][1] = data[3];
		fMap[0][2] = data[4];
		fMap[1][2] = data[5];
		fMap[2][0] = fMap[2][1] = 0;
		fMap[2][2] = 1;
		break;
	case kFullStream:
		stream->ReadSwap32(9, (UInt32*)fMap);
		break;
	default:
		hsThrowString("bad opcode");
	}
}

void hsFixedMatrix::Write(hsOutputStream* stream) const
{
	hsMatrixType	type = this->GetType();
	UInt32			data[6];
	int				count = -1;

	if (type == kIdentityMatrixType) {
		stream->WriteByte(kIdentityStream);
		count = 0;
	} else if (type == kTranslateMatrixType) {
		stream->WriteByte(kTranslateStream);
		data[0] = fMap[0][2];
		data[1] = fMap[1][2];
		count = 2;
	} else if ((type & ~(kTranslateMatrixType | kScaleMatrixType)) == 0) {
		stream->WriteByte(kScaleStream);
		data[0] = fMap[0][0];
		data[1] = fMap[1][1];
		data[2] = fMap[0][2];
		data[3] = fMap[1][2];
		count = 4;
	} else if ((type & ~(kTranslateMatrixType | kScaleMatrixType | kRotateMatrixType)) == 0) {
		stream->WriteByte(kLinearStream);
		data[0] = fMap[0][0];
		data[1] = fMap[0][1];
		data[2] = fMap[1][0];
		data[3] = fMap[1][1];
		data[4] = fMap[0][2];
		data[5] = fMap[1][2];
		count = 6;
	}

	if (count > 0)
		stream->WriteSwap32(count, data);
	else if (count < 0) {
		stream->WriteByte(kFullStream);
		stream->WriteSwap32(9, (const UInt32*)fMap);
	}
}

UInt32 hsFixedMatrix::GetStreamSize() const
{
	hsNullStream	stream;

	this->Write(&stream);
	return stream.GetBytesWritten();
}
