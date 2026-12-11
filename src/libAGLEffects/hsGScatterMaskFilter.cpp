// hsGScatterMaskFilter: scatters each pixel of an alpha mask, taking its
// coverage from a random nearby pixel within the (matrix-scaled) radius.
// Unless kNoGrow_Flag is set the mask grows by the radius on each side;
// with it, a pixel never gets more coverage than it had.

#include "hsGScatterMaskFilter.h"
#include "hsRandom.h"
#include "hsStream.h"

const char* hsGScatterMaskFilter::ClassName()
{
	return "hsGScatterMaskFilter";
}

static void* Create_ScatterMaskFilter(hsInputStream* stream, hsScalar textSize)
{
	return new hsGScatterMaskFilter(nil, stream, textSize);
}

hsGScatterMaskFilter::hsGScatterMaskFilter(hsScalar radius, UInt32 flags, hsScalar stdSize)
	: hsGMaskFilter(hsGMask::kAlpha_MaskType, stdSize)
{
	fFlags = flags;
	this->SetRadius(radius);
}

hsGScatterMaskFilter::hsGScatterMaskFilter(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGMaskFilter(reg, stream, textSize)
{
	fRadius = stream->ReadSwap32();
	fFlags = stream->ReadSwap32();
}

void hsGScatterMaskFilter::SetRadius(hsScalar radius)
{
	if (radius < 0)
		radius = 0;
	fRadius = radius;
}

Int32 hsGScatterMaskFilter::ScaleRadius(const hsMatrix33* matrix) const
{
	hsVector	v = { fRadius, fRadius };

	if (matrix)
		matrix->MapVectors(1, &v, &v);
	return hsFixedRound(hsMagnitude32(v.fX, v.fY));
}

void hsGScatterMaskFilter::Filter(const hsMatrix33* matrix, const hsGMask* src, hsGMask* dst) const
{
	int	radius = this->ScaleRadius(matrix);

	dst->fMaskType = src->fMaskType;
	dst->fBounds = src->fBounds;
	if ((fFlags & kNoGrow_Flag) == 0)
		dst->fBounds.Inset(-radius, -radius);
	dst->fRowBytes = dst->fBounds.Width();
	dst->fImage = new UInt8[dst->GetImageSize()];

	int				width = src->fBounds.Width();
	int				height = src->fBounds.Height();
	const UInt8*	srcImage = src->fImage;
	UInt8*			d = dst->fImage;
	hsRandom		rand;

	rand.SetSeed(width * height * radius);

	if (fFlags & kNoGrow_Flag)
	{	for (int y = 0; y < height; y++)
			for (int x = 0; x < width; x++)
			{	int			rowBytes = src->fRowBytes;
				UInt8		v = srcImage[y * rowBytes + x];
				int			sx = ((rand.NextSFixed() * radius) >> 16) + x;
				UInt8		s;

				if (sx < 0 || sx >= width)
					s = 0;
				else
				{	int	sy = ((rand.NextSFixed() * radius) >> 16) + y;

					if (sy < 0 || sy >= height)
						s = 0;
					else
					{	s = srcImage[sy * rowBytes + sx];
						if (s > v)
							s = v;
					}
				}
				*d++ = s;
			}
	}
	else
	{	int	right = dst->fBounds.Width() - radius;
		int	bottom = dst->fBounds.Height() - radius;

		for (int y = -radius; y < bottom; y++)
			for (int x = -radius; x < right; x++)
			{	int		rowBytes = src->fRowBytes;
				int		sx = ((rand.NextSFixed() * radius) >> 16) + x;
				UInt8	s;

				if (sx < 0 || sx >= width)
					s = 0;
				else
				{	int	sy = ((rand.NextSFixed() * radius) >> 16) + y;

					if (sy < 0 || sy >= height)
						s = 0;
					else
						s = srcImage[sy * rowBytes + sx];
				}
				*d++ = s;
			}
	}
}

void hsGScatterMaskFilter::FilterBounds(const hsMatrix33* matrix, hsIntRect* bounds) const
{
	if (fFlags & kNoGrow_Flag)
		return;

	int	radius = this->ScaleRadius(matrix);

	bounds->Inset(-radius, -radius);
}

const char* hsGScatterMaskFilter::GetName()
{
	return "hsGScatterMaskFilter";
}

void hsGScatterMaskFilter::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGMaskFilter::Write(stream, flags);
	stream->WriteSwap32(fRadius);
	stream->WriteSwap32(fFlags);
}

hsGStdSizeable::CreateProc hsGScatterMaskFilter::GetCreateProc()
{
	return Create_ScatterMaskFilter;
}
