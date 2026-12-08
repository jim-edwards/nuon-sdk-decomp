; _subdf3.s: VM Labs' libgcc double subtraction (__subdf3).

	.import	___adddf3
	.export	___subdf3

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

___subdf3:
	or	r2,r3,r4
	rts	eq,nop
	or	r0,r1,r4
	bra	ne,AnotZero
	mv_s	#$80000000,r4
	eor	r4,r2
	rts
	mv_s	r3,r1
	mv_s	r2,r0
AnotZero:
	mv_s	#___adddf3,r4
	jmp	(r4)
	nop
	nop
