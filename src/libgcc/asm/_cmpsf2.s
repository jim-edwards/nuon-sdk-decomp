; _cmpsf2.s: VM Labs' libgcc float comparison (__cmpsf2).

	.export	___cmpsf2
	.export	___eqsf2
	.export	___ltsf2
	.export	___gtsf2
	.export	___nesf2
	.export	___lesf2
	.export	___gesf2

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

___cmpsf2:
___eqsf2:
___ltsf2:
___gtsf2:
___nesf2:
___lesf2:
___gesf2:
	btst	#31,r0
{	bra	eq,AisNotNeg_csf
	btst	#31,r1
}
	bra	eq,AisNotNeg_csf
	nop
	mv_s	#$80000000,r7
	eor	r7,r0
	eor	r7,r1
{	mv_s	r1,r0
	copy	r0,r1
}
AisNotNeg_csf:
	sub	r1,r0
	rts	gt
{	mv_s	#1,r0
	rts	lt
}
	nop
{	mv_s	#-1,r0
	rts
}
	mv_s	#0,r0
	nop
