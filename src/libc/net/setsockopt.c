/* setsockopt: the BIOS's _NetSetsockopt. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
setsockopt(int s, int level, int opt, const void *oval, int olen)
{
	return _NetSetsockopt(s, level, opt, oval, olen, &errno);
}
