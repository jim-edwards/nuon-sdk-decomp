; crt0.s: the start-up code as the SDK release of May 2001 had it, the one
; Space Invaders XL links (crtcore.s 1.24, c_patches.c 1.12.2.5, patch.s
; 1.24.2.6). Written with tools/nuon-asmsrc.py from the object as the game
; has it, since no SDK of that release has turned up: its local labels are
; named after the game's addresses, and the equates and the profiling and
; no-patch variants of src/crt/crt0.s are unknown for this release.
;
;   crt0.o     llama -fcoff -nologo -c -g crt0.s

	.import	__BiosExit
	.import	__BiosGetInfo
	.import	__CommSend
	.import	__CommSendInfo
	.import	__ControllerInitialize
	.import	__ControllerPollRate
	.import	__MediaInitMPE
	.import	__MediaRead
	.import	__MediaShutdownMPE
	.import	__MediaWaiting
	.import	__PatchJumptable
	.import	__TimeElapsed
	.import	__VidSetOutputType
	.import	___argc
	.import	___argv
	.import	__flushcache
	.import	__spinwait
	.import	__stack_top
	.import	_bss_start
	.import	_main
	.import	_serial_delay
	.export	__start
	.export	___init_dvd_patch
	.export	__VidNotchFilter
	.export	___init_video_patch
	.export	__Controller
	.export	__patch_version
	.export	__crt_version
	.export	___ti16MSMemoryPoolBase
	.export	___CTOR_LIST__
	.export	___DTOR_LIST__

	.segment	text

__start:
	mv_s	#__stack_top,r31
	ld_s	(r31),r31
	nop
	mv_s	#0,r30
	st_s	#0,acshift
	mv_s	#new_mpe0i,r0
	mv_s	#new_mpe0i,r1
	mv_s	#$16b4,r2
`L80010026:
	ld_s	(r0),r4
	add	#4,r0
	sub	#4,r2
	cmp	#0,r2
	bra	ne,`L80010026
	st_s	r4,(r1)
	add	#4,r1
	jsr	__BiosGetInfo
	mv_s	#0,r0
	nop
{	ld_s	(r0),r1
	add	#4,r0
}
{	ld_s	(r0),r2
	add	#12,r0
}
	ld_s	(r0),r0
	nop
	mv_s	#patch,r3
	st_s	#136,intctl
`L80010056:
	ld_v	(r3),v1
	add	#16,r3
	or	r4,r5,r8
	bra	eq,`L800100f0,nop
	cmp	r1,r4
	bra	ne,`L80010056,nop
	cmp	#-1,r5
	bra	eq,`L8001007a,nop
	cmp	r2,r5
	bra	ne,`L80010056,nop
`L8001007a:
	mv_s	#0,r11
`L8001007c:
	cmp	#0,r11
	bra	ne,`L800100c8,nop
	ld_v	(r6),v2
	add	#16,r6
	cmp	#0,r8
	bra	eq,`L800100c8,nop
`L80010090:
	cmp	#0,r9
	bra	eq,`L8001007c,nop
{	ld_s	(r8),r12
	add	#4,r8
}
	ld_s	(r10),r13
	add	#4,r10
	cmp	r12,r13
	bra	eq,`L80010090
	sub	#1,r9
	nop
`L800100a6:
	cmp	#0,r11
	bra	ne,`L800100b6,nop
	ld_v	(r6),v2
	add	#16,r6
	bra	`L800100a6,nop
`L800100b6:
	ld_v	(r7),v2
	add	#16,r7
	cmp	#0,r11
	bra	eq,`L800100b6,nop
	bra	`L8001007a,nop
`L800100c8:
	mv_s	#0,r11
`L800100ca:
	cmp	#0,r11
	bra	ne,`L800100c8,nop
	ld_v	(r7),v2
	add	#16,r7
	cmp	#0,r8
	bra	eq,`L800100f0,nop
`L800100dc:
	cmp	#0,r9
	bra	eq,`L800100ca,nop
	ld_s	(r10),r12
	add	#4,r10
	st_s	r12,(r8)
	bra	`L800100dc
	add	#4,r8
	sub	#1,r9
`L800100f0:
	ld_s	icachectl,r1
	ld_s	dcachectl,r0
	jsr	$80000308
	and	#$fff,r1,r1
	and	#$fff,r0,r0
	st_s	#68,intctl
	mv_s	#_bss_start,r0
	mv_s	#$15e0,r1
	sub_sv	v1,v1
	cmp	#0,r1
loop:
`L80010124:
	bra	le,`L80010132,nop
	bra	loop
{	st_v	v1,(r0)
	add	#16,r0
}
	sub	#16,r1
`L80010132:
clear:
	mv_s	#__Controller,r0
	.dc.w	$8000,$8800,$0008,$dc30
	; {	pad
	; mv_s.x	#272,r1
{	mv_s	#0,r4
	sub	r5,r5
}
{	mv_s	#0,r6
	sub	r7,r7
}
	cmp	#0,r1
loop2:
`L8001014a:
	bra	le,`L80010158,nop
	bra	loop2
{	st_v	v1,(r0)
	add	#16,r0
}
	sub	#16,r1
`L80010158:
clear2:
	jsr	__ControllerInitialize,nop
	mv_s	#__Controller,r1
	st_s	r0,(r1)
main:
	mv_s	#_main,r2
	mv_s	#___argv,r1
	mv_s	#___argc,r0
	ld_s	(r0),r0
	jsr	(r2),nop
	mv_s	#__BiosExit,r2
	jsr	(r2)
	nop
	nop
fix_media_mpe:
	ld_s	rz,r29
	sub	#16,r31
	st_v	v7,(r31)
	jsr	__BiosGetInfo
	mv_s	#0,r0
	nop
{	ld_s	(r0),r1
	add	#4,r0
}
	ld_s	(r0),r2
	cmp	#$10002,r1
	bra	ne,`L800101d0,nop
	cmp	#$3b0000,r2
	bra	hi,`L800101d0,nop
	jsr	__MediaShutdownMPE,nop
	jsr	__MediaInitMPE,nop
`L800101d0:
	ld_v	(r31),v7
	nop
	add	#16,r31
	st_s	r29,rz
	nop
	rts
	nop
	nop
___init_dvd_patch:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	sub	#32,r31
{	st_v	v3,(r31)
	sub	#16,r31
}
{	st_v	v4,(r31)
	sub	#16,r31
}
{	st_v	v5,(r31)
	sub	#16,r31
}
	st_v	v6,(r31)
	jsr	__BiosGetInfo,nop
	ld_s	(r0),r11
	sub	#4,r30,r8
	lsr	#16,r11,r27
	cmp	#1,r27
	bra	ne,`L80010c60
	mv_s	r27,r10
	st_s	r10,(r8)
	mv_s	r11,r10
	bits	#15,>>#0,r10
	cmp	#0,r10
	bra	ne,`L8001072e
	mv_s	r11,r10
	bits	#15,>>#0,r10
	add	#4,r0,r10
	ld_s	(r10),r10
	nop
	lsr	#16,r10,r0
	cmp	#34,r0
	bra	eq,`L800103ac
	nop
	cmp	#34,r0
	bra	gt,`L80010270
	nop
	cmp	#37,r0
	cmp	#31,r0
	bra	eq,`L80010290
	mv_s	#$807625d0,r28
	mv_s	#_DVDcurrent_addr,r29
	bra	`L80010c60,nop
`L80010270:
	bra	eq,`L800104b6
	nop
	cmp	#41,r0
	bra	eq,`L800105fa
	mv_s	#$807625e0,r29
	mv_s	#_DVDcurrent_addr,r27
	bra	`L80010c60,nop
`L80010290:
	st_s	r28,(r29)
	mv_s	#$8078c310,r28
	mv_s	#_buf_addr,r29
	st_s	r28,(r29)
	mv_s	#$807924a4,r28
	mv_s	#_DvdQueue_addr,r29
	st_s	r28,(r29)
	mv_s	#$80792458,r28
	mv_s	#_Dvd_addr,r29
	st_s	r28,(r29)
	mv_s	#_DvdReadTimeout,r29
	mv_s	#$80775f44,r28
	st_s	r28,(r29)
	mv_s	#_DVDMedia_addr,r27
	mv_s	#$807625e4,r25
	st_s	r25,(r27)
	mv_s	#_dvdfh_addr,r26
	mv_s	#$8076240c,r23
	st_s	r23,(r26)
	mv_s	#_dvddev_addr,r24
	mv_s	#$8076245c,r21
	st_s	r21,(r24)
	mv_s	#__cdi_cb,r22
	mv_s	#$807769a0,r19
	st_s	r19,(r22)
	mv_s	#__AddTimeClient,r20
	mv_s	#$80770a60,r17
	st_s	r17,(r20)
	mv_s	#_Drive_readPSNs,r18
	mv_s	#$80776b4e,r15
	st_s	r15,(r18)
	mv_s	#___AddCommClient,r16
	mv_s	#$80770a00,r13
	st_s	r13,(r16)
	mv_s	#_init_dvd,r14
	mv_s	#$80777150,r29
	st_s	r29,(r14)
	mv_s	#_Drive_idDisk,r12
	mv_s	#$80776e58,r0
	st_s	r0,(r12)
	mv_s	#__MediaMPE_addr,r1
	mv_s	#$80790148,r2
	st_s	r2,(r1)
	mv_s	#_ResetDriveSeekOrStop,r3
	mv_s	#$8077664e,r4
	st_s	r4,(r3)
	mv_s	#__DRIVEFreezeCDI,r5
	mv_s	#$80777a92,r6
	st_s	r6,(r5)
	mv_s	#$8076e248,r8
	mv_s	#_req_cb_addr,r7
	st_s	r8,(r7)
	bra	`L800105e6
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076e414,r11
`L800103ac:
	mv_s	#$807625e0,r29
	mv_s	#_DVDcurrent_addr,r27
	st_s	r29,(r27)
	mv_s	#$8078c310,r29
	mv_s	#_buf_addr,r27
	st_s	r29,(r27)
	mv_s	#$807924a8,r29
	mv_s	#_DvdQueue_addr,r27
	st_s	r29,(r27)
	mv_s	#$8079245c,r29
	mv_s	#_Dvd_addr,r27
	st_s	r29,(r27)
	mv_s	#_DvdReadTimeout,r27
	mv_s	#$80776044,r29
	st_s	r29,(r27)
	mv_s	#$807625f4,r25
	mv_s	#_DVDMedia_addr,r27
	st_s	r25,(r27)
	mv_s	#_dvdfh_addr,r26
	mv_s	#$8076241c,r23
	st_s	r23,(r26)
	mv_s	#_dvddev_addr,r24
	mv_s	#$8076246c,r21
	st_s	r21,(r24)
	mv_s	#__cdi_cb,r22
	mv_s	#$80776aa0,r19
	st_s	r19,(r22)
	mv_s	#__AddTimeClient,r20
	mv_s	#$80770b00,r17
	st_s	r17,(r20)
	mv_s	#_Drive_readPSNs,r18
	mv_s	#$80776c4e,r15
	st_s	r15,(r18)
	mv_s	#___AddCommClient,r16
	mv_s	#$80770aa0,r13
	st_s	r13,(r16)
	mv_s	#$80777250,r28
	mv_s	#_init_dvd,r14
	st_s	r28,(r14)
	mv_s	#_Drive_idDisk,r12
	mv_s	#$80776f58,r0
	st_s	r0,(r12)
	mv_s	#__MediaMPE_addr,r1
	mv_s	#$8079014c,r2
	st_s	r2,(r1)
	mv_s	#_ResetDriveSeekOrStop,r3
	mv_s	#$8077674e,r4
	st_s	r4,(r3)
	bra	`L800106fa
	mv_s	#__DRIVEFreezeCDI,r5
	mv_s	#$80777b92,r6
`L800104b6:
	mv_s	#$807625e0,r27
	mv_s	#_DVDcurrent_addr,r29
	st_s	r27,(r29)
	mv_s	#$8078c310,r27
	mv_s	#_buf_addr,r29
	st_s	r27,(r29)
	mv_s	#$807924a8,r27
	mv_s	#_DvdQueue_addr,r29
	st_s	r27,(r29)
	mv_s	#$8079245c,r27
	mv_s	#_Dvd_addr,r29
	st_s	r27,(r29)
	mv_s	#_DvdReadTimeout,r29
	mv_s	#$80776044,r27
	st_s	r27,(r29)
	mv_s	#$807625f4,r25
	mv_s	#_DVDMedia_addr,r29
	st_s	r25,(r29)
	mv_s	#_dvdfh_addr,r26
	mv_s	#$8076241c,r23
	st_s	r23,(r26)
	mv_s	#_dvddev_addr,r24
	mv_s	#$8076246c,r21
	st_s	r21,(r24)
	mv_s	#__cdi_cb,r22
	mv_s	#$80776aa0,r19
	st_s	r19,(r22)
	mv_s	#__AddTimeClient,r20
	mv_s	#$80770b00,r17
	st_s	r17,(r20)
	mv_s	#_Drive_readPSNs,r18
	mv_s	#$80776c4e,r15
	st_s	r15,(r18)
	mv_s	#___AddCommClient,r16
	mv_s	#$80770aa0,r13
	st_s	r13,(r16)
	mv_s	#_init_dvd,r14
	mv_s	#$80777250,r28
	st_s	r28,(r14)
	mv_s	#_Drive_idDisk,r12
	mv_s	#$80776f58,r0
	st_s	r0,(r12)
	mv_s	#__MediaMPE_addr,r1
	mv_s	#$8079014c,r2
	st_s	r2,(r1)
	mv_s	#_ResetDriveSeekOrStop,r3
	mv_s	#$8077674e,r4
	st_s	r4,(r3)
	mv_s	#__DRIVEFreezeCDI,r5
	mv_s	#$80777bb2,r6
	st_s	r6,(r5)
	mv_s	#$8076e2e8,r8
	mv_s	#_req_cb_addr,r7
	st_s	r8,(r7)
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076e4b4,r11
`L800105e6:
	mv_s	#$8076521c,r10
	st_s	r11,(r9)
	bra	`L80010c60
	mv_s	#_pot_delay_cb_addr,r8
	st_s	r10,(r8)
`L800105fa:
	st_s	r29,(r27)
	mv_s	#$8078c310,r29
	mv_s	#_buf_addr,r27
	st_s	r29,(r27)
	mv_s	#$807924a8,r29
	mv_s	#_DvdQueue_addr,r27
	st_s	r29,(r27)
	mv_s	#$8079245c,r29
	mv_s	#_Dvd_addr,r27
	st_s	r29,(r27)
	mv_s	#_DvdReadTimeout,r27
	mv_s	#$80776044,r29
	st_s	r29,(r27)
	mv_s	#$807625f4,r25
	mv_s	#_DVDMedia_addr,r27
	st_s	r25,(r27)
	mv_s	#_dvdfh_addr,r26
	mv_s	#$8076241c,r23
	st_s	r23,(r26)
	mv_s	#_dvddev_addr,r24
	mv_s	#$8076246c,r21
	st_s	r21,(r24)
	mv_s	#__cdi_cb,r22
	mv_s	#$80776aa0,r19
	st_s	r19,(r22)
	mv_s	#__AddTimeClient,r20
	mv_s	#$80770b00,r17
	st_s	r17,(r20)
	mv_s	#_Drive_readPSNs,r18
	mv_s	#$80776c4e,r15
	st_s	r15,(r18)
	mv_s	#___AddCommClient,r16
	mv_s	#$80770aa0,r13
	st_s	r13,(r16)
	mv_s	#$80777250,r28
	mv_s	#_init_dvd,r14
	st_s	r28,(r14)
	mv_s	#_Drive_idDisk,r12
	mv_s	#$80776f58,r0
	st_s	r0,(r12)
	mv_s	#__MediaMPE_addr,r1
	mv_s	#$8079014c,r2
	st_s	r2,(r1)
	mv_s	#_ResetDriveSeekOrStop,r3
	mv_s	#$8077674e,r4
	st_s	r4,(r3)
	mv_s	#__DRIVEFreezeCDI,r5
	mv_s	#$80777bb2,r6
`L800106fa:
	st_s	r6,(r5)
	mv_s	#_req_cb_addr,r7
	mv_s	#$8076e2e8,r8
	st_s	r8,(r7)
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076e4b4,r11
	mv_s	#$8076521c,r10
	st_s	r11,(r9)
	bra	`L80010c60
	mv_s	#_pot_delay_cb_addr,r28
	st_s	r10,(r28)
`L8001072e:
	cmp	#2,r10
	bra	ne,`L80010c60
	mv_s	#$80006388,r10
	add	#4,r0,r29
	mv_s	#__DRIVEFreezeCDI,r11
	st_s	r10,(r11)
	ld_s	(r29),r10
	nop
	lsr	#16,r10,r0
	cmp	#57,r0
	bra	eq,`L800108a0
	nop
	cmp	#57,r0
	bra	gt,`L8001077c
	nop
	cmp	#59,r0
	cmp	#52,r0
	bra	eq,`L8001079a
	mv_s	#$80782430,r29
	mv_s	#_DVDcurrent_addr,r27
	bra	`L80010c60,nop
`L8001077c:
	bra	eq,`L800109c0
	nop
	cmp	#61,r0
	bra	eq,`L80010b0c
	mv_s	#$80782430,r27
	mv_s	#_DVDcurrent_addr,r29
	bra	`L80010c60,nop
`L8001079a:
	st_s	r29,(r27)
	mv_s	#$807ab280,r29
	mv_s	#_buf_addr,r27
	st_s	r29,(r27)
	mv_s	#$807b7268,r29
	mv_s	#_DvdQueue_addr,r27
	st_s	r29,(r27)
	mv_s	#$80782204,r29
	mv_s	#_Dvd_addr,r27
	st_s	r29,(r27)
	mv_s	#$80795100,r29
	mv_s	#_DvdReadTimeout,r27
	st_s	r29,(r27)
	mv_s	#_DVDMedia_addr,r27
	mv_s	#$80782444,r29
	st_s	r29,(r27)
	mv_s	#$8078226c,r25
	mv_s	#_dvdfh_addr,r27
	st_s	r25,(r27)
	mv_s	#_dvddev_addr,r26
	mv_s	#$807822bc,r23
	st_s	r23,(r26)
	mv_s	#__cdi_cb,r24
	mv_s	#$80795ba0,r21
	st_s	r21,(r24)
	mv_s	#__AddTimeClient,r22
	mv_s	#$80791520,r19
	st_s	r19,(r22)
	mv_s	#_Drive_readPSNs,r20
	mv_s	#$80795d52,r17
	st_s	r17,(r20)
	mv_s	#___AddCommClient,r18
	mv_s	#$807914a0,r15
	st_s	r15,(r18)
	mv_s	#_init_dvd,r16
	mv_s	#$8079607a,r13
	st_s	r13,(r16)
	mv_s	#$80795f4e,r28
	mv_s	#_Drive_idDisk,r14
	st_s	r28,(r14)
	mv_s	#__MediaMPE_addr,r12
	mv_s	#$807b718c,r0
	st_s	r0,(r12)
	mv_s	#_ResetDriveSeekOrStop,r1
	mv_s	#$80795822,r2
	st_s	r2,(r1)
	bra	`L80010acc
	mv_s	#_Drive_setends,r3
	mv_s	#$80796036,r4
`L800108a0:
	mv_s	#$80782430,r27
	mv_s	#_DVDcurrent_addr,r29
	st_s	r27,(r29)
	mv_s	#$807ab280,r27
	mv_s	#_buf_addr,r29
	st_s	r27,(r29)
	mv_s	#$807b7268,r27
	mv_s	#_DvdQueue_addr,r29
	st_s	r27,(r29)
	mv_s	#$80782204,r27
	mv_s	#_Dvd_addr,r29
	st_s	r27,(r29)
	mv_s	#$807951f6,r27
	mv_s	#_DvdReadTimeout,r29
	st_s	r27,(r29)
	mv_s	#_DVDMedia_addr,r29
	mv_s	#$80782444,r27
	st_s	r27,(r29)
	mv_s	#$8078226c,r25
	mv_s	#_dvdfh_addr,r29
	st_s	r25,(r29)
	mv_s	#_dvddev_addr,r26
	mv_s	#$807822bc,r23
	st_s	r23,(r26)
	mv_s	#__cdi_cb,r24
	mv_s	#$80795ca0,r21
	st_s	r21,(r24)
	mv_s	#__AddTimeClient,r22
	mv_s	#$80791560,r19
	st_s	r19,(r22)
	mv_s	#_Drive_readPSNs,r20
	mv_s	#$80795e52,r17
	st_s	r17,(r20)
	mv_s	#___AddCommClient,r18
	mv_s	#$807914e0,r15
	st_s	r15,(r18)
	mv_s	#_init_dvd,r16
	mv_s	#$8079617a,r13
	st_s	r13,(r16)
	mv_s	#_Drive_idDisk,r14
	mv_s	#$8079604e,r28
	st_s	r28,(r14)
	mv_s	#__MediaMPE_addr,r12
	mv_s	#$807b718c,r0
	st_s	r0,(r12)
	mv_s	#_ResetDriveSeekOrStop,r1
	mv_s	#$80795938,r2
	st_s	r2,(r1)
	mv_s	#_Drive_setends,r3
	mv_s	#$80796136,r4
	st_s	r4,(r3)
	bra	`L80010c1a
	mv_s	#_gState_addr,r5
	mv_s	#$80772b4c,r6
`L800109c0:
	mv_s	#$80782430,r29
	mv_s	#_DVDcurrent_addr,r27
	st_s	r29,(r27)
	mv_s	#$807ab280,r29
	mv_s	#_buf_addr,r27
	st_s	r29,(r27)
	mv_s	#$807b7268,r29
	mv_s	#_DvdQueue_addr,r27
	st_s	r29,(r27)
	mv_s	#$80782204,r29
	mv_s	#_Dvd_addr,r27
	st_s	r29,(r27)
	mv_s	#$807951f6,r29
	mv_s	#_DvdReadTimeout,r27
	st_s	r29,(r27)
	mv_s	#_DVDMedia_addr,r27
	mv_s	#$80782444,r29
	st_s	r29,(r27)
	mv_s	#$8078226c,r25
	mv_s	#_dvdfh_addr,r27
	st_s	r25,(r27)
	mv_s	#_dvddev_addr,r26
	mv_s	#$807822bc,r23
	st_s	r23,(r26)
	mv_s	#__cdi_cb,r24
	mv_s	#$80795ca0,r21
	st_s	r21,(r24)
	mv_s	#__AddTimeClient,r22
	mv_s	#$80791560,r19
	st_s	r19,(r22)
	mv_s	#_Drive_readPSNs,r20
	mv_s	#$80795e52,r17
	st_s	r17,(r20)
	mv_s	#___AddCommClient,r18
	mv_s	#$807914e0,r15
	st_s	r15,(r18)
	mv_s	#_init_dvd,r16
	mv_s	#$8079617a,r13
	st_s	r13,(r16)
	mv_s	#$8079604e,r28
	mv_s	#_Drive_idDisk,r14
	st_s	r28,(r14)
	mv_s	#__MediaMPE_addr,r12
	mv_s	#$807b718c,r0
	st_s	r0,(r12)
	mv_s	#_ResetDriveSeekOrStop,r1
	mv_s	#$80795938,r2
	st_s	r2,(r1)
	mv_s	#_Drive_setends,r3
	mv_s	#$80796136,r4
`L80010acc:
	st_s	r4,(r3)
	mv_s	#_gState_addr,r5
	mv_s	#$80772b4c,r6
	st_s	r6,(r5)
	mv_s	#_req_cb_addr,r7
	mv_s	#$80761080,r8
	st_s	r8,(r7)
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076123c,r11
	mv_s	#$80785f92,r10
	st_s	r11,(r9)
	bra	`L80010c4a
	mv_s	#_pot_delay_cb_addr,r28
	st_s	r10,(r28)
`L80010b0c:
	st_s	r27,(r29)
	mv_s	#$80782720,r27
	mv_s	#_buf_addr,r29
	st_s	r27,(r29)
	mv_s	#$807b726c,r27
	mv_s	#_DvdQueue_addr,r29
	st_s	r27,(r29)
	mv_s	#$80782204,r27
	mv_s	#_Dvd_addr,r29
	st_s	r27,(r29)
	mv_s	#$80795256,r27
	mv_s	#_DvdReadTimeout,r29
	st_s	r27,(r29)
	mv_s	#_DVDMedia_addr,r29
	mv_s	#$80782444,r27
	st_s	r27,(r29)
	mv_s	#$8078226c,r25
	mv_s	#_dvdfh_addr,r29
	st_s	r25,(r29)
	mv_s	#_dvddev_addr,r26
	mv_s	#$807822bc,r23
	st_s	r23,(r26)
	mv_s	#__cdi_cb,r24
	mv_s	#$80795d00,r21
	st_s	r21,(r24)
	mv_s	#__AddTimeClient,r22
	mv_s	#$80791560,r19
	st_s	r19,(r22)
	mv_s	#_Drive_readPSNs,r20
	mv_s	#$80795eb2,r17
	st_s	r17,(r20)
	mv_s	#___AddCommClient,r18
	mv_s	#$807914e0,r15
	st_s	r15,(r18)
	mv_s	#_init_dvd,r16
	mv_s	#$807961da,r13
	st_s	r13,(r16)
	mv_s	#_Drive_idDisk,r14
	mv_s	#$807960ae,r28
	st_s	r28,(r14)
	mv_s	#__MediaMPE_addr,r12
	mv_s	#$807b718c,r0
	st_s	r0,(r12)
	mv_s	#_ResetDriveSeekOrStop,r1
	mv_s	#$80795998,r2
	st_s	r2,(r1)
	mv_s	#_Drive_setends,r3
	mv_s	#$80796196,r4
	st_s	r4,(r3)
	mv_s	#_gState_addr,r5
	mv_s	#$80772d0c,r6
`L80010c1a:
	st_s	r6,(r5)
	mv_s	#$80761080,r8
	mv_s	#_req_cb_addr,r7
	st_s	r8,(r7)
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076123c,r11
	mv_s	#$80785f92,r10
	st_s	r11,(r9)
	mv_s	#_pot_delay_cb_addr,r8
	st_s	r10,(r8)
`L80010c4a:
	sub	#4,r30,r10
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	bra	eq,`L80010c60,nop
	jsr	_Controller_patch,nop
`L80010c60:
{	ld_v	(r31),v6
	add	#16,r31
}
{	ld_v	(r31),v5
	add	#16,r31
}
{	ld_v	(r31),v4
	add	#16,r31
}
{	ld_v	(r31),v3
	add	#32,r31
}
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_Controller_patch:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	mv_s	#__PatchJumptable,r28
	jsr	(r28)
	mv_s	#__ControllerPollRate,r0
	mv_s	#_patch_ControllerPollRate,r1
	cmp	#$4610003e,r0
	bra	eq,`L80010cca,nop
	jsr	(r28)
	mv_s	r0,r1
	mv_s	#__ControllerPollRate,r0
	bra	`L80010d16,nop
`L80010cca:
	mv_s	#_pot_delay_cb_addr,r0
	ld_s	(r0),r8
	nop
	and	#3,r8,r10
	cmp	#0,r10
	bra	eq,`L80010d06
	asl	#3,r8,r29
	mv_s	#$ffff,r11
	ld_s	(r8),r10
	nop
	and	r11,<>r29,r10
	mv_s	#$81000000,r11
	or	r11,<>r29,r10
	st_s	r10,(r8)
	ld_s	(r0),r11
	nop
	add	#2,r11,r10
	st_s	r10,(r0)
`L80010d06:
	ld_s	(r0),r0
	nop
	jsr	(r28)
	nop
	mv_s	#_patch_pot_delay_cb,r1
`L80010d16:
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
__VidNotchFilter:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	jsr	__BiosGetInfo
	nop
	mv_s	r0,r28
	ld_s	(r0),r0
	nop
	lsr	#16,r0,r10
	cmp	#1,r10
	bra	ne,`L80010e08
	mv_s	r0,r8
	bits	#15,>>#0,r8
	cmp	#0,r8
	bra	ne,`L80010d9e
	mv_s	r0,r10
	bits	#15,>>#0,r10
	mv_s	#_i2cbuf,r29
	mv_s	#$388015f,r10
	add	#4,r29,r9
	mv_s	#$4330000,r11
	cmp	#0,r28
	bra	eq,`L80010d80
	st_s	r10,(r29)
	st_s	r11,(r9)
	mv_s	#$4b30000,r10
	st_s	r10,(r9)
`L80010d80:
	add	#8,r29,r11
	mv_s	r29,r1
	add	#12,r29,r10
	st_s	r8,(r11)
	jsr	__CommSend
	st_s	r8,(r10)
	mv_s	#75,r0
	bra	`L80010e42,nop
`L80010d9e:
	cmp	#2,r10
	bra	ne,`L80010e08
	nop
	cmp	#0,r28
	bra	eq,`L80010dca
	mv_s	#_i2cdata+1,r29
	asl	#3,r29,r8
	ld_s	(r29),r10
	nop
	mv_s	#$ffffff,r11
	bra	`L80010de6
	and	r11,<>r8,r10
	mv_s	#$68000000,r11
`L80010dca:
	mv_s	#_i2cdata+1,r29
	ld_s	(r29),r10
	asl	#3,r29,r8
	mv_s	#$ffffff,r11
	and	r11,<>r8,r10
	mv_s	#$70000000,r11
`L80010de6:
	or	r11,<>r8,r10
	st_s	r10,(r29)
	mv_s	#$800061a8,r10
	mv_s	#_i2cdata,r0
	jsr	(r10)
	mv_s	#2,r1
	mv_s	#212,r2
	bra	`L80010e42,nop
`L80010e08:
	cmp	#0,r28
	bra	ne,`L80010e24
	nop
	cmp	#1,r28
	mv_s	#__VidSetOutputType,r10
	jsr	(r10)
	nop
	mv_s	#2,r0
	bra	`L80010e42,nop
`L80010e24:
	bra	ne,`L80010e3a
	nop
	mv_s	#__VidSetOutputType,r10
	jsr	(r10)
	nop
	mv_s	r28,r0
	bra	`L80010e42,nop
`L80010e3a:
	jsr	(r10)
	nop
	mv_s	#0,r0
`L80010e42:
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
___init_video_patch:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	jsr	__VidNotchFilter
	nop
	mv_s	#-1,r0
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop

	.segment	data
	.align.v

__cpatches_version:
	.asciiz	"$Name:  $ $Id: c_patches.c,v 1.12.2.5 2001/05/05 23:26:15 ersmith Exp $"
	.align.s
__patch_version:
	.asciiz	"$Name:  $ $Id: patch.s,v 1.24.2.6 2001/05/05 23:26:16 ersmith Exp $"
	.align.s
__crt_version:
	.asciiz	"crt $Name:  $ $Id: crtcore.s,v 1.24 2001/05/03 12:38:43 ersmith Exp $"
	.align.s

	.segment	bss
	.align	32

	.ds.s	4

	.segment	comm
	.align	32

__Controller:
	.ds.s	1
___ti16MSMemoryPoolBase:

	.segment	ctors
	.align.v

___CTOR_LIST__:
	.dc.s	$ffffffff,$8001018e,$800101e2,$80010e50

	.segment	dtors

___DTOR_LIST__:
	.dc.s	$ffffffff

	.segment	PATCH

patch:
	.dc.s	$10000,$1f0000,$80078f10,$80078fc0,$10000,$220000,$80079070,$80079100
	.dc.s	$10000,$250000,$80079190,$80079220,$10000,$290000,$800792b0,$80079340
	.dc.s	$10002,$340000,$800793d0,$80079470,$10002,$390000,$80079510,$800795b0
	.dc.s	$10002,$3b0000,$80079650,$800796f0,$10002,$3d0000,$80079790,$800797d0
	.dc.s	$10003,$100000,$80079850,$80079870,$10003,$ffffffff,$80079810,$80079830
	.dc.s	0,0,0,0
v1.0.31check:
	.dc.s	$8076f414,1,$80079890,0,$8076f420,1,$80079894,1
	.dc.s	$80775eb4,3,$80079898,0,$80776600,4,$800798a4,0
	.dc.s	$80775d0c,2,$800798b4,0,$80775f6c,3,$800798bc,1
	.dc.s	$8076e414,1,$80079900,0,$8076e248,4,$80079904,1
	.dc.s	$80769e7c,2,$80079a5c,1,$8076b5a0,1,$80079de4,2
	.dc.s	0,0,0,0
v1.0.31patch:
	.dc.s	$8076f414,1,$800798c8,0,$8076f420,1,$800798cc,1
	.dc.s	$80775eb4,3,$800798d0,0,$80776600,4,$800798dc,0
	.dc.s	$80775d0c,2,$800798ec,0,$80775f6c,3,$800798f4,1
	.dc.s	$8076e414,1,$80079928,0,$8076e248,4,$8007992c,1
	.dc.s	$80769e7c,2,$80079a64,1,$8076b5a0,2,$80079df8,1
	.dc.s	0,0,0,0
v1.0.34check:
	.dc.s	$80775fb4,3,$8007993c,0,$80776700,4,$80079948,0
	.dc.s	$80775e0c,2,$80079958,0,$8077606c,3,$80079960,1
	.dc.s	$8076e4b4,1,$80079900,0,$8076e2e8,4,$80079904,1
	.dc.s	$80769f1c,2,$80079a5c,1,$8076b640,2,$80079de4,1
	.dc.s	0,0,0,0
v1.0.34patch:
	.dc.s	$80775fb4,3,$8007996c,0,$80776700,4,$80079978,0
	.dc.s	$80775e0c,2,$80079988,0,$8077606c,3,$80079990,1
	.dc.s	$8076e4b4,1,$80079928,0,$8076e2e8,4,$8007992c,1
	.dc.s	$80769f1c,2,$80079a64,1,$8076b640,2,$80079df8,1
	.dc.s	0,0,0,0
v1.0.37check:
	.dc.s	$80775fb4,3,$8007999c,0,$80776700,4,$800799a8,0
	.dc.s	$80775e0c,2,$800799b8,0,$8077606c,3,$800799c0,1
	.dc.s	$8076e4b4,1,$80079914,0,$8076e2e8,4,$80079918,1
	.dc.s	$80769f1c,2,$80079a5c,1,$8076b640,2,$80079de4,1
	.dc.s	0,0,0,0
v1.0.37patch:
	.dc.s	$80775fb4,3,$800799cc,0,$80776700,4,$800799d8,0
	.dc.s	$80775e0c,2,$800799e8,0,$8077606c,3,$800799f0,1
	.dc.s	$8076e4b4,1,$80079928,0,$8076e2e8,4,$8007992c,1
	.dc.s	$80769f1c,2,$80079a64,1,$8076b640,2,$80079df8,1
	.dc.s	0,0,0,0
v1.0.41check:
	.dc.s	$80775fb4,3,$800799fc,0,$80776700,4,$80079a14,0
	.dc.s	$80775e0c,2,$80079a34,0,$8077606c,3,$80079a44,1
	.dc.s	$8076e4b4,1,$80079914,0,$8076e2e8,4,$80079918,1
	.dc.s	$80769f1c,2,$80079a5c,1,$8076b640,2,$80079de4,1
	.dc.s	0,0,0,0
v1.0.41patch:
	.dc.s	$80775fb4,3,$80079a08,0,$80776700,4,$80079a24,0
	.dc.s	$80775e0c,2,$80079a3c,0,$8077606c,3,$80079a50,1
	.dc.s	$8076e4b4,1,$80079928,0,$8076e2e8,4,$8007992c,1
	.dc.s	$80769f1c,2,$80079a64,1,$8076b640,2,$80079df8,1
	.dc.s	0,0,0,0
v1.2.52check:
	.dc.s	$8078d444,2,$80079a6c,1,$8079af14,3,$80079a7c,0
	.dc.s	$8079afa4,3,$80079a94,1,$8079af44,3,$80079aac,0
	.dc.s	$8079afd8,2,$80079ac4,1,$80791980,1,$80079e04,1
	.dc.s	$8076123c,4,$80079d9c,0,$80761078,5,$80079dac,1
	.dc.b	$80,$78
L8_80079452:
	.dc.b	$eb,$80
	.dc.s	2,$80079de4,1,0,0,0,0
v1.2.52patch:
	.dc.s	$8078d444,2,$80079a74,1,$8079af14,3,$80079a88,0
	.dc.s	$8079afa4,3,$80079aa0,1,$8079af44,3,$80079ab8,0
	.dc.s	$8079afd8,2,$80079acc,1,$80791980,$16,$80079e08,1
	.dc.s	$8076123c,4,$80079dc0,0,$80761078,5,$80079dd0,1
	.dc.b	$80,$78
L8_800794f2:
	.dc.b	$eb,$80
	.dc.s	2,$80079df8,1,0,0,0,0
v1.2.57check:
	.dc.b	$80,$78
L8_80079512:
	.dc.b	$d4,$84
	.dc.s	2,$80079a6c,1,$8079b094,3,$80079b64,0,$8079b124
	.dc.s	3,$80079b7c,1,$8079b0c4,3,$80079b94,0,$8079b158
	.dc.s	2,$80079bac,1,$807919c0,1,$80079e04,1,$8076123c
	.dc.s	4,$80079d9c,0,$80761078,5,$80079dac,1,$8078ebc0
	.dc.s	2,$80079de4,1,0,0,0,0
v1.2.57patch:
	.dc.b	$80,$78
L8_800795b2:
	.dc.b	$d4,$84
	.dc.s	2,$80079a74,1,$8079b094,3,$80079b70,0,$8079b124
	.dc.s	3,$80079b88,1,$8079b0c4,3,$80079ba0,0,$8079b158
	.dc.s	2,$80079bb4,1,$807919c0,$16,$80079e08,1,$8076123c
	.dc.s	4,$80079dc0,0,$80761078,5,$80079dd0,1,$8078ebc0
	.dc.s	2,$80079df8,1,0,0,0,0
v1.2.59check:
	.dc.b	$80,$78
L8_80079652:
	.dc.b	$d4,$84
	.dc.s	2,$80079a6c,1,$8079b094,3,$80079c44,0,$8079b124
	.dc.s	3,$80079c5c,1,$8079b0c4,3,$80079c74,0,$8079b158
	.dc.s	2,$80079c8c,1,$807919c0,1,$80079e04,1,$8076123c
	.dc.s	4,$80079d9c,0,$80761078,5,$80079dac,1,$8078ebc0
	.dc.s	2,$80079de4,1,0,0,0,0
v1.2.59patch:
	.dc.b	$80,$78
L8_800796f2:
	.dc.b	$d4,$84
	.dc.s	2,$80079a74,1,$8079b094,3,$80079c50,0,$8079b124
	.dc.s	3,$80079c68,1,$8079b0c4,3,$80079c80,0
	.dc.b	$80,$79
L8_80079732:
	.dc.b	$b1,$58
	.dc.s	2,$80079c94,1,$807919c0,$16,$80079e08,1,$8076123c
	.dc.s	4,$80079dc0,0,$80761078,5,$80079dd0,1
	.dc.b	$80,$78
L8_80079772:
	.dc.b	$eb,$c0
	.dc.s	2,$80079df8,1,0,0,0,0
v1.2.61check:
	.dc.s	$8076123c,4,$80079d9c,0,$80761078,5,$80079dac,1
	.dc.s	$8078ebc0,2,$80079de4,1,0,0,0,0
v1.2.61patch:
	.dc.b	$80,$76
L8_800797d2:
	.dc.b	$12,$3c
	.dc.s	4,$80079dc0,0,$80761078,5,$80079dd0,1
	.dc.b	$80,$78
L8_800797f2:
	.dc.b	$eb,$c0
	.dc.s	2,$80079df8,1,0,0,0,0
v1.3.42check:
	.dc.s	$8078e8e0,2,$80079de4,1,0,0,0,0
v1.3.42patch:
	.dc.s	$8078e8e0,2,$80079df8,1,0,0,0,0
v1.3.16check:
	.dc.s	$8078e0a0,2,$80079dec,1,0,0,0,0
v1.3.16patch:
	.dc.s	$8078e0a0,2,$80079df8,1,0,0,0,0
v1.0.31check1:
	.dc.s	$205d9007
v1.0.31check2:
	bra	eq,L8_8007991e,nop
	.nocache
v1.0.31check3:
	mv_s	#$80775b80,r12
	jsr	(r16)
	st_s	r10,(r29)
	.cache
v1.0.31check4:
{	mv_s	#$80775b80,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
v1.0.31check5:
	add	#8,r10
	mv_s	#$80775d6e,r1
	.nocache
v1.0.31check6:
	mv_s	#$807625e0,r10
	mv_s	#$80775d6e,r6
	.cache
v1.0.31patch1:
	.dc.s	$205d9207
v1.0.31patch2:
	bra	le,L8_80079956,nop
v1.0.31patch3:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r16)
	st_s	r10,(r29)
	.nocache
v1.0.31patch4:
{	mv_s	#_Dvd_LSNToPSN,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
	.cache
v1.0.31patch5:
	add	#8,r10
	mv_s	#_start_read,r1
v1.0.31patch6:
	mv_s	#$807625e0,r10
	mv_s	#_start_read,r6
v1.0.31check7:
	mv_s	#2,r0
	nop
v1.0.31check8:
	mv_s	#2,r0
	mv_s	#_serial_delay,r5
{	jsr	(r5)
	mv_s	r3,r4
}
	mv_s	#0,r1
v1.0.37check7:
	mv_s	#1,r0
	nop
v1.0.37check8:
	.dc.s	$dc018c00
	.dc.b	0,$15
L8_8007991e:
	mv_s	#0,r5
{	jsr	(r5)
	mv_s	r3,r4
}
	mv_s	#0,r1
v1.0.31patch7:
	.dc.w	$9402,$b600
	; mv_s.l	#2,r0
v1.0.31patch8:
	.dc.w	$9402,$b600
	; mv_s.l	#2,r0
{	jsr	_serial_delay
	mv_s	r3,r4
}
	mv_s	#0,r1
	.nocache
v1.0.34check1:
	mv_s	#$80775c80,r12
	jsr	(r16)
	st_s	r10,(r29)
	.cache
v1.0.34check2:
	.dc.s	$8c03bae4,$5d009d0b,$be809228
	.dc.b	$a7,0
L8_80079956:
	ld_s	(r29),r29
v1.0.34check3:
	add	#8,r10
	mv_s	#$80775e6e,r1
v1.0.34check4:
	mv_s	#$807625f0,r10
	mv_s	#$80775e6e,r6
v1.0.34patch1:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r16)
	st_s	r10,(r29)
	.nocache
v1.0.34patch2:
{	mv_s	#_Dvd_LSNToPSN,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
	.cache
v1.0.34patch3:
	add	#8,r10
	mv_s	#_start_read,r1
v1.0.34patch4:
	mv_s	#$807625e0,r10
	mv_s	#_start_read,r6
	.nocache
v1.0.37check1:
	mv_s	#$80775c80,r12
	jsr	(r16)
	st_s	r10,(r29)
	.cache
v1.0.37check2:
{	mv_s	#$80775c80,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
v1.0.37check3:
	add	#8,r10
	mv_s	#$80775e6e,r1
v1.0.37check4:
	mv_s	#$807625f0,r10
	mv_s	#$80775e6e,r6
v1.0.37patch1:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r16)
	st_s	r10,(r29)
	.nocache
v1.0.37patch2:
{	mv_s	#_Dvd_LSNToPSN,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
	.cache
v1.0.37patch3:
	add	#8,r10
	mv_s	#_start_read,r1
v1.0.37patch4:
	mv_s	#$807625f0,r10
	mv_s	#_start_read,r6
	.nocache
v1.0.41check1:
	mv_s	#$80775c80,r12
	jsr	(r16)
	st_s	r10,(r29)
	.cache
v1.0.41patch1:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r16)
	st_s	r10,(r29)
	.nocache
v1.0.41check2:
{	mv_s	#$80775c80,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
	.cache
v1.0.41patch2:
{	mv_s	#_Dvd_LSNToPSN,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
v1.0.41check3:
	add	#8,r10
	mv_s	#$80775e6e,r1
	.nocache
v1.0.41patch3:
	add	#8,r10
	mv_s	#_start_read,r1
	.cache
v1.0.41check4:
	mv_s	#$807625f0,r10
	mv_s	#$80775e6e,r6
v1.0.41patch4:
	mv_s	#$807625f0,r10
	mv_s	#_start_read,r6
v1.00_mediaopen_check:
	mv_s	r12,r2
	cmp	#0,r0
	bra	eq,L8_80079ac4,nop
v1.00_mediaopen_patch:
	mv_s	r12,r2
	cmp	#0,r0
	bra	ne,L8_80079acc,nop
v1.2.52check1:
	.dc.s	$d82dd84c,$2000909a
v1.2.52patch1:
	.dc.s	$d82dd84c,$2000901a
	.nocache
v1.2.52check2:
	mv_s	#$f0023a38,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
	.cache
v1.2.52patch2:
	mv_s	#new_mpe0i,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.52check3:
	mv_s	#$f0024598,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.52patch3:
	mv_s	#new_mpeXi,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.52check4:
	mv_s	#$f0023f58,r2
	.dc.w	$8800,$0002,$dc60
	; mv_s.x	#64,r3
	.nocache
v1.2.52patch4:
	mv_s	#new_mpe0jump,r2
	.dc.w	$8800,$0002,$dc60
	; mv_s.x	#64,r3
L8_80079ac4:
v1.2.52check5:
{	pad
	mv_s	#$f0024ab8,r2
}
L8_80079acc:
v1.2.52patch5:
{	pad
	mv_s	#new_mpeXjump,r2
}
v1.2.52check6:
	ld_s	(r29),r7
	add	#44,r28,r10
	sub	#1,r7,r11
	mv_s	#$80794d40,r12
	.cache
v1.2.52patch6:
	ld_s	(r29),r7
	add	#44,r28,r10
	sub	#1,r7,r11
	mv_s	#_Dvd_LSNToPSN,r12
	.nocache
v1.2.52check7:
	mv_s	#$80794d40,r29
	jsr	(r29)
	sub	r11,r0
	.cache
v1.2.52patch7:
	mv_s	#_Dvd_LSNToPSN,r29
	jsr	(r29)
	sub	r11,r0
	.nocache
v1.2.52check8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#$80794f34,r2
	.cache
v1.2.52patch8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#_start_read,r2
v1.2.52check9:
	mv_s	#$80782440,r10
	mv_s	#$80794f34,r8
v1.2.52patch9:
	mv_s	#$80782440,r10
	mv_s	#_start_read,r8
v1.2.52check10:
	mv_s	#$807951ae,r18
	jsr	(r18)
	mv_s	r1,r14
	.nocache
v1.2.52patch10:
	mv_s	#_Dvd_initDrive,r18
	jsr	(r18)
	mv_s	r1,r14
	.cache
v1.2.57check1:
	mv_s	#$f0023c58,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.57patch1:
	mv_s	#new_mpe0i,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
	.nocache
v1.2.57check2:
	mv_s	#$f00247b8,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
	.cache
v1.2.57patch2:
	mv_s	#new_mpeXi,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.57check3:
	mv_s	#$f0024178,r2
	.dc.w	$8800,$0002,$dc60
	; mv_s.x	#64,r3
v1.2.57patch3:
	mv_s	#new_mpe0jump,r2
	.dc.w	$8800,$0002,$dc60
	; mv_s.x	#64,r3
	.nocache
v1.2.57check4:
{	pad
	mv_s	#$f0024cd8,r2
}
v1.2.57patch4:
{	pad
	mv_s	#new_mpeXjump,r2
}
	.cache
v1.2.57check6:
	sub	#1,r4,r11
	mv_s	#$80794e00,r12
	jsr	(r5)
	st_s	r11,(r29)
v1.2.57patch6:
	sub	#1,r4,r11
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r5)
	st_s	r11,(r29)
	.nocache
v1.2.57check7:
	mv_s	#$80794e00,r29
	jsr	(r29)
	sub	r11,r0
	.cache
v1.2.57patch7:
	mv_s	#_Dvd_LSNToPSN,r29
	jsr	(r29)
	sub	r11,r0
	.nocache
v1.2.57check8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#$80794ff4,r2
	.cache
v1.2.57patch8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#_start_read,r2
v1.2.57check9:
	mv_s	#$80782440,r10
	mv_s	#$80794ff4,r8
v1.2.57patch9:
	mv_s	#$80782440,r10
	mv_s	#_start_read,r8
v1.2.57check10:
	mv_s	#$807952a4,r18
	jsr	(r18)
	mv_s	r1,r14
	.nocache
v1.2.57patch10:
	mv_s	#_Dvd_initDrive,r18
	jsr	(r18)
	mv_s	r1,r14
	.cache
v1.2.59check1:
	mv_s	#$f0023c78,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.59patch1:
	mv_s	#new_mpe0i,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
	.nocache
v1.2.59check2:
	mv_s	#$f00247d8,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
	.cache
v1.2.59patch2:
	mv_s	#new_mpeXi,r2
	.dc.w	$8800,$0029,$dc60
	; mv_s.x	#$520,r3
v1.2.59check3:
	mv_s	#$f0024198,r2
	.dc.w	$8800,$0002,$dc60
	; mv_s.x	#64,r3
v1.2.59patch3:
	mv_s	#new_mpe0jump,r2
	.dc.w	$8800,$0002,$dc60
	; mv_s.x	#64,r3
	.nocache
v1.2.59check4:
{	pad
	mv_s	#$f0024cf8,r2
}
v1.2.59patch4:
{	pad
	mv_s	#new_mpeXjump,r2
}
v1.2.59check6:
	mv_s	#$80794e00,r12
	jsr	(r5)
	st_s	r11,(r29)
	.cache
v1.2.59patch6:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r5)
	st_s	r11,(r29)
v1.2.59check7:
	mv_s	#$80794e00,r29
	jsr	(r29)
	sub	r11,r0
v1.2.59patch7:
	mv_s	#_Dvd_LSNToPSN,r29
	jsr	(r29)
	sub	r11,r0
v1.2.59check8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#$80794ff4,r2
	.nocache
v1.2.59patch8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#_start_read,r2
	.cache
v1.2.59check9:
	mv_s	#$80782440,r10
	mv_s	#$80794ff4,r8
	.nocache
v1.2.59patch9:
	mv_s	#$80782440,r10
	mv_s	#_start_read,r8
	.cache
v1.2.59check10:
	mv_s	#$807952a4,r18
	jsr	(r18)
	mv_s	r1,r14
v1.2.59patch10:
	mv_s	#_Dvd_initDrive,r18
	jsr	(r18)
	mv_s	r1,r14
	.nocache
v1.2.61check6:
	mv_s	#$80794e60,r12
	jsr	(r5)
	st_s	r11,(r29)
	.cache
v1.2.61patch6:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r5)
	st_s	r11,(r29)
v1.2.61check7:
	mv_s	#$80794e60,r29
	jsr	(r29)
	sub	r11,r0
v1.2.61patch7:
	mv_s	#_Dvd_LSNToPSN,r29
	jsr	(r29)
	sub	r11,r0
v1.2.61check8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#$80795054,r2
	.nocache
v1.2.61patch8:
	mv_s	#$c0000000,r5
	add	#12,r10,r6
	mv_s	#_start_read,r2
	.cache
v1.2.61check9:
	mv_s	#$80782440,r10
	mv_s	#$80795054,r8
	.nocache
v1.2.61patch9:
	mv_s	#$80782440,r10
	mv_s	#_start_read,r8
	.cache
v1.2.61check10:
	mv_s	#$80795304,r18
	jsr	(r18)
	mv_s	r1,r14
v1.2.61patch10:
	mv_s	#_Dvd_initDrive,r18
	jsr	(r18)
	mv_s	r1,r14
v1.2.52check11:
	mv_s	r3,r4
	mv_s	#1,r0
	mv_s	#$80006240,r6
	jsr	(r6)
	mv_s	#0,r1
v1.2.52check12:
	mv_s	#1,r0
	mv_s	#$80006240,r6
	jsr	(r6)
	mv_s	#0,r1
	mv_s	#$8076109a,r3
v1.2.52patch11:
	.dc.w	$9401,$b600
	; mv_s.l	#1,r0
	mv_s	r3,r4
	jsr	$80006240
	mv_s	#0,r1
	.nocache
v1.2.52patch12:
	mv_s	#0,r1
	mv_s	#$8076109a,r3
	.dc.w	$9401,$b600
	; mv_s.l	#1,r0
	jsr	$80006240,nop
	.cache
v1.00_createdma_check:
v1.02_createdma_check:
v1.03_createdma_check:
	ld_s	rz,r29
	sub	#16,r31
	st_v	v7,(r31)
SDK_createdma_check:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	add	r0,r0
}
	add	r0,r0
createdma_patch:
	jmp	_createDMAregs,nop
	nop
	nop
rc1_bug_check:
	sub	#16,r31
	ld_s	rz,r15
rc1_HALCommHandler:
rc1_bug_fix:
	sub	#16,r31
{	st_v	v0,(r31)
	sub	#16,r31
}
{	st_v	v1,(r31)
	sub	#16,r31
}
	st_v	v3,(r31)
	ld_s	rz,r15
	nop
	mv_v	v0,v2
	jsr	$80006108
	mv_v	v1,v0
	mv_v	v2,v1
	st_s	r15,rz
	cmp	#0,r0
	bra	ne,L8_80079e48,nop
{	ld_v	(r31),v3
	add	#16,r31
}
{	ld_v	(r31),v1
	add	#16,r31
}
	ld_v	(r31),v0
	add	#16,r31
	rts	nop
L8_80079e48:
{	ld_v	(r31),v3
	add	#16,r31
}
{	ld_v	(r31),v1
	add	#16,r31
}
	ld_v	(r31),v0
	add	#16,r31
	rts
	mv_s	#-1,r0
	nop
rc1_HALCommHandler_end:

	.segment	patches

	.nocache
new_mpe0i:
	st_s	#0,inten1
	st_s	#-1,intclr
	ld_v	commrecv,v0
	st_s	#$20101be0,sp
	st_s	#32,odmactl
	st_s	#96,mdmactl
	st_s	#$20301ff4,intvec1
	mv_s	#12,r0
	st_s	r0,intclr
	st_s	r0,inten1set
	st_s	#-1,excephalten
	st_s	#1,inten1set
{	st_s	#$20301c1a,intvec2
	bra	L9_80079eae
}
	st_s	#4,inten2sel
	st_s	#85,intctl
	st_s	r27,(r26)
	.cache
L9_80079eae:
	nop
	bra	L9_80079eae
	nop
	nop
	push	v0,rz
	mv_v	v1,v2
	add	#3,r10
	lsr	#2,r10
L9_80079ebe:
	mv_s	r9,r1
	mv_s	r8,r2
	mv_s	#__CommSend,r3
	mv_s	r10,r0
	cmp	#64,r10
	bra	le,L9_80079ed6,nop
	mv_s	#64,r0
L9_80079ed6:
	add	r0,>>#-2,r9
	jsr	$20301b70
	sub	r0,r10
	add	r0,>>#-2,r8
	cmp	#0,r10
	bra	ne,L9_80079ebe,nop
	pop	v0,rz
	nop
	rts	nop
	rts
	st_s	r4,rzi1
	st_s	#-2,excephalten
	st_s	#1,intclr
	st_s	#1,excepclr
	rts
	st_s	#0,$20101c0c
	st_s	#$20301a90,rzi1
	st_s	#$20301acc,rzi1
	rts
	mv_s	r4,r26
	mv_s	r5,r27
	push	v1
{	mv_s	r0,r4
	sub	r3,r3
}
	or	#1,<>#1,r3
	bra	L9_80079f5c
	asl	#16,r0
	or	#1,<>#5,r0
	asl	#16,r0
	or	#1,<>#-13,r0
	or	r3,r0
	bra	L9_80079f5a
	sub	r3,r3
	or	#1,<>#1,r3
	bra	L9_80079f50
	sub	r3,r3
	or	#1,<>#1,r3
	bra	L9_80079f5a
L9_80079f50:
	mv_s	r0,r4
	asl	#16,r0
	rts	eq,nop
	or	#1,<>#-13,r0
L9_80079f5a:
	push	v1
	.nocache
L9_80079f5c:
	ld_s	mdmactl,r4
	ld_s	odmactl,r5
	btst	#4,r4
{	bra	ne,L9_80079f5c,nop
	btst	#4,r5
}
{	bra	ne,L9_80079f5c,nop
	btst	#31,r1
}
	mv_s	#$20500600,r5
	bra	eq,L9_80079f82,nop
	mv_s	#$20500500,r5
	.cache
L9_80079f82:
	and	#1,r3,r4
	asl	#4,r4
	add	#$20101be0,r4,r4
	st_v	v0,(r4)
	add	#16,r5
	st_s	r4,(r5)
	sub	#16,r5
	btst	#31,r3
	bra	eq,L9_80079faa,nop
L9_80079f9e:
	ld_s	(r5),r4
	nop
	bits	#4,>>#0,r4
	bra	ne,L9_80079f9e,nop
	.nocache
L9_80079faa:
{	rts	nop
	pop	v1
}
	bra	L9_80079f9e
	push	v1
	mv_s	#$20500500,r5
	bra	L9_80079f9e
	push	v1
	mv_s	#$20500600,r5
	ld_s	rz,r13
	push	v1
	ld_s	intsrc,r15
	ld_s	inten1,r14
	push	v0
	and	r14,r15
	btst	#3,r15
	jsr	ne,$20301ca2,nop
	btst	#2,r15
	jsr	ne,$20301ef6,nop
	ld_s	$20101000,r1
	btst	#27,r15
	jsr	ne,(r1),nop
	btst	#0,r15
	jsr	ne,$20301b1c,nop
	pop	v0
	pop	v1
	st_s	r13,rz
	pop	v2
{	st_s	r12,cc
	rti	(rzi1)
}
	pop	v3
	nop
	push	v0
	push	v1
	push	v2
	push	r31,cc,rzi2,rz
	ld_s	$20101c10,r31
	st_s	#$20301c8e,rz
	ld_s	commctl,r0
	ld_s	comminfo,r1
	btst	#31,r0
	bra	eq,L9_8007a07e,nop
{	bits	#7,>>#16,r0
	st_s	#16,intclr
}
{	ld_v	commrecv,v1
	cmp	#74,r0
}
{	bits	#7,>>#16,r1
	jmp	eq,$20301e38,nop
}
	cmp	#3,r0
{	bra	ne,L9_8007a040
	cmp	#208,r1
}
	jmp	eq,$20301df2,nop
	.cache
L9_8007a040:
{	st_v	v0,(r31)
	add	#16,r31
}
{	st_v	v1,(r31)
	add	#16,r31
}
{	ld_s	$20101c14,r0
	cmp	#$20101da0,r31
}
	bra	lt,L9_8007a060,nop
	mv_s	#$20101c20,r31
L9_8007a060:
	cmp	r0,r31
	bra	eq,L9_8007a07a,nop
	st_s	r31,$20101c10
	st_s	#8,intsrc
	pop	r31,cc,rzi2,rz
	pop	v2
{	pop	v1
	rti	(rzi2)
}
	pop	v0
	nop
L9_8007a07a:
	st_s	#4,excepsrc
	.nocache
L9_8007a07e:
	st_s	#4,excepsrc
	st_s	#8,intclr
	push	v3,rz
	.cache
L9_8007a088:
	ld_v	$20101c10,v2
	st_s	#$20301ca8,rz
	cmp	r9,r8
	bra	eq,L9_8007a132,nop
{	ld_v	(r9),v0
	add	#16,r9
}
{	ld_v	(r9),v1
	add	#16,r9
}
{	ld_s	$20101c0c,r3
	cmp	#$20101da0,r9
}
	bra	ne,L9_8007a0ba,nop
	mv_s	#$20101c20,r9
L9_8007a0ba:
	st_s	r9,$20101c14
	cmp	#3,r0
	bra	ne,L9_8007a0fc,nop
	ld_s	$20101004,r2
	and	#240,r1,r3
{	cmp	#160,r3
	ld_s	$20101c0c,r3
}
{	jmp	eq,(r2),nop
	cmp	#192,r1
}
{	jmp	eq,$20301ad6,nop
	cmp	#194,r1
}
{	jmp	eq,$20301b10,nop
	cmp	#195,r1
}
{	jmp	eq,$20301b24,nop
	cmp	#196,r1
}
	jmp	eq,$20301b36,nop
	.nocache
L9_8007a0fc:
	cmp	#0,r3
	jmp	ne,(r3),nop
	add	#32,r10,r8
	cmp	#$20101e40,r8
	bra	ne,L9_8007a11a,nop
	mv_s	#$20101da0,r8
	.cache
L9_8007a11a:
	cmp	r8,r11
	bra	eq,L9_8007a12e,nop
{	st_v	v0,(r10)
	add	#16,r10
}
	st_v	v1,(r10)
	st_s	r8,$20101c18
L9_8007a12e:
	bra	L9_8007a088,nop
L9_8007a132:
	pop	v3,rz
	nop
	rts	nop
	push	v2
	.nocache
L9_8007a13a:
	ld_s	commctl,r8
	ld_s	comminfo,r7
	btst	#15,r8
	bra	ne,L9_8007a13a,nop
	.cache
L9_8007a148:
	.dc.w	$9705,$aa8f,$090a
	; {	st_s	r5,comminfo
	; copy	r8,r10
{	st_s	r4,commctl
	bits	#0,>>#14,r10
}
	.dc.w	$9401,$ab84,$9948,$b59b
	; {	st_v	v0,commxmit
	; or	r10,>>#-5,r8
	.nocache
L9_8007a15e:
	ld_s	commctl,r11
	nop
	btst	#14,r11
{	bra	ne,L9_8007a148,nop
	btst	#5,r11
}
{	bra	ne,L9_8007a148,nop
	btst	#15,r11
}
	bra	ne,L9_8007a15e,nop
{	st_s	r8,commctl
	rts
}
	pop	v2
	st_s	r7,comminfo
	bra	L9_8007a192
	mv_s	#$20301db4,r6
	nop
	mv_s	#$20301de2,r6
L9_8007a192:
	push	v2
	ld_v	$20101c10,v2
	nop
	cmp	r10,r11
{	jmp	eq,(r6),nop
	mv_s	#-1,r4
}
	ld_v	(r11),v1
	add	#16,r11
	ld_v	(r11),v0
	add	#16,r11
	cmp	#$20101e40,r11
	bra	ne,L9_8007a1be,nop
	mv_s	#$20101da0,r11
L9_8007a1be:
	st_s	r11,$20101c1c
	pop	v2
	rts	nop
	ld_s	$20101c0c,r1
	rts
	st_s	r0,$20101c0c
	copy	r1,r0
	ld_s	$20101ff0,r0
	copy	r5,r7
	cmp	#0,r0
	bra	ne,L9_8007a202,nop
	sub	r5,r5
	st_v	v1,$20101fc0
	mv_s	#$20101e40,r0
{	st_s	r0,$20101fe0
	sub	r0,r0
}
{	st_s	r0,$20101fe4
	rts
}
	st_s	r0,$20101fe8
	st_s	#13,$20101ff0
	.cache
L9_8007a202:
	mv_s	r4,r1
	mv_s	#9,r0
L9_8007a206:
	st_s	#0,$20101ff0
	.nocache
L9_8007a20e:
	jmp	$20301d58
	mv_s	#3,r4
	mv_s	#209,r5
{	push	v3,rz
	copy	r1,r14
}
{	ld_s	$20101ff0,r12
	btst	#7,r14
}
{	bra	ne,L9_8007a274,nop
	ld_v	$20101fe0,v2
}
L9_8007a22a:
	btst	#0,r12
{	bra	eq,L9_8007a274,nop
	mv_v	v1,v0
}
	add	r9,r8,r13
{	st_v	v0,(r13)
	btst	#5,r14
}
{	bra	eq,L9_8007a266,nop
	add	#16,r9
}
	btst	#3,r12
	bra	ne,L9_8007a266,nop
	btst	#4,r14
	bra	ne,L9_8007a280,nop
	sub	#16,r9
	and	#15,r14,r14
	add	r14,r9
	jsr	$20301eac,nop
	and	#2,r12,r10
	bra	L9_8007a22a
	add	r14,r10
	or	#1,<>#-2,r12
	.cache
L9_8007a266:
	btst	#4,r14
	bra	ne,L9_8007a280,nop
	cmp	#177,r9
	jsr	ge,$20301eac,nop
L9_8007a274:
	st_s	r12,$20101ff0
	pop	v3,rz
	st_v	v2,$20101fe0
	rts	nop
L9_8007a280:
	mv_s	#7,r0
	ld_s	$20101fc0,r1
	bra	L9_8007a206
	pop	v3,rz
	nop
	ld_s	intsrc,r0
	nop
	btst	#2,r0
	bra	eq,L9_8007a2b2,nop
	st_s	r12,$20101ff0
	push	v1
	push	v2
	push	v3,rz
	jsr	$20301ef6,nop
	pop	v3,rz
	pop	v2
	ld_s	$20101ff0,r12
	pop	v1
	btst	#0,r12
	rts	eq,nop
	.nocache
L9_8007a2b2:
	st_s	r8,$20101fd4
	st_s	r9,$20101fd8
	st_s	r10,$20101fdc
	st_s	r12,$20101fd0
	st_s	#4,intsrc
	.dc.w	$8800,$000a,$1808
	; eor	#320,r8
	mv_s	#0,r9
	rts
	mv_s	#0,r10
	and	#3,r12,r12
	st_s	#128,intctl
	ld_v	$20101fd0,v1
	ld_v	$20101fc0,v2
{	st_s	#4,intclr
	sub	r7,r6,r3
}
{	st_s	#64,intctl
	add	r7,r5
}
{	ld_s	$20101ff0,r0
	btst	#2,r4
}
	bra	eq,L9_8007a31a,nop
	btst	#0,r0
{	rts	eq,nop
	cmp	#0,r9
}
	bra	ne,L9_8007a360,nop
	mv_s	#$804,r9
	ld_s	(r5),r0
	add	#12,r5
	bits	#23,>>#0,r0
	cmp	r8,r0
	bra	ne,L9_8007a364,nop
	sub	#12,r3
L9_8007a31a:
	sub	r3,r9
	cmp	#4,r9
	bra	gt,L9_8007a326,nop
	sub	#4,r3
	add	r9,r3
L9_8007a326:
	cmp	#0,r3
	bra	le,L9_8007a344,nop
	push	v1,rz
	lsr	#2,r3,r0
{	mv_s	r10,r1
	add	r3,r10
}
	jsr	$20301b6e
	copy	r5,r2
	mv_s	#$80000001,r3
	pop	v1,rz
	.cache
L9_8007a344:
	st_v	v2,$20101fc0
	cmp	#0,r9
	rts	gt,nop
{	mv_s	r8,r1
	add	#1,r8
}
	sub	#1,r11
	bra	gt,L9_8007a20e
	mv_s	#0,r0
	st_v	v2,$20101fc0
	bra	L9_8007a206,nop
L9_8007a360:
	bra	L9_8007a206
	mv_s	#1,r0
L9_8007a364:
	copy	r8,r1
	bra	L9_8007a206
	mv_s	#2,r0
	bra	L9_8007a206
	copy	r8,r1
	mv_s	#3,r0
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
new_mpe0jump:
{	mv_s	#-1,r0
	rts	nop
}
{	mv_s	#-1,r0
	rts	nop
}
	jmp	$20301b70,nop
	jmp	$20301b66,nop
	jmp	$20301b6e,nop
	jmp	$20301b68,nop
	jmp	$20301bd8,nop
	jmp	$20301bce,nop
	jmp	$20301de6,nop
	jmp	$20301d58,nop
	jmp	$20301dac,nop
	jmp	$20301da2,nop
{	mv_s	#5,r0
	rts	nop
}
{	push	v3
	jmp	$20301be2
}
	ld_s	cc,r12
	push	v2
	nop
	.nocache
new_mpeXi:
	st_s	#0,inten1
	st_s	#-1,intclr
	ld_v	commrecv,v0
	st_s	#$20100be0,sp
	st_s	#32,odmactl
	st_s	#96,mdmactl
	st_s	#$20300ff4,intvec1
	mv_s	#12,r0
	st_s	r0,intclr
	st_s	r0,inten1set
	st_s	#-1,excephalten
	st_s	#1,inten1set
{	st_s	#$20300c1a,intvec2
	bra	L9_8007a40e
}
	st_s	#4,inten2sel
	st_s	#85,intctl
	st_s	r27,(r26)
	.cache
L9_8007a40e:
	nop
	bra	L9_8007a40e
	nop
	nop
	push	v0,rz
	mv_v	v1,v2
	add	#3,r10
	lsr	#2,r10
L9_8007a41e:
	mv_s	r9,r1
	mv_s	r8,r2
	mv_s	#__CommSend,r3
	mv_s	r10,r0
	cmp	#64,r10
	bra	le,L9_8007a436,nop
	mv_s	#64,r0
L9_8007a436:
	add	r0,>>#-2,r9
	jsr	$20300b70
	sub	r0,r10
	add	r0,>>#-2,r8
	cmp	#0,r10
	bra	ne,L9_8007a41e,nop
	pop	v0,rz
	nop
	rts	nop
	rts
	st_s	r4,rzi1
	st_s	#-2,excephalten
	st_s	#1,intclr
	st_s	#1,excepclr
	rts
	st_s	#0,$20100c0c
	st_s	#$20300a90,rzi1
	st_s	#$20300acc,rzi1
	rts
	mv_s	r4,r26
	mv_s	r5,r27
	push	v1
{	mv_s	r0,r4
	sub	r3,r3
}
	or	#1,<>#1,r3
	bra	L9_8007a4bc
	asl	#16,r0
	or	#1,<>#5,r0
	asl	#16,r0
	or	#1,<>#-13,r0
	or	r3,r0
	bra	L9_8007a4ba
	sub	r3,r3
	or	#1,<>#1,r3
	bra	L9_8007a4b0
	sub	r3,r3
	or	#1,<>#1,r3
	bra	L9_8007a4ba
L9_8007a4b0:
	mv_s	r0,r4
	asl	#16,r0
	rts	eq,nop
	or	#1,<>#-13,r0
L9_8007a4ba:
	push	v1
	.nocache
L9_8007a4bc:
	ld_s	mdmactl,r4
	ld_s	odmactl,r5
	btst	#4,r4
{	bra	ne,L9_8007a4bc,nop
	btst	#4,r5
}
{	bra	ne,L9_8007a4bc,nop
	btst	#31,r1
}
	mv_s	#$20500600,r5
	bra	eq,L9_8007a4e2,nop
	mv_s	#$20500500,r5
	.cache
L9_8007a4e2:
	and	#1,r3,r4
	asl	#4,r4
	add	#$20100be0,r4,r4
	st_v	v0,(r4)
	add	#16,r5
	st_s	r4,(r5)
	sub	#16,r5
	btst	#31,r3
	bra	eq,L9_8007a50a,nop
L9_8007a4fe:
	ld_s	(r5),r4
	nop
	bits	#4,>>#0,r4
	bra	ne,L9_8007a4fe,nop
	.nocache
L9_8007a50a:
{	rts	nop
	pop	v1
}
	bra	L9_8007a4fe
	push	v1
	mv_s	#$20500500,r5
	bra	L9_8007a4fe
	push	v1
	mv_s	#$20500600,r5
	ld_s	rz,r13
	push	v1
	ld_s	intsrc,r15
	ld_s	inten1,r14
	push	v0
	and	r14,r15
	btst	#3,r15
	jsr	ne,$20300ca2,nop
	btst	#2,r15
	jsr	ne,$20300ef6,nop
	ld_s	$20100000,r1
	btst	#27,r15
	jsr	ne,(r1),nop
	btst	#0,r15
	jsr	ne,$20300b1c,nop
	pop	v0
	pop	v1
	st_s	r13,rz
	pop	v2
{	st_s	r12,cc
	rti	(rzi1)
}
	pop	v3
	nop
	push	v0
	push	v1
	push	v2
	push	r31,cc,rzi2,rz
	ld_s	$20100c10,r31
	st_s	#$20300c8e,rz
	ld_s	commctl,r0
	ld_s	comminfo,r1
	btst	#31,r0
	bra	eq,L9_8007a5de,nop
{	bits	#7,>>#16,r0
	st_s	#16,intclr
}
{	ld_v	commrecv,v1
	cmp	#74,r0
}
{	bits	#7,>>#16,r1
	jmp	eq,$20300e38,nop
}
	cmp	#3,r0
{	bra	ne,L9_8007a5a0
	cmp	#208,r1
}
	jmp	eq,$20300df2,nop
	.cache
L9_8007a5a0:
{	st_v	v0,(r31)
	add	#16,r31
}
{	st_v	v1,(r31)
	add	#16,r31
}
{	ld_s	$20100c14,r0
	cmp	#$20100da0,r31
}
	bra	lt,L9_8007a5c0,nop
	mv_s	#$20100c20,r31
L9_8007a5c0:
	cmp	r0,r31
	bra	eq,L9_8007a5da,nop
	st_s	r31,$20100c10
	st_s	#8,intsrc
	pop	r31,cc,rzi2,rz
	pop	v2
{	pop	v1
	rti	(rzi2)
}
	pop	v0
	nop
L9_8007a5da:
	st_s	#4,excepsrc
	.nocache
L9_8007a5de:
	st_s	#4,excepsrc
	st_s	#8,intclr
	push	v3,rz
	.cache
L9_8007a5e8:
	ld_v	$20100c10,v2
	st_s	#$20300ca8,rz
	cmp	r9,r8
	bra	eq,L9_8007a692,nop
{	ld_v	(r9),v0
	add	#16,r9
}
{	ld_v	(r9),v1
	add	#16,r9
}
{	ld_s	$20100c0c,r3
	cmp	#$20100da0,r9
}
	bra	ne,L9_8007a61a,nop
	mv_s	#$20100c20,r9
L9_8007a61a:
	st_s	r9,$20100c14
	cmp	#3,r0
	bra	ne,L9_8007a65c,nop
	ld_s	$20100004,r2
	and	#240,r1,r3
{	cmp	#160,r3
	ld_s	$20100c0c,r3
}
{	jmp	eq,(r2),nop
	cmp	#192,r1
}
{	jmp	eq,$20300ad6,nop
	cmp	#194,r1
}
{	jmp	eq,$20300b10,nop
	cmp	#195,r1
}
{	jmp	eq,$20300b24,nop
	cmp	#196,r1
}
	jmp	eq,$20300b36,nop
	.nocache
L9_8007a65c:
	cmp	#0,r3
	jmp	ne,(r3),nop
	add	#32,r10,r8
	cmp	#$20100e40,r8
	bra	ne,L9_8007a67a,nop
	mv_s	#$20100da0,r8
	.cache
L9_8007a67a:
	cmp	r8,r11
	bra	eq,L9_8007a68e,nop
{	st_v	v0,(r10)
	add	#16,r10
}
	st_v	v1,(r10)
	st_s	r8,$20100c18
L9_8007a68e:
	bra	L9_8007a5e8,nop
L9_8007a692:
	pop	v3,rz
	nop
	rts	nop
	push	v2
	.nocache
L9_8007a69a:
	ld_s	commctl,r8
	ld_s	comminfo,r7
	btst	#15,r8
	bra	ne,L9_8007a69a,nop
	.cache
L9_8007a6a8:
	.dc.w	$9705,$aa8f,$090a
	; {	st_s	r5,comminfo
	; copy	r8,r10
{	st_s	r4,commctl
	bits	#0,>>#14,r10
}
	.dc.w	$9401,$ab84,$9948,$b59b
	; {	st_v	v0,commxmit
	; or	r10,>>#-5,r8
	.nocache
L9_8007a6be:
	ld_s	commctl,r11
	nop
	btst	#14,r11
{	bra	ne,L9_8007a6a8,nop
	btst	#5,r11
}
{	bra	ne,L9_8007a6a8,nop
	btst	#15,r11
}
	bra	ne,L9_8007a6be,nop
{	st_s	r8,commctl
	rts
}
	pop	v2
	st_s	r7,comminfo
	bra	L9_8007a6f2
	mv_s	#$20300db4,r6
	nop
	mv_s	#$20300de2,r6
L9_8007a6f2:
	push	v2
	ld_v	$20100c10,v2
	nop
	cmp	r10,r11
{	jmp	eq,(r6),nop
	mv_s	#-1,r4
}
	ld_v	(r11),v1
	add	#16,r11
	ld_v	(r11),v0
	add	#16,r11
	cmp	#$20100e40,r11
	bra	ne,L9_8007a71e,nop
	mv_s	#$20100da0,r11
L9_8007a71e:
	st_s	r11,$20100c1c
	pop	v2
	rts	nop
	ld_s	$20100c0c,r1
	rts
	st_s	r0,$20100c0c
	copy	r1,r0
	ld_s	$20100ff0,r0
	copy	r5,r7
	cmp	#0,r0
	bra	ne,L9_8007a762,nop
	sub	r5,r5
	st_v	v1,$20100fc0
	mv_s	#$20100e40,r0
{	st_s	r0,$20100fe0
	sub	r0,r0
}
{	st_s	r0,$20100fe4
	rts
}
	st_s	r0,$20100fe8
	st_s	#13,$20100ff0
	.cache
L9_8007a762:
	mv_s	r4,r1
	mv_s	#9,r0
L9_8007a766:
	st_s	#0,$20100ff0
	.nocache
L9_8007a76e:
	jmp	$20300d58
	mv_s	#3,r4
	mv_s	#209,r5
{	push	v3,rz
	copy	r1,r14
}
{	ld_s	$20100ff0,r12
	btst	#7,r14
}
{	bra	ne,L9_8007a7d4,nop
	ld_v	$20100fe0,v2
}
L9_8007a78a:
	btst	#0,r12
{	bra	eq,L9_8007a7d4,nop
	mv_v	v1,v0
}
	add	r9,r8,r13
{	st_v	v0,(r13)
	btst	#5,r14
}
{	bra	eq,L9_8007a7c6,nop
	add	#16,r9
}
	btst	#3,r12
	bra	ne,L9_8007a7c6,nop
	btst	#4,r14
	bra	ne,L9_8007a7e0,nop
	sub	#16,r9
	and	#15,r14,r14
	add	r14,r9
	jsr	$20300eac,nop
	and	#2,r12,r10
	bra	L9_8007a78a
	add	r14,r10
	or	#1,<>#-2,r12
	.cache
L9_8007a7c6:
	btst	#4,r14
	bra	ne,L9_8007a7e0,nop
	cmp	#177,r9
	jsr	ge,$20300eac,nop
L9_8007a7d4:
	st_s	r12,$20100ff0
	pop	v3,rz
	st_v	v2,$20100fe0
	rts	nop
L9_8007a7e0:
	mv_s	#7,r0
	ld_s	$20100fc0,r1
	bra	L9_8007a766
	pop	v3,rz
	nop
	ld_s	intsrc,r0
	nop
	btst	#2,r0
	bra	eq,L9_8007a812,nop
	st_s	r12,$20100ff0
	push	v1
	push	v2
	push	v3,rz
	jsr	$20300ef6,nop
	pop	v3,rz
	pop	v2
	ld_s	$20100ff0,r12
	pop	v1
	btst	#0,r12
	rts	eq,nop
	.nocache
L9_8007a812:
	st_s	r8,$20100fd4
	st_s	r9,$20100fd8
	st_s	r10,$20100fdc
	st_s	r12,$20100fd0
	st_s	#4,intsrc
	.dc.w	$8800,$000a,$1808
	; eor	#320,r8
	mv_s	#0,r9
	rts
	mv_s	#0,r10
	and	#3,r12,r12
	st_s	#128,intctl
	ld_v	$20100fd0,v1
	ld_v	$20100fc0,v2
{	st_s	#4,intclr
	sub	r7,r6,r3
}
{	st_s	#64,intctl
	add	r7,r5
}
{	ld_s	$20100ff0,r0
	btst	#2,r4
}
	bra	eq,L9_8007a87a,nop
	btst	#0,r0
{	rts	eq,nop
	cmp	#0,r9
}
	bra	ne,L9_8007a8c0,nop
	mv_s	#$804,r9
	ld_s	(r5),r0
	add	#12,r5
	bits	#23,>>#0,r0
	cmp	r8,r0
	bra	ne,L9_8007a8c4,nop
	sub	#12,r3
L9_8007a87a:
	sub	r3,r9
	cmp	#4,r9
	bra	gt,L9_8007a886,nop
	sub	#4,r3
	add	r9,r3
L9_8007a886:
	cmp	#0,r3
	bra	le,L9_8007a8a4,nop
	push	v1,rz
	lsr	#2,r3,r0
{	mv_s	r10,r1
	add	r3,r10
}
	jsr	$20300b6e
	copy	r5,r2
	mv_s	#$80000001,r3
	pop	v1,rz
	.cache
L9_8007a8a4:
	st_v	v2,$20100fc0
	cmp	#0,r9
	rts	gt,nop
{	mv_s	r8,r1
	add	#1,r8
}
	sub	#1,r11
	bra	gt,L9_8007a76e
	mv_s	#0,r0
	st_v	v2,$20100fc0
	bra	L9_8007a766,nop
L9_8007a8c0:
	bra	L9_8007a766
	mv_s	#1,r0
L9_8007a8c4:
	copy	r8,r1
	bra	L9_8007a766
	mv_s	#2,r0
	bra	L9_8007a766
	copy	r8,r1
	mv_s	#3,r0
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
new_mpeXjump:
{	mv_s	#-1,r0
	rts	nop
}
{	mv_s	#-1,r0
	rts	nop
}
	jmp	$20300b70,nop
	jmp	$20300b66,nop
	jmp	$20300b6e,nop
	jmp	$20300b68,nop
	jmp	$20300bd8,nop
	jmp	$20300bce,nop
	jmp	$20300de6,nop
	jmp	$20300d58,nop
	jmp	$20300dac,nop
	jmp	$20300da2,nop
{	mv_s	#5,r0
	rts	nop
}
{	push	v3
	jmp	$20300be2
}
	ld_s	cc,r12
	push	v2
	nop
_umod_local:
	ld_s	rz,r11
	jsr	_udiv_local,nop
	st_s	r11,rz
	rts
	mv_s	r1,r0
	nop
_udiv_local:
	cmp	r0,r1
realwork:
{	bra	hi,L9_8007a984,nop
	mv_s	#32,r2
	btst	#31,r0
}
	bra	ne,L9_8007a948,nop
	msb	r0,r2
L9_8007a948:
{	mv_s	#32,r3
	btst	#31,r1
}
	bra	ne,L9_8007a956,nop
	msb	r1,r3
L9_8007a956:
	sub	r3,r2
{	st_s	r2,rc0
	neg	r2
}
{	mv_s	#0,r3
	ls	>>r2,r1,r2
}
L9_8007a966:
	cmp	r0,r2
{	bra	hi,L9_8007a976,nop
	asl	#1,r3
}
{	subm	r2,r0,r0
	or	#1,r3,r3
}
L9_8007a976:
{	bra	c0ne,L9_8007a966
	dec	rc0
}
	lsr	#1,r2
	nop
	rts
	mv_s	r0,r1
	mv_s	r3,r0
L9_8007a984:
simple:
	rts
	mv_s	r0,r1
	mv_s	#0,r0
	add	r0,r0
__DRIVEGetStatus:
	.dc.s	$80006350
__I2CMasterWrite:
	.dc.s	$800061a0
	.nocache
_jt_ControllerPollRate:
{	pad
	add	#4,r16
}
	.cache
__NPWriteDirect:
	.dc.s	$80006258
__NPDelay:
	.dc.s	$80006240
_sDiskMode:
	add	#0,r0
_sDVDRMode:
	.dc.b	$86,$f0
__DRIVESetDiskMode:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	mv_s	#_sDiskMode,r7
	and	#4,r0,r10
	add	#1,r7,r9
	mv_s	#$ffffff,r6
	ld_s	(r9),r29
	asl	#3,r9,r8
	cmp	#0,r10
	bra	eq,L9_8007a9ee
	and	r6,<>r8,r29
	st_s	r29,(r9)
	ld_b	(r9),r11
	nop
	mv_s	r29,r10
	or	#1,<>#7,r11
	and	r6,<>r8,r10
	or	r11,<>r8,r10
	st_s	r10,(r9)
L9_8007a9ee:
	and	#1,r0,r10
	cmp	#0,r10
	bra	eq,L9_8007aa14
	mv_s	r7,r0
	mv_s	#$800061a0,r28
	ld_b	(r9),r11
	ld_s	(r9),r10
	or	#1,<>#6,r11
	and	r6,<>r8,r10
	or	r11,<>r8,r10
	st_s	r10,(r9)
L9_8007aa14:
	jsr	(r28)
	mv_s	#2,r1
	mv_s	#48,r2
	cmp	#0,r0
	bra	lt,L9_8007aa4c
	nop
	mv_s	#_sDVDRMode,r0
	jsr	(r28)
	mv_s	#2,r1
	mv_s	#48,r2
	cmp	#0,r0
	bra	lt,L9_8007aa4c
	nop
	mv_s	#_gState_addr,r10
	ld_s	(r10),r11
	nop
	mv_s	#1,r10
	bra	L9_8007aa4e
	st_s	r10,(r11)
	mv_s	#0,r0
L9_8007aa4c:
	mv_s	#-1,r0
L9_8007aa4e:
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_Dvd_LSNToPSN:
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	mv_s	#_Dvd_addr,r6
	ld_s	(r6),r10
	nop
	add	#8,r10,r11
	mv_s	r0,r9
	ld_s	(r11),r11
	ld_s	(r10),r10
	nop
	sub	r10,r11,r10
	add	#1,r10,r8
	cmp	r8,r9
	bra	cc,L9_8007aa9e
	nop
	st_s	r9,(r2)
	mv_s	#0,r10
	st_s	r10,(r1)
	ld_s	(r6),r10
	ld_s	(r2),r11
	ld_s	(r10),r10
	bra	L9_8007aada
	add	r11,r10
	st_s	r10,(r2)
L9_8007aa9e:
	mv_s	#1,r10
	st_s	r10,(r1)
	ld_s	(r2),r10
	nop
	sub	r8,r10,r29
	st_s	r29,(r2)
	ld_s	(r6),r11
	nop
	add	#20,r11,r10
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	bra	ne,L9_8007aad0
	nop
	add	#8,r11,r10
	ld_s	(r10),r10
	bra	L9_8007aad8
	eor	#$ffffff,r10
	add	r29,r10
L9_8007aad0:
	ld_s	(r11),r11
	nop
	add	r11,r29,r10
L9_8007aad8:
	st_s	r10,(r2)
L9_8007aada:
	cmp	r8,r9
	bra	cc,L9_8007aae6
	nop
	mv_s	#0,r0
	mv_s	#1,r0
L9_8007aae6:
	ld_v	(r31),v7
	nop
	rts
	add	#16,r31
	nop
_start_read:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	sub	#48,r31
{	st_v	v3,(r31)
	sub	#16,r31
}
	st_v	v4,(r31)
	mv_s	#_ResetDriveSeekOrStop,r10
	ld_s	(r10),r10
	nop
	jsr	(r10)
	sub	#16,r30,r16
	mv_s	r0,r28
	ld_s	(r28),r8
	add	#32,r28,r10
	sub	#12,r30,r6
	add	#4,r8,r29
	ld_s	(r29),r11
	ld_s	(r10),r8
	sub	#8,r30,r9
	add	#8,r11
	ld_s	(r11),r11
	nop
	and	#$ffffff,r11,r10
	ld_s	(r8),r11
	nop
	add	r11,r10
	st_s	r10,(r16)
	add	#4,r8,r11
	ld_s	(r29),r10
	nop
	add	#4,r10
	ld_s	(r10),r10
	nop
	st_s	r10,(r6)
	ld_s	(r29),r10
	nop
	add	#12,r10
	ld_s	(r10),r10
	nop
	st_s	r10,(r9)
	ld_s	(r11),r10
	ld_s	(r8),r8
	ld_s	(r6),r6
	nop
	cmp	#0,r6
	bra	le,L9_8007aba4
	nop
	cmp	r10,r6
	bra	hi,L9_8007aba4,nop
	ld_s	(r16),r29
	nop
	cmp	r8,r29
	bra	cs,L9_8007aba4
	add	r29,r6
	cmp	r8,r6
	bra	cs,L9_8007aba4
	add	r8,r10
	cmp	r10,r6
	bra	ls,L9_8007abf2
	mv_s	#_DvdReadTimeout,r10
	sub	#24,r30,r12
L9_8007aba4:
	ld_s	(r28),r8
	nop
	add	#4,r8,r11
	ld_s	(r11),r10
	nop
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	bra	eq,L9_8007abde
	nop
	mv_s	#_DVDcurrent_addr,r10
	ld_s	(r10),r10
	ld_s	(r11),r11
	add	#12,r10,r29
	ld_s	(r11),r11
	add	#4,r10
	ld_s	(r29),r29
	ld_s	(r10),r10
	jsr	(r11)
	mv_s	#$c0000000,r0
	sub	r29,r10,r1
L9_8007abde:
	ld_s	(r28),r28
	nop
	add	#4,r28,r11
	ld_s	(r11),r10
	nop
	add	#20,r10
	st_s	r10,(r11)
	bra	L9_8007acf4,nop
L9_8007abf2:
	ld_s	(r10),r3
	sub	#20,r30,r15
	mv_s	#__AddTimeClient,r11
	ld_s	(r11),r10
	nop
	mv_s	#1000,r1
	jsr	(r10)
	mv_s	#-1,r2
	mv_s	#0,r0
	mv_s	#_Dvd_addr,r28
	ld_s	(r28),r10
	nop
	add	#44,r10,r11
	mv_s	#__DRIVEFreezeCDI,r29
	st_s	r0,(r11)
	add	#48,r10
	ld_s	(r10),r8
	nop
	sub	#1,r8,r11
	st_s	r11,(r10)
	ld_s	(r29),r10
	nop
	jsr	(r10)
	mv_s	#_Dvd_LSNToPSN,r14
	mv_s	#_DVDcurrent_addr,r13
	ld_s	(r28),r10
	ld_s	(r16),r11
	ld_s	(r10),r10
	nop
	mv_s	r15,r1
	jsr	(r14)
	sub	r10,r11,r0
	mv_s	r12,r2
	mv_s	#__MediaMPE_addr,r10
	ld_s	(r10),r10
	ld_s	(r12),r11
	nop
	st_s	r11,(r16)
	ld_s	(r10),r0
	nop
	jsr	__CommSendInfo
	mv_s	#208,r1
	mv_s	r16,r2
	ld_s	(r12),r8
	ld_s	(r13),r29
	and	#$ffffff,r8,r11
	mv_s	#_DVDMedia_addr,r10
	add	#8,r29,r8
	st_s	r11,(r8)
	add	#4,r29
	ld_s	(r10),r10
	nop
	ld_s	(r10),r10
	nop
	add	#4,r10
	ld_s	(r10),r10
	nop
	add	#8,r10
	ld_s	(r10),r10
	nop
	and	#3,<>#2,r10
	or	r10,r11
	st_s	r11,(r8)
	ld_s	(r28),r1
	ld_s	(r16),r16
	ld_s	(r29),r29
	ld_s	(r1),r10
	add	#60,r1,r2
	sub	r10,r16,r0
	add	r29,r0
	jsr	(r14)
	add	#64,r1
	sub	#1,r0
	ld_s	(r13),r13
	ld_s	(r15),r0
	ld_s	(r12),r1
	add	#4,r13,r11
	mv_s	#_Drive_readPSNs,r10
	ld_s	(r10),r10
	ld_s	(r11),r2
	nop
	jsr	(r10),nop
L9_8007acf4:
{	ld_v	(r31),v4
	add	#16,r31
}
{	ld_v	(r31),v3
	add	#48,r31
}
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_Dvd_initDrive:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	sub	#16,r31
{	st_v	v3,(r31)
	sub	#16,r31
}
	st_v	v4,(r31)
	mv_s	#_Dvd_addr,r12
	ld_s	(r12),r29
	nop
	add	#40,r29,r10
	ld_s	(r10),r11
	nop
	cmp	#0,r11
	bra	eq,L9_8007ad60
	nop
	mv_s	#0,r16
	add	#36,r29,r10
	ld_s	(r10),r10
	nop
	cmp	r10,r11
	bra	eq,L9_8007b028
	nop
	mv_s	r16,r0
L9_8007ad60:
	ld_s	(r12),r11
	nop
	mv_s	#0,r6
	add	#4,r11,r29
	st_s	r6,(r11)
	add	#8,r11,r8
	mv_s	#$ffffff,r10
	add	#12,r11,r9
	st_s	r10,(r29)
	st_s	r10,(r8)
	add	#16,r11,r29
	st_s	r6,(r9)
	add	#20,r11,r10
	st_s	r6,(r29)
	add	#24,r11,r8
	st_s	r6,(r10)
	add	#44,r11,r29
	mv_s	#1,r10
	add	#48,r11,r9
	st_s	r10,(r8)
	add	#72,r11
	mv_s	#-1,r28
	st_s	r28,(r29)
	mv_s	#3,r10
	st_s	r10,(r9)
	mv_s	#_DVDMedia_addr,r10
	ld_s	(r10),r29
	nop
	st_s	r29,(r11)
	ld_s	(r29),r11
	nop
	mv_s	#_DvdQueue_addr,r10
	add	#8,r11,r8
	ld_s	(r10),r11
	nop
	st_s	r11,(r8)
	ld_s	(r29),r10
	nop
	st_s	r11,(r10)
	ld_s	(r29),r29
	nop
	add	#4,r29,r10
	mv_s	#_dvdfh_addr,r17
	st_s	r11,(r10)
	ld_s	(r17),r10
	nop
	st_s	r6,(r10)
	add	#4,r10
	st_s	r28,(r10)
	mv_s	#_Drive_idDisk,r10
	ld_s	(r10),r0
	nop
	jsr	(r0),nop
	ld_s	(r12),r12
	cmp	#0,r0
	bra	ne,L9_8007ae16
	add	#16,r12,r10
	st_s	r0,(r10)
	bra	L9_8007b028
	nop
	mv_s	#-1,r0
L9_8007ae16:
	cmp	#3,r0
	bra	ne,L9_8007ae28
	nop
	mv_s	#__TimeElapsed,r15
	mv_s	#4,r16
L9_8007ae28:
	jsr	(r15)
	mv_s	#0,r0
	mv_s	#0,r1
	add	#$1388,r0,r14
	mv_s	#1,r28
L9_8007ae3a:
	mv_s	#__MediaWaiting,r12
	st_s	r28,(r12)
	jsr	__flushcache
	nop
	mv_s	#_buf_addr,r13
	mv_s	#_dvddev_addr,r10
	ld_s	(r10),r0
	ld_s	(r13),r4
	nop
	mv_s	r28,r3
	mv_s	#$40000000,r1
	jsr	__MediaRead
	mv_s	#$2f200,r2
	mv_s	#__spinwait,r5
L9_8007ae7a:
	ld_s	(r12),r10
	nop
	cmp	#0,r10
	bra	gt,L9_8007ae7a,nop
	ld_s	(r12),r10
	nop
	cmp	#0,r10
	bra	eq,L9_8007aea0,nop
	jsr	(r15)
	mv_s	#0,r0
	mv_s	#0,r1
	cmp	r14,r0
	bra	ls,L9_8007ae3a
	nop
	mv_s	#1,r28
L9_8007aea0:
	ld_s	(r12),r10
	nop
	cmp	#0,r10
	bra	ne,L9_8007b028
	nop
	mv_s	#-1,r0
	ld_s	(r13),r8
	nop
	add	#1,r8,r10
	ld_b	(r10),r10
	nop
	lsr	#28,r10
	cmp	#0,r10
	bra	eq,L9_8007aed4
	nop
	mv_s	#_Dvd_addr,r10
	ld_s	(r10),r10
	bra	L9_8007aede
	add	#12,r10,r11
	mv_s	#8,r10
L9_8007aed4:
	ld_s	(r10),r10
	nop
	add	#12,r10,r11
	mv_s	#12,r10
L9_8007aede:
	st_s	r10,(r11)
	ld_s	(r13),r8
	nop
	add	#6,r8,r11
	mv_s	#_Dvd_addr,r12
	ld_b	(r11),r29
	add	#5,r8,r10
	ld_b	(r10),r10
	ld_s	(r12),r9
	add	#7,r8,r11
	ld_b	(r11),r11
	lsr	#16,r29
	lsr	#8,r10
	or	r29,r10
	lsr	#24,r11
	or	r11,r10
	st_s	r10,(r9)
	add	#10,r8,r11
	ld_b	(r11),r29
	add	#9,r8,r10
	ld_b	(r10),r10
	add	#4,r9,r6
	add	#11,r8,r11
	ld_b	(r11),r11
	lsr	#16,r29
	lsr	#8,r10
	or	r29,r10
	lsr	#24,r11
	or	r11,r10
	st_s	r10,(r6)
	add	#14,r8,r11
	ld_b	(r11),r29
	add	#13,r8,r10
	ld_b	(r10),r10
	add	#8,r9,r7
	add	#15,r8,r11
	ld_b	(r11),r11
	lsr	#8,r10
	lsr	#16,r29
	or	r29,r10
	lsr	#24,r11
	or	r11,r10
	st_s	r10,(r7)
	add	#2,r8
	ld_b	(r8),r10
	nop
	asr	#24,r10
	and	#1,<>#-4,r10
	cmp	#0,r10
	bra	eq,L9_8007af80
	add	#20,r9,r11
	mv_s	#0,r10
	bra	L9_8007af92
	st_s	r10,(r11)
	or	#1,r16,r16
L9_8007af80:
	mv_s	#1,r10
	st_s	r10,(r11)
	ld_s	(r6),r10
	nop
	st_s	r10,(r7)
	ld_s	(r6),r10
	nop
	asl	#1,r10
	st_s	r10,(r6)
L9_8007af92:
	ld_s	(r12),r11
	nop
	ld_s	(r11),r10
	nop
	cmp	#0,r10
	bra	eq,L9_8007ae28
	nop
	mv_s	#__TimeElapsed,r15
	add	#4,r11,r10
	ld_s	(r10),r0
	nop
	cmp	#0,r0
	bra	eq,L9_8007ae28
	add	#8,r11,r10
	mv_s	#_Drive_setends,r11
	ld_s	(r11),r11
	ld_s	(r10),r1
	nop
	jsr	(r11),nop
	mv_s	#$80006350,r0
L9_8007afd0:
	jsr	(r0),nop
	mv_s	r0,r28
	cmp	#0,r28
	bra	ne,L9_8007afd0
	nop
	mv_s	#$80006350,r0
	jsr	__DRIVESetDiskMode
	nop
	mv_s	r16,r0
	ld_s	(r12),r11
	ld_s	(r17),r29
	ld_s	(r11),r10
	add	#4,r11,r8
	add	#4,r29,r9
	st_s	r10,(r29)
	ld_s	(r8),r8
	add	#36,r11,r29
	add	#40,r11
	sub	r10,r8,r10
	mv_s	r28,r0
	add	#1,r10
	st_s	r10,(r9)
	ld_s	(r29),r8
	nop
	add	#1,r8,r10
	st_s	r10,(r29)
	st_s	r10,(r11)
L9_8007b028:
{	ld_v	(r31),v4
	add	#16,r31
}
{	ld_v	(r31),v3
	add	#16,r31
}
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_patch_ControllerPollRate:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	mv_s	#_req_cb_addr,r9
	and	#31,r0,r29
	ld_s	(r9),r10
	asl	#16,r29
	bits	#6,>>#5,r0
	ld_s	(r10),r8
	nop
	and	#$ffe0ff80,r8,r11
	st_s	r11,(r10)
	ld_s	(r9),r11
	nop
	ld_s	(r11),r8
	nop
	or	r29,r8,r10
	st_s	r10,(r11)
	ld_s	(r9),r11
	nop
	ld_s	(r11),r9
	nop
	or	r0,r9,r10
	mv_s	#_err_cb_addr,r8
	st_s	r10,(r11)
	ld_s	(r8),r11
	nop
	ld_s	(r11),r9
	nop
	and	#$ffe0ff80,r9,r10
	st_s	r10,(r11)
	ld_s	(r8),r10
	nop
	ld_s	(r10),r11
	nop
	or	r11,r29
	st_s	r29,(r10)
	ld_s	(r8),r10
	nop
	ld_s	(r10),r29
	jsr	__flushcache
	or	r29,r0
	st_s	r0,(r10)
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_patch_pot_empty_cb:
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	ld_v	(r31),v7
	nop
	rts
	add	#16,r31
	nop
_patch_pot_delay_cb:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	mv_s	r1,r4
	ld_s	(r4),r11
	nop
	sub	#6,r11,r10
	ld_s	(r10),r10
	nop
	and	#$ff0,r10,r0
	cmp	#0,r0
	bra	eq,L9_8007b156
	add	#4,r4,r10
	mv_s	r4,r8
	ld_s	(r10),r11
	add	#28,r4,r10
	ld_s	(r11),r6
	ld_s	(r10),r10
	nop
	add	#2,r10,r0
	mv_s	#52,r1
	add	#4,r11,r10
	mv_s	#1,r2
	ld_s	(r10),r5
	nop
	mv_s	#0,r3
	mv_s	#$80006258,r10
	jsr	(r10)
	mv_s	#0,r4
	mv_s	#_patch_pot_empty_cb,r7
	bra	L9_8007b176,nop
L9_8007b156:
	ld_s	(r10),r10
	nop
	add	#4,r10,r11
	ld_s	(r10),r2
	ld_s	(r11),r1
	nop
	mv_s	#$80006240,r10
	jsr	(r10)
	nop
	mv_s	#_patch_pot_delay_cb,r3
L9_8007b176:
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_i2cdata:
	.dc.b	0,0
_createDMAregs:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	sub	#16,r31
{	st_v	v3,(r31)
	sub	#16,r31
}
{	st_v	v4,(r31)
	sub	#16,r31
}
{	st_v	v5,(r31)
	sub	#16,r31
}
	st_v	v6,(r31)
	mv_s	r3,r16
	add	#28,r16,r11
	ld_s	(r16),r10
	ld_s	(r11),r20
	add	#32,r16,r25
	ld_s	(r25),r14
	add	#24,r16,r11
	mv_s	r10,r22
	mv_s	r10,r18
	bits	#0,>>#11,r22
	bits	#7,>>#16,r10
	mv_s	#0,r24
	ld_s	(r11),r13
	asl	#3,r10,r15
	bits	#3,>>#4,r18
	mv_s	r20,r26
	mv_s	r0,r28
	mv_s	r1,r12
	cmp	#0,r18
	bra	ne,L9_8007b1f8
	mv_s	r2,r17
	mv_s	r24,r27
	lsr	#31,r14,r11
	mv_s	#7,r29
	bra	L9_8007b232
	lsr	#31,r13,r10
	mv_s	#1,r24
L9_8007b1f8:
	cmp	#1,r18
	bra	ne,L9_8007b222
	nop
	cmp	#3,r18
	cmp	#0,r14
	bra	ge,L9_8007b20c
	asr	#5,r15
	mv_s	r14,r10
	add	#3,r14,r10
L9_8007b20c:
	cmp	#0,r13
	bra	ge,L9_8007b21a
	asr	#2,r10,r14
	mv_s	r13,r10
	add	#3,r13,r10
L9_8007b21a:
	bra	L9_8007b270
	asr	#2,r10,r13
	mv_s	#7,r29
L9_8007b222:
	bra	ne,L9_8007b242
	nop
	cmp	#2,r18
	lsr	#31,r14,r11
	mv_s	#7,r29
	lsr	#31,r13,r10
L9_8007b232:
	add	r14,r11
	add	r13,r10
	asr	#1,r11,r14
	bra	L9_8007b270
	asr	#1,r10,r13
	asr	#4,r15
L9_8007b242:
	bra	eq,L9_8007b254
	nop
	cmp	#5,r18
	bra	eq,L9_8007b254
	nop
	cmp	#7,r18
	bra	le,L9_8007b26e
	nop
	mv_s	#3,r29
L9_8007b254:
	add	#40,r16,r10
	mv_s	#7,r29
	ld_s	(r10),r10
	asr	#3,r15
	bits	#7,>>#8,r10
	bra	L9_8007b270
	neg	r10
	lsr	#31,r10,r27
L9_8007b26e:
	asr	#2,r15
L9_8007b270:
	cmp	#0,r22
	bra	eq,L9_8007b280
	nop
	asl	#1,r29,r10
	or	#1,r10,r29
	asr	#1,r15
L9_8007b280:
	add	#36,r16,r23
	mv_s	#1,r19
	ld_s	(r23),r0
	add	#20,r16,r21
	eor	#-1,r29
	ld_s	(r21),r1
	nop
	jsr	_udiv_local
	and	r29,r13
	asl	#15,r0
	mv_s	r0,r8
	cmp	#$7fff,r8
	bra	le,L9_8007b2c4,nop
L9_8007b2ae:
	lsr	#31,r8,r10
	add	r8,r10
	asr	#1,r10,r8
	cmp	#$7fff,r8
	bra	gt,L9_8007b2ae
	nop
	asl	#1,r19
L9_8007b2c4:
	cmp	#1,r19
	bra	ne,L9_8007b2e0
	mv_s	#$2000,r9
	mv_s	r9,r2
	lsr	#31,r8,r10
	mv_s	#0,r2
	add	r8,r10
	asr	#1,r10,r9
L9_8007b2e0:
	add	#40,r16,r10
	mv_s	#0,r7
	ld_s	(r10),r29
	lsr	#31,r19,r10
	mv_s	r29,r11
	add	r19,r10
	mv_s	r7,r4
	add	r10,>>#1,r20
	bits	#7,>>#8,r11
	cmp	#2,r11
	bra	ne,L9_8007b30c
	mv_s	r7,r5
	mv_s	#3,r6
	bra	L9_8007b328
	mv_s	#1,r6
	mv_s	r6,r4
L9_8007b30c:
	bits	#7,>>#8,r29
	cmp	#4,r29
	bra	ne,L9_8007b334
	or	#$b000000,r14,r10
	or	r10,r17,r0
	mv_s	r6,r4
	mv_s	#2,r7
	mv_s	#1,r5
	mv_s	#0,r6
L9_8007b328:
	or	#$b000000,r14,r10
	or	r10,r17,r0
L9_8007b334:
	asl	#12,r13,r10
	or	r0,r10
	st_s	r10,(r28)
	st_s	r10,(r12)
	ld_s	(r21),r1
	nop
	cmp	#480,r1
	bra	le,L9_8007b350
	add	#4,r28
	add	#4,r12
	mv_s	#480,r1
L9_8007b350:
	lsr	#31,r1,r10
	mv_s	#$c000000,r29
	add	r1,r10
	asr	#1,r10
	or	#5,<>#7,r10
	or	r10,r17,r0
	asl	#12,r26,r10
	or	r0,r10
	st_s	r10,(r28)
	asl	#12,r20,r11
	or	r0,r11
	or	r29,r2,r10
	st_s	r11,(r12)
	or	r17,r10
	add	#4,r28
	st_s	r10,(r28)
	or	r9,r29
	or	#$d000000,r8,r10
	add	#4,r12
	or	r17,r29
	st_s	r29,(r12)
	or	r10,r17,r0
	add	#4,r28
	st_s	r0,(r28)
	add	#4,r12
	st_s	r0,(r12)
	add	#4,r16,r3
	ld_s	(r3),r10
	add	#4,r28
	add	#4,r12
	asr	#7,r10
	or	r10,r17,r0
	st_s	r0,(r28)
	st_s	r0,(r12)
	cmp	#0,r24
	bra	eq,L9_8007b3d8
	add	#4,r28
	add	#4,r12
	ld_s	(r25),r10
	ld_s	(r23),r11
	ld_s	(r3),r3
	mul	r11,r10,>>acshift,r10
	nop
	add	r3,r10
	asr	#7,r10
	or	#1,<>#7,r10
	or	r10,r17,r0
	bra	L9_8007b3e2
	st_s	r0,(r28)
	st_s	r0,(r12)
L9_8007b3d8:
	mv_s	#$50000000,r10
	st_s	r10,(r28)
	st_s	r10,(r12)
L9_8007b3e2:
	add	#4,r28
	add	#4,r12
	or	#$80f0000,r15,r10
	asl	#14,r4,r11
	or	r17,r10
	or	r11,r10
	asl	#12,r7,r11
	or	r11,r10,r0
	st_s	r0,(r28)
	st_s	r0,(r12)
	cmp	#0,r24
	bra	eq,L9_8007b44a
	add	#4,r28
	add	#4,r12
	asl	#20,r19,r10
	mv_s	#8,r29
	or	#$9000105,r10,r10
	asl	#16,r5,r11
	or	r17,r10
	or	r11,r10
	asl	#11,r6,r11
	or	r11,r10
	or	#$28000,r10,r0
	or	#96,r0,r10
	st_s	r10,(r28)
	bra	L9_8007b482
	or	#32,r0,r10
	st_s	r10,(r12)
L9_8007b44a:
	asl	#20,r19,r10
	mv_s	#8,r29
	or	#$9008007,r10,r10
	asl	#16,r5,r11
	or	r17,r10
	or	r11,r10
	asl	#14,r22,r11
	or	r11,r10
	asl	#7,r18,r11
	or	r11,r10
	asl	#11,r6,r11
	or	r11,r10
	asl	#18,r27,r11
	or	r11,r10,r0
	or	#1,<>#15,r0
	st_s	r0,(r28)
	st_s	r0,(r12)
L9_8007b482:
	mv_s	r29,r0
{	ld_v	(r31),v6
	add	#16,r31
}
{	ld_v	(r31),v5
	add	#16,r31
}
{	ld_v	(r31),v4
	add	#16,r31
}
{	ld_v	(r31),v3
	add	#16,r31
}
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
	add	r0,r0
__cdi_cb:
	.dc.s	0
_DVDcurrent_addr:
	.dc.s	0
_buf_addr:
	.dc.s	0
_DvdQueue_addr:
	.dc.s	0
_Dvd_addr:
	.dc.s	0
_DVDMedia_addr:
	.dc.s	0
_dvdfh_addr:
	.dc.s	0
_dvddev_addr:
	.dc.s	0
__MediaMPE_addr:
	.dc.s	0
_gState_addr:
	.dc.s	0
_DvdReadTimeout:
	.dc.s	0
__AddTimeClient:
	.dc.s	0
__DRIVEFreezeCDI:
	.dc.s	0
_Drive_readPSNs:
	.dc.s	0
___AddCommClient:
	.dc.s	0
_init_dvd:
	.dc.s	0
_Drive_idDisk:
	.dc.s	0
_ResetDriveSeekOrStop:
	.dc.s	0
_Drive_setends:
	.dc.s	0
_pot_delay_cb_addr:
	.dc.s	0
_req_cb_addr:
	.dc.s	0
_err_cb_addr:
	.dc.s	0
_i2cbuf:
	.dc.s	0,0,0,0
