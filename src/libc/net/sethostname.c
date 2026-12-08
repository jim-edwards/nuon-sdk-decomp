/* sethostname: the BIOS's _NetSethostname. */

#include <errno.h>
#include "net.h"

int
sethostname(const char *name, int len)
{
	return _NetSethostname(name, len, &errno);
}
