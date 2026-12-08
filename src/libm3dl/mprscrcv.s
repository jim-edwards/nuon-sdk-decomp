; mprscrcv.s: libm3dl's mprscrcv, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	DMAFL1
	.import	DMAFL2
	.import	MPEAD1
	.import	MPEAD2
	.import	MPR_BitmapCTag
	.import	MPR_BmC1
	.import	MPR_BmCeor
	.import	MPR_Dump
	.import	MPR_GRB32Ycc
	.import	MPR_MDMA1
	.import	MPR_MDMA2
	.import	MPR_PixBuf1
	.import	MPR_PixBufeor
	.import	MPR_WaitMDMAThenNextCommand
	.import	MPR_sbDMAF
	.import	MPR_sbFlags
	.import	MPR_sbSDRAM
	.import	MPR_sbWINxw
	.import	SDRAM1
	.import	SDRAM2
	.import	XPLEN1
	.import	XPLEN2
	.export	MPR_SCRCV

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
MPR_SCRCV = $20300400
SCVVerloop = $203004e0
SCVHorloop = $203004e8
SCVDone = $203005d2
SCVConvert = $203005de

	.segment	mprscrcv
	.origin	$20300400

{	ld_v	(r28),v0
	sub	r8,r8
}
	st_s	r8,MPR_BitmapCTag
	ld_s	MPR_sbDMAF,r8
	ld_s	MPR_sbFlags,r11
	copy	r8,r9
	bits	#3,>>#4,r9
	cmp	#8,r9
{	mv_s	r2,r10
	bra	ne,`L1_32
	bits	#3,>>#0,r11
}
	bits	#3,>>#4,r10
	or	#14,r2,r2
	.dc.w	$5d62,$8800,$0005,$1808
	; {	mv_s	#2,r11
	; eor	#160,r8
`L1_32:
	cmp	#4,r10
{	bra	eq,`L1_56,nop
	mv_s	#4,r9
	cmp	#6,r10
}
{	bra	eq,`L1_56,nop
	cmp	#8,r10
}
{	bra	eq,`L1_56,nop
	cmp	#2,r10
}
{	bra	ne,`L1_56,nop
	mv_s	#5,r9
}
	.dc.w	$5d24,$8800,$0005,$1802
	; {	mv_s	#4,r9
	; eor	#160,r2
`L1_56:
	btst	#13,r0
{	bra	ne,`L1_7a
	asl	#20,r9
}
	or	#1,<>#4,r9
{	st_s	r9,xyctl
	and	#-15,r8,r8
}
	or	#14,r8,r8
	cmp	#5,r11
	bra	lt,`L1_7a,nop
{	bra	eq,`L1_7a,nop
	mv_s	#2,r11
}
	mv_s	#4,r11
`L1_7a:
	ld_s	mdmactl,r4
	ld_s	MPR_sbSDRAM,r5
	bits	#4,>>#0,r4
{	bra	ne,`L1_7a,nop
	or	#1,<>#-13,r8
}
	st_s	r8,DMAFL1
	st_s	r5,SDRAM1
	st_s	r2,DMAFL2
{	st_s	r1,SDRAM2
	asl	#20,r11
}
	ld_sv	MPR_sbWINxw,v4
	ld_sv	(r29),v3
{	st_s	r11,uvctl
	add	#8,r29
}
{	ld_sv	(r29),v5
	addm	r13,r18,r15
	copy	r15,r19
}
{	addm	r12,r16,r8
	copy	r14,r9
}
{	mv_s	#$200000,r11
	copy	r20,r10
}
{	mv_s	#MPR_PixBuf1,r18
	subm	r20,r20,r20
}
{	mv_s	#MPR_BmC1,r14
	lsr	#16,r21
}
	st_s	r21,rc1
	mv_s	#$203005de,r22
`L1_e0:
{	mv_s	r8,r13
	copy	r9,r17
}
{	mv_s	r10,r16
	copy	r11,r12
}
`L1_e8:
	cmp	r12,r16
	bra	ge,`L1_f0,nop
	mv_s	r16,r12
`L1_f0:
	ld_s	mdmactl,r0
	copy	r14,r1
	btst	#4,r0
{	bra	ne,`L1_f0,nop
	mv_s	#MPR_MDMA1,r2
}
	mv_s	#$10000,r14
	st_s	r1,MPEAD1
{	st_sv	v3,XPLEN1
	copy	r1,r14
}
	st_s	r2,mdmacptr
	lsr	#16,r20,r0
	cmp	#0,r20
{	jsr	gt,(r22)
	st_s	r0,rc0
	eor	#MPR_PixBufeor,r18
}
{	st_s	r18,xybase
	eor	#MPR_BmCeor,r14
}
{	st_s	r14,uvbase
	addr	#0,rx
	dec	rc0
}
`L1_138:
	ld_s	mdmactl,r0
	copy	r22,r1
	bits	#4,>>#0,r0
{	bra	ne,`L1_138,nop
	cmp	#0,r20
}
{	bra	le,`L1_166,nop
	mv_s	#MPR_MDMA2,r2
}
	mv_s	#$10000,r22
	st_s	r18,MPEAD2
{	st_sv	v5,XPLEN2
	copy	r1,r22
}
	st_s	r2,mdmacptr
`L1_166:
	sub	r12,r16
{	bra	gt,`L1_e8
	mv_s	r17,r21
}
{	mv_s	r19,r23
	add	r12,r13
}
{	mv_s	r12,r20
	add	r12,r17
}
{	addr	#0,rx
	dec	rc1
	add	#$10000,r15,r15
}
{	bra	c1ne,`L1_e0,nop
	add	#$10000,r19,r19
}
	cmp	#0,r20
{	bra	le,`L1_1d2
	lsr	#16,r20,r0
}
{	jsr	(r22)
	st_s	r0,rc0
	eor	#MPR_PixBufeor,r18
}
{	st_s	r18,xybase
	eor	#MPR_BmCeor,r14
}
{	st_s	r14,uvbase
	addr	#0,rx
	dec	rc0
}
`L1_1ac:
	ld_s	mdmactl,r0
	copy	r22,r1
	bits	#4,>>#0,r0
{	bra	ne,`L1_1ac,nop
	mv_s	#MPR_MDMA2,r2
}
	mv_s	#$10000,r22
	st_s	r18,MPEAD2
	st_sv	v5,XPLEN2
	st_s	r2,mdmacptr
`L1_1d2:
	nop
	st_s	#MPR_WaitMDMAThenNextCommand,rz
	rts	nop
`L1_1de:
{	st_v	v2,MPR_Dump
	sub	r3,r3
}
{	mvr	r3,ru
	st_v	v3,MPR_Dump+$10
	sub	r7,r7
}
{	mvr	r3,rx
	st_v	v4,MPR_Dump+$20
	or	#1,<>#2,r3
}
{	st_v	v5,MPR_Dump+$30
	or	#1,<>#2,r7
}
	ld_sv	MPR_GRB32Ycc,v5
	ld_p	(uv),v3
{	ld_sv	MPR_GRB32Ycc+8,v6
	addr	#$10000,ru
}
	dotp	v5,v3,>>#30,r4
{	ld_sv	MPR_GRB32Ycc+$10,v7
	dotp	v6,v3,>>#30,r5
}
{	ld_p	(uv),v2
	addr	#$10000,ru
}
	dotp	v7,v3,>>#30,r6
`L1_222:
{	dotp	v5,v2,>>#30,r0
	bra	c0eq,`L1_25a
	ld_p	(uv),v3
	addr	#$10000,ru
}
{	dotp	v6,v2,>>#30,r1
	st_p	v1,(xy)
	addr	#$10000,rx
	dec	rc0
}
	dotp	v7,v2,>>#30,r2
{	bra	c0ne,`L1_222
	dotp	v5,v3,>>#30,r4
	ld_p	(uv),v2
	addr	#$10000,ru
}
{	dotp	v6,v3,>>#30,r5
	st_p	v0,(xy)
	addr	#$10000,rx
	dec	rc0
}
	dotp	v7,v3,>>#30,r6
`L1_25a:
	ld_v	MPR_Dump,v2
	ld_v	MPR_Dump+$10,v3
{	rts
	ld_v	MPR_Dump+$20,v4
}
	ld_v	MPR_Dump+$30,v5
	nop
