// HSScan_Rect: scan converting rectangles: filled, and framed (the four
// bands between the rectangle grown and shrunk by half the thickness).

#include "HSScan.h"

void HSScan::FillRect(const hsIntRect* rect, const hsScanRegion* clip, hsGBlitter* blitter)
{
	int	width = rect->Width();
	int	height = rect->Height();

	if (width > 0 && height > 0) {
		if (clip) {
			if (clip->IsEmpty() == false)
				clip->rgn().rectBlit(*rect, *blitter);
		} else
			blitter->BlitTile(rect->fTop, rect->fLeft, width, height);
	}
}

void HSScan::FillRect(const hsRect* rect, const hsScanRegion* clip, hsGBlitter* blitter,
		      hsBool dropoutControl)
{
	int	left = hsFixedRound(rect->fLeft);
	int	top = hsFixedRound(rect->fTop);
	int	right = hsFixedRound(rect->fRight);
	int	bottom = hsFixedRound(rect->fBottom);

	if (dropoutControl) {
		// (at least a pixel each way)
		if (right <= left)
			right = left + 1;
		if (bottom <= top)
			bottom = top + 1;
	} else if (right <= left || bottom <= top)
		return;

	if (clip) {
		if (clip->IsEmpty() == false)
			clip->rgn().rectBlit(*hsIntRect().Set(left, top, right, bottom), *blitter);
	} else
		blitter->BlitTile(top, left, right - left, bottom - top);
}

void HSScan::FrameRect(const hsRect* rect, hsScalar thickX, hsScalar thickY,
		       const hsScanRegion* clip, hsGBlitter* blitter)
{
	if (clip && clip->IsEmpty())
		return;

	thickX >>= 1;
	thickY >>= 1;

	hsRect		outer, inner;
	hsIntRect	io, oo;

	outer.Set(rect->fLeft - thickX, rect->fTop - thickY,
		  rect->fRight + thickX, rect->fBottom + thickY);
	inner.Set(rect->fLeft + thickX, rect->fTop + thickY,
		  rect->fRight - thickX, rect->fBottom - thickY);
	inner.Round(&io);
	if (io.IsEmpty()) {
		HSScan::FillRect(&outer, clip, blitter, false);
		return;
	}
	outer.Round(&oo);
	if (oo.fRight == oo.fLeft || oo.fTop == oo.fBottom || oo == io)
		return;

	if (clip == nil || clip->FastContains(&oo)) {
		int	height = io.fTop - oo.fTop;
		int	width = oo.Width();

		if (height > 0)
			blitter->BlitTile(oo.fTop, oo.fLeft, width, height);
		height = oo.fBottom - io.fBottom;
		if (height > 0)
			blitter->BlitTile(io.fBottom, oo.fLeft, width, height);
		height = io.Height();
		width = io.fLeft - oo.fLeft;
		if (width > 0)
			blitter->BlitTile(io.fTop, oo.fLeft, width, height);
		width = oo.fRight - io.fRight;
		if (width > 0)
			blitter->BlitTile(io.fTop, io.fRight, width, height);
	} else {
		hsIntRect	bounds = clip->rgn().getBounds();

		if (bounds.DoesIntersect(oo.fLeft, oo.fTop, oo.fRight, oo.fBottom)) {
			clip->rgn().rectBlit(*hsIntRect().Set(oo.fLeft, oo.fTop, oo.fRight, io.fTop), *blitter);
			clip->rgn().rectBlit(*hsIntRect().Set(oo.fLeft, io.fBottom, oo.fRight, oo.fBottom), *blitter);
			clip->rgn().rectBlit(*hsIntRect().Set(oo.fLeft, io.fTop, io.fLeft, io.fBottom), *blitter);
			clip->rgn().rectBlit(*hsIntRect().Set(io.fRight, io.fTop, oo.fRight, io.fBottom), *blitter);
		}
	}
}
