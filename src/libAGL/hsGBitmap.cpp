// hsGBitmap: a bitmap's configuration, flags and color table, comparing
// and copying bitmaps (sharing the pixels), filling one with a color, and
// reading and writing one to a stream.

#include "hsGBitmap.h"
#include "hsGColorTable.h"
#include "hsGBlitter_Internal.h"
#include "hsStream.h"
#include "hsExceptions.h"

hsGBitmap::hsGBitmap(Config config)
{
	fImage = nil;
	fFlags = 0;
	fCTable = nil;
	this->SetConfig(config);
}

hsGBitmap::hsGBitmap(const hsGBitmap& src)
{
	fConfig = src.fConfig;
	fFlags = src.fFlags;
	fPixelSize = src.fPixelSize;
	fTranspIndex = src.fTranspIndex;
	fCTable = src.fCTable;
	fWidth = src.fWidth;
	fHeight = src.fHeight;
	fRowBytes = src.fRowBytes;
	fImage = src.fImage;
	fNuonRasterP = src.fNuonRasterP;
	hsRefCnt_SafeRef(fCTable);
}

hsGBitmap::~hsGBitmap()
{
	hsRefCnt_SafeUnRef(fCTable);
}

void hsGBitmap::SetConfig(Config config)
{
	int	pixelSize = 0;

	fConfig = config;
	switch (config) {
	case kNoConfig:
		break;
	case kRGB32Config:
	case kARGB32Config:
		pixelSize = 32;
		break;
	case kRGB24Config:
		pixelSize = 24;
		break;
	case k555Config:
		pixelSize = 16;
		break;
	case kIndex8Config:
	case kAlpha8Config:
		pixelSize = 8;
		break;
	default:
		hsThrowIfBadParam(true);
	}
	fPixelSize = pixelSize;
	if (config != kIndex8Config) {
		hsRefCnt_SafeUnRef(fCTable);
		fCTable = nil;
	}
}

void hsGBitmap::SetFlags(UInt32 flags)
{
	fFlags = flags & (kOddFieldFlag | kEvenFieldFlag | kTranspIndexFlag);
}

void hsGBitmap::SetColorTable(hsGColorTable* ctable)
{
	hsRefCnt_SafeAssign(fCTable, ctable);
}

void hsGBitmap::operator=(const hsGBitmap& src)
{
	if (this != &src) {
		fConfig = src.fConfig;
		fPixelSize = src.fPixelSize;
		fFlags = src.fFlags;
		fTranspIndex = src.fTranspIndex;
		fWidth = src.fWidth;
		fHeight = src.fHeight;
		fRowBytes = src.fRowBytes;
		fImage = src.fImage;
		fNuonRasterP = src.fNuonRasterP;
		hsRefCnt_SafeAssign(fCTable, src.fCTable);
	}
}

// (As VM Labs built it, two bitmaps are equal only when kTranspIndexFlag is
// set.)
hsBool operator==(const hsGBitmap& a, const hsGBitmap& b)
{
	if (a.fFlags == b.fFlags && a.fConfig == b.fConfig &&
			a.fWidth == b.fWidth && a.fHeight == b.fHeight &&
			a.fNuonRasterP == b.fNuonRasterP && a.fRowBytes == b.fRowBytes &&
			(a.fFlags & hsGBitmap::kTranspIndexFlag))
		return a.fTranspIndex == b.fTranspIndex;
	return false;
}

void hsGBitmap::Erase(const hsGColor* color) const
{
	if (fHeight == 0 || fWidth == 0 || fImage == nil)
		return;

	UInt32		rowBytes = fRowBytes;
	unsigned	scale = Alpha255To256(color->fA >> 8);
	unsigned	r = Alpha256_Multiply(color->fR >> 8, scale);
	unsigned	g = Alpha256_Multiply(color->fG >> 8, scale);
	unsigned	b = Alpha256_Multiply(color->fB >> 8, scale);
	char*		stop = (char*)fImage + fHeight * rowBytes;
	int			width = fWidth;

	switch (fConfig) {
	case k555Config: {
		char*	row = (char*)fImage;
		unsigned	r5 = r >> 3;
		unsigned	g5 = g >> 3;
		unsigned	b5 = b >> 3;
		// (with the alpha bit clear)
		UInt16	pixel = (ALPHA_MASK_16 | Set_Red_16(r5) | Set_Green_16(g5) | Set_Blue_16(b5)) & 0x7FFF;

		do {
			UInt16*	p = (UInt16*)row;
			int		n = width >> 3;

			while (--n >= 0) {
				*p++ = pixel;
				*p++ = pixel;
				*p++ = pixel;
				*p++ = pixel;
				*p++ = pixel;
				*p++ = pixel;
				*p++ = pixel;
				*p++ = pixel;
			}
			int	rem = width & 7;

			for (int i = 0; i < rem; i++)
				*p++ = pixel;
			row += rowBytes;
		} while (row < stop);
	} break;
	case kIndex8Config:
	case kAlpha8Config: {
		char*	row = (char*)fImage;
		UInt8	value;

		if (fConfig == kIndex8Config)
			value = fCTable->ColorToIndex(color);
		else
			value = color->fA >> 8;
		do {
			UInt8*	p = (UInt8*)row;
			int		n = width >> 3;

			while (--n >= 0) {
				*p++ = value;
				*p++ = value;
				*p++ = value;
				*p++ = value;
				*p++ = value;
				*p++ = value;
				*p++ = value;
				*p++ = value;
			}
			int	rem = width & 7;

			for (int i = 0; i < rem; i++)
				*p++ = value;
			row += rowBytes;
		} while (row < stop);
	} break;
	default:
		hsThrowString("unknown config");
	}
}

void hsGBitmap::Read(hsInputStream* stream)
{
	UInt8	config = stream->ReadByte();

	this->SetConfig(Config(config));
	this->SetFlags(stream->ReadByte());
	fTranspIndex = stream->ReadByte();
	fWidth = stream->ReadSwap32();
	fHeight = stream->ReadSwap32();
	fRowBytes = stream->ReadSwap32();
	fImage = nil;
	fImage = new UInt32[(this->ImageSize() + 3) >> 2];

	switch (config) {
	case k555Config:
		for (UInt32 y = 0; y < fHeight; y++)
			stream->ReadSwap16(fWidth, (UInt16*)((char*)fImage + y * fRowBytes));
		break;
	case kIndex8Config:
	case kAlpha8Config:
		for (UInt32 y = 0; y < fHeight; y++)
			stream->Read(fWidth, (char*)fImage + y * fRowBytes);
		break;
	default:
		hsThrowString("unknown config");
	}
}

void hsGBitmap::Write(hsOutputStream* stream) const
{
	stream->WriteByte(fConfig);
	stream->WriteByte(fFlags);
	stream->WriteByte(fTranspIndex);
	stream->WriteSwap32(fWidth);
	stream->WriteSwap32(fHeight);
	stream->WriteSwap32(fRowBytes);

	switch (fConfig) {
	case k555Config:
		for (UInt32 y = 0; y < fHeight; y++)
			stream->WriteSwap16(fWidth, (const UInt16*)((char*)fImage + y * fRowBytes));
		break;
	case kIndex8Config:
	case kAlpha8Config:
		for (UInt32 y = 0; y < fHeight; y++)
			stream->Write(fWidth, (char*)fImage + y * fRowBytes);
		break;
	default:
		hsThrowString("unknown config");
	}
}
