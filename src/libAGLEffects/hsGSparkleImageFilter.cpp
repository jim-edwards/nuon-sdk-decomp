// hsGSparkleImageFilter: adds a random amount, up to its range either way,
// to each color component of an ARGB image, keeping the components under
// the pixel's alpha.

#include "hsGSparkleImageFilter.h"
#include "hsGBitmap.h"
#include "hsExceptions.h"

hsGSparkleImageFilter::hsGSparkleImageFilter(UInt8 range)
{
	fMod = range;
}

inline UInt8 hsGSparkleImageFilter::SparkleByte(UInt8 value, UInt8 max)
{
	int	v = value + fRand.NextSMod(fMod);

	if (v < 0)
		v = 0;
	else if (v > max)
		v = max;
	return v;
}

hsBool hsGSparkleImageFilter::FilterImage(const hsGBitmap* src, hsGBitmap* dst)
{
	hsThrowIfFalse(src->GetConfig() == hsGBitmap::kARGB32Config &&
				   src->GetConfig() == hsGBitmap::kARGB32Config);

	if (fMod == 0)
		return false;

	fRand.SetSeed(0);
	for (UInt32 y = 0; y < src->fHeight; y++)
	{	const hsColor32*	s = (const hsColor32*)((char*)src->fImage + y * src->fRowBytes);
		hsColor32*			d = (hsColor32*)((char*)dst->fImage + y * dst->fRowBytes);

		for (UInt32 x = 0; x < src->fWidth; x++)
		{	UInt8	a = s[x].a;
			UInt8	r = this->SparkleByte(s[x].r, s[x].a);
			UInt8	g = this->SparkleByte(s[x].g, s[x].a);
			UInt8	b = this->SparkleByte(s[x].b, s[x].a);

			d[x].SetARGB(a, r, g, b);
		}
	}
	return true;
}

const char* hsGSparkleImageFilter::GetName()
{
	return "hsGSparkleImageFilter";
}
