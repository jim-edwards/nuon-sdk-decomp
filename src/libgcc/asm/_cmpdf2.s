; _cmpdf2.s: VM Labs' libgcc double comparison (__cmpdf2).

	.export	___cmpdf2
	.export	___eqdf2
	.export	___ltdf2
	.export	___gtdf2
	.export	___nedf2
	.export	___ledf2
	.export	___gedf2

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

___cmpdf2:
___eqdf2:
___ltdf2:
___gtdf2:
___nedf2:
___ledf2:
___gedf2:
	mv_s	#$80000000,r4
	and	r0,r4
	and	r2,r4
	bra	eq,NotBothNegative,nop
	eor	r4,r0
	eor	r4,r2
	cmp	r0,r2
	bra	eq,HighEqual1
	nop
	bra	lt,AlowerB
BlowerA:
	rts
	mv_s	#1,r0
	nop
AlowerB:
	rts
	mv_s	#-1,r0
	nop
HighEqual1:
	cmp	r1,r3
	bra	eq,LowEqual
	nop
	bra	cs,AlowerB
	nop
	bra	t,BlowerA
LowEqual:
	rts
	mv_s	#0,r0
	nop
NotBothNegative:
	cmp	r0,r2
	bra	eq,HighEqual
	nop
	bra	gt,AlowerB
	nop
	bra	t,BlowerA
HighEqual:
	cmp	r1,r3
	bra	eq,LowEqual
	nop
	bra	hi,AlowerB
	nop
	bra	t,BlowerA
	nop
