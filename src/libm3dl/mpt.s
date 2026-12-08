; mpt.s: libm3dl's mpt, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_FixSinCos
	.import	_MPT_Ambient
	.import	_MPT_FarZ
	.import	_MPT_FogMulZ
	.import	_MPT_FogNZ
	.import	_MPT_MatrixStack
	.import	_MPT_NearZ
	.import	_MPT_OffX
	.import	_MPT_OffY
	.import	_MPT_ScaleX
	.import	_MPT_ScaleY
	.import	_MPT_TransformMatrix
	.import	_RecipLUTData
	.export	_mdIdentityMatrix
	.export	_mdSetTransformMatrix
	.export	_mdGetTransformMatrix
	.export	_mdTransposeMatrix
	.export	_mdMulMatrix
	.export	_mdRotMatrixX
	.export	_mdRotMatrixY
	.export	_mdRotMatrixZ
	.export	_mdRotMatrixXYZ
	.export	_mdRotMatrix
	.export	_mdRotMatrixYXZ
	.export	_mdRotMatrixZYX
	.export	_mdSetFarZ
	.export	_mdSetNearZ
	.export	_mdSetNearFarZ
	.export	_mdSetFrustum
	.export	_mdRot
	.export	_mdRot4
	.export	_mdRot3
	.export	_mdRotN
	.export	_mdRotTrans
	.export	_mdRotTrans4
	.export	_mdRotTrans3
	.export	_mdRotTransN
	.export	_mdPers
	.export	_mdPers3
	.export	_mdPers4
	.export	_mdPersN
	.export	_mdRotTransPers
	.export	_mdRotTransPers3
	.export	_mdRotTransPers4
	.export	_mdRotTransPersN
	.export	_mdRotTransClip
	.export	_mdRotTransClip4
	.export	_mdRotTransClip3
	.export	_mdRotTransClipN
	.export	_mdCheckVisAABB
	.export	_mdCheckVisNearZAABB
	.export	_mdPersCull3
	.export	_mdPersCull4
	.export	_mdRotTransPersCull3
	.export	_mdRotTransPersCull4
	.export	_mdCull3
	.export	_mdCull4
	.export	_mdClip
	.export	_mdClip3
	.export	_mdClip4
	.export	_mdClipN
	.export	_mdRTPSBoard
	.export	_mdRTPDpqSBoard
	.export	_mdRTPClipSBoard
	.export	_mdRTPDpqClipSBoard
	.export	_mdRTPTBoard
	.export	_mdRTPQBoard
	.export	_mdRTPDpqTBoard
	.export	_mdRTPDpqQBoard
	.export	_mdRTPClipTBoard
	.export	_mdRTPClipQBoard
	.export	_mdRTPDpqClipTBoard
	.export	_mdRTPDpqClipQBoard
	.export	_mdSetMatrixStack
	.export	_mdPushMatrix
	.export	_mdPopMatrix
	.export	_mdDotProduct
	.export	_mdDotProductSFT
	.export	_mdCrossProduct
	.export	_mdCrossProductSFT
	.export	_mdVectorNormal
	.export	_mdVectorNormalSFT
	.export	_mdVectorMagnitude
	.export	_mdApplyMatrix
	.export	_mdGetTransformMatrixTrans
	.export	_mdGetMatrixTrans
	.export	_mdBreak
	.export	RSqrtLUT

xyzsft = $10
tmsft = $1c
vecsft = $10
sclsft = $14
IndexBits = 7

	.module	MPT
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
iPrec = $1d
indexBits = 7
sizeofScalar = 2
	.module

	.segment	text

_mdIdentityMatrix:
{	mv_s	#$10000000,r5
	sub	r4,r4
}
{	st_s	r5,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r5,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	rts
	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r5,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	sub	r0,r0
}
_mdSetTransformMatrix:
{	ld_s	(r0),r0
	add	#4,r0,r11
}
{	ld_s	(r11),r1
	add	#4,r11
}
{	ld_s	(r11),r2
	add	#4,r11
}
{	ld_s	(r11),r3
	add	#4,r11
}
{	ld_s	(r11),r4
	add	#4,r11
}
{	ld_s	(r11),r5
	add	#4,r11
}
{	ld_s	(r11),r6
	add	#4,r11
}
{	ld_s	(r11),r7
	add	#4,r11
}
{	ld_s	(r11),r8
	add	#4,r11
}
{	ld_s	(r11),r9
	add	#4,r11
}
{	ld_s	(r11),r10
	add	#4,r11
}
	ld_s	(r11),r11
	nop
{	st_v	v0,_MPT_TransformMatrix
	rts
}
	st_v	v1,_MPT_TransformMatrix+$10
{	st_v	v2,_MPT_TransformMatrix+$20
	sub	r0,r0
}
_mdGetTransformMatrix:
	ld_v	_MPT_TransformMatrix,v1
	ld_v	_MPT_TransformMatrix+$10,v2
{	st_s	r4,(r0)
	add	#4,r0
}
{	st_s	r5,(r0)
	add	#4,r0
}
{	st_s	r6,(r0)
	add	#4,r0
}
{	st_s	r7,(r0)
	add	#4,r0
}
{	st_s	r8,(r0)
	add	#4,r0
}
{	st_s	r9,(r0)
	add	#4,r0
}
{	st_s	r10,(r0)
	add	#4,r0
}
	ld_v	_MPT_TransformMatrix+$20,v1
{	st_s	r11,(r0)
	add	#4,r0
}
{	st_s	r4,(r0)
	add	#4,r0
}
{	rts
	st_s	r5,(r0)
	add	#4,r0
}
{	st_s	r6,(r0)
	add	#4,r0
}
	st_s	r7,(r0)
_mdTransposeMatrix:
{	ld_s	(r0),r4
	add	#16,r0
}
{	ld_s	(r0),r5
	add	#16,r0
}
{	ld_s	(r0),r6
	sub	#28,r0
}
{	ld_s	(r0),r8
	add	#16,r0
}
{	ld_s	(r0),r9
	add	#16,r0
}
{	ld_s	(r0),r10
	sub	#28,r0
}
{	ld_s	(r0),r3
	add	#16,r0
}
{	ld_s	(r0),r7
	add	#16,r0
}
	ld_s	(r0),r11
	nop
{	st_s	r4,(r1)
	add	#4,r1
}
{	st_s	r5,(r1)
	add	#4,r1
}
{	st_s	r6,(r1)
	add	#8,r1
}
{	st_s	r8,(r1)
	add	#4,r1
}
{	st_s	r9,(r1)
	add	#4,r1
}
{	st_s	r10,(r1)
	add	#8,r1
}
{	rts
	st_s	r3,(r1)
	add	#4,r1
}
{	st_s	r7,(r1)
	add	#4,r1
}
	st_s	r11,(r1)
_mdMulMatrix:
{	ld_s	acshift,r7
	and	#-16,r31,r3
}
{	st_s	#28,acshift
	sub	#16,r3
}
{	st_v	v6,(r3)
	sub	#16,r3
}
{	st_v	v5,(r3)
	sub	#16,r3
}
{	st_v	v4,(r3)
	sub	#16,r3
}
{	ld_s	(r1),r16
	add	#4,r1
}
{	ld_s	(r1),r17
	add	#4,r1
}
{	ld_s	(r1),r18
	add	#4,r1
}
{	ld_s	(r1),r19
	add	#4,r1
}
{	ld_s	(r1),r20
	add	#4,r1
}
{	ld_s	(r1),r21
	add	#4,r1
}
{	ld_s	(r1),r22
	add	#4,r1
}
{	ld_s	(r1),r23
	add	#4,r1
}
{	ld_s	(r1),r24
	add	#4,r1
}
{	ld_s	(r1),r25
	add	#4,r1
}
{	ld_s	(r1),r26
	add	#4,r1
}
	ld_s	(r1),r27
	st_v	v3,(r3)
	sub	r1,r1
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	ld_s	(r0),r10
	mul	r8,r16,>>acshift,r12
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r9,r20,>>acshift,r13
	add	#4,r0
}
	mul	r10,r24,>>acshift,r14
{	mul	r8,r17,>>acshift,r12
	add	r12,r13
}
{	mul	r9,r21,>>acshift,r13
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r10,r25,>>acshift,r14
	add	#4,r2
}
{	mul	r8,r18,>>acshift,r12
	add	r12,r13
}
{	mul	r9,r22,>>acshift,r13
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r10,r26,>>acshift,r14
	add	#4,r2
}
{	mul	r8,r19,>>acshift,r12
	add	r12,r13
}
{	mul	r9,r23,>>acshift,r13
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r10,r27,>>acshift,r14
	add	#4,r2
}
{	ld_s	(r0),r8
	add	r12,r13
}
{	addm	r13,r14,r14
	add	#4,r0
}
{	addm	r11,r14,r14
	ld_s	(r0),r9
	add	#4,r0
}
{	st_s	r14,(r2)
	mul	r8,r16,>>acshift,r12
	add	#4,r2
}
{	ld_s	(r0),r10
	mul	r9,r20,>>acshift,r13
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r8,r17,>>acshift,r1
	add	#4,r0
}
{	mul	r10,r24,>>acshift,r14
	add	r12,r13
}
	mul	r9,r21,>>acshift,r12
{	mul	r10,r25,>>acshift,r13
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r8,r18,>>acshift,r12
	add	r12,r1
}
{	mul	r9,r22,>>acshift,r14
	add	#4,r2
}
{	mul	r10,r26,>>acshift,r13
	add	r13,r1
}
{	st_s	r1,(r2)
	add	r12,r14
}
{	addm	r13,r14,r14
	add	#4,r2
}
{	st_s	r14,(r2)
	mul	r8,r19,>>acshift,r12
	add	#4,r2
}
{	mul	r9,r23,>>acshift,r13
	ld_s	(r0),r8
	add	#4,r0
}
{	mul	r10,r27,>>acshift,r14
	ld_s	(r0),r9
	add	r12,r11
}
	add	r13,r11
{	addm	r14,r11,r11
	add	#4,r0
}
{	ld_s	(r0),r10
	mul	r8,r16,>>acshift,r12
	add	#4,r0
}
{	st_s	r11,(r2)
	mul	r9,r20,>>acshift,r13
	add	#4,r2
}
{	ld_s	(r0),r11
	mul	r10,r24,>>acshift,r14
}
{	mul	r8,r17,>>acshift,r12
	add	r12,r13
}
{	mul	r9,r21,>>acshift,r13
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r10,r25,>>acshift,r14
	add	#4,r2
}
{	mul	r8,r18,>>acshift,r12
	add	r12,r13
}
{	mul	r9,r22,>>acshift,r13
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r10,r26,>>acshift,r14
	add	#4,r2
}
{	mul	r8,r19,>>acshift,r12
	add	r12,r13
}
{	mul	r9,r23,>>acshift,r8
	add	r13,r14
}
{	st_s	r14,(r2)
	mul	r10,r27,>>acshift,r1
	add	r11,r12
}
	add	r12,r8
{	addm	r8,r1,r1
	st_s	r7,acshift
	add	#4,r2
}
	st_s	r1,(r2)
{	ld_v	(r3),v3
	add	#16,r3
}
{	ld_v	(r3),v4
	add	#16,r3
}
{	ld_v	(r3),v5
	rts
	add	#16,r3
}
	ld_v	(r3),v6
	sub	r0,r0
_mdRotMatrixX:
{	and	#-16,r31,r11
	ld_s	rz,r4
}
{	jsr	_FixSinCos
	sub	#16,r11
}
{	mv_s	r1,r5
	add	#12,r11,r2
}
{	st_v	v1,(r11)
	sub	#4,r2,r1
}
	ld_v	(r11),v0
	nop
	st_s	r0,rz
	ld_s	acshift,r0
	st_s	#30,acshift
{	st_v	v3,(r11)
	add	#16,r1
}
{	ld_s	(r1),r4
	add	#16,r1
}
{	ld_s	(r1),r5
	sub	#12,r1
}
{	ld_s	(r1),r6
	mul	r3,r4,>>acshift,r12
	add	#16,r1
}
{	ld_s	(r1),r8
	mul	r2,r5,>>acshift,r13
	sub	#12,r1
}
{	ld_s	(r1),r9
	mul	r2,r4,>>acshift,r4
	add	#16,r1
}
{	ld_s	(r1),r10
	mul	r3,r5,>>acshift,r5
	sub	#24,r1
}
{	sub	r13,r12,r14
	mul	r3,r6,>>acshift,r13
}
{	st_s	r14,(r1)
	mul	r2,r6,>>acshift,r6
	add	#16,r1
}
{	mul	r2,r8,>>acshift,r12
	add	r5,r4
}
{	st_s	r4,(r1)
	mul	r3,r8,>>acshift,r8
	sub	#12,r1
}
{	sub	r12,r13,r14
	mul	r3,r9,>>acshift,r12
}
{	st_s	r14,(r1)
	mul	r2,r9,>>acshift,r9
	add	#16,r1
}
{	mul	r2,r10,>>acshift,r13
	add	r6,r8
}
{	st_s	r8,(r1)
	mul	r3,r10,>>acshift,r10
	sub	#12,r1
}
	sub	r13,r12,r14
{	st_s	r14,(r1)
	addm	r9,r10,r10
	add	#16,r1
}
{	st_s	r10,(r1)
	sub	#12,r1
}
{	ld_s	(r1),r8
	add	#16,r1
}
{	ld_s	(r1),r9
	sub	#16,r1
}
	mul	r3,r8,>>acshift,r12
	mul	r2,r9,>>acshift,r13
	mul	r2,r8,>>acshift,r14
{	mul	r3,r9,>>acshift,r13
	sub	r13,r12
}
{	st_s	r12,(r1)
	add	#16,r1
}
{	st_s	r0,acshift
	add	r14,r13
}
{	st_s	r13,(r1)
	rts
}
	ld_v	(r11),v3
	sub	r0,r0
_mdRotMatrixY:
{	and	#-16,r31,r11
	ld_s	rz,r4
}
{	jsr	_FixSinCos
	sub	#16,r11
}
{	mv_s	r1,r5
	add	#12,r11,r2
}
{	st_v	v1,(r11)
	sub	#4,r2,r1
}
	ld_v	(r11),v0
	nop
	st_s	r0,rz
	ld_s	acshift,r0
	st_s	#30,acshift
	st_v	v3,(r11)
{	ld_s	(r1),r4
	add	#32,r1
}
{	ld_s	(r1),r5
	sub	#28,r1
}
{	ld_s	(r1),r6
	add	#32,r1
	mul	r3,r4,>>acshift,r12
}
{	ld_s	(r1),r8
	mul	r2,r5,>>acshift,r13
	sub	#28,r1
}
{	ld_s	(r1),r9
	add	#32,r1
	mul	r2,r4,>>acshift,r4
}
{	ld_s	(r1),r10
	sub	#40,r1
	mul	r3,r5,>>acshift,r5
}
{	add	r13,r12,r14
	mul	r3,r6,>>acshift,r13
}
{	st_s	r14,(r1)
	add	#32,r1
	mul	r2,r6,>>acshift,r6
}
{	mul	r2,r8,>>acshift,r12
	sub	r4,r5
}
{	st_s	r5,(r1)
	mul	r3,r8,>>acshift,r8
	sub	#28,r1
}
{	add	r12,r13,r14
	mul	r3,r9,>>acshift,r12
}
{	st_s	r14,(r1)
	add	#32,r1
	mul	r2,r9,>>acshift,r9
}
{	mul	r2,r10,>>acshift,r13
	sub	r6,r8
}
{	st_s	r8,(r1)
	mul	r3,r10,>>acshift,r10
	sub	#28,r1
}
	add	r13,r12,r14
{	st_s	r14,(r1)
	add	#32,r1
	subm	r9,r10,r10
}
{	st_s	r10,(r1)
	sub	#28,r1
}
{	ld_s	(r1),r8
	add	#32,r1
}
{	ld_s	(r1),r9
	sub	#32,r1
}
	mul	r3,r8,>>acshift,r12
	mul	r2,r9,>>acshift,r13
	mul	r2,r8,>>acshift,r14
{	mul	r3,r9,>>acshift,r13
	add	r13,r12
}
{	st_s	r12,(r1)
	add	#32,r1
}
{	st_s	r0,acshift
	sub	r14,r13
}
{	st_s	r13,(r1)
	rts
}
	ld_v	(r11),v3
	sub	r0,r0
_mdRotMatrixZ:
{	and	#-16,r31,r11
	ld_s	rz,r4
}
{	jsr	_FixSinCos
	sub	#16,r11
}
{	mv_s	r1,r5
	add	#12,r11,r2
}
{	st_v	v1,(r11)
	sub	#4,r2,r1
}
	ld_v	(r11),v0
	nop
	st_s	r0,rz
	ld_s	acshift,r0
	st_s	#30,acshift
	st_v	v3,(r11)
{	ld_s	(r1),r4
	add	#16,r1
}
{	ld_s	(r1),r5
	sub	#12,r1
}
{	ld_s	(r1),r6
	mul	r3,r4,>>acshift,r12
	add	#16,r1
}
{	ld_s	(r1),r8
	mul	r2,r5,>>acshift,r13
	sub	#12,r1
}
{	ld_s	(r1),r9
	mul	r2,r4,>>acshift,r4
	add	#16,r1
}
{	ld_s	(r1),r10
	mul	r3,r5,>>acshift,r5
	sub	#24,r1
}
{	sub	r13,r12,r14
	mul	r3,r6,>>acshift,r13
}
{	st_s	r14,(r1)
	mul	r2,r6,>>acshift,r6
	add	#16,r1
}
{	mul	r2,r8,>>acshift,r12
	add	r5,r4
}
{	st_s	r4,(r1)
	mul	r3,r8,>>acshift,r8
	sub	#12,r1
}
{	sub	r12,r13,r14
	mul	r3,r9,>>acshift,r12
}
{	st_s	r14,(r1)
	mul	r2,r9,>>acshift,r9
	add	#16,r1
}
{	mul	r2,r10,>>acshift,r13
	add	r6,r8
}
{	st_s	r8,(r1)
	mul	r3,r10,>>acshift,r10
	sub	#12,r1
}
	sub	r13,r12,r14
{	st_s	r14,(r1)
	addm	r9,r10,r10
	add	#16,r1
}
{	st_s	r10,(r1)
	sub	#12,r1
}
{	ld_s	(r1),r8
	add	#16,r1
}
{	ld_s	(r1),r9
	sub	#16,r1
}
	mul	r3,r8,>>acshift,r12
	mul	r2,r9,>>acshift,r13
	mul	r2,r8,>>acshift,r14
{	mul	r3,r9,>>acshift,r13
	sub	r13,r12
}
{	st_s	r12,(r1)
	add	#16,r1
}
{	st_s	r0,acshift
	add	r14,r13
}
{	st_s	r13,(r1)
	rts
}
	ld_v	(r11),v3
	sub	r0,r0
_mdRotMatrixXYZ:
_mdRotMatrix:
{	and	#-16,r31,r11
	ld_s	rz,r2
}
	sub	#16,r11
{	st_v	v3,(r11)
	sub	#16,r11
}
	mv_v	v0,v3
{	st_v	v4,(r11)
	jsr	_FixSinCos
	sub	#16,r11
}
{	ld_s	(r12),r0
	add	#12,r11,r2
}
	sub	#4,r2,r1
	ld_v	(r11),v1
	add	#4,r12
{	mv_s	r6,r17
	jsr	_FixSinCos
	copy	r7,r16
}
{	add	#12,r11,r2
	ld_s	(r12),r0
}
	sub	#4,r2,r1
	ld_v	(r11),v1
	add	#4,r12
{	mv_s	r6,r19
	jsr	_FixSinCos
	copy	r7,r18
}
{	add	#12,r11,r2
	ld_s	(r12),r0
}
	sub	#4,r2,r1
{	ld_s	acshift,r12
	subm	r10,r10,r10
	add	#8,r13
}
{	st_s	#32,acshift
	sub	#1,r10
}
{	asr	#2,r19,r0
	ld_v	(r11),v1
}
	add	#16,r11
{	st_s	r14,rz
	mul	r18,r7,>>acshift,r8
}
{	st_s	r0,(r13)
	mul	r18,r6,>>acshift,r9
	sub	#8,r13
}
{	st_s	r8,(r13)
	mul	r17,r18,>>acshift,r8
	add	#4,r13
}
{	mul	r16,r18,>>acshift,r4
	neg	r9
}
{	st_s	r9,(r13)
	add	#36,r13
	mul	r10,r8,>>#0,r8
}
{	st_s	r4,(r13)
	mul	r16,r6,>>acshift,r4
	sub	#16,r13
}
{	st_s	r8,(r13)
	mul	r17,r19,>>acshift,r8
	sub	#8,r13
}
{	mul	r16,r7,>>acshift,r0
	copy	r7,r5
}
{	mul	r8,r5,>>#30,r5
	copy	r8,r1
}
{	mul	r6,r1,>>#30,r1
	copy	r7,r8
}
{	mul	r16,r19,>>acshift,r5
	add	r5,r4
}
{	st_s	r4,(r13)
	mul	r17,r6,>>acshift,r9
	add	#4,r13
}
{	mul	r5,r8,>>#30,r8
	sub	r1,r0
}
{	st_s	r0,(r13)
	mul	r5,r6,>>#30,r6
	add	#12,r13
}
{	mul	r17,r7,>>acshift,r8
	sub	r8,r9
}
{	st_s	r9,(r13)
	add	#4,r13
}
{	st_s	r12,acshift
	add	r8,r6
}
	st_s	r6,(r13)
{	ld_v	(r11),v4
	rts
	add	#16,r11
}
	ld_v	(r11),v3
	add	#16,r11
_mdRotMatrixYXZ:
{	and	#-16,r31,r11
	ld_s	rz,r2
}
	sub	#16,r11
{	st_v	v3,(r11)
	sub	#16,r11
}
	mv_v	v0,v3
{	st_v	v4,(r11)
	jsr	_FixSinCos
	sub	#16,r11
}
{	ld_s	(r12),r0
	add	#12,r11,r2
}
	sub	#4,r2,r1
	ld_v	(r11),v1
	add	#4,r12
{	mv_s	r6,r17
	jsr	_FixSinCos
	copy	r7,r16
}
{	add	#12,r11,r2
	ld_s	(r12),r0
}
	sub	#4,r2,r1
	ld_v	(r11),v1
	add	#4,r12
{	mv_s	r6,r19
	jsr	_FixSinCos
	copy	r7,r18
}
{	add	#12,r11,r2
	ld_s	(r12),r0
}
	sub	#4,r2,r1
{	ld_s	acshift,r12
	subm	r10,r10,r10
	add	#24,r13
}
{	st_s	#32,acshift
	sub	#1,r10
}
{	asr	#2,r17,r0
	ld_v	(r11),v1
}
	add	#16,r11
{	st_s	r14,rz
	mul	r16,r7,>>acshift,r8
	neg	r0
}
{	st_s	r0,(r13)
	mul	r16,r6,>>acshift,r9
	sub	#4,r13
}
{	st_s	r8,(r13)
	mul	r16,r18,>>acshift,r8
	sub	#4,r13
}
{	st_s	r9,(r13)
	mul	r19,r16,>>acshift,r9
	add	#24,r13
}
{	st_s	r8,(r13)
	sub	#32,r13
	mul	r17,r19,>>acshift,r8
}
{	st_s	r9,(r13)
	mul	r18,r7,>>acshift,r4
}
{	mul	r6,r8,>>#30,r8
	copy	r8,r9
}
{	mul	r18,r6,>>acshift,r5
	sub	#8,r13
}
{	mul	r7,r9,>>#30,r9
	add	r8,r4
}
{	st_s	r4,(r13)
	mul	r18,r17,>>acshift,r4
	neg	r5
}
{	mul	r19,r7,>>acshift,r9
	add	r9,r5
}
{	mul	r6,r4,>>#30,r4
	mv_s	r4,r0
	add	#4,r13
}
{	st_s	r5,(r13)
	mul	r7,r0,>>#30,r0
	add	#28,r13
}
{	mul	r19,r6,>>acshift,r8
	sub	r9,r4
}
{	st_s	r4,(r13)
	add	#4,r13
}
{	st_s	r12,acshift
	add	r8,r0
}
	st_s	r0,(r13)
{	ld_v	(r11),v4
	rts
	add	#16,r11
}
	ld_v	(r11),v3
	add	#16,r11
_mdRotMatrixZYX:
{	and	#-16,r31,r11
	ld_s	rz,r2
}
	sub	#16,r11
{	st_v	v3,(r11)
	sub	#16,r11
}
	mv_v	v0,v3
{	st_v	v4,(r11)
	jsr	_FixSinCos
	sub	#16,r11
}
{	ld_s	(r12),r0
	add	#12,r11,r2
}
	sub	#4,r2,r1
	ld_v	(r11),v1
	add	#4,r12
{	mv_s	r6,r17
	jsr	_FixSinCos
	copy	r7,r16
}
{	add	#12,r11,r2
	ld_s	(r12),r0
}
	sub	#4,r2,r1
	ld_v	(r11),v1
	add	#4,r12
{	mv_s	r6,r19
	jsr	_FixSinCos
	copy	r7,r18
}
{	add	#12,r11,r2
	ld_s	(r12),r0
}
	sub	#4,r2,r1
{	ld_s	acshift,r12
	add	#32,r13
	subm	r10,r10,r10
}
{	st_s	#32,acshift
	sub	#1,r10
}
{	asr	#2,r19,r0
	ld_v	(r11),v1
}
{	mul	r10,r0,>>#0,r0
	add	#16,r11
}
{	st_s	r14,rz
	mul	r18,r17,>>acshift,r8
}
{	st_s	r0,(r13)
	mul	r18,r16,>>acshift,r9
	add	#4,r13
}
{	st_s	r8,(r13)
	mul	r6,r18,>>acshift,r8
	add	#4,r13
}
{	st_s	r9,(r13)
	mul	r7,r18,>>acshift,r9
	sub	#24,r13
}
{	st_s	r8,(r13)
	mul	r6,r16,>>acshift,r8
	sub	#16,r13
}
{	st_s	r9,(r13)
	mul	r7,r19,>>acshift,r9
	add	#4,r13
}
{	mul	r6,r17,>>acshift,r4
	neg	r8
}
{	mul	r17,r9,>>#30,r9
	copy	r9,r5
}
{	mul	r16,r5,>>#30,r5
	copy	r4,r1
}
{	mul	r7,r16,>>acshift,r0
	add	r9,r8
}
{	st_s	r8,(r13)
	mul	r19,r1,>>#30,r1
	add	#4,r13
}
{	mul	r6,r19,>>acshift,r8
	add	r5,r4
}
{	st_s	r4,(r13)
	mul	r17,r7,>>acshift,r9
	add	r1,r0
}
{	mul	r16,r8,>>#30,r8
	add	#12,r13
}
{	st_s	r0,(r13)
	neg	r9
}
{	addm	r8,r9,r0
	st_s	r12,acshift
	add	#4,r13
}
	st_s	r0,(r13)
{	ld_v	(r11),v4
	rts
	add	#16,r11
}
	ld_v	(r11),v3
	add	#16,r11
_mdSetFarZ:
	rts
	st_s	r0,_MPT_FarZ
	sub	r0,r0
_mdSetNearZ:
	mv_s	#$80000,r2
	cmp	r2,r0
	rts	ge
{	st_s	r0,_MPT_NearZ
	rts
}
	sub	r0,r0
	st_s	r2,_MPT_NearZ
_mdSetNearFarZ:
	mv_s	#$80000,r2
	cmp	r2,r0
{	st_s	r1,_MPT_FarZ
	rts	ge
}
{	st_s	r0,_MPT_NearZ
	rts
}
	sub	r0,r0
	st_s	r2,_MPT_NearZ
_mdSetFrustum:
{	mv_s	#$80000,r10
	asl	#3,r1,r8
}
{	st_s	r4,_MPT_NearZ
	cmp	r10,r4
}
{	bra	ge,`L1_8ec
	st_s	r5,_MPT_FarZ
	asl	#3,r2,r9
}
	st_s	r8,_MPT_OffX
	st_s	r9,_MPT_OffY
	st_s	r10,_MPT_NearZ
`L1_8ec:
{	mv_s	r3,r6
	copy	r1,r5
}
{	ld_s	rz,r7
	and	#-16,r31,r11
}
{	mul	r2,r6,>>#0,r6
	sub	#16,r11
}
{	jsr	_FixSinCos
	lsr	#1,r0
}
{	st_v	v1,(r11)
	sub	#8,r11
}
{	mv_s	r11,r1
	add	#4,r11,r2
}
{	ld_s	(r11),r0
	add	#4,r11
}
	ld_s	(r11),r8
	cmp	#0,r0
	jsr	ne,_Recip
	mv_s	#30,r1
	add	#4,r11
	ld_v	(r11),v1
	add	#1,r1
{	mul	r8,r5,>>#10,r5
	mv_s	#_MPT_Ambient,r3
}
{	mul	r8,r6,>>#26,r6
	st_s	r7,rz
}
{	mv_s	#-256,r2
	mul	r0,r5,>>r1,r5
}
{	st_s	r2,(r3)
	mul	r0,r6,>>r1,r6
	rts
}
	st_s	r5,_MPT_ScaleX
	st_s	r6,_MPT_ScaleY
_mdRot:
	push	v3
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	add	#4,r1,r2
}
	add	#8,r1,r3
	ld_v	_MPT_TransformMatrix,v2
	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r4,r8,>>#28,r8
	mul	r5,r9,>>#28,r9
	mul	r6,r10,>>#28,r10
{	mul	r4,r12,>>#28,r12
	add	r9,r8
}
{	add	r10,r8,r0
	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
}
	mul	r6,r14,>>#28,r14
{	st_s	r0,(r1)
	mul	r4,r8,>>#28,r8
	add	r13,r12
}
{	mul	r5,r9,>>#28,r9
	add	r14,r12
}
{	st_s	r12,(r2)
	mul	r6,r10,>>#28,r10
}
{	rts
	pop	v3
	add	r9,r8
}
	add	r10,r8
{	st_s	r8,(r3)
	sub	r0,r0
}
_mdRot4:
{	bra	RotCore
	ld_s	rc0,r3
}
	st_s	#4,rc0
	push	v3
_mdRot3:
{	bra	RotCore
	ld_s	rc0,r3
}
	st_s	#3,rc0
	push	v3
_mdRotN:
	ld_s	rc0,r3
	st_s	r2,rc0
	push	v3

	.module	MPT
RotCore:
	ld_v	_MPT_TransformMatrix,v2
	copy	r0,r7
{	ld_s	(r7),r4
	add	#4,r7
}
{	ld_s	(r7),r5
	add	#4,r7
}
{	ld_s	(r7),r6
	mul	r4,r8,>>#28,r8
}
	mul	r5,r9,>>#28,r9
`L1_9f2:
{	mul	r6,r10,>>#28,r10
	ld_v	_MPT_TransformMatrix+$10,v3
}
	add	r9,r8
{	add	r10,r8,r2
	mul	r4,r12,>>#28,r12
}
{	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
	add	#4,r7
}
	mul	r6,r14,>>#28,r14
{	mul	r4,r8,>>#28,r8
	ld_s	(r7),r4
	add	#4,r7
}
{	mul	r5,r9,>>#28,r9
	ld_s	(r7),r5
	add	#4,r7
}
{	mul	r6,r10,>>#28,r10
	ld_s	(r7),r6
	add	r13,r12
}
{	addr	#0,rx
	dec	rc0
	add	r14,r12
}
{	ld_v	_MPT_TransformMatrix,v2
	addm	r9,r10,r14
	copy	r8,r13
}
{	bra	c0ne,`L1_9f2
	st_s	r2,(r1)
	addm	r14,r13,r13
	add	#4,r1
}
{	st_s	r12,(r1)
	mul	r4,r8,>>#28,r8
	add	#4,r1
}
{	st_s	r13,(r1)
	mul	r5,r9,>>#28,r9
	add	#4,r1
}
{	st_s	r3,rc0
	rts
}
	pop	v3
	sub	r0,r0
_mdRotTrans:
	push	v3
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	add	#4,r1,r2
}
	add	#8,r1,r3
	ld_v	_MPT_TransformMatrix,v2
	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r4,r8,>>#28,r8
	mul	r5,r9,>>#28,r9
{	mul	r6,r10,>>#28,r10
	add	r11,r8
}
{	mul	r4,r12,>>#28,r12
	add	r9,r8
}
{	add	r10,r8,r0
	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	st_s	r0,(r1)
	mul	r4,r8,>>#28,r8
	add	r13,r12
}
{	mul	r5,r9,>>#28,r9
	add	r14,r12
}
{	st_s	r12,(r2)
	mul	r6,r10,>>#28,r10
	add	r11,r8
}
{	rts
	pop	v3
	add	r9,r8
}
	add	r10,r8
{	st_s	r8,(r3)
	sub	r0,r0
}
_mdRotTrans4:
{	bra	RotTransCore
	ld_s	rc0,r3
}
	st_s	#4,rc0
	push	v3
_mdRotTrans3:
{	bra	RotTransCore
	ld_s	rc0,r3
}
	st_s	#3,rc0
	push	v3
_mdRotTransN:
	ld_s	rc0,r3
	st_s	r2,rc0
	push	v3
RotTransCore:
	ld_v	_MPT_TransformMatrix,v2
	copy	r0,r7
{	ld_s	(r7),r4
	add	#4,r7
}
{	ld_s	(r7),r5
	add	#4,r7
}
{	ld_s	(r7),r6
	mul	r4,r8,>>#28,r8
}
	mul	r5,r9,>>#28,r9
`L1_b00:
{	mul	r6,r10,>>#28,r10
	ld_v	_MPT_TransformMatrix+$10,v3
	add	r11,r8
}
	add	r9,r8
{	add	r10,r8,r2
	mul	r4,r12,>>#28,r12
}
{	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
	add	#4,r7
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	mul	r4,r8,>>#28,r8
	ld_s	(r7),r4
	add	#4,r7
}
{	mul	r5,r9,>>#28,r9
	ld_s	(r7),r5
	add	#4,r7
}
{	mul	r6,r10,>>#28,r10
	ld_s	(r7),r6
	add	r13,r12
}
{	addr	#0,rx
	dec	rc0
	add	r14,r12
}
{	ld_v	_MPT_TransformMatrix,v2
	add	r11,r8,r13
	addm	r9,r10,r14
}
{	bra	c0ne,`L1_b00
	st_s	r2,(r1)
	addm	r14,r13,r13
	add	#4,r1
}
{	st_s	r12,(r1)
	mul	r4,r8,>>#28,r8
	add	#4,r1
}
{	st_s	r13,(r1)
	mul	r5,r9,>>#28,r9
	add	#4,r1
}
{	st_s	r3,rc0
	rts
}
	pop	v3
	sub	r0,r0
_mdPers:
{	ld_s	(r0),r8
	add	#8,r0
}
{	ld_s	(r0),r4
	sub	#4,r0
}
{	ld_s	(r0),r9
	add	#8,r1
}
	msb	r4,r5
{	ld_s	_MPT_ScaleX,r10
	sub	#9,r5,r6
}
{	ld_s	_MPT_ScaleY,r11
	as	>>r6,r4,r6
}
{	bra	le,`L1_bae,nop
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_bae:
	copy	r4,r7
	mul	r6,r7,>>r5,r7
	ld_s	_MPT_OffX,r2
{	st_s	r4,(r1)
	sub	r7,#$40000000,r7
}
	mul	r7,r6,>>#29,r6
	ld_s	_MPT_OffY,r3
	mul	r6,r4,>>r5,r4
	sub	#8,r1
	sub	r4,#$40000000,r4
	mul	r6,r4,>>#29,r4
	add	#13,r5
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
	mul	r11,r6,>>r5,r6
	mul	r4,r8,>>#32,r8
	mul	r6,r9,>>#32,r9
{	rts
	add	r2,r8
}
{	st_s	r8,(r1)
	addm	r3,r9,r9
	add	#4,r1
}
{	st_s	r9,(r1)
	sub	r0,r0
}
_mdPers3:
{	bra	PersCore
	mv_s	#3,r2
	add	#8,r0
}
	ld_s	(r0),r4
	add	#8,r1
_mdPers4:
{	bra	PersCore
	mv_s	#4,r2
	add	#8,r0
}
	ld_s	(r0),r4
	add	#8,r1
_mdPersN:
	add	#8,r0
	ld_s	(r0),r4
	add	#8,r1
PersCore:
{	ld_s	rc0,r3
	msb	r4,r5
}
{	st_s	r2,rc0
	sub	#9,r5,r6
}
{	push	v3
	as	>>r6,r4,r6
}
{	bra	le,`L1_c50,nop
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_c50:
	sub	#8,r0
	mul	r6,r7,>>r5,r7
	ld_v	_MPT_ScaleX,v3
	sub	r7,#$40000000,r7
	mul	r7,r6,>>#29,r6
PLoop:
{	st_s	r4,(r1)
	add	#13,r5,r9
}
{	ld_s	(r0),r10
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#16,r0
}
{	sub	r4,#$40000000,r8
	ld_s	(r0),r4
}
{	mul	r6,r8,>>#29,r8
	sub	#8,r0
}
	msb	r4,r5
{	mv_s	r8,r2
	mul	r12,r8,>>r9,r8
	sub	#9,r5,r6
}
{	mul	r13,r2,>>r9,r2
	as	>>r6,r4,r6
}
{	bra	le,`L1_cc0,nop
	mul	r8,r10,>>#32,r10
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_cc0:
{	mul	r2,r11,>>#32,r11
	addr	#0,rx
	dec	rc0
	add	r14,r10
}
{	mul	r6,r7,>>r5,r7
	sub	#8,r1
}
{	bra	c0ne,PLoop
	st_s	r10,(r1)
	add	#4,r1
}
{	addm	r15,r11,r11
	sub	r7,#$40000000,r7
}
{	st_s	r11,(r1)
	mul	r7,r6,>>#29,r6
	add	#16,r1
}
{	st_s	r3,rc0
	rts
}
	pop	v3
	sub	r0,r0
_mdRotTransPers:
	push	v3
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	#8,r1,r3
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_d64,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_d64:
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	st_s	r4,(r3)
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
	mul	r7,r6,>>#29,r6
{	mul	r9,r13,>>#28,r13
	add	r12,r15,r3
}
	mul	r6,r4,>>r5,r4
{	mul	r10,r14,>>#28,r14
	add	r13,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	pop	v3
	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
	mul	r11,r6,>>r5,r6
{	mul	r2,r4,>>#32,r4
	ld_s	_MPT_OffX,r2
}
{	ld_s	_MPT_OffY,r3
	mul	r3,r6,>>#32,r6
}
{	rts
	add	r2,r4
}
{	st_s	r4,(r1)
	addm	r3,r6,r6
	add	#4,r1
}
{	st_s	r6,(r1)
	sub	r0,r0
}
_mdRotTransPers3:
{	bra	RotTransPersCore
	ld_s	rc0,r3
}
	st_s	#3,rc0
	push	v3
_mdRotTransPers4:
{	bra	RotTransPersCore
	ld_s	rc0,r3
}
	st_s	#4,rc0
	push	v3
_mdRotTransPersN:
{	bra	RotTransPersCore
	ld_s	rc0,r3
}
	st_s	r2,rc0
	push	v3
RotTransPersCore:
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
}
`L1_e1a:
{	mul	r9,r13,>>#28,r13
	add	#4,r0
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_e72,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_e72:
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	add	#8,r1
{	st_s	r4,(r1)
	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mul	r7,r6,>>#29,r6
	ld_s	(r0),r8
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	r12,r15,r7
}
{	ld_s	(r0),r9
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	mul	r10,r14,>>#28,r14
	add	r13,r7
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r7
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	ld_v	_MPT_TransformMatrix+$20,v3
	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	mul	r11,r6,>>r5,r6
	ld_s	_MPT_OffY,r5
	sub	#8,r1
}
{	mul	r2,r4,>>#32,r4
	ld_s	_MPT_OffX,r2
}
{	ld_s	(r0),r10
	mul	r7,r6,>>#32,r6
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_e1a
	add	r2,r4
}
{	st_s	r4,(r1)
	addm	r5,r6,r6
	add	#4,r1
}
{	st_s	r6,(r1)
	mul	r8,r12,>>#28,r12
	add	#8,r1
}
{	st_s	r3,rc0
	rts
}
	pop	v3
	sub	r0,r0
_mdRotTransClip:
	push	v3
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	add	#4,r1,r2
}
	add	#8,r1,r3
	ld_v	_MPT_TransformMatrix,v2
	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r4,r8,>>#28,r8
	mul	r5,r9,>>#28,r9
{	mul	r6,r10,>>#28,r10
	add	r11,r8
}
{	mul	r4,r12,>>#28,r12
	add	r9,r8
}
{	add	r10,r8,r0
	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	st_s	r0,(r1)
	mul	r4,r8,>>#28,r8
	add	r13,r12
}
{	mul	r5,r9,>>#28,r9
	add	r14,r12
}
{	st_s	r12,(r2)
	mul	r6,r10,>>#28,r10
	add	r11,r8
}
{	ld_s	_MPT_ScaleX,r4
	add	r9,r8
}
{	ld_s	_MPT_ScaleY,r5
	add	r10,r8
}
{	ld_s	_MPT_OffX,r6
	mul	r0,r4,>>#32,r4
	sub	r0,r0
}
{	ld_s	_MPT_OffY,r7
	mul	r12,r5,>>#32,r5
}
{	ld_s	_MPT_FarZ,r2
	mul	r8,r6,>>#16,r6
}
{	st_s	r8,(r3)
	mul	r8,r7,>>#16,r7
}
{	ld_s	_MPT_NearZ,r3
	sub	r8,r2
}
{	pop	v3
	subm	r4,r6,r6
	add	r6,r4
}
{	subm	r5,r7,r7
	add	r7,r5
}
{	subm	r3,r8,r8
	abs	r4
}
	addwc	r0,r0,r0
	abs	r6
	addwc	r0,r0,r0
	abs	r5
	addwc	r0,r0,r0
	abs	r7
	addwc	r0,r0,r0
	abs	r2
{	rts
	addwc	r0,r0,r0
}
	abs	r8
	addwc	r0,r0,r0
_mdRotTransClip4:
{	bra	RotTransClipCore
	ld_s	rc0,r3
}
	st_s	#4,rc0
	push	v3
_mdRotTransClip3:
{	bra	RotTransClipCore
	ld_s	rc0,r3
}
	st_s	#3,rc0
	push	v3
_mdRotTransClipN:
	ld_s	rc0,r3
	st_s	r2,rc0
	push	v3
RotTransClipCore:
	ld_v	_MPT_TransformMatrix,v2
{	push	v4
	copy	r0,r7
}
{	ld_s	(r7),r4
	subm	r16,r16,r16
	add	#4,r7
}
{	ld_s	(r7),r5
	subm	r17,r17,r17
	add	#4,r7
}
{	ld_s	(r7),r6
	mul	r4,r8,>>#28,r8
}
{	mul	r5,r9,>>#28,r9
	sub	#1,r17
}
`L1_1040:
{	mul	r6,r10,>>#28,r10
	ld_v	_MPT_TransformMatrix+$10,v3
	add	r11,r8
}
	add	r9,r8
{	add	r10,r8,r2
	mul	r4,r12,>>#28,r12
}
{	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
	add	#4,r7
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	mul	r4,r8,>>#28,r8
	ld_s	(r7),r4
	add	#4,r7
}
{	mul	r5,r9,>>#28,r9
	ld_s	(r7),r5
	add	#4,r7
}
{	mul	r6,r10,>>#28,r10
	ld_s	(r7),r6
	add	r13,r12
}
{	addr	#0,rx
	dec	rc0
	add	r14,r12
}
{	add	r11,r8,r13
	addm	r9,r10,r14
	ld_v	_MPT_ScaleX,v2
}
{	st_s	r2,(r1)
	addm	r14,r13,r13
	add	#4,r1
}
{	st_s	r12,(r1)
	mul	r2,r8,>>#32,r8
	add	#4,r1
}
{	st_s	r13,(r1)
	mul	r9,r12,>>#32,r12
	add	#4,r1
}
{	mul	r13,r10,>>#16,r10
	ld_s	_MPT_FarZ,r14
	sub	r2,r2
}
{	mul	r13,r11,>>#16,r11
	ld_s	_MPT_NearZ,r15
	copy	r8,r9
}
	add	r10,r9
{	subm	r8,r10,r10
	abs	r9
}
{	subm	r13,r14,r14
	addwc	r2,r2,r2
}
{	subm	r15,r13,r13
	abs	r10
}
{	mv_s	r12,r15
	addm	r11,r12,r12
	addwc	r2,r2,r2
}
{	subm	r15,r11,r11
	abs	r12
}
	addwc	r2,r2,r2
	abs	r11
	addwc	r2,r2,r2
	abs	r14
	addwc	r2,r2,r2
{	ld_v	_MPT_TransformMatrix,v2
	abs	r13
}
{	bra	c0ne,`L1_1040
	addwc	r2,r2,r2
}
{	mul	r4,r8,>>#28,r8
	or	r2,r16
}
{	mul	r5,r9,>>#28,r9
	and	r2,r17
}
{	st_s	r3,rc0
	copy	r17,r0
}
{	rts
	or	r16,>>#-6,r0
	pop	v4
}
	pop	v3
	nop
_mdCheckVisAABB:
{	push	v3
	and	#-16,r31,r7
}
{	ld_v	_MPT_TransformMatrix+$20,v3
	sub	#32,r7
	subm	r3,r3,r3
}
	add	#4,r3
{	ld_s	(r0),r8
	add	r3,r0
}
{	ld_s	(r0),r9
	add	r3,r0
}
{	ld_s	(r0),r10
	addm	r3,r0,r0
	asr	#1,r8,r1
}
{	ld_s	(r0),r4
	addm	r3,r0,r0
	asr	#1,r9,r2
}
{	ld_s	(r0),r5
	addm	r3,r0,r0
	asr	#1,r10,r3
}
{	ld_s	(r0),r6
	add	r4,>>#1,r1
}
{	mul	r12,r1,>>#28,r1
	add	r5,>>#1,r2
}
{	mul	r13,r2,>>#28,r2
	add	r6,>>#1,r3
}
{	mul	r14,r3,>>#28,r3
	mv_v	v2,v3
	add	r15,r1
}
{	mv_s	#16,r2
	add	r2,r1
}
{	st_v	v2,(r7)
	subm	r2,r7,r7
	copy	r6,r14
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r5,r13
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r10,r14
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r4,r12
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r9,r13
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r6,r14
}
{	st_v	v3,(r7)
	subm	r0,r0,r0
	add	r3,r1
}
{	bra	ne,`L1_11ea
	ld_v	_MPT_TransformMatrix,v2
	sub	#1,r0
}
{	ld_s	rc0,r3
	sub	r2,r2
}
{	st_s	#8,rc0
	sub	#1,r2
}
	subm	r2,r1,r1
`L1_11ea:
{	addwc	r2,r2,r2
	mul	r4,r8,>>#28,r8
}
{	mul	r5,r9,>>#28,r9
	ld_v	_MPT_TransformMatrix+$10,v3
	and	r2,r0
}
{	bra	eq,AABBTrivAccept,nop
	mul	r6,r10,>>#28,r10
	add	r11,r8
}
{	mul	r4,r12,>>#28,r12
	add	r9,r8
}
{	mul	r5,r13,>>#28,r13
	add	r10,r8,r2
	ld_v	_MPT_TransformMatrix+$20,v2
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	mul	r8,r4,>>#28,r4
	add	r13,r12
}
{	mul	r9,r5,>>#28,r5
	add	r14,r12
}
{	mul	r10,r6,>>#28,r6
	add	r4,r11,r13
	ld_v	_MPT_ScaleX,v2
}
	add	r5,r13
{	mul	r2,r8,>>#32,r8
	add	r6,r13
}
{	add	#16,r7,r2
	ld_v	(r7),v1
	mul	r9,r12,>>#32,r12
}
{	mul	r13,r10,>>#16,r10
	copy	r8,r9
}
{	mul	r13,r11,>>#16,r11
	mv_s	r2,r7
	sub	r2,r2
}
{	ld_s	_MPT_FarZ,r14
	add	r10,r9
}
{	ld_s	_MPT_NearZ,r15
	subm	r8,r10,r10
	abs	r9
}
{	addwc	r2,r2,r2
	subm	r13,r14,r14
}
{	subm	r15,r13,r13
	abs	r10
}
{	mv_s	r12,r15
	addm	r11,r12,r12
	addwc	r2,r2,r2
}
{	subm	r15,r11,r11
	abs	r12
}
	addwc	r2,r2,r2
	abs	r11
{	addwc	r2,r2,r2
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_11ea
	abs	r14
}
{	ld_v	_MPT_TransformMatrix,v2
	addwc	r2,r2,r2
}
	abs	r13
	addwc	r2,r2,r2
	and	r2,r0
{	rts	ne
	st_s	r3,rc0
}
AABBTrivAccept:
{	rts
	pop	v3
}
	sub	r0,r0
{	st_s	r3,rc0
	copy	r1,r0
}
_mdCheckVisNearZAABB:
{	push	v3
	and	#-16,r31,r7
}
{	ld_v	_MPT_TransformMatrix+$20,v3
	sub	#32,r7
	subm	r3,r3,r3
}
	add	#4,r3
{	ld_s	(r0),r8
	add	r3,r0
}
{	ld_s	(r0),r9
	add	r3,r0
}
{	ld_s	(r0),r10
	addm	r3,r0,r0
	asr	#1,r8,r1
}
{	ld_s	(r0),r4
	addm	r3,r0,r0
	asr	#1,r9,r2
}
{	ld_s	(r0),r5
	addm	r3,r0,r0
	asr	#1,r10,r3
}
{	ld_s	(r0),r6
	add	r4,>>#1,r1
}
{	mul	r12,r1,>>#28,r1
	add	r5,>>#1,r2
}
{	mul	r13,r2,>>#28,r2
	add	r6,>>#1,r3
}
{	mul	r14,r3,>>#28,r3
	mv_v	v2,v3
	add	r15,r1
}
{	mv_s	#16,r2
	add	r2,r1
}
{	st_v	v2,(r7)
	subm	r2,r7,r7
	copy	r6,r14
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r5,r13
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r10,r14
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r4,r12
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r9,r13
}
{	st_v	v3,(r7)
	subm	r2,r7,r7
	copy	r6,r14
}
{	st_v	v3,(r7)
	subm	r0,r0,r0
	add	r3,r1
}
{	bra	ne,`L1_1394
	ld_v	_MPT_TransformMatrix,v2
	sub	#1,r0
}
	ld_s	rc0,r3
{	st_s	#8,rc0
	mul	r4,r8,>>#28,r8
}
	mv_s	#1,r1
`L1_1394:
{	mul	r5,r9,>>#28,r9
	ld_v	_MPT_TransformMatrix+$10,v3
}
`L1_13a0:
{	mul	r6,r10,>>#28,r10
	add	r11,r8
}
{	mul	r4,r12,>>#28,r12
	add	r9,r8
}
{	mul	r5,r13,>>#28,r13
	add	r10,r8,r2
	ld_v	_MPT_TransformMatrix+$20,v2
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	mul	r8,r4,>>#28,r4
	add	r13,r12
}
{	mul	r9,r5,>>#28,r5
	add	r14,r12
}
{	mul	r10,r6,>>#28,r6
	add	r4,r11,r13
	ld_v	_MPT_ScaleX,v2
}
	add	r5,r13
{	mul	r2,r8,>>#32,r8
	add	r6,r13
}
{	add	#16,r7,r2
	ld_v	(r7),v1
	mul	r9,r12,>>#32,r12
}
{	mul	r13,r10,>>#16,r10
	copy	r8,r9
}
{	mul	r13,r11,>>#16,r11
	mv_s	r2,r7
	sub	r2,r2
}
{	ld_s	_MPT_FarZ,r14
	add	r10,r9
}
{	ld_s	_MPT_NearZ,r15
	subm	r8,r10,r10
	abs	r9
}
{	addwc	r2,r2,r2
	subm	r13,r14,r14
}
{	subm	r15,r13,r13
	abs	r10
}
{	mv_s	r12,r15
	addm	r11,r12,r12
	addwc	r2,r2,r2
}
{	subm	r15,r11,r11
	abs	r12
}
	addwc	r2,r2,r2
	abs	r11
	addwc	r2,r2,r2
	abs	r13
{	bra	cs,`L1_1466,nop
	addwc	r2,r2,r2
	ld_v	_MPT_TransformMatrix,v2
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_13a0
	abs	r14
}
{	addwc	r2,r2,r2
	mul	r4,r8,>>#28,r8
	ld_v	_MPT_TransformMatrix+$10,v3
}
{	mul	r5,r9,>>#28,r9
	and	r2,r0
}
`L1_1466:
{	rts	ne
	st_s	r3,rc0
}
{	rts
	pop	v3
}
	sub	r0,r0
	copy	r1,r0
_mdPersCull3:
{	bra	PersCullCore
	mv_s	#3,r2
	add	#8,r0
}
	ld_s	(r0),r4
	add	#8,r1
_mdPersCull4:
{	mv_s	#4,r2
	add	#8,r0
}
	ld_s	(r0),r4
	add	#8,r1
PersCullCore:
{	ld_s	rc0,r3
	msb	r4,r5
}
{	st_s	r2,rc0
	sub	#9,r5,r6
}
{	push	v3
	as	>>r6,r4,r6
}
{	bra	le,`L1_14b0,nop
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_14b0:
	sub	#8,r0
{	or	r2,>>#-16,r3
	mul	r6,r7,>>r5,r7
}
	ld_v	_MPT_ScaleX,v3
	sub	r7,#$40000000,r7
	mul	r7,r6,>>#29,r6
PCLoop:
{	st_s	r4,(r1)
	add	#13,r5,r9
}
{	ld_s	(r0),r10
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#16,r0
}
{	sub	r4,#$40000000,r8
	ld_s	(r0),r4
}
{	mul	r6,r8,>>#29,r8
	sub	#8,r0
}
	msb	r4,r5
{	mv_s	r8,r2
	mul	r12,r8,>>r9,r8
	sub	#9,r5,r6
}
{	mul	r13,r2,>>r9,r2
	as	>>r6,r4,r6
}
{	bra	le,`L1_1520,nop
	mul	r8,r10,>>#32,r10
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_1520:
{	mul	r2,r11,>>#32,r11
	addr	#0,rx
	dec	rc0
	add	r14,r10
}
{	mul	r6,r7,>>r5,r7
	sub	#8,r1
}
{	bra	c0ne,PCLoop
	st_s	r10,(r1)
	add	#4,r1
}
{	addm	r15,r11,r11
	sub	r7,#$40000000,r7
}
{	st_s	r11,(r1)
	mul	r7,r6,>>#29,r6
	add	#16,r1
}
{	pop	v3
	btst	#16,r3
}
{	bra	ne,_mdCull3
	sub	#44,r1,r0
}
{	bra	_mdCull4
	bits	#15,>>#0,r3
}
	st_s	r3,rc0
	sub	#12,r0
_mdRotTransPersCull3:
{	bra	RotTransPersCullCore
	ld_s	rc0,r3
}
	st_s	#3,rc0
{	push	v3
	or	#1,<>#-16,r3
}
_mdRotTransPersCull4:
{	bra	RotTransPersCullCore
	ld_s	rc0,r3
}
	st_s	#4,rc0
	push	v3
RotTransPersCullCore:
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
}
`L1_158e:
{	mul	r9,r13,>>#28,r13
	add	#4,r0
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_15e4,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_15e4:
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	add	#8,r1
{	st_s	r4,(r1)
	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mul	r7,r6,>>#29,r6
	ld_s	(r0),r8
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	r12,r15,r7
}
{	ld_s	(r0),r9
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	mul	r10,r14,>>#28,r14
	add	r13,r7
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r7
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	ld_v	_MPT_TransformMatrix+$20,v3
	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	mul	r11,r6,>>r5,r6
	ld_s	_MPT_OffY,r5
	sub	#8,r1
}
{	mul	r2,r4,>>#32,r4
	ld_s	_MPT_OffX,r2
}
{	ld_s	(r0),r10
	mul	r7,r6,>>#32,r6
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_158e
	add	r2,r4
}
{	st_s	r4,(r1)
	addm	r5,r6,r6
	add	#4,r1
}
{	st_s	r6,(r1)
	mul	r8,r12,>>#28,r12
	add	#8,r1
}
{	pop	v3
	btst	#16,r3
}
{	bra	ne,_mdCull3
	sub	#36,r1,r0
}
{	bra	_mdCull4
	bits	#15,>>#0,r3
}
	st_s	r3,rc0
	sub	#12,r0
_mdCull3:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r8
	add	#8,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#8,r0
}
{	ld_s	(r0),r6
	subm	r4,r5,r5
	add	#4,r0
}
{	ld_s	(r0),r10
	sub	r8,r9
}
	sub	r4,r6
{	mul	r9,r6,>>#4,r6
	sub	r8,r10
}
	mul	r10,r5,>>#4,r5
	sub	r0,r0
{	rts
	sub	r5,r6
}
	abs	r6
	addwc	r0,r0,r0
_mdCull4:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r8
	add	#8,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#8,r0
}
{	ld_s	(r0),r6
	subm	r4,r5,r2
	add	#4,r0
}
{	ld_s	(r0),r10
	subm	r8,r9,r3
	add	#8,r0
}
{	ld_s	(r0),r7
	subm	r6,r4,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r3,r4,>>#4,r4
	sub	r10,r8
}
{	mul	r2,r8,>>#4,r8
	sub	r5,r6
}
{	mv_s	#0,r0
	sub	r5,r7
}
{	subm	r4,r8,r8
	sub	r9,r11
}
{	mul	r6,r11,>>#4,r11
	sub	r9,r10
}
{	mul	r7,r10,>>#4,r10
	abs	r8
}
	addwc	r0,r0,r0
{	rts
	sub	r10,r11
}
	abs	r11
	addwc	r0,r0,r0
_mdClip:
{	ld_v	_MPT_ScaleX,v1
	copy	r0,r2
}
{	ld_v	_MPT_NearZ,v2
	sub	r0,r0
}
	add	r6,r6
{	ld_s	(r2),r4
	addm	r7,r7,r7
	add	#4,r2
}
{	ld_s	(r2),r5
	add	#4,r2
}
{	subm	r4,r6,r10
	abs	r4
}
	addwc	r0,r0,r0
	abs	r10
	addwc	r0,r0,r0
{	subm	r5,r7,r10
	abs	r5
}
{	ld_s	(r2),r4
	addwc	r0,r0,r0
}
	abs	r10
{	addwc	r0,r0,r0
	subm	r4,r9,r10
}
{	subm	r8,r4,r4
	abs	r10
}
{	rts
	addwc	r0,r0,r0
}
	abs	r4
	addwc	r0,r0,r0
_mdClip3:
{	ld_s	rc0,r3
	bra	ClipCore
}
{	ld_v	_MPT_ScaleX,v1
	sub	r1,r1
}
{	ld_v	_MPT_NearZ,v2
	add	#3,r1
}
_mdClip4:
{	ld_s	rc0,r3
	bra	ClipCore
}
{	ld_v	_MPT_ScaleX,v1
	sub	r1,r1
}
{	ld_v	_MPT_NearZ,v2
	add	#4,r1
}
_mdClipN:
	ld_s	rc0,r3
	ld_v	_MPT_ScaleX,v1
	ld_v	_MPT_NearZ,v2
ClipCore:
{	st_s	r1,rc0
	subm	r0,r0,r0
	copy	r0,r2
}
{	mv_s	#0,r1
	addm	r6,r6,r6
	sub	#1,r0
}
{	ld_s	(r2),r4
	addm	r7,r7,r7
	add	#4,r2
}
{	ld_s	(r2),r5
	subm	r11,r11,r11
	add	#4,r2
}
`L1_17d8:
{	subm	r4,r6,r10
	abs	r4
}
	addwc	r11,r11,r11
	abs	r10
	addwc	r11,r11,r11
{	subm	r5,r7,r10
	abs	r5
}
{	ld_s	(r2),r4
	addwc	r11,r11,r11
}
	abs	r10
{	addwc	r11,r11,r11
	subm	r4,r9,r10
}
{	subm	r8,r4,r4
	abs	r10
}
{	mv_s	#4,r10
	addwc	r11,r11,r11
}
{	addm	r10,r2,r2
	addr	#0,rx
	dec	rc0
	abs	r4
}
{	bra	c0ne,`L1_17d8
	addwc	r11,r11,r11
	ld_s	(r2),r4
	addm	r10,r2,r2
}
{	ld_s	(r2),r5
	addm	r10,r2,r2
	rts
	or	r11,r1
}
{	subm	r11,r11,r11
	and	r11,r0
}
{	or	r1,>>#-6,r0
	st_s	r3,rc0
}
_mdRTPSBoard:
	push	v3
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	#8,r1,r3
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_195a,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	nop
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r9
	mul	r11,r6,>>r5,r6
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r5
}
{	mul	r6,r3,>>#32,r3
	ld_s	(r0),r10
	add	#4,r0
}
{	ld_s	(r0),r11
	add	r5,r2
}
{	mul	r4,r10,>>#32,r10
	add	r9,r3
}
{	pop	v3
	mul	r6,r11,>>#32,r11
}
	sub	r10,>>#1,r2
{	st_s	r2,(r1)
	subm	r11,r3,r3
	add	#4,r1
}
{	st_s	r3,(r1)
	add	#4,r1
}
{	rts
	st_s	r8,(r1)
	add	#4,r1
}
	or	r10,>>#-16,r11
{	st_s	r11,(r1)
	sub	r0,r0
}
`L1_195a:
{	rts
	sub	r0,r0
}
	pop	v3
	sub	#1,r0
_mdRTPDpqSBoard:
	push	v4
{	push	v3
	copy	r2,r18
}
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	#8,r1,r3
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	ld_s	_MPT_FogNZ,r17
	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
{	ld_s	_MPT_FogMulZ,r16
	as	>>r6,r4,r6
}
{	bra	le,`L1_1ae0,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
{	ld_w	(r6),r6
	sub	r17,r4,r17
}
{	bra	pl,`L1_1a10
	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	ld_s	(r18),r19
	sub	r17,r17
`L1_1a10:
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	mul	r4,r17,>>r5,r17
	and	#-256,r19,r19
}
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r9
	mul	r11,r6,>>r5,r6
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r5
	copy	r18,r7
}
{	mul	r6,r3,>>#32,r3
	ld_s	(r0),r10
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r17,r16,>>#32,r16
	add	r5,r2
}
{	mul	r4,r10,>>#32,r10
	add	r9,r3
}
{	pop	v3
	mul	r6,r11,>>#32,r11
	sat	#9,r16,r16
}
{	bra	ne,`L1_1ac4
	pop	v4
	or	r16,r19,r9
}
	sub	r0,r0
{	st_s	r9,(r7)
	sub	r10,>>#1,r2
	subm	r11,r3,r3
}
	or	#1,<>#-6,r0
`L1_1ac4:
{	mul	#1,r10,>>#-16,r10
	st_s	r2,(r1)
	add	#4,r1
}
{	rts
	st_s	r3,(r1)
	add	#4,r1
}
{	st_s	r8,(r1)
	addm	r10,r11,r11
	add	#4,r1
}
	st_s	r11,(r1)
`L1_1ae0:
{	rts
	pop	v3
	sub	r0,r0
}
	pop	v4
	sub	#1,r0
_mdRTPClipSBoard:
	push	v3
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	#8,r1,r3
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_1c54,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	nop
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r9
	mul	r11,r6,>>r5,r6
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r5
}
{	mul	r6,r3,>>#32,r3
	ld_s	(r0),r10
	add	#4,r0
}
{	ld_s	(r0),r11
	add	r5,r2
}
{	mul	r4,r10,>>#32,r10
	add	r9,r3
}
{	mul	r6,r11,>>#32,r11
	ld_v	_MPT_NearZ,v3
	sub	r0,r0
}
	sub	r10,>>#1,r2
{	mv_s	#4,r6
	addm	r5,r5,r5
	add	r10,r2,r4
}
{	st_s	r2,(r1)
	addm	r9,r9,r9
	abs	r4
}
{	addwc	r0,r0,r0
	subm	r2,r5,r5
}
{	addm	r6,r1,r1
	abs	r5
}
{	addwc	r0,r0,r0
	mv_s	r3,r5
	subm	r11,r3,r3
}
{	st_s	r3,(r1)
	addm	r6,r1,r1
	abs	r5
}
{	addwc	r0,r0,r0
	subm	r3,r9,r9
}
{	st_s	r8,(r1)
	addm	r6,r1,r1
	abs	r9
}
{	addwc	r0,r0,r0
	subm	r8,r13,r13
}
{	subm	r12,r8,r8
	abs	r13
}
	addwc	r0,r0,r0
	or	r10,>>#-16,r11
{	rts
	pop	v3
	abs	r8
}
	addwc	r0,r0,r0
	st_s	r11,(r1)
`L1_1c54:
{	rts
	sub	r0,r0
}
	pop	v3
	sub	#1,r0
_mdRTPDpqClipSBoard:
	push	v4
{	push	v3
	copy	r2,r18
}
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	add	#8,r1,r3
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	ld_s	_MPT_FogNZ,r17
	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
{	ld_s	_MPT_FogMulZ,r16
	as	>>r6,r4,r6
}
{	bra	le,`L1_1e0c,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
{	ld_w	(r6),r6
	sub	r17,r4,r17
}
{	bra	pl,`L1_1cf0
	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	ld_s	(r18),r19
	sub	r17,r17
`L1_1cf0:
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r11
	add	#13,r5
}
{	mul	r4,r17,>>r5,r17
	and	#-256,r19,r19
}
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r9
	mul	r11,r6,>>r5,r6
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r5
}
{	mul	r6,r3,>>#32,r3
	ld_s	(r0),r10
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r17,r16,>>#32,r16
	add	r5,r2
}
{	mul	r4,r10,>>#32,r10
	add	r9,r3
}
{	mul	r6,r11,>>#32,r11
	ld_v	_MPT_NearZ,v3
	sat	#9,r16,r16
}
{	bra	ne,`L1_1dae
	or	r16,r19
}
{	mv_s	#4,r6
	addm	r5,r5,r5
	add	r10,r2,r4
}
{	st_s	r19,(r18)
	sub	r10,>>#1,r2
	subm	r0,r0,r0
}
	or	#1,<>#0,r0
`L1_1dae:
{	st_s	r2,(r1)
	addm	r9,r9,r9
	abs	r4
}
{	addwc	r0,r0,r0
	subm	r2,r5,r5
}
{	addm	r6,r1,r1
	abs	r5
}
{	addwc	r0,r0,r0
	mv_s	r3,r5
	subm	r11,r3,r3
}
{	st_s	r3,(r1)
	addm	r6,r1,r1
	abs	r5
}
{	addwc	r0,r0,r0
	subm	r3,r9,r9
}
{	st_s	r8,(r1)
	addm	r6,r1,r1
	abs	r9
}
{	addwc	r0,r0,r0
	subm	r8,r13,r13
}
{	subm	r12,r8,r8
	abs	r13
}
	addwc	r0,r0,r0
{	or	r10,>>#-16,r11
	pop	v3
}
{	rts
	pop	v4
	abs	r8
}
	addwc	r0,r0,r0
	st_s	r11,(r1)
`L1_1e0c:
{	rts
	pop	v3
	sub	r0,r0
}
	pop	v4
	sub	#1,r0
_mdRTPTBoard:
{	mv_s	#3,r11
	bra	RTPBoardCore
}
	push	v3
	ld_v	_MPT_TransformMatrix+$20,v3
	nop
_mdRTPQBoard:
	mv_s	#4,r11
	push	v3
	ld_v	_MPT_TransformMatrix+$20,v3
RTPBoardCore:
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
	mul	r9,r13,>>#28,r13
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_1f6a,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	nop
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r7
	add	#13,r5
}
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r9
	mul	r7,r6,>>r5,r6
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r5
}
{	sub	r12,#0,r7
	mul	r6,r3,>>#32,r3
}
{	mv_s	r13,r5
	add	r5,r2
}
{	mul	r6,r7,>>#32,r7
	add	r9,r3
}
	mul	r4,r5,>>#32,r5
	mul	r12,r4,>>#32,r4
	mul	r13,r6,>>#32,r6
`L1_1f28:
{	ld_s	(r0),r12
	add	#4,r0
}
{	ld_s	(r0),r13
	add	#4,r0
}
{	mul	r5,r12,>>#28,r12
	copy	r12,r14
}
{	mul	r4,r13,>>#28,r13
	copy	r13,r15
}
{	mul	r7,r14,>>#28,r14
	add	r2,r12
}
{	mul	r6,r15,>>#28,r15
	add	r12,r13
}
	add	r3,r14
{	addm	r14,r15,r15
	sub	#1,r11
}
{	bra	ne,`L1_1f28
	st_s	r13,(r1)
	add	#4,r1
}
{	st_s	r15,(r1)
	add	#4,r1
}
{	rts
	st_s	r8,(r1)
	add	#4,r1
}
	pop	v3
	sub	r0,r0
`L1_1f6a:
{	rts
	sub	r0,r0
}
	pop	v3
	sub	#1,r0
_mdRTPDpqTBoard:
{	mv_s	#3,r11
	bra	RTPDpqBoardCore
}
	push	v4
	push	v3
_mdRTPDpqQBoard:
	mv_s	#4,r11
	push	v4
	push	v3
RTPDpqBoardCore:
{	ld_v	_MPT_TransformMatrix+$20,v3
	copy	r2,r18
}
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
	mul	r9,r13,>>#28,r13
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	ld_s	_MPT_FogNZ,r17
	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
{	ld_s	_MPT_FogMulZ,r16
	as	>>r6,r4,r6
}
{	bra	le,`L1_2100,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
{	ld_w	(r6),r6
	sub	r17,r4,r17
}
{	bra	pl,`L1_2010
	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	nop
	sub	r17,r17
`L1_2010:
{	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r7
	add	#13,r5
}
	mul	r4,r17,>>r5,r17
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r9
	mul	r7,r6,>>r5,r6
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r5
}
{	sub	r12,#0,r7
	mul	r6,r3,>>#32,r3
}
{	mv_s	r13,r5
	mul	r17,r16,>>#32,r16
	add	r5,r2
}
{	mul	r6,r7,>>#32,r7
	add	r9,r3
}
{	mv_s	#4,r9
	mul	r4,r5,>>#32,r5
}
{	mul	r12,r4,>>#32,r4
	sat	#9,r16,r16
}
	mul	r13,r6,>>#32,r6
`L1_20a0:
{	ld_s	(r0),r12
	add	#4,r0
}
{	ld_s	(r0),r13
	add	#4,r0
}
{	mul	r5,r12,>>#28,r12
	copy	r12,r14
}
{	mul	r4,r13,>>#28,r13
	copy	r13,r15
}
{	mul	r7,r14,>>#28,r14
	add	r2,r12
}
{	mul	r6,r15,>>#28,r15
	add	r12,r13
}
{	ld_s	(r18),r10
	add	r3,r14
}
	addm	r14,r15,r15
{	st_s	r13,(r1)
	addm	r9,r1,r1
	sub	#1,r11
}
{	bra	ne,`L1_20a0
	st_s	r15,(r1)
	addm	r9,r1,r1
	and	#-256,r10,r10
}
{	st_s	r8,(r1)
	addm	r9,r1,r1
	or	r16,r10
}
{	st_s	r10,(r18)
	addm	r9,r18,r18
	cmp	#0,r16
}
{	rts	ne
	pop	v3
}
{	rts
	pop	v4
}
	sub	r0,r0
	or	#1,<>#-6,r0
`L1_2100:
{	rts
	pop	v3
	sub	r0,r0
}
	pop	v4
	sub	#1,r0
_mdRTPClipTBoard:
{	push	v3
	bra	RTPClipBoardCore
	sub	r3,r3
}
{	ld_s	rc0,r11
	add	#3,r3
}
	ld_v	_MPT_TransformMatrix+$20,v3
	nop
_mdRTPClipQBoard:
{	push	v3
	sub	r3,r3
}
{	ld_s	rc0,r11
	add	#4,r3
}
	ld_v	_MPT_TransformMatrix+$20,v3
RTPClipBoardCore:
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
	mul	r9,r13,>>#28,r13
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
	as	>>r6,r4,r6
{	bra	le,`L1_22e0,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
{	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	nop
{	push	v4
	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	st_s	r3,rc0
	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r7
	add	#13,r5
}
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r19
	mul	r7,r6,>>r5,r6
	sub	r16,r16
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r18
	copy	r13,r5
}
{	ld_s	_MPT_FarZ,r9
	sub	r12,#0,r7
	mul	r6,r3,>>#32,r3
}
{	ld_s	_MPT_NearZ,r10
	mul	#1,r18,>>#-1,r18
	add	r18,r2
}
{	mul	#1,r19,>>#-1,r19
	add	r19,r3
}
{	mul	r6,r7,>>#32,r7
	sub	r8,r9
}
{	mul	r4,r5,>>#32,r5
	abs	r9
}
{	addwc	r16,r16,r16
	mul	r12,r4,>>#32,r4
	mv_s	#4,r9
}
{	mul	r13,r6,>>#32,r6
	sub	r10,r8,r13
	mv_s	#15,r10
}
{	ld_s	(r0),r12
	abs	r13
}
{	addwc	r16,r16,r16
	addm	r9,r0,r0
}
	ld_s	(r0),r13
`L1_2262:
{	mul	r5,r12,>>#28,r12
	copy	r12,r14
}
{	mul	r4,r13,>>#28,r13
	copy	r13,r15
}
{	mul	r7,r14,>>#28,r14
	add	r2,r12
}
{	mul	r6,r15,>>#28,r15
	add	r12,r13
}
{	mv_s	r13,r12
	add	r3,r14
}
{	st_s	r13,(r1)
	subm	r13,r18,r13
	abs	r12
}
{	addm	r9,r1,r1
	addwc	r12,r12,r12
}
{	addm	r9,r0,r0
	abs	r13
}
{	addwc	r12,r12,r12
	addm	r14,r15,r15
}
{	st_s	r15,(r1)
	subm	r15,r19,r14
	abs	r15
}
{	addwc	r12,r12,r15
	addm	r9,r1,r1
}
{	st_s	r8,(r1)
	addm	r9,r1,r1
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_2262
	ld_s	(r0),r12
	addm	r9,r0,r0
	abs	r14
}
{	ld_s	(r0),r13
	addwc	r15,r15,r15
}
	and	r15,r10
	st_s	r11,rc0
{	rts
	pop	v4
	copy	r16,r0
}
	pop	v3
	or	r10,>>#-2,r0
`L1_22e0:
{	rts
	sub	r0,r0
}
	pop	v3
	sub	#1,r0
_mdRTPDpqClipTBoard:
{	ld_s	rc0,r11
	bra	RTPDpqClipBoardCore
	sub	r3,r3
}
{	push	v3
	add	#3,r3
}
	push	v4
_mdRTPDpqClipQBoard:
{	ld_s	rc0,r11
	sub	r3,r3
}
{	push	v3
	add	#4,r3
}
	push	v4
RTPDpqClipBoardCore:
	ld_v	_MPT_TransformMatrix+$20,v3
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	mul	r8,r12,>>#28,r12
	ld_s	(r0),r10
	add	#4,r0
}
{	mul	r9,r13,>>#28,r13
	copy	r2,r18
}
{	mul	r10,r14,>>#28,r14
	add	r15,r12,r4
	ld_s	_MPT_TransformMatrix,r12
}
{	ld_s	_MPT_TransformMatrix+4,r13
	add	r13,r4
}
{	ld_s	_MPT_TransformMatrix+8,r14
	mul	r8,r12,>>#28,r12
	add	r14,r4
}
{	msb	r4,r5
	mul	r9,r13,>>#28,r13
	ld_s	_MPT_TransformMatrix+$c,r2
}
{	ld_s	_MPT_FogNZ,r17
	mul	r10,r14,>>#28,r14
	sub	#9,r5,r6
}
{	ld_s	_MPT_FogMulZ,r16
	as	>>r6,r4,r6
}
{	bra	le,`L1_24ee,nop
	addm	r12,r13,r13
	add	#_RecipLUTData-$100,r6,r6
}
{	ld_w	(r6),r6
	sub	r17,r4,r17
}
{	bra	pl,`L1_2390
	addm	r13,r14,r14
	copy	r4,r7
}
{	ld_v	_MPT_TransformMatrix+$10,v3
	mul	r6,r7,>>r5,r7
	add	r14,r2
}
	nop
	sub	r17,r17
`L1_2390:
{	push	v5
	mul	r8,r12,>>#28,r12
	sub	r7,#$40000000,r7
}
{	mv_s	r4,r8
	mul	r7,r6,>>#29,r6
}
{	st_s	r3,rc0
	mul	r13,r9,>>#28,r9
	add	r12,r15,r3
}
{	ld_s	_MPT_TransformMatrix+4,r12
	mul	r6,r4,>>r5,r4
}
{	mul	r10,r14,>>#28,r14
	add	r9,r3
}
	sub	r4,#$40000000,r4
{	ld_s	_MPT_ScaleX,r10
	mul	r6,r4,>>#29,r4
	add	r14,r3
}
{	ld_s	_MPT_ScaleY,r7
	add	#13,r5
}
	mul	r4,r17,>>r5,r17
{	mul	r10,r4,>>r5,r4
	copy	r4,r6
}
{	ld_s	_MPT_OffY,r23
	mul	r7,r6,>>r5,r6
	sub	r20,r20
}
{	mul	r4,r2,>>#32,r2
	ld_s	_MPT_OffX,r22
	copy	r13,r5
}
{	ld_s	_MPT_FarZ,r9
	sub	r12,#0,r7
	mul	r6,r3,>>#32,r3
}
{	ld_s	_MPT_NearZ,r10
	mul	#1,r22,>>#-1,r22
	add	r22,r2
}
{	mul	#1,r23,>>#-1,r23
	add	r23,r3
}
{	mul	r6,r7,>>#32,r7
	sub	r8,r9
}
{	mul	r4,r5,>>#32,r5
	abs	r9
}
{	addwc	r20,r20,r20
	mul	r17,r16,>>#32,r16
	mv_s	#4,r9
}
{	mul	r12,r4,>>#32,r4
	sub	r10,r8,r14
}
{	mv_s	#15,r10
	sat	#9,r16,r16
}
{	bra	ne,`L1_2460
	ld_s	(r0),r12
	abs	r14
}
{	addwc	r20,r20,r20
	addm	r9,r0,r0
}
{	mul	r13,r6,>>#32,r6
	ld_s	(r0),r13
}
	or	#1,<>#-6,r20
`L1_2460:
{	mul	r5,r12,>>#28,r12
	copy	r12,r14
}
{	ld_s	(r18),r19
	mul	r4,r13,>>#28,r13
	copy	r13,r15
}
{	mul	r7,r14,>>#28,r14
	add	r2,r12
}
{	mul	r6,r15,>>#28,r15
	add	r12,r13
}
	and	#-256,r19,r19
{	mv_s	r13,r12
	addm	r16,r19,r19
	add	r3,r14
}
{	st_s	r13,(r1)
	subm	r13,r22,r13
	abs	r12
}
{	addm	r9,r1,r1
	addwc	r12,r12,r12
}
{	st_s	r19,(r18)
	addm	r9,r0,r0
	abs	r13
}
{	addwc	r12,r12,r12
	addm	r14,r15,r15
}
{	st_s	r15,(r1)
	subm	r15,r23,r14
	abs	r15
}
{	addwc	r12,r12,r15
	addm	r9,r1,r1
}
{	st_s	r8,(r1)
	addm	r9,r1,r1
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_2460
	ld_s	(r0),r12
	addm	r9,r0,r0
	abs	r14
}
{	ld_s	(r0),r13
	addwc	r15,r15,r15
	addm	r9,r18,r18
}
	and	r15,r10
	st_s	r11,rc0
{	pop	v5
	copy	r20,r0
}
{	rts
	pop	v4
}
	pop	v3
	or	r10,>>#-2,r0
`L1_24ee:
{	rts
	pop	v4
	sub	r0,r0
}
	pop	v3
	sub	#1,r0
_mdSetMatrixStack:
{	rts
	mv_s	#_MPT_MatrixStack,r1
	add	#15,r0
}
	and	#-16,r0,r0
	st_s	r0,(r1)
_mdPushMatrix:
{	ld_v	_MPT_TransformMatrix,v1
	sub	r2,r2
}
{	ld_v	_MPT_TransformMatrix+$10,v2
	add	#_MPT_MatrixStack,r2,r2
}
	ld_s	(r2),r0
	nop
{	st_v	v1,(r0)
	add	#16,r0
}
{	st_v	v2,(r0)
	add	#16,r0
}
{	rts
	ld_v	_MPT_TransformMatrix+$20,v1
	add	#16,r0,r1
}
	st_s	r1,(r2)
{	st_v	v1,(r0)
	sub	r0,r0
}
_mdPopMatrix:
	mv_s	#_MPT_MatrixStack,r3
	ld_s	(r3),r1
	sub	r0,r0
	sub	#48,r1
{	ld_v	(r1),v1
	add	#16,r1,r2
}
	ld_v	(r2),v2
	add	#16,r2
	st_v	v1,_MPT_TransformMatrix
	st_v	v2,_MPT_TransformMatrix+$10
	ld_v	(r2),v1
	rts
	st_s	r1,(r3)
	st_v	v1,_MPT_TransformMatrix+$20
_mdDotProduct:
{	mv_s	#16,r2
	copy	r2,r3
}
_mdDotProductSFT:
{	ld_s	(r0),r4
	add	#4,r0
}
	ld_s	(r0),r5
	add	#4,r0
{	ld_s	(r1),r8
	add	#4,r1
}
{	ld_s	(r1),r9
	add	#4,r1
}
{	ld_s	(r1),r10
	mul	r8,r4,>>r2,r4
}
	nop
{	rts	mvs,nop
	mul	r9,r5,>>r2,r5
	ld_s	(r0),r6
}
	nop
{	rts	mvs
	mul	r10,r6,>>r2,r6
	mv_s	#1,r0
	add	r5,r4
}
	rts	vs
{	rts	mvs
	add	r6,r4
}
	rts	vc
	rts
{	st_s	r4,(r3)
	sub	r0,r0
}
	mv_s	#1,r0
_mdCrossProduct:
{	mv_s	#16,r2
	copy	r2,r3
}
_mdCrossProductSFT:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
	ld_s	(r0),r6
	copy	r4,r7
{	ld_s	(r1),r8
	add	#4,r1
}
{	ld_s	(r1),r9
	add	#4,r1
}
{	ld_s	(r1),r10
	mul	r6,r8,>>r2,r8
	copy	r8,r11
}
	nop
{	rts	mvs,nop
	mul	r9,r6,>>r2,r6
}
	mv_s	#1,r0
{	rts	mvs,nop
	mul	r10,r7,>>r2,r7
}
	nop
{	rts	mvs,nop
	mul	r5,r10,>>r2,r10
	sub	r7,r8
}
	rts	vs
{	rts	mvs,nop
	mul	r9,r4,>>r2,r4
	sub	r6,r10
}
	rts	vs
{	rts	mvs
	mul	r11,r5,>>r2,r5
}
{	st_s	r10,(r3)
	add	#4,r3
}
{	rts	mvs
	sub	r5,r4
}
{	rts	vc
	st_s	r8,(r3)
	add	#4,r3
}
	rts
{	st_s	r4,(r3)
	sub	r0,r0
}
	mv_s	#1,r0
_mdVectorNormal:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	abs	r4
}
	abs	r5
	cmp	r4,r5
{	bra	le,`L1_2644
	sub	#8,r0
}
	abs	r6
{	mv_s	r4,r2
	cmp	r4,r6
}
{	mv_s	r5,r2
	cmp	r5,r6
}
`L1_2644:
	bra	le,`L1_2656
	msb	r2,r3
	addm	r3,r3,r3
	msb	r6,r3
	addm	r3,r3,r3
`L1_2656:
	sub	#29,r3
	bra	ge,`L1_2660,nop
	sub	r3,r3
`L1_2660:
	mul	r4,r4,>>r3,r4
	mul	r5,r5,>>r3,r5
{	mul	r6,r6,>>r3,r6
	sub	r3,#32,r3
}
	add	r5,r4
	add	r6,r4
{	bra	eq,`L1_26e4,nop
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
	ld_s	(r0),r7
	mul	r4,r5,>>r2,r5
	mul	r4,r6,>>r2,r6
`L1_26e4:
{	rts
	mul	r4,r7,>>r2,r7
	st_s	r5,(r1)
	add	#4,r1
}
{	st_s	r6,(r1)
	add	#4,r1
}
	st_s	r7,(r1)
_mdVectorNormalSFT:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	abs	r4
}
{	addm	r2,r2,r7
	abs	r5
}
	cmp	r4,r5
{	bra	le,`L1_2716
	sub	#8,r0
}
	abs	r6
{	mv_s	r4,r2
	cmp	r4,r6
}
{	mv_s	r5,r2
	cmp	r5,r6
}
`L1_2716:
	bra	le,`L1_2728
	msb	r2,r3
	addm	r3,r3,r3
	msb	r6,r3
	addm	r3,r3,r3
`L1_2728:
	sub	#29,r3
	bra	ge,`L1_2730,nop
	sub	r3,r3
`L1_2730:
	mul	r4,r4,>>r3,r4
	mul	r5,r5,>>r3,r5
{	mul	r6,r6,>>r3,r6
	sub	r3,r7,r3
}
	add	r5,r4
	add	r6,r4
{	bra	eq,`L1_27b6,nop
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
	ld_s	(r0),r7
	mul	r4,r5,>>r2,r5
	mul	r4,r6,>>r2,r6
`L1_27b6:
{	rts
	mul	r4,r7,>>r2,r7
	st_s	r5,(r1)
	add	#4,r1
}
{	st_s	r6,(r1)
	add	#4,r1
}
	st_s	r7,(r1)
_mdVectorMagnitude:
{	ld_s	(r0),r4
	add	#4,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	abs	r4
}
	abs	r5
	cmp	r4,r5
	bra	le,`L1_27e4
	abs	r6
{	mv_s	r4,r2
	cmp	r4,r6
}
{	mv_s	r5,r2
	cmp	r5,r6
}
`L1_27e4:
	bra	le,`L1_27f6
	msb	r2,r3
	addm	r3,r3,r3
	msb	r6,r3
	addm	r3,r3,r3
`L1_27f6:
	sub	#29,r3
	bra	ge,`L1_2800,nop
	sub	r3,r3
`L1_2800:
	mul	r4,r4,>>r3,r4
	mul	r5,r5,>>r3,r5
{	mul	r6,r6,>>r3,r6
	sub	r3,#32,r3
}
	add	r5,r4
	add	r6,r4
{	rts	eq
	msb	r4,r7
}
	sub	r3,r7
{	mv_s	#0,r0
	add	#1,r7
}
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
	copy	r4,r0
	mul	r9,r11,>>#30,r11
	mv_s	#$30000000,r10
	sub	r11,r10,r11
	mul	r11,r9,>>#29,r9
	add	r3,r2
	mul	r9,r4,>>r8,r4
	sub	#16,r2
	mul	r9,r4,>>#30,r4
	nop
	sub	r4,r10,r4
	mul	r9,r4,>>#29,r4
	rts
	mul	r4,r0,>>r2,r0
	nop
_mdApplyMatrix:
{	ld_s	acshift,r7
	and	#-16,r31,r3
}
{	st_s	#28,acshift
	sub	#16,r3
}
{	ld_s	(r1),r4
	add	#4,r1
}
{	ld_s	(r1),r5
	add	#4,r1
}
	ld_s	(r1),r6
	nop
	st_v	v3,(r3)
{	ld_s	(r0),r8
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#4,r0
}
{	ld_s	(r0),r10
	mul	r8,r4,>>acshift,r12
	add	#8,r0
}
{	ld_s	(r0),r8
	mul	r9,r5,>>acshift,r13
	sub	#4,r0
}
{	ld_s	(r0),r15
	mul	r10,r6,>>acshift,r14
	add	#8,r0
}
{	ld_s	(r0),r9
	mul	r8,r4,>>acshift,r12
	add	r12,r13
}
	add	r13,r14
{	addm	r14,r15,r15
	add	#4,r0
}
{	st_s	r15,(r2)
	mul	r9,r5,>>acshift,r13
	add	#4,r2
}
{	ld_s	(r0),r10
	add	#4,r0
}
{	addm	r12,r13,r13
	ld_s	(r0),r15
	add	#4,r0
}
{	ld_s	(r0),r8
	mul	r10,r6,>>acshift,r14
	add	#4,r0
}
{	ld_s	(r0),r9
	add	r13,r15
}
{	addm	r14,r15,r15
	add	#4,r0
}
{	st_s	r15,(r2)
	mul	r8,r4,>>acshift,r12
	add	#4,r2
}
{	ld_s	(r0),r10
	mul	r9,r5,>>acshift,r13
	add	#4,r0
}
	ld_s	(r0),r15
{	mul	r10,r6,>>acshift,r14
	add	r12,r13
}
	add	r13,r15
{	st_s	r7,acshift
	add	r14,r15
}
{	st_s	r15,(r2)
	rts
}
	ld_v	(r3),v3
	sub	r0,r0
_mdGetTransformMatrixTrans:
{	mv_s	#_MPT_TransformMatrix,r0
	copy	r0,r1
}
_mdGetMatrixTrans:
	add	#12,r0
{	ld_s	(r0),r2
	add	#16,r0
}
{	ld_s	(r0),r3
	add	#16,r0
}
	ld_s	(r0),r4
	sub	r0,r0
{	rts
	st_s	r2,(r1)
	add	#4,r1
}
{	st_s	r3,(r1)
	add	#4,r1
}
	st_s	r4,(r1)
_mdBreak:
	breakpoint
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
_Recip:
recip:
{	mv_s	#_RecipLUTData-$100,r4
	msb	r0,r2
}
{	sub	#9,r2,r3
	subm	r1,r2,r1
}
	as	>>r3,r0,r3
	add	r3,r4
	ld_w	(r4),r3
	add	#29,r1
	mul	r3,r0,>>r2,r0
	rts
	sub	r0,#$40000000,r0
	mul	r3,r0,>>#29,r0
_reciplo_end:

	.segment	data

RSqrtLUT:
	.dc.s	$3fc00000,$3f400000,$3ec00000,$3e600000,$3de00000,$3d600000,$3d000000,$3c800000
	.dc.s	$3c200000,$3bc00000,$3b600000,$3ae00000,$3a800000,$3a200000,$39c00000,$39600000
	.dc.s	$39200000,$38c00000,$38600000,$38000000,$37c00000,$37600000,$37000000,$36c00000
	.dc.s	$36600000,$36200000,$35e00000,$35800000,$35400000,$35000000,$34a00000,$34600000
	.dc.s	$34200000,$33e00000,$33a00000,$33600000,$33200000,$32e00000,$32a00000,$32600000
	.dc.s	$32200000,$31e00000,$31a00000,$31600000,$31200000,$30e00000,$30c00000,$30800000
	.dc.s	$30400000,$30000000,$2fe00000,$2fa00000,$2f600000,$2f400000,$2f000000,$2ee00000
	.dc.s	$2ea00000,$2e800000,$2e400000,$2e200000,$2de00000,$2dc00000,$2d800000,$2d600000
	.dc.s	$2d200000,$2d000000,$2ce00000,$2ca00000,$2c800000,$2c600000,$2c200000,$2c000000
	.dc.s	$2be00000,$2ba00000,$2b800000,$2b600000,$2b400000,$2b000000,$2ae00000,$2ac00000
	.dc.s	$2aa00000,$2a800000,$2a400000,$2a200000,$2a000000,$29e00000,$29c00000,$29a00000
	.dc.s	$29800000,$29600000,$29400000,$29000000,$28e00000,$28c00000,$28a00000,$28800000
	.dc.s	$28600000,$28400000,$28200000,$28000000,$27e00000,$27c00000,$27a00000,$27800000
	.dc.s	$27800000,$27600000,$27400000,$27200000,$27000000,$26e00000,$26c00000,$26a00000
	.dc.s	$26800000,$26600000,$26600000,$26400000,$26200000,$26000000,$25e00000,$25c00000
	.dc.s	$25c00000,$25a00000,$25800000,$25600000,$25400000,$25400000,$25200000,$25000000
	.dc.s	$24e00000,$24c00000,$24c00000,$24a00000,$24800000,$24600000,$24600000,$24400000
	.dc.s	$24200000,$24200000,$24000000,$23e00000,$23c00000,$23c00000,$23a00000,$23800000
	.dc.s	$23800000,$23600000,$23400000,$23400000,$23200000,$23000000,$23000000,$22e00000
	.dc.s	$22c00000,$22c00000,$22a00000,$22800000,$22800000,$22600000,$22600000,$22400000
	.dc.s	$22200000,$22200000,$22000000,$22000000,$21e00000,$21c00000,$21c00000,$21a00000
	.dc.s	$21a00000,$21800000,$21600000,$21600000,$21400000,$21400000,$21200000,$21200000
	.dc.s	$21000000,$21000000,$20e00000,$20c00000,$20c00000,$20a00000,$20a00000,$20800000
	.dc.s	$20800000,$20600000,$20600000,$20400000,$20400000,$20200000,$20200000,$20000000
