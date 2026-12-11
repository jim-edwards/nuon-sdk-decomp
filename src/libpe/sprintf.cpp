// sprintf: the presentation engine's own, small sprintf: %c, %s, %d, %u,
// %o, %x and %X, with a fill of '0', left justification ('-'), a width
// and a maximum width ('*' for either takes it from the arguments).

#include <string.h>

static const char digitsLower[] = "0123456789abcdef";
static const char digitsUpper[] = "0123456789ABCDEF";

static int format(char *&targetBufferPtr, const char *fmt, int *argp);

// The arguments after fmt are on the stack after it.
extern "C" int sprintf(char *str, char *fmt, ...)
{
	char *bufferPtr = str;
	int count;

	count = format(bufferPtr, fmt, (int *) (&fmt + 1));
	*bufferPtr = 0;
	return count;
}

// The number at argPointer in base (negative: signed, in -base), written
// backward from bufferPointer: returns where it starts.
static char *formatConvert(int *argPointer, int base, char *bufferPointer, const char *digits)
{
	if (base < 0) {
		long val;
		long len;

		base = -base;
		val = *argPointer;
		len = 0;
		if (val < 0) {
			val = -val;
			len = 1;
		}
		do {
			*--bufferPointer = digits[val % base];
			val /= base;
		} while (val != 0);
		if (len)
			*--bufferPointer = '-';
	} else {
		unsigned long uval = *argPointer;

		do {
			*--bufferPointer = digits[uval % base];
			uval /= base;
		} while (uval != 0);
	}
	return bufferPointer;
}

// Formats fmt with the arguments at argp into targetBufferPtr, which it
// moves past what it writes: returns how many characters that is.
static int format(char *&targetBufferPtr, const char *fmt, int *argp)
{
	char tempBuffer[256];
	char c;
	char *tempBufferPtr;
	int characterCount;
	int signPos;
	char fillCharacter;
	int maxwidth;
	int width;
	int i;
	int k;

	characterCount = 0;
	while (*fmt) {
		c = *fmt++;
		if (c != '%') {
			*targetBufferPtr++ = c;
			characterCount++;
			continue;
		}
		tempBuffer[14] = 0;
		c = *fmt++;
		signPos = 1;
		fillCharacter = ' ';
		maxwidth = 10000;
		if (c == '-') {
			signPos = 0;
			c = *fmt++;
		}
		if (c == '0') {
			fillCharacter = c;
			c = *fmt++;
		}
		if (c == '*') {
			width = *argp++;
			c = *fmt++;
		} else {
			width = 0;
			while ((unsigned) (c - '0') <= 9) {
				width *= 10;
				width += c - '0';
				c = *fmt++;
			}
		}
		if (c == '.') {
			c = *fmt++;
			if (c == '*') {
				maxwidth = *argp++;
				c = *fmt++;
			} else {
				maxwidth = 0;
				while ((unsigned) (c - '0') <= 9) {
					maxwidth *= 10;
					maxwidth += c - '0';
					c = *fmt++;
				}
			}
		}
		if (c == 'l' || c == 'h')
			c = *fmt++;
		switch (c) {
		case 'o':
			tempBufferPtr = formatConvert(argp++, 8, &tempBuffer[14], digitsLower);
			i = &tempBuffer[14] - tempBufferPtr;
			break;
		case 'u':
			tempBufferPtr = formatConvert(argp++, 10, &tempBuffer[14], digitsLower);
			i = &tempBuffer[14] - tempBufferPtr;
			break;
		case 'x':
			tempBufferPtr = formatConvert(argp++, 16, &tempBuffer[14], digitsLower);
			i = &tempBuffer[14] - tempBufferPtr;
			break;
		case 'X':
			tempBufferPtr = formatConvert(argp++, 16, &tempBuffer[14], digitsUpper);
			i = &tempBuffer[14] - tempBufferPtr;
			break;
		case 'd':
			tempBufferPtr = formatConvert(argp++, -10, &tempBuffer[14], digitsLower);
			i = &tempBuffer[14] - tempBufferPtr;
			break;
		case 's':
			tempBufferPtr = (char *) *argp++;
			i = strlen(tempBufferPtr);
			break;
		case 'c':
			tempBufferPtr = &tempBuffer[13];
			*tempBufferPtr = *argp++;
			i = 1;
			break;
		default:
			tempBufferPtr = &tempBuffer[13];
			*tempBufferPtr = c;
			i = 1;
			break;
		}
		if (i > maxwidth)
			i = maxwidth;
		if (signPos) {
			// Right justified: a sign goes before a fill of '0'.
			if ((*tempBufferPtr == '-' || *tempBufferPtr == '+') && fillCharacter == '0') {
				width--;
				*targetBufferPtr++ = *tempBufferPtr++;
			}
			while (width-- > i) {
				*targetBufferPtr++ = fillCharacter;
				characterCount++;
			}
		}
		k = 0;
		while (*tempBufferPtr && k < maxwidth) {
			*targetBufferPtr++ = *tempBufferPtr++;
			k++;
		}
		characterCount += k;
		if (!signPos) {
			while (width-- > i) {
				*targetBufferPtr++ = ' ';
				characterCount++;
			}
		}
	}
	return characterCount;
}
