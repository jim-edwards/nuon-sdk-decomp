// DVDEntity: reading a bit field of a structure on the disc, and the
// indentation the structures' print functions use.

#include "dvd.h"

#define MAX_INDENT	32

static char gIndent[MAX_INDENT + 4] = "                                ";
static int gIndentAmt = MAX_INDENT;
static char *gIndentPtr = gIndent + MAX_INDENT;

char *Indentation()
{
	return gIndentPtr;
}

void IndentReset()
{
	gIndentAmt = MAX_INDENT;
	gIndentPtr = gIndent + MAX_INDENT;
}

void IndentMore()
{
	if (gIndentAmt > 0)
		gIndentAmt -= 4;
	gIndentPtr = gIndent + gIndentAmt;
}

void IndentLess()
{
	if (gIndentAmt < MAX_INDENT)
		gIndentAmt += 4;
	gIndentPtr = gIndent + gIndentAmt;
}

unsigned long DVD_Locator::BitField(unsigned long bitOffset,
				    unsigned long fieldWidth) const
{
	if (!IsValid())
		return 0;
	BitStream theBitStream(adr_);
	theBitStream.Skip(bitOffset);
	return theBitStream.GetBitField(fieldWidth);
}
