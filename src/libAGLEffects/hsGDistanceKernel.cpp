// hsGDistanceKernel: spreads each pixel of a mask out to a distance,
// falling off from the inner radius to the outer one, by stamping a kernel
// of falloff values into an image and keeping the larger value.

#include "hsGDistanceKernel.h"

hsGDistanceKernel::hsGDistanceKernel(int innerRadius, int outerRadius, UInt8 image[], int rowBytes, int maxValue)
{
	fImage = image;
	fMaxValue = maxValue;
	fRowBytes = rowBytes;
	fDiameter = outerRadius * 2 + 1;
	if (outerRadius > innerRadius)
		fUnitScale = hsFixed1 / (outerRadius - innerRadius);
	else
		fUnitScale = hsFixed1;

	hsFixed	inner = hsIntToFixed(innerRadius);

	fKernel = new int[fDiameter * fDiameter];

	hsFixed	scale = fUnitScale * maxValue;
	int*	k = fKernel;

	for (int y = -outerRadius; y <= outerRadius; y++)
		for (int x = -outerRadius; x <= outerRadius; x++)
		{	hsFixed	dist = hsIntToFixed(hsFracSqrt(x * x + y * y)) >> 7;

			if (dist <= inner)
				*k++ = maxValue;
			else
			{	int	value = maxValue - (hsFixMul(dist - inner, scale) >> 16);

				if (value < 0)
					value = 0;
				*k++ = value;
			}
		}
}

hsGDistanceKernel::~hsGDistanceKernel()
{
	delete[] fKernel;
}

inline void hsGDistanceKernel::Apply(int x, int y, unsigned maskValue) const
{
	const int*	kernel = fKernel;
	int			sub = ((255 - maskValue) * fUnitScale) >> 16;
	int			i = fDiameter;
	int			diameter = i;
	int			rowBytes = fRowBytes;
	UInt8*		row = fImage + y * rowBytes + x;

	do {
		for (int j = 0; j < diameter; j++)
		{	int	value = kernel[j] - sub;

			if (row[j] < value)
				row[j] = value;
		}
		row += rowBytes;
		kernel += diameter;
	} while (--i);
}

void hsGDistanceKernel::Apply(const hsGBitmap* src, hsBool mergeWithSource)
{
	int			width = src->fWidth;
	int			height = src->fHeight;
	int			srcRowBytes = src->fRowBytes;
	const char*	srcRow = (const char*)src->fImage;
	int			x, y;
	UInt8		m;

	for (x = 0; x < width; x++)
		if ((UInt8)srcRow[x] != 0)
			this->Apply(x, 0, (UInt8)srcRow[x]);

	srcRow += srcRowBytes;
	for (y = 1; y < height - 1; y++)
	{	if ((m = srcRow[0]) != 0)
			this->Apply(0, y, m);

		const UInt8*	row = (const UInt8*)srcRow;

		for (x = 1; x < width - 1; x++)
			if (row[x] != 0 &&
				(row[x - 1] < 255 || row[x + 1] < 255 ||
				 row[x - srcRowBytes] < 255 || row[x + srcRowBytes] < 255))
				this->Apply(x, y, row[x]);

		if ((m = srcRow[width - 1]) != 0)
			this->Apply(width - 1, y, m);
		srcRow += srcRowBytes;
	}

	if (height > 1)
	{	for (x = 0; x < width; x++)
			if ((m = srcRow[x]) != 0)
				this->Apply(x, y, m);
	}

	if (mergeWithSource)
	{	const UInt8*	s = (const UInt8*)src->fImage;
		int				radius = fDiameter >> 1;
		UInt8*			dst = fImage + radius * fRowBytes + radius;

		if (fMaxValue == 255)
		{	for (y = 0; y < height; y++)
			{	for (x = 0; x < width; x++)
					if (dst[x] < (UInt8)((const char*)s)[x])
						dst[x] = ((const char*)s)[x];
				s += srcRowBytes;
				dst += fRowBytes;
			}
		}
		else
		{	int	scale = fMaxValue + 1;

			for (y = 0; y < height; y++)
			{	for (x = 0; x < width; x++)
				{	UInt8	value = (s[x] * scale) >> 8;

					if (dst[x] < value)
						dst[x] = value;
				}
				s += srcRowBytes;
				dst += fRowBytes;
			}
		}
	}
}
