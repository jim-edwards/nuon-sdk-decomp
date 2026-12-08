; _negdf2.s: VM Labs' libgcc double negation (__negdf2).

	.export	___negdf2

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

___negdf2:
	or	r0,r1,r2
	rts	eq
	nop
	rts
	mv_s	#$80000000,r2
	eor	r2,r0
