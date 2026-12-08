/* gethostname: the BIOS's _NetGethostname. */

#include <errno.h>
#include "net.h"

int
gethostname(char *name, int len)
{
	return _NetGethostname(name, len, &errno);
}
