; _fixdfsi.s: VM Labs' libgcc double to int (__fixdfsi).

	.export	___fixdfsi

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

___fixdfsi:
	or	r0,r1,r2
	rts	eq,nop
	mv_s	r0,r4
	copy	r0,r3
	bits	#10,>>#20,r3
	sub	#1022,r3
	sub	#31,r3
	bra	mi,OK,nop
	bra	eq,OK,nop
	asl	#1,r4
	mv_s	#$7fffffff,r0
	rts
	addwc	#0,r0
	nop
OK:
	bits	#19,>>#0,r0
	or	#1,<>#12,r0
	asl	#10,r0
	lsr	#22,r1
	or	r1,r0
	cmp	#-32,r3
	bra	lt,toSmall
	neg	r3
	ls	>>r3,r0,r0
Done:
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
