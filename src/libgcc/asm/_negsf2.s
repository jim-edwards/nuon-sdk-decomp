; _negsf2.s: VM Labs' libgcc float negation (__negsf2).

	.export	___negsf2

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

___negsf2:
	add	#0,r0
{	rts	ne
	mv_s	#$80000000,r7
}
{	rts
	eor	r7,r0
}
	nop
	mv_s	#0,r0
