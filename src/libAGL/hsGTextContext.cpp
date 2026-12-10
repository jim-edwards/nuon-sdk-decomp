// hsGTextContext: a run of text in one strike. It holds the text's
// character codes, their glyphs and the pen positions after each, with
// the extra advance, kerning, spacing and justification applied, and
// draws the underline after the glyphs.

#include "hsGText.h"
#include "hsGGlyphCache.h"
#include "hsGAttribute.h"
#include "hsGFont.h"
#include "hsGFontScaler.h"
#include "hsUnicode.h"
#include "RawDraw.h"
#include "hsTemplates.h"
#include "hsExceptions.h"

hsGTextContext::hsGTextContext(const hsGAttribute& attr, hsConstDescriptor desc,
							   const hsFixedPoint& advOffset, const hsGUnderline* underline)
{
	fGlyphCount = 0;
	fAdvanceOffset = advOffset;
	fFlags = attr.GetFlags();
	fTextSize = attr.GetTextSize();
	fStrike = hsGGlyphStrike::RefStrike(desc);
	fMaskType = fStrike->GetMaskType();
	fTextEncoding = fStrike->GetTextEncoding();
	fDoPostDraw = false;

	fUnderline.fThickness = 0;
	if (underline) {
		fUnderline.fOffset = underline->fOffset;
		if (underline->fThickness > 0) {
			fUnderline.fThickness = underline->fThickness;
			fDoPostDraw = true;
		}
	}
	fGlyphArray = nil;
}

hsGTextContext::~hsGTextContext()
{
	hsRefCnt_SafeUnRef(fStrike);
	delete[] fGlyphArray;
}

inline void hsGTextContext::AllocGlyphArrays()
{
	UInt32	glyphSize = fGlyphCount * sizeof(hsGGlyph);
	UInt32	posSize = (fGlyphCount + 1) * sizeof(hsFixedPoint);
	UInt32	codeSize = fGlyphCount * sizeof(UInt16);
	char*	p = new char[hsLongAlign(glyphSize + posSize + codeSize)];

	fGlyphArray = (hsGGlyph*)p;
	fPosArray = (hsFixedPoint*)(p + glyphSize);
	fCodeArray = (UInt16*)(p + glyphSize + posSize);
}

UInt32 hsGTextContext::SetText(UInt32 length, const void* text)
{
	if (fTextEncoding == hsGAttribute::kUTF8Encoding)
		fGlyphCount = hsUnicode::UTF8ToUnicode(length, (const char*)text, nil);
	else {
		if (fTextEncoding == hsGAttribute::kUnicodeEncoding)
			length >>= 1;
		fGlyphCount = length;
	}

	delete[] fGlyphArray;
	this->AllocGlyphArrays();

	UInt16*	codes = fCodeArray;

	if (fTextEncoding == hsGAttribute::kUTF8Encoding)
		hsUnicode::UTF8ToUnicode(length, (const char*)text, codes);
	else if (fTextEncoding == hsGAttribute::kUnicodeEncoding) {
		for (UInt32 i = 0; i < length; i++)
			codes[i] = ((const UInt16*)text)[i];
	} else {
		for (UInt32 i = 0; i < length; i++)
			codes[i] = ((const UInt8*)text)[i];
	}
	return fGlyphCount;
}

static inline hsBool IsSpace(UInt16 code)
{
	return code == 32;
}

// Moves the glyphs apart: justified to -fAlignment (trailing spaces
// trimmed if asked), or by fSpaceExtra after each space and fCharExtra
// after each other character, mapped through the text's matrix
static void ApplyExtraSpace(unsigned count, const UInt16 codes[], hsFixedPoint pos[],
							const hsGTextSpacing* spacing, hsScalar textSize, const hsFixedMatrix* matrix)
{
	int			n = count;
	unsigned	i;
	hsFixed		spaceX, spaceY, charX, charY;

	if (spacing->fAlignment < 0) {
		if (spacing->fFlags & hsGTextSpacing::kTrimJustText) {
			while (n && IsSpace(codes[n - 1]))
				n--;
			if (n == 0)
				return;
		}

		hsFixedPoint	width = { -spacing->fAlignment, 0 };
		int				spaces = 0;

		matrix->MapPoints(1, &width, &width);
		hsFixed	extraX = width.fX - pos[n - 1].fX;
		hsFixed	extraY = width.fY - pos[n - 1].fY;

		for (i = 0; i < n; i++)
			if (IsSpace(codes[i]))
				spaces++;
		if (spaces > 0) {
			spaceX = extraX / spaces;
			spaceY = extraY / spaces;
			charX = charY = 0;
		} else {
			charX = extraX / n;
			charY = extraY / n;
			spaceX = spaceY = 0;
		}
	} else {
		hsFixedPoint	extra[2] = { { spacing->fSpaceExtra, 0 }, { spacing->fCharExtra, 0 } };

		matrix->MapPoints(2, extra, extra);
		spaceX = extra[0].fX;
		spaceY = extra[0].fY;
		charX = extra[1].fX;
		charY = extra[1].fY;
	}

	hsFixed	dx = 0, dy = 0;

	for (i = 0; i < n; i++) {
		if (IsSpace(codes[i])) {
			dx += spaceX;
			dy += spaceY;
		} else {
			dx += charX;
			dy += charY;
		}
		pos[i].fX += dx;
		pos[i].fY += dy;
	}
	for (i = n; i < count; i++) {
		pos[i].fX += dx;
		pos[i].fY += dy;
	}
}

hsGGlyph* hsGTextContext::GetGlyphs()
{
	if (fGlyphCount == 0)
		return nil;
	fStrike->GetMetrics(fGlyphCount, fCodeArray, fGlyphArray);
	if (fAdvanceOffset.fX || fAdvanceOffset.fY) {
		hsGGlyph*	glyph = fGlyphArray;
		hsGGlyph*	stop = glyph + fGlyphCount;

		do {
			glyph->fAdvance.fX += fAdvanceOffset.fX;
			glyph->fAdvance.fY += fAdvanceOffset.fY;
			glyph->fTopLeft.fX += fAdvanceOffset.fX >> 1;
			glyph->fTopLeft.fY += fAdvanceOffset.fY >> 1;
		} while (++glyph < stop);
	}
	return fGlyphArray;
}

void hsGTextContext::GetGlyph(UInt16 code, hsGGlyph* glyph)
{
	fStrike->GetMetrics(1, &code, glyph);
	if (fAdvanceOffset.fX || fAdvanceOffset.fY) {
		glyph->fAdvance.fX += fAdvanceOffset.fX;
		glyph->fAdvance.fY += fAdvanceOffset.fY;
		glyph->fTopLeft.fX += fAdvanceOffset.fX >> 1;
		glyph->fTopLeft.fY += fAdvanceOffset.fY >> 1;
	}
}

hsFixedPoint* hsGTextContext::GetPositions(hsGGlyph** glyphPtr, const hsGTextSpacing* spacing)
{
	if (fGlyphCount == 0)
		return nil;

	hsGGlyph*		glyph = fGlyphArray;
	hsGGlyph*		stop = glyph + fGlyphCount;
	hsFixedPoint*	pos = fPosArray;
	hsFixed			x = 0, y = 0;

	pos->fX = x;
	pos->fY = y;
	pos++;
	fStrike->GetMetrics(fGlyphCount, fCodeArray, glyph);

	if (fAdvanceOffset.fX || fAdvanceOffset.fY) {
		do {
			glyph->fAdvance.fX += fAdvanceOffset.fX;
			glyph->fAdvance.fY += fAdvanceOffset.fY;
			glyph->fTopLeft.fX += fAdvanceOffset.fX >> 1;
			glyph->fTopLeft.fY += fAdvanceOffset.fY >> 1;
			x += glyph->fAdvance.fX;
			y += glyph->fAdvance.fY;
			pos->fX = x;
			pos->fY = y;
			pos++;
		} while (++glyph < stop);
	} else {
		do {
			x += glyph->fAdvance.fX;
			y += glyph->fAdvance.fY;
			pos->fX = x;
			pos->fY = y;
			pos++;
		} while (++glyph < stop);
	}

	if ((fFlags & hsGAttribute::kKernText) && fGlyphCount > 1 && fStrike->DoesKerning())
		fStrike->KernGlyphs(fGlyphCount, fCodeArray, fGlyphArray, fPosArray);
	if (spacing && (spacing->fAlignment < 0 || spacing->fSpaceExtra || spacing->fCharExtra))
		ApplyExtraSpace(fGlyphCount, fCodeArray, fPosArray + 1, spacing, fTextSize,
						&((const hsGScalerRecord*)hsDescriptor_Find(fStrike->GetDesc(),
														kRecord_FontScalerDesc, nil, nil))->fMatrix);
	if (glyphPtr)
		*glyphPtr = fGlyphArray;
	return fPosArray;
}

const void* hsGTextContext::GetGlyphImage(hsGGlyph* glyph)
{
	return fStrike->GetImage(fStrike->GetMetrics(glyph->fCharCode));
}

const hsPath* hsGTextContext::GetGlyphPath(const hsGGlyph& glyph)
{
	return fStrike->GetPath(&glyph);
}

void hsGTextContext::GetLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline)
{
	fStrike->GetLineHeight(ascent, descent, baseline);
}

void hsGTextContext::PurgeImageData()
{
	fStrike->PurgeImageData();
}

UInt32 hsGTextContext::GetWidths(UInt32 length, const void* text, const hsGTextSpacing* spacing,
								 hsFixed width[], unsigned offsetToNextWidth)
{
	hsFixed		advance = fAdvanceOffset.fX;
	hsFixed*	start = width;
	int			count, i;

	if (fTextEncoding == hsGAttribute::kUTF8Encoding) {
		const char*	utf8 = (const char*)text;

		count = hsUnicode::UTF8ToUnicode(length, (const char*)text, nil);
		for (i = 0; i < count; i++) {
			*width = fStrike->GetMetrics(hsUnicode::UTF8ToUnicode(&utf8))->fAdvance.fX + advance;
			width = (hsFixed*)((char*)width + offsetToNextWidth);
		}
	} else if (fTextEncoding == hsGAttribute::kUnicodeEncoding) {
		const UInt16*	codes = (const UInt16*)text;

		count = length >> 1;
		for (i = 0; i < count; i++) {
			*width = fStrike->GetMetrics(codes[i])->fAdvance.fX + advance;
			width = (hsFixed*)((char*)width + offsetToNextWidth);
		}
	} else {
		count = length;
		for (i = 0; i < count; i++) {
			*width = fStrike->GetMetrics(((const UInt8*)text)[i])->fAdvance.fX + advance;
			width = (hsFixed*)((char*)width + offsetToNextWidth);
		}
	}

	hsBool	kern = false;

	if ((fFlags & hsGAttribute::kKernText) && count > 1)
		kern = fStrike->DoesKerning();

	hsBool	doSpacing = spacing && (spacing->fAlignment < 0 || spacing->fSpaceExtra || spacing->fCharExtra);

	if (kern || doSpacing) {
		hsTempArray<hsFixedPoint>	posStorage(count + 1);
		hsFixedPoint*				pos = posStorage;
		hsTempArray<UInt16>			codes(count);

		if (fTextEncoding == hsGAttribute::kUTF8Encoding) {
			UInt16*	p = codes;

			hsUnicode::UTF8ToUnicode(length, (const char*)text, p);
			text = p;
		} else if (fTextEncoding != hsGAttribute::kUnicodeEncoding) {
			UInt16*	p = codes;

			for (i = 0; i < count; i++)
				p[i] = ((const UInt8*)text)[i];
			text = p;
		}

		pos[0].fX = 0;
		pos[0].fY = 0;
		width = start;
		for (i = 0; i < count; i++) {
			pos[i + 1].fX = pos[i].fX + *width;
			pos[i + 1].fY = 0;
			width = (hsFixed*)((char*)width + offsetToNextWidth);
		}
		if (kern)
			fStrike->KernGlyphs(count, (const UInt16*)text, nil, pos);
		if (doSpacing)
			ApplyExtraSpace(count, (const UInt16*)text, pos + 1, spacing, fTextSize,
							&((const hsGScalerRecord*)hsDescriptor_Find(fStrike->GetDesc(),
															kRecord_FontScalerDesc, nil, nil))->fMatrix);
		width = start;
		for (i = 0; i < count; i++) {
			*width = pos[i + 1].fX - pos[i].fX;
			width = (hsFixed*)((char*)width + offsetToNextWidth);
		}
	}
	return count;
}

// Restores an attribute's flags when it goes out of scope
class hsGAttributeFlagsSaver {
	hsGAttribute*	fAttr;
	UInt32			fFlags;
public:
	hsGAttributeFlagsSaver(hsGAttribute* attr) : fAttr(attr), fFlags(attr->GetFlags()) {}
	~hsGAttributeFlagsSaver() { fAttr->SetFlags(fFlags); }
};

// Draws the underline below the text drawn from the origin, (stopX,
// stopY) on in device space
void hsGTextContext::PostDraw(const AlphaMask::RawDraw& rd, hsFixed originX, hsFixed originY,
							  hsFixed stopX, hsFixed stopY)
{
	if (fUnderline.fThickness == 0)
		return;

	hsFixedPoint	pts[2];
	hsFixedMatrix	inverse;

	pts[0].fX = originX;
	pts[0].fY = originY;
	pts[1].fX = originX + stopX;
	pts[1].fY = originY + stopY;
	rd.fMatrix->Invert(&inverse);
	inverse.MapPoints(2, pts, pts);

	hsFixedRect	r = { pts[0].fX, pts[0].fY, pts[1].fX, pts[0].fY };

	r.fTop += fUnderline.fOffset;
	r.fBottom = r.fTop + fUnderline.fThickness;

	hsGAttributeFlagsSaver	saver((hsGAttribute*)rd.fAttr);

	((hsGAttribute*)rd.fAttr)->SetFlags(rd.fAttr->GetFlags() | kDropOutControl_hsGAttribute);
	rd.drawRect(r);
}
