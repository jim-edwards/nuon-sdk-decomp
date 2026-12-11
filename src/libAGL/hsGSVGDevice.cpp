// hsGSVGDevice: a device that writes what it draws as SVG through an
// hsXMLWriter: a <g> element carries each change of style and each
// concatenated matrix, and lines, rectangles, paths and text become their
// SVG elements.

#include "hsGSVGDevice.h"
#include "hsXMLWriter.h"
#include "hsPrintf.h"
#include "hsTemplates.h"
#include "hsExceptions.h"
#include "hsGShader.h"

//	One per Save(): how many <g> elements the matrices concatenated since
//	have opened
class hsSVGXformStack {
public:
	hsSVGXformStack*	fNext;
	int					fCount;
};

hsGSVGDevice::hsGSVGDevice() : fXML(nil), fXformStack(nil), fShaderCount(0)
{
}

hsGSVGDevice::~hsGSVGDevice()
{
	this->EndPage();
}

static void AddTransformAttribute(hsXMLWriter* xml, const hsMatrix* matrix)
{
	char			buffer[256];
	hsStringPrintf	pf(buffer, 256);

	pf.puts("matrix(");
	pf.put_scalar(matrix->fMap[0][0]).put_char(',');
	pf.put_scalar(matrix->fMap[1][0]).put_char(',');
	pf.put_scalar(matrix->fMap[0][1]).put_char(',');
	pf.put_scalar(matrix->fMap[1][1]).put_char(',');
	pf.put_scalar(matrix->fMap[0][2]).put_char(',');
	pf.put_scalar(matrix->fMap[1][2]).put_char(')');
	xml->AddAttribute("transform", buffer);
}

static void PrintfAttr(hsPrintf* pf, const hsGAttribute* attr, hsBool doText, const char shaderName[])
{
	pf->puts("fill:");
	if (doText == false && (attr->GetFlags() & hsGAttribute::kFrame))
		pf->puts("none;stroke:");
	if (attr->GetShader()) {
		pf->puts("url(#").puts(shaderName).put_char(')');
	} else
		pf->put_color_svg(attr->GetColor());

	if (doText) {
		char	name[64];

		hsGFontList::GetName(attr->GetFontID(), hsGFontList::kPostScriptName, name);
		pf->puts(";font-family:").puts(name);
		pf->puts(";font-size:").put_scalar(attr->GetTextSize());
	} else if (attr->GetFlags() & hsGAttribute::kFrame) {
		pf->puts(";stroke-width:").put_scalar(attr->GetFrameSize());
		pf->puts(";stroke-miterlimit:").put_scalar(attr->GetMiterLimit());
	}
}

static void PrintfScalars(hsPrintf* pf, int count, const hsScalar values[])
{
	pf->put_scalar(values[0]);
	for (int i = 1; i < count; i++) {
		if (values[i] >= 0)
			pf->put_char(',');
		pf->put_scalar(values[i]);
	}
}

static void PrintfPath(hsPrintf* pf, const hsPath* path)
{
	hsPathIterator	iter(path, false);
	hsPoint			pts[4];
	hsPath::Verb	verb;

	while ((verb = iter.Next(pts)) != hsPath::kDone_PathVerb) {
		switch (verb) {
		case hsPath::kMoveTo_PathVerb:
			pf->put_char('M');
			PrintfScalars(pf, 2, &pts[0].fX);
			break;
		case hsPath::kLineTo_PathVerb:
			pf->put_char('L');
			PrintfScalars(pf, 2, &pts[1].fX);
			break;
		case hsPath::kQuadTo_PathVerb:
			pf->put_char('Q');
			PrintfScalars(pf, 4, &pts[1].fX);
			break;
		case hsPath::kCurveTo_PathVerb:
			pf->put_char('C');
			PrintfScalars(pf, 6, &pts[1].fX);
			break;
		case hsPath::kClose_PathVerb:
			pf->put_char('Z');
			break;
		default:
			hsThrowError(hsError::kInternal);
		}
	}
}

void hsGSVGDevice::CloseOpenStyleGroup()
{
	for (int i = 0; i < fOpenStyleGroup; i++)
		fXML->EndElement("g");
	fOpenStyleGroup = 0;
}

void hsGSVGDevice::UpdateAttr(const hsGAttribute* attr, hsBool doText, hsBool forceFrame)
{
	hsBool	changed = fOpenStyleGroup == 0;

	changed |= fAttr.SetColor(attr->GetColor());
	changed |= fAttr.SetShader(attr->GetShader());
	if (doText) {
		changed |= fAttr.SetFontID(attr->GetFontID());
		changed |= fAttr.SetTextSize(attr->GetTextSize());
	} else {
		UInt32	flags = attr->GetFlags();

		if (forceFrame)
			flags |= hsGAttribute::kFrame;
		changed |= fAttr.SetFlags(flags & hsGAttribute::kFrame);
		changed |= fAttr.SetFrameSize(attr->GetFrameSize());
		changed |= fAttr.SetMiterLimit(attr->GetMiterLimit());
		changed |= fAttr.SetCapType(attr->GetCapType());
		changed |= fAttr.SetJoinType(attr->GetJoinType());
	}

	if (changed) {
		char			shaderName[32];
		char			style[128];
		hsStringPrintf	pf;

		this->CloseOpenStyleGroup();
		fXML->StartElement("g");
		fOpenStyleGroup = 1;

		if (fAttr.GetShader()) {
			fXML->StartElement("defs");
			pf.Reset(shaderName, 32);
			pf.puts("shader").put_dec(fShaderCount);
			fAttr.GetShader()->WriteSVG(fXML, shaderName);
			fShaderCount += 1;
			fXML->EndElement("defs");
			fXML->StartElement("g");
			fOpenStyleGroup += 1;
		}
		pf.Reset(style, 128);
		PrintfAttr(&pf, &fAttr, doText, shaderName);
		fXML->AddAttribute("style", style);
	}
}

void hsGSVGDevice::StartPage(hsPrintf* pf)
{
	hsThrowIfNilParam(pf);

	this->EndPage();
	fXML = new hsXMLWriter(pf, true);
	fXML->WriteProcessingInstruction("xml version=\"1.0\" encoding=\"iso-8859-1\"");
	fXML->WriteDocumentType("svg PUBLIC", "-//W3C//DTD SVG 12August 1999//EN",
							"http://www.w3.org/Graphics/SVG/SVG-19990812.dtd");
	fXML->StartElement("svg");
	fOpenStyleGroup = 0;
}

void hsGSVGDevice::EndPage()
{
	if (fXML) {
		this->CloseOpenStyleGroup();
		fXML->EndElement("svg");
		delete fXML;
		fXML = nil;
	}
}

void hsGSVGDevice::Save()
{
	this->hsGDevice::Save();

	hsSVGXformStack*	rec = new hsSVGXformStack;

	rec->fNext = fXformStack;
	rec->fCount = 0;
	fXformStack = rec;
}

void hsGSVGDevice::SaveLayer(const hsRect* bounds, UInt32 flags, const hsGAttribute* attr)
{
	this->hsGDevice::SaveLayer(bounds, flags, attr);

	hsSVGXformStack*	rec = new hsSVGXformStack;

	rec->fNext = fXformStack;
	rec->fCount = 0;
	fXformStack = rec;
}

void hsGSVGDevice::Restore()
{
	this->hsGDevice::Restore();

	hsThrowIfNilParam(fXformStack);
	if (fXformStack->fCount > 0) {
		this->CloseOpenStyleGroup();
		for (int i = 0; i < fXformStack->fCount; i++)
			fXML->EndElement("g");
	}

	hsSVGXformStack*	next = fXformStack->fNext;

	delete fXformStack;
	fXformStack = next;
}

void hsGSVGDevice::Concat(const hsMatrix* matrix)
{
	if (matrix->GetType() != kIdentityMatrixType) {
		this->hsGDevice::Concat(matrix);
		this->CloseOpenStyleGroup();
		fXML->StartElement("g");
		AddTransformAttribute(fXML, matrix);
		fXformStack->fCount += 1;
	}
}

void hsGSVGDevice::ClipPath(const hsPath* clip, hsBool applyCTM)
{
	this->hsGDevice::ClipPath(clip, applyCTM);
}

void hsGSVGDevice::DrawFull(const hsGAttribute* a)
{
}

void hsGSVGDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* a)
{
	if (fXML) {
		this->UpdateAttr(a, false, true);
		fXML->StartElement("line");
		fXML->AddScalarAttribute("x1", start->fX);
		fXML->AddScalarAttribute("y1", start->fY);
		fXML->AddScalarAttribute("x2", stop->fX);
		fXML->AddScalarAttribute("y2", stop->fY);
		fXML->EndElement("line");
	}
}

void hsGSVGDevice::DrawRect(const hsRect* r, const hsGAttribute* a)
{
	if (fXML) {
		this->UpdateAttr(a, false);
		fXML->StartElement("rect");
		fXML->AddScalarAttribute("x", r->fLeft);
		fXML->AddScalarAttribute("y", r->fTop);
		fXML->AddScalarAttribute("width", r->fRight - r->fLeft);
		fXML->AddScalarAttribute("height", r->fBottom - r->fTop);
		fXML->EndElement("rect");
	}
}

void hsGSVGDevice::DrawPath(const hsPath* p, const hsGAttribute* a)
{
	if (fXML) {
		this->UpdateAttr(a, false);

		hsRAMPrintf	pf(1024);

		PrintfPath(&pf, p);

		UInt32				length = pf.CopyToMem(nil);
		hsTempArray<char>	data(length + 1);

		pf.CopyToMem(data);
		data[length] = 0;
		fXML->StartElement("path");
		fXML->AddAttribute("d", data);
		fXML->EndElement("path");
	}
}

void hsGSVGDevice::DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* a)
{
}

void hsGSVGDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y,
								 const hsGAttribute* a)
{
	if (fXML) {
		this->UpdateAttr(a, true);

		hsTempArray<char>	temp;

		if (a->GetTextEncoding() == hsGAttribute::kUnicodeEncoding) {
			const UInt8*	src = (const UInt8*)text;
			const UInt8*	stop = src + length;

			length >>= 1;

			char*	dst = temp.Accomodate(length);

			while (src < stop) {
				*dst++ = src[1];
				src += 2;
			}
			text = temp;
		}

		const hsGTextSpacing*	spacing = a->GetTextSpacing();

		if (spacing && spacing->fAlignment > 0) {
			UInt32	flags = a->GetFlags();

			((hsGAttribute*)a)->SetFlags(flags | hsGAttribute::kLinearMetricsText);

			hsScalar	width = a->MeasureText(length, text, nil, nil);

			((hsGAttribute*)a)->SetFlags(flags);
			x -= hsFixMul(width, spacing->fAlignment);
		}

		fXML->StartElement("text");
		fXML->AddScalarAttribute("x", x);
		fXML->AddScalarAttribute("y", y);
		fXML->RawElement(length, text);
		fXML->EndElement("text");
	}
}

void hsGSVGDevice::DrawPosText(UInt32 length, const void* text, const hsPoint pos[], const hsVector tan[],
							   const hsGAttribute* a)
{
	if (fXML) {
		this->UpdateAttr(a, true);

		hsTempArray<char>	temp;

		if (a->GetTextEncoding() == hsGAttribute::kUnicodeEncoding) {
			const UInt8*	src = (const UInt8*)text;
			const UInt8*	stop = src + length;

			length >>= 1;

			char*	dst = temp.Accomodate(length);

			while (src < stop) {
				*dst++ = src[1];
				src += 2;
			}
			text = temp;
		}

		for (UInt32 i = 0; i < length; i++) {
			fXML->StartElement("text");
			if (tan) {
				hsMatrix	matrix;

				matrix.SetRotate(tan[i].fX, tan[i].fY, 0, 0);
				matrix.Translate(pos[i].fX, pos[i].fY);
				AddTransformAttribute(fXML, &matrix);
			} else {
				fXML->AddScalarAttribute("x", pos[i].fX);
				fXML->AddScalarAttribute("y", pos[i].fY);
			}
			fXML->RawElement(1, (const char*)text + i);
			fXML->EndElement("text");
		}
	}
}
