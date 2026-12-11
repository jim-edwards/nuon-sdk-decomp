// hsGStreamDevice: records drawing into a stream for hsGStreamPlayback.
// Each draw first writes the attribute state that changed since the last
// one (kept in fAttr), then its own opcode and parameters. Streamable
// objects (path effect, rasterizer, mask filter, shader) are compared by
// their flattened bytes, and written by name, or by the index of a name
// written before.

#include "hsGStreamDevice.h"
#include "hsGStreamFormat.h"
#include "hsGStdSizeable.h"
#include "hsGPathEffect.h"
#include "hsGRasterizer.h"
#include "hsGMaskFilter.h"
#include "hsGShader.h"
#include "hsGXferMode.h"
#include "hsGBitmap.h"
#include "hsGFontDict.h"
#include "hsPath.h"
#include "hsStream.h"
#include "hsMemory.h"
#include "hsExceptions.h"
#include "hsUnicode.h"
#include <string.h>

// The flattened bytes of the last object written for one attribute slot
class hsGStdSizeableMem {
	UInt32	fSize;
	void*	fMem;
public:
			hsGStdSizeableMem();
			~hsGStdSizeableMem();

	// Remembers the object's bytes; returns true if they changed
	hsBool	Update(hsGStdSizeable* object);
};

hsGStdSizeableMem::hsGStdSizeableMem() : fMem(nil)
{
}

hsGStdSizeableMem::~hsGStdSizeableMem()
{
	if (fMem)
		delete[] (char*)fMem;
}

hsBool hsGStdSizeableMem::Update(hsGStdSizeable* object)
{
	hsBool	changed = false;

	if (object == nil) {
		if (fMem) {
			delete[] (char*)fMem;
			fMem = nil;
			changed = true;
		}
	} else {
		UInt32	size;
		void*	mem = object->WriteToMem(nil, &size, true);

		if (fMem == nil) {
			fSize = size;
			fMem = mem;
			changed = true;
		} else if (fSize != size || HSMemory::Equal(fMem, mem, size) == false) {
			delete[] (char*)fMem;
			fMem = mem;
			changed = true;
			fSize = size;
		}
	}
	return changed;
}

// Writes the name (opCode + 1) the first time, then its index (opCode + 2)
static void WriteNameIndex(hsStringStorage* names, hsOutputStream* stream, const char* name, UInt8 opCode)
{
	Int32	index;

	if (names->Find(name, &index)) {
		stream->WriteByte(opCode + 2);
		stream->WriteSwap32(index);
	} else {
		stream->WriteByte(opCode + 1);

		UInt32	length = strlen(name);

		hsThrowIfFalse(length > 0 && length < 256);
		stream->WriteByte(length);
		stream->Write(length, name);
		names->Add(name);
	}
}

// Writes nil as opCode, or the object's name and its flattened bytes
static void DoWrite(hsStringStorage* names, hsOutputStream* stream, hsGStdSizeable* object, UInt8 opCode)
{
	if (object == nil)
		stream->WriteByte(opCode);
	else {
		WriteNameIndex(names, stream, object->GetName(), opCode);
		object->WriteStreamSize(stream);
		object->Write(stream);
	}
}

hsGStreamDevice::hsGStreamDevice(hsBool useFontDict) : fStream(nil), fFontDict(nil)
{
	fStdMem = new hsGStdSizeableMem[4];
	if (useFontDict)
		fFontDict = new hsGFontDict;
}

hsGStreamDevice::~hsGStreamDevice()
{
	delete fFontDict;
	delete[] fStdMem;
}

void hsGStreamDevice::StartRecording(hsOutputStream* stream)
{
	fStream = stream;
	if (stream)
		stream->WriteByte(kStart_hsGStreamOpCode);
}

void hsGStreamDevice::StopRecording()
{
	if (fStream)
		fStream->WriteByte(kStop_hsGStreamOpCode);
}

static const UInt8 gCapType2OpCode[] = {
	kCapType_Butt_hsGStreamOpCode,
	kCapType_Round_hsGStreamOpCode,
	kCapType_Square_hsGStreamOpCode
};

static const UInt8 gJoinType2OpCode[] = {
	kJoinType_Miter_hsGStreamOpCode,
	kJoinType_Round_hsGStreamOpCode,
	kJoinType_Blunt_hsGStreamOpCode
};

void hsGStreamDevice::FlushFrameState(const hsGAttribute* attr)
{
	if (fAttr.SetFrameSize(attr->GetFrameSize())) {
		fStream->WriteByte(kFrameSize_hsGStreamOpCode);
		fStream->WriteSwapScalar(attr->GetFrameSize());
	}
	if (fAttr.SetMiterLimit(attr->GetMiterLimit())) {
		fStream->WriteByte(kMiterLimit_hsGStreamOpCode);
		fStream->WriteSwapScalar(attr->GetMiterLimit());
	}
	if (fAttr.SetMinWidth(attr->GetMinWidth())) {
		fStream->WriteByte(kMinWidth_hsGStreamOpCode);
		fStream->WriteSwapScalar(attr->GetMinWidth());
	}
	if (fAttr.SetCapType(attr->GetCapType()))
		fStream->WriteByte(gCapType2OpCode[attr->GetCapType()]);
	if (fAttr.SetJoinType(attr->GetJoinType()))
		fStream->WriteByte(gJoinType2OpCode[attr->GetJoinType()]);
}

void hsGStreamDevice::FlushTextState(const hsGAttribute* attr)
{
	if (fAttr.SetFontID(attr->GetFontID())) {
		if (fFontDict) {
			Int32	index;
			char	name[64 + 1];

			if (fFontDict->FontToIndex(attr->GetFontID(), &index, name)) {
				fStream->WriteByte(kFontIndex_hsGStreamOpCode);
				fStream->WriteSwap32(index);
			} else {
				fStream->WriteByte(kFontName_hsGStreamOpCode);

				UInt32	length = strlen(name);

				fStream->WriteByte(length);
				fStream->Write(length, name);
			}
		} else {
			fStream->WriteByte(kFontID_hsGStreamOpCode);
			fStream->WriteSwap32(attr->GetFontID());
		}
	}
	if (fAttr.SetTextSize(attr->GetTextSize())) {
		fStream->WriteByte(kTextSize_hsGStreamOpCode);
		fStream->WriteSwapScalar(attr->GetTextSize());
	}
	if (fAttr.SetTextEncoding(attr->GetTextEncoding())) {
		fStream->WriteByte(kTextEncoding_hsGStreamOpCode);
		fStream->WriteByte(attr->GetTextEncoding());
	}
	if (fAttr.SetTextFace(attr->GetTextFace())) {
		if (attr->GetTextFace()) {
			fStream->WriteByte(kTextFace_hsGStreamOpCode);
			attr->GetTextFace()->Write(fStream);
		} else
			fStream->WriteByte(kNoTextFace_hsGStreamOpCode);
	}
	if (fAttr.SetTextSpacing(attr->GetTextSpacing())) {
		if (attr->GetTextSpacing()) {
			fStream->WriteByte(kTextSpacing_hsGStreamOpCode);
			attr->GetTextSpacing()->Write(fStream);
		} else
			fStream->WriteByte(kNoTextSpacing_hsGStreamOpCode);
	}
}

void hsGStreamDevice::Flush(Byte opCode, const hsGAttribute* attr)
{
	if (fAttr.SetFlags(attr->GetFlags())) {
		fStream->WriteByte(kFlags_hsGStreamOpCode);
		fStream->WriteSwap32(attr->GetFlags());
	}
	if (fAttr.SetColor(attr->GetColor())) {
		fStream->WriteByte(kColor_hsGStreamOpCode);
		fStream->WriteSwap16(4, (const UInt16*)attr->GetColor());
	}
	if (opCode != kDrawBitmap_hsGStreamOpCode) {
		if (opCode != kDrawFull_hsGStreamOpCode) {
			if (fStdMem[0].Update(attr->GetPathEffect()))
				DoWrite(&fNames, fStream, attr->GetPathEffect(), kNoPathEffect_hsGStreamOpCode);
			if (fStdMem[1].Update(attr->GetRasterizer()))
				DoWrite(&fNames, fStream, attr->GetRasterizer(), kNoRasterizer_hsGStreamOpCode);
			if (fStdMem[2].Update(attr->GetMaskFilter()))
				DoWrite(&fNames, fStream, attr->GetMaskFilter(), kNoMaskFilter_hsGStreamOpCode);
		}
		if (fStdMem[3].Update(attr->GetShader()))
			DoWrite(&fNames, fStream, attr->GetShader(), kNoShader_hsGStreamOpCode);
	}

	switch (opCode) {
	case kDrawLine_hsGStreamOpCode:
	case kDrawRect_hsGStreamOpCode:
	case kDrawPath_hsGStreamOpCode:
		this->FlushFrameState(attr);
		break;
	case kDrawText_hsGStreamOpCode:
	case kDrawPosText_hsGStreamOpCode:
		this->FlushTextState(attr);
		break;
	default:
		hsThrowString("bad opCode passed to Flush");
	case kDrawFull_hsGStreamOpCode:
	case kDrawBitmap_hsGStreamOpCode:
		break;
	}
	fStream->WriteByte(opCode);
}

// A layer's attribute: only what the layer is composited with
static void WriteLayerAttr(hsOutputStream* stream, const hsGAttribute* attr)
{
	hsGAttribute	layerAttr;

	layerAttr.SetColor(attr->GetColor());
	layerAttr.SetMaskFilter(attr->GetMaskFilter());
	layerAttr.SetShader(attr->GetShader());
	layerAttr.SetXferMode(attr->GetXferMode());
	layerAttr.Write(stream);
}

void hsGStreamDevice::Save()
{
	if (fStream)
		fStream->WriteByte(kSave_hsGStreamOpCode);
	this->hsGDevice::Save();
}

void hsGStreamDevice::SaveLayer(const hsRect* bounds, UInt32 flags, const hsGAttribute* attr)
{
	if (fStream) {
		fStream->WriteByte(kSaveLayer_hsGStreamOpcode);
		if (bounds) {
			fStream->WriteByte(true);
			fStream->WriteSwapScalar(4, (const hsFixed*)bounds);
		} else
			fStream->WriteByte(false);
		fStream->WriteSwap32(flags);
		if (attr) {
			fStream->WriteByte(true);
			WriteLayerAttr(fStream, attr);
		} else
			fStream->WriteByte(false);
	}
	this->hsGDevice::Save();
}

void hsGStreamDevice::Restore()
{
	if (fStream)
		fStream->WriteByte(kRestore_hsGStreamOpCode);
	this->hsGDevice::Restore();
}

void hsGStreamDevice::Concat(const hsMatrix* matrix)
{
	if (matrix) {
		if (fStream) {
			fStream->WriteByte(kSetMatrix_hsGStreamOpCode);
			matrix->Write(fStream);
		}
		this->hsGDevice::Concat(matrix);
	}
}

void hsGStreamDevice::ClipPath(const hsPath* path, hsBool applyCTM)
{
	this->hsGDevice::ClipPath(path, applyCTM);
	if (path && fStream) {
		hsPath		devPath;
		hsMatrix	matrix;

		// The stream gets the clip in device space
		devPath.Transform(this->GetTotalMatrix(&matrix), path);
		fStream->WriteByte(kClipPath_hsGStreamOpCode);
		devPath.Write(fStream);
	}
}

void hsGStreamDevice::DrawFull(const hsGAttribute* attr)
{
	if (fStream)
		this->Flush(kDrawFull_hsGStreamOpCode, attr);
}

void hsGStreamDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* attr)
{
	if (fStream) {
		this->Flush(kDrawLine_hsGStreamOpCode, attr);
		fStream->WriteSwapScalar(2, (const hsFixed*)start);
		fStream->WriteSwapScalar(2, (const hsFixed*)stop);
	}
}

void hsGStreamDevice::DrawRect(const hsRect* rect, const hsGAttribute* attr)
{
	if (fStream) {
		this->Flush(kDrawRect_hsGStreamOpCode, attr);
		fStream->WriteSwapScalar(4, (const hsFixed*)rect);
	}
}

void hsGStreamDevice::DrawPath(const hsPath* path, const hsGAttribute* attr)
{
	if (fStream) {
		this->Flush(kDrawPath_hsGStreamOpCode, attr);
		path->Write(fStream);
	}
}

void hsGStreamDevice::DrawBitmap(const hsGBitmap* bitmap, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
	if (fStream) {
		this->Flush(kDrawBitmap_hsGStreamOpCode, attr);
		bitmap->Write(fStream);
		fStream->WriteSwapScalar(x);
		fStream->WriteSwapScalar(y);
	}
}

void hsGStreamDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
	if (fStream && length) {
		this->Flush(kDrawText_hsGStreamOpCode, attr);
		fStream->WriteSwap32(length);
		if (attr->GetTextEncoding() == hsGAttribute::kUnicodeEncoding)
			fStream->WriteSwap16(length >> 1, (const UInt16*)text);
		else
			fStream->Write(length, text);
		fStream->WriteSwapScalar(x);
		fStream->WriteSwapScalar(y);
	}
}

void hsGStreamDevice::DrawPosText(UInt32 length, const void* text, const hsPoint pos[], const hsVector tan[], const hsGAttribute* attr)
{
	if (fStream && length) {
		int	count = length;

		this->Flush(kDrawPosText_hsGStreamOpCode, attr);
		fStream->WriteSwap32(length);
		if (attr->GetTextEncoding() == hsGAttribute::kUnicodeEncoding) {
			count = length >> 1;
			fStream->WriteSwap16(count, (const UInt16*)text);
		} else {
			fStream->Write(length, text);
			if (attr->GetTextEncoding() == hsGAttribute::kUTF8Encoding)
				count = hsUnicode::UTF8ToUnicode(length, (const char*)text, nil);
		}

		int	scalars = count * 2;

		fStream->WriteSwapScalar(scalars, (const hsFixed*)pos);
		if (tan) {
			fStream->WriteByte(true);
			fStream->WriteSwapScalar(scalars, (const hsFixed*)tan);
		} else
			fStream->WriteByte(false);
	}
}
