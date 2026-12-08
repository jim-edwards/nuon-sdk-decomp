; math.s: libm3dl's math, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	RSqrtLUT
	.import	_RecipLUTData
	.export	_mdFastArctan2
	.export	_mdGetPosCurve3D
	.export	_mdGetPosTangentCurve3D
	.export	_mdNearestPointOnCurveSegment
	.export	_mdQuatLerp
	.export	_mdQuatNormal
	.export	_mdQuatDotProduct
	.export	_mdQuatDotProductSFT
	.export	_mdQuat2Matrix
	.export	_mdMatrix2Quat

tmsft = $1c
qtsft = $18
vecsft = $10
IndexBits = 7
iPrec = $1d
sizeofScalar = 2

	.module	MATH
CNFOSIZE = $40
	.module

	.segment	text

_mdFastArctan2:
{	subm	r3,r3,r3
	mv_s	r0,r2
	abs	r1
}
{	addwc	r3,r3,r3
	mv_s	#0,r4
}
	abs	r2
	addwc	r4,r4,r4
	eor	r3,r4,r0
{	bra	eq,`L1_26
	eor	r0,r3
}
	or	r3,>>#-1,r0
	add	r0,r0
{	mv_s	r1,r2
	copy	r2,r1
}
`L1_26:
	sub	r2,r1,r5
{	mv_s	#0,r3
	abs	r5
}
{	bra	cc,`L1_4a
	addwc	r3,r0,r0
}
{	mv_s	#1,r3
	asl	#13,r0
}
	asl	#13,r3
{	mv_s	r2,r1
	sub	r1,#0,r2
	addm	r3,r0,r0
}
`L1_4a:
{	mv_s	r2,r3
	msb	r1,r4
}
{	mul	r3,r3,>>#15,r3
	sub	#9,r4,r5
}
{	as	>>r5,r1,r6
	mv_s	#$10000,r8
}
{	rts	eq,nop
	subm	r3,r8,r8
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
	mul	r2,r8,>>#16,r8
	mul	r6,r1,>>r4,r1
{	mv_s	#$4e00,r9
	add	#16,r4
}
{	sub	r1,#$40000000,r1
	mul	r9,r8,>>#16,r8
}
	mul	r6,r1,>>#29,r1
	add	r8,r2
{	rts
	mul	r1,r2,>>r4,r2
}
	nop
	add	r2,r0
_mdGetPosCurve3D:
{	mv_s	#16,r7
	add	#12,r0,r4
}
{	ld_s	(r4),r4
	addm	r7,r0,r0
	abs	r1
}
{	bits	#29,>>#0,r1
	subm	r7,r31,r11
}
	ls	>>r4,r1,r8
{	bits	#29,>>#0,r8
	mv_s	#30,r5
}
{	addm	r4,r5,r5
	mv_s	r8,r10
	cmp	#$40000000,r1
}
{	bra	eq,C3DPosOne
	ls	>>r5,r1,r1
	mul	r8,r10,>>#30,r10
	mv_s	#64,r7
}
{	mul	r7,r1,>>#0,r1
	mv_s	#1,r6
	and	#-16,r11,r11
}
{	st_v	v3,(r11)
	ls	>>r4,r6,r6
}
{	mv_s	r10,r9
	mul	r8,r10,>>#30,r10
	add	r1,r0
}
{	ld_v	(r0),v1
	add	#16,r0
}
{	ld_v	(r0),v3
	add	#16,r0
}
{	mul	r8,r5,>>#30,r5
	add	#4,r2,r1
}
	mul	r9,r6,>>#30,r6
{	mul	r10,r7,>>#30,r7
	add	r5,r4
}
{	mul	r8,r13,>>#30,r13
	add	r6,r4
}
{	mul	r9,r14,>>#30,r14
	add	r7,r4,r3
	ld_v	(r0),v1
}
{	mul	r10,r15,>>#30,r15
	add	r13,r12
}
{	st_s	r3,(r2)
	mul	r8,r5,>>#30,r5
	add	r14,r12
}
{	mul	r9,r6,>>#30,r6
	add	r15,r12
}
{	st_s	r12,(r1)
	mul	r10,r7,>>#30,r7
	add	r5,r4
}
{	rts
	ld_v	(r11),v3
	add	r6,r4
}
{	addm	r7,r4,r4
	add	#4,r1
}
	st_s	r4,(r1)

	.module	MATH
C3DPosOne:
	sub	#1,r6
	mul	r7,r6,>>#0,r6
	add	#48,r0
	add	r6,r0
	ld_v	(r0),v2
	nop
{	rts
	st_s	r8,(r2)
	add	#4,r2
}
{	st_s	r9,(r2)
	add	#4,r2
}
	st_s	r10,(r2)
_mdGetPosTangentCurve3D:
{	mv_s	#16,r7
	add	#12,r0,r4
}
{	ld_s	(r4),r4
	addm	r7,r0,r0
	abs	r1
}
{	bits	#29,>>#0,r1
	subm	r7,r31,r11
}
	ls	>>r4,r1,r8
{	bits	#29,>>#0,r8
	mv_s	#30,r5
}
{	addm	r4,r5,r5
	mv_s	r8,r10
	cmp	#$40000000,r1
}
{	bra	eq,C3DPosTangentOne
	ls	>>r5,r1,r1
	mul	r8,r10,>>#30,r10
	mv_s	#64,r7
}
{	mul	r7,r1,>>#0,r1
	mv_s	#1,r6
	and	#-16,r11,r11
}
{	st_v	v3,(r11)
	ls	>>r4,r6,r6
}
{	mv_s	r10,r9
	mul	r8,r10,>>#30,r10
	add	r1,r0
}
{	ld_v	(r0),v1
	add	#16,r0
}
{	ld_v	(r0),v3
	add	#16,r0
}
	mul	r8,r5,>>#30,r5
	mul	r9,r6,>>#30,r6
{	mul	r10,r7,>>#30,r7
	add	r5,r4
}
{	mul	r8,r13,>>#30,r13
	add	r6,r4
}
{	mul	r9,r14,>>#30,r14
	add	r7,r4,r1
	ld_v	(r0),v1
}
{	mul	r10,r15,>>#30,r15
	add	r13,r12
}
{	st_s	r1,(r2)
	mul	r8,r5,>>#30,r5
	add	r14,r12
}
{	mul	#2,r8,>>#2,r8
	sub	#32,r0
}
{	mul	r9,r6,>>#30,r6
	add	r15,r12,r1
	ld_v	(r0),v3
}
{	mul	r10,r7,>>#30,r7
	add	#4,r2
}
{	st_s	r1,(r2)
	add	r5,r4
}
{	addm	r7,r6,r6
	add	#16,r0
}
{	ld_v	(r0),v1
	add	r6,r4,r1
	mul	#3,r9,>>#2,r9
}
{	mul	r8,r14,>>#28,r14
	add	#4,r2
}
{	st_s	r1,(r2)
	mul	r9,r15,>>#28,r15
	add	#16,r0
}
{	mv_s	r3,r4
	mul	r8,r6,>>#28,r6
	add	r14,r13
}
{	mul	r9,r7,>>#28,r7
	add	r15,r13,r10
	ld_v	(r0),v0
}
	add	r6,r5
{	st_s	r10,(r4)
	mul	r2,r8,>>#28,r8
	add	#4,r4
}
{	ld_v	(r11),v3
	mul	r3,r9,>>#28,r9
	add	r7,r5
}
{	rts
	add	r1,r8
}
{	addm	r9,r8,r8
	st_s	r5,(r4)
	add	#4,r4
}
	st_s	r8,(r4)
C3DPosTangentOne:
	sub	#1,r6
	mul	r7,r6,>>#0,r6
	mv_s	#4,r1
	add	r6,r0
{	ld_v	(r0),v1
	add	#16,r0
}
{	ld_v	(r0),v2
	add	#16,r0
}
{	mul	#3,r7,>>#0,r7
	add	r7,r4
}
	add	r5,r4
{	addm	r6,r4,r4
	add	r6,>>#-1,r5
}
{	st_s	r4,(r2)
	mul	#3,r11,>>#0,r11
	add	r11,r8
}
	add	r7,r5
{	st_s	r5,(r3)
	addm	r1,r3,r3
	add	r9,r8
}
	ld_v	(r0),v1
{	addm	r10,r8,r8
	add	r1,r2
}
{	st_s	r8,(r2)
	add	r10,>>#-1,r9
	addm	r7,r4,r4
}
{	mul	#3,r7,>>#0,r7
	add	r11,r9
}
{	st_s	r9,(r3)
	add	r5,r4
}
{	addm	r6,r4,r4
	add	r1,r2
}
{	rts
	st_s	r4,(r2)
	add	r6,>>#-1,r5
}
{	addm	r1,r3,r3
	add	r7,r5
}
	st_s	r5,(r3)
_mdNearestPointOnCurveSegment:
{	mul	#16,r1,>>#-2,r1
	ld_s	(r2),r5
	add	#8,r2
}
{	add	#16,r0,r8
	ld_s	(r2),r0
}
{	addm	r1,r8,r8
	sub	#8,r2,r1
}
{	ld_s	(r8),r6
	add	#32,r8
}
{	ld_s	(r8),r7
	add	#16,r8
}
{	ld_v	(r8),v2
	sub	r6,r5
}
{	rts	vs
	sub	r7,r0,r2
}
{	mv_s	#-1,r0
	rts	vs
	sub	r6,r8
}
{	rts	vs
	mul	r8,r5,>>#24,r5
	sub	r7,r10
}
	rts	vs
{	rts	mvs,nop
	mul	r10,r2,>>#24,r2
}
	nop
{	rts	mvs
	ld_s	(r1),r5
	add	r5,r2
}
{	rts	vs
	mul	r11,r2,>>#8,r2
	sub	r11,r11
}
{	st_s	r11,(r3)
	add	#8,r1
}
{	rts	mvs
	sat	#31,r2,r2
}
{	bra	mi,`L1_3a8,nop
	mul	r2,r8,>>#30,r8
	ld_s	(r1),r1
}
	mul	r2,r10,>>#30,r10
{	st_s	r2,(r3)
	add	r8,r6
}
{	mv_s	r2,r0
	add	r10,r7
}
`L1_3a8:
	sub	r6,r5
{	rts	vs
	mul	r5,r5,>>#32,r5
	sub	r7,r1
}
{	rts	vs
	st_s	r6,(r4)
	add	#4,r4
}
{	rts	mvs
	st_s	r9,(r4)
	mul	r1,r1,>>#32,r1
	add	#4,r4
}
	st_s	r7,(r4)
{	rts	mvs,nop
	add	r5,r1
}
{	mv_s	r1,r0
	rts	vc,nop
}
{	mv_s	#-1,r0
	rts	nop
}
_mdQuatLerp:
{	mv_s	#4,r11
	cmp	#0,r2
}
{	bra	ge,`L1_3f8
	ld_s	(r0),r4
	add	r11,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	addm	r11,r0,r0
	cmp	#$40000000,r2
}
	sub	r2,r2
`L1_3f8:
{	ld_s	(r0),r7
	bra	le,`L1_40a
	sub	r0,r0
}
	or	#1,<>#2,r0
{	ld_s	(r1),r8
	add	#4,r1
}
	copy	r0,r2
`L1_40a:
{	ld_s	(r1),r9
	add	#4,r1
}
{	ld_s	(r1),r10
	subm	r4,r8,r8
	add	#4,r1
}
{	ld_s	(r1),r11
	mul	r2,r8,>>#30,r8
	sub	r5,r9
}
{	mul	r2,r9,>>#30,r9
	sub	r6,r10
}
{	mul	r2,r10,>>#30,r10
	sub	r7,r11
}
	mul	r2,r11,>>#30,r11
	add	r8,r4
{	st_s	r4,(r3)
	addm	r9,r5,r5
	add	#4,r3
}
{	rts
	st_s	r5,(r3)
	addm	r10,r6,r6
	add	#4,r3
}
{	st_s	r6,(r3)
	addm	r11,r7,r7
	add	#4,r3
}
	st_s	r7,(r3)
_mdQuatNormal:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	add	#4,r0
}
{	ld_s	(r0),r7
	abs	r4
}
	abs	r5
	cmp	r4,r5
{	bra	le,`L1_476
	sub	#12,r0
}
	abs	r6
{	mv_s	r4,r2
	cmp	r4,r6
}
{	mv_s	r5,r2
	cmp	r5,r6
}
`L1_476:
	bra	le,`L1_480
	abs	r7
	cmp	r2,r7
{	mv_s	r6,r2
	cmp	r6,r7
}
`L1_480:
	bra	le,`L1_492
	msb	r2,r3
	addm	r3,r3,r3
	msb	r7,r3
	addm	r3,r3,r3
`L1_492:
	sub	#28,r3,r2
	bra	ge,`L1_4a0,nop
	sub	r2,r2
`L1_4a0:
{	mul	r4,r4,>>r2,r4
	mv_s	#48,r3
}
{	mul	r5,r5,>>r2,r5
	sub	r2,r3
}
	mul	r6,r6,>>r2,r6
{	mul	r7,r7,>>r2,r7
	add	r5,r4
}
	add	r6,r4
	add	r7,r4
{	rts	eq,nop
	msb	r4,r7
}
	sub	r3,r7
	add	#1,r7
	and	#-2,r7,r7
{	addm	r3,r7,r8
	asr	#1,r7
}
{	mv_s	#RSqrtLUT-$100,r9
	sub	#10,r8,r10
}
{	mv_s	#29,r2
	as	>>r10,r4,r11
}
	add	r11,r9
{	ld_s	(r9),r9
	add	r7,r2
}
	copy	r4,r11
	mul	r9,r11,>>r8,r11
	nop
	mul	r9,r11,>>#30,r11
	mv_s	#$30000000,r10
	sub	r11,r10,r11
	mul	r11,r9,>>#29,r9
	nop
	mul	r9,r4,>>r8,r4
{	ld_s	(r0),r5
	add	#4,r0
}
	mul	r9,r4,>>#30,r4
{	ld_s	(r0),r6
	add	#4,r0
}
	sub	r4,r10,r4
	mul	r9,r4,>>#29,r4
{	ld_s	(r0),r7
	add	#4,r0
}
{	ld_s	(r0),r3
	mul	r4,r5,>>r2,r5
}
	mul	r4,r6,>>r2,r6
{	mul	r4,r7,>>r2,r7
	st_s	r5,(r1)
	add	#4,r1
}
{	rts
	mul	r4,r3,>>r2,r3
	st_s	r6,(r1)
	add	#4,r1
}
{	st_s	r7,(r1)
	add	#4,r1
}
	st_s	r3,(r1)
_mdQuatDotProduct:
{	mv_s	#24,r2
	copy	r2,r3
}
_mdQuatDotProductSFT:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	add	#4,r0
}
{	ld_s	(r0),r7
	sub	r0,r0
}
	nop
{	ld_s	(r1),r8
	add	#4,r1
}
{	ld_s	(r1),r9
	add	#4,r1
}
{	ld_s	(r1),r10
	mul	r8,r4,>>r2,r4
	add	#4,r1
}
	ld_s	(r1),r11
{	rts	mvs
	mul	r9,r5,>>r2,r5
}
{	st_s	r0,(r3)
	add	#1,r0
}
{	rts	mvs
	mul	r10,r6,>>r2,r6
	add	r5,r4
}
	rts	vs
{	rts	mvs
	mul	r11,r7,>>r2,r7
	add	r6,r4
}
	rts	vs
{	rts	mvs
	add	r7,r4
}
	rts	vc
	rts
{	st_s	r4,(r3)
	sub	r0,r0
}
	mv_s	#1,r0
_mdQuat2Matrix:
	and	#-16,r31,r11
	sub	#16,r11
	st_v	v3,(r11)
{	ld_s	(r0),r12
	add	#4,r0
}
{	ld_s	(r0),r13
	add	#4,r0
}
{	ld_s	(r0),r14
	add	#4,r0
}
{	ld_s	(r0),r15
	copy	r13,r2
}
{	mul	r13,r2,>>#19,r2
	copy	r14,r3
}
{	mul	r14,r3,>>#19,r3
	mv_s	r13,r5
	copy	r15,r4
}
{	mul	r15,r4,>>#19,r4
	mv_s	r13,r6
	copy	r12,r10
}
{	mul	r14,r5,>>#19,r5
	sub	r3,#$10000000,r0
	mv_s	r12,r9
}
{	mul	r15,r10,>>#19,r10
	mv_s	r14,r7
	sub	r4,r0
}
{	mul	r15,r6,>>#19,r6
	st_s	r0,(r1)
	add	#4,r1
}
{	mul	r14,r9,>>#19,r9
	mv_s	r12,r8
	sub	r10,r5,r0
}
{	mul	r15,r7,>>#19,r7
	st_s	r0,(r1)
	add	#4,r1
}
{	mul	r13,r8,>>#19,r8
	add	r9,r6,r0
}
{	st_s	r0,(r1)
	add	#8,r1
}
{	addm	r10,r5,r5
	sub	r2,#$10000000,r0
}
{	st_s	r5,(r1)
	subm	r4,r0,r0
	add	#4,r1
}
{	st_s	r0,(r1)
	subm	r8,r7,r0
	add	#4,r1
}
{	st_s	r0,(r1)
	subm	r9,r6,r0
	add	#8,r1
}
{	st_s	r0,(r1)
	addm	r8,r7,r0
	add	#4,r1
}
{	st_s	r0,(r1)
	add	#4,r1
}
{	rts
	ld_v	(r11),v3
	sub	r2,#$10000000,r0
}
	sub	r3,r0
	st_s	r0,(r1)
_mdMatrix2Quat:
{	ld_s	(r0),r4
	add	#20,r0
}
{	ld_s	(r0),r5
	add	#20,r0
}
{	ld_s	(r0),r6
	sub	#40,r0
}
	add	r4,r5,r2
{	mv_s	#_mdMatrix2Quat+$3e,r3
	add	r6,r2
}
{	bra	lt,`L1_6f8,nop
	add	#$10000000,r2,r2
}
	.dc.w	$8000,$6cc5,$9880,$a041,$d882
	; {	pad
	; bra	$00000820
	; add	#36,r0
	; mv_s	r2,r4
	.dc.w	$4805,$8fff,$ffff,$0680
	; {	ld_s	(r0),r5
	; add	#-12,r0
	.dc.w	$4806,$8fff,$ffff,$0600
	; {	ld_s	(r0),r6
	; add	#-16,r0
{	ld_s	(r0),r8
	add	#24,r0
}
	.dc.w	$8000,$8000,$4809,$8fff,$ffff,$0600
	; {	pad
	; pad
	; ld_s	(r0),r9
	; add	#-16,r0
	.dc.w	$480a,$8fff,$ffff,$0680
	; {	ld_s	(r0),r10
	; add	#-12,r0
{	ld_s	(r0),r11
	subm	r6,r5,r5
	add	#5,r7
}
{	mul	r2,r4,>>r7,r4
	sub	r9,r8
}
{	mul	r2,r5,>>r7,r5
	sub	r11,r10
}
{	mul	r2,r8,>>r7,r8
	st_s	r4,(r1)
	add	#4,r1
}
{	rts
	mul	r2,r10,>>r7,r10
	st_s	r5,(r1)
	add	#4,r1
}
{	st_s	r8,(r1)
	add	#4,r1
}
	st_s	r10,(r1)
`L1_6f8:
{	mv_s	#DoSQRTtmsft-$d4,r3
	cmp	r4,r5
}
{	bra	le,`L1_716,nop
	mv_s	r4,r2
	sub	#$20000000,r2,r8
}
{	mv_s	#DoSQRTtmsft-$90,r3
	copy	r5,r2
}
`L1_716:
	cmp	r2,r6
{	bra	le,`L1_728,nop
	mv_s	#1,r4
}
{	mv_s	#DoSQRTtmsft-$48,r3
	copy	r6,r2
}
`L1_728:
{	bra	DoSQRTtmsft
	add	#36,r0
	addm	r2,r2,r2
}
	.dc.w	$8000,$4805,$9c48,$af02,$8fff,$ffff,$0680
	; {	pad
	; ld_s	(r0),r5
	; subm	r8,r2,r2
	; add	#-12,r0
	.dc.w	$4806,$9c82,$a080,$8fff,$ffff,$0600
	; {	ld_s	(r0),r6
	; mul	r2,r4,>>#0,r4
	; add	#-16,r0
{	ld_s	(r0),r8
	add	#24,r0
}
	.dc.w	$4809,$8fff,$ffff,$0600
	; {	ld_s	(r0),r9
	; add	#-16,r0
{	ld_s	(r0),r10
	add	#-12,r0,r0
}
{	ld_s	(r0),r11
	subm	r6,r5,r5
	add	#5,r7
}
{	mul	r2,r5,>>r7,r5
	add	r9,r8
}
{	mul	r2,r4,>>r7,r4
	add	r11,r10
}
{	mul	r2,r10,>>r7,r10
	st_s	r5,(r1)
	add	#4,r1
}
{	rts
	mul	r2,r8,>>r7,r8
	st_s	r4,(r1)
	add	#4,r1
}
{	st_s	r10,(r1)
	add	#4,r1
}
	st_s	r8,(r1)
{	ld_s	(r0),r8
	add	#24,r0
}
	.dc.w	$8000,$8000,$4809,$8fff,$ffff,$0600
	; {	pad
	; pad
	; ld_s	(r0),r9
	; add	#-16,r0
	.dc.w	$480a,$8fff,$ffff,$0680
	; {	ld_s	(r0),r10
	; add	#-12,r0
{	ld_s	(r0),r11
	subm	r9,r8,r8
	add	#5,r7
}
{	mul	r2,r8,>>r7,r8
	add	r6,r5
}
{	mul	r2,r4,>>r7,r4
	add	r11,r10
}
{	mul	r2,r10,>>r7,r10
	st_s	r8,(r1)
	add	#8,r1
}
{	mul	r2,r5,>>r7,r5
	rts
	st_s	r4,(r1)
	sub	#4,r1
}
{	st_s	r10,(r1)
	add	#8,r1
}
	st_s	r5,(r1)
	.dc.w	$8000,$8000,$4808,$0700
	; {	pad
	; pad
	; ld_s	(r0),r8
	; add	#24,r0
	.dc.w	$4809,$8fff,$ffff,$0600
	; {	ld_s	(r0),r9
	; add	#-16,r0
	.dc.w	$480a,$8fff,$ffff,$0680
	; {	ld_s	(r0),r10
	; add	#-12,r0
{	ld_s	(r0),r11
	addm	r9,r8,r8
	add	#5,r7
}
{	mul	r2,r8,>>r7,r8
	add	r6,r5
}
{	mul	r2,r5,>>r7,r5
	sub	r11,r10
}
{	mul	r2,r4,>>r7,r4
	add	#4,r1,r3
}
{	mul	r2,r10,>>r7,r10
	st_s	r8,(r3)
	add	#4,r3
}
{	rts
	st_s	r5,(r3)
	add	#4,r3
}
	st_s	r4,(r3)
	st_s	r10,(r1)
DoSQRTtmsft:
	msb	r2,r7
{	mv_s	#28,r8
	sub	#28,r7
}
	add	#1,r7
	and	#-2,r7,r7
{	addm	r7,r8,r8
	asr	#1,r7
}
{	mv_s	#RSqrtLUT-$100,r9
	sub	#10,r8,r10
}
	as	>>r10,r2,r11
	add	r11,r9
{	ld_s	(r9),r9
	add	#29,r7
}
	copy	r2,r11
	mul	r9,r11,>>r8,r11
	nop
	mul	r9,r11,>>#30,r11
	mv_s	#$30000000,r10
	sub	r11,r10,r11
	mul	r11,r9,>>#29,r9
	nop
	mul	r9,r2,>>r8,r2
	mv_s	#1,r11
	mul	r9,r2,>>#30,r2
	jmp	(r3)
	sub	r2,r10,r2
	mul	r9,r2,>>#29,r2
