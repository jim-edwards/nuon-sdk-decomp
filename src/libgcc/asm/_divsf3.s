; _divsf3.s: VM Labs' libgcc float division (__divsf3).

	.export	___divsf3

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

___divsf3:
	mv_s	#$80000000,r7
	and	r0,r7
	mv_s	#$80000000,r8
	and	r1,r8
	eor	r7,r8,r9
	add	#0,r1
	bra	ne,notNAN
	nop
	nop
	rts
	mv_s	#$7fffffff,r0
	or	r9,r0
notNAN:
	add	#0,r0
	rts	eq
	nop
	nop
	mv_s	#23,r7
	mv_s	#255,r5
	and	r0,>>r7,r5
	mv_s	#255,r6
	and	r1,>>r7,r6
	mv_s	#126,r10
	add	r5,r10
	sub	r6,r10
	mv_s	#$7fffff,r3
	and	r0,r3
	or	#1,<>#9,r3
	mv_s	#$7fffff,r4
	and	r1,r4
	or	#1,<>#9,r4
	cmp	r3,r4
	bra	le,mantOK
	nop
	nop
	asl	#1,r3
	sub	#1,r10
mantOK:
	mv_s	#$1000000,r7
	mv_s	#0,r8
subLoop:
	add	#0,r7
	bra	eq,subDone
	nop
	nop
	cmp	r3,r4
	bra	gt,noBitSet
	nop
	nop
	or	r7,r8
	sub	r4,r3
noBitSet:
	asl	#1,r3
	lsr	#1,r7
	bra	subLoop
	nop
	nop
subDone:
	add	#1,r8
	add	#1,r10
	lsr	#1,r8
	and	#-2,<>#9,r8
	asl	#23,r10
	copy	r8,r0
	or	r10,r0
	or	r9,r0
	rts
	nop
	nop
