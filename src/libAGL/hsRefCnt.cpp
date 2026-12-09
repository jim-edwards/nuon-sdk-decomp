// hsRefCnt: the reference counting mixin's out-of-line parts.

#include "hsRefCnt.h"
#include "hsExceptions.h"

hsRefCnt::~hsRefCnt()
{
}

void hsRefCnt::UnRef()
{
	hsThrowIfFalse(fRefCnt > 0);
	if (fRefCnt == 1)
		delete this;
	else
		fRefCnt -= 1;
}
