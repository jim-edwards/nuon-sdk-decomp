; mprdata.s: libm3dl's mprdata, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_mprbrkdr_size
	.import	_mprbrkdr_start
	.import	_mprimg_size
	.import	_mprimg_start
	.import	_mprscrbf_size
	.import	_mprscrbf_start
	.import	_mprscrcv_size
	.import	_mprscrcv_start
	.import	_mprsncdr_size
	.import	_mprsncdr_start
	.import	_mprsprc_size
	.import	_mprsprc_start
	.import	_mprtile_size
	.import	_mprtile_start
	.import	_mprtmode_size
	.import	_mprtmode_start
	.import	_mprtri_size
	.import	_mprtri_start
	.import	_mprxcol_size
	.import	_mprxcol_start
	.export	_MPRDataSize
	.export	_MPRData
	.export	_RecipLUTData

_MPRDataSize = $168

	.segment	text
	.align.v

_MPRData:
_RecipLUTData:
	.dc.s	$3fc03f40,$3ec03e40,$3de03d60,$3ce03c80,$3c003ba0,$3b203ac0,$3a4039e0,$39803920
	.dc.s	$38c03840,$37e03780,$372036c0,$36603620,$35c03560,$350034a0,$34603400,$33a03360
	.dc.s	$330032c0,$32603220,$31c03180,$314030e0,$30a03060,$30002fc0,$2f802f40,$2f002ea0
	.dc.s	$2e602e20,$2de02da0,$2d602d20,$2ce02ca0,$2c602c20,$2be02bc0,$2b802b40,$2b002ac0
	.dc.s	$2a802a60,$2a2029e0,$29c02980,$29402920,$28e028a0,$28802840,$280027e0,$27a02780
	.dc.s	$27402720,$26e026c0,$26802660,$26402600,$25e025a0,$25802560,$25202500,$24e024a0
	.dc.s	$24802460,$24202400,$23e023c0,$23802360,$23402320,$22e022c0,$22a02280,$22602240
	.dc.s	$220021e0,$21c021a0,$21802160,$21402120,$210020e0,$20c020a0,$20802060,$20402020
_MPR_StartTab:
	.dc.s	_mprbrkdr_start,_mprbrkdr_size,_mprscrbf_start,_mprscrbf_size,_mprsncdr_start,_mprsncdr_size,_mprscrcv_start,_mprscrcv_size
	.dc.s	_mprxcol_start,_mprxcol_size,_mprtile_start,_mprtile_size,_mprsprc_start,_mprsprc_size,_mprtri_start,_mprtri_size
	.dc.s	_mprtmode_start,_mprtmode_size,_mprimg_start,_mprimg_size
_GRB32Ycc:
	.dc.s	$2043106f,$6440420,$e8721c1c,$fb730020,$ed65f680,$1c1c0020
_MPRDataEnd:
