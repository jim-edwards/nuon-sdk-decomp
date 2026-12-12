; NISEcoreX: NISE's sound engine, the program that runs on the audio MPE
; (written from the SDK's NISEcoreX.cof by tools/nuon-asmsrc.py; assembled
; with llama -fcoff and stripped to its exports with vmstrip -E)
;
; NISE 1.54, the May 2001 SDK's (Space Invaders XL and Iron Soldier 3 link
; it): the same source as 1.552's in src/libnise, but that SDK's llama put
; an `addr #0,rx` in every packet with a `dec rc0` and no other addr, and
; made a lone `dec rc0` such a packet. Those packets are written out here.

	.export	_NISEBaseAddressX

_NISEBaseAddressX = $20100010

	.segment	nisecx
	.origin	$20300000
	.align	32

`L1_0:
	push	v7,rz
	st_s	#$900000,xyctl
	st_s	#$900000,uvctl
	mv_s	#12,r0
	jsr	$20300fcc
	mv_s	#$20100040,r2
	ld_s	$20100010,r1
	ld_v	$20100040,v2
	ld_v	$20100050,v3
	ld_v	$20100060,v4
	add	#48,r1
	st_s	r1,$20100030
	st_s	r8,$20100028
	btst	#7,r9
	bra	eq,`L1_48,nop
	jsr	`L1_454,nop
	bra	`L1_56,nop
`L1_48:
	jsr	`L1_438
	mv_s	#$201005d0,r1
	mv_s	#128,r0
`L1_56:
	jsr	`L1_438
	mv_s	#$201003d0,r1
	mv_s	#64,r0
	copy	r18,r1
	mv_s	#128,r3
	mul	r3,r1,>>#0,r1
	jsr	$20300fc8
{	mv_s	#32,r0
	sub	r3,r3
}
{	mv_s	#$20100450,r2
	add	r16,r1
}
	btst	#5,r9
	bra	eq,`L1_b0,nop
	jsr	`L1_438
	mv_s	#$201004d0,r1
	mv_s	#64,r0
	copy	r15,r1
	mv_s	#128,r3
	mul	r3,r1,>>#0,r1
	jsr	$20300fc8
{	mv_s	#32,r0
	sub	r3,r3
}
{	mv_s	#$20100550,r2
	add	r14,r1
}
`L1_b0:
	jsr	`L1_3fe,nop
	st_v	v3,$20100050
	add	#1,r1
	bra	eq,`L1_206,nop
	jsr	$20300fdc,nop
	jsr	$20300fd8,nop
	jsr	`L1_30e,nop
`L1_ca:
	jsr	$20300fdc,nop
	jsr	$20300fd8,nop
	mv_s	#$20100070,r30
	mv_s	#$201000d0,r31
	st_s	#5,rc0
	ld_s	$20100020,r4
`L1_e6:
{	bra	c0ne,`L1_e6
	ld_v	(r31),v0
	add	#16,r31
}
{	addr	#0,rx
	dec	rc0
}
{	st_v	v0,(r30)
	add	#16,r30
}
	st_s	r4,$20100024
	jsr	`L1_3fe,nop
	ld_v	$201000d0,v0
	nop
	cmp	r1,r0
	bra	le,`L1_10e,nop
	jsr	`L1_3da,nop
`L1_10e:
	ld_v	$20100080,v0
	ld_s	$20100074,r4
	ld_s	$20100088,r31
	bits	#1,>>#0,r4
	and	#3,r31,r28
	ls	>>r28,r4,r4
	mv_s	#$20100350,r3
	mv_s	#64,r5
{	mv_s	#$20100240,r2
	btst	#7,r31
}
	bra	eq,`L1_142
	jsr	`L1_630,nop
	nop
	bra	`L1_148
`L1_142:
	jsr	`L1_9ca,nop
	nop
`L1_148:
	st_s	r0,$20100080
	neg	r28
	ld_v	$20100070,v0
	ls	>>r28,r6,r6
	add	r6,r1
`L1_158:
	cmp	r2,r1
	bra	lt,`L1_166,nop
	sub	r2,r1
	add	r3,r1
	bra	`L1_158,nop
`L1_166:
	st_s	r1,$20100074
	sub	r30,r30
	btst	#4,r31
	jsr	ne,`L1_332,nop
	btst	#5,r31
	jsr	ne,`L1_348,nop
	btst	#6,r31
	jsr	ne,`L1_360,nop
	ld_s	$20100020,r28
	nop
	add	#1,r28
	jsr	ne,`L1_30e,nop
	jsr	`L1_398,nop
	jsr	`L1_3b6,nop
	ld_v	$201000c0,v0
	ld_s	$20100050,r4
	btst	#10,r31
	bra	eq,`L1_1a6,nop
	add	r30,r3
	bra	`L1_1ae,nop
`L1_1a6:
	btst	#11,r31
	bra	eq,`L1_1ae,nop
	add	r30,r0
`L1_1ae:
	ld_s	$20100044,r2
	bits	#15,>>#0,r4
	and	#$ff000000,r2,r2
	asl	#14,r4
	or	#1,<>#0,r2
{	jsr	`L1_8c2
	mv_s	#64,r7
}
	mv_s	#$20100350,r5
	mv_s	#$201005d0,r6
	mv_s	#96,r1
	lsr	#2,r1,r0
	ld_s	$20100024,r31
	ld_s	$20100030,r4
	mul	r31,r1,>>#0,r1
{	jsr	$20300fd0
	sub	r3,r3
}
	mv_s	#$20100070,r2
	add	r4,r1
	ld_s	$20100020,r31
	nop
	add	#1,r31
	bra	ne,`L1_ca,nop
`L1_206:
	ld_s	$20100050,r4
	ld_s	$20100044,r31
	bits	#15,>>#0,r4
	btst	#4,r31
	bra	eq,`L1_288,nop
	mv_s	#$20000000,r0
	lsr	#24,r31,r2
	asl	#24,r2
	mv_s	#$40000000,r3
{	jsr	`L1_8c2
	mv_s	#64,r7
}
	mv_s	#$20100450,r5
	asl	#14,r4
	ld_s	$2010006c,r0
	nop
{	jsr	$20100740
	mv_s	#64,r1
}
	mv_s	#$201003d0,r2
	mv_s	#$20100450,r3
	ld_v	$20100060,v4
	nop
	mv_s	#$20100450,r2
	copy	r18,r1
	mv_s	#128,r3
	mul	r3,r1,>>#0,r1
{	jsr	$20300fd0
	sub	r3,r3
}
	mv_s	#32,r0
	add	r16,r1
	add	#1,r18
	cmp	r18,r17
	bra	ne,`L1_284,nop
	sub	r18,r18
`L1_284:
	st_v	v4,$20100060
`L1_288:
	ld_s	$20100044,r31
	nop
	btst	#5,r31
	bra	eq,`L1_2f6,nop
	ld_s	$20100050,r4
	nop
	bits	#15,>>#0,r4
	mv_s	#$201005d0,r6
	mv_s	#$20000000,r0
	mv_s	#$40000000,r3
	lsr	#24,r31,r2
	asl	#24,r2
	or	#1,<>#-1,r2
{	jsr	`L1_8c2
	mv_s	#64,r7
}
	mv_s	#$20100550,r5
	asl	#14,r4
	ld_v	$20100050,v3
	nop
	mv_s	#$201004d0,r2
	copy	r15,r1
	mv_s	#128,r3
	mul	r3,r1,>>#0,r1
{	jsr	$20300fd0
	sub	r3,r3
}
	mv_s	#32,r0
	add	r14,r1
	add	#1,r15
	and	#15,r15,r15
	st_v	v3,$20100050
`L1_2f6:
	mv_s	#12,r0
{	jsr	$20300fd4
	sub	r3,r3
}
	mv_s	#$20100040,r2
	ld_s	$20100010,r1
	pop	v7,rz
	nop
	rts	nop
`L1_30e:
	push	v7,rz
	mv_s	#$20100240,r5
{	jsr	`L1_71c
	ld_v	$201000d0,v0
}
	ld_s	$201000e4,r4
	ld_s	$201000e8,r6
	or	r0,r0
	jsr	ne,`L1_3da,nop
	pop	v7,rz
	nop
	rts	nop
`L1_332:
	push	v6,rz
	ld_v	$201000b0,v0
	jsr	`L1_964,nop
	pop	v6,rz
	copy	r1,r30
	rts
	st_s	r0,$201000b0
	nop
`L1_348:
	ld_s	$2010008c,r1
	btst	#12,r31
	bra	eq,`L1_356,nop
	add	r30,>>#14,r1
`L1_356:
	mv_s	#$20100350,r0
	jmp	`L1_97e,nop
`L1_360:
	push	v7,rz
	ld_v	$20100090,v0
	ld_v	$201000a0,v1
	btst	#8,r31
	bra	eq,`L1_376,nop
	add	r30,r4
	bra	`L1_37e,nop
`L1_376:
	btst	#9,r31
	bra	eq,`L1_37e,nop
	add	r30,r5
`L1_37e:
	jsr	`L1_83c
	mv_s	#64,r8
	mv_s	#$20100350,r7
	pop	v7,rz
	nop
	rts
	st_v	v0,$20100090
	nop
`L1_398:
	mv_s	#64,r1
	mv_s	#$20100350,r2
	ld_s	$201000c8,r0
	jmp	`L1_a2a
	mv_s	#$201003d0,r3
	ld_s	$201000cc,r4
	nop
`L1_3b6:
	mv_s	#$40000000,r0
	ld_s	$201000c4,r5
	ld_s	$201000cc,r4
	sub	r5,r0
	mv_s	#$20100350,r2
	jmp	`L1_a2a
	mv_s	#$201004d0,r3
	mv_s	#64,r1
`L1_3da:
	mv_s	#-2,r1
	ld_s	$20100020,r2
	ld_s	$201000d0,r4
	ld_s	$20100040,r3
	neg	r2
	and	r1,<>r2,r3
{	st_s	r3,$20100040
	sub	r0,r0
}
	rts
	st_s	r4,$201000d4
	st_s	r0,$201000e0
`L1_3fe:
	ld_s	$20100028,r31
	ld_s	$20100030,r29
	msb	r31,r1
{	rts	eq
	mv_s	#-2,r27
	sub	#1,r1
}
{	st_s	r1,$20100020
	sub	r1,#0,r28
}
{	and	r27,<>r28,r31
	mv_s	#96,r30
}
{	st_s	r31,$20100028
	mul	r30,r1,>>#0,r1
}
{	jmp	$20300fcc
	mv_s	#24,r0
}
	add	r29,r1
	mv_s	#$201000d0,r2
`L1_438:
	lsr	#4,r0
	sub	#1,r0
{	st_s	r0,rc0
	sub_sv	v1,v1
}
`L1_440:
{	bra	c0ne,`L1_440
	st_v	v1,(r1)
	add	#16,r1
}
{	rts
	st_v	v1,(r1)
	add	#16,r1
}
{	addr	#0,rx
	dec	rc0
}
	nop
`L1_454:
	push	v7,rz
	copy	r13,r1
	jsr	$20300fcc
	mv_s	#$201005d0,r2
	mv_s	#64,r0
	ld_s	$20100050,r1
	st_s	#31,rc0
	lsr	#16,r1
{	mv_s	#$201005d0,r0
	asl	#14,r1
}
`L1_478:
	ld_sv	(r0),v1
	nop
{	bra	c0ne,`L1_478
	mul_sv	r1,v1,>>#30,v1
}
{	addr	#0,rx
	dec	rc0
}
{	st_sv	v1,(r0)
	add	#8,r0
}
	lsr	#1,r11,r0
	add	r0,r10,r1
	pop	v7,rz
	add	r0,r1,r2
	add	#256,r13
	cmp	r13,r1
	bra	ne,`L1_4b0,nop
{	jmp	$20300fe4
	sub	r0,r0
}
	mv_s	#3,r4
	mv_s	#160,r5
`L1_4b0:
	cmp	r13,r2
	rts	ne,nop
	copy	r10,r13
{	jmp	$20300fe4
	mv_s	#1,r0
}
	mv_s	#3,r4
	mv_s	#160,r5
	rts	nop
	ld_s	$2010002c,r0
	nop
	or	r0,r0
	rts	ne,nop
	st_v	v3,$201006f0
	st_v	v4,$20100700
	st_v	v5,$20100710
	st_v	v6,$20100720
	st_v	v7,$20100730
	ld_s	xybase,r0
	ld_s	uvbase,r1
	ld_s	xyctl,r2
	ld_s	uvctl,r3
	ld_s	rz,r4
	ld_s	rc0,r5
	ld_s	rx,r6
	ld_s	ru,r7
	st_v	v0,$201006d0
	st_v	v1,$201006e0
`L1_506:
	ld_s	commctl,r0
	nop
	btst	#15,r0
{	bra	ne,`L1_506,nop
	ld_s	commctl,r11
}
{	bits	#0,>>#14,r0
	ld_s	comminfo,r10
}
	or	r0,>>#-5,r11
	ld_s	$2010000c,r8
	nop
	or	r8,r8
	bra	ne,`L1_566,nop
	ld_v	$20100010,v0
	ld_s	$20100034,r5
	copy	r2,r8
{	mul	r5,r2,>>#1,r2
	eor	#1,r5
}
{	mv_s	#512,r6
	lsr	#9,r8
}
{	ld_s	$2010001c,r1
	add	r1,r2
}
{	st_s	r2,$20100008
	rot	<>r5,r6,r6
}
{	st_s	r5,$20100034
	or	r6,r1
}
	jsr	$20300fe4
	mv_s	#$8000002c,r0
	mv_s	#67,r4
`L1_566:
	jsr	`L1_0
	push	v2
	nop
	pop	v2
	ld_s	$20100008,r1
	jsr	$20300fd4
	mv_s	#64,r0
	mv_s	#$201005d0,r2
	add	#256,r1
	st_s	r1,$20100008
	sub	#1,r8
	bra	ne,`L1_598,nop
	st_s	#$8000000,intclr
`L1_598:
	st_s	r8,$2010000c
	jsr	$20300fd8,nop
	jsr	$20300fdc,nop
	st_s	r10,comminfo
	st_s	r11,commctl
	ld_v	$201006e0,v1
	ld_v	$201006d0,v0
	st_s	r7,ru
	st_s	r6,rx
	st_s	r5,rc0
	st_s	r4,rz
	st_s	r3,uvctl
	st_s	r2,xyctl
	st_s	r1,uvbase
	st_s	r0,xybase
	ld_v	$20100730,v7
	ld_v	$20100720,v6
	ld_v	$20100710,v5
{	ld_v	$20100700,v4
	rts
}
	ld_v	$201006f0,v3
	nop
	cmp	#160,r1
	bra	ne,`L1_606,nop
	st_v	v1,$20100010
	st_s	#$8000000,inten1set
	st_s	#0,$20100034
	rts	nop
`L1_606:
	cmp	#175,r1
	bra	ne,`L1_62e,nop
	mv_s	#0,r0
	or	r4,r4
	bra	eq,`L1_62a,nop
	push	v7,rz
{	jsr	$20300fe4
	sub_sv	v0,v0
}
	mv_s	#3,r4
	mv_s	#175,r5
	pop	v7,rz
	nop
	mv_s	#1,r0
`L1_62a:
	st_s	r0,$2010002c
`L1_62e:
	rts	nop
`L1_630:
	copy	r3,r7
	push	v1
	push	v7
	mv_s	#$40000000,r16
{	mv_s	r0,r12
	copy	r16,r17
}
{	mv_s	r16,r18
	lsr	#2,r5
}
	nop
{	st_s	r2,xybase
	copy	r16,r19
}
{	st_s	r5,rc0
	lsr	#13,r1
}
{	st_s	#0,ru
	lsr	#16,r12
}
	st_s	r12,rx
	st_s	r3,uvbase
	sub	#$10000,r1,r3
	asl	#14,r1
	asl	#14,r12
	asl	#16,r4
	addr	r4,rx
{	ld_w	(xy),r4
	addr	#$10000,rx
}
{	ld_w	(xy),r8
	addr	r3,rx
}
{	ld_w	(xy),r5
	addm	r1,r12,r13
	addr	#$10000,rx
}
{	ld_w	(xy),r9
	bits	#29,>>#0,r12
	addr	r3,rx
}
`L1_690:
{	ld_w	(xy),r6
	addm	r1,r13,r14
	bits	#29,>>#0,r13
	addr	#$10000,rx
}
{	ld_w	(xy),r10
	addm	r1,r14,r15
	bits	#29,>>#0,r14
	addr	r3,rx
}
{	ld_w	(xy),r7
	bits	#29,>>#0,r15
	addr	#$10000,rx
}
{	ld_w	(xy),r11
	sub_sv	v3,v4,v5
	addr	r3,rx
}
{	ld_w	(xy),r4
	mul_sv	v1,v5,>>#30,v6
	addr	#$10000,rx
}
{	ld_w	(xy),r8
	mul_sv	v2,v3,>>#30,v7
	add	r1,r15,r12
	addr	r3,rx
	dec	rc0
}
{	bra	c0ne,`L1_690
	ld_w	(xy),r5
	bits	#29,>>#0,r12
	addr	#$10000,rx
}
{	ld_w	(xy),r9
	addr	r3,rx
	add_sv	v6,v7
}
{	st_sv	v7,(uv)
	add	r1,r12,r13
	addr	#$40000,ru
}
	pop	v7
	pop	v1
	lsr	#16,r0
	lsr	#14,r1
	asl	#16,r5,r6
	mul	r1,r6,>>#16,r6
	nop
	add	r6,r0
	lsr	#16,r0,r6
	rts
	nop
	asl	#16,r0
`L1_71c:
	push	v7,rz
	mv_v	v0,v2
{	mv_s	#$400000,r7
	lsr	#13,r4
}
{	mul	r4,r7,>>#16,r7
	and	#3,r6,r28
}
{	mv_s	r9,r31
	copy	r9,r0
}
{	bits	#1,>>#0,r0
	subm	r9,r10,r6
}
	add	r0,r6
	add	#16,>>#-11,r7
	lsr	#15,r7
	add	#8,r7
	cmp	#1,r28
	bra	eq,`L1_758,nop
	lsr	#1,r7
	copy	r7,r29
	copy	r5,r30
	mv_s	#$20100130,r5
`L1_758:
	cmp	r7,r6
	bra	lt,`L1_774,nop
{	mv_s	r31,r1
	sub	r3,r3
}
	jsr	$20300fc8
	add	#3,r7,r0
{	mv_s	r5,r2
	lsr	#2,r0
}
	mv_s	#0,r0
	bra	`L1_7c0,nop
`L1_774:
	jsr	$20300fcc
{	mv_s	r31,r1
	add	#3,r6,r0
}
{	mv_s	r5,r2
	lsr	#2,r0
}
	sub	r6,r7
	add	r6,r5
	or	r11,r11
	bra	eq,`L1_7ae,nop
	copy	r11,r31
	sub	r31,r10,r6
	cmp	r7,r6
	bra	lt,`L1_774,nop
{	mv_s	r31,r1
	sub	r3,r3
}
	jsr	$20300fc8
	add	#3,r7,r0
{	mv_s	r5,r2
	lsr	#2,r0
}
	mv_s	#0,r0
	bra	`L1_7c0,nop
`L1_7ae:
	sub	r1,r1
	lsr	#2,r7,r0
`L1_7b4:
	st_s	r1,(r5)
	add	#4,r5
	sub	#1,r0
	bra	pl,`L1_7b4,nop
	mv_s	#1,r0
`L1_7c0:
	jsr	$20300fdc,nop
	cmp	#0,r28
	jsr	eq,`L1_7d0,nop
	pop	v7,rz
	nop
	rts	nop
`L1_7d0:
	ld_s	linpixctl,r2
	push	v3
	push	v0
	add	#3,r29
	lsr	#2,r29
	st_s	r29,rc0
	mv_s	#$20100130,r2
	mv_s	#$40000,r1
	sub	#8,r30,r3
	st_s	#$400000,linpixctl
`L1_7f6:
	ld_pz	(r2),v3
	add	#4,r2
	mul_p	r1,v3,>>#16,v3
	add	#8,r3
	asr	#31,r12,r8
	mul	r12,r12,>>#30,r12
	asr	#31,r13,r9
{	mul	r13,r13,>>#30,r13
	eor	r8,r12
}
	asr	#31,r14,r10
{	mul	r14,r14,>>#30,r14
	eor	r9,r13
}
	asr	#31,r15,r11
{	mul	r15,r15,>>#30,r15
	eor	r10,r14
}
{	addr	#0,rx
	dec	rc0
}
	bra	c0ne,`L1_7f6
	eor	r11,r15
	st_sv	v3,(r3)
{	rts
	pop	v0
}
	pop	v3
	st_s	r2,linpixctl
`L1_83c:
	ld_s	acshift,r28
{	st_s	#30,acshift
	sub_sv	v3,v3
}
	push	v7
{	subm	r30,r30,r30
	mv_s	#0,r29
	sub	#1,r8
}
{	st_s	r8,rc0
	copy	r7,r28
}
`L1_854:
{	ld_w	(r7),r10
	add	#2,r7
}
	mul	r4,r1,>>acshift,r8
	mul	r5,r1,>>acshift,r9
	add	r8,r0
{	sat	#31,r0,r0
	mul	r3,r10,>>#31,r10
}
	add	r0,r9
	sat	#31,r9,r9
	sub	r9,r10,r2
	sat	#31,r2,r2
	mul	r4,r2,>>acshift,r8
{	mv_s	r14,r13
	copy	r13,r12
}
{	mv_s	r15,r14
	add	r8,r1
}
	sat	#31,r1,r1
	cmp	#0,r6
	bra	ne,`L1_894
	add	r0,r0,r15
	bra	`L1_8a2
`L1_894:
	cmp	#1,r6
	bra	ne,`L1_89e
	add	r2,r2,r15
	bra	`L1_8a2
`L1_89e:
	add	r1,r1,r15
`L1_8a2:
	add	#1,r29
	bits	#1,>>#0,r29
	bra	ne,`L1_8b2,nop
{	st_sv	v3,(r28)
	copy	r7,r28
}
`L1_8b2:
{	bra	c0ne,`L1_854,nop
	addr	#0,rx
	dec	rc0
}
	pop	v7
	rts
	st_s	r28,acshift
	nop
`L1_8c2:
	st_s	#0,rx
	st_s	#0,ru
	st_s	r5,xybase
{	st_s	r6,uvbase
	lsr	#2,r7
}
	st_s	r7,rc0
{	mul	r4,r3,>>#30,r3
	sub_sv	v2,v2
}
	mv_s	#$40000000,r9
{	ld_sv	(xy),v1
	addr	#$40000,rx
	copy	r0,r8
}
	sub	r0,r9
	btst	#0,r2
	bra	eq,`L1_8f8,nop
	mul	r1,r3,>>#30,r3
	nop
`L1_8f8:
	mul_sv	r3,v2,>>#30,v2
	btst	#1,r2
	bra	eq,`L1_908,nop
	mv_s	r3,r8
	sub	r8,#0,r9
`L1_908:
	and	#$ff000000,r2,r11
{	ld_sv	(uv),v7
	addr	#$40000,ru
}
	mul_sv	r4,v2,>>#30,v3
`L1_91a:
	mul_sv	r11,v7,>>#30,v7
{	mul_sv	r5,v2,>>#30,v4
	ld_sv	(uv),v0
}
{	mul_sv	r6,v2,>>#30,v5
	addr	#$fffc0000,ru
}
{	mv_s	r17,r15
	copy	r16,r14
}
{	ld_sv	(xy),v1
	mul_sv	r7,v2,>>#30,v6
	addr	#$40000,rx
	add_sv	v3,v7
}
{	st_sv	v7,(uv)
	addr	#$80000,ru
	mul_sv	r11,v0,>>#30,v0
}
{	mul_sv	r4,v2,>>#30,v3
	mv_s	r25,r23
	addr	#0,rx
	dec	rc0
	copy	r24,r22
}
	bra	c0ne,`L1_91a
{	rts
	ld_sv	(uv),v7
	addr	#$fffc0000,ru
	add_sv	v5,v0
}
{	st_sv	v0,(uv)
	addr	#$80000,ru
}
	nop
`L1_964:
	add	r1,r0,r3
{	mv_s	r3,r0
	abs	r3
}
	sub	#$40000000,r3,r3
	mul	r2,r3,>>#31,r3
	rts
	sat	#31,r3,r1
	asl	#1,r1
`L1_97e:
{	subm	r5,r5,r5
	copy	r0,r4
}
{	st_s	#63,rc0
	sub_sv	v3,v3
}
	add	#16,>>#-12,r1
`L1_98e:
{	ld_w	(r0),r2
	subm	r3,r3,r3
}
	add	#2,r0
	asr	#16,r2
	mul	r1,r2,>>#16,r2
	mv_s	r14,r13
	sat	#16,r2,r2
	asl	#16,r2
{	addm	r3,r15,r14
	copy	r13,r12
}
{	mv_s	r2,r15
	add	#1,r5
}
	bits	#1,>>#0,r5
	bra	ne,`L1_9be,nop
{	st_sv	v3,(r4)
	copy	r0,r4
}
`L1_9be:
{	bra	c0ne,`L1_98e,nop
	addr	#0,rx
	dec	rc0
}
	rts
	nop
	nop
`L1_9ca:
	push	v1
	push	v7
	lsr	#2,r5
{	st_s	r3,uvbase
	sub	#1,r5
}
	st_s	r5,rc0
{	st_s	#0,ru
	lsr	#16,r0
}
	st_s	r0,rx
{	st_s	r2,xybase
	lsr	#13,r1
}
	asl	#16,r4
	addr	r4,rx
`L1_9ec:
{	ld_w	(xy),r4
	addr	r1,rx
}
{	ld_w	(xy),r5
	addr	r1,rx
}
{	ld_w	(xy),r6
	addr	r1,rx
}
{	bra	c0ne,`L1_9ec
	ld_w	(xy),r7
	addr	r1,rx
}
{	addr	#0,rx
	dec	rc0
}
{	st_sv	v1,(uv)
	addr	#$40000,ru
}
	pop	v7
	pop	v1
	lsr	#16,r0
	asl	#16,r5,r6
	mul	r1,r6,>>#16,r6
	nop
	add	r6,r0
	lsr	#16,r0,r6
	rts
	nop
	asl	#16,r0
`L1_a2a:
	nop
	mul	r4,r0,>>#30,r0
	lsr	#3,r1
	or	r0,r0
	rts	eq
{	st_s	r3,uvbase
	sub	#1,r1
}
	st_s	r1,rc0
	st_s	r2,xybase
	st_s	#0,rx
	st_s	#0,ru
{	ld_sv	(xy),v1
	addr	#$40000,rx
}
`L1_a50:
{	ld_sv	(uv),v2
	addr	#$40000,ru
}
	mul_sv	r0,v1,>>#30,v1
{	ld_sv	(xy),v3
	addr	#$40000,rx
}
{	ld_sv	(uv),v4
	addr	#$fffc0000,ru
	add_sv	v1,v2
}
	mul_sv	r0,v3,>>#30,v3
{	st_sv	v2,(uv)
	addr	#$40000,ru
	bra	c0ne,`L1_a50
}
{	rts
	ld_sv	(xy),v1
	addr	#$40000,rx
	dec	rc0
	add_sv	v3,v4
}
{	st_sv	v4,(uv)
	addr	#$40000,ru
}
	nop

	.segment	nisedx
	.origin	$20100000
	.align.v

	cmp	#1,r16
	add	#6,r4
	cmp	#1,r16
	add	#15,r8
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
{	mv_s	#$40000000,r4
	lsr	#3,r1
}
{	st_s	r3,uvbase
	sub	#1,r1
}
	st_s	r1,rc0
	sub	r0,r4,r1
	st_s	r2,xybase
	st_s	#0,rx
	st_s	#0,ru
{	ld_sv	(xy),v1
	addr	#$40000,rx
}
	ld_sv	(uv),v2
`L2_76a:
	mul_sv	r1,v1,>>#30,v1
{	mul_sv	r0,v2,>>#30,v2
	ld_sv	(xy),v3
	addr	#$40000,rx
}
	addr	#$40000,ru
{	ld_sv	(uv),v4
	addr	#$fffc0000,ru
	add_sv	v1,v2
}
{	mul_sv	r1,v3,>>#30,v3
	st_sv	v2,(uv)
	addr	#$40000,ru
}
{	mul_sv	r0,v4,>>#30,v4
	ld_sv	(xy),v1
	addr	#$40000,rx
}
{	bra	c0ne,`L2_76a
	addr	#$40000,ru
}
{	rts
	ld_sv	(uv),v2
	addr	#$fffc0000,ru
	dec	rc0
	add_sv	v3,v4
}
{	st_sv	v4,(uv)
	addr	#$40000,ru
}
	nop

	.segment	jumptabX
	.origin	$20300fc0

	.ds.s	13
