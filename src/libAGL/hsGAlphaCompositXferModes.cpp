// hsGAlphaCompositXferModes: the Porter-Duff alpha compositing modes as
// transfer modes into an alpha-only (kAlpha8Config) bitmap. kSrc and
// kSrcOver are the opaque and alpha modes; the others combine the source
// and destination alpha with a procedure from a table.

#include "hsGAlphaComposit.h"
#include "hsGXferMode.h"
#include "hsGBitmap.h"
#include "hsExceptions.h"
#include "hsGBlitter_Internal.h"

typedef unsigned (*AlphaProc)(unsigned src, unsigned dst);

static unsigned AlphaProc_DstOver(unsigned src, unsigned dst)
{
	return dst + Alpha256_Multiply(src, 256 - dst);
}

static unsigned AlphaProc_SrcIn(unsigned src, unsigned dst)
{
	return Alpha256_Multiply(src, Alpha255To256(dst));
}

static unsigned AlphaProc_DstIn(unsigned src, unsigned dst)
{
	return Alpha256_Multiply(dst, Alpha255To256(src));
}

static unsigned AlphaProc_SrcOut(unsigned src, unsigned dst)
{
	return Alpha256_Multiply(src, 256 - dst);
}

static unsigned AlphaProc_DstOut(unsigned src, unsigned dst)
{
	return Alpha256_Multiply(dst, 256 - src);
}

static const AlphaProc gAlphaProcs[] = {
	nil,		// kClear: hsGAlphaCompositMode_Clear
	nil,		// kSrc: hsGOpaqueMode
	nil,		// kSrcOver: hsGAlphaMode
	AlphaProc_DstOver,
	AlphaProc_SrcIn,
	AlphaProc_DstIn,
	AlphaProc_SrcOut,
	AlphaProc_DstOut
};

class hsGAlphaCompositMode : public hsGXferMode {
protected:
	AlphaProc	fProc;
public:
			hsGAlphaCompositMode(hsGAlphaComposit::Mode mode);

	virtual void	ResolveColors8888(int count, const hsColor32 src[], hsColor32 dst[], const hsGAlphaByte antialias[]);
	virtual void	ResolveColors555(int count, const hsColor32 src[], UInt16 dst[], const hsGAlphaByte antialias[]);
	virtual void	ResolveColors8(int count, const hsColor32 src[], UInt8 dst[], hsGColorTable* ctable, const hsGAlphaByte antialias[]);
	virtual void	ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[]);
};

hsGAlphaCompositMode::hsGAlphaCompositMode(hsGAlphaComposit::Mode mode)
{
	fProc = gAlphaProcs[mode];
}

void hsGAlphaCompositMode::ResolveColors555(int count, const hsColor32 src[], UInt16 dst[], const hsGAlphaByte antialias[])
{
}

void hsGAlphaCompositMode::ResolveColors8(int count, const hsColor32 src[], UInt8 dst[], hsGColorTable* ctable, const hsGAlphaByte antialias[])
{
}

void hsGAlphaCompositMode::ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[])
{
	AlphaProc	proc = fProc;
	int			i;

	if (antialias == nil)
		for (i = 0; i < count; i++)
			dst[i] = proc(src[i], dst[i]);
	else
		for (i = 0; i < count; i++)
			dst[i] = Alpha256_Blend(proc(src[i], dst[i]), dst[i], Alpha255To256(antialias[i]));
}

void hsGAlphaCompositMode::ResolveColors8888(int count, const hsColor32 src[], hsColor32 dst[], const hsGAlphaByte antialias[])
{
}

class hsGAlphaCompositMode_Clear : public hsGAlphaCompositMode {
public:
	hsGAlphaCompositMode_Clear(hsGAlphaComposit::Mode mode) : hsGAlphaCompositMode(mode) {}

	virtual void	ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[])
	{
		if (antialias == nil)
			for (int i = 0; i < count; i++)
				dst[i] = 0;
		else
			for (int i = 0; i < count; i++) {
				unsigned	scale = 256 - antialias[i];
				dst[i] = dst[i] * scale >> 8;
			}
	}
};

hsGXferMode* hsGAlphaComposit::ChooseXferMode(const hsGBitmap* device, Mode mode)
{
	hsThrowIfFalse(device && device->GetConfig() == hsGBitmap::kAlpha8Config);

	if (device == nil)
		return nil;
	if (device->GetConfig() == hsGBitmap::kAlpha8Config)
		switch (mode) {
		case kClear:
			return new hsGAlphaCompositMode_Clear(mode);
		case kSrc:
			return new hsGOpaqueMode;
		case kSrcOver:
			return new hsGAlphaMode;
		default:
			return new hsGAlphaCompositMode(mode);
		}
	return nil;
}
