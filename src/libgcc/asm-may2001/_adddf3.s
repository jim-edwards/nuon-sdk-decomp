; _adddf3.s, as the May 2001 SDK's libgcc has it. That SDK's llama encoded
; dec rc0 together with an addr #0,rx (which leaves rx as it is); the
; later llama doesn't, so this source spells it out.

	.export	___adddf3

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

___adddf3:
	sub	#16,r31
	st_v	v3,(r31)
{	mv_s	#$7ff,r8
	or	r0,r1,r11
}
{	bra	ne,AnotZero
	mv_s	#0,r13
}
	mv_s	#20,r10
{	and	r0,>>r10,r8
	mv_s	#$7ff,r9
}
{	bra	t,Return
	mv_s	r2,r0
	copy	r3,r1
}
AnotZero:
	or	r2,r3,r11
{	bra	ne,BnotZero
	and	r2,>>r10,r9
	mv_s	#$fffff,r10
}
{	and	r10,r0,r4
	mv_s	r1,r5
}
{	and	r10,r2,r6
	mv_s	r3,r7
}
	bra	t,Return
BnotZero:
	or	#1,<>#12,r4
	st_s	#9,rc0
s1:
	asl	#1,r4
	asl	#1,r5
{	addwc	#0,r4
	addr	#0,rx
	dec	rc0
}
	bra	c0ne,s1
	nop
	nop
	btst	#31,r0
	bra	eq,aIsNotNeg
	nop
	nop
	eor	#-1,r4
	eor	#-1,r5
	add	#1,r5
	addwc	#0,r4
aIsNotNeg:
	or	#1,<>#12,r6
	st_s	#9,rc0
s2:
	asl	#1,r6
	asl	#1,r7
{	addwc	#0,r6
	addr	#0,rx
	dec	rc0
}
	bra	c0ne,s2
	nop
	nop
	btst	#31,r2
	bra	eq,bIsNotNeg
	nop
	nop
	eor	#-1,r6
	eor	#-1,r7
	add	#1,r7
	addwc	#0,r6
bIsNotNeg:
	sub	r9,r8,r12
	bra	eq,AgtB
	nop
	bra	le,BgtA
	nop
	nop
loop1:
	asr	#1,r6
	bra	cc,noCarry5
	lsr	#1,r7
	nop
	or	#1,<>#1,r7
noCarry5:
	sub	#1,r12
	bra	ne,loop1
	nop
	nop
	bra	t,AgtB
	nop
	nop
BgtA:
	sub	r8,r9,r12
loop2:
	asr	#1,r4
	bra	cc,noCarry6
	lsr	#1,r5
	nop
	or	#1,<>#1,r5
noCarry6:
	sub	#1,r12
	bra	ne,loop2
	nop
	nop
	mv_s	r9,r8
AgtB:
Equal:
	add	r7,r5
	addwc	r6,r4,r4
	bra	pl,pos
	mv_s	#$e0000000,r10
	nop
	or	#1,<>#1,r13
	eor	#-1,r4
	eor	#-1,r5
	add	#1,r5
	addwc	#0,r4
	bra	NormUp,nop
pos:
	or	r5,r4,r11
	bra	eq,Return
	mv_s	#0,r0
	copy	r0,r1
NormUp:
	and	r10,r4,r11
	bra	ne,NormDn,nop
	asl	#1,r4
	asl	#1,r5
	addwc	#0,r4
	bra	t,NormUp
	sub	#1,r8
	nop
NormDn:
	btst	#30,r4
	bra	eq,NormDone,nop
	lsr	#1,r4
	bra	cc,noCarry9
	lsr	#1,r5
	nop
	or	#1,<>#1,r5
noCarry9:
	add	#1,r8
NormDone:
	st_s	#9,rc0
st3:
	lsr	#1,r4
	bra	cc,noCarry10
{	addr	#0,rx
	dec	rc0
	lsr	#1,r5
}
	nop
	or	#1,<>#1,r5
noCarry10:
	bra	c0ne,st3
	nop
	nop
	and	#-2,<>#12,r4
	asl	#20,r8
	or	r8,r4
	mv_s	r4,r0
{	mv_s	r5,r1
	or	r13,r0
}
Return:
	rts
	ld_v	(r31),v3
	add	#16,r31
