/* Target ("cross host") description of the NUON MPE for code built to run
   on it, such as libgcc2.c. VM Labs' own config files for their gcc 2.95.3
   port were never released; this is reconstructed from what the compiler
   does. */

#define HOST_BITS_PER_CHAR 8
#define HOST_BITS_PER_SHORT 16
#define HOST_BITS_PER_INT 32
#define HOST_BITS_PER_LONG 32
#define HOST_BITS_PER_LONGLONG 64

#define HOST_WORDS_BIG_ENDIAN

#include "tm.h"
