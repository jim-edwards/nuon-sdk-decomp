// hsGOffscreenDevice.h: a raster device that draws into memory of its own
// (an hsOffscreen). The SDK doesn't have this header; it is written from
// libAGL's objects.

#ifndef hsGOffscreenDevice_DEFINED
#define hsGOffscreenDevice_DEFINED

#include "hsGRasterDevice.h"
#include "hsOffscreen.h"

class hsGOffscreenDevice : public hsGRasterDevice {
	void*		fPixels;	// while locked
	hsIntRect	fBounds;
	hsOffscreen	fOffscreen;
public:
			hsGOffscreenDevice();
			hsGOffscreenDevice(int width, int height, int pixelSize);
	virtual		~hsGOffscreenDevice();

	virtual void	SetPixels(const hsGBitmap* pixels);

	virtual void	SetSize(int width, int height, int pixelSize);
	virtual void	CopyToScreen(int x, int y, void* screen, hsBool doDither);
	virtual void	CopyToScreen(const hsIntRect* src, const hsIntRect* dst,
				     void* screen, hsBool doDither);
	virtual void	SetPixelHandle(void* handle);
};

#endif
