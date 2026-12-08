; _truncdfsf2.s: VM Labs' libgcc double to float (__truncdfsf2).

	.export	___truncdfsf2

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

___truncdfsf2:
	or	r0,r1,r4
	rts	eq,nop
	copy	r0,r3
	bits	#10,>>#20,r3
	sub	#1022,r3
	add	#126,r3
	asl	#23,r3
	copy	r0,r2
	asl	#3,r2
	bits	#22,>>#0,r2
	lsr	#29,r1
	or	r1,r2
	mv_s	#$80000000,r4
	and	r4,r0
	rts
	or	r2,r0
	or	r3,r0
