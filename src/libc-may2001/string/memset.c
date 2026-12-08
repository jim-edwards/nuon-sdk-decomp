/* memset as the May 2001 SDK's C library has it, newlib 1.7.0's: zero is
   stored a word at a time once aligned, anything else a byte at a time.
   (SDK release 2 has later newlib's, src/libc/string/memset.c.) */

#include <string.h>

#define STRIDE int

void *
memset(void *m, int c, size_t n)
{
	char *s = (char *) m;
	int count;
	STRIDE *ip;

	if (c == 0) {
		/* Store zero bytes up to an aligned boundary, then words. */
		count = (((int) s) & (sizeof(STRIDE) - 1));
		while (n != 0 && count > 0 && count != sizeof(STRIDE)) {
			*s++ = 0;
			count++;
			n--;
		}
		ip = (STRIDE *) s;
		while (n >= sizeof(STRIDE)) {
			*ip++ = 0;
			n -= sizeof(STRIDE);
		}
		s = (char *) ip;
	}
	while (n-- != 0)
		*s++ = (char) c;
	return m;
}
