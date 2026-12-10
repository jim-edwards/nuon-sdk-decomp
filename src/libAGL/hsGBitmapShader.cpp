// hsGBitmapShader: a shader that fills with a bitmap (clamped, repeated or
// mirrored), handing the work to a core shader chosen for the bitmap's
// configuration and the matrix.

#include "hsGBitmapShader.h"
#include "hsGBitmapCoreShader.h"
#include "hsStream.h"
#include "hsExceptions.h"

const char* hsGBitmapShader::ClassName()
{
	return "hsGBitmapShader";
}

static void* Create_hsGBitmapShader(hsInputStream* stream, hsScalar textSize)
{
	return new hsGBitmapShader(nil, stream, textSize);
}

hsGBitmapShader::hsGBitmapShader() : hsGShader(0)
{
	fTileMode = kClampTile;
	fDeviceCoords = false;
	fShadeWorker = nil;
	fWeOwnThePixels = false;
	fBitmap.fImage = nil;
}

hsGBitmapShader::hsGBitmapShader(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGShader(reg, stream, textSize)
{
	this->SetTileMode((TileMode)stream->ReadByte());
	this->SetDeviceCoords(stream->ReadByte());

	hsGBitmap	bitmap;

	switch (stream->ReadByte()) {
	case 0:
		break;
	case 1:
		bitmap.Read(stream);
		this->SetBitmap(&bitmap, true);
		break;
	default:
		hsThrowString("bad stream value");
	}
}

hsGBitmapShader::~hsGBitmapShader()
{
	hsRefCnt_SafeUnRef(fShadeWorker);
	this->SetBitmap(nil, false);
}

void hsGBitmapShader::ChooseShaderWorker(const hsGAttribute* attr, const hsMatrix* matrix)
{
	hsRefCnt_SafeUnRef(fShadeWorker);
	fShadeWorker = hsGBitmapCoreShader::ChooseShader(&fBitmap, attr, matrix, fTileMode);
}

void hsGBitmapShader::SetContext(const hsGBitmap* device, const hsGAttribute* attr, const hsMatrix* matrix)
{
	hsMatrix	tmp;

	if (fDeviceCoords)
		matrix = &fLocalMatrix;
	else {
		tmp.SetConcat(matrix, &fLocalMatrix);
		matrix = &tmp;
	}
	this->ChooseShaderWorker(attr, matrix);
	fShadeWorker->SetContext(device, attr, matrix);
}

void hsGBitmapShader::SetBitmap(const hsGBitmap* bitmap, hsBool shaderOwnsPixels)
{
	if (fBitmap.fImage && fWeOwnThePixels)
		delete[] (UInt32*)fBitmap.fImage;
	fWeOwnThePixels = (hsBool16)shaderOwnsPixels;
	if (bitmap)
		fBitmap = *bitmap;
	else {
		fBitmap.fWidth = fBitmap.fHeight = fBitmap.fRowBytes = 0;
		fBitmap.fImage = nil;
	}
}

hsBool hsGBitmapShader::IsOpaque()
{
	return fShadeWorker->IsOpaque();
}

void hsGBitmapShader::ShadeSpan(int y, int x, int count, hsColor32 src[])
{
	fShadeWorker->ShadeSpan(y, x, count, src);
}

void hsGBitmapShader::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGShader::Write(stream, flags);
	stream->WriteByte(fTileMode);
	stream->WriteByte(fDeviceCoords);
	if (fBitmap.fImage) {
		stream->WriteByte(1);
		fBitmap.Write(stream);
	} else
		stream->WriteByte(0);
}

hsGStdSizeable::CreateProc hsGBitmapShader::GetCreateProc()
{
	return Create_hsGBitmapShader;
}

const char* hsGBitmapShader::GetName()
{
	return hsGBitmapShader::ClassName();
}
