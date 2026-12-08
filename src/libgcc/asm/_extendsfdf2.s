; _extendsfdf2.s: VM Labs' libgcc float to double (__extendsfdf2).

	.export	___extendsfdf2

S_SIGNBIT = $1f
S_EXP_SHIFT = $17
S_EXP_MASK = $ff
S_HIDDEN = $17
S_MANT_MASK = $7fffff
S_MANT_PRECISION_SHIFT = 6
S_EXCESS = $7e
SIGNBIT = $1f
EXP_SHIFT = $14
EXP_MASK = $7ff
HIDDEN = $14
MANT_MASK = $fffff
MANT_PRECISION_SHIFT = 9
EXCESS = $3fe
ZERO = 0
NORMALIZE_UP_MASK = $e0000000
NORMALIZE_DN_MASK = $1e
SIGNMASK = $80000000

	.segment	text

___extendsfdf2:
	cmp	#0,r0
	bra	ne,notZero
	nop
	rts
	copy	r0,r1
	nop
notZero:
{	mv_s	#$80000000,r4
	copy	r0,r2
}
	and	r4,r0
{	mv_s	#255,r4
	copy	r2,r3
}
	lsr	#23,r3
	and	r4,r3
	sub	#126,r3
	add	#1022,r3
	asl	#20,r3
	or	r3,r0
	bits	#22,>>#0,r2
	or	r2,>>#3,r0
	rts
	asl	#29,r2
	copy	r2,r1
