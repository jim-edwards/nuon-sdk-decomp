// hsString: the string functions the C libraries don't all have.

#include "hsString.h"

char* hsStrdup(const char str[])
{
	if (str == nil)
		return nil;
	char* s = new char[hsStrlen(str) + 1];
	hsStrcpy(s, str);
	return s;
}

char* hsP2CString(const UInt8 pstring[], char cstring[])
{
	char*		cstr = cstring;
	const UInt8*	stop = &pstring[1] + pstring[0];

	pstring += 1;
	while (pstring < stop)
		*cstr++ = *pstring++;
	*cstr = 0;
	return cstring;
}

UInt8* hsC2PString(const char cstring[], UInt8 pstring[])
{
	int i;

	for (i = 1; *cstring; i++)
		pstring[i] = *cstring++;
	pstring[0] = i - 1;
	return pstring;
}

static inline char hsToLower(char c)
{
	if (c >= 'A' && c <= 'Z')
		c += 'a' - 'A';
	return c;
}

int hsStrcasecmp(const char s1[], const char s2[])
{
	char c1, c2;

	do {
		c1 = hsToLower(*s1++);
		c2 = hsToLower(*s2++);
		if (c1 < c2)
			return -1;
		if (c1 > c2)
			return 1;
	} while (c1);
	return 0;
}

int hsStrncasecmp(const char s1[], const char s2[], int n)
{
	for (int i = 0; i < n; i++) {
		char c1 = hsToLower(*s1++);
		char c2 = hsToLower(*s2++);

		if (c1 < c2)
			return -1;
		if (c1 > c2)
			return 1;
		if (c1 == 0)
			return 0;
	}
	return 0;
}
