// hsUnicode: converting between 16-bit Unicode and UTF-8.

#include "hsUnicode.h"

// UTF-8's bytes after the first of a character are 10xxxxxx.
static inline hsBool IsUTF8Start(char c)
{
	return ((UInt8)c & 0xC0) != 0x80;
}

int hsUnicode::UnicodeToUTF8(hsUniChar unichar, char utf8[])
{
	char* p = utf8;

	if (unichar <= 0x7F)
		*p++ = unichar;
	else if (unichar <= 0x7FF) {
		*p++ = 0xC0 | ((unichar >> 6) & 0x1F);
		*p++ = 0x80 | (unichar & 0x3F);
	} else {
		*p++ = 0xE0 | (unichar >> 12);
		*p++ = 0x80 | ((unichar >> 6) & 0x3F);
		*p++ = 0x80 | (unichar & 0x3F);
	}
	return p - utf8;
}

int hsUnicode::UnicodeToUTF8(int count, hsUniChar unichar[], char utf8[])
{
	int length = 0;

	for (int i = 0; i < count; i++)
		length += UnicodeToUTF8(unichar[i], utf8 + length);
	return length;
}

hsUniChar hsUnicode::UTF8ToUnicode(const char** utf8)
{
	const char* p = *utf8;
	hsUniChar c = *p++;

	if (c & 0x80) {
		if ((c & 0x60) == 0x40)		// 110xxxxx: one more byte
			c = ((c & 0x1F) << 6) | (*p++ & 0x3F);
		else {
			c = ((c & 0x0F) << 12) | ((p[0] & 0x3F) << 6) | (p[1] & 0x3F);
			p += 2;
		}
	}
	*utf8 = p;
	return c;
}

int hsUnicode::UTF8ToUnicode(int length, const char utf8[], hsUniChar unichar[])
{
	const char* p = utf8;
	const char* stop = p + length;
	int count = 0;

	if (unichar == nil) {
		while (p < stop) {
			if (IsUTF8Start(*p))
				count++;
			p++;
		}
	} else {
		while (p < stop)
			unichar[count++] = UTF8ToUnicode(&p);
	}
	return count;
}

int hsUnicode::CountToUTF8Length(int count, int length, const char utf8[])
{
	const char* p = utf8;
	const char* stop = utf8 + length;

	// (each first byte moves p on by two)
	for (int i = 0; i < count; i++) {
		if (IsUTF8Start(*p)) {
			if (p == stop)
				return i;
			p++;
		}
		if (p == stop)
			return i;
		p++;
	}
	return p - utf8;
}
