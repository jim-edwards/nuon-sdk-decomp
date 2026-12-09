// HLI: highlight information.

#include "dvd.h"

// Whether there is a highlight: its status field (2 bits at bit 14).
int HL_GI::IsValid()
{
	DVD_Locator l;

	l.fPtr = DVD_Locator::IsValid() ? fPtr : 0;
	return (unsigned short) l.BitField(14, 2) != 0;
}
