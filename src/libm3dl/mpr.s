; mpr.s: libm3dl's mpr, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.export	_MPR_CodeBase
	.export	MPR_WaitMDMAThenNextCommand
	.export	MPR_NextCommand
	.export	MPR_Waitallbuses
	.export	MPR_FetchTexInfo
	.export	MPR_FetchBmInfo
	.export	MPR_FetchMainCode
	.export	MPR_FetchInnerCode
	.export	MPR_DoDMA
	.export	MPR_DoDMAScramblev1
	.export	MPR_FetchBitmapandClut
	.export	MPR_Recip
	.export	_MPR_Start
	.export	MPR_Start
	.export	MPR_PixBufeor
	.export	MPR_MDMAeor
	.export	MPR_BmCeor
	.export	MPR_ClutC
	.export	MPR_PixBuf1
	.export	MPR_PixBuf2
	.export	MPR_BitmapC
	.export	MPR_BmC1
	.export	MPR_BmC2
	.export	MPR_TexInfoC
	.export	MPR_BmInfoC
	.export	MPR_CTags
	.export	MPR_BitmapCTag
	.export	MPR_ClutCTag
	.export	MPR_BmInfoCTag
	.export	MPR_InnerT
	.export	MPR_MDMA1
	.export	DMAFL1
	.export	SDRAM1
	.export	XPLEN1
	.export	YPLEN1
	.export	MPEAD1
	.export	MPR_CHNORM16b
	.export	MPR_PIXtemp
	.export	MPR_MDMA2
	.export	DMAFL2
	.export	SDRAM2
	.export	XPLEN2
	.export	YPLEN2
	.export	MPEAD2
	.export	MPR_TransPix
	.export	MPR_AlphaBackup
	.export	MPR_ExtraColor
	.export	MPR_ODMA
	.export	MPR_sbSDRAM
	.export	MPR_sbDMAF
	.export	MPR_sbWINxw
	.export	MPR_sbWINyh
	.export	MPR_PMXWXTPBF
	.export	MPR_WXCLXHYCTY
	.export	MPR_P0
	.export	MPR_U0
	.export	MPR_V0
	.export	MPR_iZ0
	.export	MPR_Z0
	.export	MPR_G0
	.export	MPR_R0
	.export	MPR_B0
	.export	MPR_A0
	.export	MPR_X0
	.export	MPR_Y0
	.export	MPR_P1
	.export	MPR_U1
	.export	MPR_V1
	.export	MPR_iZ1
	.export	MPR_Z1
	.export	MPR_G1
	.export	MPR_R1
	.export	MPR_B1
	.export	MPR_A1
	.export	MPR_X1
	.export	MPR_Y1
	.export	MPR_P2
	.export	MPR_U2
	.export	MPR_V2
	.export	MPR_iZ2
	.export	MPR_Z2
	.export	MPR_G2
	.export	MPR_R2
	.export	MPR_B2
	.export	MPR_A2
	.export	MPR_X2
	.export	MPR_Y2
	.export	MPR_P3
	.export	MPR_U3
	.export	MPR_V3
	.export	MPR_iZ3
	.export	MPR_Z3
	.export	MPR_G3
	.export	MPR_R3
	.export	MPR_B3
	.export	MPR_A3
	.export	MPR_X3
	.export	MPR_Y3
	.export	MPR_DX_P
	.export	MPR_DUVZ
	.export	MPR_DGRBA
	.export	MPR_Return
	.export	MPR_L1_P
	.export	MPR_LUVZ
	.export	MPR_LGRBA
	.export	MPR_L1_LX
	.export	MPR_L1_RX
	.export	MPR_L2_P
	.export	MPR_L2_LX
	.export	MPR_L2_RX
	.export	MPR_DL1_P
	.export	MPR_DLUVZ
	.export	MPR_DLGRBA
	.export	MPR_DL1_LX
	.export	MPR_DL1_RX
	.export	MPR_DL2_P
	.export	MPR_DL2_LX
	.export	MPR_DL2_RX
	.export	MPR_sbFlags
	.export	MPR_HGH1
	.export	MPR_HGH2
	.export	MPR_PolyType
	.export	MPR_LongSide
	.export	MPR_QuadFlag
	.export	MPR_YStart
	.export	_MPR_Data
	.export	MPR_Data
	.export	MPR_RecipLUT
	.export	MPR_StartTab
	.export	MPR_GRB32Ycc
	.export	MPR_BackGroundAlpha
	.export	MPR_Dump

internal_memory_base = $20000000
internal_memory_size = $800000
local_rom_base = $20000000
local_ram_base = $20100000
instruction_rom_base = $20200000
instruction_ram_base = $20300000
local_reg_base = $20500000
rpu_reg_base = $31000000
external_ram_base = $40000000
system_bus_ram_base = $80000000
_MPR_CodeBase = $20300000
MPR_WaitMDMAThenNextCommand = $20300000
MPR_NextCommand = $2030000e
MPR_Waitallbuses = $2030008a
MPR_FetchTexInfo = $203000a2
MPR_FetchBmInfo = $203000be
MPR_FetchMainCode = $203000da
MPR_FetchInnerCode = $203000fa
MPR_DoDMA = $2030013c
MPR_DoDMAScramblev1 = $20300140
MPR_FetchBitmapandClut = $203001d2
MPR_Recip = $20300370
_MPR_Start = $203003c0
MPR_Start = $203003c0
MPR_PixBufeor = $80
MPR_MDMAeor = $60
MPR_BmCeor = $c00
MPR_ClutC = $20100000
MPR_PixBuf1 = $20100300
MPR_PixBuf2 = $20100380
MPR_BitmapC = $20100400
MPR_BmC1 = $20100400
MPR_BmC2 = $20100800
MPR_TexInfoC = $20100c00
MPR_BmInfoC = $20100c08
MPR_CTags = $20100c10
MPR_BitmapCTag = $20100c10
MPR_ClutCTag = $20100c14
MPR_BmInfoCTag = $20100c1c
MPR_InnerT = $20100c28
MPR_MDMA1 = $20100c30
DMAFL1 = $20100c30
SDRAM1 = $20100c34
XPLEN1 = $20100c38
YPLEN1 = $20100c3c
MPEAD1 = $20100c40
MPR_CHNORM16b = $20100c44
MPR_PIXtemp = $20100c48
MPR_MDMA2 = $20100c50
DMAFL2 = $20100c50
SDRAM2 = $20100c54
XPLEN2 = $20100c58
YPLEN2 = $20100c5c
MPEAD2 = $20100c60
MPR_TransPix = $20100c64
MPR_AlphaBackup = $20100c68
MPR_ExtraColor = $20100c6c
MPR_ODMA = $20100c70
MPR_sbSDRAM = $20100c80
MPR_sbDMAF = $20100c84
MPR_sbWINxw = $20100c88
MPR_sbWINyh = $20100c8c
MPR_PMXWXTPBF = $20100ca0
MPR_WXCLXHYCTY = $20100cb0
MPR_P0 = $20100cc0
MPR_U0 = $20100cc0
MPR_V0 = $20100cc4
MPR_iZ0 = $20100cc8
MPR_Z0 = $20100ccc
MPR_G0 = $20100cd0
MPR_R0 = $20100cd2
MPR_B0 = $20100cd4
MPR_A0 = $20100cd6
MPR_X0 = $20100cd8
MPR_Y0 = $20100cdc
MPR_P1 = $20100ce0
MPR_U1 = $20100ce0
MPR_V1 = $20100ce4
MPR_iZ1 = $20100ce8
MPR_Z1 = $20100cec
MPR_G1 = $20100cf0
MPR_R1 = $20100cf2
MPR_B1 = $20100cf4
MPR_A1 = $20100cf6
MPR_X1 = $20100cf8
MPR_Y1 = $20100cfc
MPR_P2 = $20100d00
MPR_U2 = $20100d00
MPR_V2 = $20100d04
MPR_iZ2 = $20100d08
MPR_Z2 = $20100d0c
MPR_G2 = $20100d10
MPR_R2 = $20100d12
MPR_B2 = $20100d14
MPR_A2 = $20100d16
MPR_X2 = $20100d18
MPR_Y2 = $20100d1c
MPR_P3 = $20100d20
MPR_U3 = $20100d20
MPR_V3 = $20100d24
MPR_iZ3 = $20100d28
MPR_Z3 = $20100d2c
MPR_G3 = $20100d30
MPR_R3 = $20100d32
MPR_B3 = $20100d34
MPR_A3 = $20100d36
MPR_X3 = $20100d38
MPR_Y3 = $20100d3c
MPR_DX_P = $20100d40
MPR_DUVZ = $20100d40
MPR_DGRBA = $20100d50
MPR_Return = $20100d5c
MPR_L1_P = $20100d60
MPR_LUVZ = $20100d60
MPR_LGRBA = $20100d70
MPR_L1_LX = $20100d78
MPR_L1_RX = $20100d7c
MPR_L2_P = $20100d80
MPR_L2_LX = $20100d98
MPR_L2_RX = $20100d9c
MPR_DL1_P = $20100da0
MPR_DLUVZ = $20100da0
MPR_DLGRBA = $20100db0
MPR_DL1_LX = $20100db8
MPR_DL1_RX = $20100dbc
MPR_DL2_P = $20100dc0
MPR_DL2_LX = $20100dd8
MPR_DL2_RX = $20100ddc
MPR_sbFlags = $20100de4
MPR_HGH1 = $20100de8
MPR_HGH2 = $20100dec
MPR_PolyType = $20100df0
MPR_LongSide = $20100df4
MPR_QuadFlag = $20100df8
MPR_YStart = $20100dfc
_MPR_Data = $20100e00
MPR_Data = $20100e00
MPR_RecipLUT = $20100e00
MPR_StartTab = $20100f00
MPR_GRB32Ycc = $20100f50
MPR_BackGroundAlpha = $20100f68
MPR_Dump = $20100f70

	.module	mpr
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
mdmaprior = 1
odmaprior = 1
MPR_UpdateCmdPtr = $2030000e
MPR_AwaitCommand = $20300036
MPR_FetchOuterCode = $203000fa
MPR_DMAmbus = $20300184
FBCclutcached = $2030022e
FBCnoclut = $2030022e
FBCclutdone = $2030022e
FBClinearbm = $203002d6
FBCxsizeok = $203002e6
FBCbmcached = $203002f4
FBCbmdone = $203002f4
MPR_CommReceive = $2030031a
MPR_CRbufok = $2030033a
MPR_CRnotlastpacket = $20300352
MPR_CRcmdnotdone = $20300366
iPrec = $1d
indexBits = 7
sizeOfScalar = 2
_recip = $20300370
_reciphi_end = $203003b2
MPR_CmdBuffer = $20100200
MPR_TexInfoCTag = $20100c18
MPR_CTags2 = $20100c20
MPR_MainT = $20100c20
MPR_OuterT = $20100c24
DMAFL3 = $20100c70
SDRAM3 = $20100c74
MPEAD3 = $20100c78
MPR_CmdInfo = $20100c90
MPR_PacketReadPtr = $20100c90
MPR_PacketWritePtr = $20100c94
MPR_PacketsPending = $20100c98
MPR_CmdWritten = $20100c9c
MPR_DX_U = $20100d40
MPR_DX_V = $20100d44
MPR_DX_iZ = $20100d48
MPR_DX_Z = $20100d4c
MPR_DX_G = $20100d50
MPR_DX_R = $20100d52
MPR_DX_B = $20100d54
MPR_DX_A = $20100d56
MPR_DX_X = $20100d58
MPR_L1_U = $20100d60
MPR_L1_V = $20100d64
MPR_L1_iZ = $20100d68
MPR_L1_Z = $20100d6c
MPR_L1_G = $20100d70
MPR_L1_R = $20100d72
MPR_L1_B = $20100d74
MPR_L1_A = $20100d76
MPR_L2_U = $20100d80
MPR_L2_V = $20100d84
MPR_L2_iZ = $20100d88
MPR_L2_Z = $20100d8c
MPR_L2_G = $20100d90
MPR_L2_R = $20100d92
MPR_L2_B = $20100d94
MPR_L2_A = $20100d96
MPR_DL1_U = $20100da0
MPR_DL1_V = $20100da4
MPR_DL1_iZ = $20100da8
MPR_DL1_Z = $20100dac
MPR_DL1_G = $20100db0
MPR_DL1_R = $20100db2
MPR_DL1_B = $20100db4
MPR_DL1_A = $20100db6
MPR_DL2_U = $20100dc0
MPR_DL2_V = $20100dc4
MPR_DL2_iZ = $20100dc8
MPR_DL2_Z = $20100dcc
MPR_DL2_G = $20100dd0
MPR_DL2_R = $20100dd2
MPR_DL2_B = $20100dd4
MPR_DL2_A = $20100dd6
MPR_CmdRead = $20100de0
MPR_DMAwaitflag = $20100f6c
MPR_Stack = $20100fb0
MPR_Stacktop = $20101000
	.module

	.segment	mprc
	.origin	$20300000
	.align.v

`L1_0:
	ld_s	mdmactl,r0
	nop
	bits	#4,>>#0,r0
	bra	ne,`L1_0,nop
	st_s	#128,intctl
	ld_s	$20100c90,r1
	nop
	ld_v	(r1),v1
	nop
	bits	#2,>>#16,r4
	add	r4,>>#-4,r1
	and	#$201002ff,r1,r1
	st_s	r1,$20100c90
	st_s	#64,intctl
`L1_36:
	ld_s	$20100de0,r4
	ld_s	$20100c9c,r5
	ld_s	$20100c90,r6
	cmp	r4,r5
{	bra	eq,`L1_36,nop
	ld_v	(r6),v0
	add	#1,r4
}
{	st_s	r4,$20100de0
	add	#16,r6,r29
}
{	mv_s	r6,r28
	add	#16,r29,r30
}
{	mv_s	#$201002ff,r5
	add	#16,r30,r31
}
{	mv_s	#$20100f00,r7
	bits	#3,>>#19,r0
}
	add	r0,>>#-3,r7
{	ld_s	(r7),r1
	add	#4,r7
}
{	bra	`L1_da
	ld_s	(r7),r0
	and	r5,r29
}
	and	r5,r30
{	st_s	#$20300400,rz
	and	r5,r31
}
`L1_8a:
	ld_s	mdmactl,r0
	ld_s	odmactl,r1
	bits	#4,>>#0,r0
{	bra	ne,`L1_8a
	bits	#4,>>#0,r1
}
	bra	ne,`L1_8a,nop
	rts	nop
{	ld_s	$20100c18,r3
	copy	r0,r1
}
	st_s	r1,$20100c18
	cmp	r1,r3
	rts	eq
{	bra	`L1_13c
	mv_s	#31,r3
}
	mv_s	#$20100c00,r2
	mv_s	#8,r0
{	ld_s	$20100c1c,r3
	copy	r0,r1
}
	st_s	r1,$20100c1c
	cmp	r1,r3
	rts	eq
{	bra	`L1_13c
	mv_s	#31,r3
}
	mv_s	#$20100c08,r2
	mv_s	#8,r0
`L1_da:
{	ld_s	$20100c20,r3
	add	#7,r0
}
{	st_s	r1,$20100c20
	and	#-8,r0,r0
}
	cmp	r3,r1
{	rts	eq,nop
	mv_s	#$20300400,r2
}
{	mv_s	#31,r3
	bra	`L1_13c,nop
}
{	ld_s	$20100c28,r3
	copy	r0,r1
}
	st_s	r1,$20100c28
{	ld_s	rz,r4
	cmp	r3,r1
}
	rts	eq,nop
{	mv_s	#$20100c48,r2
	jsr	`L1_13c
}
	mv_s	#8,r0
	mv_s	#31,r3
{	ld_s	$20100c4c,r0
	subm	r3,r3,r3
}
{	ld_s	$20100c48,r1
	jsr	`L1_13c
	add	#16,r3
}
	add	#7,r0
{	mv_s	#$20300da8,r2
	and	#-8,r0,r0
}
	st_s	r4,rz
	rts	nop
`L1_13c:
	st_v	v1,$20100f70
`L1_140:
{	st_s	r3,$20100f6c
	asr	#2,r1,r4
}
{	bra	pl,`L1_184
	mv_s	#$20500610,r7
	add	#3,r0
}
{	mv_s	#$20100c30,r3
	lsr	#2,r0,r5
}
{	mv_s	#64,r6
	and	#63,r4,r4
}
	mv_s	#$20100c70,r3
	mv_s	#$20500510,r7
{	mv_s	#32,r6
	and	#31,r4,r4
}
`L1_184:
	sub	r4,r6,r4
`L1_188:
	cmp	r4,r5
{	bra	gt,`L1_192,nop
	sub	#16,r7
}
	mv_s	r5,r4
`L1_192:
	ld_s	(r7),r0
	nop
{	mv_s	#$2000,r0
	btst	#4,r0
}
{	bra	ne,`L1_192,nop
	or	r4,>>#-16,r0
}
	sub	r4,r5
{	bra	gt,`L1_188
	st_v	v0,(r3)
	add	#16,r7
}
{	st_s	r3,(r7)
	add	r4,>>#-2,r1
}
{	add	r4,>>#-2,r2
	mv_s	r6,r4
}
{	ld_s	$20100f6c,r3
	sub	#16,r7,r1
}
`L1_1c4:
{	bra	ne,`L1_1c4
	ld_s	(r1),r0
}
{	rts
	ld_v	$20100f70,v1
}
	and	r3,r0
	nop
	ld_s	$20100c00,r2
	st_v	v1,$20100f70
{	ld_s	rz,r3
	bits	#3,>>#24,r2
}
	ld_s	$20100c0c,r4
	ld_s	$20100c14,r7
{	st_v	v0,$20100f80
	and	#$c1fffff8,r4,r1
}
{	bra	eq,`L1_22e,nop
	mv_s	r4,r5
	cmp	r4,r7
}
{	bra	eq,`L1_22e
	st_s	r4,$20100c14
	and	#7,r4,r0
}
{	mv_s	#$20100000,r2
	bits	#3,>>#25,r5
}
{	jsr	`L1_140
	mv_s	#16,r3
}
{	or	r5,>>#-3,r0
	st_s	#$40200000,clutbase
}
{	st_s	#$200000,linpixctl
	asl	#3,r0
}
`L1_22e:
{	ld_v	$20100f80,v0
	sub	r6,r6
}
{	ld_s	$20100c08,r5
	add	#17,r6
}
{	ld_s	$20100c10,r7
	msb	r0,r0
}
{	subm	r0,r6,r4
	msb	r1,r1
}
{	subm	r1,r6,r6
	bits	#2,>>#0,r2
	ld_s	$20100f80,r0
}
{	or	r2,>>#-4,r4
	ld_s	$20100f84,r1
}
{	st_s	r5,$20100c10
	cmp	r5,r7
}
{	bra	eq,`L1_2f4
	mv_s	r0,r4
	or	r4,>>#-4,r6
}
{	st_s	#$20100400,uvbase
	or	r6,>>#-12,r4
}
{	st_s	r4,uvctl
	ftst	#10,<>#4,r5
}
{	bra	ne,`L1_2d6
	and	#$dfffffff,r5,r5
}
{	asl	#16,r0,r6
	mul	r1,r0,>>#1,r0
}
{	mv_s	#$e000,r4
	cmp	#1,r2
}
`L1_29e:
{	ld_s	mdmactl,r3
	bits	#2,>>#0,r2
}
	or	r6,>>#3,r4
	btst	#4,r3
{	bra	ne,`L1_29e,nop
	mv_s	#$20100c50,r3
	or	r2,>>#-4,r4
}
{	st_s	#$20100400,$20100c60
	bra	`L1_2f4
	asl	#16,r1,r7
}
	st_v	v1,(r3)
	st_s	r3,mdmacptr
`L1_2d6:
{	bra	eq,`L1_2e6,nop
	mv_s	r5,r1
	cmp	#3,r2
}
{	bra	eq,`L1_2e6,nop
	add	r0,r0
}
	add	r0,r0
`L1_2e6:
	jsr	`L1_140
	mv_s	#$20100400,r2
	mv_s	#16,r3
`L1_2f4:
	ld_v	$20100f80,v0
	ld_s	uvctl,r4
{	st_s	r3,rz
	btst	#3,r2
}
{	rts	eq
	copy	r4,r2
}
	ld_v	$20100f70,v1
{	rts
	or	#1,<>#4,r2
}
	st_s	#$10200000,linpixctl
	st_s	r2,uvctl
`L1_31a:
	push	v2
	ld_v	$20100c90,v2
	push	r0,cc,rzi2,rz
	add	#16,r9,r0
	and	#$201002ff,r0,r0
	cmp	r8,r0
	bra	ne,`L1_33a
	push	v1
	cmp	#0,r10
	st_s	#128,intctl
`L1_33a:
{	bra	ne,`L1_352
	st_s	#16,intclr
}
	ld_v	commrecv,v1
	sub	#1,r10
	mv_s	r4,r10
	bits	#2,>>#16,r10
	sub	#1,r10
`L1_34e:
	bra	mi,`L1_34e,nop
`L1_352:
{	bra	ne,`L1_366
	st_v	v1,(r9)
}
{	pop	v1
	add	#16,r9
}
	and	#$201002ff,r9,r9
	add	#1,r11
`L1_366:
	pop	r0,cc,rzi2,rz
	st_v	v2,$20100c90
	pop	v2
	rti	(rzi2),nop
	msb	r0,r2
{	mv_s	#$20100d00,r4
	sub	#9,r2,r3
}
{	mv_s	#$40000000,r5
	as	>>r3,r0,r3
}
{	rts	mi,nop
	add	r3,r4
}
	ld_w	(r4),r3
	copy	r0,r4
	mul	r3,r4,>>r2,r4
	sub	r1,r2,r1
	sub	r4,r5,r4
	mul	r4,r3,>>#29,r3
	add	#29,r1
	mul	r3,r0,>>r2,r0
	rts
	sub	r0,r5,r0
	mul	r3,r0,>>#29,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	st_s	#1,excepclr
	st_s	#-1,excephalten
	st_s	#170,intctl
	st_s	#32,mdmactl
	st_s	#32,odmactl
	st_s	#0,commctl
	ld_v	commrecv,v0
	st_s	#$20101000,sp
	st_s	#$2030031a,intvec2
	st_s	#4,inten2sel
	sub_sv	v0,v0
	st_v	v0,$20100c10
	st_v	v0,$20100c20
	mv_s	#$20100200,r0
{	st_s	r2,$20100de0
	copy	r0,r1
}
	st_v	v0,$20100c90
	mv_s	#$20000000,r1
{	st_s	#$10000005,linpixctl
	subm	r0,r0,r0
	copy	r1,r2
}
	st_p	v0,$20100c44
	bra	`L1_36
	st_s	#16,intclr
	st_s	#90,intctl

	.segment	mprd
	.origin	$20100000
	.align	32

	.ds.s	1024
