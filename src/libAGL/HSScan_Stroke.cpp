// HSScan_Stroke: HSScan::Stroke, which turns a path into the outline of its
// frame. Framer walks the path's segments, offsetting each to both sides by
// the radius (subdividing curves until their offsets are close enough),
// joins segments (miter, round or blunt) and caps open contours (blunt,
// round or square).

#include "HSScan.h"
#include "hsPath.h"
#include "hsCubic.h"
#include "hsWide.h"
#include "hsExceptions.h"

class Framer {
	hsScalar		fRadius;
	hsScalar		fMiterScale;
	UInt32			fFlags;
	hsPath*			fDst;
	hsPath			fOuter;
	hsPath			fInner;
	hsFixedPoint	fFirstPts[2];	// the contour's first segment
	hsFixedPoint	fFirstNormal;

	void			arc_to(hsPath* path, const hsFixedPoint& center, hsFixed startAngle, hsFixed sweep,
						   hsFixed endX, hsFixed endY);
	void			cap_to(const hsFixedPoint& pt, hsFixed nx, hsFixed ny, bool moveTo);
	hsFixedPoint	start_cap(const hsFixedPoint pts[]);
	void			end_cap(const hsFixedPoint& normal, const hsFixedPoint& pt);
	void			close_contour(hsFixedPoint* normal);
	void			frame_join(hsFixedPoint* normal, const hsFixedPoint pts[]);
	void			frame_line(const hsFixedPoint& normal, const hsFixedPoint pts[]);
	void			frame_quad(hsFixedPoint* normal, const hsFixedPoint pts[], int depth);
	void			frame_cubic(hsFixedPoint* normal, const hsFixedPoint pts[], int depth);
public:
					Framer(hsScalar radius, hsScalar miterScale, UInt32 flags, hsPath* dst);

	void			frame_path(const hsPath& path);
};

Framer::Framer(hsScalar radius, hsScalar miterScale, UInt32 flags, hsPath* dst)
	: fRadius(radius), fMiterScale(miterScale), fFlags(flags), fDst(dst)
{
}

//	Scales (x, y) to the given length, unless it's too short to have a
//	direction
static inline bool SetLength(hsFixed& x, hsFixed& y, hsFixed length)
{
	hsFixed	len = hsMagnitude32(x, y);

	if (len > (length >> 15)) {
		hsFixed	scale = hsFixDiv(length, len);

		x = hsFixMul(x, scale);
		y = hsFixMul(y, scale);
		return true;
	}
	return false;
}

static inline bool Degenerate(hsFixed dx, hsFixed dy)
{
	if (dx < 0)
		dx = -dx;
	if (dy < 0)
		dy = -dy;
	return dx <= 15 && dy <= 15;
}

static inline hsFixed ACos(hsFixed cosine)
{
	if (cosine >= hsFixed1)
		return 0;
	if (cosine <= -hsFixed1)
		return hsFixedPI;
	return hsFixedACos(cosine);
}

static inline hsFixedPoint Average(const hsFixedPoint& a, const hsFixedPoint& b)
{
	hsFixedPoint	result;

	result.Set((a.fX + b.fX) >> 1, (a.fY + b.fY) >> 1);
	return result;
}

//	Quadratics of at most a quarter turn each
void Framer::arc_to(hsPath* path, const hsFixedPoint& center, hsFixed startAngle, hsFixed sweep,
					hsFixed endX, hsFixed endY)
{
	bool	negative = sweep < 0;

	if (negative)
		sweep = -sweep;

	int	count = (hsFixDiv(sweep << 2, hsFixedPI) + 0xFFFF) >> 16;

	if (negative)
		sweep = -sweep;
	if (count > 0) {
		hsFixed			step = sweep / count;
		hsFixed			radius = hsFixDiv(fRadius, hsFixedCos(step >> 1));
		hsFixed			angle = startAngle + (step >> 1);
		hsFixedPoint	pts[4];

		for (int i = 0; i < count; i++) {
			hsFixed	c = hsFixedCos(angle);
			hsFixed	s = hsFixedSin(angle);

			angle += step;
			pts[i].Set(center.fX + hsFixMul(c, radius), center.fY + hsFixMul(s, radius));
		}
		for (int i = 0; i < count - 1; i++)
			path->QuadTo(pts[i], Average(pts[i], pts[i + 1]));
		path->QuadTo(pts[count - 1].fX, pts[count - 1].fY, endX, endY);
	}
}

void Framer::cap_to(const hsFixedPoint& pt, hsFixed nx, hsFixed ny, bool moveTo)
{
	hsFixed	angle = 0;

	if (fFlags & HSScan::kRoundCap) {
		angle = ACos(-ny);
		if (nx < 0)
			angle = -angle;
	}
	nx = hsFixMul(nx, fRadius);
	ny = hsFixMul(ny, fRadius);
	if (moveTo)
		fDst->MoveTo(pt.fX - ny, pt.fY + nx);

	if (fFlags & HSScan::kRoundCap)
		this->arc_to(fDst, pt, angle, hsFixedPI, pt.fX + ny, pt.fY - nx);
	else if (fFlags & HSScan::kSquareCap) {
		fDst->LineTo(pt.fX - ny - nx, pt.fY + nx - ny);
		fDst->LineTo(pt.fX + ny - nx, pt.fY - nx - ny);
		fDst->LineTo(pt.fX + ny, pt.fY - nx);
	} else
		fDst->LineTo(pt.fX + ny, pt.fY - nx);
}

hsFixedPoint Framer::start_cap(const hsFixedPoint pts[])
{
	hsFixed	dx = pts[1].fX - pts[0].fX;
	hsFixed	dy = pts[1].fY - pts[0].fY;

	SetLength(dx, dy, hsFixed1);
	fFirstPts[0] = pts[0];
	fFirstPts[1] = pts[1];
	fFirstNormal.Set(dx, dy);

	dx = hsFixMul(dx, fRadius);
	dy = hsFixMul(dy, fRadius);
	fOuter.MoveTo(pts[0].fX + dy, pts[0].fY - dx);
	fInner.MoveTo(pts[0].fX - dy, pts[0].fY + dx);
	return fFirstNormal;
}

void Framer::end_cap(const hsFixedPoint& normal, const hsFixedPoint& pt)
{
	this->cap_to(fFirstPts[0], fFirstNormal.fX, fFirstNormal.fY, true);
	fDst->PathTo(&fOuter);
	this->cap_to(pt, -normal.fX, -normal.fY, false);
	fDst->ReversePathTo(&fInner);
	fDst->Close();
	fOuter.Reset();
	fInner.Reset();
}

void Framer::close_contour(hsFixedPoint* normal)
{
	hsFixedPoint	pt;

	this->frame_join(normal, fFirstPts);
	fOuter.Close();
	fDst->AddPath(&fOuter);
	fOuter.Reset();
	if (fInner.GetLastPt(&pt)) {
		fDst->MoveTo(pt);
		fDst->ReversePathTo(&fInner);
		fDst->Close();
	}
	fInner.Reset();
}

void Framer::frame_join(hsFixedPoint* normal, const hsFixedPoint pts[])
{
	hsFixed	x0 = pts[0].fX;
	hsFixed	y0 = pts[0].fY;
	hsFixed	px = normal->fX;
	hsFixed	py = normal->fY;
	hsFixed	dx = pts[1].fX - x0;
	hsFixed	dy = pts[1].fY - y0;

	SetLength(dx, dy, hsFixed1);
	normal->fX = dx;
	normal->fY = dy;

	hsFixed	dot = hsFixMul(px, dx) + hsFixMul(py, dy);
	hsFixed	cross;

	if (dot > 0xFFF8)
		return;
	if (dot < -0xFFF8) {
		dot = -hsFixed1;
		cross = 0;
	} else
		cross = hsFixMul(px, dy) - hsFixMul(py, dx);

	hsPath*	outer;
	hsPath*	inner;
	hsFixed	ox, oy;

	if (cross < 0) {
		outer = &fInner;
		inner = &fOuter;
		ox = -dy;
		oy = dx;
		if (cross < -hsFixed1)
			cross = -hsFixed1;
	} else {
		outer = &fOuter;
		inner = &fInner;
		ox = dy;
		oy = -dx;
		if (cross > hsFixed1)
			cross = hsFixed1;
	}
	ox = hsFixMul(ox, fRadius);
	oy = hsFixMul(oy, fRadius);

	if (fFlags & HSScan::kRoundJoin) {
		hsFixedPoint	a, b;
		hsFixed			sign;

		if (cross < 0) {
			sign = -hsFixed1;
			a.Set(-py, px);
			b.Set(-dy, dx);
		} else {
			sign = hsFixed1;
			a.Set(py, -px);
			b.Set(dy, -dx);
		}

		hsFixed	start = ACos(a.fX);

		if (a.fY < 0)
			start = -start;

		hsFixed	sweep = ACos(hsFixMul(a.fX, b.fX) + hsFixMul(a.fY, b.fY));

		if (sign < 0)
			sweep = -sweep;
		this->arc_to(outer, pts[0], start, sweep, x0 + ox, y0 + oy);
	} else if (fFlags & HSScan::kBluntJoin)
		outer->LineTo(x0 + ox, y0 + oy);
	else {
		hsFixed	mx, my, len;

		if (dot > 0xDFFF) {
			len = hsFixSqrt((hsFixed1 - dot) >> 1);
			mx = py + dy;
			my = -px - dx;
		} else {
			len = cross;
			if (len < 0)
				len = -len;
			mx = px - dx;
			my = py - dy;
		}

		hsFixed	limit = hsFixMul(len, fMiterScale);

		if (hsFixMul(mx, mx) + hsFixMul(my, my) < hsFixMul(limit, limit)) {
			hsFixed	scale = hsFixDiv(fRadius, len);

			mx = hsFixMul(mx, scale);
			my = hsFixMul(my, scale);
			outer->LineTo(x0 + mx, y0 + my);
		}
		outer->LineTo(x0 + ox, y0 + oy);
	}
	inner->LineTo(x0 - ox, y0 - oy);
}

void Framer::frame_line(const hsFixedPoint& normal, const hsFixedPoint pts[])
{
	if (Degenerate(normal.fX, normal.fY) == false) {
		hsFixed	ox = hsFixMul(normal.fX, fRadius);
		hsFixed	oy = hsFixMul(normal.fY, fRadius);

		fOuter.LineTo(pts[1].fX + oy, pts[1].fY - ox);
		fInner.LineTo(pts[1].fX - oy, pts[1].fY + ox);
	}
}

void Framer::frame_quad(hsFixedPoint* normal, const hsFixedPoint pts[], int depth)
{
	hsFixed	nx = normal->fX;
	hsFixed	ny = normal->fY;
	hsFixed	dx = pts[2].fX - pts[1].fX;
	hsFixed	dy = pts[2].fY - pts[1].fY;
	hsFixedPoint	tmp[5];

	if (Degenerate(nx, ny) || Degenerate(dx, dy)) {
		tmp[0] = pts[0];
		tmp[1] = pts[2];
		this->frame_line(*normal, tmp);
		dx = pts[2].fX - pts[0].fX;
		dy = pts[2].fY - pts[0].fY;
		SetLength(dx, dy, hsFixed1);
		normal->fX = dx;
		normal->fY = dy;
		return;
	}
	SetLength(dx, dy, hsFixed1);

	hsFixed	dot = hsFixMul(nx, dx) + hsFixMul(ny, dy);

	if (depth == 0 && dot < -0xE000) {
		//	a sharp turn: split where the curve turns most
		bool	split = false;
		hsFixed	ax = pts[0].fX - pts[1].fX - pts[1].fX + pts[2].fX;
		hsFixed	ay = pts[0].fY - pts[1].fY - pts[1].fY + pts[2].fY;
		hsFixed	bx = pts[1].fX - pts[0].fX;
		hsFixed	by = pts[1].fY - pts[0].fY;
		hsWide	num, den, w;

		num.Mul(bx, ax);
		w.Mul(by, ay);
		num.Add(&w);
		num.Negate();
		if (num.IsPos()) {
			den.Mul(ax, ax);
			w.Mul(ay, ay);
			den.Add(&w);
			if (num < den) {
				hsQuad::Subdivide(pts, tmp, num.FixDiv(&den));
				split = true;
			}
		}
		if (split) {
			this->frame_quad(normal, tmp, 1);
			this->frame_quad(normal, tmp + 2, 1);
			return;
		}
	}

	if (depth <= 6 && dot <= 0xB4FC) {
		tmp[0] = pts[0];
		tmp[1].Set((pts[0].fX + pts[1].fX) >> 1, (pts[0].fY + pts[1].fY) >> 1);
		tmp[3].Set((pts[1].fX + pts[2].fX) >> 1, (pts[1].fY + pts[2].fY) >> 1);
		tmp[2].Set((tmp[1].fX + tmp[3].fX) >> 1, (tmp[1].fY + tmp[3].fY) >> 1);
		tmp[4] = pts[2];
		this->frame_quad(normal, tmp, depth + 1);
		this->frame_quad(normal, tmp + 2, depth + 1);
		return;
	}

	normal->fX = dx;
	normal->fY = dy;

	hsFixed	bx = dy + ny;
	hsFixed	by = -(dx + nx);

	if (SetLength(bx, by, fRadius)) {
		hsFixed	ex = hsFixMul(fRadius, dx);
		hsFixed	ey = hsFixMul(fRadius, dy);

		fOuter.QuadTo(pts[1].fX + bx, pts[1].fY + by, pts[2].fX + ey, pts[2].fY - ex);
		fInner.QuadTo(pts[1].fX - bx, pts[1].fY - by, pts[2].fX - ey, pts[2].fY + ex);
	}
}

void Framer::frame_cubic(hsFixedPoint* normal, const hsFixedPoint pts[], int depth)
{
	hsFixed	nx = normal->fX;
	hsFixed	ny = normal->fY;
	hsFixed	dx = pts[3].fX - pts[2].fX;
	hsFixed	dy = pts[3].fY - pts[2].fY;
	hsFixed	midX = pts[2].fX - pts[1].fX;
	hsFixed	midY = pts[2].fY - pts[1].fY;
	hsFixedPoint	tmp[7];

	if (depth <= 8) {
		bool	tinyNormal = Degenerate(nx, ny);
		bool	tinyEnd = Degenerate(dx, dy);

		if (tinyNormal) {
			if (tinyEnd) {
				tmp[0] = pts[0];
				tmp[1] = pts[3];
				this->frame_line(*normal, tmp);
				return;
			}
			nx = pts[2].fX - pts[0].fX;
			ny = pts[2].fY - pts[0].fY;
			SetLength(nx, ny, hsFixed1);
		} else if (tinyEnd) {
			dx = pts[3].fX - pts[1].fX;
			dy = pts[3].fY - pts[1].fY;
		}

		if (Degenerate(midX, midY) == false) {
			SetLength(midX, midY, hsFixed1);
			SetLength(dx, dy, hsFixed1);
			if (hsFixMul(nx, midX) + hsFixMul(ny, midY) > 0xAAA9 &&
				hsFixMul(midX, dx) + hsFixMul(midY, dy) > 0xAAA9)
				goto offset;
		}

		hsCubic::Subdivide(pts, tmp, hsFixed1 / 2);
		this->frame_cubic(normal, tmp, depth + 1);
		this->frame_cubic(normal, tmp + 3, depth + 1);
		return;
	}

offset:
	normal->fX = dx;
	normal->fY = dy;

	hsFixed	b1x = ny + midY;
	hsFixed	b1y = -midX - nx;
	hsFixed	b2x = dy + midY;
	hsFixed	b2y = -midX - dx;

	if (SetLength(b1x, b1y, fRadius) && SetLength(b2x, b2y, fRadius)) {
		hsFixed	ex = hsFixMul(fRadius, dx);
		hsFixed	ey = hsFixMul(fRadius, dy);

		fOuter.CurveTo(pts[1].fX + b1x, pts[1].fY + b1y, pts[2].fX + b2x, pts[2].fY + b2y, pts[3].fX + ey, pts[3].fY - ex);
		fInner.CurveTo(pts[1].fX - b1x, pts[1].fY - b1y, pts[2].fX - b2x, pts[2].fY - b2y, pts[3].fX - ey, pts[3].fY + ex);
	}
}

void Framer::frame_path(const hsPath& path)
{
	hsPathIterator	iter(&path, false);
	hsFixedPoint	pts[4];
	hsFixedPoint	normal;
	int				count = 0;
	hsPath::Verb	verb;

	while ((verb = iter.Next(pts)) != hsPath::kDone_PathVerb) {
		int	n;

		switch (verb) {
		case hsPath::kMoveTo_PathVerb:
			if (count > 1)
				this->end_cap(normal, pts[count - 1]);
			n = 1;
			goto next;
		case hsPath::kClose_PathVerb:
			if (count > 0)
				this->close_contour(&normal);
			n = 0;
			goto next;
		case hsPath::kLineTo_PathVerb:
			n = 2;
			break;
		case hsPath::kQuadTo_PathVerb:
			n = 3;
			break;
		case hsPath::kCurveTo_PathVerb:
			n = 4;
			break;
		default:
			hsThrowError(hsError::kInternal);
		}

		if (count == 1)
			normal = this->start_cap(pts);
		else
			this->frame_join(&normal, pts);

		if (n == 2)
			this->frame_line(normal, pts);
		else if (n == 3)
			this->frame_quad(&normal, pts, 0);
		else
			this->frame_cubic(&normal, pts, 0);
	next:
		count = n;
	}
	if (count > 1)
		this->end_cap(normal, pts[count - 1]);
}

void HSScan::Stroke(const hsPath* src, hsScalar radius, hsScalar miterScale, UInt32 strokeFlags, hsPath* dst)
{
	hsThrowIfBadParam(radius < 0 || miterScale < 0 || dst == nil);

	Framer	framer(radius, miterScale, strokeFlags, dst);

	framer.frame_path(*src);
}
