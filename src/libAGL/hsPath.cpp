// hsPath.cpp: paths of lines, quadratic and cubic curves, kept as an array
// of points and an array of verbs (one per segment), their bounds,
// transformation and subdivision, and the iterator that walks them.
//
// fContourCount counts the points of the current contour: MoveTo only
// records the point (count 1), and the first segment after it adds it to
// the path.

#include "hsPath.h"
#include "hsCubic.h"
#include "hsMemory.h"
#include "hsExceptions.h"

hsPath::hsPath() : fPathFlags(0)
{
	this->Reset();
}

hsPath::hsPath(UInt32 pathFlags) : fPathFlags(pathFlags)
{
	this->Reset();
}

hsPath::hsPath(const hsPath& src)
{
	*this = src;
}

hsPath::~hsPath()
{
}

void hsPath::Reset()
{
	fPts.Reset();
	fFlags.Reset();
	fMoveTo.Set(0, 0);
	fContourCount = 0;
}

hsBool hsPath::IsEmpty() const
{
	return fPts.Count() == 0;
}

void hsPath::SetFlags(UInt32 flags)
{
	fPathFlags = flags & kEOFill_PathFlag;
}

void hsPath::MoveTo(hsScalar x, hsScalar y)
{
	fMoveTo.Set(x, y);
	fContourCount = 1;
}

void hsPath::MoveTo(const hsPoint& pt)
{
	this->MoveTo(pt.fX, pt.fY);
}

void hsPath::LineTo(hsScalar x, hsScalar y)
{
	if (fContourCount == 1) {
		fPts.Append(fMoveTo);
		fFlags.Append(kMoveTo_PathVerb);
		fContourCount = 1;
	}
	fPts.Append()->Set(x, y);
	fFlags.Append(kLineTo_PathVerb);
	fContourCount += 1;
}

void hsPath::LineTo(const hsPoint& pt)
{
	this->LineTo(pt.fX, pt.fY);
}

void hsPath::PolyTo(int count, const hsPoint pts[])
{
	if (count <= 0 || pts == nil)
		return;

	if (fContourCount == 1)
		count += 1;

	hsPoint*	p = fPts.AppendCount(count);
	char*		f = fFlags.AppendCount(count);

	if (fContourCount == 1) {
		*p++ = fMoveTo;
		*f++ = kMoveTo_PathVerb;
		count -= 1;
	}
	for (int i = 0; i < count; i++) {
		p[i] = pts[i];
		f[i] = kLineTo_PathVerb;
	}
	fContourCount += count;
}

void hsPath::QuadTo(hsScalar x0, hsScalar y0, hsScalar x1, hsScalar y1)
{
	if (fContourCount == 1) {
		fPts.Append(fMoveTo);
		fFlags.Append(kMoveTo_PathVerb);
		fContourCount = 1;
	}

	hsPoint*	p = fPts.AppendCount(2);

	p[0].Set(x0, y0);
	p[1].Set(x1, y1);
	fFlags.Append(kQuadTo_PathVerb);
	fContourCount += 2;
}

void hsPath::QuadTo(const hsPoint& p0, const hsPoint& p1)
{
	this->QuadTo(p0.fX, p0.fY, p1.fX, p1.fY);
}

void hsPath::CurveTo(hsScalar x0, hsScalar y0, hsScalar x1, hsScalar y1, hsScalar x2, hsScalar y2)
{
	if (fContourCount == 1) {
		fPts.Append(fMoveTo);
		fFlags.Append(kMoveTo_PathVerb);
		fContourCount = 1;
	}

	hsPoint*	p = fPts.AppendCount(3);

	p[0].Set(x0, y0);
	p[1].Set(x1, y1);
	p[2].Set(x2, y2);
	fFlags.Append(kCurveTo_PathVerb);
	fContourCount += 3;
}

void hsPath::CurveTo(const hsPoint& p0, const hsPoint& p1, const hsPoint& p2)
{
	this->CurveTo(p0.fX, p0.fY, p1.fX, p1.fY, p2.fX, p2.fY);
}

void hsPath::Close()
{
	if (fContourCount > 1)
		fFlags.Append(kClose_PathVerb);
	fContourCount = 0;
}

hsBool hsPath::GetFirstPt(hsPoint* firstPt) const
{
	if (fContourCount == 0)
		return false;
	if (fContourCount == 1)
		*firstPt = fMoveTo;
	else
		*firstPt = fPts[0];
	return true;
}

hsBool hsPath::GetLastPt(hsPoint* lastPt) const
{
	if (fContourCount == 0)
		return false;
	if (fContourCount == 1)
		*lastPt = fMoveTo;
	else
		*lastPt = fPts[fPts.Count() - 1];
	return true;
}

void hsPath::PathTo(const hsPath* contour)
{
	if (fContourCount == 0 || contour->fContourCount <= 1)
		return;

	const char*		flags = contour->fFlags.FirstIter();
	UInt32			count = contour->fFlags.Count();
	const hsPoint*	pts = contour->fPts.FirstIter() + 1;

	for (UInt32 i = 1; i < count; i++) {
		switch (flags[i]) {
		case kLineTo_PathVerb:
			this->LineTo(pts[0].fX, pts[0].fY);
			pts += 1;
			break;
		case kQuadTo_PathVerb:
			this->QuadTo(pts[0].fX, pts[0].fY, pts[1].fX, pts[1].fY);
			pts += 2;
			break;
		case kCurveTo_PathVerb:
			this->CurveTo(pts[0].fX, pts[0].fY, pts[1].fX, pts[1].fY, pts[2].fX, pts[2].fY);
			pts += 3;
			break;
		default:
			return;
		}
	}
}

void hsPath::ReversePathTo(const hsPath* contour)
{
	if (fContourCount == 0)
		return;

	const char*		flags = contour->fFlags.FirstIter();
	UInt32			count = contour->fFlags.Count();
	const hsPoint*	pts = contour->fPts.FirstIter() + 1;
	UInt32			i;

	for (i = 1; i < count; i++) {
		switch (flags[i]) {
		case kLineTo_PathVerb:
			pts += 1;
			break;
		case kQuadTo_PathVerb:
			pts += 2;
			break;
		case kCurveTo_PathVerb:
			pts += 3;
			break;
		default:
			goto REVERSE;
		}
	}
REVERSE:
	pts -= 1;
	for (i -= 1; i != 0; i--) {
		switch (flags[i]) {
		case kLineTo_PathVerb:
			this->LineTo(pts[-1]);
			pts -= 1;
			break;
		case kQuadTo_PathVerb:
			this->QuadTo(pts[-1], pts[-2]);
			pts -= 2;
			break;
		case kCurveTo_PathVerb:
			this->CurveTo(pts[-1], pts[-2], pts[-3]);
			pts -= 3;
			break;
		}
	}
}

//////////////////////////////////////////////////////////////////////////////

static inline void UnionExactQuadX(const hsPoint pts[3], hsRect* bounds)
{
	hsPoint	tmp[5];

	if (hsQuad::DivideXMax(pts, &tmp[1]) == false)
		bounds->Union(3, pts);
	else {
		tmp[0] = pts[0];
		bounds->Union(3, tmp);
		bounds->Union(3, &tmp[2]);
	}
}

static void UnionExactQuadBounds(const hsPoint pts[3], hsRect* bounds)
{
	hsPoint	tmp[5];

	if (hsQuad::DivideYMax(pts, &tmp[1]) == false)
		UnionExactQuadX(pts, bounds);
	else {
		tmp[0] = pts[0];
		UnionExactQuadX(tmp, bounds);
		UnionExactQuadX(&tmp[2], bounds);
	}
}

static void UnionExactCubicX(const hsPoint pts[4], hsRect* bounds)
{
	hsPoint	tmp[10];
	int		count = hsCubic::DivideXMax(pts, &tmp[1]);

	if (count == 0)
		bounds->Union(4, pts);
	else {
		tmp[0] = pts[0];
		bounds->Union(4, tmp);
		if (count == 1) {
			tmp[6] = pts[3];
			bounds->Union(4, &tmp[3]);
		} else {
			tmp[9] = pts[3];
			bounds->Union(4, &tmp[3]);
			bounds->Union(4, &tmp[6]);
		}
	}
}

static void UnionExactCubicBounds(const hsPoint pts[4], hsRect* bounds)
{
	hsPoint	tmp[10];
	int		count = hsCubic::DivideYMax(pts, &tmp[1]);

	if (count == 0)
		UnionExactCubicX(pts, bounds);
	else {
		tmp[0] = pts[0];
		UnionExactCubicX(tmp, bounds);
		if (count == 1) {
			tmp[6] = pts[3];
			UnionExactCubicX(&tmp[3], bounds);
		} else {
			tmp[9] = pts[3];
			UnionExactCubicX(&tmp[3], bounds);
			UnionExactCubicX(&tmp[6], bounds);
		}
	}
}

void hsPath::GetBounds(hsRect* bounds, hsBool exact) const
{
	if (bounds == nil)
		return;

	int	count = fPts.Count();

	if (count == 0) {
		bounds->Set(0, 0, 0, 0);
		return;
	}

	if (exact) {
		hsPathIterator	iter(this, false);
		hsBool			first = true;
		hsPoint			pts[4];
		Verb			verb;

		while ((verb = iter.Next(pts)) != kDone_PathVerb) {
			if (first) {
				bounds->Set(pts[0].fX, pts[0].fY, pts[0].fX, pts[0].fY);
				first = false;
			}
			switch (verb) {
			case kMoveTo_PathVerb:
				bounds->Union(&pts[0]);
				break;
			case kLineTo_PathVerb:
				bounds->Union(&pts[1]);
				break;
			case kQuadTo_PathVerb:
				UnionExactQuadBounds(pts, bounds);
				break;
			case kCurveTo_PathVerb:
				UnionExactCubicBounds(pts, bounds);
				break;
			case kClose_PathVerb:
				break;
			default:
				hsThrowError(hsError::kInternal);
			}
		}
	} else
		bounds->Set(count, fPts.FirstIter());
}

hsBool hsPath::IsRect(hsRect* rect) const
{
	int	count = fPts.Count();

	if ((unsigned)(count - 4) > 1)
		return false;

	hsPathIterator	iter(this, false);
	hsPoint			pts[4];
	hsPoint			corner[4];

	if (iter.Next(pts) != kMoveTo_PathVerb)
		return false;
	corner[0] = pts[0];
	if (iter.Next(pts) != kLineTo_PathVerb)
		return false;
	corner[1] = pts[1];
	if (iter.Next(pts) != kLineTo_PathVerb)
		return false;
	corner[2] = pts[1];
	if (iter.Next(pts) != kLineTo_PathVerb)
		return false;
	corner[3] = pts[1];
	if (count == 5) {
		if (iter.Next(pts) != kLineTo_PathVerb)
			return false;
		if (pts[1] != corner[0])
			return false;
	}

	if (corner[0].fX == corner[1].fX) {
		if (corner[1].fY == corner[2].fY && corner[2].fX == corner[3].fX && corner[3].fY == corner[0].fY) {
			if (rect)
				rect->Set(4, corner);
			return true;
		}
	} else if (corner[1].fX == corner[2].fX && corner[2].fY == corner[3].fY && corner[3].fX == corner[0].fX) {
		if (rect)
			rect->Set(4, corner);
		return true;
	}
	return false;
}

hsPath& hsPath::operator=(const hsPath& src)
{
	fPts = src.fPts;
	fFlags = src.fFlags;
	fMoveTo = src.fMoveTo;
	fContourCount = src.fContourCount;
	fPathFlags = src.fPathFlags;
	return *this;
}

void hsPath::Transform(const hsMatrix* matrix, const hsPath* src)
{
	hsThrowIfNilParam(matrix);

	if (src == nil)
		src = this;
	if (src != this) {
		fPts.SetCount(src->fPts.Count());
		fFlags = src->fFlags;
		fContourCount = src->fContourCount;
		fPathFlags = src->fPathFlags;
	}
	matrix->MapPoints(src->fPts.Count(), src->fPts.FirstIter(), fPts.FirstIter());
	matrix->MapPoints(1, &src->fMoveTo, &fMoveTo);
}

void hsPath::Transform(const hsTransformer& xf, const hsPath* src)
{
	if (src == nil)
		src = this;
	if (src != this) {
		fPts.SetCount(src->fPts.Count());
		fFlags = src->fFlags;
		fContourCount = src->fContourCount;
		fPathFlags = src->fPathFlags;
	}
	xf.MapPoints(src->fPts.Count(), src->fPts.FirstIter(), fPts.FirstIter());
	xf.MapPoints(1, &src->fMoveTo, &fMoveTo);
}

void hsPath::Translate(hsScalar dx, hsScalar dy, const hsPath* src)
{
	if (dx || dy) {
		hsMatrix	matrix;

		this->Transform(matrix.SetTranslate(dx, dy), src);
	} else if (src)
		*this = *src;
}

//////////////////////////////////////////////////////////////////////////////

static void SubdivideCurveTo(hsPath* path, const hsPoint pts[4], int level)
{
	if (level > 0) {
		hsPoint	tmp[7];

		tmp[0] = pts[0];
		tmp[1].fX = (pts[0].fX + pts[1].fX) >> 1;
		tmp[1].fY = (pts[0].fY + pts[1].fY) >> 1;
		tmp[5].fX = (pts[2].fX + pts[3].fX) >> 1;
		tmp[5].fY = (pts[2].fY + pts[3].fY) >> 1;

		hsScalar	x12 = (pts[1].fX + pts[2].fX) >> 1;
		hsScalar	y12 = (pts[1].fY + pts[2].fY) >> 1;

		tmp[2].fX = (tmp[1].fX + x12) >> 1;
		tmp[2].fY = (tmp[1].fY + y12) >> 1;
		tmp[4].fX = (x12 + tmp[5].fX) >> 1;
		tmp[4].fY = (y12 + tmp[5].fY) >> 1;
		tmp[3].fX = (tmp[2].fX + tmp[4].fX) >> 1;
		tmp[3].fY = (tmp[2].fY + tmp[4].fY) >> 1;
		tmp[6] = pts[3];
		SubdivideCurveTo(path, tmp, level - 1);
		SubdivideCurveTo(path, &tmp[3], level - 1);
	} else
		path->CurveTo(pts[1], pts[2], pts[3]);
}

static void SubdivideQuadTo(hsPath* path, const hsPoint pts[3], int level)
{
	if (level > 0) {
		hsPoint	tmp[5];

		tmp[0] = pts[0];
		tmp[4] = pts[2];

		hsScalar	a = (pts[0].fX + pts[1].fX) >> 1;
		hsScalar	b = (pts[1].fX + pts[2].fX) >> 1;

		tmp[1].fX = a;
		tmp[2].fX = (a + b) >> 1;
		tmp[3].fX = b;

		hsScalar	c = (pts[0].fY + pts[1].fY) >> 1;
		hsScalar	d = (pts[1].fY + pts[2].fY) >> 1;

		tmp[1].fY = c;
		tmp[2].fY = (c + d) >> 1;
		tmp[3].fY = d;
		SubdivideQuadTo(path, tmp, level - 1);
		SubdivideQuadTo(path, &tmp[2], level - 1);
	} else
		path->QuadTo(pts[1], pts[2]);
}

void hsPath::Subdivide(int level)
{
	if (level <= 0)
		return;
	if (level > 4)
		level = 4;

	hsPath			src(*this);
	hsPathIterator	iter(&src, false);
	hsPoint			pts[4];
	Verb			verb;

	this->Reset();
	while ((verb = iter.Next(pts)) != kDone_PathVerb) {
		switch (verb) {
		case kMoveTo_PathVerb:
			this->MoveTo(pts[0]);
			break;
		case kLineTo_PathVerb: {
			hsScalar	x0 = pts[0].fX;
			hsScalar	y0 = pts[0].fY;
			hsScalar	x1 = pts[1].fX;
			hsScalar	y1 = pts[1].fY;
			hsScalar	dx = (x1 - x0) / 3;
			hsScalar	dy = (y1 - y0) / 3;
			hsPoint		cubic[4];

			cubic[0].Set(x0, y0);
			x0 += dx;
			y0 += dy;
			cubic[1].Set(x0, y0);
			x0 += dx;
			y0 += dy;
			cubic[2].Set(x0, y0);
			cubic[3].Set(x1, y1);
			if (level == 1)
				this->CurveTo(cubic[1], cubic[2], cubic[3]);
			else
				SubdivideCurveTo(this, cubic, level - 1);
		}	break;
		case kQuadTo_PathVerb:
			SubdivideQuadTo(this, pts, level);
			break;
		case kCurveTo_PathVerb:
			SubdivideCurveTo(this, pts, level);
			break;
		case kClose_PathVerb:
			this->Close();
			break;
		default:
			hsThrowError(hsError::kInternal);
		}
	}
}

static inline hsBool TooLong(const hsPoint& a, const hsPoint& b, hsScalar length)
{
	hsVector	v = b - a;

	return v.Magnitude() > length;
}

static void addLine(hsPath& path, const hsPoint pts[2], hsScalar length, int level)
{
	if (--level >= 0 && TooLong(pts[0], pts[1], length)) {
		hsPoint	tmp[3];

		tmp[0] = pts[0];
		tmp[1] = hsPoint::Average(pts[0], pts[1]);
		tmp[2] = pts[1];
		addLine(path, tmp, length, level);
		addLine(path, &tmp[1], length, level);
	} else
		path.LineTo(pts[1]);
}

static void addCurve(hsPath& path, const hsPoint pts[4], hsScalar length, int level)
{
	if (--level >= 0)
		for (int i = 0; i < 3; i++)
			for (int j = i + 1; j < 3; j++)
				if (TooLong(pts[i], pts[j], length)) {
					hsPoint	tmp[7];

					hsCubic::Subdivide(pts, tmp, 0);
					addCurve(path, tmp, length, level);
					addCurve(path, &tmp[3], length, level);
					return;
				}
	path.CurveTo(pts[1], pts[2], pts[3]);
}

static void addQuad(hsPath& path, const hsPoint pts[3], hsScalar length, int level)
{
	if (--level >= 0)
		for (int i = 0; i < 2; i++)
			for (int j = i + 1; j < 2; j++)
				if (TooLong(pts[i], pts[j], length)) {
					hsPoint	tmp[5];

					tmp[0] = pts[0];
					tmp[1] = hsPoint::Average(pts[0], pts[1]);
					tmp[3] = hsPoint::Average(pts[1], pts[2]);
					tmp[2] = hsPoint::Average(tmp[1], tmp[3]);
					tmp[4] = pts[2];
					addQuad(path, tmp, length, level);
					addQuad(path, &tmp[2], length, level);
					return;
				}
	path.QuadTo(pts[1], pts[2]);
}

void hsPath::Subdivide(hsScalar length, int level)
{
	hsPath			src(*this);
	hsPathIterator	iter(&src, false);
	hsPoint			pts[4];
	Verb			verb;

	this->Reset();
	while ((verb = iter.Next(pts)) != kDone_PathVerb) {
		switch (verb) {
		case kMoveTo_PathVerb:
			this->MoveTo(pts[0]);
			break;
		case kLineTo_PathVerb: {
			hsScalar	x0 = pts[0].fX;
			hsScalar	y0 = pts[0].fY;
			hsScalar	x1 = pts[1].fX;
			hsScalar	y1 = pts[1].fY;
			hsScalar	dx = (x1 - x0) / 3;
			hsScalar	dy = (y1 - y0) / 3;
			hsPoint		cubic[4];

			cubic[0].Set(x0, y0);
			x0 += dx;
			y0 += dy;
			cubic[1].Set(x0, y0);
			x0 += dx;
			y0 += dy;
			cubic[2].Set(x0, y0);
			cubic[3].Set(x1, y1);
			addCurve(*this, cubic, length, level);
		}	break;
		case kQuadTo_PathVerb:
			addQuad(*this, pts, length, level);
			break;
		case kCurveTo_PathVerb:
			addCurve(*this, pts, length, level);
			break;
		case kClose_PathVerb:
			this->Close();
			break;
		default:
			hsThrowError(hsError::kInternal);
		}
	}
}

int operator==(const hsPath& a, const hsPath& b)
{
	if (a.fContourCount != b.fContourCount || a.fPathFlags != b.fPathFlags || a.fMoveTo != b.fMoveTo ||
		a.fPts.Count() != b.fPts.Count() || a.fFlags.Count() != b.fFlags.Count())
		return false;
	return HSMemory::Equal(a.fPts.FirstIter(), b.fPts.FirstIter(), a.fPts.Count() * sizeof(hsPoint)) &&
		   HSMemory::Equal(a.fFlags.FirstIter(), b.fFlags.FirstIter(), a.fFlags.Count());
}

//////////////////////////////////////////////////////////////////////////////

hsPathIterator::hsPathIterator()
{
	fPath = nil;
}

hsPathIterator::hsPathIterator(const hsPath* path, hsBool forceClosed)
{
	fPath = nil;
	this->Reset(path, forceClosed);
}

void hsPathIterator::operator=(const hsPathIterator& src)
{
	fPath = src.fPath;
	fForceClosed = src.fForceClosed;
	fLastVerb = src.fLastVerb;
	fPIter = src.fPIter;
	fFIter = src.fFIter;
	fFirstPt = src.fFirstPt;
	fLastPt = src.fLastPt;
}

void hsPathIterator::Reset(const hsPath* path, hsBool forceClosed)
{
	fPath = path;
	fForceClosed = forceClosed;
	fLastVerb = hsPath::kDone_PathVerb;
	if (path) {
		fPIter = path->fPts.FirstIter();
		fFIter = path->fFlags.FirstIter();
		fFIterStop = path->fFlags.StopIter();
	}
}

hsBool hsPathIterator::CloseContour(hsPoint pts[4], hsBool closeVerb)
{
	if (fLastVerb == hsPath::kDone_PathVerb || fLastPt == fFirstPt)
		return false;
	if (closeVerb == false && fForceClosed == false)
		return false;
	if (pts) {
		pts[0] = fLastPt;
		pts[1] = fFirstPt;
	}
	fLastPt = fFirstPt;
	return true;
}

hsPath::Verb hsPathIterator::Next(hsPoint pts[4])
{
	hsPath::Verb	verb = hsPath::kDone_PathVerb;

	if (fPath == nil)
		return verb;

	if (fFIter < fFIterStop) {
		const hsPoint*	p = fPIter;

		verb = (hsPath::Verb)*fFIter++;
		switch (verb) {
		case hsPath::kMoveTo_PathVerb:
			if (this->CloseContour(pts, false))
				goto CLOSED;
			fLastPt = p[0];
			fFirstPt = fLastPt;
			if (pts)
				pts[0] = fLastPt;
			fPIter = p + 1;
			break;
		case hsPath::kLineTo_PathVerb:
			if (pts)
				pts[0] = fLastPt;
			fLastPt = p[0];
			if (pts)
				pts[1] = fLastPt;
			fPIter = p + 1;
			break;
		case hsPath::kQuadTo_PathVerb:
			if (pts) {
				pts[0] = fLastPt;
				pts[1] = p[0];
				pts[2] = p[1];
				fLastPt = p[1];
			} else
				fLastPt = p[1];
			fPIter = p + 2;
			break;
		case hsPath::kCurveTo_PathVerb:
			if (pts) {
				pts[0] = fLastPt;
				pts[1] = p[0];
				pts[2] = p[1];
				pts[3] = p[2];
				fLastPt = p[2];
			} else
				fLastPt = p[2];
			fPIter = p + 3;
			break;
		case hsPath::kClose_PathVerb:
			if (this->CloseContour(pts, true)) {
		CLOSED:
				fFIter -= 1;
				verb = hsPath::kLineTo_PathVerb;
			}
			break;
		default:
			hsThrowError(hsError::kInternal);
		}
		fLastVerb = verb;
		return verb;
	}

	if (this->CloseContour(pts, false))
		verb = hsPath::kLineTo_PathVerb;
	fLastVerb = hsPath::kDone_PathVerb;
	return verb;
}

hsBool hsPathIterator::NextContour(hsPath* contour)
{
	const char*		fiter = fFIter;
	const char*		stop = fFIterStop;
	const hsPoint*	piter = fPIter;
	hsBool			result = false;
	hsPath::Verb	verb = hsPath::kDone_PathVerb;

	if (fPath) {
		while (fiter < stop && *fiter != hsPath::kMoveTo_PathVerb)
			fiter++;
		if (fiter < stop) {
			verb = (hsPath::Verb)*fiter++;
			result = true;
			if (contour) {
				contour->Reset();
				contour->MoveTo(*piter);
			}
			piter += 1;
			while (fiter < stop && *fiter != hsPath::kMoveTo_PathVerb) {
				verb = (hsPath::Verb)*fiter++;
				switch (verb) {
				case hsPath::kLineTo_PathVerb:
					if (contour)
						contour->LineTo(*piter);
					piter += 1;
					break;
				case hsPath::kQuadTo_PathVerb:
					if (contour)
						contour->QuadTo(piter[0], piter[1]);
					piter += 2;
					break;
				case hsPath::kCurveTo_PathVerb:
					if (contour)
						contour->CurveTo(piter[0], piter[1], piter[2]);
					piter += 3;
					break;
				case hsPath::kClose_PathVerb:
					if (contour)
						contour->Close();
					goto DONE;
				default:
					hsThrowError(hsError::kInternal);
				}
			}
		DONE:
			if (fiter >= stop)
				verb = hsPath::kDone_PathVerb;
		}
	}
	fFIter = fiter;
	fPIter = piter;
	fLastVerb = verb;
	return result;
}

hsBool hsPathIterator::IsClosed()
{
	if (fPath) {
		const char*	f = fFIter;
		const char*	stop = fFIterStop;

		if (f < stop) {
			if (*f == hsPath::kMoveTo_PathVerb)
				f++;
			for (; f < stop; f++) {
				if (*f == hsPath::kMoveTo_PathVerb)
					return false;
				if (*f == hsPath::kClose_PathVerb)
					return true;
			}
		}
	}
	return false;
}

hsBool hsPathIterator::IsDone()
{
	return fPath == nil || fLastVerb == hsPath::kDone_PathVerb;
}
