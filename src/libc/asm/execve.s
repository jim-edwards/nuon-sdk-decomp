; execve.s: VM Labs' C library execve system call stub.

	.import	_errno
	.export	_execve

	.segment	text

_execve:
	mv_s	#_errno,r1
{	mv_s	#12,r0
	rts
}
	st_s	r0,(r1)
	mv_s	#-1,r0
