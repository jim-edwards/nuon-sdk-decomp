// hsGShader: what every shader shares: its local matrix, the defaults of
// its virtual functions, and alpha from colors; and hsGInternalShader,
// for shaders that are never streamed.

#include "hsGShader.h"
#include "hsTemplates.h"
#include "hsExceptions.h"

hsGShader::hsGShader(hsScalar stdSize) : hsGStdSizeable(stdSize)
{
	fLocalMatrix.Reset();
}

hsGShader::hsGShader(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGStdSizeable(reg, stream, textSize)
{
	fLocalMatrix.Read(stream);
}

hsBool hsGShader::IsOpaque()
{
	return false;
}

void hsGShader::SetContext(const hsGBitmap* device, const hsGAttribute* attr,
			   const hsMatrix* matrix)
{
}

void hsGShader::ShadeSpanAlpha(int y, int x, int count, UInt8 alpha[])
{
	if (this->IsOpaque()) {
		for (int i = 0; i < count; i++)
			alpha[i] = 0xFF;
	} else {
		hsTempArray<hsColor32>	storage(count);
		hsColor32*		colors = storage;

		this->ShadeSpan(y, x, count, colors);
		for (int i = 0; i < count; i++)
			alpha[i] = colors[i].a;
	}
}

void hsGShader::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGStdSizeable::Write(stream, flags);
	fLocalMatrix.Write(stream);
}

void hsGShader::SetLocalMatrix(const hsMatrix* mat)
{
	if (mat)
		fLocalMatrix = *mat;
	else
		fLocalMatrix.Reset();
}

hsBool hsGShader::WriteSVG(hsXMLWriter* xml, const char id[])
{
	return false;
}

hsGInternalShader::hsGInternalShader() : hsGShader(0)
{
}

hsGStdSizeable::CreateProc hsGInternalShader::GetCreateProc()
{
	throw hsException(hsError::kInternal);
}

const char* hsGInternalShader::GetName()
{
	throw hsException(hsError::kInternal);
}
