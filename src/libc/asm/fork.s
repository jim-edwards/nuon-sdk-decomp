; fork.s: VM Labs' C library fork system call stub.

	.import	_errno
	.export	_fork

	.segment	text

_fork:
	mv_s	#_errno,r1
{	mv_s	#11,r0
	rts
}
	st_s	r0,(r1)
	mv_s	#-1,r0
