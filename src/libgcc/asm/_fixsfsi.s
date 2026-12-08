; _fixsfsi.s: VM Labs' libgcc float to int (__fixsfsi).

	.export	___fixsfsi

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

___fixsfsi:
	cmp	#0,r0
	rts	eq,nop
{	mv_s	r0,r4
	copy	r0,r3
}
	bits	#7,>>#23,r3
	sub	#157,r3
	bra	mi,OK,nop
	bra	eq,OK,nop
	asl	#1,r4
	mv_s	#$7fffffff,r0
	rts
	addwc	#0,r0
	nop
OK:
	bits	#22,>>#0,r0
	or	#1,<>#9,r0
	cmp	#-32,r3
{	bra	lt,toSmall
	asl	#7,r0
}
	neg	r3
	ls	>>r3,r0,r0
	btst	#31,r4
	bra	eq,notNeg,nop
	neg	r0
notNeg:
	rts
	nop
	nop
toSmall:
	rts
	sub	r0,r0
	nop
