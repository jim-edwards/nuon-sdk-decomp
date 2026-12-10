; spriteX: libsprite's sprite engine, the program that runs on an MPE
; (written from the SDK's spriteX.o by tools/nuon-asmsrc.py; assembled
; with llama -fcoff and stripped to its exports with vmstrip -E)

	.export	_SpriteBase

_SpriteBase = $20100000

	.segment	sprited
	.origin	$20100000
	.align.v

	.dc.s	0,0,0,0,$2dc840,$40000000,$1670000,$ef0000
	.dc.s	0,0,0,0,$b40078,$100010,$100000,$100000
	.dc.s	$60000,$60000,$1658,$40000002,$2de840,$40000000,$808000,$10808000
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,$3fc00000,$3f400000,$3ec00000,$3e400000
	.dc.s	$3de00000,$3d600000,$3ce00000,$3c800000,$3c000000,$3ba00000,$3b200000,$3ac00000
	.dc.s	$3a400000,$39e00000,$39800000,$39200000,$38c00000,$38400000,$37e00000,$37800000
	.dc.s	$37200000,$36c00000,$36600000,$36200000,$35c00000,$35600000,$35000000,$34a00000
	.dc.s	$34600000,$34000000,$33a00000,$33600000,$33000000,$32c00000,$32600000,$32200000
	.dc.s	$31c00000,$31800000,$31400000,$30e00000,$30a00000,$30600000,$30000000,$2fc00000
	.dc.s	$2f800000,$2f400000,$2f000000,$2ea00000,$2e600000,$2e200000,$2de00000,$2da00000
	.dc.s	$2d600000,$2d200000,$2ce00000,$2ca00000,$2c600000,$2c200000,$2be00000,$2bc00000
	.dc.s	$2b800000,$2b400000,$2b000000,$2ac00000,$2a800000,$2a600000,$2a200000,$29e00000
	.dc.s	$29c00000,$29800000,$29400000,$29200000,$28e00000,$28a00000,$28800000,$28400000
	.dc.s	$28000000,$27e00000,$27a00000,$27800000,$27400000,$27200000,$26e00000,$26c00000
	.dc.s	$26800000,$26600000,$26400000,$26000000,$25e00000,$25a00000,$25800000,$25600000
	.dc.s	$25200000,$25000000,$24e00000,$24a00000,$24800000,$24600000,$24200000,$24000000
	.dc.s	$23e00000,$23c00000,$23800000,$23600000,$23400000,$23200000,$22e00000,$22c00000
	.dc.s	$22a00000,$22800000,$22600000,$22400000,$22000000,$21e00000,$21c00000,$21a00000
	.dc.s	$21800000,$21600000,$21400000,$21200000,$21000000,$20e00000,$20c00000,$20a00000
	.dc.s	$20800000,$20600000,$20400000,$20200000,0,$c00000,$1800000,$2400000
	.dc.s	$3400000,$4000000,$4c00000,$5800000,$6400000,$7000000,$7c00000,$8c00000
	.dc.s	$9800000,$a400000,$b000000,$bc00000,$c800000,$d400000,$e000000,$f000000
	.dc.s	$fc00000,$10800000,$11400000,$12000000,$12c00000,$13800000,$14400000,$15000000
	.dc.s	$16000000,$16c00000,$17800000,$18400000,$19000000,$19c00000,$1a800000,$1b400000
	.dc.s	$1c000000,$1cc00000,$1d800000,$1e400000,$1f000000,$1fc00000,$20800000,$21800000
	.dc.s	$22400000,$23000000,$23c00000,$24800000,$25400000,$26000000,$26c00000,$27800000
	.dc.s	$28400000,$29000000,$29c00000,$2a800000,$2b000000,$2bc00000,$2c800000,$2d400000
	.dc.s	$2e000000,$2ec00000,$2f800000,$30400000,$31000000,$31c00000,$32800000,$33400000
	.dc.s	$33c00000,$34800000,$35400000,$36000000,$36c00000,$37800000,$38400000,$38c00000
	.dc.s	$39800000,$3a400000,$3b000000,$3bc00000,$3c400000,$3d000000,$3dc00000,$3e800000
	.dc.s	$3f000000,$3fc00000,$40800000,$41400000,$41c00000,$42800000,$43400000,$43c00000
	.dc.s	$44800000,$45400000,$45c00000,$46800000,$47000000,$47c00000,$48800000,$49000000
	.dc.s	$49c00000,$4a400000,$4b000000,$4b800000,$4c400000,$4d000000,$4d800000,$4e400000
	.dc.s	$4ec00000,$4f400000,$50000000,$50800000,$51400000,$51c00000,$52800000,$53000000
	.dc.s	$53800000,$54400000,$54c00000,$55800000,$56000000,$56800000,$57000000,$57c00000
	.dc.s	$58400000,$58c00000,$59800000,$5a000000,$5a800000,$5b000000,$5b800000,$5c400000
	.dc.s	$5cc00000,$5d400000,$5dc00000,$5e400000,$5ec00000,$5f400000,$60000000,$60800000
	.dc.s	$61000000,$61800000,$62000000,$62800000,$63000000,$63800000,$64000000,$64800000
	.dc.s	$65000000,$65800000,$65c00000,$66400000,$66c00000,$67400000,$67c00000,$68400000
	.dc.s	$68c00000,$69000000,$69800000,$6a000000,$6a800000,$6ac00000,$6b400000,$6bc00000
	.dc.s	$6c400000,$6c800000,$6d000000,$6d800000,$6dc00000,$6e400000,$6e800000,$6f000000
	.dc.s	$6f400000,$6fc00000,$70400000,$70800000,$71000000,$71400000,$71800000,$72000000
	.dc.s	$72400000,$72c00000,$73000000,$73400000,$73c00000,$74000000,$74400000,$74c00000
	.dc.s	$75000000,$75400000,$75c00000,$76000000,$76400000,$76800000,$76c00000,$77400000
	.dc.s	$77800000,$77c00000,$78000000,$78400000,$78800000,$78c00000,$79000000,$79400000
	.dc.s	$79800000,$79c00000,$7a000000,$7a400000,$7a800000,$7ac00000,$7b000000,$7b400000
	.dc.s	$7b400000,$7b800000,$7bc00000,$7c000000,$7c400000,$7c400000,$7c800000,$7cc00000
	.dc.s	$7d000000,$7d000000,$7d400000,$7d800000,$7d800000,$7dc00000,$7dc00000,$7e000000
	.dc.s	$7e000000,$7e400000,$7e400000,$7e800000,$7e800000,$7ec00000,$7ec00000,$7f000000
	.dc.s	$7f000000,$7f400000,$7f400000,$7f400000,$7f800000,$7f800000,$7f800000,$7f800000
	.dc.s	$7fc00000,$7fc00000,$7fc00000,$7fc00000,$7fc00000,$80000000,$80000000,$80000000
	.dc.s	$80000000,$80000000,$80000000,$80000000,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,$20300106,0,0,0
	.dc.s	$20300cb0,$20300cb6,$20300cbe,$20300cc6,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,$20300930,$2030096e,$20300ab8,$203009c6
	.dc.s	$ffffff00,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	$ffffff00,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0

	.segment	spritec
	.origin	$20300000

	ld_s	configa,r0
	nop
	bits	#7,>>#8,r0
	bra	ne,`L2_1c,nop
	ld_s	intvec1,r0
	nop
	sub	#8,r0
	st_s	r0,$20100db0
	bra	`L2_2e,nop
`L2_1c:
	st_s	#$20101000,sp
	mv_s	#$20300106,r0
	st_s	r0,$20100db0
`L2_2e:
	ld_s	$20100db0,r0
	nop
	jsr	(r0),nop
	mv_v	v0,v4
	st_s	r18,$20100020
	st_s	r19,$2010000c
	jsr	`L2_200
{	mv_s	#4,r0
	copy	r16,r1
}
	mv_s	#$20100010,r2
	jsr	`L2_180,nop
`L2_54:
	jsr	`L2_200
{	mv_s	#16,r0
	copy	r17,r1
}
	mv_s	#$20100024,r2
	jsr	`L2_180,nop
	ld_s	$2010001c,r14
	nop
	lsr	#16,r14,r15
	bits	#15,>>#0,r14
	mv_s	#0,r16
`L2_78:
	ld_s	$20100020,r1
	ld_s	$2010000c,r2
	lsr	#16,r1
	copy	r2,r3
	bits	#15,>>#0,r3
	lsr	#16,r2
	mul	r1,r2,>>#0,r2
	mul	r1,r3,>>#0,r3
	nop
	mul	r16,r3,>>#0,r3
	nop
	add	r3,r2,r17
	add	r17,r1,r18
	sub	#1,r18
	cmp	r17,r15
	bra	lt,`L2_d4
	cmp	r18,r14
	bra	gt,`L2_ce
	push	v3
	cmp	r17,r14
	bra	gt,`L2_b6,nop
	copy	r17,r14
`L2_b6:
	cmp	r18,r15
	bra	lt,`L2_be,nop
	copy	r18,r15
`L2_be:
	asl	#16,r15
	or	r15,r14
	st_s	r14,$2010001c
	push	v4
	jsr	`L2_27a,nop
	pop	v4
`L2_ce:
	bra	`L2_78
	pop	v3
	add	#1,r16
`L2_d4:
	asl	#16,r15
	or	r15,r14
	st_s	r14,$2010001c
	ld_s	$20100020,r18
	ld_s	$20100024,r17
	btst	#0,r18
	bra	ne,`L2_f0,nop
	or	r17,r17
	bra	ne,`L2_54,nop
`L2_f0:
	sub_sv	v0,v0
	mv_s	#$baaababe,r0
	jsr	`L2_124
	mv_s	#3,r4
	mv_s	#0,r5
	bra	`L2_2e
	nop
	nop
`L2_106:
	ld_s	commctl,r4
	nop
	btst	#31,r4
	bra	eq,`L2_106,nop
	ld_s	comminfo,r5
	ld_v	commrecv,v0
	rts
	bits	#7,>>#16,r4
	bits	#7,>>#16,r5
`L2_124:
	ld_s	commctl,r6
	nop
	btst	#15,r6
	bra	ne,`L2_124,nop
`L2_130:
{	st_s	r5,comminfo
	bits	#8,>>#0,r4
}
	st_s	r4,commctl
	st_v	v0,commxmit
`L2_140:
	ld_s	commctl,r6
	nop
	btst	#14,r6
{	bra	ne,`L2_130,nop
	btst	#5,r6
}
{	bra	ne,`L2_130,nop
	btst	#15,r6
}
	rts	eq
	bra	`L2_140
	nop
	nop
	bra	`L2_276,nop
`L2_160:
	bra	`L2_166,nop
	rts	nop
`L2_166:
	ld_s	mdmactl,r0
	nop
	btst	#4,r0
	bra	ne,`L2_166,nop
	ld_s	odmactl,r0
	nop
	btst	#4,r0
	bra	ne,`L2_160,nop
	rts	nop
`L2_180:
	ld_s	odmactl,r0
	nop
	bits	#4,>>#0,r0
	bra	ne,`L2_180,nop
`L2_18e:
	ld_s	mdmactl,r0
	nop
	bits	#4,>>#0,r0
	bra	ne,`L2_18e,nop
	rts	nop
`L2_19e:
	ld_s	odmactl,r0
	nop
	bits	#4,>>#0,r0
	bra	ne,`L2_19e,nop
	bra	`L2_18e,nop
	push	v1
	push	v0,rz
	mv_s	#$20300252,r5
	mv_s	#$20300166,r6
	btst	#31,r1
	bra	eq,`L2_1d2,nop
	mv_s	#$20300264,r5
	mv_s	#$20300160,r6
`L2_1d2:
	mv_s	r0,r3
`L2_1d4:
	mv_s	#64,r0
	sub	r0,r3
	bra	ge,`L2_1e0,nop
	add	r3,r0
`L2_1e0:
	jsr	(r5)
	asl	#16,r0
	nop
	jsr	(r6)
	add	#256,r1
	add	#256,r2
	cmp	#0,r3
	bra	gt,`L2_1d4,nop
	pop	v0,rz
	pop	v1
	rts	nop
`L2_200:
	push	v1
	push	v0,rz
	mv_s	#$20300252,r5
	mv_s	#$20300166,r6
	btst	#31,r1
	bra	eq,`L2_222,nop
	mv_s	#$20300264,r5
	mv_s	#$20300160,r6
`L2_222:
	mv_s	r0,r3
`L2_224:
	mv_s	#64,r0
	sub	r0,r3
	bra	ge,`L2_230,nop
	add	r3,r0
`L2_230:
	jsr	(r5)
	asl	#16,r0
	or	#1,<>#-13,r0
	jsr	(r6)
	add	#256,r1
	add	#256,r2
	cmp	#0,r3
	bra	gt,`L2_224,nop
	pop	v0,rz
	pop	v1
	rts	nop
`L2_252:
	nop
	mv_s	#$201000b0,r4
	st_v	v0,(r4)
	st_s	r4,mdmacptr
	rts	nop
`L2_264:
	nop
	mv_s	#$201000b0,r4
	st_v	v0,(r4)
	st_s	r4,odmacptr
	rts	nop
`L2_276:
	bra	`L2_27a,nop
`L2_27a:
	push	v0,rz
	ld_s	$20100008,r0
	nop
	and	#-2,<>#-2,r0
	st_s	r0,$20100008
	jsr	`L2_180,nop
	mv_s	#$20100030,r9
	mv_s	r9,r0
	ld_v	(r0),v1
	add	#16,r0
{	mv_s	r6,r16
	copy	r7,r17
}
{	mv_s	r5,r11
	lsr	#16,r5,r10
}
{	ld_v	(r0),v5
	bits	#15,>>#0,r11
}
	nop
	or	#1,<>#0,r22
	jsr	`L2_c36
	copy	r22,r0
	mv_s	r22,r8
{	mv_s	r0,r24
	sub	r1,#0,r25
}
{	mv_s	r1,r26
	copy	r0,r27
}
	mv_v	v6,v7
	mul	r20,r24,>>#24,r24
	mul	r21,r25,>>#24,r25
	mul	r20,r26,>>#24,r26
	mul	r21,r27,>>#24,r27
	jsr	`L2_be8
	mv_s	r20,r0
{	mv_s	#16,r1
	abs	r0
}
	btst	#31,r20
	bra	eq,`L2_2f0
	sub	#24,r1
	ls	>>r1,r0,r12
	neg	r12
`L2_2f0:
	jsr	`L2_be8
	mv_s	r21,r0
{	mv_s	#16,r1
	abs	r0
}
	btst	#31,r21
	bra	eq,`L2_308
	sub	#24,r1
	ls	>>r1,r0,r13
	neg	r13
`L2_308:
	push	v3
	mul	r21,r12,>>#24,r12
	mul	r20,r13,>>#24,r13
	mv_s	r12,r14
	copy	r13,r15
	abs	r12
	mv_s	#$10000,r0
	cmp	r0,r12
	bra	le,`L2_328
	abs	r13
	mv_s	r20,r22
	mv_s	r0,r12
`L2_328:
	cmp	r0,r13
	bra	le,`L2_332
	mv_s	r21,r23
	btst	#31,r14
	mv_s	r0,r13
`L2_332:
	bra	eq,`L2_33c
	btst	#31,r15
	mv_s	#0,r0
	subm	r12,r0,r12
`L2_33c:
	bra	eq,`L2_344
	abs	r28
	abs	r29
	neg	r13
`L2_344:
	jsr	`L2_be8
	add	r29,r28,r0
	mv_s	#30,r1
	sub	#16,r1
	ls	>>r1,r0,r1
	mv_s	#14,r0
	mul	r29,r0,>>#14,r0
	mv_s	#$fff90000,r4
	mul	r0,r1,>>#16,r1
	mv_s	#$e0000,r2
	abs	r1
	sub	r0,r0
	sub	r1,r2
	copy	r0,r3
	add	r4,r0
	add	r4,r1
	add	r4,r2
	add	r4,r3
	jsr	`L2_c36
	push	v0
	copy	r8,r0
	abs	r0
	abs	r1
{	mv_s	r0,r28
	sub	r1,#0,r29
}
{	mv_s	r1,r30
	copy	r0,r31
}
	pop	v0
	mul	r22,r28,>>#30,r28
	mul	r23,r29,>>#30,r29
	mul	r12,r0,>>#16,r0
	mul	r12,r2,>>#16,r2
	mul	r13,r1,>>#16,r1
	mul	r13,r3,>>#16,r3
	mul	r28,r0,>>#16,r0
	mul	r29,r1,>>#16,r1
	mul	r28,r2,>>#16,r2
	mul	r29,r3,>>#16,r3
	add	r1,r0
	add	r3,r2
	sub	r0,r2
	abs	r2
	lsr	#16,r2,r22
	add	#1,r10
	add	#1,r11
	cmp	#32,r22
	bra	le,`L2_3de
{	mv_s	r10,r0
	asl	#1,r10
}
{	mv_s	r11,r1
	asl	#1,r11
}
	mv_s	#32,r22
`L2_3de:
	copy	r22,r23
	st_s	#6,acshift
	push	v5
	jsr	`L2_8d6
	neg	r0
	neg	r1
	jsr	`L2_8d6
	mv_s	r4,r18
{	mv_s	r2,r19
	add	r10,r0
}
	jsr	`L2_8d6
	mv_s	r4,r20
{	mv_s	r2,r21
	add	r11,r1
}
	jsr	`L2_8d6
	mv_s	r4,r22
{	mv_s	r2,r23
	sub	r10,r0
}
	mv_s	r4,r28
	mv_s	r2,r29
	st_s	#0,acshift
	lsr	#1,r10
	lsr	#1,r11
	sub	#1,r10
	sub	#1,r11
	cmp	r19,r21
	jmp	ge,`L2_42a,nop
{	mv_s	r21,r19
	copy	r19,r21
}
{	mv_s	r20,r18
	copy	r18,r20
}
`L2_42a:
	cmp	r19,r23
	jmp	ge,`L2_438,nop
{	mv_s	r23,r19
	copy	r19,r23
}
{	mv_s	r22,r18
	copy	r18,r22
}
`L2_438:
	cmp	r19,r29
	jmp	ge,`L2_446,nop
{	mv_s	r29,r19
	copy	r19,r29
}
{	mv_s	r28,r18
	copy	r18,r28
}
`L2_446:
	cmp	r21,r23
	jmp	ge,`L2_454,nop
{	mv_s	r23,r21
	copy	r21,r23
}
{	mv_s	r22,r20
	copy	r20,r22
}
`L2_454:
	cmp	r21,r29
	jmp	ge,`L2_462,nop
{	mv_s	r29,r21
	copy	r21,r29
}
{	mv_s	r28,r20
	copy	r20,r28
}
`L2_462:
	cmp	r23,r29
	jmp	ge,`L2_476
	mv_s	r9,r0
	sub	#32,r0
{	mv_s	r29,r23
	copy	r23,r29
}
{	mv_s	r28,r22
	copy	r22,r28
}
`L2_476:
	mv_s	r19,r13
	sub	r19,r29,r3
	ld_v	(r0),v7
	sub	r20,r22,r2
	bra	ge,`L2_48c
	mv_s	r20,r12
	ld_s	(r9),r20
	copy	r22,r12
`L2_48c:
	abs	r2
{	mv_s	r30,r28
	lsr	#16,r30,r29
}
{	mv_s	r31,r30
	lsr	#16,r31
}
{	mv_s	r20,r21
	asl	#16,r28
}
	asl	#16,r30
	asl	#16,r21
	asl	#16,r29
	asl	#16,r31
	lsr	#16,r13
	asl	#16,r13
	lsr	#16,r12
	asl	#16,r12
	add	r12,r20,r0
	add	r13,r21,r1
	cmp	r29,r0
	jmp	ge,`L2_65a
	cmp	r31,r1
	jmp	ge,`L2_65a
	add	r0,r2,r22
	cmp	r28,r22
	jmp	le,`L2_65a
	add	r1,r3,r23
	cmp	r30,r23
	jmp	le,`L2_65a
	sub	r28,r0
	jmp	ge,`L2_4de,nop
	add	r0,r2
	sub	r0,r12
`L2_4de:
	sub	r30,r1
	jmp	ge,`L2_4e8,nop
	add	r1,r3
	sub	r1,r13
`L2_4e8:
	sub	r29,r22
	jmp	le,`L2_4f0,nop
	sub	r22,r2
`L2_4f0:
	sub	r31,r23
	jmp	le,`L2_4f8,nop
	sub	r23,r3
`L2_4f8:
	pop	v5
	nop
	lsr	#16,r2,r20
	lsr	#16,r3,r21
	add	#1,r20
	add	#1,r21
	jsr	`L2_c36
	mv_s	r8,r0
	neg	r0
{	mv_s	r0,r28
	sub	r1,#0,r29
}
{	mv_s	r1,r30
	copy	r0,r31
}
	pop	v0
	copy	r22,r18
	copy	r23,r19
	mul	r0,r28,>>#30,r28
	mul	r0,r29,>>#30,r29
	mul	r1,r30,>>#30,r30
	mul	r1,r31,>>#30,r31
	mul	r28,r18,>>#8,r18
	mul	r30,r19,>>#8,r19
	mv_s	r12,r0
	mv_s	r13,r1
	copy	r0,r2
	copy	r1,r3
	mul	r28,r0,>>#24,r0
	mul	r29,r1,>>#24,r1
	mul	r30,r2,>>#24,r2
	mul	r31,r3,>>#24,r3
	add	r0,r1,r25
	add	r2,r3,r26
	asr	#8,r28
	asr	#8,r29
	asr	#8,r30
	asr	#8,r31
	bra	`L2_572,nop
`L2_564:
	jsr	`L2_180,nop
	pop	v0,rz
	nop
	rts
	nop
	nop
`L2_572:
	mv_s	#$20100930,r0
	st_s	r0,uvbase
	st_s	r0,xybase
	mv_s	#$10400010,r0
	st_s	r0,uvctl
	st_s	r0,xyctl
	st_s	#$10400000,linpixctl
	jsr	`L2_180
	ld_s	mdmactl,r0
	sub	r24,r24
`L2_5a0:
	st_v	v5,$20100dd0
	st_v	v3,$20100de0
	st_v	v6,$20100df0
	mv_s	#0,r8
`L2_5ae:
	sub	r23,r21
	mv_s	r22,r0
	st_v	v5,$20100e00
	bra	ge,`L2_5c4
{	st_v	v3,$20100e10
	copy	r23,r2
}
	st_v	v6,$20100e20
	add	r21,r23
`L2_5c4:
	jsr	`L2_662,nop
	jmp	lt,`L2_616,nop
	add	r16,r25
	add	r17,r26
	sub	r6,>>#-16,r25
	sub	r7,>>#-16,r26
	sub	r22,r20,r0
	bra	gt,`L2_5e4
	nop
	nop
	add	r0,r22
`L2_5e4:
	mv_s	r22,r14
`L2_5e6:
	ld_s	$2010004c,r0
	nop
	bits	#3,>>#0,r0
	asl	#2,r0
	mv_s	#$20100eb0,r1
	add	r0,r1
	ld_s	(r1),r1
	nop
	jsr	(r1)
	st_s	r25,ru
	st_s	r26,rv
	add	r29,r25
	sub	#1,r23
	bra	gt,`L2_5e6
	add	#1,>>#-16,r13
	add	r31,r26
`L2_616:
	ld_v	$20100e20,v6
	ld_v	$20100e10,v3
	ld_v	$20100e00,v5
	copy	r29,r0
	copy	r31,r1
	mul	r22,r0,>>#0,r0
	mul	r23,r1,>>#0,r1
	add	r0,r25
	add	r1,r26
	add	r23,>>#-16,r13
	cmp	#0,r21
	jmp	gt,`L2_5ae,nop
	ld_v	$20100df0,v6
	ld_v	$20100de0,v3
	ld_v	$20100dd0,v5
	add	r18,r25
	add	r19,r26
	sub	r22,r20
	bra	le,`L2_65e
	jmp	`L2_5a0
	add	r22,>>#-16,r12
	nop
`L2_65a:
	pop	v1
	pop	v0
`L2_65e:
	bra	`L2_564,nop
`L2_662:
	mv_s	r25,r4
	mv_s	r26,r5
{	mul	r29,r0,>>#0,r0
	add	r18,r25,r1
}
	add	r19,r26,r3
{	mul	r31,r2,>>#0,r2
	cmp	r1,r4
}
	jmp	le,`L2_67e,nop
	mv_s	r1,r4
`L2_67e:
	cmp	r3,r5
	jmp	le,`L2_686,nop
	mv_s	r3,r5
`L2_686:
{	addm	r2,r3,r3
	add	r0,r1
}
	cmp	r1,r4
	jmp	le,`L2_698
	add	r4,r0
	add	r5,r2
	mv_s	r1,r4
`L2_698:
	cmp	r3,r5
	jmp	le,`L2_6a0,nop
	mv_s	r3,r5
`L2_6a0:
	cmp	r0,r4
	jmp	le,`L2_6a8,nop
	mv_s	r0,r4
`L2_6a8:
	cmp	r2,r5
	jmp	le,`L2_6b0,nop
	mv_s	r2,r5
`L2_6b0:
	st_v	v7,$20100e50
	asr	#16,r4
	asr	#16,r5
	mv_s	r4,r6
	mv_s	r5,r7
	asr	#16,r16,r0
	asr	#16,r17,r1
	add	r0,r6
	add	r1,r7
	asr	#1,r10,r0
	asr	#1,r11,r1
	add	r0,r4
	add	r1,r5
	add	#16,r4,r2
	jmp	le,`L2_7ae
	add	#16,r5,r3
	jmp	le,`L2_7ae
	cmp	r10,r4
	jmp	ge,`L2_7ae
	cmp	r11,r5
	jmp	ge,`L2_7ae,nop
	push	v0,rz
	mv_s	#$20100930,r30
	sub	r10,r2
	bra	lt,`L2_704
	mv_s	#0,r28
	mv_s	#16,r31
	mv_s	r2,r28
`L2_704:
	cmp	#0,r4
	bra	gt,`L2_718
	mv_s	#0,r29
	copy	r29,r1
	copy	r4,r29
	abs	r29
	asl	#2,r29,r2
	add	r2,r30
	sub	r4,r4
`L2_718:
	cmp	#0,r5
	bra	gt,`L2_730
	sub	r1,r1
	nop
{	mv_s	r5,r0
	add	r5,r31
}
{	mv_s	#1,r1
	subm	r5,r5,r5
	abs	r0
}
	asl	#6,r0
	add	r0,r30
`L2_730:
	sub	r11,r3
	jmp	lt,`L2_73a,nop
{	mv_s	#1,r1
	sub	r3,r31
}
`L2_73a:
	cmp	#0,r1
	jmp	eq,`L2_754,nop
	st_v	v1,$20100e30
	st_v	v7,$20100e40
	jsr	`L2_896,nop
	ld_v	$20100e40,v7
	ld_v	$20100e30,v1
`L2_754:
	copy	r9,r1
	asr	#16,r16,r2
{	add	#32,r1
	addm	r2,r4,r2
}
{	ld_s	(r1),r0
	asr	#16,r17,r3
}
	add	r5,r3
	nop
{	mv_s	#16,r4
	add	#4,r1
}
{	ld_s	(r1),r1
	or	r4,>>#-16,r2
}
	or	r31,>>#-16,r3
	mv_s	#$20100d70,r4
	st_v	v0,(r4)
	add	#16,r4
	jsr	`L2_180
	st_s	r30,(r4)
	sub	#16,r4
	st_s	r4,mdmacptr
	jsr	`L2_180,nop
	cmp	#0,r28
	jsr	gt,`L2_922,nop
	cmp	#0,r29
	jsr	gt,`L2_89a,nop
	pop	v0,rz
	sub	r4,r4
	rts
	ld_v	$20100e50,v7
`L2_7ae:
	sub	r0,r0
	rts
	ld_v	$20100e50,v7
	sub	#1,r0
`L2_7b8:
{	ld_s	(r9),r2
	copy	r9,r6
}
	sub	#32,r6
{	mv_s	r2,r3
	add	r12,r2
}
{	ld_s	(r6),r0
	asl	#16,r3
}
{	addm	r13,r3,r3
	add	#4,r6
}
{	ld_s	(r6),r1
	lsr	#16,r2
}
	lsr	#16,r3
{	mv_s	#$20100ec0,r5
	or	r14,>>#-16,r2
}
{	mv_s	#$201000b0,r4
	addm	r24,r5,r5
	or	#1,<>#-16,r3
}
	lsr	#2,r24,r7
	add	r7,r4
	push	v0,rz
	jsr	`L2_180
{	st_v	v0,(r4)
	add	#16,r4
}
{	st_s	r5,(r4)
	sub	#16,r4
}
	pop	v0,rz
	nop
	rts
	st_s	r4,mdmacptr
	eor	#1,<>#-7,r24
`L2_812:
{	ld_s	(r9),r2
	copy	r9,r4
}
	sub	#32,r4
{	mv_s	#$20100730,r5
	asl	#16,r2,r3
	addm	r12,r2,r2
}
{	mv_s	r24,r6
	add	#1,>>#-16,r3
}
{	ld_s	(r4),r0
	eor	#1,<>#-7,r6
	addm	r13,r3,r3
}
	nop
{	mv_s	#4,r7
	cmp	#0,r8
}
{	bra	ne,`L2_856
	addm	r7,r4,r4
	lsr	#16,r2
}
{	mv_s	#1,r1
	lsr	#16,r3
}
	mv_s	#$20100d90,r7
	add	#1,r1
	sub	r6,r6
	sub	#1,r3
`L2_856:
{	ld_s	(r4),r1
	or	r1,>>#-16,r3
	addm	r6,r5,r4
}
	or	#1,<>#-13,r0
	mv_s	#32,r6
	or	r6,>>#-16,r2
	push	v0,rz
{	jsr	`L2_180
	st_v	v0,(r7)
	add	#16,r7
}
{	st_s	r4,(r7)
	sub	#16,r7
}
	copy	r24,r4
	pop	v0,rz
{	st_s	r7,mdmacptr
	add	r4,r5
}
	ld_s	mdmactl,r0
	cmp	#0,r8
	jmp	eq,`L2_180
	rts
	mv_s	#1,r8
	nop
`L2_896:
	mv_s	#16,r29
`L2_89a:
	st_s	r29,rc1
	mv_s	#$20100930,r1
	mv_s	#1020,r28
`L2_8a6:
	mv_s	#$20100058,r0
	ld_s	(r0),r0
	nop
	mv_s	#64,r2
`L2_8b4:
	mv_s	#4,r3
`L2_8b6:
{	st_s	r0,(r1)
	addm	r2,r1,r1
	sub	#1,r3
}
{	st_s	r0,(r1)
	bra	gt,`L2_8b6
	add	r2,r1
}
{	st_s	r0,(r1)
	add	r2,r1
}
{	st_s	r0,(r1)
	add	r2,r1
}
	dec	rc1
	jmp	c1ne,`L2_8b4
	rts
	sub	r28,r1
`L2_8d6:
	mul	r0,r24,>>acshift,r4
	mul	r1,r25,>>acshift,r5
	mul	r0,r26,>>acshift,r2
{	mul	r1,r27,>>acshift,r3
	add	r5,r4
}
	nop
	add	r3,r2
	mv_s	#1,r3
{	push	v0,rz
	copy	r2,r0
}
	jsr	`L2_90a,nop
{	mv_s	r4,r0
	copy	r0,r5
}
	jsr	`L2_90a,nop
{	pop	v0,rz
	copy	r0,r4
}
	nop
	rts
	mv_s	r5,r2
	nop
`L2_90a:
{	mv_s	r0,r1
	abs	r0
}
	ls	>>r3,r0,r0
	add	#1,r0
	btst	#31,r1
	rts	eq
	rts
	nop
	neg	r0
	nop
	nop
`L2_922:
	st_s	r28,rc1
	bra	`L2_8a6
	mv_s	#$2010096c,r1
	mv_s	#$404,r28
	ld_s	mdmactl,r1
	nop
`L2_936:
	bits	#4,>>#0,r1
{	bra	ne,`L2_936
	mv_s	#$20100ec0,r4
}
	ld_s	mdmactl,r1
	nop
	st_s	r14,rc0
{	ld_s	(uv),r0
	add	r24,r4
}
	nop
{	mv_s	#4,r7
	addr	r28,ru
	dec	rc0
	cmp	r2,r6
}
`L2_958:
{	st_s	r0,(r4)
	bra	c0ne,`L2_958
	addr	r30,rv
	dec	rc0
	add	r7,r4
}
{	jmp	`L2_7b8
	ld_s	(uv),r0
	addr	r28,ru
}
	nop
	nop
	push	v0,rz
	jsr	`L2_812,nop
	pop	v0,rz
	nop
	mv_s	#$20100058,r0
	ld_s	(r0),r6
	nop
	mv_s	#$20100ec0,r4
{	st_s	r14,rc0
	add	r24,r4
}
	ld_s	(uv),r0
	ld_s	(r5),r1
{	addr	r30,rv
	copy	r0,r2
}
{	mv_s	r1,r3
	addr	r28,ru
	add	#4,r5
}
{	mv_s	#4,r7
	cmp	r2,r6
}
`L2_9a0:
{	bra	ne,`L2_9b0
	ld_s	(uv),r0
	addr	r30,rv
	dec	rc0
}
{	ld_s	(r5),r1
	addr	r28,ru
}
	nop
	copy	r3,r2
`L2_9b0:
{	mv_s	r1,r3
	bra	c0ne,`L2_9a0
	add	#4,r5
}
{	st_s	r2,(r4)
	jmp	`L2_7b8
	copy	r0,r2
}
{	addm	r7,r4,r4
	cmp	r2,r6
}
	nop
	st_s	r14,rc0
	ld_s	ru,r20
	ld_s	rv,r21
	st_s	r20,rx
	st_s	r21,ry
	st_v	v2,$20100e60
	st_v	v3,$20100e70
	st_v	v4,$20100e80
	st_v	v5,$20100e90
	st_v	v6,$20100ea0
	mv_s	#$20100ec0,r22
	ld_s	mdmactl,r1
	nop
`L2_9f8:
	btst	#4,r1
	bra	ne,`L2_9f8
	ld_s	mdmactl,r1
	nop
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r24,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	sub	#4,r22
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_sv	v0,v1
}
	nop
	mv_s	#$2010005c,r23
{	ld_p	(r23),v6
	sub	#16,r23
}
	ld_s	(r23),r23
	add	r28,r20
`L2_a32:
{	mv_v	v0,v4
	mul_p	ru,v1,>>#30,v1
	addr	r30,ry
	sub_sv	v2,v3
}
{	st_s	r20,ru
	mul_p	ru,v3,>>#30,v3
	sub_sv	v2,v0,v2
	addr	r28,rx
}
{	ld_p	(xy),v0
	addr	#$10000,ry
	dec	rc0
	add_sv	v1,v2
}
{	ld_p	(xy),v2
	addm	r30,r21,r21
	addr	#$ffff0000,ry
	sub_sv	v2,v3
}
{	st_s	r21,rv
	mul_p	rv,v3,>>#30,v3
	addr	#$10000,rx
	add_sv	v1,v4
}
{	ld_p	(xy),v1
	addr	#$10000,ry
	sub_sv	v6,v4
}
{	ld_p	(xy),v3
	addr	#$ffff0000,rx
	addm	r28,r20,r20
	add_sv	v3,v4
}
{	mul_p	r23,v4,>>#30,v4
	add	#4,r22
}
	jmp	c0ne,`L2_a32
	add_p	v6,v4,v4
{	st_p	v4,(r22)
	addr	#$ffff0000,ry
	sub_sv	v0,v1
}
	ld_v	$20100ea0,v6
	ld_v	$20100e90,v5
	ld_v	$20100e80,v4
	ld_v	$20100e70,v3
	ld_v	$20100e60,v2
	nop
	jmp	`L2_7b8
	nop
	nop
	push	v0,rz
	jsr	`L2_812,nop
	jsr	`L2_180,nop
	pop	v0,rz
{	st_s	r14,rc0
	copy	r5,r27
}
	st_v	v2,$20100e60
	st_v	v3,$20100e70
	st_v	v4,$20100e80
	st_v	v5,$20100e90
	st_v	v6,$20100ea0
	mv_s	#$20100ec0,r0
{	ld_s	ru,r20
	add	r0,r24
}
{	ld_s	rv,r21
	sub	#4,r24
}
	st_s	r20,rx
	st_s	r21,ry
	mv_s	#4,r26
	mv_s	#$2010004c,r25
	ld_s	(r25),r25
{	ld_pz	(xy),v0
	addr	#$10000,rx
}
{	ld_pz	(xy),v1
	addr	#$10000,ry
}
{	ld_pz	(r27),v5
	cmp	#0,r3
}
	bra	ne,`L2_b1e
{	ld_pz	(xy),v3
	addr	#$ffff0000,rx
}
	cmp	#0,r7
	mv_v	v5,v0
`L2_b1e:
{	ld_pz	(xy),v2
	bra	ne,`L2_b2e
	addr	#$ffff0000,ry
}
{	addr	r28,rx
	cmp	#0,r15
}
	addr	r30,ry
	mv_v	v5,v1
`L2_b2e:
{	mv_v	v0,v4
	sub_p	v0,v1,v1
	bra	ne,`L2_b44
}
{	ld_pz	(xy),v0
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
	cmp	#0,r11
	mv_v	v5,v3
`L2_b44:
{	ld_pz	(xy),v1
	bra	ne,`L2_b5a
	addr	#$10000,ry
	add_p	v1,v4,v4
}
{	ld_pz	(r27),v5
	add	r26,r27
}
	cmp	#0,r3
	mv_v	v5,v2
`L2_b5a:
{	bra	ne,`L2_b72
	sub_p	v2,v3,v3
}
{	addr	r28,ru
	mul_p	ru,v3,>>#30,v3
	lsr	#22,r7
}
{	st_s	r7,rc1
	sub_p	v4,v2,v2
}
	ld_pz	(r27),v0
`L2_b72:
{	bra	c1ne,`L2_b90
	ld_pz	(xy),v3
	add_p	v3,v2,v2
	addr	#$ffff0000,rx
}
{	mul_p	rv,v2,>>#30,v2
	sub_p	v5,v4,v4
	addr	r30,rv
}
	cmp	#0,r15
	ld_pz	(r27),v1
`L2_b90:
{	bra	ne,`L2_bb0
	ld_pz	(xy),v2
	add_p	v2,v4,v4
	dec	rc0
}
{	mul_p	r25,v4,>>#30,v4
	addr	#$ffff0000,ry
	add	#4,r24
}
	sub_p	v0,v1,v1
	ld_pz	(r27),v3
	nop
`L2_bb0:
{	mv_v	v0,v4
	jmp	c0ne,`L2_b44
	add_p	v4,v5,v5
	mul_p	ru,v1,>>#30,v1
	addr	r28,rx
}
{	st_pz	v5,(r24)
	addr	r30,ry
}
{	ld_pz	(xy),v0
	addr	#$10000,rx
	cmp	#0,r11
}
	ld_v	$20100ea0,v6
	ld_v	$20100e90,v5
	ld_v	$20100e80,v4
	ld_v	$20100e70,v3
	jmp	`L2_7b8
	ld_v	$20100e60,v2
	nop
`L2_be8:
	cmp	#0,r0
	bra	gt,`L2_bf2,nop
	sub	r0,r0
	rts	nop
`L2_bf2:
{	mv_s	#$200fff30,r4
	msb	r0,r2
}
{	sub	#10,r2,r3
	subm	r1,r2,r1
}
{	mv_s	#$40000000,r5
	as	>>r3,r0,r3
}
	add	r3,r4
{	ld_s	(r4),r3
	copy	r0,r4
}
	add	#29,r1
	mul	r3,r4,>>r2,r4
	nop
	sub	r4,r5,r4
	mul	r4,r3,>>#29,r3
	nop
	mul	r3,r0,>>r2,r0
	rts
	sub	r0,r5,r0
	mul	r3,r0,>>#29,r0
	nop
`L2_c36:
{	mv_s	#$ffb901af,r1
	asl	#18,r0,r2
}
{	jmp	eq,`L2_cce,nop
	mv_s	#$40000000,r3
	lsr	#2,r2
}
{	mv_s	r2,r7
	mul	r2,r2,>>#30,r2
	sub	r2,r3
}
{	mul	r3,r3,>>#30,r3
	mv_s	r3,r4
}
{	mul	r2,r1,>>#30,r1
	mv_s	r1,r6
	lsr	#12,r0
}
{	mul	r3,r6,>>#30,r6
	mv_s	#$51573ca,r5
	and	#12,r0,r0
}
	add	r5,r1
{	mv_s	#$20100dc0,r5
	mul	r2,r1,>>#30,r1
	add	r5,r6
}
{	mul	r3,r6,>>#30,r6
	mv_s	#$d6a9b10a,r5
	add	r5,r0
}
	add	r5,r1
{	ld_s	(r0),r0
	mul	r2,r1,>>#30,r1
	add	r5,r6
}
	mul	r3,r6,>>#30,r6
	mv_s	#$6487d705,r5
{	jmp	(r0)
	add	r5,r1
}
{	mul	r7,r1,>>#30,r1
	add	r5,r6
}
	mul	r4,r6,>>#30,r6
	rts
	mv_s	r1,r1
	mv_s	r6,r0
	rts
	sub	r1,#0,r0
	mv_s	r6,r1
	rts
	neg	r1
	sub	r6,#0,r0
	rts
	mv_s	r1,r0
	sub	r6,#0,r1
`L2_cce:
{	mv_s	#$20100dc0,r5
	lsr	#12,r0
}
	and	#12,r0,r0
{	mv_s	#$40000000,r6
	add	r5,r0
}
	ld_s	(r0),r0
	nop
	jmp	(r0)
	sub	r1,r1
	nop
