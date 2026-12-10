// hsGTextOnPath: text drawn along a path. At affine quality each glyph is
// placed at its distance along the path and turned to the path's
// tangent; otherwise the text's outline, subdivided to the quality, has
// each point moved to the path.

#include "hsGTextOnPath.h"
#include "hsGDevice.h"
#include "hsGAttribute.h"
#include "hsPathMeasure.h"
#include "hsTemplates.h"
#include "hsExceptions.h"

// Move count points from text space onto the path: x along the path
// (after phase), y along the path's normal
static inline void MorphPoints(hsPathMeasure& meas, hsScalar phase, hsPoint pts[], int count)
{
	for (int i = 0; i < count; i++) {
		hsPoint		pos, tan;
		hsScalar	x = pts[i].fX;
		hsScalar	y = pts[i].fY;

		meas.GetPosTan(x + phase, &pos, &tan);
		x = pos.fX - hsScalarMul(tan.fY, y);
		y = pos.fY + hsScalarMul(tan.fX, y);
		pts[i].fX = x;
		pts[i].fY = y;
	}
}

static int DoTextOnPath(int length, const void* text, hsScalar phase, const hsPath* path, hsGAttribute* attr,
						int quality, hsPath* dst, hsPoint pos[], hsPoint tan[])
{
	hsPathIterator	iter(path);
	hsPathMeasure	meas(&iter);

	if (quality > 0) {
		hsPath	textPath;

		attr->GetTextPath(length, text, &textPath, meas.GetLength());
		textPath.Subdivide(quality);

		hsPathIterator	textIter(&textPath);
		hsPoint			pts[4];
		hsPath::Verb	verb;

		while ((verb = textIter.Next(pts)) != hsPath::kDone_PathVerb)
			switch (verb) {
			case hsPath::kDone_PathVerb:
				break;
			case hsPath::kMoveTo_PathVerb:
				MorphPoints(meas, phase, &pts[0], 1);
				dst->MoveTo(pts[0]);
				break;
			case hsPath::kLineTo_PathVerb:
				MorphPoints(meas, phase, &pts[1], 1);
				dst->LineTo(pts[1]);
				break;
			case hsPath::kQuadTo_PathVerb:
				MorphPoints(meas, phase, &pts[1], 2);
				dst->QuadTo(pts[1], pts[2]);
				break;
			case hsPath::kCurveTo_PathVerb:
				MorphPoints(meas, phase, &pts[1], 3);
				dst->CurveTo(pts[1], pts[2], pts[3]);
				break;
			case hsPath::kClose_PathVerb:
				dst->Close();
				break;
			}
		return 0;
	} else {
		hsTempArray<hsScalar>	storage(length);
		hsScalar*				widths = storage;
		int						count = attr->GetTextWidths(length, text, widths);

		for (int i = 0; i < count; i++) {
			if (!meas.GetPosTan(phase, pos ? &pos[i] : nil, tan ? &tan[i] : nil))
				return i;
			phase += widths[i];
		}
		return count;
	}
}

void hsGTextOnPath::Draw(hsGDevice* device, UInt32 length, const void* text, hsScalar phase,
						const hsPath* path, Quality quality, hsGAttribute* attr)
{
	if (quality == kAffineQuality) {
		hsTempArray<hsPoint>	storage(length * 2);
		hsPoint*				pos = storage;
		hsPoint*				tan = pos + length;
		int						count = DoTextOnPath(length, text, phase, path, attr, quality, nil, pos, tan);

		length = attr->GlyphCountToTextLength(count, length, text);
		device->DrawPosText(length, text, pos, tan, attr);
	} else {
		hsPath		dst;
		TmpFillAttr	fill(attr);

		DoTextOnPath(length, text, phase, path, attr, quality, &dst, nil, nil);
		device->DrawPath(&dst, attr);
	}
}
