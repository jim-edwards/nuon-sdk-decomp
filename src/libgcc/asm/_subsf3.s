; _subsf3.s: VM Labs' libgcc float subtraction (__subsf3).

	.import	___addsf3
	.export	___subsf3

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

___subsf3:
	cmp	#0,r1
	rts	eq,nop
	cmp	#0,r0
{	mv_s	#$80000000,r2
	bra	eq,AIsZero_ssf,nop
}
{	mv_s	#___addsf3,r3
	eor	r2,r1
}
	jmp	(r3),nop
AIsZero_ssf:
	rts
	eor	r2,r1,r0
	nop
