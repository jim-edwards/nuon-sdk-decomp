// hsGStreamPlayback: draws a stream written by an hsGStreamDevice into
// another device, keeping the attribute the stream's opcodes change and
// the fonts and object names it has given so far.

#include "hsGStreamPlayback.h"
#include "hsGStreamFormat.h"
#include "hsGAttribute.h"
#include "hsGFont.h"
#include "hsGShader.h"
#include "hsGXferMode.h"
#include "hsGPathEffect.h"
#include "hsGRasterizer.h"
#include "hsGMaskFilter.h"
#include "hsGColorTable.h"
#include "hsRegistry.h"
#include "hsStream.h"
#include "hsMemory.h"
#include "hsTemplates.h"
#include "hsExceptions.h"
#include "hsUnicode.h"
#include "hsGFontDict.h"

struct hsGStreamPlaybackData {
	hsGFontDict		fFontDict;
	hsStringStorage	fNames;
	hsRegistry*		fRegistry;

	// An object the stream gives by name (mode 1, remembering the name)
	// or by the index of a name it gave before (mode 2)
	void*	DoReanimate(hsInputStream* stream, int mode);
};

void* hsGStreamPlaybackData::DoReanimate(hsInputStream* stream, int mode)
{
	void*	object = nil;

	if (mode == 1) {
		char	name[256];
		UInt8	length = stream->ReadByte();

		stream->Read(length, name);
		name[length] = 0;
		fNames.Add(name);
		object = fRegistry->ReanimateName(name, stream);
	} else if (mode == 2) {
		Int32		index = stream->ReadSwap32();
		const char*	name = fNames.Get(index);

		object = fRegistry->ReanimateName(name, stream);
	}
	return object;
}

// A bitmap read from the stream, which owns its pixels
class hsGPlaybackBitmap : public hsGBitmap {
public:
			hsGPlaybackBitmap() : hsGBitmap(kNoConfig) {}
			~hsGPlaybackBitmap() { delete[] (char*)fImage; }
};

hsGStreamPlayback::hsGStreamPlayback(hsRegistry* registry)
{
	fData = new hsGStreamPlaybackData;
	fData->fRegistry = registry;
}

hsGStreamPlayback::~hsGStreamPlayback()
{
	delete fData;
}

void hsGStreamPlayback::Playback(hsInputStream* stream, hsGDevice* device)
{
	hsGAttribute	attr;
	int				saveCount = 0;

	if (stream->ReadByte() != kStart_hsGStreamOpCode)
		return;

	hsMatrix	matrix;

	device->GetTotalMatrix(&matrix);
	for (;;) {
		UInt8	op = stream->ReadByte();

		switch (op) {
		case kFlags_hsGStreamOpCode:
			attr.SetFlags(stream->ReadSwap32());
			break;
		case kColor_hsGStreamOpCode: {
			hsGColor	color;

			stream->ReadSwap16(4, (UInt16*)&color);
			attr.SetColor(&color);
			break;
		}
		case kFrameSize_hsGStreamOpCode:
			attr.SetFrameSize(stream->ReadSwap32());
			break;
		case kMiterLimit_hsGStreamOpCode:
			attr.SetMiterLimit(stream->ReadSwap32());
			break;
		case kMinWidth_hsGStreamOpCode:
			attr.SetMinWidth(stream->ReadSwap32());
			break;
		case kCapType_Butt_hsGStreamOpCode:
			attr.SetCapType(hsGAttribute::kButtCap);
			break;
		case kCapType_Round_hsGStreamOpCode:
			attr.SetCapType(hsGAttribute::kRoundCap);
			break;
		case kCapType_Square_hsGStreamOpCode:
			attr.SetCapType(hsGAttribute::kSquareCap);
			break;
		case kJoinType_Miter_hsGStreamOpCode:
			attr.SetJoinType(hsGAttribute::kMiterJoin);
			break;
		case kJoinType_Round_hsGStreamOpCode:
			attr.SetJoinType(hsGAttribute::kRoundJoin);
			break;
		case kJoinType_Blunt_hsGStreamOpCode:
			attr.SetJoinType(hsGAttribute::kBluntJoin);
			break;
		case kFontID_hsGStreamOpCode:
			attr.SetFontID(stream->ReadSwap32());
			break;
		case kFontIndex_hsGStreamOpCode:
			attr.SetFontID(fData->fFontDict.IndexToFont(stream->ReadSwap32()));
			break;
		case kFontName_hsGStreamOpCode: {
			char	name[64 + 1];
			UInt8	length = stream->ReadByte();

			stream->Read(length, name);
			name[length] = 0;

			UInt32	fontID = hsGFontList::Find(hsGFontList::kFullName, name);

			fData->fFontDict.RegisterFont(fontID);
			attr.SetFontID(fontID);
			break;
		}
		case kTextSize_hsGStreamOpCode:
			attr.SetTextSize(stream->ReadSwap32());
			break;
		case kTextEncoding_hsGStreamOpCode:
			attr.SetTextEncoding((hsGAttribute::TextEncoding)stream->ReadByte());
			break;
		case kTextFace_hsGStreamOpCode: {
			hsGTextFace	face;

			face.Read(stream);
			attr.SetTextFace(&face);
			break;
		}
		case kNoTextFace_hsGStreamOpCode:
			attr.SetTextFace(nil);
			break;
		case kTextSpacing_hsGStreamOpCode: {
			hsGTextSpacing	spacing;

			spacing.Read(stream);
			attr.SetTextSpacing(&spacing);
			break;
		}
		case kNoTextSpacing_hsGStreamOpCode:
			attr.SetTextSpacing(nil);
			break;
		case kNoShader_hsGStreamOpCode:
		case kNameShader_hsGStreamOpCode:
		case kIndexShader_hsGStreamOpCode: {
			hsGShader*	shader = (hsGShader*)fData->DoReanimate(stream, op - kNoShader_hsGStreamOpCode);

			attr.SetShader(shader);
			hsRefCnt_SafeUnRef(shader);
			break;
		}
		case kNoXferMode_hsGStreamOpCode:
		case kNameXferMode_hsGStreamOpCode:
		case kIndexXferMode_hsGStreamOpCode: {
			hsGXferMode*	mode = (hsGXferMode*)fData->DoReanimate(stream, op - kNoXferMode_hsGStreamOpCode);

			attr.SetXferMode(mode);
			hsRefCnt_SafeUnRef(mode);
			break;
		}
		case kNoPathEffect_hsGStreamOpCode:
		case kNamePathEffect_hsGStreamOpCode:
		case kIndexPathEffect_hsGStreamOpCode: {
			hsGPathEffect*	effect = (hsGPathEffect*)fData->DoReanimate(stream, op - kNoPathEffect_hsGStreamOpCode);

			attr.SetPathEffect(effect);
			hsRefCnt_SafeUnRef(effect);
			break;
		}
		case kNoRasterizer_hsGStreamOpCode:
		case kNameRasterizer_hsGStreamOpCode:
		case kIndexRasterizer_hsGStreamOpCode: {
			hsGRasterizer*	rasterizer = (hsGRasterizer*)fData->DoReanimate(stream, op - kNoRasterizer_hsGStreamOpCode);

			attr.SetRasterizer(rasterizer);
			hsRefCnt_SafeUnRef(rasterizer);
			break;
		}
		case kNoMaskFilter_hsGStreamOpCode:
		case kNameMaskFilter_hsGStreamOpCode:
		case kIndexMaskFilter_hsGStreamOpCode: {
			hsGMaskFilter*	filter = (hsGMaskFilter*)fData->DoReanimate(stream, op - kNoMaskFilter_hsGStreamOpCode);

			attr.SetMaskFilter(filter);
			hsRefCnt_SafeUnRef(filter);
			break;
		}
		case kSave_hsGStreamOpCode:
			device->Save();
			saveCount++;
			break;
		case kSaveLayer_hsGStreamOpcode: {
			hsRect	bounds;
			hsRect*	boundsPtr;

			if (stream->ReadByte()) {
				stream->ReadSwapScalar(4, (hsFixed*)&bounds);
				boundsPtr = &bounds;
			} else
				boundsPtr = nil;

			UInt32	flags = stream->ReadSwap32();

			if (stream->ReadByte()) {
				hsGAttribute	layerAttr(fData->fRegistry, stream);

				device->SaveLayer(boundsPtr, flags, &layerAttr);
			} else
				device->SaveLayer(boundsPtr, flags, nil);
			break;
		}
		case kRestore_hsGStreamOpCode:
			device->Restore();
			saveCount--;
			break;
		case kSetMatrix_hsGStreamOpCode: {
			hsMatrix	m;

			m.Read(stream);
			device->Concat(&m);
			break;
		}
		case kClipPath_hsGStreamOpCode: {
			hsPath	path;

			path.Read(stream);
			path.Transform(&matrix);
			device->ClipPath(&path, false);
		}	break;
		case kDrawFull_hsGStreamOpCode:
			device->DrawFull(&attr);
			break;
		case kDrawLine_hsGStreamOpCode: {
			hsPoint	pts[2];

			stream->ReadSwapScalar(4, (hsFixed*)pts);
			device->DrawLine(&pts[0], &pts[1], &attr);
			break;
		}
		case kDrawRect_hsGStreamOpCode: {
			hsRect	r;

			stream->ReadSwapScalar(4, (hsFixed*)&r);
			device->DrawRect(&r, &attr);
			break;
		}
		case kDrawPath_hsGStreamOpCode: {
			hsPath	path;

			path.Read(stream);
			device->DrawPath(&path, &attr);
		}	break;
		case kDrawBitmap_hsGStreamOpCode: {
			hsGColorTable		ctable;
			hsGPlaybackBitmap	bitmap;

			bitmap.Read(stream);
			if (bitmap.GetConfig() == hsGBitmap::kIndex8Config) {
				bitmap.SetColorTable(&ctable);
				ctable.SetDefaultColorTable();
			}

			hsScalar	x = stream->ReadSwapScalar();
			hsScalar	y = stream->ReadSwapScalar();

			device->DrawBitmap(&bitmap, x, y, &attr);
			break;
		}
		case kDrawText_hsGStreamOpCode: {
			UInt32				length = stream->ReadSwap32();
			hsTempArray<char>	text(length);

			if (attr.GetTextEncoding() == hsGAttribute::kUnicodeEncoding)
				stream->ReadSwap16(length >> 1, (UInt16*)(char*)text);
			else
				stream->Read(length, text);

			hsScalar	x = stream->ReadSwapScalar();
			hsScalar	y = stream->ReadSwapScalar();

			device->DrawParamText(length, text, x, y, &attr);
			break;
		}
		case kDrawPosText_hsGStreamOpCode: {
			UInt32				length = stream->ReadSwap32();
			int					count = length;
			hsTempArray<char>	text(length);

			if (attr.GetTextEncoding() == hsGAttribute::kUnicodeEncoding) {
				stream->ReadSwap16(length >> 1, (UInt16*)(char*)text);
				count = length >> 1;
			} else {
				stream->Read(length, text);
				if (attr.GetTextEncoding() == hsGAttribute::kUTF8Encoding)
					count = hsUnicode::UTF8ToUnicode(length, text, nil);
			}

			int						scalars = count * 2;
			hsTempArray<hsPoint>	points(scalars);
			hsPoint*				pos = points;
			hsPoint*				tan = nil;

			stream->ReadSwapScalar(scalars, (hsFixed*)pos);
			if (stream->ReadByte()) {
				tan = pos + count;
				stream->ReadSwapScalar(scalars, (hsFixed*)tan);
			}
			device->DrawPosText(length, text, pos, tan, &attr);
			break;
		}
		default:
			hsThrowString("unknown opcode");
			break;
		case kStop_hsGStreamOpCode:
			goto stop;
		}
	}
stop:
	// Undo the saves the stream didn't restore
	while (--saveCount >= 0)
		device->Restore();
}
