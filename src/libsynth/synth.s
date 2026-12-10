; synth: the synthesizer's program for the audio MPE: the MIDI parser, the
; note and PCM engines and effects, as overlays at one address (written
; from the SDK's synth.cof by tools/nuon-asmsrc.py; assembled with llama
; -fcoff and stripped to its exports with vmstrip -E)

	.import	_FXCode_size
	.import	_FXCode_start
	.import	_FXData_size
	.import	_FXData_start
	.import	_LoadBal_size
	.import	_LoadBal_start
	.import	_MIDICode_size
	.import	_MIDICode_start
	.import	_MIDIData_size
	.import	_MIDIData_start
	.import	_NoteMod_size
	.import	_NoteMod_start
	.import	_PCMCore_size
	.import	_PCMCore_start
	.import	_SynCore_size
	.import	_SynCore_start
	.import	_SynData_size
	.import	_SynData_start
	.import	_synthc_size
	.import	_synthc_start
	.import	_synthd_size
	.import	_synthd_start
	.export	_sdummy

_sdummy = $20100110

	.segment	synthd
	.origin	$20100000
	.align.v

	.dc.s	$80e00000,$401fc000,$80e80000,$ff,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,$31e1f01,$20000000,$20000000
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,$ff,0,0,0,0,0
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
	.dc.s	0,0,$4000,0,$ff843ff6,$88fffe,$ff103fd9,$11ffff8
	.dc.s	$fea33fa9,$1c5ffef,$fe3e3f66,$27affe2,$fde03f12,$33cffd2,$fd893eac,$40cffbf
	.dc.s	$fd393e36,$4e8ffa9,$fcf03db0,$5d0ff90,$fcad3d1a,$6c4ff75,$fc713c76,$7c2ff57
	.dc.s	$fc3a3bc3,$8cbff38,$fc0a3b02,$9deff16,$fbdf3a34,$afafef3,$fbba3959,$c1ffece
	.dc.s	$fb9b3872,$d4cfea7,$fb803780,$e80fe80,$fb6a3683,$fbbfe58,$fb5a357b,$10fdfe2e
	.dc.s	$fb4e3469,$1245fe04,$fb46334e,$1392fdda,$fb43322a,$14e4fdaf,$fb4330fe,$163afd85
	.dc.s	$fb482fcb,$1793fd5a,$fb502e90,$18f0fd30,$fb5c2d4f,$1a4ffd06,$fb6b2c08,$1bb0fcdd
	.dc.s	$fb7d2abb,$1d13fcb5,$fb92296a,$1e76fc8e,$fbaa2814,$1fdafc68,$fbc426bb,$213dfc44
	.dc.s	$fbe1255f,$229ffc21,$fc002400,$2400fc00,$fc21229f,$255ffbe1,$fc44213d,$26bbfbc4
	.dc.s	$fc681fda,$2814fbaa,$fc8e1e76,$296afb92,$fcb51d13,$2abbfb7d,$fcdd1bb0,$2c08fb6b
	.dc.s	$fd061a4f,$2d4ffb5c,$fd3018f0,$2e90fb50,$fd5a1793,$2fcbfb48,$fd85163a,$30fefb43
	.dc.s	$fdaf14e4,$322afb43,$fdda1392,$334efb46,$fe041245,$3469fb4e,$fe2e10fd,$357bfb5a
	.dc.s	$fe580fbb,$3683fb6a,$fe800e80,$3780fb80,$fea70d4c,$3872fb9b,$fece0c1f,$3959fbba
	.dc.s	$fef30afa,$3a34fbdf,$ff1609de,$3b02fc0a,$ff3808cb,$3bc3fc3a,$ff5707c2,$3c76fc71
	.dc.s	$ff7506c4,$3d1afcad,$ff9005d0,$3db0fcf0,$ffa904e8,$3e36fd39,$ffbf040c,$3eacfd89
	.dc.s	$ffd2033c,$3f12fde0,$ffe2027a,$3f66fe3e,$ffef01c5,$3fa9fea3,$fff8011f,$3fd9ff10
	.dc.s	$fffe0088,$3ff6ff84,0,$40000000,$fefaf6f2,$efebe7e4,$e0ddd9d6,$d2cfccc9
	.dc.s	$c6c2bfbc,$b9b6b3b1,$aeaba8a5,$a3a09d9b,$98969391,$8e8c8a87,$8583807e,$7c7a7875
	.dc.s	$73716f6d,$6b696765,$63615f5e,$5c5a5856,$5453514f,$4e4c4a49,$47454442,$403f3d3c
	.dc.s	$3a393736,$34333230,$2f2d2c2b,$29282725,$24232120,$1f1e1c1b,$1a191716,$15141312
	.dc.s	$100f0e0d,$c0b0a09,$8070605,$4030201

	.segment	synthc
	.origin	$20300000
	.align.v

	mv_s	#_synthc_start,r0
	mv_s	#_synthc_size,r1
	mv_s	#_synthd_start,r2
	mv_s	#_synthd_size,r3
	st_s	#0,$2010010c
	bra	`L2_3f0,nop
`L2_24:
	ld_v	$20100090,v0
	nop
	bits	#6,>>#9,r1
`L2_2e:
	ld_s	$20100080,r4
	nop
	sub	r0,r4,r2
	cmp	r2,r1
	bra	gt,`L2_2e,nop
	st_s	r4,$20100090
{	mv_s	#_MIDICode_start,r0
	jsr	`L2_274
}
	mv_s	#$203003f0,r1
	mv_s	#_MIDICode_size,r2
	jsr	`L2_476,nop
	jsr	`L2_274
	mv_s	#_NoteMod_start,r0
	mv_s	#_NoteMod_size,r2
	jsr	`L2_3f0,nop
	jsr	`L2_274
	mv_s	#_LoadBal_start,r0
	mv_s	#_LoadBal_size,r2
	bra	`L2_3f0,nop
	jsr	`L2_274
	mv_s	#_SynCore_start,r0
	mv_s	#_SynCore_size,r2
	jsr	`L2_3f0,nop
	jsr	`L2_274
	mv_s	#_PCMCore_start,r0
	mv_s	#_PCMCore_size,r2
	jsr	`L2_3f0,nop
	jsr	`L2_274
	mv_s	#_FXCode_start,r0
	mv_s	#_FXCode_size,r2
	bra	`L2_3f0,nop
	or	#1,<>#1,r0
`L2_c4:
	ld_s	commctl,r31
	nop
	btst	#15,r31
	bra	ne,`L2_c4,nop
	rts
	st_s	r4,commctl
	st_v	v0,commxmit
`L2_da:
	ld_s	commctl,r4
	nop
	btst	#31,r4
	bra	eq,`L2_da,nop
{	rts
	st_s	#16,intclr
}
	ld_v	commrecv,v0
	bits	#7,>>#16,r4
`L2_f4:
	push	v0
	push	v1
	ld_s	intsrc,r0
	ld_s	inten1,r1
	push	v4
	push	r31,cc,rzi1,rz
	and	r1,r0
	btst	#4,r0
{	bra	eq,`L2_20a,nop
	copy	r0,r31
}
	ld_s	commctl,r31
	ld_v	$201000c0,v4
	bits	#7,>>#16,r31
	st_s	#16,intclr
	cmp	#70,r31
	bra	ne,`L2_156,nop
	ld_v	commrecv,v0
{	ld_v	$201000d0,v1
	add	#16,r16
}
{	st_v	v0,(r17)
	sub	#4,r18
}
{	bra	le,`L2_148
	add	#16,r17
}
`L2_136:
{	bra	`L2_260
	st_v	v4,$201000c0
}
{	st_s	#70,commctl
	or	#3,<>#2,r16
}
	st_v	v4,commxmit
`L2_148:
	or	r6,r6
{	bra	ne,`L2_136
	sub_sv	v0,v0
}
{	bra	`L2_260
	st_v	v0,$201000d0
}
	mv_v	v1,v4
`L2_156:
	cmp	#67,r31
	bra	eq,`L2_26c,nop
	ld_v	$20100060,v1
	nop
	or	r7,r7
	bra	eq,`L2_182,nop
	sub	r5,r4,r16
	add	#256,r16
	and	#-2,<>#-8,r16
	cmp	#128,r16
	bra	lt,`L2_182,nop
	st_s	#16,inten1clr
`L2_182:
	ld_v	commrecv,v0
{	ld_s	$2010002c,r16
	or	r7,r7
}
	bra	ne,`L2_19c,nop
	asl	#25,r31
	or	r31,r0
	copy	r0,r7
	bits	#16,>>#8,r7
	add	#1,r7
`L2_19c:
	sub	#1,r7
	st_v	v0,$20100070
{	add	r16,r4,r1
	mv_s	r4,r31
}
	mv_s	#$20100070,r2
	jsr	`L2_31e
	mv_s	#$80000001,r3
	mv_s	#4,r0
	mv_s	r31,r4
	add	#16,r4
	and	#-2,<>#-8,r4
	st_s	r4,$20100060
	st_s	r7,$2010006c
	sub	r5,r4,r16
	add	#256,r16
	and	#-2,<>#-8,r16
	cmp	#128,r16
	ld_s	intsrc,r31
	bra	le,`L2_20a,nop
	ld_v	$20100100,v4
	sub_sv	v0,v0
	cmp	r16,r17
	ld_s	$20100108,r4
	bra	gt,`L2_20a,nop
	cmp	#3,r4
	bra	gt,`L2_20a,nop
	jsr	`L2_c4
	or	#1,<>#-13,r4
	or	#1,<>#8,r3
	add	#1,r17
	st_s	r17,$20100104
	nop
`L2_20a:
	ld_v	$20100060,v1
	btst	#27,r31
	bra	eq,`L2_260,nop
	add	#250,r6
	st_s	r6,$20100068
	ld_s	$20100080,r4
	st_s	#$8000000,intclr
	add	#1,r4
	st_s	r4,$20100080
	ld_s	$20100040,r5
	nop
	add	#32,r5
	and	#-2,<>#-13,r5
	st_s	r5,$20100040
	ftst	#511,r5
	bra	ne,`L2_260
	bits	#3,>>#9,r5
	sub	#1,r5,r6
	and	#15,r6,r7
	add	#1,r7,r4
	st_s	r4,$20100048
	nop
`L2_260:
	pop	r31,cc,rzi1,rz
	pop	v4
{	rti	(rzi1)
	pop	v1
}
	pop	v0
	nop
`L2_26c:
	bra	`L2_260
	ld_v	commrecv,v0
	nop
`L2_274:
	mv_s	#$203003f0,r1
	mv_s	#$201000e0,r4
	mv_s	#1,r3
{	st_s	r3,(r4)
	add	#4,r4
}
{	st_s	r0,(r4)
	add	#4,r4
}
{	st_s	r1,(r4)
	add	#4,r4
}
	st_s	r2,(r4)
	bra	`L2_29c
	add	#15,r2
	and	#-16,r2,r2
	bra	`L2_2a2
	nop
`L2_29c:
	mv_s	#0,r4
	or	#1,<>#-13,r4
`L2_2a2:
{	mv_s	r1,r2
	add	#15,r2,r5
}
{	mv_s	r0,r1
	and	#-16,r5,r5
}
	mv_s	#$20500600,r3
	push	v0
	copy	r1,r7
	bits	#3,>>#28,r7
	cmp	#4,r7
	bra	eq,`L2_2d6
	add	r5,r0,r7
	bits	#7,>>#0,r7
	cmp	#248,r7
	bra	le,`L2_2d2,nop
	add	#4,r5
`L2_2d2:
	sub	#256,r3
`L2_2d6:
	mv_s	#256,r6
	cmp	r6,r5
	bra	ge,`L2_2e2,nop
	mv_s	r5,r6
`L2_2e2:
	asl	#14,r6,r0
`L2_2e6:
	ld_s	(r3),r7
	or	r4,r0
{	ld_s	sp,r7
	btst	#4,r7
}
	bra	ne,`L2_2e6,nop
{	st_v	v0,(r7)
	add	#16,r3
}
	st_s	r7,(r3)
	sub	#16,r3
	sub	r6,r5
	bra	gt,`L2_2d6
	add	r6,r1
	add	r6,r2
`L2_306:
	ld_s	(r3),r7
	nop
	bits	#4,>>#0,r7
	bra	ne,`L2_306,nop
	pop	v0
	rts	nop
`L2_316:
	bra	`L2_320
`L2_318:
	sub	r3,r3
	or	#1,<>#1,r3
`L2_31e:
	bra	`L2_32a
`L2_320:
	mv_s	r0,r4
	asl	#16,r0
	rts	eq,nop
	or	#1,<>#-13,r0
`L2_32a:
	push	v1
	btst	#31,r1
	mv_s	#$20500600,r5
	bra	eq,`L2_33e,nop
	mv_s	#$20500500,r5
`L2_33e:
	ld_s	mdmactl,r4
	ld_s	odmactl,r6
	nop
	or	r6,r4
	btst	#4,r4
	bra	ne,`L2_33e,nop
	and	#1,r3,r4
	asl	#4,r4
	add	#$201000a0,r4,r4
	st_v	v0,(r4)
	add	#16,r5
	st_s	r4,(r5)
	sub	#16,r5
	btst	#31,r3
	bra	eq,`L2_378,nop
`L2_36c:
	ld_s	(r5),r4
	nop
	bits	#4,>>#0,r4
	bra	ne,`L2_36c,nop
`L2_378:
	rts
	pop	v1
	nop
	bra	`L2_36c
	push	v1
	mv_s	#$20500500,r5
	bra	`L2_36c
	push	v1
	mv_s	#$20500600,r5
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
{	mv_s	#$20100bf0,r4
	msb	r0,r2
}
{	sub	#8,r2,r3
	subm	r1,r2,r1
}
{	mv_s	#$40000000,r5
	as	>>r3,r0,r3
}
	add	r3,r4
{	ld_b	(r4),r3
	copy	r0,r4
}
	add	#29,r1
	lsr	#3,r3
	or	#1,<>#3,r3
	mul	r3,r4,>>r2,r4
	nop
	sub	r4,r5,r4
	mul	r4,r3,>>#29,r3
	nop
	mul	r3,r0,>>r2,r0
	rts
	sub	r0,r5,r0
	mul	r3,r0,>>#29,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
`L2_3f0:
	st_s	#$20301000,sp
	st_s	#$400000,linpixctl
	st_s	#32,odmactl
	st_s	#96,mdmactl
	ld_s	$20100008,r1
	nop
`L2_40e:
	copy	r1,r9
	jsr	`L2_316
	mv_s	#8,r0
	mv_s	#$20100120,r2
	ld_w	$20100120,r0
	nop
	lsr	#24,r0
	cmp	#171,r0
	bra	eq,`L2_436,nop
	mv_s	#$f0080000,r1
	bra	`L2_40e,nop
`L2_436:
	ld_s	$20100130,r8
	nop
	bits	#15,>>#0,r8
	add	#3,r8
	lsr	#2,r8
	ld_s	$20100000,r10
	nop
	add	#$27000,r10,r10
	st_s	r10,$20100008
`L2_454:
	copy	r9,r1
	jsr	`L2_316
	mv_s	#1,r0
	mv_s	#$20100120,r2
	mv_s	r10,r1
	jsr	`L2_318
	mv_s	#1,r0
	mv_s	#$20100120,r2
	sub	#1,r8
	bra	ne,`L2_454
	add	#4,r10
`L2_476:
	add	#4,r9
	jsr	`L2_4e0,nop
	jsr	`L2_764,nop
	ld_s	$20100008,r1
	jsr	`L2_316
	mv_s	#16,r0
	mv_s	#$20100a20,r2
	mv_s	#-1,r0
	st_s	#3,rc0
	mv_s	#$201000f0,r8
`L2_49e:
	st_s	r0,(r8)
	bra	c0ne,`L2_49e
	dec	rc0
	add	#4,r8
	ld_s	$20100008,r0
	st_s	#0,$201000f0
	st_s	r0,$201000f4
	ld_s	$20100108,r4
	nop
	cmp	#255,r4
	bra	eq,`L2_4d4,nop
	or	#1,<>#-13,r4
	jsr	`L2_c4
	sub_sv	v0,v0
	mv_s	#$deadbabe,r0
`L2_4d4:
	mv_s	#$ab120170,r31
	bra	`L2_24,nop
	add	r0,r0
`L2_4e0:
	ld_s	$20100000,r4
	ld_s	$2010000c,r5
	nop
	st_s	r5,$20100108
	push	v0,rz
	add	#0,r4,r5
	st_s	r5,$20100038
	add	#$4800,r4,r5
	st_s	r5,$2010003c
	add	#$f000,r4,r5
	st_s	r5,$2010000c
	add	#$b000,r4,r5
	st_s	r5,$20100010
	add	#16,>>#-9,r5
	st_s	r5,$20100014
	add	#$7000,r4,r5
	st_s	r5,$2010001c
	add	#$9000,r4,r5
	st_s	r5,$20100024
	add	#$4a00,r4,r5
	st_s	r5,$2010002c
	add	#$4b00,r4,r5
	st_s	r5,$20100028
	st_s	#31,rc0
	mv_s	#$20100230,r12
	mv_s	r12,r4
	sub_sv	v0,v0
`L2_562:
{	bra	c0ne,`L2_562
	dec	rc0
}
	st_v	v0,(r4)
	add	#16,r4
	st_s	#31,rc0
	ld_s	$20100004,r1
`L2_574:
	jsr	`L2_318
	mv_s	#64,r0
	mv_s	r12,r2
	bra	c0ne,`L2_574
	dec	rc0
	add	#256,r1
	st_s	#736,rc0
	ld_s	$2010000c,r1
`L2_58e:
	dec	rc0
	jsr	`L2_318
	mv_s	r12,r2
	mv_s	#32,r0
	add	#128,r1
	bra	c0ne,`L2_58e,nop
	st_s	#96,rc0
	ld_s	$20100010,r1
`L2_5aa:
	jsr	`L2_318
	mv_s	r12,r2
	mv_s	#32,r0
	bra	c0ne,`L2_5aa
	add	#128,r1
	dec	rc0
	st_s	#64,rc0
	ld_s	$20100038,r1
`L2_5c4:
	jsr	`L2_318
	mv_s	r12,r2
	mv_s	#32,r0
	bra	c0ne,`L2_5c4
	add	#128,r1
	dec	rc0
	ld_s	$2010003c,r1
	jsr	`L2_318
	mv_s	#64,r0
	mv_s	r12,r2
	ld_s	$20100004,r1
	nop
	add	#32,r1
	st_s	r1,$20100040
	st_s	#$203000f4,intvec1
	mv_s	#0,r0
	st_s	r0,$20100048
	st_s	r0,$20100068
	mv_s	#$8000010,r24
	st_s	r24,intclr
	st_s	r24,inten1
	st_s	#85,intctl
	pop	v0,rz
	nop
	rts	nop
	push	v7,rz
	msb	r0,r1
	bra	eq,`L2_674,nop
	sub	#1,r1
	mv_s	#$608,r0
	or	r1,>>#-4,r0
	jsr	`L2_67c,nop
	st_s	#$2043,commctl
	jsr	`L2_73c
	mv_s	#$80000000,r4
	mv_s	#$20002100,r5
	st_s	#$2043,commctl
	jsr	`L2_73c
	mv_s	#$80000008,r4
	mv_s	#$48000000,r5
	st_s	#$2043,commctl
	jsr	`L2_73c
	mv_s	#$8000000c,r4
	mv_s	#0,r5
`L2_674:
	pop	v7,rz
	nop
	mv_s	#1,r0
	rts	nop
`L2_67c:
	push	v0,rz
`L2_67e:
	ld_s	commctl,r1
	nop
	btst	#15,r1
	bra	ne,`L2_67e,nop
	st_s	#$2045,commctl
	mv_s	#6,r1
	jsr	`L2_6e4,nop
	mv_s	#16,r4
`L2_69c:
	mv_s	#4,r1
	btst	#15,r0
	bra	eq,`L2_6a8,nop
	or	#1,<>#0,r1
`L2_6a8:
	rot	#31,r0,r0
	jsr	`L2_6e4,nop
	or	#1,<>#-1,r1
	jsr	`L2_6e4,nop
	sub	#1,r4
	bra	ne,`L2_69c,nop
	and	#-2,<>#-2,r1
	jsr	`L2_6e4,nop
	and	#-2,<>#-1,r1
	jsr	`L2_6e4,nop
	or	#1,<>#-2,r1
	jsr	`L2_6e4,nop
	or	#1,<>#-1,r1
	jsr	`L2_6e4,nop
	pop	v0,rz
	nop
	rts	nop
`L2_6e4:
	push	v1
	push	v0,rz
	mv_s	#33,r4
	jsr	`L2_73c,nop
	jsr	`L2_750,nop
	and	#$f000ffff,r5,r5
	or	#$1110000,r5,r5
	btst	#0,r1
	bra	eq,`L2_70e,nop
	or	#1,<>#15,r5
`L2_70e:
	btst	#1,r1
	bra	eq,`L2_718,nop
	or	#1,<>#11,r5
`L2_718:
	btst	#2,r1
	bra	eq,`L2_722,nop
	or	#1,<>#7,r5
`L2_722:
	mv_s	#$80000021,r4
	jsr	`L2_73c,nop
	mv_s	#135,r4
`L2_730:
	sub	#1,r4
	bra	ne,`L2_730,nop
	pop	v0,rz
	pop	v1
	rts	nop
`L2_73c:
	ld_s	commctl,r0
	nop
	btst	#15,r0
	bra	ne,`L2_73c,nop
	rts
	st_v	v1,commxmit
	nop
`L2_750:
	ld_s	commctl,r4
	nop
	btst	#31,r4
	bra	eq,`L2_750,nop
	rts
	ld_v	commrecv,v1
	nop
`L2_764:
	ld_s	$20100000,r4
	push	v0,rz
	add	#$4000,r4,r5
	st_s	r5,$20100050
	add	#$5000,r4,r5
	st_s	r5,$20100018
	add	#$6000,r4,r5
	st_s	r5,$20100020
	sub_sv	v0,v0
	mv_s	#16,r5
	mv_s	#$20100230,r6
`L2_79a:
	sub	#1,r5
	bra	ne,`L2_79a
	st_v	v0,(r6)
	add	#16,r6
	ld_s	$20100050,r4
	jsr	`L2_318
	mv_s	#$20100230,r2
{	mv_s	#4,r0
	add	#496,r4,r1
}
	st_s	#16,rc0
	ld_s	$20100020,r1
`L2_7c4:
	jsr	`L2_318
	mv_s	#$20100230,r2
	mv_s	#32,r0
	bra	c0ne,`L2_7c4
	add	#128,r1
	dec	rc0
	st_s	#30,rc0
	ld_s	$20100018,r1
`L2_7e2:
	jsr	`L2_318
	mv_s	#$20100230,r2
	mv_s	#32,r0
	bra	c0ne,`L2_7e2
	add	#128,r1
	dec	rc0
	pop	v0,rz
	nop
	rts	nop
	add	r0,r0

	.segment	SynData
	.origin	$20100cf0
	.align.v

	.dc.s	0,0,$3ffffe4a,$40cf91c,$94235cf,$f70183,$f8170f67,$2d5a01bc
	.dc.s	$fd77fb70,$126025dc,$fbee,$135f,$2016fe68,$fd0203f5,$12dd1b1e,$fe32ff3c
	.dc.s	$67e113e,$168afef7,$15407b4,$f4812b8,$2d8,$8200d8c,$fde0000,0

	.segment	MIDIScra
	.origin	$20100120
	.align.v

	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	1,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0

	.segment	SynCore
	.origin	$203003f0
	.align.v

	push	v0,rz
`L5_2:
	ld_s	$20100a60,r9
	ld_s	$20100094,r8
	jsr	`L5_8c0
{	st_s	r9,$20100a5c
	bits	#7,>>#16,r8
}
	st_s	r8,$2010021c
	jsr	`L5_19a,nop
	or	r7,r7
	bra	lt,`L5_12e
	jsr	$2030037e,nop
{	jsr	`L5_1d6
	ld_s	$201001dc,r9
}
	ld_s	$2010021c,r31
{	ld_sv	$201001c0,v4
	and	#7,r9,r30
}
`L5_3c:
	jsr	$2030037e
	ld_v	$201000c0,v1
	ld_s	$2010021c,r29
	or	r6,r6
	bra	gt,`L5_3c
	mv_s	#$20100120,r30
	mv_s	#$201001a0,r31
	or	r29,r29
	bra	lt,`L5_12e
	st_s	#4,rc0
`L5_62:
{	ld_v	(r31),v0
	dec	rc0
	add	#16,r31
}
{	bra	c0ne,`L5_62
	ld_v	(r31),v1
	add	#16,r31
}
{	st_v	v0,(r30)
	add	#16,r30
}
{	st_v	v1,(r30)
	add	#16,r30
}
	jsr	`L5_1a0
	st_s	#$20100230,uvbase
	st_s	#3,svshift
{	jsr	`L5_35a
	ld_s	$2010015c,r8
}
	ld_sv	$20100140,v4
{	st_s	#$a00000,uvctl
	and	#7,r8,r30
}
	jsr	$2030037e
	st_s	#0,rx
	st_s	#0,ru
{	jsr	`L5_1d6
	ld_s	$201001dc,r9
}
	ld_s	$2010021c,r31
{	ld_sv	$201001c0,v4
	and	#7,r9,r30
}
	ld_s	$2010015c,r30
	st_s	#$201005c0,xybase
	or	r30,r30
	bra	eq,`L5_184
	btst	#11,r8
	jsr	ne,`L5_5e8
	ld_b	$2010014b,r1
	ld_s	$20100a54,r11
{	jsr	`L5_4bc
	ld_w	$20100198,r17
}
	ld_w	$20100144,r18
	st_s	#2,svshift
	btst	#14,r8
{	jsr	ne,`L5_592
	ld_b	$2010014f,r5
}
	ld_b	$2010014e,r4
	st_s	#0,rx
	btst	#15,r8
	jsr	ne,`L5_6d8
	st_s	#0,rx
	ld_sv	$20100160,v6
	jsr	`L5_8ea
	st_s	#0,rx
	st_s	#0,ru
`L5_122:
	ld_s	$2010021c,r31
	nop
	or	r31,r31
	bra	ge,`L5_3c,nop
`L5_12e:
	ld_s	$20100a48,r30
	nop
	asl	#8,r30,r1
	mv_s	#64,r0
	mv_s	#$20100720,r2
	ld_s	$2010001c,r3
	jsr	$20300318
	add	r3,r1
	mv_v	v0,v2
	mv_v	v2,v0
	add	#272,r2
	ld_s	$20100024,r3
{	jsr	$20300318
	asl	#9,r30,r1
}
	add	r3,r1
	mv_v	v0,v2
	mv_v	v2,v0
	jsr	$20300318
	add	#256,r2
	add	#256,r1
	add	#1,r30
	cmp	#4,r30
{	bra	ne,`L5_2,nop
	st_s	r30,$20100a48
}
	pop	v0,rz
	nop
	rts	nop
`L5_184:
	ld_s	$2010019c,r30
	ld_s	$20100a60,r28
	neg	r30
	mv_s	#-2,r25
	bra	`L5_122
	and	r25,<>r30,r28
	st_s	r28,$20100a60
`L5_19a:
{	bra	`L5_1b0
	sub	#1,r8,r7
}
`L5_1a0:
	ld_s	$20100a5c,r28
	ld_s	$20100038,r29
	msb	r28,r7
	sub	#1,r7
	rts	lt
`L5_1b0:
{	st_s	r7,$2010021c
	sub	r7,#0,r30
}
	mv_s	#-2,r25
	and	r25,<>r30,r28
{	st_s	r28,$20100a5c
	asl	#7,r7
}
	sub	r3,r3
{	bra	$20300320
	mv_s	#29,r0
}
	add	r29,r7,r1
	mv_s	#$201001a0,r2
`L5_1d6:
{	rts	eq
	ld_v	$201001a0,v3
	or	r31,r31
}
{	rts	lt
	st_s	r20,$20100a54
}
	ld_sv	$20100208,v7
	btst	#12,r9
{	bra	ne,`L5_23a
	sat	#16,r29,r27
}
{	mv_s	#0,r1
	asl	#15,r27
}
{	mv_s	r17,r2
	sub	r30,r27
}
	mul	r28,r27,>>acshift,r27
{	ld_p	$20100210,v0
	add	r28,r29
}
	add	r27,r30
{	st_sv	v7,$20100208
	mul	r30,r0,>>#34,r0
}
{	ld_w	$201001e0,r29
	mul	r30,r1,>>#29,r1
	or	r31,r31
}
{	bra	eq,`L5_232
	mul	r0,r17,>>acshift,r2
}
{	bra	lt,`L5_22c
	lsr	#2,r29
}
{	mul	r31,r29,>>acshift,r30
	add	r17,r2
}
	mv_s	#$40000000,r3
	sub	r31,r3
`L5_22c:
	add	r3,r30
	mul	r30,r2,>>acshift,r2
	nop
`L5_232:
	lsr	#1,r2
	sat	#31,r2,r2
	asl	#1,r2
`L5_23a:
{	st_s	r2,$20100218
	lsr	#24,r2,r20
}
{	st_s	r1,$20100214
	cmp	#35,r20
}
	bra	le,`L5_254
	add	#8,r20
	lsr	#27,r2,r27
	add	#9,r20
`L5_254:
	btst	#14,r9
	bra	le,`L5_25c,nop
	add	r27,r20
`L5_25c:
	push	v0,rz
	add	r12,r15,r5
	mv_s	#$201004f0,r22
	btst	#29,r12
{	bra	ne,`L5_27c
	lsr	#1,r16
}
	mv_s	#$203006a0,r24
	copy	r9,r0
	mv_s	#$2030068c,r24
`L5_27c:
	bits	#1,>>#6,r0
	bra	eq,`L5_296,nop
{	jsr	`L5_2da,nop
	mv_s	r15,r25
}
	pop	v0,rz
	st_v	v5,$20100a30
{	rts	nop
	st_s	r27,$20100a50
}
`L5_296:
	halt
	nop
	nop
`L5_29c:
	and	#3,r5,r31
	add	#8,r28
	mv_s	r5,r1
{	mv_s	r6,r2
	sub	r3,r3
}
	bra	$20300320
	lsr	#2,r28,r0
	mv_s	r5,r1
`L5_2b0:
	add	#$201000c0,r4,r4
	and	#3,r5,r31
	add	#8,r28
	mv_s	r6,r1
	mv_s	r5,r0
	lsr	#2,r28,r2
	and	#-4,r0,r0
	st_v	v0,(r4)
	or	#3,<>#2,r0
	rts
	st_s	#70,commctl
	st_v	v0,commxmit
`L5_2da:
	sub_sv	v0,v0
	st_v	v0,$201000d0
	add	r25,r20,r29
{	push	v0,rz
	cmp	r13,r29
}
	bra	le,`L5_32e
	copy	r20,r21
	btst	#8,r9
{	bra	eq,`L5_346,nop
	sub	r25,r13,r21
}
	add	#2,r5
`L5_2f8:
{	jsr	(r24)
	mv_s	r21,r28
}
	mv_s	r22,r6
{	mv_s	#0,r4
	add	r28,r6,r23
}
{	mv_s	r14,r28
	add	r31,r22
}
	add	#24,r23,r6
{	jsr	(r24)
	and	#-16,<>#0,r6
}
{	mv_s	#16,r4
	addm	r28,r12,r5
	sub	r21,r20,r28
}
{	mv_s	r6,r23
	add	#16,r3
}
	pop	v0,rz
	add	r31,r23
	rts	nop
`L5_32e:
	cmp	r14,r29
	bra	le,`L5_33e
	cmp	r14,r15
	bra	gt,`L5_33e
	bra	`L5_2f8
	sub	r25,r14,r21
	nop
`L5_33e:
	cmp	r14,r15
	bra	lt,`L5_346,nop
	add	#2,r5
`L5_346:
{	mv_s	#0,r4
	jsr	(r24)
}
	mv_s	r20,r28
	mv_s	r22,r6
	pop	v0,rz
	nop
	rts
	mv_s	#0,r23
	add	r31,r22
`L5_35a:
	nop
	rts	eq
	nop
	lsr	#0,r16
	copy	r8,r0
	push	v0,rz
{	st_s	#0,ru
	bits	#1,>>#6,r0
}
	bra	eq,`L5_416,nop
	ld_v	$20100a30,v5
	ld_s	$20100a50,r27
	st_s	r22,xybase
	st_s	#$800000,xyctl
	sub_sv	v0,v0
	btst	#8,r8
{	bra	eq,`L5_41c
	and	#3,r22,r31
}
{	st_s	#0,ru
	asl	#16,r31
}
{	st_s	r31,rx
	cmp	#0,r23
}
	bra	ne,`L5_3aa
{	jsr	`L5_442,nop
	st_s	r20,rc0
}
	bra	`L5_3ee,nop
`L5_3aa:
{	jsr	`L5_442,nop
	st_s	r21,rc0
}
	and	#3,r23,r31
	asl	#16,r31
{	st_s	r31,rx
	subm	r21,r20,r28
	and	#3,<>#0,r21
}
{	st_s	r23,xybase
	sub	r21,#4,r21
}
{	ld_b	(xy),r19
	and	#3,<>#0,r21
	addr	#$10000,rx
}
{	ld_b	(xy),r31
	addr	#$10000,rx
	neg	r21
}
{	jsr	`L5_442
	asl	#16,r21
}
{	addr	#$10000,rx
	lsr	#8,r31
}
{	st_s	r28,rc0
	addr	r21,ru
	or	r31,r19
}
`L5_3ee:
	ld_w	$20100198,r28
	pop	v0,rz
	lsr	#8,r28
{	st_s	r28,ru
	lsr	#16,r18,r30
}
{	addr	r30,ru
	lsr	#2,r20
}
{	rts
	ld_s	(uv),r19
}
	st_s	#$a00000,xyctl
{	st_sv	v4,$20100140
	add	#1,r20
}
`L5_416:
{	rts	nop
	mv_s	#32,r20
}
`L5_41c:
{	jsr	`L5_442,nop
	st_s	r21,rc0
}
	sub	r21,r20,r0
	bra	le,`L5_3ee
	asl	#16,r21
	st_s	r21,ru
	st_s	r0,rc0
	mv_s	#0,r1
`L5_432:
{	bra	c0ne,`L5_432
	st_s	r1,(uv)
}
	addr	#$10000,ru
	dec	rc0
	bra	`L5_3ee
	and	#-8,<>#0,r8
`L5_442:
{	ld_b	(xy),r24
	addr	#$10000,rx
	copy	r19,r31
}
{	ld_b	(xy),r25
	addr	#$10000,rx
}
{	ld_b	(xy),r26
	addr	#$10000,rx
}
{	ld_b	(xy),r27
	addr	#$10000,rx
}
	nop
{	rts	c0eq
	mul_sv	v6,v6,>>#30,v3
}
	nop
`L5_468:
{	st_s	r31,(uv)
	mul_sv	v6,v3,>>#30,v7
	addr	#$10000,ru
	copy	r31,r0
}
{	ld_b	(xy),r24
	addr	#$10000,rx
	dec	rc0
}
{	ld_b	(xy),r25
	mul_sv	r16,v7,>>#30,v7
	addr	#$10000,rx
	dec	rc0
}
{	ld_b	(xy),r26
	addr	#$10000,rx
	dec	rc0
}
{	ld_b	(xy),r27
	addr	#$10000,rx
	dec	rc0
	add_sv	v0,v7
}
{	bra	c0ne,`L5_468
	st_s	r28,(uv)
	addr	#$10000,ru
	add	r28,r29
}
{	rts
	st_s	r29,(uv)
	mul_sv	v6,v6,>>#30,v3
	addr	#$10000,ru
	add	r29,r30
}
{	st_s	r30,(uv)
	addr	#$10000,ru
	add	r30,r31
}
{	st_s	r31,(uv)
	addr	#$10000,ru
}
`L5_4bc:
{	mv_s	#32,r0
	btst	#14,r8
}
	bra	eq,`L5_4ce
	lsr	#16,r18,r2
	st_s	r2,ru
	add	#4,r0
`L5_4ce:
	st_s	r0,rc0
	mv_s	#$20100a68,r4
{	mv_s	#$ffff,r15
	copy	r2,r5
}
{	mv_s	#$20000000,r1
	lsr	#7,r5,r12
}
{	ld_s	(uv),r28
	addm	r4,r12,r6
	lsr	#13,r17,r3
}
	add	#8,r6,r7
	asl	#5,r3,r11
{	st_s	#$fffe0000,rx
	add	r2,r11
}
`L5_506:
{	ld_sv	(r7),v6
	addr	#$10000,ru
	asl	#22,r5
}
{	ld_sv	(r6),v5
	addm	r3,r2,r2
	lsr	#3,r5
}
{	ld_s	(uv),r29
	mul_sv	r5,v6,>>#30,v6
	sub	r5,r1,r5
	addr	#$10000,ru
}
{	ld_s	(uv),r30
	mul_sv	r5,v5,>>#30,v5
	and	r15,r2,r5
	addr	#$10000,ru
	dec	rc0
}
{	ld_s	(uv),r31
	bra	c0ne,`L5_506
	lsr	#7,r5,r12
	addr	#$fffd0000,ru
}
{	st_s	r13,(xy)
	addm	r4,r12,r6
	addr	r3,ru
	add_sv	v6,v5
}
{	ld_s	(uv),r28
	dotp	v7,v5,>>svshift,r13
	add	#8,r6,r7
	addr	#$20000,rx
}
	lsr	#16,r11,r0
	st_s	r13,(xy)
	mv_s	r11,r2
	ld_v	$20100120,v3
	ld_sv	$20100140,v4
	add	r0,r15
	sub	r13,r15,r0
	bra	le,`L5_588
	st_s	#$20100830,uvbase
	asl	#16,r2,r18
	add	r14,r0,r15
`L5_588:
	rts
	st_sv	v4,$20100140
	st_v	v3,$20100120
`L5_592:
{	ld_s	(xy),r16
	mul	r5,r4,>>acshift,r4
	addr	#$20000,rx
}
{	ld_s	(xy),r17
	addr	#$20000,rx
}
{	ld_s	(xy),r18
	addr	#$20000,rx
}
{	ld_s	(xy),r19
	addr	#$20000,rx
	add	r16,r17
}
{	ld_s	(xy),r24
	addr	#$20000,rx
	add	r17,r18
}
	add	r18,r19,r3
{	st_s	#32,rc0
	mul	r4,r3,>>acshift,r30
}
`L5_5c2:
{	bra	c0ne,`L5_5c2
	ld_s	(xy),r24
	mul	r5,r24,>>acshift,r22
	addr	#$fff80000,rx
	add	r24,r3
}
{	ld_s	(xy),r16
	addr	#$fffc0000,rx
	dec	rc0
	sub	r16,r3
}
{	rts	nop
	st_s	r31,(xy)
	mul	r4,r3,>>acshift,r30
	add	r22,r30,r31
	addr	#$e0000,rx
}
`L5_5e8:
	mul	#10,r1,>>#24,r1
	sub_sv	v7,v7
	add	#$20100cf0,r1,r1
{	ld_w	(r1),r20
	add	#2,r1
}
{	ld_w	(r1),r21
	add	#2,r1
}
{	ld_w	(r1),r22
	add	#2,r1
}
{	ld_w	(r1),r23
	add	#2,r1
}
{	ld_w	(r1),r24
	copy	r20,r28
}
{	st_s	#4,rc1
	copy	r21,r27
}
{	mv_s	r22,r26
	copy	r23,r25
}
	mv_s	#-4,r3
{	st_s	r11,rc0
	asl	#16,r3
}
`L5_622:
{	ld_v	(uv),v3
	addr	#$40000,ru
}
{	bra	c0ne,`L5_622
	ld_v	(uv),v4
	addr	#$40000,ru
}
{	st_sv	v3,(xy)
	addr	#$20000,rx
	dec	rc0
}
{	st_sv	v4,(xy)
	addr	#$20000,rx
	dec	rc0
}
`L5_63c:
	st_s	#0,rx
	st_s	r11,rc0
{	st_s	r3,ru
	add	#1,>>#-16,r3
}
{	ld_sv	(xy),v1
	addr	#$20000,rx
}
{	ld_sv	(xy),v3
	addr	#$20000,rx
}
{	ld_sv	(xy),v4
	addr	#$20000,rx
	dec	rc1
}
`L5_65c:
{	ld_sv	(xy),v1
	dotp	v1,v5,>>svshift,r0
	add	r0,r1
}
{	dotp	v3,v6,>>svshift,r1
	addr	#$20000,rx
	add	r1,r2
}
{	st_s	r2,(uv)
	dotp	v4,v7,>>svshift,r2
	addr	#$40000,ru
	dec	rc0
}
{	ld_sv	(xy),v3
	dotp	v3,v5,>>svshift,r0
	add	r0,r1
}
{	dotp	v4,v6,>>svshift,r1
	addr	#$20000,rx
	dec	rc0
	add	r1,r2
}
{	st_s	r2,(uv)
	dotp	v1,v7,>>svshift,r2
	addr	#$40000,ru
	dec	rc0
}
{	bra	c0ne,`L5_65c
	ld_sv	(xy),v4
	dotp	v4,v5,>>svshift,r0
	add	r0,r1
}
{	dotp	v1,v6,>>svshift,r1
	addr	#$20000,rx
	add	r1,r2
}
{	st_s	r2,(uv)
	dotp	v3,v7,>>svshift,r2
	addr	#$40000,ru
}
{	mv_s	r30,r31
	add	r0,r1
}
{	mv_s	r29,r30
	add	r1,r2
}
{	st_s	r2,(uv)
	copy	r28,r29
}
{	mv_s	r27,r28
	copy	r26,r27
}
	mv_s	r25,r26
{	bra	c1ne,`L5_63c
	mv_s	r24,r25
	copy	r23,r24
}
{	mv_s	r22,r23
	copy	r21,r22
}
{	rts	nop
	mv_s	r20,r21
	sub	r20,r20
}
`L5_6d8:
	push	v0,rz
{	jsr	`L5_860
	ld_sv	$20100168,v7
}
{	ld_b	$2010016e,r31
	rot	#3,r8,r8
}
	lsr	#2,r24
{	mul	r31,r31,>>acshift,r4
	asl	#1,r31
}
{	bra	lt,`L5_712
	mv_s	#$40000000,r18
	add	r21,r24,r0
}
{	mv_s	r18,r3
	asl	#2,r0,r24
}
{	st_sv	v6,$20100160
	lsr	#1,r18,r13
}
	neg	r4
	sub	r4,r3
	sub	r31,r3
`L5_712:
	add	r4,r31
	mul	r31,r0,>>acshift,r16
	mv_s	#$9d495,r12
	ld_w	$2010018c,r20
{	ld_b	$20100192,r21
	add	r3,r16
}
{	ld_v	$20100170,v7
	mul	r16,r30,>>acshift,r19
}
	mul	r21,r20,>>acshift,r20
	ld_v	$20100180,v6
	mul	r19,r20,>>acshift,r20
	rot	#29,r8,r8
	add	r20,r19
	cmp	r12,r19
{	bra	ge,`L5_760
	asl	#8,r28,r23
}
{	mv_s	#$3c28f5c2,r14
	lsr	#24,r28,r22
}
	asl	#24,r22
	mv_s	#$c9000000,r22
{	mv_s	#$20b9e400,r23
	copy	r12,r19
}
`L5_760:
	cmp	r14,r19
	bra	lt,`L5_768,nop
	mv_s	r14,r19
`L5_768:
	st_s	r19,$20100a4c
{	mv_s	#$3243f6a8,r14
	cmp	r13,r19
}
	bra	lt,`L5_782
	mv_s	#$fcdd2f1a,r16
	copy	r19,r20
	sub	r20,r18,r20
`L5_782:
{	mv_s	#$10deda3e,r17
	asl	#1,r20
}
	mul	r20,r20,>>acshift,r12
	mul	r20,r14,>>acshift,r4
	mul	r20,r12,>>acshift,r3
	mul	r16,r12,>>acshift,r12
	mul	r3,r17,>>acshift,r14
	add	r4,r12
	add	r12,r14
	mul	r14,r14,>>acshift,r15
	mul	r14,r22,>>acshift,r12
{	jsr	$203003a0
	add	r18,r15,r16
}
	lsr	#1,r16
{	mv_s	#29,r1
	sub	r12,r16,r0
}
	sub	r15,r18,r3
	sub	#30,r1
{	mul	r23,r14,>>acshift,r12
	cmp	r13,r19
}
{	bra	lt,`L5_7d8
	ls	>>r1,r0,r16
}
	mul	r3,r16,>>acshift,r20
{	mul	r16,r12,>>acshift,r12
	sub	r29,#0,r3
}
	neg	r20
`L5_7d8:
{	mv_s	#$40000000,r17
	add	r20,r20,r13
}
{	mul	r20,r20,>>acshift,r2
	asl	#1,r12
}
{	mul	r12,r12,>>acshift,r16
	sub	r13,r3,r13
}
	asr	#5,r13
	add	r2,r16
{	ld_s	(xy),r0
	subm	r30,r16,r15
	add	r16,r17
}
{	ld_b	$20100193,r1
	lsr	#1,r17
}
	sub	r20,r17
	mul	r1,r17,>>#31,r17
	asr	#5,r15
	subm	r31,r17,r14
{	st_s	#32,rc0
	addr	#$fffe0000,rx
	asr	#5,r14
}
`L5_818:
{	st_s	r19,(xy)
	mul	r31,r0,>>acshift,r18
	asl	#1,r24,r19
}
{	mul	r29,r24,>>acshift,r1
	addr	#$40000,rx
	dec	rc0
	add	r25,r19
}
{	ld_s	(xy),r0
	mul	r30,r25,>>acshift,r2
	add	r14,r31
}
{	bra	c0ne,`L5_818
	sub	r1,r18
}
{	mv_s	r24,r25
	addm	r13,r29,r29
	sub	r2,r18
}
{	mv_s	r18,r24
	addm	r15,r30,r30
	addr	#$fffe0000,rx
	add	r18,r19
}
	pop	v0,rz
	st_s	r19,(xy)
{	rts
	st_v	v7,$20100170
}
	st_s	r24,$20100180
	st_s	r25,$20100184
`L5_860:
	and	#7,r8,r0
	cmp	#2,r0
{	bra	ne,`L5_872
	sub	r24,r27,r21
}
{	rts	nop
	mul	r26,r21,>>#33,r21
}
`L5_872:
	cmp	#5,r0
	bra	ne,`L5_88c
	mv_s	#$55000000,r1
	mv_s	#0,r21
	sub	#1,>>#-16,r25
	rts	ne,nop
	rts
	and	#-8,<>#0,r8
	add	#2,r8
`L5_88c:
	cmp	#4,r0
	bra	ne,`L5_8ac
	sub	r24,r1
	mul	r28,r1,>>acshift,r21
	mv_s	#$3c000000,r2
	add	r21,r24,r1
	sub	r2,r1
	rts	lt,nop
	rts
	and	#-8,<>#0,r8
	add	#5,r8
`L5_8ac:
	cmp	#3,r0
	bra	ne,`L5_8ba
	sub	r24,#0,r21
{	rts	lt,nop
	mul	r29,r21,>>#33,r21
}
`L5_8ba:
	rts
	mv_s	r24,r21
	neg	r21
`L5_8c0:
	mv_s	#$20100830,r0
	mv_s	#$20100720,r1
{	st_s	#15,rc0
	sub_sv	v1,v1
}
`L5_8d2:
{	bra	c0ne,`L5_8d2
	st_v	v1,(r0)
	add	#16,r0
}
{	st_v	v1,(r0)
	add	#16,r0
}
{	rts	nop
	st_v	v1,(r1)
	dec	rc0
	add	#16,r1
}
`L5_8ea:
	push	v0,rz
{	jsr	`L5_860
	ld_sv	$20100150,v6
}
	ld_sv	$20100158,v7
	lsr	#2,r24
{	mv_s	r24,r13
	add	r21,r24
}
	bra	gt,`L5_90a
	asl	#2,r24
	asr	#5,r21,r14
	mv_s	#0,r8
	mv_s	#0,r24
`L5_90a:
	st_s	r8,$2010015c
	st_sv	v6,$20100150
	ld_s	$20100a48,r27
	ld_s	$2010019c,r1
	ld_s	$20100038,r29
	asl	#7,r1
{	jsr	$2030031e
	mv_s	#29,r0
}
{	mv_s	#$20100120,r2
	sub	r3,r3
}
	add	r29,r1
{	ld_s	$20100194,r26
	or	r8,r8
}
{	bra	eq,`L5_946
	ld_p	$20100148,v4
	cmp	#3,r27
}
{	bra	ne,`L5_976
	ld_w	$2010014c,r19
}
`L5_946:
{	st_s	#32,rc0
	bits	#12,>>#0,r8
}
{	mv_s	#$40000000,r12
	lsr	#4,r24,r2
}
{	ld_s	$2010003c,r1
	mul	r19,r2,>>#48,r2
}
	ld_s	$2010019c,r31
	abs	r2
{	jsr	`L5_a0c
	mv_s	#1,r0
	asl	#16,r2
}
	asl	#2,r31
{	addm	r31,r1,r1
	or	r8,r2
}
`L5_976:
	add	r12,r26
{	mul	r26,r13,>>acshift,r13
	sub	r16,r12
}
{	mv_s	#$540000,r21
	mul	r26,r14,>>acshift,r14
}
{	mv_s	#$ffab0000,r20
	mul	r19,r16,>>acshift,r6
}
{	ld_s	(xy),r24
	mul	r19,r12,>>acshift,r7
	addr	#$20000,rx
}
	pop	v0,rz
{	ld_s	(xy),r24
	mul	r13,r24,>>acshift,r12
	addr	#$20000,rx
}
	addr	r21,rx
`L5_9a8:
{	ld_s	(xy),r25
	mul	r6,r12,>>acshift,r4
	addr	#$10000,rx
	add	r14,r13
}
{	ld_s	(xy),r26
	mul	r7,r12,>>acshift,r5
	addr	r20,rx
	add	r30,r2
}
{	ld_v	(uv),v7
	mul	r13,r24,>>acshift,r12
	addr	#$fffc0000,ru
	add	r31,r3
}
{	st_v	v0,(uv)
	mul	r18,r4,>>acshift,r0
	addr	#$80000,ru
	dec	rc0
	add	r4,r25
}
{	bra	c0ne,`L5_9a8
	ld_s	(xy),r24
	mul	r18,r5,>>acshift,r1
	addr	r21,rx
	add	r5,r26
}
{	st_s	r25,(xy)
	mul	r17,r4,>>acshift,r2
	addr	#$10000,rx
	add	r28,r0
}
{	st_s	r26,(xy)
	mul	r17,r5,>>acshift,r3
	addr	#$10000,rx
	add	r29,r1
}
{	rts
	add	r30,r2
}
{	addr	#$fffc0000,ru
	add	r31,r3
}
	st_v	v0,(uv)
`L5_a0c:
	push	v1
{	mv_s	r0,r4
	sub	r3,r3
}
	st_s	r2,$20100a44
	bra	$2030032c
	asl	#16,r0
	mv_s	#$20100a44,r2
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0

	.segment	PCMCore
	.origin	$203003f0
	.align.v

	push	v0,rz
	jsr	$2030037e
	st_s	#$900000,xyctl
	st_s	#$900000,uvctl
`L6_16:
	mv_s	#$20100230,r2
	mv_s	#$20100050,r1
	ld_s	(r1),r1
	jsr	$20300316
	add	#496,r1
	mv_s	#3,r0
	ld_v	$20100230,v1
	nop
	or	r4,r4
	bra	ne,`L6_16,nop
	mv_s	#$20100230,r2
	jsr	$20300318
	add	#4,r1
	mv_s	#1,r0
	st_s	r6,$20100054
	st_s	#0,rv
	st_s	#0,ry
	mv_s	#$20100a48,r0
	mv_s	#0,r1
	st_s	r1,(r0)
`L6_5e:
{	jsr	`L6_4ce
	ld_s	$20100054,r31
}
	nop
	st_s	r31,$20100058
	jsr	`L6_1f0,nop
	add	#1,r1
	bra	eq,`L6_110,nop
	jsr	$2030037e
	mv_s	#$201001dc,r14
	ld_w	(r14),r14
	jsr	`L6_224
	ld_s	$201001b0,r20
	ld_v	$201001a0,v4
`L6_90:
	jsr	$2030037e
	mv_s	#$20100120,r30
	mv_s	#$201001a0,r31
	st_s	#4,rc0
`L6_a4:
{	bra	c0ne,`L6_a4
	ld_v	(r31),v0
	add	#16,r31
}
	dec	rc0
{	st_v	v0,(r30)
	add	#16,r30
}
	jsr	`L6_1f0,nop
	jsr	$2030037e
	mv_s	#$2010015c,r14
	mv_s	#$20100134,r15
	st_s	#3,svshift
{	jsr	`L6_296
	ld_w	(r14),r14
}
	ld_w	(r15),r15
	nop
	mv_s	#$201001dc,r14
	ld_s	$201001e0,r31
	ld_w	(r14),r14
	or	r31,r31
{	jsr	ge,`L6_224
	ld_s	$201001b0,r20
}
	ld_v	$201001a0,v4
	nop
	jsr	`L6_3d2
	st_s	#0,rx
	st_s	#0,ru
	ld_s	$201001e0,r31
	nop
	or	r31,r31
	bra	ge,`L6_90,nop
`L6_110:
	mv_s	#$201003f0,r5
	mv_s	#$20100720,r6
	mv_s	#$1000000,r28
	mv_s	#$2010009c,r0
	ld_s	(r0),r0
	nop
	ld_s	$2010005c,r29
	mul	r0,r28,>>#30,r28
	asl	#6,r29,r1
	mv_s	#16,r0
	ld_s	$20100018,r3
	jsr	$20300318
	mv_s	r5,r2
	add	r3,r1
	add	#1,r29
	cmp	#30,r29
	bra	lt,`L6_152,nop
	mv_s	#0,r29
`L6_152:
	st_s	r29,$2010005c
	asl	#6,r29,r1
	mv_s	#16,r0
	ld_s	$20100018,r3
	jsr	$20300316
	mv_s	r5,r2
	add	r3,r1
	st_s	#32,rc0
`L6_16e:
	ld_sv	(r6),v3
{	ld_w	(r5),r8
	add	#2,r5
}
{	sat	#30,r14,r14
	dec	rc0
}
{	subm	r8,r12,r12
	sat	#30,r15,r15
}
{	addm	r8,r13,r13
	sat	#30,r12,r12
}
	sat	#30,r13,r13
{	bra	c0ne,`L6_16e
	mul_sv	r28,v3,>>#24,v3
}
	nop
{	st_sv	v3,(r6)
	add	#8,r6
}
	ld_s	$20100a48,r30
	nop
	asl	#8,r30,r1
	mv_s	#64,r0
	ld_s	$20100020,r3
	jsr	$20300318
	mv_s	#$20100720,r2
	add	r3,r1
	add	#1,r30
	cmp	#4,r30
{	bra	ne,`L6_5e,nop
	st_s	r30,$20100a48
}
	mv_s	#$20100230,r2
	mv_s	#0,r4
	mv_s	#1,r5
	ld_s	$20100054,r6
	ld_s	$20100050,r1
	st_v	v1,(r2)
	jsr	$20300318
	add	#496,r1
	mv_s	#3,r0
	pop	v0,rz
	nop
	rts	nop
`L6_1f0:
	ld_s	$20100058,r31
	ld_s	$20100050,r29
	msb	r31,r1
{	rts	eq
	mv_s	#-2,r27
	sub	#1,r1
}
{	st_s	r1,$201001e0
	sub	r1,#0,r28
}
	and	r27,<>r28,r31
{	st_s	r31,$20100058
	asl	#6,r1
}
{	jmp	$20300316
	mv_s	#16,r0
}
	add	r29,r1
	mv_s	#$201001a0,r2
`L6_224:
	lsr	#24,r14,r0
	add	#5,r0
{	addm	r0,r20,r6
	asl	#1,r20,r1
}
{	addm	r16,r1,r1
	and	#2,r1,r2
}
	st_s	r2,$201001e4
{	ld_s	$201001b8,r9
	sub	r17,r6
}
{	bra	le,`L6_28e
	lsr	#1,r0
}
	mv_s	#$20100230,r2
	mv_s	#$201000a0,r3
	push	v3,rz
	mv_s	r0,r6
	sub	r20,r17,r0
	add	#1,r0
{	jsr	`L6_28e
	lsr	#1,r0
}
	sub	r0,r6
	mv_s	r0,r7
{	pop	v3,rz
	btst	#8,r9
}
{	bra	ne,`L6_28e
	asl	#2,r7,r2
}
{	mv_s	r16,r1
	add	#$20100230,r2,r2
}
{	mv_s	#$201000a0,r3
	copy	r6,r0
}
`L6_282:
{	mv_s	#0,r3
	bra	gt,`L6_282
}
{	st_s	r3,(r2)
	add	#4,r2
}
	sub	#1,r0
	rts	nop
`L6_28e:
	jmp	$20300316
	nop
	nop
`L6_296:
	mv_s	#$40000000,r16
	mv_s	#$20100134,r12
	mv_s	#$2010015c,r1
{	ld_w	(r12),r12
	copy	r16,r17
}
{	ld_w	(r1),r1
	copy	r16,r18
}
	nop
{	st_s	#$20100230,xybase
	copy	r16,r19
}
{	st_s	#8,rc0
	lsr	#13,r1
}
{	st_s	#0,ru
	lsr	#16,r12
}
	st_s	r12,rx
	st_s	#$201003b0,uvbase
	sub	#$10000,r1,r3
	ld_s	$20100164,r13
	asl	#14,r1
	asl	#14,r12
	asl	#15,r13
	addr	r13,rx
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
`L6_310:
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
	mul_sv	v1,v5,>>svshift,v6
	addr	#$10000,rx
}
{	ld_w	(xy),r8
	mul_sv	v2,v3,>>svshift,v7
	add	r1,r15,r12
	addr	r3,rx
	dec	rc0
}
{	bra	c0ne,`L6_310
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
	ld_s	$2010015c,r14
	ld_s	$20100134,r15
	ld_s	$20100130,r20
	ld_s	$20100124,r17
	lsr	#16,r14
	lsr	#16,r15
	asl	#8,r14
	add	r14,r15
	lsr	#16,r15,r0
	add	r0,r20
	sub	r17,r20,r1
{	bra	lt,`L6_3c8
	ld_s	$20100138,r0
}
	bits	#15,>>#0,r15
	asl	#16,r15
	btst	#8,r0
	bra	ne,`L6_3c8
	mv_s	r1,r20
	mv_s	#-2,r0
	ld_s	$20100160,r1
	ld_s	$20100054,r2
	neg	r1
	and	r0,<>r1,r2
	st_s	r2,$20100054
	rts	nop
`L6_3c8:
	rts
	st_s	r20,$20100130
	st_s	r15,$20100134
`L6_3d2:
	push	v0,rz
	ld_s	$20100160,r1
	ld_s	$20100050,r29
	asl	#6,r1
{	jsr	$20300318
	mv_s	#16,r0
}
	mv_s	#$20100120,r2
	add	r29,r1
	pop	v0,rz
	nop
	mv_s	#$20100142,r3
	mv_s	#$20100140,r21
	mv_s	#$2010013b,r22
	ld_b	(r3),r3
	ld_b	(r21),r21
{	ld_b	(r22),r22
	sub	r3,#$40000000,r1
}
	nop
{	ld_s	$20100138,r2
	sub	r21,#$40000000,r20
}
{	mul	r20,r22,>>#30,r22
	copy	r22,r23
}
	mul	r21,r23,>>#30,r23
	st_s	#8,rc0
{	st_s	#$201003b0,xybase
	mul_sv	r2,v5,>>#30,v5
}
{	st_s	#$20100720,uvbase
	mul	r2,r1,>>#30,r1
}
{	mv_s	#$ffe40000,r2
	mul	r3,r20,>>#30,r20
}
{	ld_sv	(xy),v1
	mul	r3,r21,>>#30,r21
}
	addr	#$200000,rx
`L6_464:
{	ld_sv	(uv),v6
	mul_sv	r4,v5,>>svshift,v2
	addr	#$40000,ru
}
{	ld_sv	(uv),v7
	mul_sv	r5,v5,>>svshift,v3
	addr	#$40000,ru
}
{	ld_sv	(uv),v6
	addr	#$fff80000,ru
	add_sv	v6,v2
}
{	st_sv	v2,(uv)
	mul_sv	r6,v5,>>svshift,v2
	addr	#$40000,ru
	add_sv	v7,v3
}
{	st_sv	v3,(uv)
	addr	#$80000,ru
}
{	ld_sv	(uv),v7
	mul_sv	r7,v5,>>svshift,v3
	addr	#$fffc0000,ru
	add_sv	v6,v2
}
{	st_sv	v2,(uv)
	addr	#$40000,ru
}
{	ld_sv	(xy),v6
	mul_sv	r1,v1,>>svshift,v7
	addr	r2,rx
	dec	rc0
	add_sv	v7,v3
}
{	bra	c0ne,`L6_464
	st_sv	v3,(uv)
	addr	#$40000,ru
}
{	rts
	ld_sv	(xy),v1
	addr	#$1c0000,rx
	add_sv	v6,v7
}
{	st_sv	v7,(xy)
	addr	#$40000,rx
}
	nop
`L6_4ce:
	mv_s	#$20100720,r1
{	st_s	#7,rc0
	sub_sv	v1,v1
}
`L6_4da:
{	bra	c0ne,`L6_4da
	st_v	v1,(r1)
	add	#16,r1
}
{	st_v	v1,(r1)
	add	#16,r1
}
	dec	rc0
	mv_s	#$201003b0,r1
	st_s	#4,rc0
	dec	rc0
`L6_4f6:
{	bra	c0ne,`L6_4f6
	st_v	v1,(r1)
	add	#16,r1
}
{	st_v	v1,(r1)
	add	#16,r1
}
	dec	rc0
	rts	nop
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0

	.segment	FXCode
	.origin	$203003f0
	.align.v

{	mv_s	#_FXData_start,r0
	jsr	$20300290
}
	mv_s	#$20100cf0,r1
	mv_s	#_FXData_size,r2
	mv_s	#0,r30
	st_s	r30,$20100a48
`L7_1c:
	asl	#8,r30,r1
	mv_s	#64,r0
	ld_s	$2010001c,r3
	jsr	$20300316
	mv_s	#$20100720,r2
	add	r3,r1
	asl	#9,r30,r1
	mv_s	#64,r0
	ld_s	$20100024,r3
	jsr	$20300316
	mv_s	#$20100830,r2
	add	r3,r1
	asl	#9,r30,r1
	mv_s	#64,r0
	ld_s	$20100024,r3
	jsr	$20300316
{	mv_s	#$20100930,r2
	add	#256,r3
}
	add	r3,r1
	asl	#8,r30,r1
	mv_s	#64,r0
	ld_s	$20100020,r3
	jsr	$20300316
	mv_s	#$20100230,r2
	add	r3,r1
	st_s	#$a00000,uvctl
	st_s	#$a00000,xyctl
	st_s	#$20100830,xybase
	st_s	#$20100720,uvbase
	st_s	#0,rx
	st_s	#0,ru
	mv_s	#$20100230,r0
	ld_s	$20100098,r31
	ld_v	(uv),v2
{	ld_v	(xy),v3
	addr	#$40000,rx
}
{	st_s	#16,rc0
	mul_sv	r31,v2,>>#30,v2
}
`L7_c4:
{	ld_sv	(r0),v1
	mul_sv	r31,v3,>>#30,v3
	add	#8,r0
}
{	ld_sv	(r0),v4
	add	#8,r0
}
{	ld_v	(xy),v5
	addm	r6,r12,r12
	addr	#$fffc0000,rx
	add	r7,r13
}
{	st_v	v3,(xy)
	addm	r4,r8,r8
	addr	#$80000,rx
	add	r5,r9
}
{	ld_v	(xy),v3
	addm	r16,r10,r10
	addr	#$fffc0000,rx
	add	r17,r11
}
{	st_v	v2,(uv)
	mul_sv	r31,v5,>>#30,v5
	addr	#$40000,ru
	dec	rc0
}
{	bra	c0ne,`L7_c4
	ld_v	(uv),v2
}
{	addm	r18,r20,r20
	add	r19,r21
}
{	st_v	v5,(xy)
	mul_sv	r31,v2,>>#30,v2
	addr	#$80000,rx
}
	ld_s	$20100094,r0
	nop
	btst	#24,r0
	jsr	ne,`L7_1ce,nop
	btst	#25,r0
	jsr	ne,`L7_746,nop
	jsr	`L7_9b4
	st_s	#$a00000,uvctl
	st_s	#$a00000,xyctl
{	mv_s	#_FXData_start,r0
	jsr	$20300298
}
	mv_s	#$20100cf0,r1
	mv_s	#_FXData_size,r2
	mv_s	#$20100230,r0
	mv_s	#$20100720,r6
	st_s	#16,rc0
	ld_s	$20100044,r1
	ld_s	$20100a48,r30
`L7_16c:
	dec	rc0
	ld_v	(r6),v6
	add	#16,r6
	asl	#2,r24
	asl	#2,r25
	asl	#2,r26
	asl	#2,r27
	bra	c0ne,`L7_16c
	st_sv	v6,(r0)
	add	#8,r0
	add	r30,>>#-7,r1
	jsr	$20300318
	mv_s	#32,r0
	mv_s	#$20100230,r2
	add	#1,r30
	cmp	#4,r30
	bra	ne,`L7_1c
	bra	$20300024
	st_s	r30,$20100a48
	nop
`L7_1a8:
	asl	#16,r0
{	rts	eq,nop
	or	#1,<>#-13,r0
}
`L7_1b0:
	ld_s	odmactl,r4
	nop
	btst	#4,r4
	bra	ne,`L7_1b0,nop
	st_v	v0,(r3)
	st_s	r3,odmacptr
	rts	nop
`L7_1c6:
	asl	#16,r0
	bra	ne,`L7_1b0,nop
	rts	nop
`L7_1ce:
	push	v0,rz
	st_s	#3,svshift
	mv_s	#$a00000,r0
	st_s	r0,uvctl
	st_s	r0,xyctl
	st_s	#32,rc0
	mv_s	#$20100120,r22
	st_s	#$20100830,uvbase
	ld_v	$20100ea0,v0
	st_s	#0,ru
`L7_1fc:
{	ld_s	(uv),r0
	mul	r0,r3,>>acshift,r4
	addr	#$10000,ru
}
{	ld_s	(uv),r1
	mul	r1,r3,>>acshift,r5
	addr	#$30000,ru
	dec	rc0
}
	mul	r0,r2,>>acshift,r6
	mul	r1,r2,>>acshift,r7
{	bra	c0ne,`L7_1fc
	add	r4,r6
}
{	st_s	r6,(r22)
	addm	r5,r7,r7
	add	#4,r22
}
{	st_s	r7,(r22)
	add	#4,r22
}
	st_v	v0,$20100ea0
	mv_s	#$20100120,r20
	mv_s	#64,r25
	mv_s	#$20100cf0,r3
	ld_s	$2010000c,r21
	ld_s	$20100e80,r18
	jsr	`L7_520
	ld_s	$20100e38,r16
	ld_s	$20100e3c,r17
	jsr	`L7_4a6,nop
	st_s	r18,$20100e80
	mv_s	#$201001a0,r20
	mv_s	#$20100e40,r23
	mv_s	#$20100df8,r24
	mv_s	#32,r25
	mv_s	#$20100cf0,r3
	ld_s	$20100eb0,r0
	ld_s	$2010000c,r21
	st_s	r0,rc1
`L7_27e:
{	jsr	`L7_4a6
	ld_s	(r23),r18
}
{	ld_s	(r24),r16
	add	#4,r24
}
{	ld_s	(r24),r17
	dec	rc1
}
{	bra	c1ne,`L7_27e
	add	#16,r3
}
	add	#128,r20
	add	#4,r23
	jsr	$2030037e,nop
	ld_s	$20100eb0,r0
	jsr	`L7_4e2
	mv_s	#$201001a0,r20
	nop
	sub_sv	v1,v1
	sub_sv	v3,v3
	ld_s	$20100d70,r0
	ld_s	$20100d80,r1
	ld_s	$20100d90,r2
	ld_s	$20100da0,r3
	ld_s	$20100db0,r4
	ld_s	$20100dc0,r5
	copy	r1,r8
	copy	r0,r9
	copy	r3,r10
	copy	r2,r11
	copy	r5,r12
	copy	r4,r13
	jsr	`L7_58e
	st_s	#$201001a0,xybase
	mv_s	#$201005b4,r22
	st_s	#$201001a0,xybase
	st_s	#0,rx
	st_s	#$900000,uvctl
	st_s	#$20100120,uvbase
	mv_s	#$20100d70,r23
	ld_s	$20100eb0,r0
	nop
	st_s	r0,rc1
`L7_30e:
	jsr	`L7_5f6
	ld_v	(r23),v3
	dec	rc1
	bra	c1ne,`L7_30e
	st_v	v3,(r23)
	add	#16,r23
	st_s	#$a00000,uvctl
	mv_s	#$201001a0,r20
	mv_s	#$20100e40,r23
	mv_s	#$20100df8,r24
	mv_s	#32,r25
	mv_s	#$20100cf0,r3
	ld_s	$20100eb0,r0
	ld_s	$2010000c,r21
	st_s	r0,rc1
`L7_34e:
{	jsr	`L7_520
	ld_s	(r23),r18
}
{	ld_s	(r24),r16
	add	#4,r24
}
{	ld_s	(r24),r17
	dec	rc1
}
{	bra	c1ne,`L7_34e
	st_s	r18,(r23)
	add	#16,r3
}
	add	#128,r20
	add	#4,r23
	jsr	$2030037e,nop
	mv_s	#$201001a0,r20
	mv_s	#$20100e60,r23
	mv_s	#$20100e18,r24
	mv_s	#$20100cf0,r3
	ld_s	$20100eb4,r0
	nop
	add	r0,r0
	st_s	r0,rc1
`L7_38e:
{	jsr	`L7_4a6
	ld_s	(r23),r18
}
{	ld_s	(r24),r16
	add	#4,r24
}
{	ld_s	(r24),r17
	dec	rc1
}
{	bra	c1ne,`L7_38e
	add	#16,r3
}
	add	#128,r20
	add	#4,r23
	jsr	$2030037e,nop
	ld_s	$20100eb4,r0
	jsr	`L7_4e2
	mv_s	#$201001a0,r20
	add	r0,r0
	st_s	#$201001a0,xybase
	st_s	#0,rx
	ld_s	$20100df0,r14
	ld_s	$20100df4,r15
{	jsr	`L7_646
	ld_s	$20100eb4,r0
}
	st_s	#$201005c0,uvbase
	st_s	r0,rc1
{	jsr	`L7_646
	ld_s	$20100eb4,r0
}
	st_s	#$201005c4,uvbase
	st_s	r0,rc1
	mv_s	#$201001a0,r20
	mv_s	#$20100e60,r23
	mv_s	#$20100e18,r24
	mv_s	#$20100cf0,r3
	ld_s	$20100eb4,r0
	nop
	add	r0,r0
	st_s	r0,rc1
`L7_414:
{	jsr	`L7_520
	ld_s	(r23),r18
}
{	ld_s	(r24),r16
	add	#4,r24
}
{	ld_s	(r24),r17
	dec	rc1
}
{	bra	c1ne,`L7_414
	st_s	r18,(r23)
	add	#16,r3
}
	add	#4,r23
	add	#128,r20
	jsr	$2030037e,nop
	st_s	#$20100830,uvbase
	st_s	#16,rc0
	mv_s	#$201005c0,r22
	st_s	#0,ru
	ld_s	$20100eb8,r10
	ld_v	$20100e90,v1
	asr	#2,r10
`L7_452:
{	ld_v	(r22),v0
	addm	r6,r6,r8
	add	#16,r22
}
{	addm	r7,r7,r9
	add	r4,r8
}
{	mul_sv	r10,v0,>>svshift,v0
	add	r5,r9
}
	dec	rc0
	add	r0,r8
{	st_s	r8,(uv)
	addm	r0,r0,r8
	addr	#$10000,ru
	add	r1,r9
}
{	st_s	r9,(uv)
	addm	r1,r1,r9
	addr	#$30000,ru
	add	r6,r8
}
{	bra	c0ne,`L7_452
	mv_v	v0,v1
	addm	r7,r9,r9
	add	r2,r8
}
{	st_s	r8,(uv)
	addr	#$10000,ru
	add	r3,r9
}
{	st_s	r9,(uv)
	addr	#$30000,ru
}
	st_v	v1,$20100e90
	pop	v0,rz
	nop
	rts	nop
`L7_4a6:
	push	v0,rz
	sub	r18,r17,r7
	cmp	r25,r7
{	bra	ge,`L7_4d6
	mv_s	r25,r0
}
{	mv_s	r20,r2
	asl	#1,r18,r1
}
	add	r21,r1
{	jsr	`L7_1a8
	lsr	#1,r7,r0
}
	sub	r7,r25,r8
	asl	#1,r7,r5
{	mv_s	r8,r0
	asl	#1,r16,r1
}
{	addm	r20,r5,r2
	add	r21,r1
}
`L7_4d6:
{	jsr	`L7_1a8,nop
	lsr	#1,r0
}
	pop	v0,rz
	nop
	rts	nop
`L7_4e2:
	st_s	r0,rc1
	asl	#7,r0,r31
	sub	#72,r31,r30
	sub	#16,r31
	add	r20,r31
	add	r20,r30
`L7_4f6:
	dec	rc1
	st_s	#4,rc0
`L7_4fc:
{	ld_sv	(r30),v0
	dec	rc0
	sub	#8,r30
}
{	bra	c0ne,`L7_4fc
	ld_sv	(r30),v1
	sub	#8,r30
}
{	bra	c1ne,`L7_4f6
	st_v	v0,(r31)
	sub	#16,r31
}
{	st_v	v1,(r31)
	sub	#16,r31
}
	sub	#64,r30
	rts	nop
`L7_520:
	push	v0
	lsr	#3,r25,r0
	mv_s	r20,r31
	mv_s	r20,r30
	st_s	r0,rc0
`L7_52c:
{	ld_v	(r31),v0
	dec	rc0
	add	#16,r31
}
{	bra	c0ne,`L7_52c
	ld_v	(r31),v1
	add	#16,r31
}
{	st_sv	v0,(r30)
	add	#8,r30
}
{	st_sv	v1,(r30)
	add	#8,r30
}
	pop	v0
	nop
	push	v0,rz
{	mv_s	r20,r2
	sub	r18,r17,r7
}
	cmp	r25,r7
{	bra	ge,`L7_582
	mv_s	r25,r0
	asl	#1,r18,r1
}
	add	r25,r18
	add	r21,r1
{	jsr	`L7_1c6
	lsr	#1,r7,r0
}
	sub	r7,r25,r8
	asl	#1,r7,r5
{	mv_s	r8,r0
	addm	r16,r8,r18
	asl	#1,r16,r1
}
{	addm	r20,r5,r2
	add	r21,r1
}
`L7_582:
{	jsr	`L7_1c6,nop
	lsr	#1,r0
}
	pop	v0,rz
	nop
	rts	nop
`L7_58e:
	st_s	#33,rc0
	st_s	#0,rx
	mv_s	#$200000,r20
	mv_s	#$ff210000,r21
	sub_sv	v7,v7
`L7_5a4:
{	st_s	r19,(r22)
	dotp	v6,v0,>>svshift,r16
	add	#4,r22
}
{	ld_s	(xy),r24
	dotp	v6,v2,>>svshift,r18
	addr	r20,rx
	dec	rc0
}
{	ld_s	(xy),r25
	dotp	v7,v1,>>svshift,r17
	addr	r20,rx
}
{	ld_s	(xy),r26
	dotp	v7,v3,>>svshift,r19
	addr	r20,rx
}
{	ld_s	(xy),r27
	addr	r20,rx
	add	r16,r17
}
{	ld_s	(xy),r28
	addr	r20,rx
	add	r18,r19
}
{	ld_s	(xy),r29
	addr	r20,rx
}
{	bra	c0ne,`L7_5a4
	ld_s	(xy),r30
	addr	r20,rx
}
{	rts
	ld_s	(xy),r31
	addr	r21,rx
}
{	st_s	r17,(r22)
	add	#4,r22
}
	st_s	r19,(r22)
`L7_5f6:
	sub	r12,#$40000000,r19
	st_s	#32,rc0
	st_s	#0,ru
{	ld_w	(uv),r9
	addr	#$10000,ru
}
{	ld_w	(uv),r10
	addr	#$10000,ru
}
`L7_612:
{	ld_s	(xy),r8
	mul	r13,r15,>>acshift,r0
}
{	ld_w	(uv),r9
	mul	r9,r12,>>acshift,r1
	addr	#$10000,ru
}
{	ld_w	(uv),r10
	mul	r10,r19,>>acshift,r2
	addr	#$10000,ru
	dec	rc0
}
{	bra	c0ne,`L7_612
	mul	r13,r14,>>acshift,r3
	add	r0,r1
}
{	rts
	add	r1,r2
}
{	st_s	r2,(xy)
	add	r3,r8,r13
	addr	#$10000,rx
}
	nop
`L7_646:
	st_s	#32,rc0
{	ld_s	(xy),r8
	addr	#$10000,rx
	dec	rc1
}
	st_s	#0,ru
`L7_654:
{	ld_s	(uv),r11
	mul	r8,r14,>>acshift,r0
	addr	#$fffe0000,ru
	dec	rc0
}
{	st_s	r1,(uv)
	mul	r8,r15,>>acshift,r1
	addr	#$40000,ru
}
{	bra	c0ne,`L7_654
	mul	r11,r14,>>acshift,r2
	add	r11,r0
}
{	ld_s	(xy),r8
	addr	#$ffff0000,rx
}
{	st_s	r0,(xy)
	addr	#$20000,rx
	sub	r2,r1
}
{	bra	c1ne,`L7_646
	addr	#$fffe0000,ru
}
{	st_s	r1,(uv)
	rts
}
	addr	#$ffff0000,rx
	nop
`L7_68c:
{	mv_s	#$ffb901af,r1
	asl	#18,r0,r2
}
{	jmp	eq,`L7_726,nop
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
{	mv_s	#$20100ebc,r5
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
`L7_726:
{	mv_s	#$20100ebc,r5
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
`L7_746:
	ld_v	$20100ed0,v3
	ld_v	$20100ee0,v2
	ld_s	$20100f00,r5
	push	v0,rz
	mv_s	#$20100830,r20
	mv_s	#$20100230,r21
	ld_v	(r20),v0
	add	#16,r20
	st_s	#32,rc0
`L7_76a:
{	st_s	r2,(r21)
	add	#128,r21
	dec	rc0
}
{	bra	c0ne,`L7_76a
	st_s	r3,(r21)
}
{	ld_v	(r20),v0
	sub	#124,r21
}
	add	#16,r20
	ld_s	$20100010,r29
	asl	#7,r5,r1
{	jsr	$20300318
	mv_s	#$20100230,r2
}
	mv_s	#32,r0
	add	r29,r1
	ld_s	$20100014,r29
	asl	#7,r5,r1
{	jsr	$20300318
	mv_s	#$201002b0,r2
}
	mv_s	#32,r0
	add	r29,r1
	add	#1,r5
	cmp	#32,r5
	bra	lt,`L7_7bc,nop
	mv_s	#0,r5
`L7_7bc:
	st_s	r5,$20100f00
	add	r8,r12
	add	r9,r13
	add	r10,r14
	st_v	v3,$20100ed0
	jsr	`L7_68c
	bits	#15,>>#0,r12
	mv_s	r12,r0
	mv_s	r0,r16
	mv_s	r1,r17
	jsr	`L7_68c
	bits	#15,>>#0,r13
	mv_s	r13,r0
	mv_s	r0,r18
	mv_s	r1,r19
	jsr	`L7_68c
	bits	#15,>>#0,r14
	mv_s	r14,r0
	mv_s	r0,r20
	mv_s	r1,r21
	ld_v	$20100ef0,v2
	ld_s	$20100f08,r25
	ld_s	$20100f0c,r26
	mul	r8,r16,>>#14,r16
	mul	r9,r18,>>#14,r18
	mul	r10,r20,>>#14,r20
	add	r16,r18
	add	r18,r20
	st_s	r20,$20100f0c
	sub	r26,r20
	asr	#5,r20
	mul	r8,r17,>>#14,r17
	mul	r9,r19,>>#14,r19
	mul	r10,r21,>>#14,r21
	add	r17,r19
	add	r19,r21
	st_s	r21,$20100f08
	sub	r25,r21
	asr	#5,r21
	ld_s	$20100f04,r6
	add	#$300000,r25,r25
	asr	#16,r25,r4
	add	r4,r6,r5
	sub	#$400,r5,r7
	ld_s	$20100010,r29
	bra	lt,`L7_86a
	nop
	mv_s	#$20100230,r2
	asl	#2,r7,r1
`L7_85c:
	jsr	$20300316
	add	r29,r1
	mv_s	#64,r0
	bra	`L7_898,nop
`L7_86a:
	neg	r7
	cmp	#64,r7
{	bra	ge,`L7_85c,nop
	asl	#2,r5,r1
}
	jsr	$20300316
	mv_s	r7,r0
	add	r29,r1
	sub	r7,#64,r0
	asl	#2,r7,r2
	jsr	$20300316
	add	#$20100230,r2,r2
	mv_s	r29,r1
`L7_898:
	add	#$300000,r26,r26
	asr	#16,r26,r4
	mv_s	#$20100330,r2
	add	r4,r6,r5
	sub	#$400,r5,r7
	ld_s	$20100014,r29
	bra	lt,`L7_8ce,nop
	asl	#2,r7,r1
`L7_8c0:
	jsr	$20300316
	add	r29,r1
	mv_s	#64,r0
	bra	`L7_8fc,nop
`L7_8ce:
	neg	r7
	cmp	#64,r7
{	bra	ge,`L7_8c0,nop
	asl	#2,r5,r1
}
	jsr	$20300316
	mv_s	r7,r0
	add	r29,r1
	sub	r7,#64,r0
	asl	#2,r7,r2
	jsr	$20300316
	add	#$20100330,r2,r2
	mv_s	r29,r1
`L7_8fc:
	add	#32,r6
	cmp	#$430,r6
	bra	lt,`L7_90e,nop
	sub	#16,>>#-6,r6
`L7_90e:
	st_s	r6,$20100f04
	mv_s	#0,r24
	mv_s	#$10000,r6
	mv_s	#$20100a68,r7
	mv_s	#$20100838,r5
	st_s	#32,rc0
	bits	#15,>>#0,r26
	bits	#15,>>#0,r25
	st_s	#$a00000,xyctl
	st_s	#$20100230,xybase
{	jsr	`L7_96c
	mv_s	#$20100828,r5
}
	mv_s	r25,r22
	mv_s	r21,r24
	st_s	#$20100330,xybase
{	jsr	`L7_96c
	mv_s	#$2010082c,r5
}
	mv_s	r26,r22
	mv_s	r20,r24
	pop	v0,rz
	nop
	rts	nop
`L7_96c:
	add	#16,>>#-12,r24
	st_s	r22,rx
	st_s	#32,rc0
`L7_978:
{	ld_s	(xy),r8
	dotp	v2,v3,>>#30,r23
	addr	#$10000,rx
}
{	ld_s	(xy),r9
	addr	#$10000,rx
	copy	r22,r27
}
{	ld_s	(xy),r10
	bits	#8,>>#7,r27
	addr	#$10000,rx
	dec	rc0
}
{	bra	c0ne,`L7_978
	ld_s	(xy),r11
	addr	#$fffd0000,rx
	add	r7,r27
}
{	ld_sv	(r27),v3
	addr	r24,rx
	add	r24,r22
}
{	st_s	r23,(r5)
	add	#16,r5
}
{	rts
	dotp	v2,v3,>>#30,r23
}
	nop
	st_s	r23,(r5)
`L7_9b4:
	st_s	#0,rx
	st_s	#0,ru
	st_s	#$20100720,xybase
	st_s	#$20100830,uvbase
	st_s	#32,rc0
`L7_9d0:
{	ld_v	(uv),v7
	addr	#$40000,ru
}
{	ld_s	(xy),r25
	addr	#$10000,rx
	dec	rc0
}
{	ld_s	(xy),r26
	addm	r31,r29,r29
	addr	#$ffff0000,rx
	add	r30,r28
}
{	bra	c0ne,`L7_9d0
	add	r28,r25
}
{	st_s	r25,(xy)
	addr	#$10000,rx
	add	r29,r26
}
{	st_s	r26,(xy)
	addr	#$10000,rx
}
	rts	nop
	add	r0,r0
	add	r0,r0

	.segment	FXData
	.origin	$20100cf0
	.align.v

	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	$16666666,0,$19999999,$1fdf3b64,$29999999,0,$1d70a3d7,$1caf4f0d
	.dc.s	$30000000,0,$1ae147ae,$1ecf41f2,$10000000,0,$1eb851eb,$1b9f559b
	.dc.s	$9999999,0,$1c28f5c2,$1dbf487f,$36666666,0,$20000000,$1a8f5c28
	.dc.s	$16666666,0,$1c28f5c2,$1dbf487f,$29999999,0,$20000000,$1a8f5c28
	.dc.s	$2ccccccc,$20a3d70a,0,$c80,$1a40,$2980,$3a00,$4c40
	.dc.s	$6080,$7660,$8d30,$8dea,$8f36,$91ac,$965c,$9728
	.dc.s	$9874,$9ac8,$9f46,$ad56,0,$c80,$1a40,$2980
	.dc.s	$3a00,$4c40,$6080,$7660,$8d30,$8dea,$8f36,$91ac
	.dc.s	$965c,$9728,$9874,$9ac8,$9f46,0,0,0
	.dc.s	0,0,0,0,0,0,$40000000,0
	.dc.s	6,3,$1547ae14,$20300af8,$20300afe,$20300b06,$20300b0e,0
	.dc.s	0,0,0,0,$113,$69,$28,0
	.dc.s	$a,$a,$a,0,3,0,0,0

	.segment	MIDIData
	.origin	$201002c0
	.align.v

	.dc.s	0,0,0,0,$203006ea,$20300576,$2030059e,$2030066c
	.dc.s	$203005aa,$203005ee,$20300638,$20300602,$2030064e,0,0,0
	.dc.s	$203004f2,$2030074e,$203004fa,$20300536,$20300552,$201007e8,$20100094,$201000f0
	.dc.s	$20100098,$2010009c,$201007e4,$20100330,0,0,0,0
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
	.dc.s	0,0,0,0,$80100000,$201005d0,0,0
	.dc.s	8,2,1,$20300d46,9,2,1,$20300c5a
	.dc.s	$a,2,0,$20300d52,$b,2,0,$20300d54
	.dc.s	$c,1,1,$20300dd8,$d,1,0,$20300dfc
	.dc.s	$e,2,0,$20300dfe,7,4,$a,5
	.dc.s	1,3,$5b,7,$5d,6,$b,$82
	.dc.s	$40,$80,$44,$81,6,$85,$64,$84
	.dc.s	0,$86,$79,$87,$7b,$83,$2a2c2e,$4748
	.dc.s	$494a,$4e4f,$5051,$5657,0,0,6,0
	.dc.s	0,0,1,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	$203008d8,$203006be,$203006dc,$20300724,$20300788,$203007cc,$203007d0,$203007d4
	.dc.s	$203007e4,0,$3c,$20,$70,$2c,$28,$28
	.dc.s	$28,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,$800,$87a,$8fb,$984
	.dc.s	$a14,$aae,$b50,$bfd,$cb3,$d74,$e41,$f1a
	.dc.s	$1000,$10f4,$11f6,$1307,$1429,$155c,$16a1,$17f9
	.dc.s	$1966,$1ae9,$1c82,$1e34,$2000,$21e7,$23eb,$260e
	.dc.s	$2851,$2ab7,$2d41,$2ff2,$32cc,$35d1,$3905,$3c68
	.dc.s	$4000,$43ce,$47d6,$4c1c,$50a3,$556e,$5a82,$5fe4
	.dc.s	$6598,$6ba3,$7209,$78d1,$8000,$879c,$8fad,$9838
	.dc.s	$a145,$aadc,$b505,$bfc8,$cb30,$d745,$e412,$f1a2
	.dc.s	$10000,$10f39,$11f5a,$13070,$1428a,$155b8,$16a0a,$17f91
	.dc.s	$19660,$1ae8a,$1c824,$1e343,$20000,0,0,0
	.dc.s	0,0,0,0,0,0,0,0
	.dc.s	0,0,0,0,0,0,0,0

	.segment	MIDICode
	.origin	$203003f0
	.align.v

	.dc.s	$e024e128,$94c5b340,$81001c85,$909cb9ff,$9568b240,$81008900,$8009dc40,$9905b001
	.dc.s	$922bad0c,$5c040888,$9049641,$b3400605,$9bc5b358,$9725ba40,$e0209601,$b3408100
	.dc.s	$1c019199,$b80098a4,$b1069806,$b0489bc6,$b3589806,$b242920f,$b8000420,$9400ba42
	.dc.s	$81009444,$a2420c01,$9222b503,$9824b553,$9843b548,$e0409630,$be00e148,$e044f231
	.dc.s	$efc8e024,$e128e13c,_MIDIData_start,$5c009228,$b50a8900,$8016dc20,_MIDIData_size,$dc4095e1
	.dc.s	$b240922b,$b50c8900,$8067dc50,$9400b602,$9441b240,$922bb50c,$9410b600,$89008051
	.dc.s	$dc408d58,$900b221f,$9099bd1e,$8800000b,$97c0be60,$88000008,$97e0be60,$9704b240
	.dc.s	$9725b240,$81001c85,$9099b809,$9238bd11,$3c079018,$b8013c05,$9009b800,$3c069004
	.dc.s	$b8019235,$bd29922c,$b8098900,$803f5cd4,$9800b823,$58800865,$2800908e,$b800dc20
	.dc.s	$c8c78100,$1ce59088,$b80023e1,$e87a0486,$4219236,$b808923d,$b5389820,$b55198a0
	.dc.s	$b590922e,$b808923d,$b5389bc0,$b35a0807,$28e79006,$b808923d,$b538dc08,$dc3f9220
	.dc.s	$b808d900,$3919d880,$9888b830,$9800b826,$89008016,$dcb09805,$b0bec8a7,$8100d8a2
	.dc.s	$d8c19227,$be808800,$997c0,$be609703,$ba4f08ab,$9223bd25,$8800000a,$94c0be00
	.dc.s	$9239bd1e,$9226ad20,$d80b9227,$bb1d9223,$bd259239,$bd1e9227,$bb1d9223,$bd25d8e4
	.dc.s	$9238bd0f,$9581bb41,$dc042206,$9285b800,$9866b020,$3802922c,$b50c8900,$8016dc40
	.dc.s	$8a11427,$e86e0605,$16069501,$b3408100,$801dc40,$dc609501,$bb409232,$b8058900
	.dc.s	$8018dc14,$9820b0be,$c800ecaa,$9840b0be,$cc03e380,$89008007,$dcd097e2,$be00c8c5
	.dc.s	$810028a5,$91eab800,$1ca1908b,$b800ebf8,$f9050506,$9235b804,$ccddec92,$486ccde
	.dc.s	$486ccc2,$922db804,$9603ba45,$dc01922c,$b50c08a1,$89008016,$dc409222,$b8048900
	.dc.s	$8018dc14,$9820b0be,$c8008100,$9840b0be,$c8000904,$9222bd03,$9233b803,$96e1b24f
	.dc.s	$81002821,$908ab800,$2884908d,$b0039238,$bd0f1424,$901db9ff,$8900802e,$dcb094a0
	.dc.s	$ac100605,$2884e888,$9238bd0f,$1424e87d,$94a0bc10,$6058900,$802e0706,$8900802e
	.dc.s	$dc18e024,$922ebd26,$e0448100,$1c06901a,$b9ff922a,$bb1d97e7,$be018900,$8029dfd0
	.dc.s	$dfa0cbdc,$81008807,$ffff23fc,$9083b800,$43debf8,$f905049e,$f2319444,$b2428100
	.dc.s	$9880b827,$9be4b247,$9004b800,$9448ba42,$28a5e810,$9401b240,$97a2b241,$9048800
	.dc.s	$8a0dc00,$9222b503,$9443b404,$8100923b,$b8009407,$b24096e3,$b24f9223,$bd1b8800
	.dc.s	$2009807,$b0210ba0,$94a2b241,$9222b503,$88000005,$9963b548,$904923c,$bd21e15c
	.dc.s	$8100f231,$923cbd21,$923ab9f5,$95bdb400,$ec07042d,$3bb895bc,$b400042d,$3b981e0d
	.dc.s	$f0118900,$802eddb0,$922fa1ee,$9400b602,$9a2582c,$980cb048,$e1209233,$bd1d3f87
	.dc.s	$908eb800,$9bdcb359,$3399922e,$bd1d3fa7,$e8869bdd,$b35903bc,$9238b9ff,$e1408100
	.dc.s	$f2318800,$b97a0,$be608800,$100dc00,$88032002,$dc209454,$b600dc60,$c85dcbf
	.dc.s	$97cfbe00,$89008019,$dd106b00,$9500ac10,$6089504,$ac100608,$f90697c7,$be018807
	.dc.s	$ffffdc1f,$89008029,$dd10eb00,$4d00f906,$4887231,$88000009,$97a0be60,$9239a51d
	.dc.s	$e13cd980,$89008036,$de10c9bc,$81008a6a,$a343209c,$9003b801,$48d49bd,$48dc9bc
	.dc.s	$8100203c,$901bb800,$48d95ae,$b4048100,$3ddf9014,$b80039d0,$13de9230,$b50ed80e
	.dc.s	$dc201701,$9801b760,$d9c0dc01,$2bc096e0,$ba4f8800,$a97a1,$be6003ad,$e15c048d
	.dc.s	$f23095ad,$bb438100,$95adb343,$96f2b24f,$81008900,$8036de10,$2a52f091,$e13c3e41
	.dc.s	$9010b800,$9224bd1e,$975eb24f,$96ddb24f,$3fc19083,$b8003b82,$9f9db088,$81000b8f
	.dc.s	$975cb240,$9832b55f,$1f8f921f,$b80111fc,$975cba40,$9bd2b35f,$95bcb400,$81003b9c
	.dc.s	$21fce82b,$9233bd1d,$9bfcb247,$e81b9233,$bd1d99fc,$b241e8bd,$9a3cb242,$e8139233
	.dc.s	$bd1d922e,$bd1d33b0,$9233bd1d,$33982b9d,$9233bd1d,$2b9d9fae,$b090efc2,$96ddba4f
	.dc.s	$81009224,$bd1e0b9e,$2bde909a,$b9fd9233,$bd1deffb,$143e8100,$9237bd26,$977db24f
	.dc.s	$8100231d,$910db9fd,$e15c95ad,$bb43f230,$96f2ba4f,$8100e13c,$923db538,$c01dc09
	.dc.s	$1252e15c,$95adbb43,$f23096f2,$ba4f8100,$971cb24f,$81003f9f,$908fb800,$979fb28f
	.dc.s	$81003fef,$9009b800,$9222b503,$c018800,$79bfc,$b324973c,$b24f8100,$2b9c909d
	.dc.s	$b9fe0b80,$9226bd20,$9230b9fe,$e02ce130,$9237ad26,$80d09a0,$e150e04c,$f231e030
	.dc.s	$e038e13c,$96b1b24f,$9233bd1d,$3f879085,$b800da3c,$9233bd1d,$89008037,$5fc00a3d
	.dc.s	$9ba4b822,$9bbeb0bc,$97d8b410,$81002059,$9004b800,$922ebd1d,$89018062,$235b9008
	.dc.s	$b800201d,$9005b800,$8901806a,$df66581c,$ba10a23,$923bb700,$96b1aa4f,$99f1b322
	.dc.s	$e020e040,$971cb24f,$81003f9f,$9083b801,$b84988c,$b82f0846,$cc29886,$b361909a
	.dc.s	$b8000b84,$9884b827,$99e4b524,$1c839212,$b800979f,$b28f8100,$3fef900c,$b8009222
	.dc.s	$b5038800,$79bfc,$b3248800,$9a03,$b548e15c,$e058e050,$f2318900,$80375fc0
	.dc.s	$9800b827,$981eb0bc,$97d8b410,$860923b,$b6808100,$810097ec,$be008900,$803adc90
	.dc.s	$c8858100,$1c05e886,$ebfcf905,$5047231,$dc1f0484,$c8878900,$803a1684,$f230d804
	.dc.s	$38033878,$9840b244,$900eb800,$dc048900,$8019dc94,$9844b0bb,$9485b404,$810038b0
	.dc.s	$9c25b087,$3c07f011,$e13c0807,$d3fc8100,$97e7be01,$89008029,$dfd0dfa0,$cbc48100
	.dc.s	$9880b837,$24641c82,$e020d868,$909db538,$583d0822,$58078fff,$fff89801,$b5216bef
	.dc.s	$6040043d,$f905049e,$d7fce15c,$8100f231,$e13c8900,$801a5c60,$8029840,$b8279843
	.dc.s	$b0bb947f,$b4048100,$58410805,$97e7be01,$89008029,$dc70dfa0,$c8648100,$9880b837
	.dc.s	$1ca49015,$b8003ff6,$9086b800,$ec109824,$b541cc64,$d83d8807,$ffffdc9f,$9881b598
	.dc.s	$e020923d,$b538cc64,$dc01e040,$43debe5,$f9050483,$e15c8100,$f231e020,$e13c97e7
	.dc.s	$be018900,$8029dc70,$dfa0c87c,$81003f9f,$e891d83d,$9b80b827,$1f82e80c,$8807ffff
	.dc.s	$df9f9b81,$b598e020,$923db538,$cc7cdc01,$e040043d,$ebebf905,$483e15c,$e040f231
	.dc.s	$e1208900,$803ddc94,$484c885,$81002005,$e89c2005,$e8fa8800,$79be5,$b3261c06
	.dc.s	$e87938a8,$8100dc20,$c8852006,$908eb800,$88000007,$9be6b320,$9230b52c,$30189940
	.dc.s	$b520eff4,$38c88100,$e1408100,$f2312800,$f091e03c,$89008007,$dfd097e1,$be003810
	.dc.s	$cbdc8100,$2b9c91e7,$b8001c1c,$e887ebf9,$f905051e,$dc00e05c,$f2318900,$80079a1e
	.dc.s	$b1203803,$3008e05c,$f231e13c,$5bc2085d,$21226824,$9802b0b8,$33bb8900,$8019061d
	.dc.s	$23209285,$b8009419,$b600dc20,$88000003,$98e0b03c,$4ba09ba3,$b741307c,$9803b7a0
	.dc.s	$9800b82f,$9b80b590,$9803b7a0,$cfa09228,$ad2f083c,$941ca601,$b81db82,$97a3b404
	.dc.s	$802065d,$282397a1,$b40404dd,$3836922f,$b53097a0,$b4048100,$2803923d,$b5389821
	.dc.s	$a7c18800,$8000dc00,$9bc0b590,$9740b24f,$81003c00,$9084b801,$97ecbe00,$8900803a
	.dc.s	$dfb433db,$89008019,$69e0bdc,$dc3fcba0,$97c2b404,$3c07909d,$b5383850,$45eebf7
	.dc.s	$f905051d,$145c9782,$b404065c,$3850dc3f,$9783b404,$923db538,$dc023470,$923db538
	.dc.s	$88008000,$dc08dc3f,$9780b24f,$e15c0420,$9780ba4f,$f2312120,$f091eeeb,$9802b0b8
	.dc.s	$d802f231,$e13c9223,$bd2a2800,$911bb801,$9807b244,$9007b800,$3c269085,$bd2e923b
	.dc.s	$b8009867,$b2449008,$b800923d,$b5380c01,$dc099228,$b80198a7,$b244900d,$b8008900
	.dc.s	$801adfc6,$985eb0bb,$97ddb404,$81002bbd,$9019b800,$301f8900,$80190680,$9840b0bb
	.dc.s	$481e981f,$b74133fc,$9bdfb7be,$9bc0b82f,$983eb590,$9bdfb7be,$cc1e9239,$b52ad807
	.dc.s	$dc7fe15c,$8100f231,$305b8900,$80190602,$48419843,$b741307c,$9823b7a1,$9820b82f
	.dc.s	$9801b590,$9823b7a1,$cc41f231,$f2313039,$28205862,$305b8900,$80190642,$48449845
	.dc.s	$b74130bc,$9885b7a4,$9880b82f,$9804b590,$9885b7a4,$cc440642,$9448b404,$81003510
	.dc.s	$d8206e40,$d843dc02,$dc7fe124,$9581bb41,$9541b240,$9766b24f,$810098c1,$b0bc0426
	.dc.s	$9766ba4f,$923fbd0d,$dc04922c,$b50c8900,$8016dc40,$89008005,$dc60e144,$8100f231

	.segment	NoteMod
	.origin	$203003f0
	.align.v

	.dc.s	$e13c95da,$b240947d,$b3408800,$100981a,$b03b3f9f,$e813df3e,$94bfb600,$98bcb980
	.dc.s	$ea0ddf3e,$142598bd,$b980e8a8,$142598a0,$b1989b38,$b3dd9805,$b04198a0,$b1989b38
	.dc.s	$b3dc98a4,$b73e8900,$80670604,$dc64cc83,$30b9922b,$a50c9400,$b6019b65,$b0018900
	.dc.s	$800ddc50,$922ca50c,$9400b601,$9b45b001,$8900800d,$dc509233,$b9fedf80,$dfa0947d
	.dc.s	$bb409766,$b24f9545,$b24028c6,$909ab801,$d825922b,$b50c8900,$8046dc50,$dc0495a1
	.dc.s	$b3448100,$58809800,$b82ed8e2,$2120e8ac,$9229bd14,$880007ff,$9be4b420,$e81f3c94
	.dc.s	$e894089c,$9b90b823,$98fcb0b8,$88000007,$9be0b33d,$9bfdb247,$e89133be,$89008029
	.dc.s	$61deff5,$cfbc3808,$9899b826,$9222b503,$10638800,$59983,$b548efc8,$14260605
	.dc.s	$e15c8100,$f2319487,$b6019229,$b514dc01,$8ffffff8,$9804b521,$142491d8,$b9ff922e
	.dc.s	$b9ffe02c,$e024e124,$e3809741,$bb409b98,$b73e6826,$da9e8900,$80450498,$cb19922a
	.dc.s	$b536d81f,$38102863,$909bb005,$9612b144,$95a1b245,$3a500a46,$9826b326,$9626ba51
	.dc.s	$dd1fdf60,$9236ad20,$31182026,$e8fcdcc0,$8100e144,$91dec2b,$e1289708,$ba518fff
	.dc.s	$ffff23fd,$9637b251,$9002b801,$89008011,$ded0dab7,$211c908f,$b0099b98,$b73e8900
	.dc.s	$80440418,$cb181042,$9238b700,$8ffff807,$dc3fda76,$b2102c1,$cc202ab5,$e86f5bd4
	.dc.s	$14358900,$800dded0,$9237b803,$9b1db980,$9093b003,$14389b18,$b3385b5d,$2b9c682e
	.dc.s	$9b58b807,$f029bb8,$b57f2b7b,$e8918900,$8011dc10,$8900800d,$dc3097c7,$be006b00
	.dc.s	$9408a410,$600f906,$9428ac10,$601922c,$bd239112,$b002981a,$b241e90a,$9465b340
	.dc.s	$f42981a,$b04198ba,$b561981a,$b041989a,$b5619465,$bb40043b,$efcad81a,$9465b340
	.dc.s	$c029880,$b361e807,$9800b041,$98a0b361,$9084b800,$981ab042,$9b41b739,$89008011
	.dc.s	$dc5095c4,$b240922b,$b50c9400,$b6010081,$9b98a73e,$dbd48900,$80440418,$cb181042
	.dc.s	$9238b700,$8ffff807,$dc3f8900,$8011de70,$9580ba44,$9b58b739,$b210301,$dc0195c4
	.dc.s	$b240922c,$b50c0081,$89008011,$dc509b1d,$b980900d,$b9fce140,$e044e04c,$f231e140
	.dc.s	$8100dc1f,$9700ba51,$e044e04c,$f2319b93,$b041ca60,$810098c0,$b4207010,$38067230
	.dc.s	$301a8800,$9b60,$b520df20,$9be1b728,$ea889af3,$b0438800,$100dc80,$9661b400
	.dc.s	$109e6a85,$309f0fc3,$38360c22,$8900804c,$401c823,$4f39662,$b4041083,$9c7eb08d
	.dc.s	$9bd3b142,$9660b404,$839c43,$b09ef230,$28408100,$9a93b043,$ca600493,$9801b738
	.dc.s	$9802b730,$9c1eb09e,$9c3eb09e,$9c5eb09e,$8bf80000,$dc609664,$b4143008,$9880b0be
	.dc.s	$90c7a000,$c033028,$98a1b0be,$d80390c7,$a0000c23,$304898c2,$b0bed823,$90c8a000
	.dc.s	$14b39667,$a4000c43,$3828d843,$385038f8,$2820f230,$284028e0,$88000200,$dc408800
	.dc.s	$1fcdc20,$99d3b041,$9660b404,$99d3b042,$9663b404,$97c7be00,$902ca000,$3fc0687d
	.dc.s	$9c21b08e,$6ffaf906,$3bc19c41,$b08e8100,$9c43b09e,$3810f230,$30502840,$33d81502
	.dc.s	$33d81502,$9913b041,$ca6033d7,$f2309822,$b3c02bc0,$89008011,$dc5095c5,$b2409713
	.dc.s	$b2519a05,$b0778fff,$ffff23f3,$9096b800,$9637b251,$81008800,$79bf3,$b3213039
	.dc.s	$922cb50c,$9400b601,$a12af7,$68751437,$8900800d,$dc503668,$923fb9f9,$e1248900
	.dc.s	$8067dc30,$dc1f8a00,$dca0,$94a4b241,$10639890,$b8279239,$b5220424,$d7c4dca4
	.dc.s	$9862b73e,$89008067,$602cc45,$2868e90a,$9860b73e,$89008029,$6008807,$ffffdc3f
	.dc.s	$cc01eb1d,$9861b739,$89008011,$dcb0d845,$95c4b240,$922bb50c,$5c019b84,$b0410081
	.dc.s	$c8a08100,$98e0b420,$e88a9b00,$b3209820,$b520cca0,$922cb50c,$dc01d845,$e1448100
	.dc.s	$f231f906,$f0304822,$4810420,$3c42e87a,$3d1fe883,$3c41e887,$38501c45,$e9f38100
	.dc.s	$eff1d8a2,$d860f231,$e038e13c,$9755b340,$81008900,$8009dc04,$d9fb8900,$8009dc28
	.dc.s	$c80a01e1,$294a9102,$b010942c,$b400337f,$3603598,$2cc923c,$b5379400,$b404098a
	.dc.s	$294a9114,$b00f94ce,$b1469701,$b3403ef7,$e88539ca,$dc60982e,$b55499e0,$b444e806
	.dc.s	$95dcb254,$96d1b145,$3809461,$bb413a30,$9ae0b82f,$de808807,$727ddf98,$9e9cb090
	.dc.s	$88000001,$9b8cb138,$a409806,$b8229f00,$b0829673,$b04b9998,$b0433a78,$1278331e
	.dc.s	$89008047,$618cb1e,$951db146,$8a000000,$4149fd4,$b09e3bb0,$959eba45,$9fddb090
	.dc.s	$96fdb04b,$95dcb04b,$810097fc,$b604039d,$37b89fbf,$b0843e40,$68b69a1d,$b0763be1
	.dc.s	$200f955c,$b049e885,$9f9fb09f,$81000f82,$39d9b8c,$b241e989,$db0c9918,$b242910c
	.dc.s	$b800effc,$3be11598,$9a18b241,$9205b800,$effc33ff,$5980f02,$9998b043,$331e8900
	.dc.s	$80470618,$9540b049,$cb019fe0,$b09f200f,$9fe1b090,$9083b800,$fe29a1f,$b0769fdf
	.dc.s	$b08e8100,$9fddb08e,$a599b26,$b822db0c,$9f19b080,$88000200,$dfa09878,$b338d7d8
	.dc.s	$88000207,$df8eeb00,$79060ba0,$9fbcb08e,$9fc0b08e,$94e2b146,$bdf285e,$969eba44
	.dc.s	$88000009,$94a0be20,$8900804d,$dc10c802,$97c8be00,$38421c5f,$e9909563,$b2421021
	.dc.s	$982eb555,$902ab000,$580c802,$4213842,$1c5f9219,$a9fff906,$30782823,$96c3ba44
	.dc.s	$95aebe20,$94a0b145,$9541b145,$3ebfe889,$38103830,$94e2b145,$ec06946d,$b6012840
	.dc.s	$9464b601,$286e9700,$ba449781,$ba449220,$b53494e1,$b04b9480,$b1459230,$ad0e1021
	.dc.s	$15c19801,$b7688800,$180dc40,$1c489103,$b800d902,$9220b534,$9501b04b,$9500b145
	.dc.s	$9230ad0e,$10211621,$9801b760,$9800b86d,$31102900,$9740ba44,$9220b534,$9501b04b
	.dc.s	$94c0b145,$9230ad0e,$102194e2,$b1451621,$9801b760,$9800b86d,$30103850,$28409720
	.dc.s	$ba443e20,$9095b002,$8800000b,$94e0be20,$81009220,$b5349541,$b04b9520,$b1459230
	.dc.s	$ad0e1021,$15c19801,$b7688800,$180dc40,$1c489103,$b800d902,$9220b534,$9561b04b
	.dc.s	$95a0b145,$9230ad0e,$10211621,$9801b760,$9800b86d,$31102900,$97c0ba44,$9220b534
	.dc.s	$9561b04b,$9560b145,$9230ad0e,$10219582,$b1451621,$9801b760,$9800b86d,$30103850
	.dc.s	$284097a0,$ba449521,$b04b9220,$b5349440,$b1450c22,$9228ad35,$9621b049,$9800b86c
	.dc.s	$9481b04b,$300e3830,$282097e0,$ba448800,$8312dd0e,$c850c01,$9566b049,$9600b242
	.dc.s	$94a7b04b,$3e2d9cc8,$b0aae888,$9501bb41,$30d09986,$b554982e,$b55338f0,$9525bb41
	.dc.s	$96e0b242,$81009500,$ba459540,$ba4596a0,$b04b9461,$b04b9582,$b0493801,$38213841
	.dc.s	$9c01b09e,$9220b534,$94c1b04b,$9c02b09e,$9601b049,$9228bd35,$dbe03e20,$908db800
	.dc.s	$943eb600,$97e0a04a,$9230bd0e,$15c19801,$b7609fe0,$b08e3e41,$e88529ef,$9003b800
	.dc.s	$fe23dcc,$9083b800,$33ff33f0,$96c7b04b,$9581a245,$1e6c699b,$28e7e899,$9500b602
	.dc.s	$38219a01,$b1769ce1,$b0a68100,$98e8b865,$9900b73e,$9230b50e,$9800b048,$dc2814c1
	.dc.s	$9801b769,$31182928,$982eb552,$291f96ff,$ba443e20,$9084b800,$982eb551,$992eb55e
	.dc.s	$976eba44,$9520b149,$95c1b149,$38102820,$9560ba45,$9706b242,$a4798e9,$b82538c8
	.dc.s	$30d828e6,$9526ba45,$acae15c,$e058f231,$28217090,$88000001,$9b8cb122,$6a8b9467
	.dc.s	$a60f3430,$40233410,$88000200,$5c600c43,$c220061,$97c6be00,$902ba000,$3c4068fd
	.dc.s	$9c21b08e,$6ffaf906,$38419c61,$b08e8100,$c0038100,$28007011,$9800b86e,$7231dc01
	.dc.s	$88000002,$9817b122,$6a870c43,$88000080,$dc60343a,$c220061,$97c6be00,$902ca000
	.dc.s	$3c4068fd,$9c21b08c,$6ffaf906,$38419c61,$b08c8100,$c0038100,$28007011,$9800b86e
	.dc.s	$7231dc01,$e1209801,$b788303d,$89008007,$681c821,$81009441,$ba40922b,$b50c9410
	.dc.s	$b6008900,$8051dc40,$e1408100,$9434b600,$9800b827,$9623b168,$96a5b168,$2863f091
	.dc.s	$38701003,$9205b800,$81001063,$f2319442,$b2409c20,$b08038b0,$4500a1,$9235b1d4
	.dc.s	$dc058900,$8009dc40,$e1209430,$b6019442,$b24096c5,$b1689c20,$b09038b0,$4500a1
	.dc.s	$922bb50c,$dc0c8900,$800adc40,$dc2895e4,$b04b9460,$b1459442,$b24096e5,$b1689c20
	.dc.s	$b09038b0,$4500a1,$3898d7c4,$902ab801,$922bb50c,$dc028900,$800bdc50,$9648b04b
	.dc.s	$9689b04b,$39183938,$1d0ce91b,$1d2cea6f,$501f906,$9434b600,$9442b240,$9700b145
	.dc.s	$9705b168,$9c20b090,$38b00045,$a1922b,$b50cdc05,$8900800c,$dc40e140,$294af231
	.dc.s	$dd5fe140,$294af231,$deadbeef,$deadbeef,$deadbeef,$deadbeef,0,0

	.segment	LoadBal
	.origin	$203003f0
	.align.v

	ld_v	$20100080,v0
	ld_s	$20100094,r5
	or	r2,r2
	bra	lt,`L12_54,nop
	sub	r1,r0,r4
	copy	r0,r1
	mv_s	#-1,r2
	bits	#7,>>#8,r5
	lsr	#1,r5
	sub	r5,r4
	add	r4,r3
	bra	gt,`L12_26,nop
	mv_s	#0,r3
`L12_26:
	or	r4,r4
	bra	lt,`L12_54
	ld_s	$20100094,r5
	st_v	v0,$20100080
	bits	#7,>>#0,r5
	sub	r5,#0,r6
	mv_s	#1,r4
	ls	>>r6,r4,r4
	sub	#1,r4
	add	r4,r3
	ls	>>r5,r3,r4
`L12_48:
	mv_s	#0,r8
	jsr	gt,$2030082c,nop
	sub	#1,r4
	bra	gt,`L12_48,nop
`L12_54:
	ld_s	$2010003c,r1
	jsr	$20300318
	mv_s	#$20100cf0,r2
	mv_s	#64,r0
{	mv_s	#_MIDIData_start,r0
	jsr	$20300298
}
	mv_s	#$201002c0,r1
	mv_s	#_MIDIData_size,r2
	ld_s	$20100048,r24
	nop
	or	r24,r24
	bra	eq,$20300024,nop
	ld_v	$20100080,v0
	nop
	copy	r0,r1
	mv_s	#0,r2
	st_v	v0,$20100080
	ld_s	$20100004,r5
	sub	#1,r24
	add	r24,>>#-9,r5
	ld_s	$20100094,r0
	st_s	#0,$20100a48
	bits	#7,>>#16,r0
	mv_s	#1,r1
	neg	r0
	ls	>>r0,r1,r1
	sub	#1,r1
	and	#-2,<>#1,r1
	st_s	r1,$20100a60
	push	v1,rz
	st_s	#30,acshift
	st_s	#0,rv
	st_s	#0,ry
	mv_s	#$20100cf0,r2
	mv_s	#7,r0
	sub_sv	v2,v2
	or	r0,r0
`L12_dc:
{	bra	ne,`L12_dc
	st_v	v2,(r2)
	add	#16,r2
}
{	st_v	v2,(r2)
	add	#16,r2
}
	sub	#1,r0
	ld_s	$2010003c,r1
	jsr	$20300318
	mv_s	#$20100cf0,r2
	mv_s	#64,r0
{	mv_s	#_SynData_start,r0
	jsr	$20300290
}
	mv_s	#$20100cf0,r1
	mv_s	#_SynData_size,r2
	pop	v1,rz
	bra	$20300084
	st_s	r5,$20100044
	st_s	#0,$20100048
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
