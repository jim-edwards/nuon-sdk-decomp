/* memset: VM Labs used the word-at-a-time memset of later newlib
   releases, not 1.7.0's byte loop. */

#include <string.h>

#define LBLOCKSIZE	(sizeof(long))
#define UNALIGNED(X)	((long) X & (LBLOCKSIZE - 1))
#define TOO_SMALL(LEN)	((LEN) < LBLOCKSIZE)

void *
memset(void *m, int c, size_t n)
{
	char *s = (char *) m;
	unsigned long buffer;
	unsigned long *aligned_addr;

	if (!TOO_SMALL(n) && !UNALIGNED(m)) {
		/* n is large and m is word-aligned. */
		aligned_addr = (unsigned long *) m;

		/* Store c into each byte of buffer to set whole words. */
		c &= 0xff;
		buffer = (c << 8) | c;
		buffer |= (buffer << 16);

		while (n >= LBLOCKSIZE * 4) {
			*aligned_addr++ = buffer;
			*aligned_addr++ = buffer;
			*aligned_addr++ = buffer;
			*aligned_addr++ = buffer;
			n -= 4 * LBLOCKSIZE;
		}
		while (n >= LBLOCKSIZE) {
			*aligned_addr++ = buffer;
			n -= LBLOCKSIZE;
		}
		/* Pick up the remainder a byte at a time. */
		s = (char *) aligned_addr;
	}
	while (n--)
		*s++ = (char) c;
	return m;
}
