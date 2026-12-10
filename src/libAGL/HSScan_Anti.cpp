// HSScan_Anti: antialiased fills. The path or quad is scaled up four
// times each way and filled into a SuperSampleBlitter, which adds up each
// pixel's sixteen samples in a row of coverage bytes and hands the row to
// the real blitter as its alpha when the fill moves on to the next row.

#include "HSScan.h"
#include "HSScan_Region.h"
#include "hsGBlitter.h"
#include "hsPath.h"
#include "hsExceptions.h"

class SuperSampleBlitter : public hsGBlitter {
	hsIntRect			fBounds;		// in pixels
	const hsScanRegion*	fClip;
	hsGRasterBlitter*	fBlitter;
	int					fWidth;			// fRuns' words, four pixels to a word
	UInt32*				fRuns;			// the current row's coverage
	hsBool				fDirty;
	int					fCurrY;			// the row in fRuns
	int					fSuperLeft, fSuperTop;

	void	FlushBlitter(bool clear)
			{
				if (fClip == nil)
					fBlitter->Blit(fCurrY, fBounds.fLeft, fBounds.fRight - fBounds.fLeft);
				else {
					int		stop = fBounds.fRight;
					Int32	left = fBounds.fLeft;
					Int32	right = stop;

					while (fClip->ClipSpan(fCurrY, &left, &right)) {
						fBlitter->SetAlpha((hsGAlphaByte*)fRuns + left - fBounds.fLeft);
						fBlitter->Blit(fCurrY, left, right - left);
						if (right + 1 >= stop)
							break;
						left = right + 1;
						right = stop;
					}
				}
				if (clear) {
					UInt32*	runs = fRuns;
					int		count = fWidth;

					for (int i = 0; i < count; i++)
						runs[i] = 0;
				}
			}
public:
	static const int XSHIFT;
	static const int YSHIFT;

				SuperSampleBlitter(const hsIntRect* bounds, const hsScanRegion* clip,
									hsGRasterBlitter* blitter, hsGRasterBlitter* solidBlitter);
	virtual		~SuperSampleBlitter();

	virtual void	Blit(int y, int x, int count);
};

const int SuperSampleBlitter::XSHIFT = 2;
const int SuperSampleBlitter::YSHIFT = 2;

// The bit offset in its word of x's pixel (the first pixel in the high
// byte)
#define PIXEL_SHIFT(x)	((~(x) & 12) << 1)

// Adds the samples from x to x + count on row y (in samples) to the runs:
// 16 for each sample, less one for each pixel on the first of its four rows
// so that a full pixel adds up to 255
static void FillSpan(UInt32 runs[], int y, int x, int count)
{
	int		stop = x + count;
	UInt32*	p = &runs[x >> 4];
	int		n = &runs[stop >> 4] - p;
	UInt32	full;
	int		adjust;

	if (y & 3) {
		full = 0x40404040;
		adjust = 0;
	} else {
		full = 0x3F3F3F3F;
		adjust = 1;
	}

	if (n == 0) {
		int		start = x & 15;
		int		end = stop & 15;
		int		shift = 0;
		UInt32	value;

		while (start > 3) {
			start -= 4;
			end -= 4;
			shift += 8;
		}
		if (end <= 4)
			value = (((end - start) << 4) - adjust) << PIXEL_SHIFT(x);
		else {
			value = (((4 - (x & 3)) << 4) - adjust) << PIXEL_SHIFT(x);
			if (end > 11)
				value |= full & 0x7F7F00;
			else if (end > 7)
				value |= (full & 0x7F0000) >> shift;
			value |= (stop & 3) << 4 << PIXEL_SHIFT(stop);
		}
		*p += value;
	} else {
		*p += ((((4 - (x & 3)) << 4) - adjust) << PIXEL_SHIFT(x)) | (full & ~(-1 << PIXEL_SHIFT(x)));
		for (int i = 1; i < n; i++)
			p[i] += full;
		p[n] += ((stop & 3) << 4 << PIXEL_SHIFT(stop)) | (full & ~(0xFFFFFFFF >> ((stop & 12) << 1)));
	}
}

SuperSampleBlitter::SuperSampleBlitter(const hsIntRect* bounds, const hsScanRegion* clip,
										hsGRasterBlitter* blitter, hsGRasterBlitter* solidBlitter)
{
	fBounds = *bounds;
	fClip = clip;
	fBlitter = blitter;
	fSuperLeft = bounds->fLeft << XSHIFT;
	fSuperTop = bounds->fTop << YSHIFT;
	fWidth = (bounds->fRight - bounds->fLeft + 3) >> 2;
	fRuns = new UInt32[fWidth];
	fDirty = false;
	fCurrY = 0x7FFFFFFF;
	if (clip == nil)
		blitter->SetAlpha((hsGAlphaByte*)fRuns);

	UInt32*	runs = fRuns;
	int		count = fWidth;

	for (int i = 0; i < count; i++)
		runs[i] = 0;
}

SuperSampleBlitter::~SuperSampleBlitter()
{
	if (fDirty)
		this->FlushBlitter(false);
	fBlitter->SetAlpha(nil);
	delete[] fRuns;
}

void SuperSampleBlitter::Blit(int y, int x, int count)
{
	int	superY = y >> YSHIFT;

	if (superY != fCurrY) {
		if (fCurrY != 0x7FFFFFFF)
			this->FlushBlitter(true);
		fCurrY = superY;
	}
	FillSpan(fRuns, y - fSuperTop, x - fSuperLeft, count);
	fDirty = true;
}

void HSScan::AntiFillPath(const hsPath* path, const hsScanRegion* clip, hsGRasterBlitter* blitter,
						  hsGRasterBlitter* solidBlitter)
{
	hsThrowIfNilParam(path);
	hsThrowIfNilParam(blitter);

	if (path->IsEmpty() || (clip && clip->IsEmpty()))
		return;

	hsFixedRect	r;
	hsIntRect	ir;
	hsBool		clipIt = false;

	path->GetBounds(&r, false);
	r.RoundOut(&ir);
	if (clip) {
		hsIntRect	cr;

		clipIt = true;
		if (clip->GetRect(&cr)) {		// the rectangle clips ir, and the samples if they reach it
			clip = nil;
			if (cr.Contains(ir.fLeft - 1, ir.fTop - 1, ir.fRight + 1, ir.fBottom + 1))
				clipIt = false;
		}
		if (ir.Intersect(&cr) == false)
			return;
	}
	if (ir.IsEmpty())
		return;

	hsScanRegion		superClip;
	const hsScanRegion*	superClipPtr = nil;
	SuperSampleBlitter	super(&ir, clip, blitter, solidBlitter);

	if (clipIt) {
		superClip.SetRect(ir.fLeft << SuperSampleBlitter::XSHIFT, ir.fTop << SuperSampleBlitter::YSHIFT,
							ir.fRight << SuperSampleBlitter::XSHIFT, ir.fBottom << SuperSampleBlitter::YSHIFT);
		superClipPtr = &superClip;
	}

	hsFixedMatrix	m;
	hsPath			superPath;

	superPath.Transform(m.SetScale(hsIntToFixed(1 << SuperSampleBlitter::XSHIFT),
									hsIntToFixed(1 << SuperSampleBlitter::YSHIFT), 0, 0), path);
	HSScan::FillPath(&superPath, superClipPtr, &super);
}

void HSScan::AntiFillQuad(const hsPoint quad[], const hsScanRegion* clip, hsGRasterBlitter* blitter)
{
	if (clip && clip->IsEmpty())
		return;

	hsFixedRect	r;
	hsIntRect	ir;
	hsBool		clipIt = false;

	r.Set(4, quad);
	r.RoundOut(&ir);
	if (clip) {
		hsIntRect	cr;

		clipIt = true;
		if (clip->GetRect(&cr)) {		// the rectangle clips ir, and the samples if they reach it
			clip = nil;
			if (cr.Contains(ir.fLeft - 1, ir.fTop - 1, ir.fRight + 1, ir.fBottom + 1))
				clipIt = false;
		}
		if (ir.Intersect(&cr) == false)
			return;
	}
	if (ir.IsEmpty())
		return;

	SuperSampleBlitter	super(&ir, clip, blitter, blitter);
	hsScanRegion		superClip;
	const hsScanRegion*	superClipPtr = nil;

	if (clipIt) {
		superClip.SetRect(ir.fLeft << SuperSampleBlitter::XSHIFT, ir.fTop << SuperSampleBlitter::YSHIFT,
							ir.fRight << SuperSampleBlitter::XSHIFT, ir.fBottom << SuperSampleBlitter::YSHIFT);
		superClipPtr = &superClip;
	}

	hsPoint	superQuad[4];

	for (int i = 0; i < 4; i++)
		superQuad[i].Set(quad[i].fX << SuperSampleBlitter::XSHIFT, quad[i].fY << SuperSampleBlitter::YSHIFT);
	HSScan::FillQuad(superQuad, superClipPtr, &super);
}
