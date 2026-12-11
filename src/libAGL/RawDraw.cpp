// RawDraw: draws lines, rects, paths, masks, bitmaps and text into a
// bitmap through a matrix, an attribute and an optional clip, choosing a
// blitter from the attribute for each primitive. A scan handler, when
// set, sees each primitive's device bounds first and can veto it.

#include "RawDraw.h"
#include "hsExceptions.h"
#include "hsGAttribute.h"
#include "hsGBitmap.h"
#include "hsGBlitter.h"
#include "hsGMaskFilter.h"
#include "hsGPathEffect.h"
#include "hsGRasterizer.h"
#include "hsGText.h"
#include "hsGFont.h"
#include "hsGGlyphCache.h"
#include "hsGScalerContext.h"
#include "HSScan.h"
#include "HSScan_Region.h"
#include "hsTemplates.h"
#include "hsWide.h"

using namespace AlphaMask;

static const hsMatrix gIdentityMatrix = {
	{	{ hsFixed1, 0, 0 },
		{ 0, hsFixed1, 0 },
		{ 0, 0, hsFract1 }
	}
};

//	Holds a color blitter from the attribute, which never returns nil,
//	and unrefs it at the end of the scope.
//
class AutoBlitter {
	hsGRasterBlitter*	fBlitter;
public:
	AutoBlitter(hsGRasterBlitter* blitter) : fBlitter(blitter) {}
	~AutoBlitter() { fBlitter->UnRef(); }

	operator hsGRasterBlitter*() const { return fBlitter; }
};

RawDraw::RawDraw()
{
	fClip = nil;
	fHandler = nil;
}

void RawDraw::drawDevRect(const hsRect& rect, UInt32 styleFlags, hsScalar penSize) const
{
	AutoBlitter	blitter = fAttr->ChooseColorBlitter(fPixels, hsGMask::kBW_MaskType, fMatrix);

	if (styleFlags & hsGAttribute::kFrame)
	{	if (penSize > 0)
		{	hsMatrixType	type = fMatrix->GetType();
			hsVector		size;

			size.fX = penSize;
			size.fY = penSize;
			fMatrix->MapVectors(1, &size, &size, type);
			HSScan::FrameRect(&rect, hsABS(size.fX), hsABS(size.fY), fClip, blitter);
		}
		else
			HSScan::HairRect(&rect, fClip, blitter);
	}
	else
		HSScan::FillRect(&rect, fClip, blitter, (fAttr->GetFlags() & kDropOutControl_hsGAttribute) != 0);
}

void RawDraw::fillPath(const hsPath& path, UInt32 styleFlags) const
{
	const hsPath*	p = &path;
	hsPath			tmp;
	UInt32			aa = fAttr->GetFlags() & hsGAttribute::kAntiAlias;

	if (fMatrix->GetType())
	{	tmp.Transform(fMatrix, p);
		p = &tmp;
	}
	if (fHandler && fHandler->HandlePath(p, fMatrix, fClip, fAttr->GetMaskFilter(), false))
		return;

	hsRect	r;
	if (p->IsRect(&r))
	{	this->drawDevRect(r, styleFlags, 0);
		return;
	}

	if (styleFlags & hsGAttribute::kFrame)
	{	AutoBlitter	blitter = fAttr->ChooseColorBlitter(fPixels, hsGMask::kBW_MaskType, fMatrix);
		HSScan::HairPath(p, fClip, blitter);
	}
	else
	{	hsGMaskFilter*	filter = fAttr->GetMaskFilter();

		if (filter)
			filter->FilterPath(this, p, fMatrix, fAttr);
		else
		{	AutoBlitter	blitter = fAttr->ChooseColorBlitter(fPixels, (hsGMask::Type)aa, fMatrix);

			if (aa == hsGMask::kAlpha_MaskType)
			{	AutoBlitter	solid = fAttr->ChooseColorBlitter(fPixels, hsGMask::kBW_MaskType, fMatrix);
				HSScan::AntiFillPath(p, fClip, blitter, solid);
			}
			else
				HSScan::FillPath(p, fClip, blitter);
		}
	}
}

void RawDraw::fillQuad(const hsPoint quad[4]) const
{
	UInt32			aa = fAttr->GetFlags() & hsGAttribute::kAntiAlias;
	hsPoint			tmp[4];
	const hsPoint*	q = quad;
	hsMatrixType	type = fMatrix->GetType();

	if (type)
	{	fMatrix->MapPoints(4, quad, tmp, type);
		q = tmp;
	}
	if (fHandler)
	{	hsPath	path;

		path.AddPoly(4, q, true);
		if (fHandler->HandlePath(&path, fMatrix, fClip, fAttr->GetMaskFilter(), false))
			return;
	}

	if (fAttr->GetMaskFilter())
	{	hsPath	path;

		path.AddPoly(4, q, true);
		fAttr->GetMaskFilter()->FilterPath(this, &path, fMatrix, fAttr);
	}
	else
	{	AutoBlitter	blitter = fAttr->ChooseColorBlitter(fPixels, (hsGMask::Type)aa, fMatrix);

		if (aa == hsGMask::kAlpha_MaskType)
			HSScan::AntiFillQuad(q, fClip, blitter);
		else
			HSScan::FillQuad(q, fClip, blitter);
	}
}

void RawDraw::drawFull() const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	hsRect	r;
	hsFixed	bottom = hsIntToFixed(fPixels->fHeight);

	r.Set(0, 0, hsIntToFixed(fPixels->fWidth), bottom);

	if (fHandler && fHandler->HandleRect(&r, fMatrix, fClip, fAttr->GetMaskFilter(), false))
		return;

	AutoBlitter	blitter = fAttr->ChooseColorBlitter(fPixels, hsGMask::kBW_MaskType, fMatrix);
	HSScan::FillRect(&r, fClip, blitter, (fAttr->GetFlags() & kDropOutControl_hsGAttribute) != 0);
}

//	Makes the quad for a thick line with butt or square caps; returns false
//	when the line is too short to have a direction.
//
static hsBool FastStrokeLine(const hsPoint* start, const hsPoint* stop, hsPoint quad[4],
							hsScalar radius, hsGAttribute::CapType cap)
{
	hsScalar	vx = stop->fX - start->fX;
	hsScalar	vy = stop->fY - start->fY;

	hsScalar	adx = vx;
	hsScalar	ady = vy;

	if (adx < 0)
		adx = -adx;
	if (ady < 0)
		ady = -ady;
	hsBool	tiny = adx <= 7 && ady <= 7;
	if (tiny)
		return false;

	hsScalar	scale = hsFixDiv(radius, hsMagnitude32(vx, vy));
	hsScalar	dx = hsFixMul(vx, scale);
	hsScalar	dy = hsFixMul(vy, scale);

	if (cap == hsGAttribute::kButtCap)
	{	quad[0].Set(start->fX + dy, start->fY - dx);
		quad[1].Set(stop->fX + dy, stop->fY - dx);
		quad[2].Set(stop->fX - dy, stop->fY + dx);
		quad[3].Set(start->fX - dy, start->fY + dx);
	}
	else
	{	quad[0].Set(start->fX + dy - dx, start->fY - dx - dy);
		quad[1].Set(stop->fX + dy + dx, stop->fY - dx + dy);
		quad[2].Set(stop->fX - dy + dx, stop->fY + dx + dy);
		quad[3].Set(start->fX - dy - dx, start->fY + dx - dy);
	}
	return true;
}

void RawDraw::drawLine(const hsPoint& start, const hsPoint& stop) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (fAttr->GetPathEffect() || fAttr->GetRasterizer())
	{	hsPath	path;

		path.MoveTo(start);
		path.LineTo(stop);
		this->drawPath(path);
		return;
	}

	hsMatrixType	type = fMatrix->GetType();
	const hsPoint*	p0 = &start;
	const hsPoint*	p1 = &stop;
	hsScalar		width = fAttr->GetFrameSize(fMatrix);

	if (width > 0)
	{	if (fAttr->GetCapType() == hsGAttribute::kRoundCap)
		{	UInt32	flags = fAttr->GetScanStrokerFlags();
			hsPath	src, dst;

			src.MoveTo(start);
			src.LineTo(stop);
			HSScan::Stroke(&src, width >> 1, fAttr->GetMiterLimit(), flags, &dst);
			this->fillPath(dst, fAttr->GetFlags() & ~hsGAttribute::kFrame);
		}
		else
		{	hsPoint	quad[4];

			if (FastStrokeLine(&start, &stop, quad, width >> 1, fAttr->GetCapType()))
				this->fillQuad(quad);
		}
	}
	else
	{	hsPoint			pts[2];

		if (type)
		{	pts[0] = start;
			pts[1] = stop;
			fMatrix->MapPoints(2, pts, pts, type);
			p0 = &pts[0];
			p1 = &pts[1];
		}
		if (fHandler)
		{	hsRect	r;

			r.Set(p0, p1);
			if (fHandler && fHandler->HandleRect(&r, fMatrix, fClip, fAttr->GetMaskFilter(), true))
				return;
		}
		AutoBlitter	blitter = fAttr->ChooseColorBlitter(fPixels, hsGMask::kBW_MaskType, fMatrix);
		HSScan::HairLine(p0, p1, fClip, blitter);
	}
}

void RawDraw::drawRect(const hsRect& rect) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	hsRect			r = rect;
	const hsRect*	rp = r.Rectify();

	if (fAttr->GetPathEffect() || fAttr->GetRasterizer())
	{	hsPath	path;

		path.AddRect(rp, false);
		this->drawPath(path);
		return;
	}

	hsMatrixType	type = fMatrix->GetType();
	UInt32			flags = fAttr->GetFlags();
	hsScalar		width = fAttr->GetFrameSize(fMatrix);

	if ((type & ~(kTranslateMatrixType | kScaleMatrixType)) || fHandler || fAttr->GetMaskFilter())
	{	hsPoint	quad[4];

		rp->ToQuad(quad);

		UInt32	frame = flags & hsGAttribute::kFrame;
		if (!frame && !(type & kPerspectiveMatrixType))
		{	this->fillQuad(quad);
			return;
		}

		hsPath	path;
		path.AddPoly(4, quad, true);
		if (frame && width > 0)
		{	hsPath	stroked;

			HSScan::Stroke(&path, width >> 1, fAttr->GetMiterLimit(), 0, &stroked);
			this->fillPath(stroked, 0);
		}
		else
			this->fillPath(path, flags);
	}
	else
	{	hsRect	dst;

		if (type)
			rp = fMatrix->MapRect(rp, &dst, type);
		if (fHandler && fHandler->HandleRect(rp, fMatrix, fClip, fAttr->GetMaskFilter(),
											(flags & hsGAttribute::kFrame) && width == 0))
			return;
		this->drawDevRect(*rp, flags, width);
	}
}

void RawDraw::drawPath(const hsPath& path) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (path.IsEmpty())
		return;

	if (fAttr->GetPathEffect())
	{	hsGPathEffectHandler	handler(fAttr);

		if (handler.HandlePath(&path))
		{	this->drawPath(*handler.GetOutputPath());
			return;
		}
	}

	UInt32			flags = fAttr->GetFlags();
	hsScalar		width = fAttr->GetFrameSize(fMatrix);
	hsPath			stroked;
	const hsPath*	p = &path;

	if ((flags & hsGAttribute::kFrame) && width > 0)
	{	HSScan::Stroke(p, width >> 1, fAttr->GetMiterLimit(), fAttr->GetScanStrokerFlags(), &stroked);
		flags &= ~hsGAttribute::kFrame;
		p = &stroked;
	}

	hsGRasterizer*	rasterizer = fAttr->GetRasterizer();
	if (rasterizer)
	{	hsIntRect	bounds;

		rasterizer->GetBounds(p, fMatrix, &bounds);
		if (fHandler && fHandler->HandleIntRect(&bounds, fClip))
			return;

		hsTempMask	mask;
		rasterizer->Rasterize(p, fMatrix, fClip, &mask);
		this->drawMask(mask);
	}
	else
		this->fillPath(*p, flags);
}

void RawDraw::drawMask(const hsGMask& mask) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (mask.fImage == nil || mask.fBounds.IsEmpty())
		return;

	hsTempMask		tmp;
	const hsGMask*	m = &mask;
	hsGMaskFilter*	filter = fAttr->GetMaskFilter();

	if (filter)
	{	filter->Filter(fMatrix, m, &tmp);
		m = &tmp;
	}
	if (fHandler && fHandler->HandleIntRect(&m->fBounds, fClip))
		return;

	hsTempRef<hsGRasterBlitter>	blitter = fAttr->ChooseColorBlitter(fPixels, m->GetMaskType(), fMatrix);
	blitter->BlitMask(m, fClip);
}

//	True when the cross products at corners 1 and 3 have the same sign
//
static hsBool TwistedQuad(const hsPoint q[4])
{
	hsWide	a, b, c, d;

	a.Mul(q[0].fX - q[1].fX, q[2].fY - q[1].fY);
	b.Mul(q[0].fY - q[1].fY, q[2].fX - q[1].fX);
	hsBool	s1 = a > b;
	c.Mul(q[2].fX - q[3].fX, q[0].fY - q[3].fY);
	d.Mul(q[2].fY - q[3].fY, q[0].fX - q[3].fX);
	hsBool	s2 = c > d;

	return s1 == s2;
}

void RawDraw::drawBitmap(const hsGBitmap& bitmap, hsScalar x, hsScalar y) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (bitmap.fImage == nil || bitmap.fWidth == 0 || bitmap.fHeight == 0)
		return;

	hsMatrixType	type = fMatrix->GetType();
	hsMatrix		matrix;

	matrix.SetTranslate(x, y);
	if (type)
		matrix = *fMatrix * matrix;
	if (x || y)
		type |= kTranslateMatrixType;

	hsRect	r;
	hsPoint	quad[4];
	int		mode;

	r.Set(0, 0, hsIntToFixed(bitmap.fWidth), hsIntToFixed(bitmap.fHeight));
	mode = type & ~(kTranslateMatrixType | kScaleMatrixType);
	if (mode)
	{	r.ToQuad(quad);
		matrix.MapPoints(4, quad, quad, type);
		if (fHandler)
		{	hsPath	path;

			path.AddPoly(4, quad, true);
			if (fHandler->HandlePath(&path, nil, fClip, nil, false))
				return;
		}
		mode = TwistedQuad(quad) ? 2 : 1;
	}
	else
	{	matrix.MapRect(&r, &r, type);
		if (fHandler && fHandler->HandleRect(&r, nil, fClip, nil, false))
			return;
	}

	hsTempRef<hsGRasterBlitter>	blitter = fAttr->ChooseBitmapBlitter(fPixels, false, &bitmap, &matrix);

	if (mode == 0)
		HSScan::FillRect(&r, fClip, blitter, false);
	else if (mode == 1)
		HSScan::FillQuad(quad, fClip, blitter);
	else
	{	hsPath	path;

		path.AddPoly(4, quad, true);
		HSScan::FillPath(&path, fClip, blitter);
	}
}

void RawDraw::drawSprite(const hsGBitmap& bitmap, Int32 x, Int32 y) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	hsGSpriteBlitter::BlitSprite(fPixels, &bitmap, x, y, fAttr->GetColor(), fAttr->GetXferMode(), fClip);
}

//	Blits each glyph's image straight from the text context's cache.
//
class NGTextBlitHandler {
public:
	hsGTextContext*			fContext;
	const hsScanRegion*		fClip;
	hsGRasterBlitter*		fBlitter;
	HSScanHandler*			fHandler;
	hsIntRect				fBounds;
	hsGMask::Type			fMaskType;
	hsBool					fClipIsRect;

	NGTextBlitHandler(hsGTextContext* context, const hsScanRegion* clip,
					  hsGRasterBlitter* blitter, HSScanHandler* handler)
	{
		fClip = clip;
		fBlitter = blitter;
		fHandler = handler;
		fBounds = clip->rgn().getBounds();
		fClipIsRect = clip->IsRect();
		this->SetContext(context);
	}
	void	SetContext(hsGTextContext* context)
	{
		fContext = context;
		fMaskType = context->GetMaskType();
	}
	void	BlitGlyph(hsGGlyph* glyph, hsFixed x, hsFixed y) const;
};

void NGTextBlitHandler::BlitGlyph(hsGGlyph* glyph, hsFixed x, hsFixed y) const
{
	if (glyph->fWidth == 0)
		return;

	hsGMask	mask;

	int	left = (x + glyph->fTopLeft.fX) >> 16;
	int	top = (y + glyph->fTopLeft.fY) >> 16;

	mask.fBounds.Set(left, top, left + glyph->fWidth, top + glyph->fHeight);

	if (fHandler && fHandler->HandleIntRect(&mask.fBounds, fClip))
		return;
	if (!(mask.fBounds && fBounds))
		return;

	const void*	image = glyph->fImage;
	if (image == nil)
	{	hsBool	tryAgain = true;
	again:
		if (fContext)
			image = fContext->GetGlyphImage(glyph);
		if (image == nil)
		{	if (!tryAgain)
				return;
			tryAgain = false;
			if (fContext)
				fContext->PurgeImageData();
			goto again;
		}
	}

	const hsScanRegion*	clip = fClip;

	mask.fImage = (UInt8*)image;
	mask.fRowBytes = glyph->fRowBytes;
	mask.fMaskType = fMaskType;
	if (fMaskType == hsGMask::kLCD_MaskType)
		fBlitter->BlitLCDMask(&mask, clip, ((x + glyph->fTopLeft.fX) & 0xFFFF) * 3 >> 16);
	else
		fBlitter->BlitMask(&mask, clip);
}

void RawDraw::drawText(UInt32 length, const void* text, hsScalar x, hsScalar y) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (length == 0 || text == nil)
		return;

	hsBool	asPaths = false;
	if ((fMatrix->GetType() & kPerspectiveMatrixType) || (fAttr->GetFlags() & hsGAttribute::kSubPixelText))
		asPaths = true;

	hsTempObject<hsGTextContext>	context = fAttr->GetTextContext(asPaths ? nil : fMatrix);

	UInt32	count = context->SetText(length, text);
	if (count == 0)
		return;

	const hsGTextSpacing*	spacing = fAttr->GetTextSpacing();
	hsScalar				align = 0;

	if (spacing)
	{	align = spacing->fAlignment;
		if (align < 0)
			align = 0;
	}

	hsGGlyph*		glyphs;
	hsFixedPoint*	pos = context->GetPositions(&glyphs, spacing);

	if (fAttr->GetFlags() & hsGAttribute::kNuonCacheGlyph)
		return;

	if (asPaths)
	{	RawDraw			rd;
		hsMatrix		matrix;
		hsPath			path;
		hsGAttribute	attr(*fAttr);

		rd = *this;
		rd.fMatrix = &matrix;
		rd.fAttr = &attr;

		x -= hsFixMul(pos[count].fX, align);
		y -= hsFixMul(pos[count].fY, align);
		do {
			const hsPath*	glyphPath = context->GetGlyphPath(*glyphs);

			if (glyphPath)
			{	matrix.SetTranslate(x + pos->fX, y + pos->fY);
				matrix.SetConcat(fMatrix, &matrix);
				rd.drawPath(*glyphPath);
			}
			glyphs++;
			pos++;
		} while (--count);
	}
	else
	{	hsPoint	origin;

		origin.fX = x;
		origin.fY = y;
		fMatrix->MapPoints(1, &origin, &origin);
		hsFixed	ix = hsIntToFixed(hsFixedRound(origin.fX - hsFixMul(pos[count].fX, align)));
		hsFixed	iy = hsIntToFixed(hsFixedRound(origin.fY - hsFixMul(pos[count].fY, align)));

		hsTempRef<hsGRasterBlitter>	blitter = fAttr->ChooseColorBlitter(fPixels, context->GetMaskType(), fMatrix);
		NGTextBlitHandler			handler(context, fClip, blitter, fHandler);

		ix += 0x8000;
		iy += 0x8000;
		do {
			handler.BlitGlyph(glyphs, ix + pos->fX, iy + pos->fY);
			glyphs++;
			pos++;
		} while (--count);

		if (context->DoPostDraw())
			context->PostDraw(*this, ix, iy, pos->fX, pos->fY);
	}
}

void RawDraw::drawPosText(UInt32 length, const void* text, const hsPoint pos[], const hsVector tan[]) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (length == 0 || text == nil || pos == nil)
		return;

	hsTempRef<hsGTextContext>	context = fAttr->GetTextContext(fMatrix);

	UInt32	count = context->SetText(length, text);
	if (count == 0)
		return;

	hsGGlyph*					glyphs = context->GetGlyphs();
	hsTempArray<hsPoint>		devPos(count);
	hsPoint*					dev = devPos;
	hsTempRef<hsGRasterBlitter>	blitter = fAttr->ChooseColorBlitter(fPixels, context->GetMaskType(), fMatrix);
	NGTextBlitHandler			handler(context, fClip, blitter, fHandler);

	hsTempRef<hsGTextContext>	rotContext;
	hsGGlyph					glyph;

	fMatrix->MapPoints(count, pos, dev);

	//	Start with a tangent that can't match the first one, so the first
	//	glyph gets a rotated context. (Setting it through a pointer is what
	//	reproduces the original's code.)
	hsVector	lastTan;
	if (tan)
	{	hsVector*	lt = &lastTan;
		lt->fX = 1 - tan->fX;
		lt->fY = 0;
	}

	do {
		hsFixed	x = dev->fX + 0x8000;
		hsFixed	y = dev->fY + 0x8000;

		if (tan)
		{	if (lastTan != *tan)
			{	hsMatrix	rotate, matrix;

				rotate.SetRotate(tan->fX, tan->fY, 0, 0);
				matrix.SetConcat(fMatrix, &rotate);
				rotContext = fAttr->GetTextContext(&matrix);
				handler.SetContext(rotContext);
				lastTan = *tan;
			}
			rotContext->GetGlyph(glyphs->fCharCode, &glyph);
			handler.BlitGlyph(&glyph, x, y);
			tan++;
		}
		else
			handler.BlitGlyph(glyphs, x, y);
		glyphs++;
		dev++;
	} while (--count);
}

hsGGlyphStrike* hsGAttribute::RefSimpleStrike() const
{
	if (fSimpleDescDirty)
	{	this->BuildSimpleStrike();
		fSimpleDescDirty = false;
	}
	return hsGGlyphStrike::RefStrike(fSimpleDesc);
}

void RawDraw::drawAsciiText(UInt32 length, const UInt8 text[], hsPoint* loc,
							const hsScalar underline[2]) const
{
	hsThrowIfNilParam(fPixels);
	hsThrowIfNilParam(fMatrix);
	hsThrowIfNilParam(fAttr);

	if (length == 0 || text == nil || loc == nil)
		return;

	hsIntRect	bounds;

	fClip->GetRect(&bounds);
	hsFixed		x = loc->fX + 0x8000;
	hsFixed		y = loc->fY;
	hsGMask		mask;

	mask.fMaskType = fAttr->GetFlags() & hsGAttribute::kAntiAlias;

	hsGRasterBlitter*			blitter = fAttr->ChooseColorBlitter(fPixels, mask.GetMaskType(), &gIdentityMatrix);
	hsTempRef<hsGRasterBlitter>	blitterRef = blitter;
	hsTempRef<hsGGlyphStrike>	strike = fAttr->RefSimpleStrike();
	const hsGTextSpacing*		spacing = fAttr->GetTextSpacing();
	hsGGlyph*					cache = strike->Get256Metrics();

	do {
		unsigned	c = *text++;
		hsGGlyph*	glyph = &cache[c];

		if (glyph->fWidth == 0)
		{	strike->Assure8BitEntry(glyph, c);
			if (glyph->fWidth == 0)
				goto advance;
		}
		{
			int	left = (x + glyph->fTopLeft.fX) >> 16;
			int	top = (y + glyph->fTopLeft.fY) >> 16;
			int	right = left + glyph->fWidth;
			int	bottom = top + glyph->fHeight;

			if (bounds.DoesIntersect(left, top, right, bottom))
			{	const void*	image = glyph->fImage;

				if (image == nil && (image = strike->GetImage(glyph)) == nil)
					goto advance;
				mask.fImage = (UInt8*)image;
				mask.fRowBytes = glyph->fRowBytes;
				mask.fBounds.Set(left, top, right, bottom);
				blitter->BlitMask(&mask, fClip);
			}
		}
advance:
		x += glyph->fAdvance.fX;
		if (spacing)
			x += c == ' ' ? spacing->fSpaceExtra : spacing->fCharExtra;
	} while (--length);

	if (underline && underline[1] > 0)
	{	hsRect	r = { loc->fX, loc->fY + underline[0], x - 0x8000, loc->fY + underline[0] + underline[1] };

		if (fHandler && fHandler->HandleRect(&r, nil, fClip, nil, false))
			return;

		AutoBlitter	solid = fAttr->ChooseColorBlitter(fPixels, hsGMask::kBW_MaskType, &gIdentityMatrix);
		HSScan::FillRect(&r, fClip, solid, true);
	}
	loc->fX = x - 0x8000;
}

void RawDraw::erase(const hsGColor& color) const
{
	if (fHandler)
	{	hsIntRect	r;

		if (fHandler->HandleIntRect(r.Set(0, 0, fPixels->fWidth, fPixels->fHeight), nil))
			return;
	}
	fPixels->Erase(&color);
}

void RawDraw::scroll(const hsIntRect& srcRect, Int32 dx, Int32 dy, hsScanRegion* dirty) const
{
	if (fHandler)
	{	hsIntRect	r = srcRect;

		if (dx > 0)
			r.fRight += dx;
		else
			r.fLeft += dx;
		if (dy > 0)
			r.fBottom += dy;
		else
			r.fTop += dy;

		if (fClip)
		{	hsIntRect	clipBounds;

			fClip->GetRect(&clipBounds);
			if (!r.Intersect(&clipBounds))
				return;
		}
		if (fHandler->HandleIntRect(&r, fClip))
			return;
	}
	fPixels->Scroll(&srcRect, dx, dy, fClip, dirty);
}
