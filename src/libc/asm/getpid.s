; getpid.s: VM Labs' C library getpid system call stub.

	.export	_getpid

	.segment	text

_getpid:
	rts
	mv_s	#1,r0
	nop
