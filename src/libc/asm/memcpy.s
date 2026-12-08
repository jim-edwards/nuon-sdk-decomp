; memcpy.s: VM Labs' C library memcpy.

	.export	_memcpy

	.segment	text

_memcpy:
{	mv_s	r0,r11
	cmp	#16,r2
}
{	bra	lt,`L1_148,nop
	and	#3,r0,r3
}
	and	#3,r1,r5
	cmp	r3,r5
{	bra	ne,`L1_d0,nop
	and	#15,r0,r8
}
	and	#15,r1,r5
	cmp	r8,r5
	bra	ne,`L1_8c,nop
	cmp	#0,r8
{	bra	eq,`L1_58,nop
	sub	r8,#16,r8
}
	sub	r8,r2
	cmp	#0,r8
	bra	eq,`L1_58,nop
`L1_36:
{	ld_b	(r1),r4
	add	#1,r1
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r8
}
{	bra	ne,`L1_36
	eor	r4,r6
}
	eor	r6,<>r7,r5
{	st_s	r5,(r0)
	add	#1,r0
}
`L1_58:
{	mv_s	#16,r8
	cmp	#16,r2
}
{	bra	lt,`L1_be,nop
	cmp	#32,r2
	subm	r3,r3,r3
}
`L1_70:
{	ld_v	(r1),v1
	bra	gt,`L1_70
	cmp	#47,r2
	addm	r8,r1,r1
}
	subm	r8,r2,r2
{	st_v	v1,(r0)
	addm	r8,r0,r0
}
`L1_8c:
	cmp	#0,r3
{	bra	eq,`L1_be,nop
	sub	r3,#4,r3
}
	sub	r3,r2
	cmp	#0,r3
	bra	eq,`L1_be,nop
`L1_a0:
{	ld_b	(r1),r4
	add	#1,r1
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r3
}
{	bra	ne,`L1_a0
	eor	r4,r6
}
	eor	r6,<>r7,r5
{	st_s	r5,(r0)
	add	#1,r0
}
`L1_be:
	cmp	#4,r2
	bra	lt,`L1_148,nop
{	ld_s	(r1),r4
	bra	`L1_be
	add	#4,r1
}
	sub	#4,r2
{	st_s	r4,(r0)
	add	#4,r0
}
`L1_d0:
	cmp	#0,r3
{	bra	eq,`L1_104,nop
	sub	r3,#4,r3
}
	sub	r3,r2
	cmp	#0,r3
	bra	eq,`L1_104,nop
`L1_e4:
{	ld_b	(r1),r4
	add	#1,r1
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r3
}
{	bra	ne,`L1_e4
	eor	r4,r6
}
	eor	r6,<>r7,r5
{	st_s	r5,(r0)
	add	#1,r0
}
`L1_104:
{	mv_s	#16,r8
	cmp	#4,r2
}
{	bra	lt,`L1_148,nop
	mv_s	#24,r9
}
	mv_s	#1,r10
`L1_114:
{	ld_b	(r1),r4
	addm	r10,r1,r1
	sub	#4,r2
}
{	ld_b	(r1),r5
	add	#1,r1
}
{	ld_b	(r1),r6
	add	#1,r1
}
{	ld_b	(r1),r7
	addm	r10,r1,r1
	or	r5,>>#8,r4
}
	cmp	#4,r2
{	or	r6,>>r8,r4
	bra	ge,`L1_114
}
	or	r7,>>r9,r4
{	st_s	r4,(r0)
	add	#4,r0
}
`L1_148:
	cmp	#0,r2
	bra	eq,`L1_16c,nop
`L1_14e:
{	ld_b	(r1),r4
	add	#1,r1
}
{	ld_b	(r0),r6
	asl	#3,r0,r7
}
{	ld_s	(r0),r5
	sub	#1,r2
}
{	bra	ne,`L1_14e
	eor	r4,r6
}
	eor	r6,<>r7,r5
{	st_s	r5,(r0)
	add	#1,r0
}
`L1_16c:
	rts
	mv_s	r11,r0
	nop
