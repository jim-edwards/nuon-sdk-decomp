// hsGPostScriptDevice: a device that turns drawing into PostScript through
// RawPostScript. It keeps the attribute last sent and sends only what
// changes (or everything forced after a Restore()), and remembers which
// fonts it has asked to download.

#include "hsGPostScriptDevice.h"
#include "hsPrintf.h"

enum {
	kForceColor		= 0x01,
	kForceStroke	= 0x02,
	kForceText		= 0x04,
	kForceAll		= kForceColor | kForceStroke | kForceText
};

hsGPostScriptDevice::hsGPostScriptDevice()
{
	fForceUpdateFlags = kForceAll;
}

hsGPostScriptDevice::~hsGPostScriptDevice()
{
}

void hsGPostScriptDevice::UpdateAttr(const hsGAttribute* attr, hsBool doText)
{
	if (fAttr.SetColor(attr->GetColor()) || (fForceUpdateFlags & kForceColor)) {
		fRP.Dump_Color(fAttr.GetColor());
		fForceUpdateFlags &= ~kForceColor;
	}

	if (doText) {
		hsBool	changed = (fForceUpdateFlags & kForceText) != 0;

		changed |= fAttr.SetFontID(attr->GetFontID());
		changed |= fAttr.SetTextSize(attr->GetTextSize());
		changed |= fAttr.SetTextFace(attr->GetTextFace());
		if (changed) {
			hsBool	doDownload = fDownloadedFonts.Find(fAttr.GetFontID()) == hsTArray<hsGFontID>::kMissingIndex;

			this->PS_SetFont(attr->GetFontID(), attr->GetTextSize(), attr->GetTextFace(), doDownload);
			if (doDownload)
				fDownloadedFonts.Append(fAttr.GetFontID());
		}
		fForceUpdateFlags &= ~kForceText;
	} else {
		hsBool	force = (fForceUpdateFlags & kForceStroke) != 0;

		if (fAttr.SetFrameSize(attr->GetFrameSize()) || force)
			fRP.Dump_StrokeWidth(fAttr.GetFrameSize());
		if (fAttr.SetMiterLimit(attr->GetMiterLimit()) || force)
			fRP.Dump_MiterLimit(fAttr.GetMiterLimit());
		if (fAttr.SetCapType(attr->GetCapType()) || force)
			fRP.Dump_CapType(fAttr.GetCapType());
		if (fAttr.SetJoinType(attr->GetJoinType()) || force)
			fRP.Dump_JoinType(fAttr.GetJoinType());
		fForceUpdateFlags &= ~kForceStroke;
	}
}

void hsGPostScriptDevice::SetPaperSize(int width, int height)
{
	fRP.SetPaperSize(width, height);
}

void hsGPostScriptDevice::SetPageBounds(const hsIntRect* page)
{
	fRP.SetPageBounds(page);
}

void hsGPostScriptDevice::StartPage(hsPrintf* pf, hsBool doFlip)
{
	fRP.StartPage(pf, doFlip);
}

void hsGPostScriptDevice::EndPage(hsBool doShowPage)
{
	fRP.EndPage(doShowPage);
}

void hsGPostScriptDevice::ResetDownloadedFonts()
{
	fDownloadedFonts.Reset();
}

hsPrintf* hsGPostScriptDevice::GetPrintf() const
{
	return fRP.GetPrintf();
}

void hsGPostScriptDevice::SetPrintf(hsPrintf* pf)
{
	fRP.SetPrintf(pf);
}

void hsGPostScriptDevice::PS_SetFont(hsGFontID fontID, hsScalar textSize, const hsGTextFace* face, hsBool doDownload)
{
	fRP.Dump_Font(fontID, textSize, face);
}

void hsGPostScriptDevice::Save()
{
	fRP.Dump_Raw(" gsave\n");
}

void hsGPostScriptDevice::Restore()
{
	fRP.Dump_Raw(" grestore\n");
	fForceUpdateFlags = kForceAll;
}

void hsGPostScriptDevice::Concat(const hsMatrix* matrix)
{
	fRP.Dump_Matrix(matrix);
	fRP.GetPrintf()->put_newline();
}

void hsGPostScriptDevice::ClipPath(const hsPath* clip, hsBool applyCTM)
{
	fRP.Dump_Clip(clip);
}

void hsGPostScriptDevice::DrawFull(const hsGAttribute* a)
{
	hsRect	r = { 0x80000000, 0x80000000, 0x7FFF0000, 0x7FFF0000 };

	this->UpdateAttr(a, false);
	fRP.Draw_Rect(&r, false);
}

void hsGPostScriptDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* a)
{
	this->UpdateAttr(a, false);
	fRP.Draw_Line(start, stop);
}

void hsGPostScriptDevice::DrawRect(const hsRect* r, const hsGAttribute* a)
{
	this->UpdateAttr(a, false);
	fRP.Draw_Rect(r, (a->GetFlags() & hsGAttribute::kFrame) != 0);
}

void hsGPostScriptDevice::DrawPath(const hsPath* p, const hsGAttribute* a)
{
	this->UpdateAttr(a, false);
	fRP.Draw_Path(p, (a->GetFlags() & hsGAttribute::kFrame) != 0);
}

void hsGPostScriptDevice::DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* a)
{
	this->UpdateAttr(a, false);
	fRP.Draw_Bitmap(b, x, y);
}

void hsGPostScriptDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y,
										const hsGAttribute* a)
{
	this->UpdateAttr(a, true);
	fRP.Draw_Text(length, text, x, y, a);
}

void hsGPostScriptDevice::DrawPosText(UInt32 length, const void* text,
									  const hsPoint pos[], const hsVector tan[],
									  const hsGAttribute* a)
{
	this->UpdateAttr(a, true);
	fRP.Draw_PosText(length, text, pos, tan, a);
}
