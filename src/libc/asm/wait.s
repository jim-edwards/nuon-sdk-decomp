; wait.s: VM Labs' C library wait system call stub.

	.import	_errno
	.export	_wait

	.segment	text

_wait:
	mv_s	#_errno,r1
{	mv_s	#10,r0
	rts
}
	st_s	r0,(r1)
	mv_s	#-1,r0
