// hsGBitmapBlitters: the blitters that draw a 32-bit bitmap through a
// matrix onto a 16-bit device, point-sampled or filtered, and their base,
// which holds the source. The SDK doesn't ship this header; it is written
// from the object (gcc emits these classes' vtables where their Blit is
// defined, which it does only for classes declared outside the main file).

#ifndef hsGBitmapBlitters_DEFINED
#define hsGBitmapBlitters_DEFINED

#include "hsGBlitter.h"

class hsGBitmapBlitter : public hsGRasterBlitter {
protected:
	hsGBitmap		fSource;
public:
					hsGBitmapBlitter(const hsGBitmap* device, const hsGBitmap* source);
};

class Perspective_Dst16_Blitter : public hsGBitmapBlitter {
	int				fFilter;
	hsBool			fHasAlpha;
	unsigned		fBlend256;
	hsFixedMatrix	fMatrix;
	UInt32			fMatType;
public:
					Perspective_Dst16_Blitter(const hsGBitmap* device, const hsGBitmap* source, const hsFixedMatrix* matrix,
											  UInt32 matType, int filter, unsigned blend256)
						: hsGBitmapBlitter(device, source), fFilter(filter), fBlend256(blend256)
					{
						fMatrix = *matrix;
						fMatType = matType;
						fHasAlpha = source->GetConfig() == hsGBitmap::kARGB32Config;
					}

	virtual void	Blit(int y, int x, int count);
};

class Linear_Nofilter_Dst16_Blitter : public hsGBitmapBlitter {
	hsBool			fHasAlpha;
	unsigned		fBlend256;
	hsFixedMatrix	fMatrix;
	UInt32			fMatType;
public:
					Linear_Nofilter_Dst16_Blitter(const hsGBitmap* device, const hsGBitmap* source, const hsFixedMatrix* matrix,
												  UInt32 matType, unsigned blend256)
						: hsGBitmapBlitter(device, source), fBlend256(blend256)
					{
						fMatrix = *matrix;
						fMatType = matType;
						fHasAlpha = source->GetConfig() == hsGBitmap::kARGB32Config;
					}

	virtual void	Blit(int y, int x, int count);
};

class Linear_Filter_Dst16_Blitter : public hsGBitmapBlitter {
	hsBool			fHasAlpha;
	unsigned		fBlend256;
	hsFixedMatrix	fMatrix;
	UInt32			fMatType;
public:
					Linear_Filter_Dst16_Blitter(const hsGBitmap* device, const hsGBitmap* source, const hsFixedMatrix* matrix,
												UInt32 matType, unsigned blend256)
						: hsGBitmapBlitter(device, source), fBlend256(blend256)
					{
						fMatrix = *matrix;
						fMatType = matType;
						fHasAlpha = source->GetConfig() == hsGBitmap::kARGB32Config;
					}

	virtual void	Blit(int y, int x, int count);
};

#endif
