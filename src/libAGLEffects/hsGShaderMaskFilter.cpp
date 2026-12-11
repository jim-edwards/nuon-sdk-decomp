// hsGShaderMaskFilter: modulates an alpha mask by a shader's alpha, the
// shader drawn through the matrix scaled by the text size.

#include "hsGShaderMaskFilter.h"
#include "hsGBitmap.h"
#include "hsGAttribute.h"
#include "hsRegistry.h"
#include "hsTemplates.h"
#include "hsMemory.h"
#include <string.h>
#include "hsStream.h"
#include "hsExceptions.h"

const char* hsGShaderMaskFilter::ClassName()
{
	return "hsGShaderMaskFilter";
}

static void* Create_hsGShaderMaskFilter(hsInputStream* stream, hsScalar textSize)
{
	return new hsGShaderMaskFilter(nil, stream, textSize);
}

hsGShaderMaskFilter::hsGShaderMaskFilter(hsGShader* shader, hsScalar stdSize)
	: hsGMaskFilter(hsGMask::kAlpha_MaskType, stdSize)
{
	fShader = shader;
	hsRefCnt_SafeRef(shader);
}

hsGShaderMaskFilter::hsGShaderMaskFilter(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGMaskFilter(reg, stream, textSize)
{
	fShader = nil;
	if (reg == nil)
	{
		hsGStdSizeable::CreateProc	proc = (hsGStdSizeable::CreateProc)stream->ReadAddr();

		if (proc)
			fShader = (hsGShader*)proc(stream, textSize);
	}
	else
	{	char	name[256];
		UInt8	length = stream->ReadByte();

		stream->Read(length, name);
		name[length] = 0;
		fShader = (hsGShader*)reg->ReanimateName(name, stream);
	}
}

hsGShaderMaskFilter::~hsGShaderMaskFilter()
{
	hsRefCnt_SafeUnRef(fShader);
}

void hsGShaderMaskFilter::Filter(const hsMatrix33* matrix, const hsGMask* src, hsGMask* dst) const
{
	hsThrowIfFalse(src && dst && src->GetMaskType() == hsGMask::kAlpha_MaskType && src->fImage != nil);

	dst->fBounds = src->fBounds;
	dst->fRowBytes = src->fRowBytes;
	dst->fMaskType = src->fMaskType;
	dst->fImage = new UInt8[dst->GetImageSize()];

	if (fShader)
	{	hsGBitmap		bitmap;
		hsGAttribute	attr(0);
		hsMatrix33		m;

		m.SetScale(this->GetParamScale(), this->GetParamScale(), 0, 0);
		m.SetConcat(matrix, &m);
		dst->GetBitmap(&bitmap);
		attr.SetFlags(hsGAttribute::kAntiAlias);
		fShader->SetContext(&bitmap, &attr, &m);

		int					left = dst->fBounds.fLeft;
		int					width = dst->fBounds.fRight - left;
		int					bottom = dst->fBounds.fBottom;
		UInt8*				d = dst->fImage;
		const UInt8*		s = src->fImage;
		hsTempArray<UInt8>	storage(width);
		UInt8*				alpha = storage;

		for (int y = dst->fBounds.fTop; y < bottom; y++)
		{	fShader->ShadeSpanAlpha(y, left, width, alpha);
			for (int x = 0; x < width; x++)
				d[x] = s[x] * (alpha[x] + 1) >> 8;
			s += src->fRowBytes;
			d += dst->fRowBytes;
		}
	}
	else
		HS_MEMCPY(dst->fImage, src->fImage, src->GetImageSize());
}

const char* hsGShaderMaskFilter::GetName()
{
	return hsGShaderMaskFilter::ClassName();
}

void hsGShaderMaskFilter::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGMaskFilter::Write(stream, flags);
	if (flags & hsGStdSizeable::kNonPersistent)
		stream->WriteAddr(fShader ? (void*)fShader->GetCreateProc() : (void*)fShader);
	else if (fShader)
	{	const char*	name = fShader->GetName();
		int			length = ::strlen(name);

		stream->WriteByte(length);
		stream->Write(length, name);

		hsNullStream	sizer;

		fShader->Write(&sizer, flags);
		stream->WriteSwap32(sizer.GetBytesWritten());
	}
	else
		stream->WriteByte(0);
	if (fShader)
		fShader->Write(stream, flags);
}

hsGStdSizeable::CreateProc hsGShaderMaskFilter::GetCreateProc()
{
	return Create_hsGShaderMaskFilter;
}
