// hsPrintf: formatted output (strings, numbers, hex, scalars and SVG
// colors) built on one virtual put(), and three destinations for it: a
// stream, a growing RAM buffer and a fixed string buffer.

#include "hsPrintf.h"
#include "hsExceptions.h"
#include <stdio.h>
#include <string.h>

hsPrintf& hsPrintf::puts(const char str[])
{
	this->put(::strlen(str), str);
	return *this;
}

hsPrintf& hsPrintf::put_space()
{
	char	c = ' ';

	this->put(1, &c);
	return *this;
}

hsPrintf& hsPrintf::put_newline()
{
	this->puts("\n");
	return *this;
}

hsPrintf& hsPrintf::put_char(char value)
{
	this->put(1, &value);
	return *this;
}

hsPrintf& hsPrintf::put_dec(Int32 value)
{
	char	buffer[64];

	::sprintf(buffer, "%ld", value);
	this->puts(buffer);
	return *this;
}

hsPrintf& hsPrintf::put_udec(UInt32 value)
{
	char	buffer[64];

	::sprintf(buffer, "%lu", value);
	this->puts(buffer);
	return *this;
}

hsPrintf& hsPrintf::put_hex(UInt32 value)
{
	char	buffer[64];

	::sprintf(buffer, "%lx", value);
	this->puts(buffer);
	return *this;
}

static inline char HexChar(unsigned nib)
{
	if (nib > 9)
		return nib - 10 + 'A';
	return nib + '0';
}

hsPrintf& hsPrintf::put_hexbyte(UInt8 value)
{
	char	buffer[2];

	buffer[0] = HexChar(value >> 4);
	buffer[1] = HexChar(value & 15);
	this->put(2, buffer);
	return *this;
}

hsPrintf& hsPrintf::put_hexnib(unsigned value)
{
	char	c = HexChar(value & 15);

	this->put(1, &c);
	return *this;
}

hsPrintf& hsPrintf::put_scalar(hsScalar value)
{
	char		buffer[64];
	hsBool		negative = false;

	if (value < 0) {
		value = -value;
		negative = true;
	}

	unsigned	whole = value >> 16;
	unsigned	frac = value & 0xFFFF;

	::sprintf(buffer, negative ? "-%d" : "%d", whole);

	char*	p = buffer + ::strlen(buffer);

	if (frac) {
		*p++ = '.';
		::sprintf(p, "%d", frac * 10000 >> 16);
		p += ::strlen(p);
		while (p[-1] == '0')
			--p;
	}
	*p = 0;
	this->puts(buffer);
	return *this;
}

//////////////////////////////////////////////////////////////////////////////

hsStreamPrintf::hsStreamPrintf(hsOutputStream* stream) : fStream(stream)
{
}

hsStreamPrintf::~hsStreamPrintf()
{
}

hsPrintf& hsStreamPrintf::put(Int32 n, const char s[])
{
	if (fStream)
		fStream->Write(n, s);
	return *this;
}

//////////////////////////////////////////////////////////////////////////////

hsRAMPrintf::hsRAMPrintf(UInt32 chunkSize) : fAppender(1, chunkSize)
{
	hsThrowIfFalse(chunkSize != 0);
}

hsRAMPrintf::~hsRAMPrintf()
{
}

void hsRAMPrintf::Reset()
{
	fAppender.Reset();
}

UInt32 hsRAMPrintf::CopyToMem(void* buffer)
{
	return fAppender.CopyInto(buffer);
}

hsPrintf& hsRAMPrintf::put(Int32 n, const char s[])
{
	fAppender.PushTail(n, s);
	return *this;
}

//////////////////////////////////////////////////////////////////////////////

static inline hsBool SameNibbles(unsigned value)
{
	return (value & 15) == (value >> 4);
}

hsPrintf& hsPrintf::put_color_svg(const hsGColor* color)
{
	this->put_char('#');

	unsigned	r = hsGColor::ColorValueToByte(color->fR);
	unsigned	g = hsGColor::ColorValueToByte(color->fG);
	unsigned	b = hsGColor::ColorValueToByte(color->fB);

	if (SameNibbles(r) && SameNibbles(g) && SameNibbles(b)) {
		this->put_hexnib(r).put_hexnib(g).put_hexnib(b);
	} else {
		this->put_hexbyte(r).put_hexbyte(g).put_hexbyte(b);
	}
	if (hsGColor::ColorValueToByte(color->fA) != 255) {
		this->puts(";opacity:");
		this->put_scalar(hsFixDiv(color->fA, hsFixed1));
	}
	return *this;
}

//////////////////////////////////////////////////////////////////////////////

hsStringPrintf::hsStringPrintf() : fStart(nil), fCurr(nil), fStop(nil)
{
}

hsStringPrintf::hsStringPrintf(char buffer[], int maxLen)
{
	fStart = buffer;
	fCurr = buffer;
	fStop = buffer + maxLen - 1;
}

void hsStringPrintf::Reset(char buffer[], int maxLen)
{
	fStart = buffer;
	fCurr = buffer;
	fStop = buffer + maxLen - 1;
}

void hsStringPrintf::Rewind()
{
	fCurr = fStart;
}

hsPrintf& hsStringPrintf::put(Int32 n, const char s[])
{
	hsThrowIfFalse(fCurr + n <= fStop);

	HSMemory::Copy(fCurr, s, n);
	fCurr += n;
	*fCurr = 0;
	return *this;
}
