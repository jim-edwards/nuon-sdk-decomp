/* The cache configuration programs start with (both caches on, as the
   BIOS sets them up), in the MPE's data RAM. */

long __icachectl __attribute__ ((section ("dtram"))) = 0x201;
long __dcachectl __attribute__ ((section ("dtram"))) = 0x201;
