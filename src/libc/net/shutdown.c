/* shutdown: the BIOS's _NetShutdown. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
shutdown(int s, int how)
{
	return _NetShutdown(s, how, &errno);
}
