/* gmon.h: the profiler's data structures and constants, as BSD's gmon.h
   had them (written from libc's gmon.o, whose debugging information
   holds the structures). */

struct phdr {
	char		*lpc;
	char		*hpc;
	unsigned int	ncnt;
};

	/* each histogram counter covers HISTFRACTION * sizeof (HISTCOUNTER)
	   bytes of text, as profil2.c's counters do */
#define HISTCOUNTER	int
#define HISTFRACTION	2

	/* one froms entry per HASHFRACTION * sizeof (*froms) bytes of text;
	   room for ARCDENSITY arcs per 100 bytes of text, but at least
	   MINARCS */
#define HASHFRACTION	1
#define ARCDENSITY	2
#define MINARCS		50

struct tostruct {
	char		*selfpc;
	int		count;
	unsigned short	link;
};

	/* an arc as gmon.out stores it */
struct rawarc {
	int	raw_frompc;
	int	raw_selfpc;
	int	raw_count;
};

#define ROUNDDOWN(x, y)	(((x) / (y)) * (y))
#define ROUNDUP(x, y)	((((x) + (y) - 1) / (y)) * (y))
