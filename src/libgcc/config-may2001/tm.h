/* Target machine description of the NUON MPE, as far as libgcc2.c uses it,
   as the May 2001 SDK's libgcc was built: as ../config/tm.h, but without
   DWARF 2 unwinding. */

#define BITS_PER_UNIT 8
#define BITS_PER_WORD 32
#define UNITS_PER_WORD 4
#define POINTER_SIZE 32

#define CHAR_TYPE_SIZE 8
#define SHORT_TYPE_SIZE 16
#define INT_TYPE_SIZE 32
#define LONG_TYPE_SIZE 32
#define LONG_LONG_TYPE_SIZE 64
#define FLOAT_TYPE_SIZE 32
#define DOUBLE_TYPE_SIZE 64
#define LONG_DOUBLE_TYPE_SIZE 64

#define BITS_BIG_ENDIAN 0
#define BYTES_BIG_ENDIAN 1
#define WORDS_BIG_ENDIAN 1

/* mgcc links through collect2, which collects constructors. */
#define USE_COLLECT2

/* Exceptions unwind with setjmp and longjmp: no DWARF 2 frame
   information (frame.o is empty). */

/* r0-r31: the size of the unwinder's register tables (frame.o, _eh.o). */
#define FIRST_PSEUDO_REGISTER 32

/* The stack (r31) grows down. */
#define STACK_GROWS_DOWNWARD
