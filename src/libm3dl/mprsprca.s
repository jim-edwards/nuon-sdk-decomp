; mprsprca.s: libm3dl's mprsprca, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	MPEAD1
	.import	MPEAD2
	.import	MPR_BackGroundAlpha
	.import	MPR_DGRBA
	.import	MPR_DLGRBA
	.import	MPR_DLUVZ
	.import	MPR_DUVZ
	.import	MPR_Dump
	.import	MPR_FetchBitmapandClut
	.import	MPR_FetchBmInfo
	.import	MPR_FetchInnerCode
	.import	MPR_FetchTexInfo
	.import	MPR_INTable
	.import	MPR_LGRBA
	.import	MPR_LUVZ
	.import	MPR_MDMA1
	.import	MPR_MDMA2
	.import	MPR_NextCommand
	.import	MPR_PIXtemp
	.import	MPR_PMXWXTPBF
	.import	MPR_PixBuf1
	.import	MPR_PixBufeor
	.import	MPR_Recip
	.import	MPR_TexInfoC
	.import	MPR_WXCLXHYCTY
	.import	MPR_Waitallbuses
	.import	MPR_sbDMAF
	.import	MPR_sbFlags
	.import	MPR_sbSDRAM
	.import	MPR_sbWINxw
	.import	SDRAM1
	.import	SDRAM2
	.import	XPLEN1
	.import	XPLEN2
	.export	MPR_SPRCA

LINEAR = 0
MOTION = $8000
PIXEL = $c000
READ = $2000
WRITE = 0
HORIZONTAL = 0
VERTICAL = $100
CONTIGUOUS = 0
BYTE_MODE = 1
ALTERNATE_LONG = 2
EVERY4TH_LONG = 4
EVERY8TH_LONG = 6
ALTERNATE_WORD = 3
EVERY4TH_WORD = 5
EVERY8TH_WORD = 7
TR_16B_ZONLY = 0
TR_4B = $10
TR_16B_NOZ = $20
TR_8B = $30
TR_32B_NOZ = $40
TR_16B_WITHZ = $50
TR_32B_WITHZ = $60
TR_32B_ZONLY = $70
CV_32B_16B = $80
TR_16B3C_WITHZ = $90
TR_16B3B_WITHZ = $a0
TR_16B3A_WITHZ = $b0
TR_16B3_ZONLY = $c0
TR_16B2B_WITHZ = $d0
TR_16B2A_WITHZ = $e0
TR_16B2_ZONLY = $f0
WR_Z = 0
NW_Z = $e
WR_ZEQ = $a
WR_ZNE = 4
WR_ZLO = $c
WR_ZLE = 8
WR_ZGR = 6
WR_ZGE = 2
CLUSTER = $800
DUP = $4000000
DIRECT = $8000000
REMOTE = $10000000
CHAIN = $20000000
BATCH = $40000000
LAST = $40000000
PLAST = $80000000
PIX_MPEG = 0
PIX_4B = 1
PIX_16B = 2
PIX_8B = 3
PIX_32B = 4
PIX_16B_WITHZ = 5
PIX_32B_WITHZ = 6
sbGRBb = 8
sb32Mb = 9
sbILCb = $a
scDPQb = $d
sbODDb = $e
sbZFb = $f
WaitMPR = $19
PCBIT = 0
PCDEF = 1
BLBIT = 1
BLDEF = 2
UVBIT = 2
UVDEF = 4
ZBIT = 3
ZDEF = 8
BTRABIT = 3
BTRADEF = $18
RGBBIT = 4
RGBDEF = $10
ABIT = 5
ADEF = $20
DBIT = 6
DDEF = $40
EXTRASHF = 3
BMYCCBIT = 3
BMBTRBIT = 5
BDLEN = 1
BDTP = 0
BDTYPE = 1
BDFLAG = 0
BDDEF = $10000
SBLEN = 2
SBTP = 1
SBTYPE = $a
SBFLAG = 0
SBDEF = $a0000
SDLEN = 1
SDTP = 2
SDTYPE = $11
SDFLAG = 0
SDDEF = $110000
SCLEN = 2
SCTP = 3
SCTYPE = $1a
SCFLAG = 0
SCDEF = $1a0000
ECLEN = 1
ECTP = 4
ECTYPE = $21
ECFLAG = 0
ECDEF = $210000
TLLEN = 2
TLTP = 5
TLTYPE = $2a
TLDEF = $2a
SPLEN = 2
SPTP = 6
SPTYPE = $32
SPDEF = $32
TRLEN = 3
TRTP = 7
TRTYPE = $3b
TRDEF = $3b
QDLEN = 4
QDTP = 7
QDTYPE = $3c
QDDEF = $3c
TMLEN = 1
TMTP = 8
TMTYPE = $41
TMFLAG = 0
TMDEF = $410000
DILEN = 2
DITP = 9
DITYPE = $4a
DIFLAG = 0
DIDEF = $4a0000
mprmainbase = $20300400
mprouterbase = $20300d00
mprinnerbase = $20300da8
obusmax = $20
mbusmax = $40
pbufstart = $20100200
pbuflen = $10
pbufwrap = $201002ff
subres = 4
subtype = $17
pixbuflen = $80
precdepthz = $13
preciz = $1f
precuviz = $fffffffd
indexbits = 7
sizeofscalar = 2
iprec = $1d
MPR_SPRCA = $20300400
SPRYLoop = $203006b8
SPRXLoop = $203006d4
SPRCacheWidok = $203006f0
SPRDMAa2 = $203006f0
SPRWriteDMA = $20300712
SPRNextY = $20300758
SPRTranslucent = $20300784
SPRTranslucencyDone = $20300872

	.segment	mprsprca
	.origin	$20300400

	ld_v	(r28),v0
	ld_sv	MPR_sbWINxw,v4
{	ld_v	(r29),v1
	and	#$ffff0000,r2,r13
	mul	#1,r0,>>#23,r0
}
{	mul	#1,r13,>>#4,r13
	and	#$ffff0000,r3,r12
}
{	st_s	#MPR_NextCommand,rz
	mul	#1,r12,>>#4,r12
	asl	#16,r2,r15
}
{	mul	#1,r15,>>#4,r15
	asl	#16,r3,r14
}
	add	r16,r13
{	mv_s	r0,r28
	mul	#1,r14,>>#4,r14
	cmp	r17,r13
}
{	rts	ge,nop
	add	r18,r15
}
{	addm	r13,r12,r12
	cmp	r19,r15
}
{	rts	ge,nop
	addm	r15,r14,r14
	cmp	r12,r16
}
{	rts	ge,nop
	mv_v	v0,v5
	cmp	r14,r18
}
{	rts	ge,nop
	mv_v	v1,v6
}
	and	#$ffff,r23,r5
{	jsr	MPR_FetchTexInfo
	lsr	#16,r23,r3
}
	mul	r3,r5,>>#0,r5
	mv_s	r24,r0
{	mv_s	#3,r1
	copy	r5,r0
}
{	jsr	ne,MPR_Recip
	ld_s	MPR_TexInfoC,r8
}
{	jmp	MPR_NextCommand
	ld_s	MPR_TexInfoC+4,r24
	asr	#16,r27,r22
}
	asl	#16,r27
{	mul	#1,r27,>>#16,r27
	mv_s	r8,r9
	bits	#7,>>#8,r8
}
{	mv_s	r9,r10
	bits	#7,>>#0,r9
	mul	r8,r22,>>#-8,r22
}
{	mv_s	r10,r11
	bits	#7,>>#24,r10
	mul	r9,r27,>>#-8,r27
}
	mv_s	r22,r4
	mul	r27,r4,>>#28,r4
	or	r10,>>#-16,r28
	abs	r4
{	mul	r0,r4,>>r1,r4
	asl	#16,r26,r23
}
{	mul	#1,r26,>>#16,r26
	bits	#7,>>#16,r11
}
	add	#1,r4
{	mul	#1,r23,>>#16,r23
	msb	r4,r5
}
{	mul	r8,r26,>>#-8,r26
	lsr	#1,r5
}
{	mul	r9,r23,>>#-8,r23
	cmp	r5,r11
}
{	bra	gt,`L1_f2
	mv_s	r24,r0
}
	asl	#2,r8
	asl	#2,r9
	sub	#1,r11,r5
`L1_f2:
{	as	>>r5,r8,r8
	mul	#1,r9,>>r5,r9
}
{	mul	#1,r26,>>r5,r26
	as	>>r5,r22,r22
	jsr	MPR_FetchBmInfo
}
{	mul	#1,r23,>>r5,r23
	as	>>r5,r27,r27
}
	add	r5,>>#-3,r0
{	jsr	MPR_FetchBitmapandClut
	copy	r8,r0
}
{	mv_s	#$ffff,r30
	copy	r9,r1
}
	asl	#16,r30,r31
{	jsr	MPR_Recip
	sub	r13,r12,r0
	addm	r30,r12,r12
}
	and	r31,r12
	mv_s	#16,r1
{	jsr	MPR_Recip
	sub	r15,r14,r2
}
{	mul	r0,r22,>>r1,r22
	mv_s	#16,r1
	add	r30,r14
}
{	mv_s	r2,r0
	and	r31,r14
}
	cmp	#0,r22
{	bra	lt,`L1_160
	addm	r30,r13,r2
}
{	mul	r0,r27,>>r1,r27
	cmp	#0,r27
}
	mv_s	#1,r1
	addm	r1,r22,r22
`L1_160:
{	bra	lt,`L1_170
	addm	r30,r15,r3
	and	r31,r2
}
	and	r31,r3
	cmp	r17,r12
	addm	r1,r27,r27
`L1_170:
{	bra	gt,`L1_196,nop
	cmp	r19,r14
}
`L1_176:
{	bra	gt,`L1_19c,nop
	cmp	r2,r16
}
`L1_17c:
{	bra	gt,`L1_1a2,nop
	cmp	r3,r18
}
`L1_182:
{	bra	le,`L1_1a8
	mv_s	r2,r13
	sub	r13,r2
}
{	mul	r22,r2,>>#16,r2
	sub	r13,r12
}
	nop
{	bra	`L1_1a8,nop
	mv_s	r18,r3
}
`L1_196:
{	bra	`L1_176,nop
	mv_s	r17,r12
}
`L1_19c:
{	bra	`L1_17c,nop
	mv_s	r19,r14
}
`L1_1a2:
{	bra	`L1_182,nop
	mv_s	r16,r2
}
`L1_1a8:
{	mv_s	r3,r15
	sub	r15,r3
}
{	mul	r27,r3,>>#16,r3
	sub	r15,r14
}
	add	r2,r26
{	addm	r3,r23,r23
	ld_s	MPR_sbFlags,r29
	btst	#3,r28
}
{	bra	eq,`L1_1e2
	ld_s	MPR_sbDMAF,r30
	copy	r21,r0
}
	jsr	ne,MPR_Recip
	or	#14,r30,r30
	mv_s	#19,r1
{	ld_s	MPR_sbDMAF,r30
	btst	#15,r29
}
	bra	eq,`L1_1e2
	sub	#31,r1
	ls	>>r1,r0,r31
	eor	#-1,r31
`L1_1e2:
{	mul	#1,r20,>>#-3,r20
	mv_s	r28,r3
}
{	ld_s	linpixctl,r0
	bits	#0,>>#16,r3
}
{	st_s	#$400000,linpixctl
	lsr	#21,r28,r1
	addm	r3,r3,r3
}
{	st_s	r25,MPR_PIXtemp
	addm	r20,r3,r3
}
{	mv_v	v6,v2
	copy	r29,r2
}
{	ld_pz	MPR_PIXtemp,v6
	or	#1,<>#0,r3
}
	st_s	r0,linpixctl
{	mv_v	v3,v4
	subm	r21,r21,r21
	add_p	v6,v6,v6
}
{	mv_s	r22,r20
	and	#-2,<>#-6,r3
	subm	r15,r15,r15
}
{	mv_s	r11,r13
	subm	r12,r12,r12
	or	r1,>>#-6,r3
}
{	mv_s	r10,r28
	subm	r23,r23,r23
	copy	r23,r29
}
	lsr	#2,r27
{	jsr	MPR_FetchInnerCode
	mv_s	#$800000,r8
	bits	#3,>>#4,r2
}
{	mv_s	#MPR_INTable,r0
	ls	>>r2,r8,r8
}
	add	r3,>>#-3,r0
{	st_s	#0,acshift
	jsr	MPR_Waitallbuses
}
	mv_s	#1,r6
	ld_s	MPR_sbSDRAM,r7
{	st_s	r30,MPR_MDMA1
	copy	r20,r4
}
{	st_s	r7,SDRAM1
	or	#14,r30,r30
}
{	st_s	r7,SDRAM2
	or	#1,<>#-13,r30
}
{	st_s	r30,MPR_MDMA2
	copy	r13,r5
}
{	st_sv	v6,MPR_LGRBA
	sub_sv	v0,v0
}
{	st_sv	v0,MPR_DLGRBA
	abs	r4
}
{	subwc	#0,r28
	st_sv	v0,MPR_DGRBA
}
{	st_v	v3,MPR_DLUVZ
	abs	r5
}
{	subwc	#0,r29
	st_v	v5,MPR_DUVZ
}
{	st_v	v7,MPR_LUVZ
	lsr	#16,r18,r0
}
	st_s	r0,rc1
	mv_s	#MPR_PixBuf1,r10
`L1_2b8:
{	mv_s	#$10000,r14
	mvr	r28,ru
	subm	r13,r13,r13
	copy	r19,r15
}
{	addm	r17,r13,r13
	mvr	r29,rv
	st_v	v4,MPR_Dump
	copy	r16,r9
}
`L1_2d4:
{	bra	le,`L1_358
	cmp	r9,r8
}
{	bra	ge,`L1_2f0
	ld_s	mdmactl,r0
	sub_sv	v4,v4
}
	st_s	r10,xybase
{	mv_s	r9,r12
	ftst	#14,r0
}
	mv_s	r8,r12
`L1_2f0:
{	bra	ne,`L1_2f0
	ld_s	mdmactl,r0
	mvr	#0,rx
}
{	jsr	$20300da8
	st_v	v3,MPR_WXCLXHYCTY
	lsr	#16,r12,r1
}
{	st_s	r1,rc0
	ftst	#14,r0
}
	st_v	v2,MPR_PMXWXTPBF
`L1_312:
	ld_s	mdmactl,r2
{	ld_v	MPR_WXCLXHYCTY,v3
	cmp	#0,r1
}
{	jsr	ne,`L1_384
	ld_v	MPR_PMXWXTPBF,v2
	btst	#4,r2
}
{	bra	ne,`L1_312,nop
	addm	r12,r0,r3
	cmp	#0,r12
}
{	bra	eq,`L1_2d4,nop
	addm	r0,r13,r13
	sub	r3,r9
}
{	bra	gt,`L1_2d4
	st_sv	v3,XPLEN1
	addm	r12,r13,r13
}
{	st_s	r10,MPEAD1
	eor	#MPR_PixBufeor,r10
}
{	st_s	#MPR_MDMA1,mdmacptr
	cmp	#0,r9
}
`L1_358:
	ld_v	MPR_LUVZ,v7
{	ld_v	MPR_DLUVZ,v3
	addr	#0,rx
	dec	rc1
}
{	bra	c1ne,`L1_2b8
	ld_v	MPR_Dump,v4
}
{	addm	r13,r29,r29
	add	r12,r28
}
{	st_v	v7,MPR_LUVZ
	add	#$10000,r19,r19
}
	st_s	#MPR_NextCommand,rz
	rts	nop
`L1_384:
	st_v	v3,MPR_WXCLXHYCTY
{	st_v	v2,MPR_PMXWXTPBF
	eor	#MPR_PixBufeor,r10
}
`L1_392:
	ld_s	mdmactl,r2
	ld_s	xyctl,r0
	btst	#4,r2
{	bra	ne,`L1_392,nop
	lsr	#20,r0
}
	st_s	r10,MPEAD2
	st_sv	v3,XPLEN2
{	st_s	#MPR_MDMA2,mdmacptr
	and	#15,r0,r1
}
{	ld_s	uvbase,r18
	cmp	#5,r1
}
{	ld_s	uvctl,r16
	bra	ne,`L1_3ca
}
	ld_s	ru,r17
	cmp	#6,r1
	eor	#7,r0
`L1_3ca:
{	bra	ne,`L1_3de
	st_s	r10,uvbase
	subm	r2,r2,r2
}
{	mvr	r2,rx
	lsr	#16,r12
}
{	st_s	r12,rc0
	mvr	r2,ru
}
	eor	#2,r0
`L1_3de:
{	mv_s	#$40000000,r3
	asl	#20,r0
}
{	ld_s	MPR_BackGroundAlpha,r11
	sub	r27,r3,r27
}
`L1_3ee:
	ld_s	mdmactl,r2
	ld_w	MPR_DGRBA+6,r19
{	st_s	r0,uvctl
	bits	#4,>>#0,r2
}
	bra	ne,`L1_3ee,nop
	ld_p	(uv),v0
	addr	#$10000,ru
{	ld_pz	(xy),v1
	addr	#$10000,rx
	mul_p	r11,v0,>>#30,v0
}
{	ld_p	(uv),v2
	addr	#$10000,ru
}
{	mul_p	r27,v1,>>#30,v1
	addr	#0,rx
	dec	rc0
	sub	r19,r27
}
{	ld_pz	(xy),v3
	addr	#$ffff0000,rx
	mul_p	r11,v2,>>#30,v2
}
`L1_42a:
{	bra	c0eq,`L1_472
	add_p	v0,v1,v1
	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r27,v3,>>#30,v3
	sub	r19,r27
}
{	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	mul_p	r11,v0,>>#30,v0
}
{	bra	c0ne,`L1_42a
	add_p	v2,v3,v3
	ld_p	(uv),v2
	addr	#$10000,ru
	dec	rc0
}
{	st_pz	v3,(xy)
	addr	#$20000,rx
	mul_p	r27,v1,>>#30,v1
	sub	r19,r27
}
{	ld_pz	(xy),v3
	addr	#$ffff0000,rx
	mul_p	r11,v2,>>#30,v2
}
`L1_472:
{	sub	r27,r3,r27
	st_s	r18,uvbase
}
	st_s	r16,uvctl
	st_s	r17,ru
{	ld_v	MPR_PMXWXTPBF,v2
	rts
}
	ld_v	MPR_WXCLXHYCTY,v3
{	ld_sv	MPR_DGRBA,v4
	cmp	#0,r9
}
