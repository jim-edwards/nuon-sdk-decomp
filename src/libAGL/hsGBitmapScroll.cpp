// hsGBitmapScroll: hsGBitmap::Scroll, which moves a rectangle of a 16- or
// 8-bit bitmap's pixels by (dx, dy) within the bitmap and its clip, and
// returns the region the move uncovered. The pixels are copied from the
// top left or the bottom right, whichever the move doesn't overwrite
// before it reads.

#include "hsGBitmap.h"
#include "HSScan_Region.h"
#include "hsExceptions.h"

// Copies count pixels from the left, eight at a time
template <class T> static inline void CopyLeftToRight(T* dst, const T* src, int count)
{
	int	n = count >> 3;

	while (--n >= 0) {
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
	}
	for (n = 0; n < (count & 7); n++)
		*dst++ = *src++;
}

// Copies count pixels from the right, eight at a time
template <class T> static inline void CopyRightToLeft(T* dst, const T* src, int count)
{
	int	n = count >> 3;

	src += count;
	dst += count;
	while (--n >= 0) {
		*--dst = *--src;
		*--dst = *--src;
		*--dst = *--src;
		*--dst = *--src;
		*--dst = *--src;
		*--dst = *--src;
		*--dst = *--src;
		*--dst = *--src;
	}
	for (n = 0; n < (count & 7); n++)
		*--dst = *--src;
}

// Moves r's pixels from (dx, dy) away, a row at a time from the top
static void TL_2_BR(const hsGBitmap* bm, const hsIntRect* r, int dx, int dy)
{
	int		width = r->fRight - r->fLeft;
	int		height = r->fBottom - r->fTop;
	UInt32	rowBytes = bm->fRowBytes;
	int		left = r->fLeft;
	int		top = r->fTop;

	switch (bm->GetPixelSize()) {
	case 16: {
		const UInt16*	src = bm->GetAddr16(left - dx, top - dy);
		UInt16*			dst = bm->GetAddr16(left, top);

		for (int y = 0; y < height; y++) {
			CopyLeftToRight(dst, src, width);
			dst = (UInt16*)((char*)dst + rowBytes);
			src = (const UInt16*)((const char*)src + rowBytes);
		}
	}	break;
	case 8: {
		const UInt8*	src = bm->GetAddr8(left - dx, top - dy);
		UInt8*			dst = bm->GetAddr8(left, top);

		for (int y = 0; y < height; y++) {
			CopyLeftToRight(dst, src, width);
			dst += rowBytes;
			src += rowBytes;
		}
	}	break;
	default:
		hsThrowString("unsupported bitdepth");
	}
}

// Moves r's pixels from (dx, dy) away, a row at a time from the bottom
static void BR_2_TL(const hsGBitmap* bm, const hsIntRect* r, int dx, int dy)
{
	int		left = r->fLeft;
	int		bottom = r->fBottom;
	int		width = r->fRight - left;
	int		height = bottom - r->fTop;
	UInt32	rowBytes = bm->fRowBytes;

	switch (bm->GetPixelSize()) {
	case 16: {
		UInt16*			dst = bm->GetAddr16(left, bottom - 1);
		const UInt16*	src = bm->GetAddr16(left - dx, bottom - 1 - dy);

		while (--height >= 0) {
			CopyRightToLeft(dst, src, width);
			dst = (UInt16*)((char*)dst - rowBytes);
			src = (const UInt16*)((const char*)src - rowBytes);
		}
	}	break;
	case 8: {
		UInt8*			dst = bm->GetAddr8(left, bottom - 1);
		const UInt8*	src = bm->GetAddr8(left - dx, bottom - 1 - dy);

		while (--height >= 0) {
			CopyRightToLeft(dst, src, width);
			dst -= rowBytes;
			src -= rowBytes;
		}
	}	break;
	default:
		hsThrowString("unsupported bitdepth");
	}
}

static void DoRectScroll(const hsGBitmap* bm, const hsIntRect* r, int dx, int dy)
{
	if (dy < 0 || (dy == 0 && dx < 0))
		TL_2_BR(bm, r, dx, dy);
	else
		BR_2_TL(bm, r, dx, dy);
}

// Moves the pixels of the region's spans from (dx, dy) away, from the top
static void TL_2_BR(const hsGBitmap* bm, const hsScanRegion* rgn, int dx, int dy)
{
	hsScanRegionWalker	walker(rgn);

	walker.ResetToStart();
	switch (bm->GetPixelSize()) {
	case 16:
		while (walker.NextSpan())
			CopyLeftToRight(bm->GetAddr16(walker.fLeft, walker.fY),
							(const UInt16*)bm->GetAddr16(walker.fLeft - dx, walker.fY - dy),
							walker.fRight - walker.fLeft);
		break;
	case 8:
		while (walker.NextSpan())
			CopyLeftToRight(bm->GetAddr8(walker.fLeft, walker.fY),
							(const UInt8*)bm->GetAddr8(walker.fLeft - dx, walker.fY - dy),
							walker.fRight - walker.fLeft);
		break;
	default:
		hsThrowString("unsupported bitdepth");
	}
}

// Moves the pixels of the region's spans from (dx, dy) away, from the
// bottom
static void BR_2_TL(const hsGBitmap* bm, const hsScanRegion* rgn, int dx, int dy)
{
	hsScanRegionWalker	walker(rgn);

	walker.ResetToEnd();
	switch (bm->GetPixelSize()) {
	case 16:
		while (walker.PrevSpan())
			CopyRightToLeft(bm->GetAddr16(walker.fLeft, walker.fY),
							(const UInt16*)bm->GetAddr16(walker.fLeft - dx, walker.fY - dy),
							walker.fRight - walker.fLeft);
		break;
	case 8:
		while (walker.PrevSpan())
			CopyRightToLeft(bm->GetAddr8(walker.fLeft, walker.fY),
							(const UInt8*)bm->GetAddr8(walker.fLeft - dx, walker.fY - dy),
							walker.fRight - walker.fLeft);
		break;
	default:
		hsThrowString("unsupported bitdepth");
	}
}

static void DoRgnScroll(const hsGBitmap* bm, const hsIntRect* r, int dx, int dy, const hsScanRegion* rgn)
{
	if (dy < 0 || (dy == 0 && dx < 0))
		TL_2_BR(bm, rgn, dx, dy);
	else
		BR_2_TL(bm, rgn, dx, dy);
}

void hsGBitmap::Scroll(const hsIntRect* srcRect, int dx, int dy, const hsScanRegion* clip,
						hsScanRegion* dirty) const
{
	if (dirty)
		dirty->SetEmpty();
	if (dx == 0 && dy == 0)
		return;

	hsScanRegion	bounds;
	hsIntRect		r, boundsRect;

	r.Set(0, 0, fWidth, fHeight);
	if (clip) {
		bounds.Intersect(clip, &r);
		boundsRect = bounds.rgn().getBounds();
	} else {
		bounds.SetRect(&r);
		boundsRect = r;
	}
	if (bounds.IsEmpty())
		return;

	hsScanRegion	src;
	{
		hsScanRegion	tmp;

		if (tmp.Intersect(&bounds, srcRect)) {
			src = tmp;
			src.Offset(dx, dy);
			src.Intersect(&bounds);
		}
	}

	if (src.IsEmpty() == false) {
		hsIntRect	area;

		if (src.GetRect(&area))
			DoRectScroll(this, &area, dx, dy);
		else
			DoRgnScroll(this, &area, dx, dy, &src);
	}

	if (dirty) {
		dirty->SetRect(srcRect);
		dirty->Offset(dx, dy);
		dirty->Union(srcRect);
		dirty->Difference(&src);
		dirty->Intersect(&bounds);
	}
}
