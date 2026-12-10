// hsXMLWriter: XML elements and attributes written through an hsPrintf,
// with the markup characters escaped and the rest of the unprintable
// characters written as '@'.

#include "hsXMLWriter.h"
#include "hsTemplates.h"
#include "hsMemory.h"
#include "hsExceptions.h"

static void PUTS(hsPrintf* pf, const char str[])
{
	char	c;

	while ((c = *str++) != 0)
		switch (c) {
		case '&':
			pf->puts("&amp;");
			break;
		case '<':
			pf->puts("&lt;");
			break;
		case '>':
			pf->puts("&gt;");
			break;
		case '\'':
			pf->puts("&apos;");
			break;
		case '"':
			pf->puts("&quot;");
			break;
		default:
			if (c < ' ' || c > '~')
				c = '@';
			pf->put_char(c);
			break;
		}
}

hsXMLWriter::hsXMLWriter(hsPrintf* pf, hsBool doFormat) : fPF(pf), fNestingLevel(0), fDoFormat(doFormat)
{
	hsThrowIfNilParam(pf);
}

hsXMLWriter::~hsXMLWriter()
{
}

void hsXMLWriter::Tab()
{
	if (fDoFormat) {
		fPF->put_newline();
		for (int i = 0; i < fNestingLevel; i++)
			fPF->put_space();
	}
}

void hsXMLWriter::StartElement(const char tag[])
{
	if (fNestingLevel > 0 && !fHasChildren)
		fPF->put_char('>');
	this->Tab();
	fPF->put_char('<');
	PUTS(fPF, tag);
	fNestingLevel += 1;
	fHasChildren = false;
}

void hsXMLWriter::EndElement(const char tag[])
{
	hsThrowIfFalse(fNestingLevel > 0);
	fNestingLevel -= 1;
	if (fHasChildren) {
		this->Tab();
		fPF->puts("</");
		PUTS(fPF, tag);
		fPF->put_char('>');
	} else {
		fPF->puts("/>");
		fHasChildren = true;
	}
}

void hsXMLWriter::RawElement(UInt32 length, const void* data)
{
	if (fNestingLevel > 0)
		fPF->put_char('>');

	hsTempArray<char>	str(length + 1);

	HSMemory::Copy(str, data, length);
	str[length] = 0;
	PUTS(fPF, str);
	fHasChildren = true;
}

void hsXMLWriter::AddAttribute(const char name[], const char value[])
{
	hsThrowIfFalse(fNestingLevel > 0);
	fPF->put_space();
	PUTS(fPF, name);
	fPF->puts("=\"");
	PUTS(fPF, value);
	fPF->put_char('"');
}

void hsXMLWriter::AddScalarAttribute(const char name[], hsScalar value)
{
	hsThrowIfFalse(fNestingLevel > 0);
	fPF->put_space();
	PUTS(fPF, name);
	fPF->puts("=\"").put_scalar(value).put_char('"');
}

void hsXMLWriter::AddAttribute32(const char name[], long value)
{
	hsThrowIfFalse(fNestingLevel > 0);
	fPF->put_space();
	PUTS(fPF, name);
	fPF->puts("=\"").put_dec(value).put_char('"');
}

void hsXMLWriter::AddAttributeU32(const char name[], unsigned long value)
{
	hsThrowIfFalse(fNestingLevel > 0);
	fPF->put_space();
	PUTS(fPF, name);
	fPF->puts("=\"").put_hex(value).put_char('"');
}

void hsXMLWriter::AddAttribute(const char name[], int count, const hsScalar values[])
{
	hsThrowIfFalse(fNestingLevel > 0);
	fPF->put_space();
	PUTS(fPF, name);
	fPF->puts("=\"");
	for (int i = 0; i < count; i++) {
		if (i > 0)
			fPF->put_char(' ');
		fPF->put_scalar(values[i]);
	}
	fPF->put_char('"');
}

void hsXMLWriter::WriteProcessingInstruction(const char value[])
{
	fPF->puts("<?");
	fPF->puts(value);
	fPF->puts("?>").put_newline();
}

void hsXMLWriter::WriteDocumentType(const char docElemTag[], const char name[], const char url[])
{
	fPF->puts("<!DOCTYPE ");
	PUTS(fPF, docElemTag);
	fPF->puts(" \"");
	PUTS(fPF, name);
	fPF->puts("\" \"");
	PUTS(fPF, url);
	fPF->puts("\">");
}
