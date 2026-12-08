/* perror: VM Labs' is one fprintf. */

#include <stdio.h>
#include <string.h>
#include <errno.h>

void
perror(const char *s)
{
	fprintf(stderr, "%s: %s\n", s, strerror(errno));
}
