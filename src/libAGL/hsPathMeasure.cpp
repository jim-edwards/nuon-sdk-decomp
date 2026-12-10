// hsPathMeasure: lengths along a path's contour, and the points, tangents
// and pieces at given distances. Each line, quad or cubic of the contour
// becomes a segment; a curve's segment keeps a table of distances along
// it at evenly spaced t, which distances are looked up in.

#include "hsPathMeasure.h"
#include "hsPathMath.h"
#include "hsWide.h"
#include "hsExceptions.h"

class hsPathSegment {
public:
	enum {
		kLine,
		kQuad,
		kCubic
	};
	struct Pair {
		hsFixed	fDist;		// the distance along the segment
		hsFixed	fT;			// at this t
	};

	hsFixed			fLength;
	int				fType;
	hsFixedPoint	fPts[4];
	Pair*			fPairs;
	int				fPairCount;
	int				fPairAlloc;

				hsPathSegment();
				~hsPathSegment();

	hsFixed		SetLine(const hsFixedPoint* p0, const hsFixedPoint* p1);
	hsFixed		SetQuad(const hsFixedPoint* p0, const hsFixedPoint* p1, const hsFixedPoint* p2);
	hsFixed		SetCubic(const hsFixedPoint* p0, const hsFixedPoint* p1, const hsFixedPoint* p2,
						 const hsFixedPoint* p3);

	hsFixed		Dist2T(hsFixed distance) const;
	void		GetPosTan(hsFixed distance, hsFixedPoint* position, hsFixedPoint* tangent);
	void		EvalPosition(hsFixed t, hsFixedPoint* position);
	void		FillPairs(int count);
	hsFixed		GetSegment(hsFixed start, hsFixed length, hsPath* dst);
};

hsPathMeasure::hsPathMeasure() : fIter(nil), fSegCount(0), fSegArray(nil), fDirty(true)
{
}

hsPathMeasure::hsPathMeasure(hsPathIterator* iter) : fSegCount(0), fSegArray(nil)
{
	this->SetPath(iter);
}

hsPathMeasure::~hsPathMeasure()
{
	delete[] fSegArray;
}

void hsPathMeasure::SetPath(hsPathIterator* iter)
{
	fIter = iter;
	fDirty = true;
}

hsScalar hsPathMeasure::GetLength()
{
	this->AssureCache();
	return fTotalLength;
}

hsBool hsPathMeasure::GetPosTan(hsScalar distance, hsPoint* position, hsVector* tangent)
{
	hsBool	result = true;

	this->AssureCache();
	if (distance < 0) {
		distance = 0;
		result = false;
	}
	for (UInt32 i = 0; i < fSegCount; i++) {
		if (distance <= fSegArray[i].fLength) {
			fSegArray[i].GetPosTan(distance, position, tangent);
			return result;
		}
		distance -= fSegArray[i].fLength;
	}
	fSegArray[fSegCount - 1].GetPosTan(fSegArray[fSegCount - 1].fLength, position, tangent);
	return false;
}

// The lines and curves of the iterator's next contour
static int CountSegments(hsPathIterator* iter)
{
	if (iter == nil)
		return 0;

	hsPathIterator	copy = *iter;
	hsPath::Verb	verb;
	hsBool			first = true;
	int				count = 0;

	while ((verb = copy.Next(nil)) != hsPath::kDone_PathVerb) {
		switch (verb) {
		case hsPath::kMoveTo_PathVerb:
			if (first == false)
				return count;
			first = false;
			break;
		case hsPath::kLineTo_PathVerb:
		case hsPath::kQuadTo_PathVerb:
		case hsPath::kCurveTo_PathVerb:
			first = false;
			count++;
			break;
		}
	}
	return count;
}

void hsPathMeasure::AssureCache()
{
	if (fDirty) {
		fTotalLength = 0;
		delete[] fSegArray;
		fSegArray = nil;
		fSegCount = 0;

		UInt32	count = CountSegments(fIter);

		if (count) {
			hsPoint			pts[4];
			hsPath::Verb	verb;
			hsBool			first = true;

			fSegArray = new hsPathSegment[count];
			fSegCount = count;
			count = 0;
			while ((verb = fIter->Next(pts)) != hsPath::kDone_PathVerb) {
				if (verb == hsPath::kLineTo_PathVerb)
					fTotalLength += fSegArray[count++].SetLine(&pts[0], &pts[1]);
				else if (verb == hsPath::kQuadTo_PathVerb)
					fTotalLength += fSegArray[count++].SetQuad(&pts[0], &pts[1], &pts[2]);
				else if (verb == hsPath::kCurveTo_PathVerb)
					fTotalLength += fSegArray[count++].SetCubic(&pts[0], &pts[1], &pts[2], &pts[3]);
				else if (verb == hsPath::kMoveTo_PathVerb && first == false)
					break;
				first = false;
			}
			fDirty = false;
		}
	}
}

hsFixed hsPathSegment::SetLine(const hsFixedPoint* p0, const hsFixedPoint* p1)
{
	fType = kLine;
	fPts[0] = *p0;
	fPts[1] = *p1;
	return fLength = hsMagnitude32(p1->fX - p0->fX, p1->fY - p0->fY);
}

hsFixed hsPathSegment::SetQuad(const hsFixedPoint* p0, const hsFixedPoint* p1, const hsFixedPoint* p2)
{
	fType = kQuad;
	fPts[0] = *p0;
	fPts[1] = *p1;
	fPts[2] = *p2;
	this->FillPairs(8);
	return fLength;
}

hsFixed hsPathSegment::SetCubic(const hsFixedPoint* p0, const hsFixedPoint* p1, const hsFixedPoint* p2,
								const hsFixedPoint* p3)
{
	fType = kCubic;
	fPts[0] = *p0;
	fPts[1] = *p1;
	fPts[2] = *p2;
	fPts[3] = *p3;
	this->FillPairs(16);
	return fLength;
}

hsFixed hsPathSegment::Dist2T(hsFixed distance) const
{
	if (fType == kLine)
		return hsFixDiv(distance, fLength);

	const Pair*	pairs = fPairs;
	UInt32		count = fPairCount;

	for (UInt32 i = 1; i < count; i++)
		if (distance <= pairs[i].fDist)
			return hsFixMul(hsFixDiv(distance - pairs[i - 1].fDist, pairs[i].fDist - pairs[i - 1].fDist),
							pairs[i].fT - pairs[i - 1].fT) + pairs[i - 1].fT;
	return 0;
}

// The unit vector along (dx, dy), or none if it's too short
static inline void SetTangent(hsFixed dx, hsFixed dy, hsFixedPoint* tangent)
{
	hsWide	w, w2;

	w.Mul(dx, dx)->Add(w2.Mul(dy, dy));
	if (w.fHi == 0 && w.fLo <= 0x100000)
		tangent->Set(0, 0);
	else {
		hsFixed	length = w.Sqrt();

		tangent->fX = hsFixDiv(dx, length);
		tangent->fY = hsFixDiv(dy, length);
	}
}

void hsPathSegment::GetPosTan(hsFixed distance, hsFixedPoint* position, hsFixedPoint* tangent)
{
	hsFixed	t = 0;
	hsFixed	dx, dy;

	if (fType == kLine) {
		dx = fPts[1].fX - fPts[0].fX;
		dy = fPts[1].fY - fPts[0].fY;

		if (position) {
			t = hsFixDiv(distance, fLength);
			position->Set(hsFixMul(t, dx) + fPts[0].fX, hsFixMul(t, dy) + fPts[0].fY);
		}
		if (tangent)
			SetTangent(dx, dy, tangent);
	} else {
		const Pair*	pairs = fPairs;
		UInt32		count = fPairCount;

		for (UInt32 i = 1; i < count; i++)
			if (distance <= pairs[i].fDist) {
				t = pairs[i - 1].fT + hsFixMul(hsFixDiv(distance - pairs[i - 1].fDist,
														pairs[i].fDist - pairs[i - 1].fDist),
												pairs[i].fT - pairs[i - 1].fT);
				break;
			}
		if (position)
			this->EvalPosition(t, position);
		if (tangent) {
			if (fType == kQuad) {
				dx = hsFixMul(t, fPts[0].fX - (fPts[1].fX << 1) + fPts[2].fX) + fPts[1].fX - fPts[0].fX;
				dy = hsFixMul(t, fPts[0].fY - (fPts[1].fY << 1) + fPts[2].fY) + fPts[1].fY - fPts[0].fY;
			} else {
				dx = hsFixMul(t, hsFixMul(t, 3 * (3 * (fPts[1].fX - fPts[2].fX) - fPts[0].fX + fPts[3].fX))
								+ 6 * (fPts[0].fX - (fPts[1].fX << 1) + fPts[2].fX))
					+ 3 * (fPts[1].fX - fPts[0].fX);
				dy = hsFixMul(t, hsFixMul(t, 3 * (3 * (fPts[1].fY - fPts[2].fY) - fPts[0].fY + fPts[3].fY))
								+ 6 * (fPts[0].fY - (fPts[1].fY << 1) + fPts[2].fY))
					+ 3 * (fPts[1].fY - fPts[0].fY);
			}
			SetTangent(dx, dy, tangent);
		}
	}
}

void hsPathSegment::EvalPosition(hsFixed t, hsFixedPoint* position)
{
	if (fType == kLine)
		position->Set(hsFixMul(fPts[1].fX - fPts[0].fX, t) + fPts[0].fX,
					  hsFixMul(fPts[1].fY - fPts[0].fY, t) + fPts[0].fY);
	else if (fType == kQuad)
		position->Set(hsFixMul(t, hsFixMul(t, fPts[0].fX - (fPts[1].fX << 1) + fPts[2].fX)
								+ ((fPts[1].fX - fPts[0].fX) << 1)) + fPts[0].fX,
					  hsFixMul(t, hsFixMul(t, fPts[0].fY - (fPts[1].fY << 1) + fPts[2].fY)
								+ ((fPts[1].fY - fPts[0].fY) << 1)) + fPts[0].fY);
	else
		position->Set(hsFixMul(t, hsFixMul(t, hsFixMul(t, 3 * (fPts[1].fX - fPts[2].fX) - fPts[0].fX + fPts[3].fX)
											+ 3 * (fPts[0].fX - (fPts[1].fX << 1) + fPts[2].fX))
								+ 3 * (fPts[1].fX - fPts[0].fX)) + fPts[0].fX,
					  hsFixMul(t, hsFixMul(t, hsFixMul(t, 3 * (fPts[1].fY - fPts[2].fY) - fPts[0].fY + fPts[3].fY)
											+ 3 * (fPts[0].fY - (fPts[1].fY << 1) + fPts[2].fY))
								+ 3 * (fPts[1].fY - fPts[0].fY)) + fPts[0].fY);
}

// Measures the curve with count points, at t evenly spaced from 0 to 1
void hsPathSegment::FillPairs(int count)
{
	if (count == 0) {
		delete[] fPairs;
		fPairs = nil;
		fPairAlloc = 0;
	} else if (count > fPairAlloc) {
		delete[] fPairs;
		fPairs = new Pair[count];
		fPairAlloc = count;
	}
	fPairCount = count;

	hsFixed			dt = hsFixDiv(hsFixed1, hsIntToFixed(count - 1));
	hsFixed			t = 0;
	hsFixed			distance = t;
	hsFixedPoint	prev;

	fPairs[0].fDist = distance;
	fPairs[0].fT = distance;
	this->EvalPosition(distance, &prev);
	for (int i = 1; i < count; i++) {
		hsFixedPoint	pt;

		t += dt;
		this->EvalPosition(t, &pt);
		distance += hsMagnitude32(pt.fX - prev.fX, pt.fY - prev.fY);
		fPairs[i].fDist = distance;
		fPairs[i].fT = t;
		prev = pt;
	}
	fLength = distance;
}

// Appends the piece from start that's length long (or to the end); returns
// the length appended
hsFixed hsPathSegment::GetSegment(hsFixed start, hsFixed length, hsPath* dst)
{
	hsFixed			stop = start + length;
	hsBool			pastEnd = stop > fLength;
	hsFixed			t[2];
	hsFixedPoint	pts[4];

	t[0] = this->Dist2T(start);
	t[1] = pastEnd ? hsFixed1 : this->Dist2T(stop);

	if (fType == kLine) {
		if (pastEnd)
			dst->LineTo(fPts[1]);
		else {
			this->EvalPosition(t[1], &pts[0]);
			dst->LineTo(pts[0]);
		}
	} else if (fType == kQuad) {
		hsPathMath::QuadSegment(&fPts[0], &fPts[1], &fPts[2], t, pts);
		dst->QuadTo(pts[1], pts[2]);
	} else {
		hsPathMath::CubicSegment(&fPts[0], &fPts[1], &fPts[2], &fPts[3], t, pts);
		dst->CurveTo(pts[1], pts[2], pts[3]);
	}
	return pastEnd ? fLength - start : length;
}

void hsPathMeasure::GetSegment(hsScalar startDistance, hsScalar stopDistance, hsPath* segment, hsBool newContour)
{
	this->AssureCache();
	if (startDistance < 0)
		startDistance = 0;
	if (stopDistance > fTotalLength)
		stopDistance = fTotalLength;
	if (startDistance >= fTotalLength || stopDistance <= 0 || startDistance >= stopDistance)
		return;

	hsFixed	length = stopDistance - startDistance;

	for (UInt32 i = 0; i < fSegCount; i++) {
		if (startDistance <= fSegArray[i].fLength) {
			hsPoint	pt;

			fSegArray[i].GetPosTan(startDistance, &pt, nil);
			if (newContour)
				segment->MoveTo(pt);
			length -= fSegArray[i].GetSegment(startDistance, length, segment);
			for (i++; length > 0 && i < fSegCount; i++)
				length -= fSegArray[i].GetSegment(0, length, segment);
			return;
		}
		startDistance -= fSegArray[i].fLength;
	}
}

hsBool hsPathMeasure::NextContour()
{
	if (fIter && fIter->IsDone() == false) {
		fDirty = true;
		return true;
	}
	return false;
}

inline hsPathSegment::~hsPathSegment()
{
	delete[] fPairs;
}

inline hsPathSegment::hsPathSegment() : fPairs(nil), fPairCount(0), fPairAlloc(0)
{
}
