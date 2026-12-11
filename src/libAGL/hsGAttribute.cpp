// hsGAttribute.cpp: the drawing attributes (color, frame, text, and the
// shader, transfer mode, mask filter, path effect, rasterizer and image
// filter objects), their flattening, and the font strikes they describe.

// The original emits the headers' inline functions as global functions at
// the end of the object.
#pragma implementation "hsGAttribute.h"
#pragma implementation "hsGImageFilter.h"

#include "hsGAttribute.h"
#include "hsExceptions.h"
#include "hsGImageFilter.h"
#include "hsGShader.h"
#include "hsGXferMode.h"
#include "hsGMaskFilter.h"
#include "hsGPathEffect.h"
#include "hsGRasterizer.h"
#include "hsGBlitter.h"
#include "hsGText.h"
#include "hsGFont.h"
#include "hsGFontScaler.h"
#include "hsDescriptor.h"
#include "hsRegistry.h"
#include "hsRAMStream.h"
#include "hsUnicode.h"
#include "hsPath.h"
#include "HSScan.h"
#include "hsTemplates.h"

hsGAttribute::hsGAttribute(UInt32 flags)
{
	fScalerProc = nil;
	fRealFontID = 0;
	fSimpleDescDirty = true;
	fSimpleDesc = nil;
	fStrikeDesc = nil;
	fCachedColorBlitter = nil;

	fFlags = flags;
	fColor.SetARGB(0xFFFF, 0, 0, 0);
	fFrameSize = 0;
	fMiterLimit = hsIntToScalar(4);
	fMinWidth = 0;
	fCapType = kButtCap;
	fJoinType = kMiterJoin;
	fFontID = 0;
	fTextSize = hsIntToScalar(12);
	fTextEncoding = kAsciiEncoding;
	fTextFace = nil;
	fTextSpacing = nil;
	fShader = nil;
	fXferMode = nil;
	fMaskFilter = nil;
	fPathEffect = nil;
	fRasterizer = nil;
	fImageFilter = nil;
}

hsGAttribute::hsGAttribute(const hsGAttribute& src)
{
	fScalerProc = nil;
	fRealFontID = 0;
	fSimpleDescDirty = true;
	fSimpleDesc = nil;
	fStrikeDesc = nil;
	fCachedColorBlitter = nil;

	fTextFace = nil;
	fTextSpacing = nil;
	fShader = nil;
	fXferMode = nil;
	fMaskFilter = nil;
	fPathEffect = nil;
	fRasterizer = nil;
	fImageFilter = nil;
	*this = src;
}

hsGAttribute::~hsGAttribute()
{
	delete fTextFace;
	delete fTextSpacing;
	hsRefCnt_SafeUnRef(fShader);
	hsRefCnt_SafeUnRef(fXferMode);
	hsRefCnt_SafeUnRef(fMaskFilter);
	hsRefCnt_SafeUnRef(fPathEffect);
	hsRefCnt_SafeUnRef(fRasterizer);
	hsRefCnt_SafeUnRef(fImageFilter);
	hsRefCnt_SafeUnRef(fCachedColorBlitter);
	if (fSimpleDesc)
		hsDescriptor_Delete(fSimpleDesc);
	if (fStrikeDesc)
		hsDescriptor_Delete(fStrikeDesc);
}

hsGAttribute& hsGAttribute::operator=(const hsGAttribute& src)
{
	hsRefCnt_SafeUnRef(fCachedColorBlitter);
	if (fSimpleDesc)
		hsDescriptor_Delete(fSimpleDesc);
	if (fStrikeDesc)
		hsDescriptor_Delete(fStrikeDesc);
	fScalerProc = nil;
	fRealFontID = 0;
	fSimpleDescDirty = true;
	fSimpleDesc = nil;
	fStrikeDesc = nil;
	fCachedColorBlitter = nil;

	fFlags = src.fFlags;
	fColor = src.fColor;
	fFrameSize = src.fFrameSize;
	fMiterLimit = src.fMiterLimit;
	fMinWidth = src.fMinWidth;
	fCapType = src.fCapType;
	fJoinType = src.fJoinType;
	fTextEncoding = src.fTextEncoding;
	fFontID = src.fFontID;
	fTextSize = src.fTextSize;

	this->SetTextFace(src.fTextFace);
	this->SetTextSpacing(src.fTextSpacing);

	hsRefCnt_SafeAssign(fShader, src.fShader);
	hsRefCnt_SafeAssign(fXferMode, src.fXferMode);
	hsRefCnt_SafeAssign(fMaskFilter, src.fMaskFilter);
	hsRefCnt_SafeAssign(fPathEffect, src.fPathEffect);
	hsRefCnt_SafeAssign(fRasterizer, src.fRasterizer);
	hsRefCnt_SafeAssign(fImageFilter, src.fImageFilter);
	return *this;
}

hsScalar hsGAttribute::GetFrameSize(const hsMatrix* matrix) const
{
	if (matrix == nil || fMinWidth == 0 || fFrameSize == 0)
		return fFrameSize;

	hsVector	unit[2] = { { hsScalar1, 0 }, { 0, hsScalar1 } };

	matrix->MapVectors(2, unit, unit);

	hsScalar	scale = hsMagnitude32(unit[0].fX, unit[0].fY);
	hsScalar	scaleY = hsMagnitude32(unit[1].fX, unit[1].fY);

	if (scaleY < scale)
		scale = scaleY;
	if (hsScalarMul(scale, fFrameSize) >= fMinWidth)
		return fFrameSize;
	if (scale <= 7)
		return 0;
	return hsScalarDiv(fMinWidth, scale);
}

void hsGAttribute::GetColor(hsGColor* color) const
{
	if (color)
		*color = fColor;
}

hsBool hsGAttribute::GetTextFace(hsGTextFace* face) const
{
	if (fTextFace == nil)
		return false;
	if (face)
		*face = *fTextFace;
	return true;
}

hsBool hsGAttribute::GetTextSpacing(hsGTextSpacing* spacing) const
{
	if (fTextSpacing == nil)
		return false;
	if (spacing)
		*spacing = *fTextSpacing;
	return true;
}

hsBool hsGAttribute::SetFlags(UInt32 flags)
{
	if ((flags & ~(kValidFlags | kDropOutControl_hsGAttribute)) == 0 && fFlags != flags) {
		fFlags = flags;
		if (fStrikeDesc) {
			hsDescriptor_Delete(fStrikeDesc);
			fStrikeDesc = nil;
		}
		fSimpleDescDirty = true;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetColor(const hsGColor* color)
{
	if (color && fColor != *color) {
		fColor = *color;
		return true;
	}
	return false;
}

int hsGAttribute::GetColorIndex() const
{
	if (fFlags & kUseIndexForColor)
		return fPad;
	return -1;
}

void hsGAttribute::SetColorIndex(int index)
{
	if (index >= 0) {
		fFlags |= kUseIndexForColor;
		fPad = index;
	} else
		fFlags &= ~kUseIndexForColor;
}

hsBool hsGAttribute::SetARGB(hsGColorValue alpha, hsGColorValue red, hsGColorValue green, hsGColorValue blue)
{
	hsGColor	color = { alpha, red, green, blue };

	return this->SetColor(&color);
}

hsBool hsGAttribute::SetFrameSize(hsScalar frameSize)
{
	if (frameSize >= 0 && fFrameSize != frameSize) {
		fFrameSize = frameSize;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetCapType(CapType capType)
{
	if ((unsigned)capType <= kSquareCap && fCapType != (UInt8)capType) {
		fCapType = capType;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetJoinType(JoinType joinType)
{
	if ((unsigned)joinType <= kBluntJoin && fJoinType != (UInt8)joinType) {
		fJoinType = joinType;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetMiterLimit(hsScalar miterLimit)
{
	if (miterLimit >= 0 && fMiterLimit != miterLimit) {
		fMiterLimit = miterLimit;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetMinWidth(hsScalar minWidth)
{
	if (minWidth >= 0 && fMinWidth != minWidth) {
		fMinWidth = minWidth;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetFontID(hsGFontID fontID)
{
	if (fFontID != fontID) {
		fFontID = fontID;
		fRealFontID = 0;
		if (fStrikeDesc) {
			hsDescriptor_Delete(fStrikeDesc);
			fStrikeDesc = nil;
		}
		fSimpleDescDirty = true;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetTextSize(hsScalar textSize)
{
	if (textSize > 0 && fTextSize != textSize) {
		fTextSize = textSize;
		if (fStrikeDesc) {
			hsDescriptor_Delete(fStrikeDesc);
			fStrikeDesc = nil;
		}
		fSimpleDescDirty = true;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetTextEncoding(TextEncoding encoding)
{
	if ((unsigned)encoding <= kUnicodeEncoding && fTextEncoding != (UInt8)encoding) {
		fTextEncoding = encoding;
		return true;
	}
	return false;
}

static inline hsBool IsValidTextFace(const hsGTextFace* face)
{
	return face->fBoldness > 0 && face->fXScale > 0 && face->fOutlineWidth >= 0 && face->fUnderlineThickness >= 0;
}

hsBool hsGAttribute::SetTextFace(const hsGTextFace* face)
{
	if (face && face->IsDefault())
		face = nil;

	if (face == nil) {
		if (fTextFace) {
			delete fTextFace;
			fTextFace = nil;
			if (fStrikeDesc) {
				hsDescriptor_Delete(fStrikeDesc);
				fStrikeDesc = nil;
			}
			return true;
		}
		return false;
	}

	if (IsValidTextFace(face) == false)
		return false;

	hsBool	changed = false;

	if (fTextFace == nil) {
		fTextFace = new hsGTextFace;
		changed = true;
	} else if (*fTextFace != *face)
		changed = true;

	if (changed == false)
		return false;
	*fTextFace = *face;
	if (fStrikeDesc) {
		hsDescriptor_Delete(fStrikeDesc);
		fStrikeDesc = nil;
	}
	return true;
}

static inline hsBool IsValidTextSpacing(const hsGTextSpacing* spacing)
{
	return (spacing->fFlags & ~hsGTextSpacing::kTrimJustText) == 0;
}

hsBool hsGAttribute::SetTextSpacing(const hsGTextSpacing* spacing)
{
	if (spacing && spacing->IsDefault())
		spacing = nil;

	if (spacing == nil) {
		if (fTextSpacing) {
			delete fTextSpacing;
			fTextSpacing = nil;
			return true;
		}
		return false;
	}

	if (IsValidTextSpacing(spacing) == false)
		return false;

	hsBool	changed = false;

	if (fTextSpacing == nil) {
		fTextSpacing = new hsGTextSpacing;
		changed = true;
	} else if (*fTextSpacing != *spacing)
		changed = true;

	if (changed) {
		*fTextSpacing = *spacing;
		return true;
	}
	return false;
}

hsBool hsGAttribute::SetShader(hsGShader* shader)
{
	hsRefCnt_SafeAssign(fShader, shader);
	hsRefCnt_SafeUnRef(fCachedColorBlitter);
	fCachedColorBlitter = nil;
	return true;
}

hsBool hsGAttribute::SetXferMode(hsGXferMode* xferMode)
{
	hsRefCnt_SafeAssign(fXferMode, xferMode);
	hsRefCnt_SafeUnRef(fCachedColorBlitter);
	fCachedColorBlitter = nil;
	return true;
}

hsBool hsGAttribute::SetMaskFilter(hsGMaskFilter* filter)
{
	hsRefCnt_SafeAssign(fMaskFilter, filter);
	if (fStrikeDesc) {
		hsDescriptor_Delete(fStrikeDesc);
		fStrikeDesc = nil;
	}
	return true;
}

hsBool hsGAttribute::SetPathEffect(hsGPathEffect* pathEffect)
{
	hsRefCnt_SafeAssign(fPathEffect, pathEffect);
	if (fStrikeDesc) {
		hsDescriptor_Delete(fStrikeDesc);
		fStrikeDesc = nil;
	}
	return true;
}

hsBool hsGAttribute::SetRasterizer(hsGRasterizer* rasterizer)
{
	hsRefCnt_SafeAssign(fRasterizer, rasterizer);
	if (fStrikeDesc) {
		hsDescriptor_Delete(fStrikeDesc);
		fStrikeDesc = nil;
	}
	return true;
}

hsBool hsGAttribute::SetImageFilter(hsGImageFilter* imageFilter)
{
	hsRefCnt_SafeAssign(fImageFilter, imageFilter);
	if (fStrikeDesc) {
		hsDescriptor_Delete(fStrikeDesc);
		fStrikeDesc = nil;
	}
	return true;
}

//////////////////////////////////////////////////////////////////////////////

//	Read an object: by name through the registry, or (with no registry) by
//	its create proc's address, followed by its size.
//
static void* ReanimateObj(hsRegistry* reg, hsInputStream* stream, char name[])
{
	if (reg) {
		stream->ReadString(name);
		return reg->ReanimateName(name, stream);
	}

	hsGStdSizeable::CreateProc	proc = (hsGStdSizeable::CreateProc)stream->ReadAddr();
	UInt32						size = stream->ReadSwap32();
	UInt32						start = stream->GetBytesRead();
	void*						obj = nil;
	hsBool						ok = true;

	try {
		obj = proc(stream, 0);
	}
	catch (...) {
		ok = false;
	}

	Int32	remaining = size - stream->GetBytesRead() + start;

	if (ok) {
		hsThrowIfFalse(remaining >= 0);
		stream->Skip(remaining);
	} else
		hsThrowIfFalse(remaining == 0);
	return obj;
}

enum {
	kHasFontID_Flag			= 0x0001,
	kHasTextFace_Flag		= 0x0002,
	kHasTextSpacing_Flag	= 0x0004,
	kHasShader_Flag			= 0x0008,
	kHasMaskFilter_Flag		= 0x0020,
	kHasPathEffect_Flag		= 0x0040,
	kHasRasterizer_Flag		= 0x0080,
	kNoRegistry_Flag		= 0x8000
};

hsGAttribute::hsGAttribute(hsRegistry* reg, hsInputStream* stream)
{
	fScalerProc = nil;
	fRealFontID = 0;
	fSimpleDescDirty = true;
	fSimpleDesc = nil;
	fStrikeDesc = nil;
	fCachedColorBlitter = nil;

	hsRegistry*	tmpReg = nil;

	fFlags = stream->ReadSwap32();
	fColor.Read(stream);
	fFrameSize = stream->ReadSwapScalar();
	fMiterLimit = stream->ReadSwapScalar();
	fMinWidth = stream->ReadSwapScalar();
	fTextSize = stream->ReadSwapScalar();
	fCapType = stream->ReadByte();
	fJoinType = stream->ReadByte();
	fTextEncoding = stream->ReadByte();

	UInt16	flags = stream->ReadSwap16();

	if (flags & kNoRegistry_Flag)
		reg = nil;
	else if (reg == nil)
		reg = tmpReg = new hsRegistry;

	fFontID = 0;
	fTextFace = nil;
	fTextSpacing = nil;
	fShader = nil;
	fXferMode = nil;
	fMaskFilter = nil;
	fPathEffect = nil;
	fRasterizer = nil;
	fImageFilter = nil;

	char	name[256];

	if (flags & kHasFontID_Flag) {
		stream->ReadString(name);
		fFontID = hsGFontList::Find(hsGFontList::kFullName, name);
	}
	if (flags & kHasTextFace_Flag) {
		fTextFace = new hsGTextFace;
		fTextFace->Read(stream);
	}
	if (flags & kHasTextSpacing_Flag) {
		fTextSpacing = new hsGTextSpacing;
		fTextSpacing->Read(stream);
	}
	if (flags & kHasShader_Flag)
		fShader = (hsGShader*)ReanimateObj(reg, stream, name);
	if (flags & kHasMaskFilter_Flag)
		fMaskFilter = (hsGMaskFilter*)ReanimateObj(reg, stream, name);
	if (flags & kHasPathEffect_Flag)
		fPathEffect = (hsGPathEffect*)ReanimateObj(reg, stream, name);
	if (flags & kHasRasterizer_Flag)
		fRasterizer = (hsGRasterizer*)ReanimateObj(reg, stream, name);

	if (tmpReg)
		delete tmpReg;
}

static void WriteObj(hsGStdSizeable* obj, hsOutputStream* stream, UInt32 flags)
{
	if (flags & hsGStdSizeable::kNonPersistent)
		stream->WriteAddr((void*)obj->GetCreateProc());
	else
		stream->WriteString(obj->GetName());
	obj->WriteStreamSize(stream, flags);
	obj->Write(stream, flags);
}

void hsGAttribute::Write(hsOutputStream* stream, UInt32 flags) const
{
	UInt16	streamFlags = 0;

	if (flags & hsGStdSizeable::kNonPersistent)
		streamFlags |= kNoRegistry_Flag;
	if (fFontID)
		streamFlags |= kHasFontID_Flag;
	if (fTextFace)
		streamFlags |= kHasTextFace_Flag;
	if (fTextSpacing)
		streamFlags |= kHasTextSpacing_Flag;
	if (fShader)
		streamFlags |= kHasShader_Flag;
	if (fMaskFilter)
		streamFlags |= kHasMaskFilter_Flag;
	if (fPathEffect)
		streamFlags |= kHasPathEffect_Flag;
	if (fRasterizer)
		streamFlags |= kHasRasterizer_Flag;

	stream->WriteSwap32(fFlags);
	fColor.Write(stream);
	stream->WriteSwapScalar(fFrameSize);
	stream->WriteSwapScalar(fMiterLimit);
	stream->WriteSwapScalar(fMinWidth);
	stream->WriteSwapScalar(fTextSize);
	stream->WriteByte(fCapType);
	stream->WriteByte(fJoinType);
	stream->WriteByte(fTextEncoding);
	stream->WriteSwap16(streamFlags);

	if (streamFlags & kHasFontID_Flag) {
		char	name[65];

		hsGFontList::GetName(fFontID, hsGFontList::kFullName, name);
		stream->WriteString(name);
	}
	if (streamFlags & kHasTextFace_Flag)
		fTextFace->Write(stream);
	if (streamFlags & kHasTextSpacing_Flag)
		fTextSpacing->Write(stream);
	if (streamFlags & kHasShader_Flag)
		WriteObj(fShader, stream, flags);
	if (streamFlags & kHasMaskFilter_Flag)
		WriteObj(fMaskFilter, stream, flags);
	if (streamFlags & kHasPathEffect_Flag)
		WriteObj(fPathEffect, stream, flags);
	if (streamFlags & kHasRasterizer_Flag)
		WriteObj(fRasterizer, stream, flags);
}

//////////////////////////////////////////////////////////////////////////////

hsGRasterBlitter* hsGAttribute::ChooseColorBlitter(const hsGBitmap* device, hsGMask::Type maskType,
												   const hsMatrix* matrix) const
{
	if (fShader)
		fShader->SetContext(device, this, matrix);
	if (fCachedColorBlitter) {
		if (fCachedColorBlitter->SetContext(device, this, maskType))
			goto DONE;
		hsRefCnt_SafeUnRef(fCachedColorBlitter);
	}
	fCachedColorBlitter = hsGRasterBlitter::ChooseMaskBlitter(device, this, maskType);
DONE:
	fCachedColorBlitter->Ref();
	return fCachedColorBlitter;
}

hsGRasterBlitter* hsGAttribute::ChooseBitmapBlitter(const hsGBitmap* device, hsBool doAntiAlias,
													const hsGBitmap* source, const hsMatrix* matrix) const
{
	return hsGRasterBlitter::ChooseBitmapBlitter(device, doAntiAlias, source, this, matrix);
}

UInt32 hsGAttribute::ComputeScanStrokerFlags(CapType capType, JoinType joinType)
{
	UInt32	flags = 0;

	if (capType == kRoundCap)
		flags = HSScan::kRoundCap;
	else if (capType == kSquareCap)
		flags = HSScan::kSquareCap;
	if (joinType == kRoundJoin)
		flags |= HSScan::kRoundJoin;
	else if (joinType == kBluntJoin)
		flags |= HSScan::kBluntJoin;
	return flags;
}

UInt32 hsGAttribute::GetScanStrokerFlags() const
{
	return ComputeScanStrokerFlags(this->GetCapType(), this->GetJoinType());
}

void hsGAttribute::SetScanStrokerFlags(UInt32 strokerFlags)
{
	if (strokerFlags & HSScan::kRoundCap)
		this->SetCapType(kRoundCap);
	else if (strokerFlags & HSScan::kSquareCap)
		this->SetCapType(kSquareCap);
	else
		this->SetCapType(kButtCap);

	if (strokerFlags & HSScan::kRoundJoin)
		this->SetJoinType(kRoundJoin);
	else if (strokerFlags & HSScan::kBluntJoin)
		this->SetJoinType(kBluntJoin);
	else
		this->SetJoinType(kMiterJoin);
}

//////////////////////////////////////////////////////////////////////////////

hsScalar hsGAttribute::MeasureText(UInt32 length, const void* text, hsVector* ascent, hsVector* descent) const
{
	hsTempObject<hsGTextContext>	context(this->GetTextContext(nil));
	hsFixedPoint					asc, desc;

	context->GetLineHeight(&asc, &desc, nil);
	if (ascent)
		*ascent = asc;
	if (descent)
		*descent = desc;

	hsScalar	width = 0;

	if (length) {
		UInt32			count = context->SetText(length, text);
		hsFixedPoint*	pos = context->GetPositions(nil, fTextSpacing);

		width = pos[count].fX - pos[0].fX;
	}
	return width;
}

UInt32 hsGAttribute::GetTextWidths(UInt32 length, const void* text, hsScalar widths[]) const
{
	if (length) {
		hsTempObject<hsGTextContext>	context(this->GetTextContext(nil));
		hsTempArray<hsFixed>			storage(length << 1);
		hsFixed*						w = storage;
		int								count = context->GetWidths(length, text, fTextSpacing, w, sizeof(hsFixed));

		if (widths)
			for (int i = 0; i < count; i++)
				widths[i] = w[i];
		return count;
	}
	return length;
}

hsBool hsGAttribute::GetTextUnderline(UInt32 length, const void* text, hsRect* bounds) const
{
	if (fTextFace == nil || fTextFace->fUnderlineThickness <= 0)
		return false;
	if (bounds) {
		bounds->fLeft = 0;
		bounds->fTop = hsScalarMul(fTextFace->fUnderlineOffset, fTextSize);
		bounds->fRight = this->MeasureText(length, text, nil, nil);
		bounds->fBottom = bounds->fTop + hsScalarMul(fTextFace->fUnderlineThickness, fTextSize);
	}
	return true;
}

void hsGAttribute::GetTextPath(UInt32 length, const void* text, hsPath* path, hsScalar maxAdv) const
{
	hsTempObject<hsGTextContext>	context(this->GetTextContext(nil));
	UInt32							count = context->SetText(length, text);

	if (count == 0 || path == nil)
		return;

	hsGGlyph*			glyphs;
	const hsFixedPoint*	pos = context->GetPositions(&glyphs, fTextSpacing);
	hsScalar			align = 0;

	if (fTextSpacing) {
		align = fTextSpacing->fAlignment;
		if (align < 0)
			align = 0;
	}

	hsScalar	dx = -hsScalarMul(pos[count].fX, align);
	hsScalar	dy = -hsScalarMul(pos[count].fY, align);
	hsPath		tmp;

	for (UInt32 i = 0; i < count; i++) {
		hsScalar	x = pos[i].fX;
		hsScalar	y = pos[i].fY;

		if (maxAdv >= 0 && x > maxAdv)
			break;

		const hsPath*	glyphPath = context->GetGlyphPath(glyphs[i]);

		if (glyphPath) {
			tmp.Translate(dx + x, dy + y, glyphPath);
			path->AddPath(&tmp);
		}
	}
}

int hsGAttribute::TextLengthToGlyphCount(UInt32 length, const void* text) const
{
	int	count = 0;

	switch (fTextEncoding) {
	case kAsciiEncoding:
		count = length;
		break;
	case kUTF8Encoding:
		count = hsUnicode::UTF8ToUnicode(length, (const char*)text, nil);
		break;
	case kUnicodeEncoding:
		count = length >> 1;
		break;
	}
	return count;
}

UInt32 hsGAttribute::GlyphCountToTextLength(int count, UInt32 length, const void* text) const
{
	switch (fTextEncoding) {
	case kAsciiEncoding:
		if (length > count)
			length = count;
		break;
	case kUTF8Encoding:
		length = hsUnicode::CountToUTF8Length(count, length, (const char*)text);
		break;
	case kUnicodeEncoding:
		if (length > count << 1)
			length = count << 1;
		break;
	}
	return length;
}

//////////////////////////////////////////////////////////////////////////////

static UInt32 hsGAttribute_GetDescSize()
{
	static UInt32	gDescSize_hsGStyle = 0;

	if (gDescSize_hsGStyle == 0) {
		UInt32	sizes[3];

		sizes[0] = sizeof(void*);
		sizes[1] = sizeof(hsGScalerRecord);

		gDescSize_hsGStyle = hsDescriptor_ComputeSize(2, sizes);
	}
	return gDescSize_hsGStyle;
}

static void WriteStdSizeable(hsGStdSizeable* obj, int size, void* data)
{
	hsFixedRAMIOStream	stream(size, data);

	obj->Write(&stream, hsGStdSizeable::kNonPersistent);
}

hsDescriptor hsGAttribute::MakeStrikeDesc(const hsMatrix* matrix, hsFixedPoint* advance) const
{
	UInt32	size = hsGAttribute_GetDescSize();

	if (fPathEffect)
		size += hsDescriptor_AdditionalSize(sizeof(void*) + fPathEffect->GetStreamSize(hsGStdSizeable::kNonPersistent));
	if (fRasterizer)
		size += hsDescriptor_AdditionalSize(sizeof(void*) + fRasterizer->GetStreamSize(hsGStdSizeable::kNonPersistent));
	if (fMaskFilter)
		size += hsDescriptor_AdditionalSize(sizeof(void*) + fMaskFilter->GetStreamSize(hsGStdSizeable::kNonPersistent));

	hsDescriptor	desc = hsDescriptor_New(size);

	hsDescriptor_Reset(desc);
	advance->Set(0, 0);

	if (fRealFontID == 0) {
		fRealFontID = hsGFontList::GetRealFontID(fFontID);
		fScalerProc = hsGFontScaler::FindContextProc(fRealFontID);
	}
	*(void**)hsDescriptor_Add(desc, kScalerProc_FontScalerDesc, sizeof(void*)) = (void*)fScalerProc;

	hsGScalerRecord*	rec = (hsGScalerRecord*)hsDescriptor_Add(desc, kRecord_FontScalerDesc, sizeof(hsGScalerRecord));

	rec->fFontID = fRealFontID;
	rec->fTextSize = fTextSize;
	rec->fAttrFlags = fFlags;
	rec->fTextEncoding = fTextEncoding;
	rec->fBoldness = hsScalar1;
	rec->fOutlineStrokeFlags = 0;
	rec->fOutlineMiterLimit = 0;
	rec->fOutlineThickness = 0;
	if (fFlags & kSubPixelText)
		rec->fAttrFlags |= kLinearMetricsText | kLinearContourText;

	if (fTextFace == nil) {
		if (matrix) {
			rec->fMatrix = *matrix;
			rec->fMatrix.fMap[0][2] = 0;
			rec->fMatrix.fMap[1][2] = 0;
		} else
			rec->fMatrix.Reset();
	} else {
		rec->fMatrix.SetScale(fTextFace->fXScale, hsScalar1, 0, 0);
		if (fTextFace->fSkew)
			rec->fMatrix.Skew(fTextFace->fSkew, 0, 0, 0);
		if (matrix) {
			rec->fMatrix.SetConcat(matrix, &rec->fMatrix);
			rec->fMatrix.fMap[0][2] = 0;
			rec->fMatrix.fMap[1][2] = 0;
		}
		rec->fBoldness = fTextFace->fBoldness;
		if (fTextFace->fXOffset) {
			hsFixedPoint	offset = { fTextFace->fXOffset, 0 };

			rec->fMatrix.MapVectors(1, &offset, &offset);
			*advance = offset;
		}
		if (fTextFace->fOutlineWidth) {
			rec->fOutlineStrokeFlags = this->GetScanStrokerFlags();
			rec->fOutlineMiterLimit = fMiterLimit;
			rec->fOutlineThickness = fTextFace->fOutlineWidth;
		}
	}

	hsBool	antiAlias = false;

	if (fPathEffect) {
		UInt32	effectSize = fPathEffect->GetStreamSize(hsGStdSizeable::kNonPersistent);
		void**	data = (void**)hsDescriptor_Add(desc, kPathEffect_FontScalerDesc, sizeof(void*) + effectSize);

		*data = (void*)fPathEffect->GetCreateProc();
		WriteStdSizeable(fPathEffect, effectSize, data + 1);
	}
	if (fRasterizer) {
		UInt32	effectSize = fRasterizer->GetStreamSize(hsGStdSizeable::kNonPersistent);
		void**	data = (void**)hsDescriptor_Add(desc, kRasterizer_FontScalerDesc, sizeof(void*) + effectSize);

		antiAlias = true;
		*data = (void*)fRasterizer->GetCreateProc();
		WriteStdSizeable(fRasterizer, effectSize, data + 1);
	}
	if (fMaskFilter) {
		UInt32	effectSize = fMaskFilter->GetStreamSize(hsGStdSizeable::kNonPersistent);
		void**	data = (void**)hsDescriptor_Add(desc, kMaskFilter_FontScalerDesc, sizeof(void*) + effectSize);

		antiAlias = true;
		*data = (void*)fMaskFilter->GetCreateProc();
		WriteStdSizeable(fMaskFilter, effectSize, data + 1);
	}
	if (antiAlias)
		rec->fAttrFlags |= kAntiAlias;

	hsDescriptor_UpdateCheckSum(desc);
	return desc;
}

hsGTextContext* hsGAttribute::GetTextContext(const hsMatrix* matrix) const
{
	hsMatrix	identity;

	if (matrix == nil) {
		identity.Reset();
		matrix = &identity;
	}
	if (fStrikeDesc == nil || fStrikeMatrix != *matrix) {
		if (fStrikeDesc)
			hsDescriptor_Delete(fStrikeDesc);
		fStrikeDesc = this->MakeStrikeDesc(matrix, &fAdvanceOffset);
		fStrikeMatrix = *matrix;
	}

	hsGUnderline	underline;
	hsGUnderline*	u = nil;

	if (fTextFace && fTextFace->fUnderlineThickness) {
		underline.fOffset = hsScalarMul(fTextSize, fTextFace->fUnderlineOffset);
		u = &underline;
		underline.fThickness = hsScalarMul(fTextSize, fTextFace->fUnderlineThickness);
	}
	return new hsGTextContext(*this, fStrikeDesc, fAdvanceOffset, u);
}

void hsGAttribute::BuildSimpleStrike() const
{
	if (fSimpleDesc == nil)
		fSimpleDesc = hsDescriptor_New(hsGAttribute_GetDescSize());
	if (fRealFontID == 0) {
		fRealFontID = hsGFontList::GetRealFontID(fFontID);
		fScalerProc = hsGFontScaler::FindContextProc(fRealFontID);
	}
	hsDescriptor_Reset(fSimpleDesc);
	*(void**)hsDescriptor_Add(fSimpleDesc, kScalerProc_FontScalerDesc, sizeof(void*)) = (void*)fScalerProc;

	hsGScalerRecord*	rec = (hsGScalerRecord*)hsDescriptor_Add(fSimpleDesc, kRecord_FontScalerDesc, sizeof(hsGScalerRecord));

	rec->fFontID = fRealFontID;
	rec->fTextSize = fTextSize;
	rec->fMatrix.Reset();
	rec->fAttrFlags = fFlags;
	rec->fTextEncoding = kAsciiEncoding;
	rec->fBoldness = hsScalar1;
	rec->fOutlineStrokeFlags = 0;
	rec->fOutlineMiterLimit = 0;
	rec->fOutlineThickness = 0;
	hsDescriptor_UpdateCheckSum(fSimpleDesc);
}

//////////////////////////////////////////////////////////////////////////////

TmpFrameAttr::TmpFrameAttr(hsGAttribute* attr)
{
	fAttr = attr;
	fOldFlags = attr->GetFlags();
	attr->SetFlags(attr->GetFlags() | hsGAttribute::kFrame);
}

TmpFrameAttr::~TmpFrameAttr()
{
	fAttr->SetFlags(fOldFlags);
}

TmpFillAttr::TmpFillAttr(hsGAttribute* attr)
{
	fAttr = attr;
	fOldFlags = attr->GetFlags();
	attr->SetFlags(attr->GetFlags() & ~hsGAttribute::kFrame);
}

TmpFillAttr::~TmpFillAttr()
{
	fAttr->SetFlags(fOldFlags);
}

//////////////////////////////////////////////////////////////////////////////

void hsGTextFace::Reset()
{
	fBoldness = hsScalar1;
	fSkew = 0;
	fXScale = hsScalar1;
	fXOffset = 0;
	fOutlineWidth = 0;
	fUnderlineThickness = 0;
	fUnderlineOffset = 0;
}

void hsGTextFace::Read(hsInputStream* stream)
{
	fBoldness = stream->ReadSwapScalar();
	fSkew = stream->ReadSwapScalar();
	fXScale = stream->ReadSwapScalar();
	fXOffset = stream->ReadSwapScalar();
	fOutlineWidth = stream->ReadSwapScalar();
	fUnderlineThickness = stream->ReadSwapScalar();
	fUnderlineOffset = stream->ReadSwapScalar();
}

void hsGTextFace::Write(hsOutputStream* stream) const
{
	stream->WriteSwapScalar(fBoldness);
	stream->WriteSwapScalar(fSkew);
	stream->WriteSwapScalar(fXScale);
	stream->WriteSwapScalar(fXOffset);
	stream->WriteSwapScalar(fOutlineWidth);
	stream->WriteSwapScalar(fUnderlineThickness);
	stream->WriteSwapScalar(fUnderlineOffset);
}

hsBool hsGTextFace::IsDefault() const
{
	return fBoldness == hsScalar1 && fSkew == 0 && fXScale == hsScalar1 && fXOffset == 0 &&
		   fOutlineWidth == 0 && fUnderlineThickness == 0 && fUnderlineOffset == 0;
}

int operator==(const hsGTextFace& a, const hsGTextFace& b)
{
	return a.fBoldness == b.fBoldness && a.fSkew == b.fSkew && a.fXScale == b.fXScale &&
		   a.fXOffset == b.fXOffset && a.fOutlineWidth == b.fOutlineWidth &&
		   a.fUnderlineThickness == b.fUnderlineThickness && a.fUnderlineOffset == b.fUnderlineOffset;
}

void hsGTextSpacing::Read(hsInputStream* stream)
{
	fFlags = stream->ReadByte();
	fAlignment = stream->ReadSwapScalar();
	fSpaceExtra = stream->ReadSwapScalar();
	fCharExtra = stream->ReadSwapScalar();
}

void hsGTextSpacing::Write(hsOutputStream* stream) const
{
	stream->WriteByte(fFlags);
	stream->WriteSwapScalar(fAlignment);
	stream->WriteSwapScalar(fSpaceExtra);
	stream->WriteSwapScalar(fCharExtra);
}

//////////////////////////////////////////////////////////////////////////////

hsGStdSizeable::CreateProc hsGImageFilter::GetCreateProc()
{
	hsThrowError(hsError::kInternal);
	return nil;
}

hsBool hsGImageFilter::FilterBounds(const hsIntRect* src, hsIntRect* dst)
{
	hsThrowIfNilParam(src);
	hsThrowIfNilParam(dst);
	*dst = *src;
	return !src->IsEmpty();
}
