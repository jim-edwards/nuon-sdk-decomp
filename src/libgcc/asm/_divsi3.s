; _divsi3.s: VM Labs' libgcc signed 32-bit division and remainder (__divsi3, __modsi3).

	.import	__udivsi3
	.export	___modsi3
	.export	__modsi3
	.export	___divsi3
	.export	__divsi3

	.segment	text

___modsi3:
__modsi3:
	ld_s	rz,r11
	jsr	___divsi3,nop
{	jmp	(r11),nop
	mv_s	r1,r0
}
___divsi3:
__divsi3:
	abs	r0
	bra	cc,`L1_1c
	mv_s	#1,r6
	mv_s	#1,r7
	neg	r6
`L1_1c:
	abs	r1
	bra	cc,`L1_2a
	ld_s	rz,r5
	nop
	neg	r7
`L1_2a:
	jsr	__udivsi3
	mul	r6,r7,>>acshift,r7
	nop
{	jmp	(r5)
	mul	r7,r0,>>acshift,r0
}
	mul	r6,r1,>>acshift,r1
	nop
