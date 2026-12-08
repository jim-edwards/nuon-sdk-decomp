; setjmp.s: VM Labs' C library setjmp and longjmp.

	.export	_setjmp
	.export	_longjmp

	.segment	text

_setjmp:
{	st_s	r12,(r0)
	add	#4,r0
}
{	st_s	r13,(r0)
	add	#4,r0
}
{	st_s	r14,(r0)
	add	#4,r0
}
{	st_s	r15,(r0)
	add	#4,r0
}
{	st_s	r16,(r0)
	add	#4,r0
}
{	st_s	r17,(r0)
	add	#4,r0
}
{	st_s	r18,(r0)
	add	#4,r0
}
{	st_s	r19,(r0)
	add	#4,r0
}
{	st_s	r20,(r0)
	add	#4,r0
}
{	st_s	r21,(r0)
	add	#4,r0
}
{	st_s	r22,(r0)
	add	#4,r0
}
{	st_s	r23,(r0)
	add	#4,r0
}
{	st_s	r24,(r0)
	add	#4,r0
}
{	st_s	r25,(r0)
	add	#4,r0
}
{	st_s	r26,(r0)
	add	#4,r0
}
{	st_s	r27,(r0)
	add	#4,r0
}
{	st_s	r28,(r0)
	add	#4,r0
}
{	st_s	r29,(r0)
	add	#4,r0
}
	st_s	r30,(r0)
{	ld_s	rz,r1
	add	#4,r0
}
{	rts
	st_s	r31,(r0)
	add	#4,r0
}
	st_s	r1,(r0)
	mv_s	#0,r0
_longjmp:
	cmp	#0,r1
	bra	ne,skip,nop
	mv_s	#1,r1
skip:
{	ld_s	(r0),r12
	add	#4,r0
}
{	ld_s	(r0),r13
	add	#4,r0
}
{	ld_s	(r0),r14
	add	#4,r0
}
{	ld_s	(r0),r15
	add	#4,r0
}
{	ld_s	(r0),r16
	add	#4,r0
}
{	ld_s	(r0),r17
	add	#4,r0
}
{	ld_s	(r0),r18
	add	#4,r0
}
{	ld_s	(r0),r19
	add	#4,r0
}
{	ld_s	(r0),r20
	add	#4,r0
}
{	ld_s	(r0),r21
	add	#4,r0
}
{	ld_s	(r0),r22
	add	#4,r0
}
{	ld_s	(r0),r23
	add	#4,r0
}
{	ld_s	(r0),r24
	add	#4,r0
}
{	ld_s	(r0),r25
	add	#4,r0
}
{	ld_s	(r0),r26
	add	#4,r0
}
{	ld_s	(r0),r27
	add	#4,r0
}
{	ld_s	(r0),r28
	add	#4,r0
}
{	ld_s	(r0),r29
	add	#4,r0
}
{	ld_s	(r0),r30
	add	#4,r0
}
{	ld_s	(r0),r31
	add	#4,r0
}
	ld_s	(r0),r2
	nop
	st_s	r2,rz
{	rts	nop
	mv_s	r1,r0
}
