; nearclip.s: libm3dl's nearclip, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPT_NearZ
	.import	_RecipLUTData
	.export	_mdNearClip3

	.module	NEARCLIP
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
IndexBits = 7
iPrec = $1d
sizeofScalar = 2
xyzsft = $10
	.module

	.segment	text

_mdNearClip3:
{	and	#-16,r31,r7
	mv_s	#3,r11
	subm	r10,r10,r10
}
{	ld_s	linpixctl,r8
	add	#4,r10
}
{	ld_s	rc0,r9
	sub	#16,r7
}
{	st_v	v7,(r7)
	sub	#16,r7
}
{	st_v	v6,(r7)
	sub	#16,r7
}
{	st_v	v5,(r7)
	sub	#16,r7
}
{	st_v	v4,(r7)
	sub	#16,r7
}
{	st_v	v3,(r7)
	sub	#16,r7
}
	st_v	v2,(r7)
{	st_s	r11,rc0
	sub	#1,r11
}
{	mv_s	#12,r29
	asl	#2,r11,r30
}
{	mul	r11,r29,>>#0,r29
	asl	#2,r11,r31
	st_s	#$10400000,linpixctl
}
{	ld_s	_MPT_NearZ,r11
	add	r2,r30
}
{	addm	r1,r29,r29
	add	r3,r31
}
{	ld_s	(r29),r16
	addm	r10,r29,r29
	ftst	#3,<>#-11,r0
}
{	bra	eq,`L1_80
	ld_s	(r29),r17
	addm	r10,r29,r29
}
	ld_s	(r29),r8
{	subm	r12,r12,r12
	btst	#9,r0
}
	ld_pz	(r30),v5
`L1_80:
{	bra	eq,VLoop
	sub	r11,r8,r13
}
{	mv_s	#0,r15
	abs	r13
}
	addwc	r12,r12,r12
{	ld_w	(r31),r18
	add	#2,r31
}
	ld_w	(r31),r19
	add	#2,r31

	.module	NEARCLIP
VLoop:
{	ld_s	(r1),r24
	addm	r10,r1,r1
	ftst	#3,<>#-11,r0
}
{	bra	eq,`L1_c8
	ld_s	(r1),r25
	addm	r10,r1,r1
}
{	ld_s	(r1),r9
	addm	r10,r1,r1
}
	btst	#9,r0
{	ld_pz	(r2),v7
	addm	r10,r2,r2
}
`L1_c8:
{	bra	eq,`L1_e6
	sub	#16,r7
}
{	st_v	v7,(r7)
	sub	#16,r7
}
	sub	r11,r9,r13
{	ld_w	(r3),r26
	add	#2,r3
}
{	ld_w	(r3),r27
	add	#2,r3
}
`L1_e6:
	abs	r13
{	bra	eq,NCskip
	addwc	r12,r12,r12
}
{	and	#3,r12,r13
	st_v	v6,(r7)
	subm	r10,r7,r7
}
{	st_s	r9,(r7)
	cmp	#1,r13
}
{	bra	eq,NCplusmin,nop
	cmp	#2,r13
}
	bra	ne,NCskip,nop
NCminplus:
{	mv_v	v4,v6
	add	#4,r7,r13
}
	mv_v	v5,v7
{	ld_s	(r7),r8
	copy	r8,r9
}
{	ld_v	(r13),v4
	add	#16,r13
}
	ld_v	(r13),v5
NCplusmin:
{	sub	r9,r8,r9
	subm	r11,r8,r11
}
{	msb	r9,r10
	subm	r16,r24,r24
}
{	sub	#9,r10,r13
	subm	r17,r25,r25
}
{	as	>>r13,r9,r13
	subm	r18,r26,r26
}
{	subm	r19,r27,r27
	add	#_RecipLUTData-$100,r13,r13
}
{	ld_w	(r13),r13
	subm	r20,r28,r28
}
	copy	r9,r14
{	mul	r13,r14,>>r10,r14
	add	#1,r15
}
	sub	r21,r29
	sub	r14,#$40000000,r14
	mul	r14,r13,>>#29,r13
	copy	r9,r14
	mul	r13,r14,>>r10,r14
	.dc.w	$8fff,$ffff,$07ea
	; add	#-1,r10
	sub	r14,#$40000000,r14
	mul	r13,r14,>>#29,r14
	sub	r22,r30
{	ld_s	_MPT_NearZ,r11
	mul	r11,r14,>>r10,r14
}
	sub	r23,r31
{	mv_s	#4,r10
	mul	r14,r24,>>#30,r24
}
	mul	r14,r25,>>#30,r25
{	mul	r14,r9,>>#30,r9
	add	r24,r16
}
{	mul	r14,r26,>>#30,r26
	add	r25,r17
}
{	mul	r14,r27,>>#30,r27
	sub	r9,r8
}
{	mul	r14,r28,>>#30,r28
	add	r26,r18
}
{	mul	r14,r29,>>#30,r29
	add	r27,r19
}
{	mul	r14,r30,>>#30,r30
	add	r28,r20
}
{	mul	r14,r31,>>#30,r31
	add	r29,r21
}
	ftst	#3,<>#-11,r0
{	bra	eq,`L1_1f0
	st_s	r16,(r4)
	addm	r10,r4,r4
}
{	st_s	r17,(r4)
	addm	r10,r4,r4
	add	r30,r22
}
{	st_s	r8,(r4)
	addm	r31,r23,r23
	btst	#9,r0
}
{	st_pz	v5,(r5)
	addm	r10,r5,r5
}
`L1_1f0:
{	bra	eq,NCskip
	addm	r10,r4,r4
	and	#$ffff0000,r18,r18
}
	lsr	#16,r19,r13
	or	r18,r13
{	st_s	r13,(r6)
	addm	r10,r6,r6
}
NCskip:
{	ld_s	(r7),r8
	addm	r10,r7,r7
	btst	#0,r12
}
{	bra	ne,NCnextvertex
	ld_v	(r7),v4
	add	#16,r7
}
{	ld_v	(r7),v5
	add	#16,r7
}
{	ftst	#3,<>#-11,r0
	addr	#0,rx
	dec	rc0
}
{	bra	eq,`L1_250
	st_s	r16,(r4)
	add	r10,r4
}
{	st_s	r17,(r4)
	addm	r10,r4,r4
	add	#1,r15
}
{	st_s	r8,(r4)
	addm	r10,r4,r4
	btst	#9,r0
}
{	st_pz	v5,(r5)
	addm	r10,r5,r5
}
`L1_250:
	bra	eq,NCnextvertex
	lsr	#16,r19,r13
	or	r18,r13
{	st_s	r13,(r6)
	addm	r10,r6,r6
}
NCnextvertex:
	bra	c0ne,VLoop,nop
	cmp	#4,r15
{	bra	ne,`L1_2d4
	subm	r10,r5,r5
	sub	#12,r4
}
{	mv_s	r0,r11
	sub	#12,r4,r1
	subm	r10,r6,r6
}
{	mv_s	r15,r0
	sub	r10,r5,r2
	subm	r10,r6,r3
}
{	ld_s	(r4),r8
	add	#4,r4
}
{	ld_s	(r4),r9
	add	#4,r4
}
{	ld_s	(r4),r10
	sub	#8,r4
}
{	ld_s	(r1),r12
	add	#4,r1
}
{	ld_s	(r1),r13
	add	#4,r1
}
{	ld_s	(r1),r14
	sub	#8,r1
}
{	st_s	r8,(r1)
	add	#4,r1
}
{	st_s	r9,(r1)
	add	#4,r1
}
{	st_s	r10,(r1)
	ftst	#3,<>#-11,r11
}
{	bra	eq,`L1_2c8
	st_s	r12,(r4)
	add	#4,r4
}
{	st_s	r13,(r4)
	add	#4,r4
}
{	st_s	r14,(r4)
	btst	#9,r11
}
	ld_s	(r5),r8
	ld_s	(r2),r12
	st_s	r8,(r2)
	st_s	r12,(r5)
`L1_2c8:
	bra	eq,`L1_2d4,nop
	ld_s	(r6),r8
	ld_s	(r3),r12
	st_s	r8,(r3)
	st_s	r12,(r6)
`L1_2d4:
{	ld_v	(r7),v2
	add	#16,r7
}
{	ld_v	(r7),v3
	add	#16,r7
}
{	ld_v	(r7),v4
	add	#16,r7
}
{	ld_v	(r7),v5
	add	#16,r7
}
{	ld_v	(r7),v6
	add	#16,r7
}
	ld_v	(r7),v7
	rts
	st_s	r8,linpixctl
	st_s	r9,rc0
