; _udivsi3.s, as the May 2001 SDK's libgcc has it. That SDK's llama encoded
; dec rc0 together with an addr #0,rx (which leaves rx as it is); the
; later llama doesn't, so this source spells it out.

	.export	___umodsi3
	.export	__umodsi3
	.export	___udivsi3
	.export	__udivsi3

	.segment	text

___umodsi3:
__umodsi3:
	mv_s	#___udivsi3,r10
	ld_s	rz,r11
	jsr	(r10),nop
	st_s	r11,rz
	rts
	mv_s	r1,r0
	nop
___udivsi3:
__udivsi3:
	cmp	r0,r1

	.module	udiv
realwork:
{	bra	hi,simple,nop
	mv_s	#32,r2
	btst	#31,r0
}
	bra	ne,`L1_28,nop
	msb	r0,r2
`L1_28:
{	mv_s	#32,r3
	btst	#31,r1
}
	bra	ne,`L1_36,nop
	msb	r1,r3
`L1_36:
	sub	r3,r2
{	st_s	r2,rc0
	neg	r2
}
{	mv_s	#0,r3
	ls	>>r2,r1,r2
}
loop:
	cmp	r0,r2
{	bra	hi,dont_sub,nop
	asl	#1,r3
}
{	subm	r2,r0,r0
	or	#1,r3,r3
}
dont_sub:
{	bra	c0ne,loop
	addr	#0,rx
	dec	rc0
}
	lsr	#1,r2
	nop
	rts
	mv_s	r0,r1
	mv_s	r3,r0
simple:
	rts
	mv_s	r0,r1
	mv_s	#0,r0
