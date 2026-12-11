/* t1: T2K's Type 1 font reader. It decrypts the eexec section (binary
   or hex), finds the charstrings and subroutines, and interprets a
   glyph's charstring into a GlyphClass outline, with flex, hint
   replacement, seac accents and multiple master blends. (Written from
   libAGL's t1.o, which was built with -g: the names are its debugging
   information's, and its asserts are on the original's lines.) */

#include <assert.h>
#include <string.h>
#include "t2k.h"

#define ONE16Dot16	0x10000

#define kMaxStackValues	32

#define false	0

/* glyph.c */
extern GlyphClass *New_EmptyGlyph(tsiMemObject *mem, short lsb, unsigned short aw);
extern void glyph_StartLine(GlyphClass *t, long x, long y);
extern void glyph_AddPoint(GlyphClass *t, long x, long y, char onCurveBit);
extern void glyph_CloseContour(GlyphClass *t);

/* truetype.c */
extern hmtxClass *New_hmtxEmptyClass(tsiMemObject *mem, long numGlyphs, long numberOfHMetrics);
extern void Delete_hmtxClass(hmtxClass *t);

static short GetGlyphYMax( GlyphClass *glyph )
{
	int i, limit = glyph->pointCount;
	short *ooy = glyph->ooy;
	short ymax = ooy[0];

	for ( i = 1; i < limit; i++ ) {
		if ( ooy[i] > ymax ) {
			ymax = ooy[i];
		}
	}
	return ymax;
}

static short GetGlyphYMin( GlyphClass *glyph )
{
	int i, limit = glyph->pointCount;
	short *ooy = glyph->ooy;
	short ymin = ooy[0];

	for ( i = 1; i < limit; i++ ) {
		if ( ooy[i] < ymin ) {
			ymin = ooy[i];
		}
	}
	return ymin;
}

static void FlipContourDirection( GlyphClass *glyph )
{
	short ctr, j;
	short *oox = glyph->oox;
	short *ooy = glyph->ooy;
	unsigned char *onCurve = glyph->onCurve;

	for ( ctr = 0; ctr < glyph->contourCount; ctr++ ) {
		short flips, start, end;

		start = glyph->sp[ctr];
		end = glyph->ep[ctr];

		flips = (end - start)/2;
		start++;
		for ( j = 0; j < flips; j++ ) {
			{
				short indexA, indexB;
				short tempX, tempY;
				unsigned char tempOn;

				indexA = start + j;
				indexB = end - j;

				tempX = oox[indexA];
				tempY = ooy[indexA];
				tempOn = onCurve[indexA];

				oox[indexA] = oox[indexB];
				ooy[indexA] = ooy[indexB];
				onCurve[indexA] = onCurve[indexB];

				oox[indexB] = tempX;
				ooy[indexB] = tempY;
				onCurve[indexB] = tempOn;
			}
		}
	}
}

const unsigned short c1 = 52845;
const unsigned short c2 = 22719;

typedef struct {
	unsigned short appleCode;
	unsigned short adobeCode;
	unsigned short appleIndex;
	unsigned short adobeIndex;
	char *name;
} sfnt_CharToName;

static const sfnt_CharToName sfnt_CharToNameTable[] = {
	{ 0, 0, 0, 0xffff, ".notdef" },
	{ 1, 0xffff, 0, 0xffff, ".SOH" },
	{ 2, 0xffff, 0, 0xffff, ".STX" },
	{ 3, 0xffff, 0, 0xffff, ".ETX" },
	{ 4, 0xffff, 0, 0xffff, ".EOT" },
	{ 5, 0xffff, 0, 0xffff, ".ENQ" },
	{ 6, 0xffff, 0, 0xffff, ".ACK" },
	{ 7, 0xffff, 0, 0xffff, ".BEL" },
	{ 8, 0xffff, 0, 0xffff, ".BS" },
	{ 9, 0xffff, 0, 0xffff, ".HT" },
	{ 10, 0xffff, 0, 0xffff, ".LF" },
	{ 11, 0xffff, 0, 0xffff, ".VT" },
	{ 12, 0xffff, 0, 0xffff, ".FF" },
	{ 13, 13, 2, 0xffff, "CR" },
	{ 14, 0xffff, 0, 0xffff, ".SO" },
	{ 15, 0xffff, 0, 0xffff, ".SI" },
	{ 16, 0xffff, 0, 0xffff, ".DLE" },
	{ 17, 0xffff, 0, 0xffff, ".DC1" },
	{ 18, 0xffff, 0, 0xffff, ".DC2" },
	{ 19, 0xffff, 0, 0xffff, ".DC3" },
	{ 20, 0xffff, 0, 0xffff, ".DC4" },
	{ 21, 0xffff, 0, 0xffff, ".NAK" },
	{ 22, 0xffff, 0, 0xffff, ".SYN" },
	{ 23, 0xffff, 0, 0xffff, ".ETB" },
	{ 24, 0xffff, 0, 0xffff, ".CAN" },
	{ 25, 0xffff, 0, 0xffff, ".EM" },
	{ 26, 0xffff, 0, 0xffff, ".SUB" },
	{ 27, 0xffff, 0, 0xffff, ".ESC" },
	{ 28, 0xffff, 0, 0xffff, ".FS" },
	{ 29, 0xffff, 1, 0xffff, "NULL" },
	{ 30, 0xffff, 0, 0xffff, ".RS" },
	{ 31, 0xffff, 0, 0xffff, ".US" },
	{ 32, 32, 3, 216, "space" },
	{ 33, 33, 4, 125, "exclam" },
	{ 34, 34, 5, 197, "quotedbl" },
	{ 35, 35, 6, 168, "numbersign" },
	{ 36, 36, 7, 110, "dollar" },
	{ 37, 37, 8, 188, "percent" },
	{ 38, 38, 9, 74, "ampersand" },
	{ 39, 169, 10, 204, "quotesingle" },
	{ 40, 40, 11, 186, "parenleft" },
	{ 41, 41, 12, 187, "parenright" },
	{ 42, 42, 13, 78, "asterisk" },
	{ 43, 43, 14, 192, "plus" },
	{ 44, 44, 15, 100, "comma" },
	{ 45, 45, 16, 147, "hyphen" },
	{ 46, 46, 17, 189, "period" },
	{ 47, 47, 18, 215, "slash" },
	{ 48, 48, 19, 242, "zero" },
	{ 49, 49, 20, 176, "one" },
	{ 50, 50, 21, 225, "two" },
	{ 51, 51, 22, 220, "three" },
	{ 52, 52, 23, 132, "four" },
	{ 53, 53, 24, 129, "five" },
	{ 54, 54, 25, 214, "six" },
	{ 55, 55, 26, 213, "seven" },
	{ 56, 56, 27, 119, "eight" },
	{ 57, 57, 28, 166, "nine" },
	{ 58, 58, 29, 99, "colon" },
	{ 59, 59, 30, 212, "semicolon" },
	{ 60, 60, 31, 156, "less" },
	{ 61, 61, 32, 123, "equal" },
	{ 62, 62, 33, 139, "greater" },
	{ 63, 63, 34, 195, "question" },
	{ 64, 64, 35, 79, "at" },
	{ 65, 65, 36, 1, "A" },
	{ 66, 66, 37, 9, "B" },
	{ 67, 67, 38, 10, "C" },
	{ 68, 68, 39, 14, "D" },
	{ 69, 69, 40, 15, "E" },
	{ 70, 70, 41, 21, "F" },
	{ 71, 71, 42, 22, "G" },
	{ 72, 72, 43, 24, "H" },
	{ 73, 73, 44, 25, "I" },
	{ 74, 74, 45, 31, "J" },
	{ 75, 75, 46, 32, "K" },
	{ 76, 76, 47, 33, "L" },
	{ 77, 77, 48, 35, "M" },
	{ 78, 78, 49, 36, "N" },
	{ 79, 79, 50, 38, "O" },
	{ 80, 80, 51, 46, "P" },
	{ 81, 81, 52, 47, "Q" },
	{ 82, 82, 53, 48, "R" },
	{ 83, 83, 54, 49, "S" },
	{ 84, 84, 55, 52, "T" },
	{ 85, 85, 56, 54, "U" },
	{ 86, 86, 57, 59, "V" },
	{ 87, 87, 58, 60, "W" },
	{ 88, 88, 59, 61, "X" },
	{ 89, 89, 60, 62, "Y" },
	{ 90, 90, 61, 65, "Z" },
	{ 91, 91, 62, 86, "bracketleft" },
	{ 92, 92, 63, 82, "backslash" },
	{ 93, 93, 64, 87, "bracketright" },
	{ 94, 94, 65, 76, "asciicircum" },
	{ 95, 95, 66, 232, "underscore" },
	{ 96, 193, 67, 138, "grave" },
	{ 97, 97, 68, 67, "a" },
	{ 98, 98, 69, 81, "b" },
	{ 99, 99, 70, 91, "c" },
	{ 100, 100, 71, 103, "d" },
	{ 101, 101, 72, 114, "e" },
	{ 102, 102, 73, 127, "f" },
	{ 103, 103, 74, 135, "g" },
	{ 104, 104, 75, 145, "h" },
	{ 105, 105, 76, 148, "i" },
	{ 106, 106, 77, 153, "j" },
	{ 107, 107, 78, 154, "k" },
	{ 108, 108, 79, 155, "l" },
	{ 109, 109, 80, 160, "m" },
	{ 110, 110, 81, 165, "n" },
	{ 111, 111, 82, 169, "o" },
	{ 112, 112, 83, 184, "p" },
	{ 113, 113, 84, 194, "q" },
	{ 114, 114, 85, 205, "r" },
	{ 115, 115, 86, 208, "s" },
	{ 116, 116, 87, 218, "t" },
	{ 117, 117, 88, 227, "u" },
	{ 118, 118, 89, 233, "v" },
	{ 119, 119, 90, 234, "w" },
	{ 120, 120, 91, 235, "x" },
	{ 121, 121, 92, 236, "y" },
	{ 122, 122, 93, 240, "z" },
	{ 123, 123, 94, 84, "braceleft" },
	{ 124, 124, 95, 83, "bar" },
	{ 125, 125, 96, 85, "braceright" },
	{ 126, 126, 97, 77, "asciitilde" },
	{ 127, 0xffff, 0, 0xffff, ".DEL" },
	{ 128, 0xffff, 98, 5, "Adieresis" },
	{ 129, 0xffff, 99, 7, "Aring" },
	{ 130, 0xffff, 100, 13, "Ccedilla" },
	{ 131, 0xffff, 101, 16, "Eacute" },
	{ 132, 0xffff, 102, 37, "Ntilde" },
	{ 133, 0xffff, 103, 42, "Odieresis" },
	{ 134, 0xffff, 104, 57, "Udieresis" },
	{ 135, 0xffff, 105, 68, "aacute" },
	{ 136, 0xffff, 106, 73, "agrave" },
	{ 137, 0xffff, 107, 69, "acircumflex" },
	{ 138, 0xffff, 108, 71, "adieresis" },
	{ 139, 0xffff, 109, 80, "atilde" },
	{ 140, 0xffff, 110, 75, "aring" },
	{ 141, 0xffff, 111, 95, "ccedilla" },
	{ 142, 0xffff, 112, 115, "eacute" },
	{ 143, 0xffff, 113, 118, "egrave" },
	{ 144, 0xffff, 114, 116, "ecircumflex" },
	{ 145, 0xffff, 115, 117, "edieresis" },
	{ 146, 0xffff, 116, 149, "iacute" },
	{ 147, 0xffff, 117, 152, "igrave" },
	{ 148, 0xffff, 118, 150, "icircumflex" },
	{ 149, 0xffff, 119, 151, "idieresis" },
	{ 150, 0xffff, 120, 167, "ntilde" },
	{ 151, 0xffff, 121, 170, "oacute" },
	{ 152, 0xffff, 122, 175, "ograve" },
	{ 153, 0xffff, 123, 171, "ocircumflex" },
	{ 154, 0xffff, 124, 172, "odieresis" },
	{ 155, 0xffff, 125, 183, "otilde" },
	{ 156, 0xffff, 126, 228, "uacute" },
	{ 157, 0xffff, 127, 231, "ugrave" },
	{ 158, 0xffff, 128, 229, "ucircumflex" },
	{ 159, 0xffff, 129, 230, "udieresis" },
	{ 160, 178, 130, 104, "dagger" },
	{ 161, 0xffff, 131, 106, "degree" },
	{ 162, 162, 132, 97, "cent" },
	{ 163, 163, 133, 217, "sterling" },
	{ 164, 167, 134, 211, "section" },
	{ 165, 183, 135, 90, "bullet" },
	{ 166, 182, 136, 185, "paragraph" },
	{ 167, 251, 137, 137, "germandbls" },
	{ 168, 0xffff, 138, 206, "registered" },
	{ 169, 0xffff, 139, 101, "copyright" },
	{ 170, 0xffff, 140, 224, "trademark" },
	{ 171, 194, 141, 70, "acute" },
	{ 172, 200, 142, 108, "dieresis" },
	{ 173, 173, 143, 0xffff, "notequal" },
	{ 174, 225, 144, 2, "AE" },
	{ 175, 233, 145, 44, "Oslash" },
	{ 176, 0xffff, 146, 0xffff, "infinity" },
	{ 177, 0xffff, 147, 193, "plusminus" },
	{ 178, 65525, 148, 157, "lessequal" },
	{ 179, 65525, 149, 140, "greaterequal" },
	{ 180, 165, 150, 239, "yen" },
	{ 181, 65525, 151, 163, "mu" },
	{ 182, 65525, 152, 0xffff, "partialdiff" },
	{ 183, 65525, 153, 0xffff, "summation" },
	{ 184, 65525, 154, 0xffff, "product" },
	{ 185, 65525, 155, 0xffff, "pi" },
	{ 186, 65525, 156, 0xffff, "integral" },
	{ 187, 227, 157, 180, "ordfeminine" },
	{ 188, 235, 158, 181, "ordmasculine" },
	{ 189, 65525, 159, 0xffff, "Omega" },
	{ 190, 241, 160, 72, "ae" },
	{ 191, 249, 161, 182, "oslash" },
	{ 192, 191, 162, 196, "questiondown" },
	{ 193, 161, 163, 126, "exclamdown" },
	{ 194, 0xffff, 164, 158, "logicalnot" },
	{ 195, 65525, 165, 0xffff, "radical" },
	{ 196, 166, 166, 131, "florin" },
	{ 197, 65525, 167, 0xffff, "approxequal" },
	{ 198, 65525, 168, 107, "Delta" },
	{ 199, 171, 169, 141, "guillemotleft" },
	{ 200, 187, 170, 142, "guillemotright" },
	{ 201, 188, 171, 120, "ellipsis" },
	{ 202, 65525, 172, 0xffff, "nbspace" },
	{ 203, 0xffff, 173, 6, "Agrave" },
	{ 204, 0xffff, 174, 8, "Atilde" },
	{ 205, 0xffff, 175, 45, "Otilde" },
	{ 206, 234, 176, 39, "OE" },
	{ 207, 250, 177, 173, "oe" },
	{ 208, 177, 178, 122, "endash" },
	{ 209, 208, 179, 121, "emdash" },
	{ 210, 170, 180, 199, "quotedblleft" },
	{ 211, 186, 181, 200, "quotedblright" },
	{ 212, 96, 182, 201, "quoteleft" },
	{ 213, 39, 183, 202, "quoteright" },
	{ 214, 0xffff, 184, 109, "divide" },
	{ 215, 0xffff, 185, 0xffff, "lozenge" },
	{ 216, 0xffff, 186, 238, "ydieresis" },
	{ 217, 0xffff, 187, 64, "Ydieresis" },
	{ 218, 164, 188, 133, "fraction" },
	{ 219, 168, 189, 102, "currency" },
	{ 220, 172, 190, 143, "guilsinglleft" },
	{ 221, 173, 191, 144, "guilsinglright" },
	{ 222, 174, 192, 128, "fi" },
	{ 223, 175, 193, 130, "fl" },
	{ 224, 179, 194, 105, "daggerdbl" },
	{ 225, 180, 195, 190, "periodcentered" },
	{ 226, 184, 196, 203, "quotesinglbase" },
	{ 227, 185, 197, 198, "quotedblbase" },
	{ 228, 189, 198, 191, "perthousand" },
	{ 229, 0xffff, 199, 4, "Acircumflex" },
	{ 230, 0xffff, 200, 17, "Ecircumflex" },
	{ 231, 0xffff, 201, 3, "Aacute" },
	{ 232, 0xffff, 202, 18, "Edieresis" },
	{ 233, 0xffff, 203, 19, "Egrave" },
	{ 234, 0xffff, 204, 27, "Iacute" },
	{ 235, 0xffff, 205, 28, "Icircumflex" },
	{ 236, 0xffff, 206, 29, "Idieresis" },
	{ 237, 0xffff, 207, 30, "Igrave" },
	{ 238, 0xffff, 208, 40, "Oacute" },
	{ 239, 0xffff, 209, 41, "Ocircumflex" },
	{ 240, 0xffff, 210, 0xffff, "apple" },
	{ 241, 0xffff, 211, 43, "Ograve" },
	{ 242, 0xffff, 212, 55, "Uacute" },
	{ 243, 0xffff, 213, 56, "Ucircumflex" },
	{ 244, 0xffff, 214, 58, "Ugrave" },
	{ 245, 245, 215, 112, "dotlessi" },
	{ 246, 195, 216, 98, "circumflex" },
	{ 247, 196, 217, 223, "tilde" },
	{ 248, 197, 218, 161, "macron" },
	{ 249, 198, 219, 88, "breve" },
	{ 250, 199, 220, 111, "dotaccent" },
	{ 251, 202, 221, 207, "ring" },
	{ 252, 203, 222, 96, "cedilla" },
	{ 253, 205, 223, 146, "hungarumlaut" },
	{ 254, 206, 224, 174, "ogonek" },
	{ 255, 207, 225, 93, "caron" },
	{ 0xffff, 232, 226, 34, "Lslash" },
	{ 0xffff, 248, 227, 159, "lslash" },
	{ 0xffff, 0xffff, 228, 50, "Scaron" },
	{ 0xffff, 0xffff, 229, 209, "scaron" },
	{ 0xffff, 0xffff, 230, 66, "Zcaron" },
	{ 0xffff, 0xffff, 231, 241, "zcaron" },
	{ 0xffff, 0xffff, 232, 89, "brokenbar" },
	{ 0xffff, 0xffff, 233, 20, "Eth" },
	{ 0xffff, 0xffff, 234, 124, "eth" },
	{ 0xffff, 0xffff, 235, 63, "Yacute" },
	{ 0xffff, 0xffff, 236, 63, "Yacute" },
	{ 0xffff, 0xffff, 237, 53, "Thorn" },
	{ 0xffff, 0xffff, 238, 219, "thorn" },
	{ 0xffff, 0xffff, 239, 162, "minus" },
	{ 0xffff, 0xffff, 240, 164, "multiply" },
	{ 0xffff, 0xffff, 241, 179, "onesuperior" },
	{ 0xffff, 0xffff, 242, 226, "twosuperior" },
	{ 0xffff, 0xffff, 243, 222, "threesuperior" },
	{ 0xffff, 0xffff, 244, 177, "onehalf" },
	{ 0xffff, 0xffff, 245, 178, "onequarter" },
	{ 0xffff, 0xffff, 246, 221, "threequarters" },
	{ 0xffff, 0xffff, 247, 134, "franc" },
	{ 0xffff, 0xffff, 248, 23, "Gbreve" },
	{ 0xffff, 0xffff, 249, 136, "gbreve" },
	{ 0xffff, 0xffff, 250, 26, "Idot" },
	{ 0xffff, 0xffff, 251, 51, "Scedilla" },
	{ 0xffff, 0xffff, 252, 210, "scedilla" },
	{ 0xffff, 0xffff, 253, 11, "Cacute" },
	{ 0xffff, 0xffff, 254, 92, "cacute" },
	{ 0xffff, 0xffff, 255, 12, "Ccaron" },
	{ 0xffff, 0xffff, 256, 94, "ccaron" },
	{ 0xffff, 0xffff, 257, 113, "dmacron" }
};

/* A PC (.pfb) file's segments, each with a 6 byte header, joined in
   place into the plain font. */
unsigned char *ExtractPureT1FromPCType1( unsigned char *src, unsigned long *length )
{
	unsigned char *dest, *base;
	unsigned char b2;
	unsigned long i, segmentLength;

#line 556
	assert( length != 0 );

	dest = base = src;
	while ( (unsigned long)(src - base) < *length ) {
		unsigned char b1 = src[0];
		b2 = src[1];
#line 563
		assert( b1 == 128 );
		if ( b2 == 3 ) break;

		/* As the original reads it: src[5] is left out and src[4] lands in
		   the top byte */
		segmentLength = src[4];
		segmentLength <<= 16;
		segmentLength |= src[3];
		segmentLength <<= 8;
		segmentLength |= src[2];
		src += 6;
		for ( i = 0; i < segmentLength; i++ ) {
			*dest++ = *src++;
		}
	}
	*length = dest - base;
	return base;
}

static unsigned char Decrypt( unsigned char cipher, unsigned short *r )
{
	unsigned char plain;

	plain = (unsigned char)(cipher ^ (*r >> 8));
	*r = (unsigned short)((cipher + *r) * c1 + c2);
	return plain;
}

static short ATOI( unsigned char *data )
{
	short num = 0;
	unsigned char c;

	do {
		c = *data;
		if ( (c >= '0' && c <= '9') || c == '-' ) break;
		data++;
	} while ( 1 );
	if ( c == '-' ) data++;

	while ( *data >= '0' && *data <= '9' ) {
		num *= 10;
		num = num + *data - '0';
		data++;
	}
	return c == '-' ? -num : num;
}

/* Reads the number that ends at data, after skipping spaces back */
static short backwardsATOI( char *data )
{
	short num = 0;

	data++;
	while ( *data == ' ' ) data--;

	while ( *data >= '0' && *data <= '9' )
		data--;
	data++;

	while ( *data >= '0' && *data <= '9' ) {
		num *= 10;
		num = num + *data - '0';
		data++;
	}
	return num;
}

static long ATOFixed( unsigned char *data, long expAdd )
{
	long inum = 0, num, denom, exponent;
	unsigned char c;
	long result;

	do {
		c = *data;
		if ( (c >= '0' && c <= '9') || c == '-' || c == '.' ) break;
		data++;
	} while ( 1 );
	if ( c == '-' ) data++;

	while ( *data >= '0' && *data <= '9' ) {
		inum *= 10;
		inum += *data - '0';
		data++;
	}
	result = inum << 16;
	if ( *data == '.' ) {
		data++;
		for ( num = 0, denom = 1; *data >= '0' && *data <= '9'; ) {
			if ( denom < 100000000 ) {
				num *= 10; denom *= 10;
				num += *data - '0';
			}
			data++;
		}
		exponent = ( *data == 'E' || *data == 'e' ) ? ATOI( data + 1 ) : 0;
		exponent += expAdd;
		while ( exponent > 0 ) { num *= 10; exponent--; }
		while ( exponent < 0 ) { denom *= 10; exponent++; }
		result += util_FixDiv( num, denom );
	}
	return c == '-' ? -result : result;
}

static int IsHex( char c )
{
	return ( (c >= '0' && c <= '9') || (c >= 'A' && c <= 'F') || (c >= 'a' && c <= 'f') );
}

static unsigned char MapHex( unsigned char c )
{
	if ( c <= '9' ) {
		return (unsigned char)(c - '0');
	} else if ( c <= 'F' ) {
		return (unsigned char)(c - 'A' + 10);
	} else {
		return (unsigned char)(c - 'a' + 10);
	}
}

/* Decrypts the eexec section in place, as binary or as hex, and each
   charstring in it as it goes by ("RD " or "-| " starts one); returns
   the length. */
static long DecryptData( unsigned char *data, long dataLen )
{
	long i, j;
	unsigned short r1, r2;
	unsigned short byteCount;
	unsigned char c_0, c_1, c_2, c_3;

#line 726
	assert( dataLen >= 4 );

	r1 = 55665;
	byteCount = 0;

	c_3 = c_2 = c_1 = c_0 = 0;

	if ( IsHex( data[0] ) && IsHex( data[1] ) && IsHex( data[2] ) && IsHex( data[3] ) ) {
		j = 0;

		for ( i = 0; i < dataLen; ) {
			unsigned char binData, h1, h2;

			do {
				h1 = data[i++];
			} while ( h1 == ' ' || h1 == '\n' || h1 == '\r' || h1 == '\t' );
			do {
				h2 = data[i++];
			} while ( h2 == ' ' || h2 == '\n' || h2 == '\r' || h2 == '\t' );
			h1 = MapHex( h1 );
			binData = (unsigned char)(h1 << 4);
			binData |= MapHex( h2 );

			if ( byteCount != 0 ) {
				c_3 = c_2; c_2 = c_1; c_1 = c_0;
				data[j] = c_0 = Decrypt( Decrypt( binData, &r1 ), &r2 );
				byteCount--;
			} else {
				c_3 = c_2; c_2 = c_1; c_1 = c_0;
				data[j] = c_0 = Decrypt( binData, &r1 );
				if ( c_3 == ' ' && c_0 == ' ' && ((c_2 == 'R' && c_1 == 'D') || (c_2 == '-' && c_1 == '|')) ) {
					byteCount = backwardsATOI( (char *)&data[j-4] );
					r2 = 4330;
				}
			}
			j++;
		}
		/* The original returns the number of hex digits read */
		dataLen = i;
	} else {
		for ( i = 0; i < dataLen; i++ ) {
			if ( byteCount != 0 ) {
				c_3 = c_2; c_2 = c_1; c_1 = c_0;
				data[i] = c_0 = Decrypt( Decrypt( data[i], &r1 ), &r2 );
				byteCount--;
			} else {
				c_3 = c_2; c_2 = c_1; c_1 = c_0;
				data[i] = c_0 = Decrypt( data[i], &r1 );
				if ( c_3 == ' ' && c_0 == ' ' && ((c_2 == 'R' && c_1 == 'D') || (c_2 == '-' && c_1 == '|')) ) {
					byteCount = backwardsATOI( (char *)&data[i-4] );
					r2 = 4330;
				}
			}
		}
#line 779
		assert( byteCount == 0 );
#line 780
		assert( i == dataLen );
	}
	return dataLen;
}

/* Returns a pointer just past the first occurence of param at or after
   start, or NULL */
static unsigned char *tsi_T1Find( T1Class *t, unsigned char *param, int start, int limit )
{
	int i, j, length;
	unsigned char c0;
	unsigned char *result;
	unsigned char *p = t->decryptedData;

#line 828
	assert( t->decryptedData != NULL );

	result = NULL;

#line 832
	assert( p != NULL );
#line 833
	assert( param != NULL );
	length = strlen( (char *)param );
	c0 = param[0];
	for ( i = start; i < limit; i++ ) {
		if ( c0 == p[i] ) {
			int match = 1;
			for ( j = 1; j < length; j++ ) {
				if ( p[i+j] != param[j] ) {
					match = 0;
					break;
				}
			}
			if ( match ) {
				result = &p[i+j];
				break;
			}
		}
	}
	return result;
}

static void TransformData( T1Class *t, int tranform, unsigned char *data, long dataLen )
{
	unsigned char *p;

	t->dataInPtr = data;
	t->decryptedData = data;
	t->dataLen = dataLen;
	t->eexecGO = dataLen;

	p = tsi_T1Find( t, (unsigned char *)"ntfile eexec", 0, dataLen );
#line 879
	assert( p != NULL );

	t->eexecGO = 0;
	if ( p != NULL ) {
		while ( *p == '\r' || *p == '\n' ) p++;
		t->eexecGO = p - t->decryptedData;
	}
	if ( tranform == 20 ) {
		if ( t->eexecGO > 0 ) {
			t->dataLen = t->eexecGO + DecryptData( &t->decryptedData[t->eexecGO], dataLen - t->eexecGO );
		}
	}
}

static unsigned short PSNameToAppleCode( unsigned char *PSName, unsigned short *adobeCode )
{
	int i;
	const sfnt_CharToName *CharToNameTableP;

	*adobeCode = 0xffff;
	CharToNameTableP = sfnt_CharToNameTable;
	for ( i = 0; i < sizeof( sfnt_CharToNameTable ) / sizeof( sfnt_CharToName ); i++ ) {
		if ( strcmp( CharToNameTableP[i].name, (char *)PSName ) == 0 ) {
			*adobeCode = CharToNameTableP[i].adobeCode;
			return CharToNameTableP[i].appleCode;
		}
	}
	return 0xffff;
}

static unsigned short PSNameToCodeFromEncodingVector( T1Class *t, unsigned char *PSName )
{
	unsigned char *p;
	int i, j, count, length, match;
	unsigned short code;

	count = ATOI( t->encoding );
	length = strlen( (char *)PSName );
	p = t->encoding;
	for ( i = 0; i < count; i++ ) {
		p = tsi_T1Find( t, (unsigned char *)"dup ", p - t->decryptedData, t->dataLen );
		if ( p == NULL ) return 0xffff;
		code = ATOI( p );
		for ( j = 0; *p != '/' && j < 32; ) p++; /* j isn't counted, as in the original */
		p++;
		if ( p[length] == ' ' ) {
			for ( match = 1, j = 0; j < length; j++ ) {
				if ( PSName[j] != p[j] ) {
					match = 0;
					break;
				}
			}
			if ( match ) return code;
		}
	}
	return 0xffff;
}

static void SetMetrics( T1Class *t, long lsbx, long lsby, long awx, long awy )
{
	t->lsbx = lsbx;
	t->lsby = lsby;
	t->awx = awx;
	t->awy = awy;
}

static unsigned short tsi_T1GetGlyphIndexFromAdobeCode( T1Class *t, unsigned short charCode )
{
	long i, limit = t->NumCharStrings;
	unsigned short *adobeCode = t->adobeCode;

	for ( i = 0; i < limit; i++ ) {
		if ( adobeCode[i] == charCode ) break;
	}
	return (unsigned short)i;
}

/* Interprets a charstring, and the subroutines it calls */
static void Type1BuildChar( T1Class *t, unsigned char *p, int byteCount, int nestingLevel )
{
	int i, v1, v2;
	long num;
	long x, y;

	x = t->x;
	y = t->y;

	for ( i = 0; i < byteCount; ) {
		v1 = p[i++];

		if ( v1 < 32 ) {

			switch ( v1 ) {
			case 0:
				break;

			case 1: /* hstem */
#line 1011
				assert( t->gNumStackValues >= 2 );
				t->gNumStackValues = 0;
				break;

			case 3: /* vstem */
#line 1018
				assert( t->gNumStackValues >= 2 );
				t->gNumStackValues = 0;
				break;

			case 4: /* vmoveto */
#line 1023
				assert( t->gNumStackValues >= 1 );
				y += t->gStackValues[0];
				t->gNumStackValues = 0;
				break;

			case 5: /* rlineto */
#line 1029
				assert( t->gNumStackValues >= 2 );
				glyph_StartLine( t->glyph, x, y );
				x += t->gStackValues[0];
				y += t->gStackValues[1];
				glyph_AddPoint( t->glyph, x, y, 1 );
				t->gNumStackValues = 0;
				break;

			case 6: /* hlineto */
#line 1038
				assert( t->gNumStackValues >= 1 );
				glyph_StartLine( t->glyph, x, y );
				x += t->gStackValues[0];
				glyph_AddPoint( t->glyph, x, y, 1 );
				t->gNumStackValues = 0;
				break;

			case 7: /* vlineto */
#line 1046
				assert( t->gNumStackValues >= 1 );
				glyph_StartLine( t->glyph, x, y );
				y += t->gStackValues[0];
				glyph_AddPoint( t->glyph, x, y, 1 );
				t->gNumStackValues = 0;
				break;

			case 8: /* rrcurveto */
#line 1054
				assert( t->gNumStackValues >= 6 );
				glyph_StartLine( t->glyph, x, y );
				x += t->gStackValues[0];
				y += t->gStackValues[1];
				glyph_AddPoint( t->glyph, x, y, 0 );
				x += t->gStackValues[2];
				y += t->gStackValues[3];
				glyph_AddPoint( t->glyph, x, y, 0 );
				x += t->gStackValues[4];
				y += t->gStackValues[5];
				glyph_AddPoint( t->glyph, x, y, 1 );
				t->gNumStackValues = 0;
				break;

			case 9: /* closepath */
				glyph_CloseContour( t->glyph );
				t->gNumStackValues = 0;
				break;

			case 10: /* callsubr */
#line 1074
				assert( t->gNumStackValues >= 1 );
				{
					int fnum, fByteCount;

					t->gNumStackValues--;
					fnum = t->gStackValues[t->gNumStackValues];

					if ( fnum >= 0 && fnum < t->numSubrs ) {
						fByteCount = backwardsATOI( (char *)t->subrsData[fnum] - 5 );

						fByteCount -= t->lenIV;
						if ( fByteCount > 0 && nestingLevel < 10 ) {
							t->x = x;
							t->y = y;
							Type1BuildChar( t, t->subrsData[fnum] + t->lenIV, fByteCount, nestingLevel + 1 );
							x = t->x;
							y = t->y;
						}
					}

#line 1096
					assert( t->gNumStackValues >= 0 );
#line 1097
					assert( t->gNumStackValues <= kMaxStackValues );
				}
				break;
			case 11: /* return */
				t->x = x;
				t->y = y;
				return;
			case 12: /* escape */
				v2 = p[i++];
				switch ( v2 ) {

				case 0: /* dotsection */
					t->gNumStackValues = 0;
					break;
				case 1: /* vstem3 */
#line 1118
					assert( t->gNumStackValues >= 6 );
					t->gNumStackValues = 0;
					break;

				case 2: /* hstem3 */
#line 1123
					assert( t->gNumStackValues >= 6 );
					t->gNumStackValues = 0;
					break;

				case 6: /* seac */
					{
						long adx, ady;
						unsigned short bchar, achar;
						short flags;
						GlyphClass *glyph = t->glyph;

#line 1136
						assert( t->gNumStackValues >= 5 );

						adx = t->gStackValues[1];
						ady = t->gStackValues[2];
						bchar = (unsigned short)t->gStackValues[3];
						achar = (unsigned short)t->gStackValues[4];

						achar = tsi_T1GetGlyphIndexFromAdobeCode( t, achar );
						bchar = tsi_T1GetGlyphIndexFromAdobeCode( t, bchar );

						glyph->componentSizeMax = 64;
						glyph->componentData = (short *)tsi_AllocMem( t->mem, glyph->componentSizeMax * sizeof(short) );
						glyph->componentSize = 0;

						flags = 39;
						glyph->componentData[glyph->componentSize++] = flags;
						glyph->componentData[glyph->componentSize++] = bchar;
						glyph->componentData[glyph->componentSize++] = 0;
						glyph->componentData[glyph->componentSize++] = 0;

						flags = 7;
						glyph->componentData[glyph->componentSize++] = flags;
						glyph->componentData[glyph->componentSize++] = achar;
						glyph->componentData[glyph->componentSize++] = adx;
						glyph->componentData[glyph->componentSize++] = ady;

						glyph->contourCount = -1;
					}
					t->gNumStackValues = 0;
					break;

				case 7: /* sbw */
					{
						long lsbx, lsby, awx, awy;

#line 1175
						assert( t->gNumStackValues >= 4 );
						lsbx = t->gStackValues[0];
						lsby = t->gStackValues[1];
						awx = t->gStackValues[2];
						awy = t->gStackValues[3];
						x = lsbx;
						y = lsby;
						SetMetrics( t, lsbx, lsby, awx, awy );
					}
					t->gNumStackValues = 0;
					break;

				case 12: /* div */
#line 1190
					assert( t->gNumStackValues >= 2 );
					t->gStackValues[t->gNumStackValues-2] = t->gStackValues[t->gNumStackValues-2] / t->gStackValues[t->gNumStackValues-1];
					t->gNumStackValues--;
					break;

				case 16: /* callothersubr */
					{
						long otherNumber, PS_StackArgCount;

						t->gNumStackValues--;
						otherNumber = t->gStackValues[t->gNumStackValues];
						t->gNumStackValues--;
						PS_StackArgCount = t->gStackValues[t->gNumStackValues];
						switch ( otherNumber ) {

						case 0:
							t->flexOn = 0;
							t->gNumStackValues -= 2;
							break;

						case 1:
							t->flexOn = 1;
							t->flexCount = 0;
							glyph_StartLine( t->glyph, x, y );
							break;

						case 2:
							if ( t->flexOn ) {
								switch ( t->flexCount ) {
								case 0:
									break;
								case 1:
								case 2:
								case 4:
								case 5:
									glyph_AddPoint( t->glyph, x, y, 0 );
									break;
								case 3:
								case 6:
									glyph_AddPoint( t->glyph, x, y, 1 );
									break;
								default:
#line 1249
									assert( false );
									break;
								}
								t->flexCount++;
							}
							break;

						case 3:
							t->gNumStackValues -= PS_StackArgCount;
							break;

						case 12:
						case 13:
							t->gNumStackValues = 0;
							break;

						case 14:
						case 15:
						case 16:
						case 17:
						case 18:
							{
								long dNum, *data, N, loop, result;

								N = otherNumber == 18 ? 6 : otherNumber - 13;

#line 1279
								assert( PS_StackArgCount == t->numMasters * N );
								t->gNumStackValues -= t->numMasters * N;
#line 1281
								assert( t->gNumStackValues >= 0 );

								data = &t->gStackValues[t->gNumStackValues + N];
								for ( loop = 0; loop < N; loop++ ) {
									result = t->gStackValues[t->gNumStackValues];
									for ( dNum = 1; dNum < t->numMasters; dNum++ ) {
										result += util_FixMul( *data++, t->WeightVector[dNum] );
									}
									t->gStackValues[t->gNumStackValues++] = result;
								}
								t->gNumStackValues -= N;
							}
							break;

						default:
							t->gNumStackValues -= PS_StackArgCount;

#line 1298
							assert( false );
							break;
						}
#line 1301
						assert( t->gNumStackValues >= 0 );
						if ( t->gNumStackValues < 0 ) t->gNumStackValues = 0;
					}
					break;

				case 17: /* pop */
					t->gNumStackValues++;
					break;

				case 33: /* setcurrentpoint */
#line 1322
					assert( t->gNumStackValues >= 2 );

					glyph_StartLine( t->glyph, x, y );
					t->gNumStackValues = 0;
					break;
				}
				break;

			case 13: /* hsbw */
				{
					long lsbx, lsby, awx, awy;

#line 1339
					assert( t->gNumStackValues >= 2 );
					lsbx = t->gStackValues[0];
					lsby = 0;
					awx = t->gStackValues[1];
					awy = 0;
					x = lsbx;
					y = lsby;
					SetMetrics( t, lsbx, lsby, awx, awy );
				}
				t->gNumStackValues = 0;
				break;

			case 14: /* endchar */
				t->gNumStackValues = 0;
				break;

			case 21: /* rmoveto */
#line 1369
				assert( t->gNumStackValues >= 2 );
				x += t->gStackValues[0];
				y += t->gStackValues[1];
				t->gNumStackValues = 0;
				break;

			case 22: /* hmoveto */
#line 1376
				assert( t->gNumStackValues >= 1 );
				x += t->gStackValues[0];
				t->gNumStackValues = 0;
				break;

			case 30: /* vhcurveto */
#line 1396
				assert( t->gNumStackValues >= 4 );
				glyph_StartLine( t->glyph, x, y );

				y += t->gStackValues[0];
				glyph_AddPoint( t->glyph, x, y, 0 );
				x += t->gStackValues[1];
				y += t->gStackValues[2];
				glyph_AddPoint( t->glyph, x, y, 0 );
				x += t->gStackValues[3];

				glyph_AddPoint( t->glyph, x, y, 1 );
				t->gNumStackValues = 0;
				break;

			case 31: /* hvcurveto */
#line 1411
				assert( t->gNumStackValues >= 4 );
				glyph_StartLine( t->glyph, x, y );
				x += t->gStackValues[0];

				glyph_AddPoint( t->glyph, x, y, 0 );
				x += t->gStackValues[1];
				y += t->gStackValues[2];
				glyph_AddPoint( t->glyph, x, y, 0 );

				y += t->gStackValues[3];
				glyph_AddPoint( t->glyph, x, y, 1 );
				t->gNumStackValues = 0;
				break;
			}

		} else {
			if ( v1 <= 246 ) {
				num = v1 - 139;
			} else if ( v1 <= 250 ) {
				v2 = p[i++];
				num = ((v1 - 247) << 8) + v2 + 108;
			} else if ( v1 <= 254 ) {
				v2 = p[i++];
				num = -((v1 - 251) << 8) - v2 - 108;
			} else {
				num = p[i++];
				num <<= 8;
				num |= p[i++];
				num <<= 8;
				num |= p[i++];
				num <<= 8;
				num |= p[i++];
			}

			if ( t->gNumStackValues < kMaxStackValues ) {
				t->gStackValues[t->gNumStackValues++] = num;
			}
		}
	}

	t->x = x;
	t->y = y;
}

unsigned short tsi_T1GetGlyphIndex( T1Class *t, unsigned short charCode )
{
	long i, limit = t->NumCharStrings;
	unsigned short *charCodePtr = t->charCode;

	for ( i = 0; i < limit; i++ ) {
		if ( charCodePtr[i] == charCode ) break;
	}
	return (unsigned short)i;
}

GlyphClass *tsi_T1GetGlyphByIndex( T1Class *t, unsigned short index, unsigned short *aw )
{
	int byteCount, limit = t->NumCharStrings;
	unsigned char *p;
	GlyphClass *glyph;

	glyph = NULL;
	t->glyph = New_EmptyGlyph( t->mem, 0, 0 );
	t->glyph->curveType = 3;
	t->gNumStackValues = 0;

	if ( index < limit ) {
		p = t->charData[index];
		byteCount = backwardsATOI( (char *)p - 5 );
		t->x = 0;
		t->y = 0;
		t->flexOn = 0;
		Type1BuildChar( t, p + t->lenIV, byteCount - t->lenIV, 0 );
		if ( t->glyph->contourCount == 0 ) {
			glyph_CloseContour( t->glyph );
		}
	}
	glyph = t->glyph;

	glyph->ooy[glyph->pointCount] = 0;
	glyph->oox[glyph->pointCount] = 0;

	glyph->ooy[glyph->pointCount + 1] = (short)t->awy;
	glyph->oox[glyph->pointCount + 1] = (short)t->awx;

	*aw = (unsigned short)t->awx;
	t->glyph = NULL;
	FlipContourDirection( glyph );
	return glyph;
}

GlyphClass *tsi_T1GetGlyphByCharCode( T1Class *t, unsigned short charCode, unsigned short *aw )
{
	unsigned short index;

	index = tsi_T1GetGlyphIndex( t, charCode );
	return tsi_T1GetGlyphByIndex( t, index, aw );
}

long tsi_T1GetParam( T1Class *t, unsigned char *param, long defaultValue )
{
	unsigned char *start;
	long result = defaultValue;

	start = tsi_T1Find( t, param, 0, t->charstringsGO );

	if ( start != NULL ) {
		result = ATOI( start );
	}
	return result;
}

long tsi_T1GetFixedParam( T1Class *t, unsigned char *param, long defaultValue )
{
	unsigned char *start;
	long result = defaultValue;

	start = tsi_T1Find( t, param, 0, t->charstringsGO );

	if ( start != NULL ) {
		result = ATOFixed( start, 0 );
	}
	return result;
}

static long tsi_T1GetFixedArray( T1Class *t, unsigned char *param, int maxDim, long *arr )
{
	unsigned char *p;
	/* The limits are variables: the original compares count < 32, where
	   gcc turns a constant's test into count <= 31 */
	long count, numDimension = 0, maxCount = 32, maxSkip = 512;

	p = tsi_T1Find( t, param, 0, t->charstringsGO );

	if ( p != NULL ) {
		for ( count = 0; *p != '[' && count < maxCount; count++ ) p++;
		p++;
		for ( numDimension = 0; numDimension < maxDim; ) {
			for ( ; *p == ' ' && count < maxSkip; count++ ) p++;
			if ( *p == ']' ) break;
			arr[numDimension++] = ATOFixed( p, 0 );
			for ( ; *p != ' ' && count < maxSkip; count++ ) p++;
		}
	}
	return numDimension;
}

static void GetT1FontMatrix( T1Class *t )
{
	unsigned char *p;
	long count, maxCount = 256;

	t->m00 = ONE16Dot16; t->m01 = 0;
	t->m10 = 0; t->m11 = ONE16Dot16;

	p = tsi_T1Find( t, (unsigned char *)"/FontMatrix ", 0, t->charstringsGO );
	if ( p != NULL ) {

		for ( count = 0; *p != '[' && count < maxCount; count++ ) p++;
		p++;
		for ( ; *p == ' ' && count < maxCount; count++ ) p++;
		for ( ; *p != ' ' && count < maxCount; count++ ) p++;
		for ( ; *p == ' ' && count < maxCount; count++ ) p++;
		for ( ; *p != ' ' && count < maxCount; count++ ) p++;
		for ( ; *p == ' ' && count < maxCount; count++ ) p++;

		if ( count < maxCount ) {
			t->m01 = ATOFixed( p, 3 );
		}
	}
}

static void BuildMetricsEtc( T1Class *t )
{
	unsigned short gIndex;
	GlyphClass *glyph;
	unsigned short aw;
	long maxAW;

	t->numAxes = 0;
	t->numMasters = tsi_T1GetFixedArray( t, (unsigned char *)"/WeightVector ", 16, t->WeightVector );

	t->upem = tsi_T1GetParam( t, (unsigned char *)"/em ", 1000 );
	t->maxPointCount = 0;
	t->ascent = tsi_T1GetParam( t, (unsigned char *)"/ascent ", 0x7fff );
	t->descent = -tsi_T1GetParam( t, (unsigned char *)"/descent ", -0x7fff );
	GetT1FontMatrix( t );
	t->italicAngle = tsi_T1GetFixedParam( t, (unsigned char *)"/ItalicAngle ", 0 );
	t->hmtx = New_hmtxEmptyClass( t->mem, t->NumCharStrings, t->NumCharStrings );

	maxAW = 0;
	for ( gIndex = 0; gIndex < t->NumCharStrings; gIndex++ ) {
		glyph = tsi_T1GetGlyphByIndex( t, gIndex, &aw );
		if ( t->ascent == 0x7fff && t->charCode[gIndex] == 'f' ) {
			t->ascent = GetGlyphYMax( glyph );
		}
		if ( t->descent == 0x7fff && t->charCode[gIndex] == 'g' ) {
			t->descent = GetGlyphYMin( glyph );
		}
		t->hmtx->aw[gIndex] = (unsigned short)t->awx;
		if ( t->awx > maxAW ) {
			maxAW = t->awx;
		}
		t->hmtx->lsb[gIndex] = (short)t->lsbx;
		if ( glyph->pointCount > t->maxPointCount ) {
			t->maxPointCount = glyph->pointCount;
		}
		Delete_GlyphClass( glyph );
	}
	t->advanceWidthMax = maxAW;

	if ( t->ascent == 0x7fff ) t->ascent = 750;
	if ( t->descent == 0x7fff ) t->descent = -250;
	t->lineGap = t->upem - (t->ascent - t->descent);
	if ( t->lineGap < 0 ) t->lineGap = 0;
}

static void BuildSubrs( T1Class *t )
{
	unsigned char *start, *p, *pStartSub;
	int i, fnum, byteCount, limit = t->dataLen;

	t->numSubrs = 0;
	t->subrsData = NULL;

	start = tsi_T1Find( t, (unsigned char *)"/Subrs ", t->eexecGO, t->dataLen );
	if ( start != NULL ) {
		t->numSubrs = ATOI( start );

		t->subrsData = (unsigned char **)tsi_AllocMem( t->mem, t->numSubrs * sizeof(unsigned char *) );
		for ( i = 0; i < t->numSubrs; i++ ) {
			t->subrsData[i] = NULL;
		}
		p = start;
		for ( i = 0; i < t->numSubrs; i++ ) {

			p = tsi_T1Find( t, (unsigned char *)"dup ", p - t->decryptedData, limit );
			fnum = ATOI( p );
			pStartSub = tsi_T1Find( t, (unsigned char *)"RD ", p - t->decryptedData, p - t->decryptedData + 16 );
			if ( pStartSub == NULL ) {
				pStartSub = tsi_T1Find( t, (unsigned char *)"-| ", p - t->decryptedData, p - t->decryptedData + 16 );
			}
#line 1715
			assert( pStartSub != NULL );

			byteCount = backwardsATOI( (char *)pStartSub - 5 );
#line 1719
			assert( fnum >= 0 && fnum < t->numSubrs );
			t->subrsData[fnum] = pStartSub;
			p = pStartSub + byteCount;
		}
	}
}

static void BuildCMAP( T1Class *t )
{
	unsigned char *start, *name;
	unsigned char *p = t->decryptedData;
	int index, i, j, byteCount, limit = t->dataLen;
	unsigned char c_0, c_1, c_2, c_3;
	unsigned char PSName[64];

	t->encoding = tsi_T1Find( t, (unsigned char *)"/Encoding ", 0, limit );
	start = tsi_T1Find( t, (unsigned char *)"/CharStrings ", t->eexecGO, t->dataLen );
#line 1745
	assert( start != NULL );
	t->charstringsGO = start - t->decryptedData;

	t->NumCharStrings = ATOI( start );
	t->charCode = (unsigned short *)tsi_AllocMem( t->mem, t->NumCharStrings * sizeof(unsigned short) );
	t->adobeCode = (unsigned short *)tsi_AllocMem( t->mem, t->NumCharStrings * sizeof(unsigned short) );
	t->charData = (unsigned char **)tsi_AllocMem( t->mem, t->NumCharStrings * sizeof(unsigned char *) );

	for ( i = 0; i < t->NumCharStrings; i++ ) {
		t->charCode[i] = 0xffff;
		t->adobeCode[i] = 0xffff;
		t->charData[i] = NULL;
	}

	c_3 = c_2 = c_1 = c_0 = 0;
	index = 0;
	byteCount = 0;
	name = NULL;
	for ( i = start - t->decryptedData; i < limit; i++ ) {
		c_3 = c_2; c_2 = c_1; c_1 = c_0;
		c_0 = p[i];

		if ( byteCount != 0 ) {

			byteCount--;

		} else if ( c_0 == '/' ) {

			name = p + i + 1;
		} else if ( c_3 == ' ' && c_0 == ' ' && ((c_2 == 'R' && c_1 == 'D') || (c_2 == '-' && c_1 == '|')) ) {
			byteCount = backwardsATOI( (char *)&p[i-4] );
#line 1778
			assert( index < t->NumCharStrings );

			for ( j = 0; *name != ' ' && j < 63; j++ ) {
				PSName[j] = *name++;
			}
			PSName[j] = 0;
#line 1784
			assert( j < 64 );
			t->charData[index] = p + i + 1;

			if ( *t->encoding >= '0' && *t->encoding <= '9' ) {

				t->charCode[index] = PSNameToCodeFromEncodingVector( t, PSName );
				t->adobeCode[index] = t->charCode[index];

			} else {

				t->charCode[index] = PSNameToAppleCode( PSName, &t->adobeCode[index] );
			}

			index++;
		}
	}
}

T1Class *tsi_NewT1Class( tsiMemObject *mem, unsigned char *data, long dataLen )
{
	T1Class *t;

	t = (T1Class *)tsi_AllocMem( mem, sizeof( T1Class ) );
	t->mem = mem;

	t->glyph = NULL;
	t->decryptedData = NULL; t->dataLen = 0;

	TransformData( t, 20, data, dataLen );

	t->charCode = NULL;
	t->adobeCode = NULL;
	t->charData = NULL;
	t->subrsData = NULL;
	t->hmtx = NULL;

	t->charstringsGO = t->dataLen;
	t->eexecGO = 0;
	BuildCMAP( t );
	BuildSubrs( t );
	t->lenIV = tsi_T1GetParam( t, (unsigned char *)"/lenIV ", 4 );
	BuildMetricsEtc( t );
	return t;
}

void tsi_DeleteT1Class( T1Class *t )
{
	if ( t != NULL ) {

		Delete_GlyphClass( t->glyph );
		if ( t->decryptedData != t->dataInPtr ) {
			tsi_DeAllocMem( t->mem, t->decryptedData );
		}
		tsi_DeAllocMem( t->mem, t->charCode );
		tsi_DeAllocMem( t->mem, t->adobeCode );
		tsi_DeAllocMem( t->mem, t->charData );
		tsi_DeAllocMem( t->mem, t->subrsData );
		Delete_hmtxClass( t->hmtx );
		tsi_DeAllocMem( t->mem, t );
	}
}
