; _mulsf3.s: VM Labs' libgcc float multiplication (__mulsf3).

	.export	___mulsf3

SIGNBIT = $1f
EXP_SHIFT = $17
EXP_MASK = $ff
HIDDEN = $17
MANT_MASK = $7fffff
MANT_PRECISION_SHIFT = 6
EXCESS = $7e
ZERO = 0
NORMALIZE_UP_MASK = $e0000000
NORMALIZE_DN_MASK = $1e
SIGNMASK = $80000000

	.segment	text

___mulsf3:
{	mv_s	#$80000000,r7
	add	#0,r0
}
{	rts	eq
	mv_s	#$80000000,r8
	add	#0,r1
}
	bra	ne,AorBnotZero
	and	r1,r8
{	mv_s	#255,r5
	rts
	and	r0,r7
}
	mv_s	#0,r0
AorBnotZero:
{	eor	r7,r8,r9
	mv_s	#23,r7
}
{	and	r0,>>r7,r5
	mv_s	#255,r6
}
{	and	r1,>>r7,r6
	mv_s	#$7fffff,r7
}
	and	r7,r0,r3
	and	r7,r1,r4
	or	#1,<>#9,r3
{	or	#1,<>#9,r4
	st_s	#16,acshift
}
{	mul	r3,r4,>>acshift,r0
	mv_s	#126,r10
}
	nop
	btst	#31,r0
{	bra	eq,round2
	sub	r10,r5,r10
	st_s	#0,acshift
}
	add	r6,r10
	bra	t,roundDone
	add	#128,r0
	lsr	#8,r0
round2:
	add	#64,r0
	lsr	#7,r0
	sub	#1,r10
roundDone:
	and	#-2,<>#9,r0
{	rts
	asl	#23,r10
}
	or	r10,r0
	or	r9,r0
