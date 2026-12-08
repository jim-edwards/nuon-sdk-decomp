/* profil and the timer interrupt's half of it (gcrt0 calls __do_profiling
   with the interrupted pc): a histogram of where the program spends its
   time, one counter per scale-th of the text from offset.

   Not byte for byte: SDK release 2's was compiled by a compiler none of
   ours matches (it saves rz in r10 and on the stack even in these leaf
   functions, and packs nothing), likely an older one. */

int *__profile_buffer;
int __profile_bufsize;
unsigned __profile_offset;
unsigned __profile_scale;

int
profil(char *buf, int bufsiz, int offset, int scale)
{
	__profile_buffer = (int *) buf;
	__profile_bufsize = bufsiz / 4;
	__profile_offset = offset;
	__profile_scale = scale;
	return 0;
}

void
__do_profiling(unsigned pc)
{
	unsigned i;

	i = ((pc - __profile_offset) * __profile_scale) >> 16;
	if (i < __profile_bufsize)
		__profile_buffer[i]++;
}
