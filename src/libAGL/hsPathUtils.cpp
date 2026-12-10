// hsPathUtils: hsPath's helpers for common shapes (rectangles, polygons,
// ovals, circles, rounded rectangles, arcs and TrueType-style quadratic
// contours), counting a contour's segments, and reading and writing a
// path to a stream.

#include "hsPath.h"
#include "hsTemplates.h"
#include "hsStream.h"
#include "hsExceptions.h"

UInt32 hsPath::CountSegments(hsBool forceClosed) const
{
	hsPathIterator	iter(this, forceClosed);
	hsPath::Verb	verb;
	UInt32			count = 0;
	hsBool			first = true;

	while ((verb = iter.Next()) != kDone_PathVerb) {
		if (verb == kLineTo_PathVerb || verb == kQuadTo_PathVerb || verb == kCurveTo_PathVerb)
			count++;
		if (verb == kMoveTo_PathVerb && !first)
			break;
		first = false;
	}
	return count;
}

void hsPath::RLineTo(hsScalar dx, hsScalar dy)
{
	hsPoint	last;

	if (this->GetLastPt(&last))
		this->LineTo(last.fX + dx, last.fY + dy);
}

void hsPath::AddRect(const hsRect* rect, hsBool reverse)
{
	if (rect) {
		hsPoint	pts[4];

		pts[0].Set(rect->fLeft, rect->fTop);
		pts[1].Set(rect->fRight, rect->fTop);
		pts[2].Set(rect->fRight, rect->fBottom);
		pts[3].Set(rect->fLeft, rect->fBottom);
		if (reverse) {
			hsPoint	tmp = pts[0];

			pts[0] = pts[3];
			pts[3] = tmp;
			tmp = pts[1];
			pts[1] = pts[2];
			pts[2] = tmp;
		}
		this->AddPoly(4, pts, true);
	}
}

void hsPath::AddPoly(int count, const hsPoint pts[], hsBool close)
{
	if (count > 0 && pts) {
		this->MoveTo(pts[0]);
		this->PolyTo(count - 1, &pts[1]);
		if (close)
			this->Close();
	}
}

void hsPath::AddPath(const hsPath* src)
{
	hsPathIterator	iter(src);
	hsPoint			pts[4];
	hsPath::Verb	verb;

	while ((verb = iter.Next(pts)) != kDone_PathVerb)
		switch (verb) {
		case kMoveTo_PathVerb:
			this->MoveTo(pts[0]);
			break;
		case kLineTo_PathVerb:
			this->LineTo(pts[1]);
			break;
		case kQuadTo_PathVerb:
			this->QuadTo(pts[1], pts[2]);
			break;
		case kCurveTo_PathVerb:
			this->CurveTo(pts[1], pts[2], pts[3]);
			break;
		case kClose_PathVerb:
			this->Close();
			break;
		default:
			hsThrowError(hsError::kInternal);
		}
}

// An oval is eight quadratics, each spanning 45 degrees
#define kSqrt2Over4		0x5A82	// sin(45) / 2: a point on the curve
#define kTanPiOver8Over2	0x3505	// tan(22.5) / 2: a control point

void hsPath::AddOval(const hsRect* oval, hsBool reverse)
{
	if (oval) {
		hsScalar	cx = (oval->fLeft + oval->fRight) >> 1;
		hsScalar	cy = (oval->fTop + oval->fBottom) >> 1;
		hsScalar	sx = hsScalarMul(oval->fRight - oval->fLeft, kSqrt2Over4);
		hsScalar	sy = hsScalarMul(oval->fBottom - oval->fTop, kSqrt2Over4);
		hsScalar	mx = hsScalarMul(oval->fRight - oval->fLeft, kTanPiOver8Over2);
		hsScalar	my = hsScalarMul(oval->fBottom - oval->fTop, kTanPiOver8Over2);

		this->MoveTo(oval->fLeft, cy);
		if (reverse) {
			this->QuadTo(oval->fLeft, cy + my, cx - sx, cy + sy);
			this->QuadTo(cx - mx, oval->fBottom, cx, oval->fBottom);
			this->QuadTo(cx + mx, oval->fBottom, cx + sx, cy + sy);
			this->QuadTo(oval->fRight, cy + my, oval->fRight, cy);
			this->QuadTo(oval->fRight, cy - my, cx + sx, cy - sy);
			this->QuadTo(cx + mx, oval->fTop, cx, oval->fTop);
			this->QuadTo(cx - mx, oval->fTop, cx - sx, cy - sy);
			this->QuadTo(oval->fLeft, cy - my, oval->fLeft, cy);
		} else {
			this->QuadTo(oval->fLeft, cy - my, cx - sx, cy - sy);
			this->QuadTo(cx - mx, oval->fTop, cx, oval->fTop);
			this->QuadTo(cx + mx, oval->fTop, cx + sx, cy - sy);
			this->QuadTo(oval->fRight, cy - my, oval->fRight, cy);
			this->QuadTo(oval->fRight, cy + my, cx + sx, cy + sy);
			this->QuadTo(cx + mx, oval->fBottom, cx, oval->fBottom);
			this->QuadTo(cx - mx, oval->fBottom, cx - sx, cy + sy);
			this->QuadTo(oval->fLeft, cy + my, oval->fLeft, cy);
		}
		this->Close();
	}
}

void hsPath::AddCircle(hsScalar centerX, hsScalar centerY, hsScalar radius)
{
	if (radius < 0)
		radius = -radius;
	if (radius > 8) {
		hsRect	r;

		r.Set(centerX - radius, centerY - radius, centerX + radius, centerY + radius);
		this->AddOval(&r);
	}
}

// The control points of a cubic quarter circle are this far along its tangents
#define kCubicKappa		0x46B1

void hsPath::AddRRect(const hsRect* rect, hsScalar ovalWidth, hsScalar ovalHeight)
{
	if (ovalWidth < 0)
		ovalWidth = 0;
	if (ovalHeight < 0)
		ovalHeight = 0;

	hsScalar	width = rect->fRight - rect->fLeft;
	hsScalar	height = rect->fBottom - rect->fTop;

	if (ovalWidth >= width && ovalHeight >= height) {
		this->AddOval(rect);
		return;
	}
	if (ovalWidth <= 8 || ovalHeight <= 8) {
		this->AddRect(rect);
		return;
	}
	if (ovalWidth > width)
		ovalWidth = width;
	if (ovalHeight > height)
		ovalHeight = height;

	hsScalar	rx = ovalWidth >> 1;
	hsScalar	ry = ovalHeight >> 1;
	hsScalar	kx = hsScalarMul(rx, kCubicKappa);
	hsScalar	ky = hsScalarMul(ry, kCubicKappa);

	this->MoveTo(rect->fRight - rx, rect->fTop);
	this->CurveTo(rect->fRight - rx + kx, rect->fTop, rect->fRight, rect->fTop + ry - ky, rect->fRight, rect->fTop + ry);
	this->LineTo(rect->fRight, rect->fBottom - ry);
	this->CurveTo(rect->fRight, rect->fBottom - ry + ky, rect->fRight - rx + kx, rect->fBottom, rect->fRight - rx, rect->fBottom);
	this->LineTo(rect->fLeft + rx, rect->fBottom);
	this->CurveTo(rect->fLeft + rx - kx, rect->fBottom, rect->fLeft, rect->fBottom - ry + ky, rect->fLeft, rect->fBottom - ry);
	this->LineTo(rect->fLeft, rect->fTop + ry);
	this->CurveTo(rect->fLeft, rect->fTop + ry - ky, rect->fLeft + rx - kx, rect->fTop, rect->fLeft + rx, rect->fTop);
	this->LineTo(rect->fRight - rx, rect->fTop);
	this->Close();
}

// The angles are in degrees, clockwise from 12 o'clock; the arc is made of
// quadratics of at most 45 degrees, whose on-curve points between them are
// left implied, as in a TrueType contour
void hsPath::AddArc(const hsRect* rect, hsScalar startAngle, hsScalar sweepAngle, hsBool wedge)
{
	hsBool	reversed = false;

	if (sweepAngle < 0) {
		reversed = true;
		startAngle += sweepAngle;
		sweepAngle = -sweepAngle;
	}
	if (sweepAngle >= hsIntToFixed(360)) {
		this->AddOval(rect);
		return;
	}
	startAngle %= hsIntToFixed(360);

	int	segments = hsFixedToInt(sweepAngle + hsIntToFixed(45) - 1) / 45;

	startAngle = hsScalarDegToRad(startAngle);
	sweepAngle = hsScalarDegToRad(sweepAngle);
	if (segments <= 0)
		return;

	int	count;
	int	arcCount = segments + 2;

	count = arcCount;
	if (wedge)
		count = segments + 3;

	hsTempArray<hsPoint>	storage(count);
	hsPoint*				pts = storage;
	hsScalar				step, half, angle, scale;

	pts[0].Set(hsFixedSin(startAngle), -hsFixedCos(startAngle));
	step = sweepAngle / segments;
	half = step >> 1;
	scale = hsFixDiv(hsFixed1, hsFixedCos(half));
	angle = startAngle + half;
	for (int i = 1; i <= segments; i++) {
		pts[i].Set(hsScalarMul(hsFixedSin(angle), scale), hsScalarMul(-hsFixedCos(angle), scale));
		angle += step;
	}
	hsScalar	endAngle = startAngle + sweepAngle;

	pts[segments + 1].Set(hsFixedSin(endAngle), -hsFixedCos(endAngle));
	if (wedge)
		pts[count - 1].Set(0, 0);

	hsMatrix	matrix;
	hsScalar	rx = (rect->fRight - rect->fLeft) >> 1;
	hsScalar	ry = (rect->fBottom - rect->fTop) >> 1;

	matrix.SetScale(rx, ry, 0, 0);
	matrix.Translate(rx + rect->fLeft, ry + rect->fTop);
	matrix.MapPoints(count, pts, pts);

	if (reversed) {
		hsPoint*	a = pts;
		hsPoint*	b = pts + arcCount - 1;

		for (; a < b; a++, b--) {
			hsPoint	tmp = *a;

			*a = *b;
			*b = tmp;
		}
	}

	this->MoveTo(pts[0]);
	for (int j = 1; j <= segments; j++) {
		hsPoint	end;

		if (j == segments)
			end = pts[j + 1];
		else
			end = hsPoint::Average(pts[j], pts[j + 1]);
		this->QuadTo(pts[j], end);
	}
	if (wedge) {
		this->LineTo(pts[count - 1]);
		this->Close();
	}
}

// After index moves on to next: next moves on (wrapping), and the contour
// is done when it wraps back to the start (or, if it is open, reaches the
// end)
#define NextPoint()						\
	do {								\
		if (++next == count) {			\
			next = 0;					\
			if (!closed)				\
				done = true;			\
		}								\
		if (index == 0)					\
			done = true;				\
	} while (0)

void hsPath::AddQuadratic(int count, const hsPoint points[], const UInt8 onCurve[], hsBool closed)
{
	int		index = 0;
	int		next = 1;
	hsBool	done = false;
	hsBool	first = true;

	do {
		hsPoint	pt;

		// the on-curve point the segment starts at
		if (onCurve[index])
			pt = points[index];
		else if (onCurve[next]) {
			index = next;
			pt.Set(points[index].fX, points[index].fY);
			NextPoint();
		} else
			pt = hsPoint::Average(points[index], points[next]);
		index = next;
		NextPoint();
		if (first) {
			this->MoveTo(pt);
			first = false;
		}

		hsPoint	p1 = points[index];

		if (onCurve[index])
			this->LineTo(p1);
		else {
			hsPoint	p2;

			if (onCurve[next]) {
				index = next;
				p2.Set(points[index].fX, points[index].fY);
				NextPoint();
			} else
				p2 = hsPoint::Average(points[index], points[next]);
			this->QuadTo(p1, p2);
		}
	} while (!done);
	if (closed)
		this->Close();
}

void hsPath::Read(hsInputStream* stream)
{
	this->Reset();

	UInt32	ptCount = stream->ReadSwap32();
	UInt32	flagCount = stream->ReadSwap32();

	fPts.SetCount(ptCount);
	fFlags.SetCount(flagCount);
	stream->ReadSwap32(ptCount << 1, (UInt32*)fPts.FirstIter());
	stream->Read(flagCount, fFlags.FirstIter());
	stream->ReadSwap32(2, (UInt32*)&fMoveTo);
	fContourCount = stream->ReadSwap32();
	fPathFlags = stream->ReadSwap32();
}

void hsPath::Write(hsOutputStream* stream) const
{
	UInt32	ptCount = fPts.Count();
	UInt32	flagCount = fFlags.Count();

	stream->WriteSwap32(ptCount);
	stream->WriteSwap32(flagCount);
	stream->WriteSwap32(ptCount << 1, (const UInt32*)fPts.FirstIter());
	stream->Write(flagCount, fFlags.FirstIter());
	stream->WriteSwap32(2, (const UInt32*)&fMoveTo);
	stream->WriteSwap32(fContourCount);
	stream->WriteSwap32(fPathFlags);
}
