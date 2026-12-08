; memmove.s: VM Labs' C library memmove.

	.import	_memcpy
	.export	_memmove

	.segment	text

_memmove:
{	addm	r2,r1,r3
	cmp	r1,r0
}
{	jmp	ls,_memcpy,nop
	cmp	#16,r2
}
{	bra	lt,`L1_11a,nop
	addm	r2,r1,r1
	add	r2,r0
}
	and	#3,r0,r3
	and	#3,r1,r5
	cmp	r3,r5
{	bra	ne,`L1_b0,nop
	and	#15,r0,r8
}
	and	#15,r1,r5
	cmp	r8,r5
	bra	ne,`L1_78,nop
	cmp	#0,r8
	sub	r8,r2
	cmp	#0,r8
	bra	eq,`L1_62,nop
`L1_44:
	sub	#1,r1
{	ld_b	(r1),r4
	sub	#1,r0
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r8
}
{	bra	ne,`L1_44
	eor	r4,r6
}
	eor	r6,<>r7,r5
	st_s	r5,(r0)
`L1_62:
	cmp	#16,r2
	bra	lt,`L1_9e,nop
	sub	#16,r1
{	bra	`L1_62
	ld_v	(r1),v1
}
	sub	#16,r0
{	st_v	v1,(r0)
	sub	#16,r2
}
`L1_78:
	sub	r3,r2
	cmp	#0,r3
	bra	eq,`L1_9e,nop
`L1_80:
	sub	#1,r1
{	ld_b	(r1),r4
	sub	#1,r0
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r3
}
{	bra	ne,`L1_80
	eor	r4,r6
}
	eor	r6,<>r7,r5
	st_s	r5,(r0)
`L1_9e:
	cmp	#4,r2
	bra	lt,`L1_11a,nop
	sub	#4,r1
{	ld_s	(r1),r4
	bra	`L1_9e
	sub	#4,r0
}
	sub	#4,r2
	st_s	r4,(r0)
`L1_b0:
	sub	r3,r2
	cmp	#0,r3
	bra	eq,`L1_d6,nop
`L1_b8:
	sub	#1,r1
{	ld_b	(r1),r4
	sub	#1,r0
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r3
}
{	bra	ne,`L1_b8
	eor	r4,r6
}
	eor	r6,<>r7,r5
	st_s	r5,(r0)
`L1_d6:
	cmp	#4,r2
{	bra	lt,`L1_11a,nop
	mv_s	#4,r10
}
`L1_de:
	sub	#1,r1
{	ld_b	(r1),r4
	subm	r10,r2,r2
	sub	#1,r1
}
{	ld_b	(r1),r5
	sub	#1,r1
}
{	ld_b	(r1),r6
	sub	#1,r1
}
{	ld_b	(r1),r7
	subm	r10,r0,r0
	or	r4,>>#8,r5
}
	cmp	#4,r2
{	or	r5,>>#8,r6
	bra	ge,`L1_de
}
	or	r6,>>#8,r7
	st_s	r7,(r0)
`L1_11a:
	cmp	#0,r2
	bra	eq,`L1_13e,nop
`L1_120:
	sub	#1,r1
{	ld_b	(r1),r4
	sub	#1,r0
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r2
}
{	bra	ne,`L1_120
	eor	r4,r6
}
	eor	r6,<>r7,r5
	st_s	r5,(r0)
`L1_13e:
	rts
	nop
	nop
