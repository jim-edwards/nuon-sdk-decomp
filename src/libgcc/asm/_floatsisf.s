; _floatsisf.s: VM Labs' libgcc int to float (__floatsisf).

	.export	___floatsisf

S_SIGNBIT = $1f
S_EXP_SHIFT = $17
S_EXP_MASK = $ff
S_HIDDEN = $17
S_MANT_MASK = $7fffff
S_MANT_PRECISION_SHIFT = 6
S_EXCESS = $7e
SIGNMASK = $80000000

	.segment	text

___floatsisf:
	copy	r0,r2
	mv_s	#0,r0
	mv_s	#157,r3
	cmp	#0,r2
	rts	eq,nop
	bra	pl,notNeg,nop
	cmp	#$80000000,r2
	bra	ne,OK,nop
	rts
	mv_s	#$cf000000,r0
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
	btst	#30,r2
	bra	ne,Done2,nop
	bra	t,Done1
	asl	#1,r2
	sub	#1,r3
Done2:
	add	#8,r2
	or	r2,>>#7,r0
	and	#-2,<>#9,r0
	rts
	asl	#23,r3
	or	r3,r0
