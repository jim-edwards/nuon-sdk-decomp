// HLI: highlight information.

#include "dvd.h"

// Whether there is a highlight: its status field (2 bits at bit 14).
int HL_GI::IsValid()
{
	HLI_SS hli_ss;

	GetHLI_SS(hli_ss);
	return hli_ss.Status() != 0;
}
