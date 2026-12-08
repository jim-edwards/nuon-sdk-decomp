/* _CacheConfig: BIOS versions up to 1.0.3 have no _CacheConfigX that keeps
   a cache's setting for -1; for them the current setting is read here. */

#include <nuon/cache.h>

extern long _bios_version;
long _get_biosversion(void);
void _CacheConfigX(unsigned int dcachectl, unsigned int icachectl);

/* The caches' current settings. */
static unsigned int get_icachectl(void);
static unsigned int get_dcachectl(void);
__asm__ ("_get_icachectl:\n"
	 "\tld_s icachectl,r0\n"
	 "\trts\n"
	 "\tbits #11,>>#0,r0\n"
	 "\tnop\n"
	 "_get_dcachectl:\n"
	 "\tld_s dcachectl,r0\n"
	 "\trts\n"
	 "\tbits #11,>>#0,r0\n"
	 "\tnop");

void
_CacheConfig(unsigned int dcachectl, unsigned int icachectl)
{
	long version = _bios_version;
	int old;

	if (version == 0)
		version = _get_biosversion();
	old = (unsigned long) version <= 0x10003;
	if (old) {
		if (dcachectl == -1)
			dcachectl = get_dcachectl();
		if (icachectl == -1)
			icachectl = get_icachectl();
	}
	_CacheConfigX(dcachectl, icachectl);
}
