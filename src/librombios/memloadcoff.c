/* _MemLoadCoff: with BIOS versions up to 1.0.3, a program loaded on the
   MPE that is running gets the caches set up and is started from here. */

#include <nuon/mpe.h>
#include <nuon/cache.h>
#include <nuon/video.h>

extern long _bios_version;
long _get_biosversion(void);
int _MemLoadCoffX(int mpe, void *coffbase, int runflags, void *extra);

/* The MPE this runs on. */
static int GetCurMPE(void);
__asm__ ("_GetCurMPE:\n"
	 "\tld_s configa,r0\n"
	 "\trts\n"
	 "\tbits #7,>>#8,r0\n"
	 "\tnop");

int
_MemLoadCoff(int mpe, void *coffbase, int runflags, void *extra)
{
	long version = _bios_version;
	int old;
	int entry;

	if (version == 0)
		version = _get_biosversion();
	old = (unsigned long) version <= 0x10003;
	if (old && mpe == GetCurMPE()) {
		entry = _MemLoadCoffX(mpe, coffbase, runflags & ~1, extra);
		if (entry == 0)
			return 0;
		_CacheConfig(-1, -1);
		if (runflags & 1) {
			_VidSync(-2);
			((void (*)(void)) entry)();
		}
		return entry;
	}
	return _MemLoadCoffX(mpe, coffbase, runflags, extra);
}
