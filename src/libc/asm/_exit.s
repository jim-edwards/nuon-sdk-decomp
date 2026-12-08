; _exit.s: VM Labs' C library _exit.

	.import	__BiosExit
	.export	__exit

	.segment	text

__exit:
	jmp	__BiosExit
	nop
	nop
