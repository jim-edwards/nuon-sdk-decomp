; rand.s: libm3dl's rand, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.export	_mdSetRandSeed
	.export	_mdRand

	.module	RAND
MASK = $75bd924
IA = $41a7
IMSFT = $1f
IM = $7fffffff
NTAB = $20
	.module

	.segment	text

_mdSetRandSeed:
	eor	#$75bd924,r1,r2
{	mv_s	#$75bd924,r1
	and	#-2,<>#1,r2
}
{	bra	eq,`L1_22,nop
	cmp	#$7fffffff,r2
}
	bra	eq,`L1_22,nop
	mv_s	r2,r1
`L1_22:
	mv_s	#$41a7,r5
	mv_s	#8,r11
`L1_2a:
{	mv_s	r1,r4
	mul	r5,r1,>>#0,r1
}
	mul	r5,r4,>>#31,r4
	and	#-2,<>#1,r1
{	addm	r4,r1,r1
	sub	#1,r11
}
{	bra	ne,`L1_2a
	lsr	#31,r1,r6
}
	and	#-2,<>#1,r1
	add	r6,r1
{	mv_s	#32,r11
	add	#132,r0,r3
}
`L1_58:
{	mv_s	r1,r4
	mul	r5,r1,>>#0,r1
}
	mul	r5,r4,>>#31,r4
	and	#-2,<>#1,r1
	add	r4,r1
	lsr	#31,r1,r6
	sub	#1,r11
{	bra	ne,`L1_58
	and	#-2,<>#1,r1
}
	add	r6,r1
{	rts
	st_s	r1,(r3)
	sub	#4,r3
}
	st_s	r1,(r3)
	st_s	r1,(r0)
_mdRand:
	mv_s	#$41a7,r5
{	ld_s	(r0),r3
	add	#4,r0,r8
}
{	ld_s	(r8),r7
	add	#4,r8,r9
}
{	mul	r5,r3,>>#0,r3
	copy	r3,r4
}
{	mul	r5,r4,>>#31,r4
	lsr	#26,r7
}
	and	#-2,<>#1,r3
{	addm	r4,r3,r3
	add	r7,>>#-2,r9
}
{	ld_s	(r9),r10
	subm	r1,r2,r2
	lsr	#31,r3,r6
}
	and	#-2,<>#1,r3
{	rts
	st_s	r10,(r8)
	mul	r2,r10,>>#31,r10
	add	r6,r3
}
	st_s	r3,(r0)
{	st_s	r3,(r9)
	add	r10,r1,r0
}
