// hsGExtrude: extrudes a path along a vector. hsGExtrudePath walks the path
// rotated so the vector lies along x, keeping the pieces whose tangent turns
// one way (splitting curves at their extremes); hsGDrawExtrude sweeps each of
// those contours along the vector and draws the result.

#include "hsGExtrude.h"
#include "hsPath.h"
#include "hsCubic.h"
#include "hsMatrix33.h"
#include "RawDraw.h"

class ExtrudeWalker {
public:
	hsPath&	fPath;
	hsBool	fStarted;

			ExtrudeWalker(hsPath& path);

	void	line(const hsPoint pts[2], const hsPoint dst[2]);
	void	addQuad(const hsPoint pts[3], hsFixed t, const hsPoint dst[3]);
	void	quad(const hsPoint pts[3], const hsPoint dst[3]);
	void	addCubic(const hsPoint pts[4], hsFixed t, const hsPoint dst[4]);
	void	cubic(const hsPoint pts[4], const hsPoint dst[4]);
};

ExtrudeWalker::ExtrudeWalker(hsPath& path) : fPath(path)
{
	fStarted = false;
}

void ExtrudeWalker::line(const hsPoint pts[2], const hsPoint dst[2])
{
	hsFixed	dx = pts[1].fX - pts[0].fX;
	hsFixed	dy = pts[1].fY - pts[0].fY;
	hsFixed	length = hsMagnitude32(dx, dy);

	if (length == 0)
		return;

	dx = hsFixDiv(dx, length);
	dy = hsFixDiv(dy, length);

	if (fStarted == false)
	{	if (dy > 0)
		{	fPath.MoveTo(dst[0]);
			fPath.LineTo(dst[1]);
			fStarted = true;
		}
	}
	else if (dy <= 0)
		fStarted = false;
	else
		fPath.LineTo(dst[1]);
}

void ExtrudeWalker::addQuad(const hsPoint pts[3], hsFixed t, const hsPoint dst[3])
{
	hsFixed	dy = hsFixMul(pts[0].fY - 2 * pts[1].fY + pts[2].fY, t) + pts[1].fY - pts[0].fY;
	hsBool	visible = dy > 0;

	if (fStarted == false)
	{	if (visible)
		{	fPath.MoveTo(dst[0]);
			fPath.QuadTo(dst[1], dst[2]);
			fStarted = true;
		}
	}
	else if (!visible)
		fStarted = false;
	else
		fPath.QuadTo(dst[1], dst[2]);
}

void ExtrudeWalker::quad(const hsPoint pts[3], const hsPoint dst[3])
{
	hsFixed	t;

	if (hsQuad::DivideAtMax(pts[0].fY, pts[1].fY, pts[2].fY, &t) == false)
		this->addQuad(pts, hsFixed1 / 2, dst);
	else
	{	hsPoint	tmp[5];

		hsQuad::Subdivide(dst, tmp, t);
		this->addQuad(pts, t / 2, &tmp[0]);
		this->addQuad(pts, (t + hsFixed1) / 2, &tmp[2]);
	}
}

void ExtrudeWalker::addCubic(const hsPoint pts[4], hsFixed t, const hsPoint dst[4])
{
	hsFixed	s = hsFixed1 - t;
	hsFixed	tt = hsFixMul(t, t);
	hsFixed	ts = hsFixMul(t, s);
	hsFixed	ss = hsFixMul(s, s);
	hsFixed	dy = hsFixMul(pts[1].fY - pts[0].fY, ss) + 2 * hsFixMul(pts[2].fY - pts[1].fY, ts)
				+ hsFixMul(pts[3].fY - pts[2].fY, tt);
	hsBool	visible = dy > 0;

	if (fStarted == false)
	{	if (visible)
		{	fPath.MoveTo(dst[0]);
			fPath.CurveTo(dst[1], dst[2], dst[3]);
			fStarted = true;
		}
	}
	else if (!visible)
		fStarted = false;
	else
		fPath.CurveTo(dst[1], dst[2], dst[3]);
}

void ExtrudeWalker::cubic(const hsPoint pts[4], const hsPoint dst[4])
{
	hsFixed	t[2];
	int		count = hsCubic::DivideAtMax(pts[0].fY, pts[1].fY, pts[2].fY, pts[3].fY, t);

	if (count == 0)
		this->addCubic(pts, hsFixed1 / 2, dst);
	else
	{	hsPoint	tmp[7];

		hsCubic::Subdivide(dst, tmp, t[0]);
		this->addCubic(pts, t[0] / 2, &tmp[0]);
		if (count == 1)
			this->addCubic(pts, (t[0] + hsFixed1) / 2, &tmp[3]);
		else
		{	hsFixed	t1 = hsFixDiv(t[1] - t[0], hsFixed1 - t[0]);

			if (t1 < hsFixed1)
			{	hsPoint	tmp2[7];

				hsCubic::Subdivide(&tmp[3], tmp2, t1);
				this->addCubic(pts, (t[0] + t[1]) / 2, &tmp2[0]);
				this->addCubic(pts, (t[1] + hsFixed1) / 2, &tmp2[3]);
			}
			else
				this->addCubic(pts, (t[0] + hsFixed1) / 2, &tmp[3]);
		}
	}
}

void hsGExtrudePath(const hsPath* src, hsScalar mx, hsScalar my, hsPath* result)
{
	hsFixed	length = hsMagnitude32(mx, my);

	if (length == 0)
	{	*result = *src;
		return;
	}

	hsFixed		cosine = hsFixDiv(mx, length);
	hsFixed		sine = hsFixDiv(my, length);
	hsPath		rotated;
	hsMatrix33	m;

	m.SetRotate(cosine, -sine, 0, 0);
	rotated.Transform(&m, src);

	hsPathIterator	iter(src, false);
	hsPathIterator	rotIter(&rotated, false);
	hsPoint			rpts[4], pts[4];
	ExtrudeWalker	walker(*result);
	hsPath::Verb	verb;

	while ((verb = rotIter.Next(rpts)) != hsPath::kDone_PathVerb)
	{	iter.Next(pts);
		switch (verb) {
		case hsPath::kMoveTo_PathVerb:
			walker.fStarted = false;
			break;
		case hsPath::kLineTo_PathVerb:
			walker.line(rpts, pts);
			break;
		case hsPath::kQuadTo_PathVerb:
			walker.quad(rpts, pts);
			break;
		case hsPath::kCurveTo_PathVerb:
			walker.cubic(rpts, pts);
			break;
		case hsPath::kDone_PathVerb:
		case hsPath::kClose_PathVerb:
			break;
		}
	}
}

void hsGDrawExtrude(const hsPath* src, hsScalar mx, hsScalar my, const AlphaMask::RawDraw* rd)
{
	hsPath	path;

	hsGExtrudePath(src, mx, my, &path);

	hsPathIterator	iter(&path, false);
	hsPath			contour;

	while (iter.NextContour(&contour))
	{	hsPath	sweep(contour);

		sweep.Translate(mx, my);
		sweep.RLineTo(-mx, -my);
		sweep.ReversePathTo(&contour);
		sweep.Close();
		rd->drawPath(sweep);
	}
}
