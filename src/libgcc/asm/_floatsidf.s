; _floatsidf.s: VM Labs' libgcc int to double (__floatsidf).

	.export	___floatsidf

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

___floatsidf:
	copy	r0,r2
	mv_s	#0,r0
	copy	r0,r1
	mv_s	#$41e,r3
	cmp	#0,r2
	rts	eq,nop
	bra	pl,notNeg
	cmp	#$80000000,r2
	bra	ne,OK,nop
	rts
	mv_s	#$c1e00000,r0
	nop
OK:
	neg	r2
	or	#1,<>#1,r0
notNeg:
	mv_s	#$1000000,r4
Loop1:
	cmp	r2,r4
	bra	lt,Done1,nop
	bra	t,Loop1
	asl	#4,r2
	sub	#4,r3
Done1:
Loop2:
	btst	#31,r2
	bra	ne,Done2,nop
	bra	t,Done1
	asl	#1,r2
	sub	#1,r3
Done2:
	or	r2,>>#11,r0
	and	#-2,<>#12,r0
	asl	#20,r3
	or	r3,r0
	rts
	asl	#21,r2
	or	r2,r1
