; crt0.s: the start-up code every program begins with (crt0.o), with the
; patches it applies to the player's BIOS, HAL and presentation engine.
; Written from SDK release 2's objects with tools/nuon-asmsrc.py: VM Labs
; built them from crtcore.s (the start-up), patch.s (the patch code and
; the PATCH table of byte sequences checked in each BIOS version and what
; replaces them) and c_patches.c (patches in C, here as their compiled
; code: the patches section from __DRIVEGetStatus on, and the text from
; ___init_dvd_patch on). Their versions are in the strings below.
;
; One source makes all four start-up objects, as VM Labs' did:
;   crt0.o     llama -fcoff -nologo -c -g crt0.s
;   gcrt0.o    ... -DPROFILE                  (with gprof profiling)
;   crt0p.o    ... -DNO_PATCHES               (without the BIOS patches)
;   gcrt0p.o   ... -DNO_PATCHES -DPROFILE
; The code that runs from MPE local memory rather than the cache (the
; patches) is between .nocache and .cache, and some of it is written as the
; original's words where the llama we have encodes it differently (a
; comment gives the instruction).

HIGH_STACK = 1
ROM_BIOS = 1
	.ifdef	NO_PATCHES
DO_PATCHES = 0
	.else
DO_PATCHES = 1
	.endif
	.ifdef	PROFILE
GCRT = 1
	.endif
stack_top = $80600000

	.if	DO_PATCHES
	.import	_PATCH_start
	.endif
	.if	!defined(GCRT)
	.import	__BiosExit
	.endif
	.if	DO_PATCHES
	.import	__BiosGetInfo
	.import	__CacheConfig
	.import	__CommSend
	.import	__CommSendInfo
	.endif
	.import	__ControllerInitialize
	.if	DO_PATCHES
	.import	__DCacheFlush
	.import	__DMALinear
	.endif
	.if	defined(GCRT) && DO_PATCHES
	.import	__IntSetVector
	.endif
	.if	DO_PATCHES
	.import	__MediaInitMPE
	.import	__MediaRead
	.import	__MediaShutdownMPE
	.import	__MediaWaiting
	.import	__PatchJumptable
	.import	__TimeElapsed
	.endif
	.if	defined(GCRT)
	.import	__TimerInit
	.endif
	.import	___argc
	.import	___argv
	.if	defined(GCRT)
	.import	___do_profiling
	.import	__mcleanup
	.endif
	.if	DO_PATCHES
	.import	__spinwait
	.endif
	.import	__stack_top
	.if	defined(GCRT)
	.import	_atexit
	.endif
	.import	_bss_size
	.import	_bss_start
	.import	_comm_size
	.import	_comm_start
	.if	defined(GCRT)
	.import	_exit
	.endif
	.import	_main
	.if	defined(GCRT)
	.import	_moncontrol
	.import	_monstartup
	.endif
	.if	DO_PATCHES
	.import	_patches_rta
	.import	_patches_size
	.import	_patches_start
	.endif
	.if	defined(GCRT) && DO_PATCHES
	.import	_text_size
	.import	_text_start
	.endif
	.if	DO_PATCHES
	.import	new_mpeXi_length
	.import	new_mpeXjump_length
	.import	orig61_mpeXi_length
	.import	orig_mpeXi_length
	.import	orig_mpeXjump_length
	.endif
	.export	__start
	.export	__Controller
	.if	DO_PATCHES
	.export	__patches_applied
	.endif
	.export	___CTOR_LIST__
	.export	___DTOR_LIST__
	.export	___EH_FRAME_BEGIN__
	.if	DO_PATCHES
	.export	__patch_version
	.export	___init_dvd_patch
	.export	__VidNotchFilter
	.export	___init_video_patch
	.export	__new__DMALinear
	.endif
	.export	__crt_version

	.if	DO_PATCHES
POLL_RATE_PATCH = 1
DUAL_LAYER_PATCH = 1
rc1_bug_size = $16
	.endif

	.segment	text

__start:
	mv_s	#__stack_top,r31
	ld_s	(r31),r31
	nop
	mv_s	#0,r30
	st_s	#0,acshift
	mv_s	#_bss_start,r0
	mv_s	#_bss_size,r1
	sub_sv	v1,v1
	cmp	#0,r1
loop:
	bra	le,clear,nop
	bra	loop
{	st_v	v1,(r0)
	add	#16,r0
}
	sub	#16,r1
clear:
	mv_s	#_comm_start,r0
	mv_s	#_comm_size,r1
{	mv_s	#0,r4
	sub	r5,r5
}
{	mv_s	#0,r6
	sub	r7,r7
}
	cmp	#0,r1
loop2:
	bra	le,clear2,nop
	bra	loop2
{	st_v	v1,(r0)
	add	#16,r0
}
	sub	#16,r1
clear2:
	.if	DO_PATCHES
	jsr	__BiosGetInfo
	mv_s	#0,r0
	nop
	mv_s	#0,r24
{	ld_s	(r0),r1
	add	#4,r0
}
{	ld_s	(r0),r2
	add	#12,r0
}
	ld_s	(r0),r0
	nop
	mv_s	#_PATCH_start,r3
	st_s	#136,intctl
`L1_78:
	ld_v	(r3),v1
	add	#16,r3
	or	r4,r5,r8
	bra	eq,`L1_112,nop
	cmp	r1,r4
	bra	ne,`L1_78,nop
	cmp	#-1,r5
	bra	eq,`L1_9e,nop
	cmp	r2,r5
	bra	ne,`L1_78,nop
`L1_9e:
	mv_s	#0,r11
`L1_a0:
	cmp	#0,r11
	bra	ne,`L1_e8,nop
	ld_v	(r6),v2
	add	#16,r6
	cmp	#0,r8
	bra	eq,`L1_e8,nop
`L1_b2:
	cmp	#0,r9
	bra	eq,`L1_a0,nop
{	ld_s	(r8),r12
	add	#4,r8
}
	ld_s	(r10),r13
	add	#4,r10
	cmp	r12,r13
	bra	eq,`L1_b2
	sub	#1,r9
	nop
`L1_c8:
	cmp	#0,r11
	bra	ne,`L1_d8,nop
	ld_v	(r6),v2
	add	#16,r6
	bra	`L1_c8,nop
`L1_d8:
	ld_v	(r7),v2
	add	#16,r7
	cmp	#0,r11
	bra	eq,`L1_d8,nop
	bra	`L1_9e,nop
`L1_e8:
	mv_s	#0,r11
`L1_ea:
	cmp	#0,r11
	bra	ne,`L1_e8,nop
	ld_v	(r7),v2
	add	#16,r7
	cmp	#0,r8
	bra	eq,`L1_112,nop
`L1_fc:
	cmp	#0,r9
	bra	eq,`L1_ea,nop
	ld_s	(r10),r12
	add	#4,r10
	st_s	r12,(r8)
	add	#1,r24
	bra	`L1_fc
	add	#4,r8
	sub	#1,r9
`L1_112:
	mv_s	#__patches_applied,r0
	st_s	r24,(r0)
	cmp	#0,r24
	bra	eq,`L1_140,nop
	mv_s	#_patches_start,r0
	mv_s	#_patches_rta,r1
	mv_s	#_patches_size,r2
`L1_132:
	ld_s	(r0),r4
	add	#4,r0
	sub	#4,r2
	cmp	#0,r2
	bra	ne,`L1_132
	st_s	r4,(r1)
	add	#4,r1
`L1_140:
	ld_s	icachectl,r1
	ld_s	dcachectl,r0
	jsr	__CacheConfig
	and	#$fff,r1,r1
	and	#$fff,r0,r0
	st_s	#68,intctl
	.endif
	jsr	__ControllerInitialize,nop
	mv_s	#__Controller,r1
	st_s	r0,(r1)
	.if	defined(GCRT)
	jsr	_monstartup
	mv_s	#_text_start,r0
	add	#_text_size,r0,r1
	jsr	__IntSetVector
	mv_s	#16,r0
	mv_s	#___profiler_interrupt,r1
	jsr	__TimerInit
	mv_s	#2,r0
	mv_s	#1000,r1
atexit:
	jsr	_atexit
	mv_s	#cleanup,r0
	nop
	.endif
main:
	mv_s	#_main,r2
	mv_s	#___argv,r1
	mv_s	#___argc,r0
	ld_s	(r0),r0
	jsr	(r2),nop
	.if	defined(GCRT)
	jsr	cleanup,nop
	mv_s	#_exit,r2
	.endif
	.if	!defined(GCRT)
	mv_s	#__BiosExit,r2
	.endif
	jsr	(r2)
	.if	defined(GCRT)
	nop
	nop
cleanup:
	push	v0,rz
	mv_s	#_moncontrol,r2
	mv_s	#0,r0
	jsr	(r2),nop
	mv_s	#__mcleanup,r2
	jsr	(r2),nop
	pop	v0,rz
	nop
	rts
	nop
	nop
___profiler_interrupt:
	push	v0,rz
	st_s	#$10000,intclr
	ld_s	rzi1,r0
	jsr	___do_profiling,nop
	pop	v0,rz
	nop
	rts
	.endif
	nop
	nop
	.if	!DO_PATCHES
	eor	r19,r20
	.endif
	.if	DO_PATCHES
fix_odma:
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
	cmp	#$10000,r1
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_274,nop
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_1d4,nop
	.endif
	.if	DO_PATCHES
	cmp	#$10002,r1
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_274,nop
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_1d4,nop
	.endif
	.if	DO_PATCHES
	cmp	#$10003,r1
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_298,nop
`L1_274:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_1f8,nop
`L1_1d4:
	.endif
	.if	DO_PATCHES
	mv_s	#__patches_applied,r0
	ld_s	(r0),r1
	nop
	cmp	#0,r1
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_298,nop
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_1f8,nop
	.endif
	.if	DO_PATCHES
	jsr	__PatchJumptable
	mv_s	#__DMALinear,r0
	mv_s	#__new__DMALinear,r1
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_298:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_1f8:
	.endif
	.if	DO_PATCHES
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
	mv_s	#__patches_applied,r10
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_f14
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_e74
	.endif
	.if	DO_PATCHES
	nop
	sub	#4,r30,r8
	ld_s	(r0),r11
	nop
	lsr	#16,r11,r27
	cmp	#1,r27
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_f04
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_e64
	.endif
	.if	DO_PATCHES
	mv_s	r27,r10
	st_s	r10,(r8)
	mv_s	r11,r10
	bits	#15,>>#0,r10
	cmp	#0,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_848
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_7a8
	.endif
	.if	DO_PATCHES
	mv_s	r11,r10
	bits	#15,>>#0,r10
	add	#4,r0,r10
	ld_s	(r10),r10
	nop
	lsr	#16,r10,r0
	cmp	#34,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_496
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_3f6
	.endif
	.if	DO_PATCHES
	nop
	cmp	#34,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	gt,`L1_34a
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	gt,`L1_2aa
	.endif
	.if	DO_PATCHES
	nop
	cmp	#37,r0
	cmp	#31,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_36a
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_2ca
	.endif
	.if	DO_PATCHES
	mv_s	#$807625d0,r28
	mv_s	#_DVDcurrent_addr,r29
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f14,nop
`L1_34a:
	bra	eq,`L1_5b6
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e74,nop
`L1_2aa:
	bra	eq,`L1_516
	.endif
	.if	DO_PATCHES
	nop
	cmp	#41,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_708
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_668
	.endif
	.if	DO_PATCHES
	mv_s	#$807625e0,r29
	mv_s	#_DVDcurrent_addr,r27
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f14,nop
`L1_36a:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e74,nop
`L1_2ca:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$8078c30c,r28
	mv_s	#_DvdDriverIsInstalled_addr,r29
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_6f4
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_654
	.endif
	.if	DO_PATCHES
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076e414,r11
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_496:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_3f6:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$8078c30c,r29
	mv_s	#_DvdDriverIsInstalled_addr,r27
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_814
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_774
	.endif
	.if	DO_PATCHES
	mv_s	#__DRIVEFreezeCDI,r5
	mv_s	#$80777b92,r6
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_5b6:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_516:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$8078c30c,r27
	mv_s	#_DvdDriverIsInstalled_addr,r29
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_6f4:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_654:
	.endif
	.if	DO_PATCHES
	mv_s	#$8076521c,r10
	st_s	r11,(r9)
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f04
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e64
	.endif
	.if	DO_PATCHES
	mv_s	#_pot_delay_cb_addr,r8
	st_s	r10,(r8)
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_708:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_668:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$8078c30c,r29
	mv_s	#_DvdDriverIsInstalled_addr,r27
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_814:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_774:
	.endif
	.if	DO_PATCHES
	st_s	r6,(r5)
	mv_s	#_req_cb_addr,r7
	mv_s	#$8076e2e8,r8
	st_s	r8,(r7)
	mv_s	#_err_cb_addr,r9
	mv_s	#$8076e4b4,r11
	mv_s	#$8076521c,r10
	st_s	r11,(r9)
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f04
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e64
	.endif
	.if	DO_PATCHES
	mv_s	#_pot_delay_cb_addr,r28
	st_s	r10,(r28)
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_848:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_7a8:
	.endif
	.if	DO_PATCHES
	cmp	#2,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_dec
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_d4c
	.endif
	.if	DO_PATCHES
	mv_s	r11,r10
	bits	#15,>>#0,r10
	mv_s	#$80006388,r10
	add	#4,r0,r29
	mv_s	#__DRIVEFreezeCDI,r11
	st_s	r10,(r11)
	ld_s	(r29),r10
	nop
	lsr	#16,r10,r0
	cmp	#57,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_9cc
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_92c
	.endif
	.if	DO_PATCHES
	nop
	cmp	#57,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	gt,`L1_89c
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	gt,`L1_7fc
	.endif
	.if	DO_PATCHES
	nop
	cmp	#59,r0
	cmp	#52,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_8ba
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_81a
	.endif
	.if	DO_PATCHES
	mv_s	#$80782430,r29
	mv_s	#_DVDcurrent_addr,r27
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f14,nop
`L1_89c:
	bra	eq,`L1_af6
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e74,nop
`L1_7fc:
	bra	eq,`L1_a56
	.endif
	.if	DO_PATCHES
	nop
	cmp	#61,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_c58
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_bb8
	.endif
	.if	DO_PATCHES
	mv_s	#$80782430,r27
	mv_s	#_DVDcurrent_addr,r29
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f14,nop
`L1_8ba:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e74,nop
`L1_81a:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$80782250,r29
	mv_s	#_DvdDriverIsInstalled_addr,r27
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_c14
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_b74
	.endif
	.if	DO_PATCHES
	mv_s	#_Drive_setends,r3
	mv_s	#$80796036,r4
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_9cc:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_92c:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$80782250,r27
	mv_s	#_DvdDriverIsInstalled_addr,r29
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_d74
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_cd4
	.endif
	.if	DO_PATCHES
	mv_s	#_gState_addr,r5
	mv_s	#$80772b4c,r6
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_af6:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_a56:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$80782250,r29
	mv_s	#_DvdDriverIsInstalled_addr,r27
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_c14:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_b74:
	.endif
	.if	DO_PATCHES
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_da8
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_d08
	.endif
	.if	DO_PATCHES
	mv_s	#_pot_delay_cb_addr,r28
	st_s	r10,(r28)
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_c58:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_bb8:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$80782250,r27
	mv_s	#_DvdDriverIsInstalled_addr,r29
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_d74:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_cd4:
	.endif
	.if	DO_PATCHES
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_da8:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_d08:
	.endif
	.if	DO_PATCHES
	mv_s	#_Dvd_addr,r10
	ld_s	(r10),r10
	nop
	add	#40,r10,r11
	jsr	_Dvd_initDrive
	mv_s	#0,r10
	st_s	r10,(r11)
	sub	#4,r30,r10
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_f04,nop
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_e64,nop
	.endif
	.if	DO_PATCHES
	jsr	_Controller_patch,nop
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f04,nop
`L1_dec:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e64,nop
`L1_d4c:
	.endif
	.if	DO_PATCHES
	cmp	#3,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_f04
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_e64
	.endif
	.if	DO_PATCHES
	mv_s	#$80006388,r10
	add	#4,r0,r29
	mv_s	#__DRIVEFreezeCDI,r11
	st_s	r10,(r11)
	ld_s	(r29),r10
	nop
	lsr	#16,r10
	cmp	#16,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_e94
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_df4
	.endif
	.if	DO_PATCHES
	mv_s	#_DVDcurrent_addr,r13
	mv_s	#$80782050,r28
	mv_s	#$80782120,r28
	st_s	r28,(r13)
	mv_s	#_DVDMedia_addr,r12
	mv_s	#$80782134,r0
	st_s	r0,(r12)
	mv_s	#_Dvd_addr,r1
	mv_s	#$80781ef4,r2
	st_s	r2,(r1)
	mv_s	#_DvdDriverIsInstalled_addr,r3
	mv_s	#$80781f40,r4
	st_s	r4,(r3)
	mv_s	#__MediaMPE_addr,r5
	mv_s	#$807b7c34,r6
	st_s	r6,(r5)
	mv_s	#_ResetDriveSeekOrStop,r7
	mv_s	#$80795464,r8
	st_s	r8,(r7)
	mv_s	#__AddTimeClient,r9
	mv_s	#$807906c0,r11
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_f00
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_e60
	.endif
	.if	DO_PATCHES
	mv_s	#_Drive_readPSNs,r29
	mv_s	#$8079596e,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_e94:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_df4:
	.endif
	.if	DO_PATCHES
	st_s	r28,(r13)
	mv_s	#_DVDMedia_addr,r12
	mv_s	#$80782064,r0
	st_s	r0,(r12)
	mv_s	#_Dvd_addr,r1
	mv_s	#$80781e24,r2
	st_s	r2,(r1)
	mv_s	#_DvdDriverIsInstalled_addr,r3
	mv_s	#$80781e70,r4
	st_s	r4,(r3)
	mv_s	#__MediaMPE_addr,r5
	mv_s	#$807b84e0,r6
	st_s	r6,(r5)
	mv_s	#_ResetDriveSeekOrStop,r7
	mv_s	#$807965d8,r8
	st_s	r8,(r7)
	mv_s	#__AddTimeClient,r9
	mv_s	#$807912c0,r11
	mv_s	#_Drive_readPSNs,r29
	mv_s	#$80796afe,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_f00:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_e60:
	.endif
	.if	DO_PATCHES
	st_s	r11,(r9)
	st_s	r10,(r29)
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_f04:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_e64:
	.endif
	.if	DO_PATCHES
	jsr	__MediaShutdownMPE,nop
	jsr	__MediaInitMPE,nop
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_f14:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_e74:
	.endif
	.if	DO_PATCHES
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
	mv_s	#$80000490,r0
	mv_s	#_patch_ControllerPollRate,r1
	cmp	#$4610003e,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_f7a,nop
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_eda,nop
	.endif
	.if	DO_PATCHES
	jsr	(r28)
	mv_s	r0,r1
	mv_s	#$80000490,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_fc6,nop
`L1_f7a:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_f26,nop
`L1_eda:
	.endif
	.if	DO_PATCHES
	mv_s	#_pot_delay_cb_addr,r0
	ld_s	(r0),r8
	nop
	and	#3,r8,r10
	cmp	#0,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_fb6
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_f16
	.endif
	.if	DO_PATCHES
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
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_fb6:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_f16:
	.endif
	.if	DO_PATCHES
	ld_s	(r0),r0
	nop
	jsr	(r28)
	nop
	mv_s	#_patch_pot_delay_cb,r1
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_fc6:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_f26:
	.endif
	.if	DO_PATCHES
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
	sub	#16,r31
	jsr	__BiosGetInfo
	nop
	mv_s	r0,r28
	ld_s	(r0),r0
	nop
	lsr	#16,r0,r10
	cmp	#1,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_10aa
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_100a
	.endif
	.if	DO_PATCHES
	mv_s	r0,r11
	bits	#15,>>#0,r11
	cmp	#0,r11
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_1044
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_fa4
	.endif
	.if	DO_PATCHES
	mv_s	#$388015f,r10
	sub	#16,r30,r1
	st_s	r10,(r1)
	sub	#12,r30,r29
	cmp	#0,r28
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_1028
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_f88
	.endif
	.if	DO_PATCHES
	mv_s	#$4330000,r10
	st_s	r10,(r29)
	mv_s	#$4b30000,r10
	st_s	r10,(r29)
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_1028:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_f88:
	.endif
	.if	DO_PATCHES
	sub	#8,r30,r10
	mv_s	#75,r0
	st_s	r11,(r10)
	jsr	__CommSend
	sub	#4,r30,r10
	st_s	r11,(r10)
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_10e2,nop
`L1_1044:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_1042,nop
`L1_fa4:
	.endif
	.if	DO_PATCHES
	mv_s	r0,r10
	bits	#15,>>#0,r10
	cmp	#2,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_10aa
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_100a
	.endif
	.if	DO_PATCHES
	nop
	mv_s	#__patches_applied,r10
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_10e2
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_1042
	.endif
	.if	DO_PATCHES
	nop
	cmp	#0,r28
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	eq,`L1_107e
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	eq,`L1_fde
	.endif
	.if	DO_PATCHES
	nop
	mv_s	#_i2cdata,r11
	ld_s	(r11),r29
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_108e
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_fee
	.endif
	.if	DO_PATCHES
	and	#$ff00ffff,r29,r10
	or	#13,<>#13,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_107e:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_fde:
	.endif
	.if	DO_PATCHES
	ld_s	(r11),r29
	nop
	and	#$ff00ffff,r29,r10
	or	#7,<>#12,r10
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_108e:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_fee:
	.endif
	.if	DO_PATCHES
	st_s	r10,(r11)
	mv_s	#$800061a8,r10
	mv_s	#_i2cdata,r0
	jsr	(r10)
	mv_s	#2,r1
	mv_s	#212,r2
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_10e2,nop
`L1_10aa:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_1042,nop
`L1_100a:
	.endif
	.if	DO_PATCHES
	cmp	#0,r28
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	ne,`L1_10c4
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	ne,`L1_1024
	.endif
	.if	DO_PATCHES
	nop
	cmp	#1,r28
	mv_s	#$80000498,r10
	jsr	(r10)
	nop
	mv_s	#2,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_10e2,nop
`L1_10c4:
	bra	ne,`L1_10da
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_1042,nop
`L1_1024:
	bra	ne,`L1_103a
	.endif
	.if	DO_PATCHES
	nop
	mv_s	#$80000498,r10
	jsr	(r10)
	nop
	mv_s	r28,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
	bra	`L1_10e2,nop
`L1_10da:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
	bra	`L1_1042,nop
`L1_103a:
	.endif
	.if	DO_PATCHES
	jsr	(r10)
	nop
	mv_s	#0,r0
	.endif
	.if	defined(GCRT) && DO_PATCHES
`L1_10e2:
	.endif
	.if	!defined(GCRT) && DO_PATCHES
`L1_1042:
	.endif
	.if	DO_PATCHES
	add	#16,r31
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
	.endif

	.segment	data

	.if	DO_PATCHES
__cpatches_version:
	.asciiz	"$Name:  $ $Id: c_patches.c,v 1.21 2001/07/09 22:22:59 ersmith Exp $"
	.align.s
	.endif
__crt_version:
	.asciiz	"crt $Name:  $ $Id: crtcore.s,v 1.27 2001/08/22 22:30:48 kenr Exp $"
	.align.s

	.segment	bss
	.align.v

	.ds.s	4

	.segment	comm

__Controller:
	.ds.s	1
	.if	DO_PATCHES
__patches_applied:
	.ds.s	1
	.endif

	.segment	ctors

___CTOR_LIST__:
	.if	!DO_PATCHES
	.dc.s	$ffffffff
	.endif
	.if	DO_PATCHES
	.dc.s	$ffffffff,fix_odma,___init_dvd_patch,___init_video_patch
	.endif

	.segment	dtors

___DTOR_LIST__:
	.dc.s	$ffffffff

	.segment	exceptb

___EH_FRAME_BEGIN__:

	.if	DO_PATCHES
	.segment	patches

__patch_version:
	.asciiz	"$Name:  $ $Id: patch.s,v 1.43 2001/10/08 20:51:25 ersmith Exp $"
	.nocache
new_mpe0i:
	st_s	#136,intctl
	st_s	#-1,intclr
	ld_v	commrecv,v0
	st_s	#$20301ff4,intvec1
	st_s	#$20301c12,intvec2
	st_s	#4,inten2sel
	mv_s	#13,r0
	st_s	r0,intclr
	st_s	r0,inten1
	st_s	#$20101be0,sp
	st_s	#32,odmactl
	st_s	#32,mdmactl
	bra	`L8_8a
	st_s	#85,intctl
	st_s	#-1,excephalten
	st_s	r27,(r26)
`L8_8a:
	bra	`L8_8a
	nop
	nop
	mv_v	v1,v2
	ld_s	rz,r11
	add	#3,r10
	lsr	#2,r10
`L8_98:
	mv_s	r9,r1
	mv_s	r8,r2
	mv_s	#$80000000,r3
	mv_s	r10,r0
	cmp	#64,r10
	bra	le,`L8_b0,nop
	mv_s	#64,r0
`L8_b0:
	add	r0,>>#-2,r9
	jsr	$20301b68
	sub	r0,r10
	add	r0,>>#-2,r8
	cmp	#0,r10
	bra	ne,`L8_98,nop
	jmp	(r11),nop
	rts
	st_s	r4,rzi1
	st_s	#-2,excephalten
	st_s	#1,intclr
	st_s	#1,excepclr
	rts
	st_s	#0,$20101c0c
	st_s	#$20301aaa,rzi1
	st_s	#$20301ac8,rzi1
	rts
	mv_s	r4,r26
	mv_s	r5,r27
	push	v1
{	mv_s	r0,r4
	sub	r3,r3
}
	or	#1,<>#1,r3
	bra	`L8_134
	asl	#16,r0
	or	#1,<>#5,r0
	asl	#16,r0
	or	#1,<>#-13,r0
	or	r3,r0
	bra	`L8_132
	sub	r3,r3
	or	#1,<>#1,r3
	bra	`L8_128
	sub	r3,r3
	or	#1,<>#1,r3
	bra	`L8_132
`L8_128:
	mv_s	r0,r4
	asl	#16,r0
	rts	eq,nop
	or	#1,<>#-13,r0
`L8_132:
	push	v1
`L8_134:
	ld_s	mdmactl,r4
	ld_s	odmactl,r5
	btst	#4,r4
{	bra	ne,`L8_134,nop
	btst	#4,r5
}
{	bra	ne,`L8_134,nop
	btst	#31,r1
}
	mv_s	#$20500600,r5
	bra	eq,`L8_15a,nop
	mv_s	#$20500500,r5
`L8_15a:
	and	#1,r3,r4
	asl	#4,r4
	add	#$20101be0,r4,r4
	st_v	v0,(r4)
	add	#16,r5
	st_s	r4,(r5)
	sub	#16,r5
	btst	#31,r3
	bra	eq,`L8_182,nop
`L8_176:
	ld_s	(r5),r4
	nop
	bits	#4,>>#0,r4
	bra	ne,`L8_176,nop
`L8_182:
{	rts	nop
	pop	v1
}
	bra	`L8_176
	push	v1
	mv_s	#$20500500,r5
	bra	`L8_176
	push	v1
	mv_s	#$20500600,r5
	ld_s	rz,r13
	push	v1
	ld_s	intsrc,r15
	ld_s	inten1,r14
	push	v0
	and	r14,r15
	btst	#3,r15
	jsr	ne,$20301c96,nop
	btst	#2,r15
	jsr	ne,$20301efe,nop
	ld_s	$20101000,r1
	btst	#27,r15
	jsr	ne,(r1),nop
	btst	#0,r15
	jsr	ne,$20301b14,nop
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
	st_s	#$20301c86,rz
	ld_s	commctl,r0
	ld_s	comminfo,r1
	btst	#31,r0
	bra	eq,`L8_246,nop
{	bits	#7,>>#16,r0
	st_s	#16,intclr
}
{	ld_v	commrecv,v1
	cmp	#74,r0
}
{	bits	#7,>>#16,r1
	jmp	eq,$20301e34,nop
}
	cmp	#3,r0
{	bra	ne,`L8_218
	cmp	#208,r1
}
	jmp	eq,$20301de6,nop
`L8_218:
{	st_v	v0,(r31)
	add	#16,r31
}
{	st_v	v1,(r31)
	add	#16,r31
}
{	ld_s	$20101c14,r0
	cmp	#$20101da0,r31
}
	bra	lt,`L8_238,nop
	mv_s	#$20101c20,r31
`L8_238:
	cmp	r0,r31
	bra	eq,`L8_252,nop
	st_s	r31,$20101c10
	st_s	#8,intsrc
`L8_246:
	pop	r31,cc,rzi2,rz
	pop	v2
{	pop	v1
	rti	(rzi2)
}
	pop	v0
	nop
`L8_252:
	st_s	#4,excepsrc
	st_s	#8,intclr
	push	v3,rz
`L8_25c:
	ld_v	$20101c10,v2
	st_s	#$20301c9c,rz
	cmp	r9,r8
	bra	eq,`L8_306,nop
{	ld_v	(r9),v0
	add	#16,r9
}
{	ld_v	(r9),v1
	add	#16,r9
}
{	ld_s	$20101c0c,r3
	cmp	#$20101da0,r9
}
	bra	ne,`L8_28e,nop
	mv_s	#$20101c20,r9
`L8_28e:
	st_s	r9,$20101c14
	cmp	#3,r0
	bra	ne,`L8_2d0,nop
	ld_s	$20101004,r2
	and	#240,r1,r3
{	cmp	#160,r3
	ld_s	$20101c0c,r3
}
{	jmp	eq,(r2),nop
	cmp	#192,r1
}
{	jmp	eq,$20301ad0,nop
	cmp	#194,r1
}
{	jmp	eq,$20301b08,nop
	cmp	#195,r1
}
{	jmp	eq,$20301b1c,nop
	cmp	#196,r1
}
	jmp	eq,$20301b2e,nop
`L8_2d0:
	cmp	#0,r3
	jmp	ne,(r3),nop
	add	#32,r10,r8
	cmp	#$20101e40,r8
	bra	ne,`L8_2ee,nop
	mv_s	#$20101da0,r8
`L8_2ee:
	cmp	r8,r11
	bra	eq,`L8_302,nop
{	st_v	v0,(r10)
	add	#16,r10
}
	st_v	v1,(r10)
	st_s	r8,$20101c18
`L8_302:
	bra	`L8_25c,nop
`L8_306:
	pop	v3,rz
	nop
	rts	nop
	push	v2
`L8_30e:
	ld_s	commctl,r8
	ld_s	comminfo,r7
	btst	#15,r8
	bra	ne,`L8_30e,nop
`L8_31c:
{	st_s	r5,comminfo
	copy	r8,r10
}
{	st_s	r4,commctl
	bits	#0,>>#14,r10
}
{	st_v	v0,commxmit
	or	r10,>>#-5,r8
}
`L8_332:
	ld_s	commctl,r11
	nop
	btst	#14,r11
{	bra	ne,`L8_31c,nop
	btst	#5,r11
}
{	bra	ne,`L8_31c,nop
	btst	#15,r11
}
	bra	ne,`L8_332,nop
{	st_s	r8,commctl
	rts
}
	pop	v2
	st_s	r7,comminfo
	bra	`L8_366
	mv_s	#$20301da8,r6
	nop
	mv_s	#$20301dd6,r6
`L8_366:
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
	bra	ne,`L8_392,nop
	mv_s	#$20101da0,r11
`L8_392:
	st_s	r11,$20101c1c
	pop	v2
	rts	nop
	ld_s	$20101c0c,r1
	rts
	st_s	r0,$20101c0c
	copy	r1,r0
	ld_s	$20101ff0,r0
	copy	r5,r7
	rts	eq
	st_s	#0,$20101ff0
	cmp	#0,r0
	bra	ne,`L8_3de
	sub	r5,r5
	mv_s	#$20101e40,r0
	st_v	v1,$20101fc0
{	st_s	r0,$20101fe0
	sub	r0,r0
}
{	st_s	r0,$20101fe4
	rts
}
	st_s	r0,$20101fe8
	st_s	#13,$20101ff0
`L8_3de:
	mv_s	r4,r1
	mv_s	#9,r0
`L8_3e2:
	st_s	#0,$20101ff0
`L8_3ea:
	jmp	$20301d4c
	mv_s	#3,r4
	mv_s	#209,r5
{	push	v3,rz
	copy	r1,r14
}
{	ld_s	$20101ff0,r12
	btst	#7,r14
}
{	bra	ne,`L8_450,nop
	ld_v	$20101fe0,v2
}
`L8_406:
	btst	#0,r12
{	bra	eq,`L8_450,nop
	mv_v	v1,v0
}
	add	r9,r8,r13
{	st_v	v0,(r13)
	btst	#5,r14
}
{	bra	eq,`L8_442,nop
	add	#16,r9
}
	btst	#3,r12
	bra	ne,`L8_442,nop
	btst	#4,r14
	bra	ne,`L8_45c,nop
	sub	#16,r9
	and	#15,r14,r14
	add	r14,r9
	jsr	$20301ea8,nop
	and	#2,r12,r10
	bra	`L8_406
	add	r14,r10
	or	#1,<>#-2,r12
`L8_442:
	btst	#4,r14
	bra	ne,`L8_45c,nop
	cmp	#113,r9
	jsr	ge,$20301ea8,nop
`L8_450:
	st_s	r12,$20101ff0
	pop	v3,rz
	st_v	v2,$20101fe0
	rts	nop
`L8_45c:
	mv_s	#7,r0
	ld_s	$20101fc0,r1
	bra	`L8_3e2
	pop	v3,rz
	nop
	ld_s	intsrc,r0
	nop
	btst	#2,r0
	bra	eq,`L8_48e,nop
	st_s	r12,$20101ff0
	push	v1
	push	v2
	push	v3,rz
	jsr	$20301efe,nop
	pop	v3,rz
	pop	v2
	ld_s	$20101ff0,r12
	pop	v1
	btst	#0,r12
	rts	eq,nop
`L8_48e:
	st_s	r8,$20101fd4
	st_s	r9,$20101fd8
	st_s	r10,$20101fdc
	st_s	r12,$20101fd0
	st_s	#4,intsrc
	add	#128,r8
	cmp	#$20101fc0,r8
{	mv_s	#0,r9
	rts	ne
}
	mv_s	#0,r10
	and	#3,r12,r12
{	rts	nop
	mv_s	#$20101e40,r8
}
	st_s	#128,intctl
	ld_v	$20101fd0,v1
	ld_v	$20101fc0,v2
{	st_s	#4,intclr
	sub	r7,r6,r3
}
{	ld_s	$20101ff0,r0
	add	r7,r5
}
{	st_s	#64,intctl
	btst	#2,r4
}
	bra	eq,`L8_502,nop
	btst	#0,r0
{	rts	eq,nop
	cmp	#0,r9
}
	bra	ne,`L8_548,nop
	mv_s	#$804,r9
	ld_s	(r5),r0
	add	#12,r5
	bits	#23,>>#0,r0
	cmp	r8,r0
	bra	ne,`L8_54c,nop
	sub	#12,r3
`L8_502:
	sub	r3,r9
	cmp	#4,r9
	bra	gt,`L8_50e,nop
	sub	#4,r3
	add	r9,r3
`L8_50e:
	cmp	#0,r3
	bra	le,`L8_52c,nop
	push	v1,rz
	lsr	#2,r3,r0
{	mv_s	r10,r1
	add	r3,r10
}
	jsr	$20301b66
	copy	r5,r2
	mv_s	#$80000001,r3
	pop	v1,rz
`L8_52c:
	st_v	v2,$20101fc0
	cmp	#0,r9
	rts	gt,nop
{	mv_s	r8,r1
	add	#1,r8
}
	sub	#1,r11
	bra	gt,`L8_3ea
	mv_s	#0,r0
	st_v	v2,$20101fc0
	bra	`L8_3e2,nop
`L8_548:
	bra	`L8_3e2
	mv_s	#1,r0
`L8_54c:
	copy	r8,r1
	bra	`L8_3e2
	mv_s	#2,r0
	bra	`L8_3e2
	copy	r8,r1
	mv_s	#3,r0
	.cache
new_mpe0jump:
{	mv_s	#-1,r0
	rts	nop
}
{	mv_s	#-1,r0
	rts	nop
}
	jmp	$20301b68,nop
	jmp	$20301b5e,nop
	jmp	$20301b66,nop
	jmp	$20301b60,nop
	jmp	$20301bd0,nop
	jmp	$20301bc6,nop
	jmp	$20301dda,nop
	jmp	$20301d4c,nop
	jmp	$20301da0,nop
	jmp	$20301d96,nop
{	mv_s	#5,r0
	rts	nop
}
{	push	v3
	jmp	$20301bda
}
	ld_s	cc,r12
	push	v2
	nop
	.nocache
new_mpeXi:
	st_s	#136,intctl
	st_s	#-1,intclr
	ld_v	commrecv,v0
	st_s	#$20300ff4,intvec1
	st_s	#$20300c12,intvec2
	st_s	#4,inten2sel
	mv_s	#13,r0
	st_s	r0,intclr
	st_s	r0,inten1
	st_s	#$20100be0,sp
	st_s	#32,odmactl
	st_s	#32,mdmactl
	bra	`L8_5e2
	st_s	#85,intctl
	st_s	#-1,excephalten
	st_s	r27,(r26)
`L8_5e2:
	bra	`L8_5e2
	nop
	nop
	mv_v	v1,v2
	ld_s	rz,r11
	add	#3,r10
	lsr	#2,r10
`L8_5f0:
	mv_s	r9,r1
	mv_s	r8,r2
	mv_s	#$80000000,r3
	mv_s	r10,r0
	cmp	#64,r10
	bra	le,`L8_608,nop
	mv_s	#64,r0
`L8_608:
	add	r0,>>#-2,r9
	jsr	$20300b68
	sub	r0,r10
	add	r0,>>#-2,r8
	cmp	#0,r10
	bra	ne,`L8_5f0,nop
	jmp	(r11),nop
	rts
	st_s	r4,rzi1
	st_s	#-2,excephalten
	st_s	#1,intclr
	st_s	#1,excepclr
	rts
	st_s	#0,$20100c0c
	st_s	#$20300aaa,rzi1
	st_s	#$20300ac8,rzi1
	rts
	mv_s	r4,r26
	mv_s	r5,r27
	push	v1
{	mv_s	r0,r4
	sub	r3,r3
}
	or	#1,<>#1,r3
	bra	`L8_68c
	asl	#16,r0
	or	#1,<>#5,r0
	asl	#16,r0
	or	#1,<>#-13,r0
	or	r3,r0
	bra	`L8_68a
	sub	r3,r3
	or	#1,<>#1,r3
	bra	`L8_680
	sub	r3,r3
	or	#1,<>#1,r3
	bra	`L8_68a
`L8_680:
	mv_s	r0,r4
	asl	#16,r0
	rts	eq,nop
	or	#1,<>#-13,r0
`L8_68a:
	push	v1
`L8_68c:
	ld_s	mdmactl,r4
	ld_s	odmactl,r5
	btst	#4,r4
{	bra	ne,`L8_68c,nop
	btst	#4,r5
}
{	bra	ne,`L8_68c,nop
	btst	#31,r1
}
	mv_s	#$20500600,r5
	bra	eq,`L8_6b2,nop
	mv_s	#$20500500,r5
`L8_6b2:
	and	#1,r3,r4
	asl	#4,r4
	add	#$20100be0,r4,r4
	st_v	v0,(r4)
	add	#16,r5
	st_s	r4,(r5)
	sub	#16,r5
	btst	#31,r3
	bra	eq,`L8_6da,nop
`L8_6ce:
	ld_s	(r5),r4
	nop
	bits	#4,>>#0,r4
	bra	ne,`L8_6ce,nop
`L8_6da:
{	rts	nop
	pop	v1
}
	bra	`L8_6ce
	push	v1
	mv_s	#$20500500,r5
	bra	`L8_6ce
	push	v1
	mv_s	#$20500600,r5
	ld_s	rz,r13
	push	v1
	ld_s	intsrc,r15
	ld_s	inten1,r14
	push	v0
	and	r14,r15
	btst	#3,r15
	jsr	ne,$20300c96,nop
	btst	#2,r15
	jsr	ne,$20300efe,nop
	ld_s	$20100000,r1
	btst	#27,r15
	jsr	ne,(r1),nop
	btst	#0,r15
	jsr	ne,$20300b14,nop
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
	st_s	#$20300c86,rz
	ld_s	commctl,r0
	ld_s	comminfo,r1
	btst	#31,r0
	bra	eq,`L8_79e,nop
{	bits	#7,>>#16,r0
	st_s	#16,intclr
}
{	ld_v	commrecv,v1
	cmp	#74,r0
}
{	bits	#7,>>#16,r1
	jmp	eq,$20300e34,nop
}
	cmp	#3,r0
{	bra	ne,`L8_770
	cmp	#208,r1
}
	jmp	eq,$20300de6,nop
`L8_770:
{	st_v	v0,(r31)
	add	#16,r31
}
{	st_v	v1,(r31)
	add	#16,r31
}
{	ld_s	$20100c14,r0
	cmp	#$20100da0,r31
}
	bra	lt,`L8_790,nop
	mv_s	#$20100c20,r31
`L8_790:
	cmp	r0,r31
	bra	eq,`L8_7aa,nop
	st_s	r31,$20100c10
	st_s	#8,intsrc
`L8_79e:
	pop	r31,cc,rzi2,rz
	pop	v2
{	pop	v1
	rti	(rzi2)
}
	pop	v0
	nop
`L8_7aa:
	st_s	#4,excepsrc
	st_s	#8,intclr
	push	v3,rz
`L8_7b4:
	ld_v	$20100c10,v2
	st_s	#$20300c9c,rz
	cmp	r9,r8
	bra	eq,`L8_85e,nop
{	ld_v	(r9),v0
	add	#16,r9
}
{	ld_v	(r9),v1
	add	#16,r9
}
{	ld_s	$20100c0c,r3
	cmp	#$20100da0,r9
}
	bra	ne,`L8_7e6,nop
	mv_s	#$20100c20,r9
`L8_7e6:
	st_s	r9,$20100c14
	cmp	#3,r0
	bra	ne,`L8_828,nop
	ld_s	$20100004,r2
	and	#240,r1,r3
{	cmp	#160,r3
	ld_s	$20100c0c,r3
}
{	jmp	eq,(r2),nop
	cmp	#192,r1
}
{	jmp	eq,$20300ad0,nop
	cmp	#194,r1
}
{	jmp	eq,$20300b08,nop
	cmp	#195,r1
}
{	jmp	eq,$20300b1c,nop
	cmp	#196,r1
}
	jmp	eq,$20300b2e,nop
`L8_828:
	cmp	#0,r3
	jmp	ne,(r3),nop
	add	#32,r10,r8
	cmp	#$20100e40,r8
	bra	ne,`L8_846,nop
	mv_s	#$20100da0,r8
`L8_846:
	cmp	r8,r11
	bra	eq,`L8_85a,nop
{	st_v	v0,(r10)
	add	#16,r10
}
	st_v	v1,(r10)
	st_s	r8,$20100c18
`L8_85a:
	bra	`L8_7b4,nop
`L8_85e:
	pop	v3,rz
	nop
	rts	nop
	push	v2
`L8_866:
	ld_s	commctl,r8
	ld_s	comminfo,r7
	btst	#15,r8
	bra	ne,`L8_866,nop
`L8_874:
{	st_s	r5,comminfo
	copy	r8,r10
}
{	st_s	r4,commctl
	bits	#0,>>#14,r10
}
{	st_v	v0,commxmit
	or	r10,>>#-5,r8
}
`L8_88a:
	ld_s	commctl,r11
	nop
	btst	#14,r11
{	bra	ne,`L8_874,nop
	btst	#5,r11
}
{	bra	ne,`L8_874,nop
	btst	#15,r11
}
	bra	ne,`L8_88a,nop
{	st_s	r8,commctl
	rts
}
	pop	v2
	st_s	r7,comminfo
	bra	`L8_8be
	mv_s	#$20300da8,r6
	nop
	mv_s	#$20300dd6,r6
`L8_8be:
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
	bra	ne,`L8_8ea,nop
	mv_s	#$20100da0,r11
`L8_8ea:
	st_s	r11,$20100c1c
	pop	v2
	rts	nop
	ld_s	$20100c0c,r1
	rts
	st_s	r0,$20100c0c
	copy	r1,r0
	ld_s	$20100ff0,r0
	copy	r5,r7
	rts	eq
	st_s	#0,$20100ff0
	cmp	#0,r0
	bra	ne,`L8_936
	sub	r5,r5
	mv_s	#$20100e40,r0
	st_v	v1,$20100fc0
{	st_s	r0,$20100fe0
	sub	r0,r0
}
{	st_s	r0,$20100fe4
	rts
}
	st_s	r0,$20100fe8
	st_s	#13,$20100ff0
`L8_936:
	mv_s	r4,r1
	mv_s	#9,r0
`L8_93a:
	st_s	#0,$20100ff0
`L8_942:
	jmp	$20300d4c
	mv_s	#3,r4
	mv_s	#209,r5
{	push	v3,rz
	copy	r1,r14
}
{	ld_s	$20100ff0,r12
	btst	#7,r14
}
{	bra	ne,`L8_9a8,nop
	ld_v	$20100fe0,v2
}
`L8_95e:
	btst	#0,r12
{	bra	eq,`L8_9a8,nop
	mv_v	v1,v0
}
	add	r9,r8,r13
{	st_v	v0,(r13)
	btst	#5,r14
}
{	bra	eq,`L8_99a,nop
	add	#16,r9
}
	btst	#3,r12
	bra	ne,`L8_99a,nop
	btst	#4,r14
	bra	ne,`L8_9b4,nop
	sub	#16,r9
	and	#15,r14,r14
	add	r14,r9
	jsr	$20300ea8,nop
	and	#2,r12,r10
	bra	`L8_95e
	add	r14,r10
	or	#1,<>#-2,r12
`L8_99a:
	btst	#4,r14
	bra	ne,`L8_9b4,nop
	cmp	#113,r9
	jsr	ge,$20300ea8,nop
`L8_9a8:
	st_s	r12,$20100ff0
	pop	v3,rz
	st_v	v2,$20100fe0
	rts	nop
`L8_9b4:
	mv_s	#7,r0
	ld_s	$20100fc0,r1
	bra	`L8_93a
	pop	v3,rz
	nop
	ld_s	intsrc,r0
	nop
	btst	#2,r0
	bra	eq,`L8_9e6,nop
	st_s	r12,$20100ff0
	push	v1
	push	v2
	push	v3,rz
	jsr	$20300efe,nop
	pop	v3,rz
	pop	v2
	ld_s	$20100ff0,r12
	pop	v1
	btst	#0,r12
	rts	eq,nop
`L8_9e6:
	st_s	r8,$20100fd4
	st_s	r9,$20100fd8
	st_s	r10,$20100fdc
	st_s	r12,$20100fd0
	st_s	#4,intsrc
	add	#128,r8
	cmp	#$20100fc0,r8
{	mv_s	#0,r9
	rts	ne
}
	mv_s	#0,r10
	and	#3,r12,r12
{	rts	nop
	mv_s	#$20100e40,r8
}
	st_s	#128,intctl
	ld_v	$20100fd0,v1
	ld_v	$20100fc0,v2
{	st_s	#4,intclr
	sub	r7,r6,r3
}
{	ld_s	$20100ff0,r0
	add	r7,r5
}
{	st_s	#64,intctl
	btst	#2,r4
}
	bra	eq,`L8_a5a,nop
	btst	#0,r0
{	rts	eq,nop
	cmp	#0,r9
}
	bra	ne,`L8_aa0,nop
	mv_s	#$804,r9
	ld_s	(r5),r0
	add	#12,r5
	bits	#23,>>#0,r0
	cmp	r8,r0
	bra	ne,`L8_aa4,nop
	sub	#12,r3
`L8_a5a:
	sub	r3,r9
	cmp	#4,r9
	bra	gt,`L8_a66,nop
	sub	#4,r3
	add	r9,r3
`L8_a66:
	cmp	#0,r3
	bra	le,`L8_a84,nop
	push	v1,rz
	lsr	#2,r3,r0
{	mv_s	r10,r1
	add	r3,r10
}
	jsr	$20300b66
	copy	r5,r2
	mv_s	#$80000001,r3
	pop	v1,rz
`L8_a84:
	st_v	v2,$20100fc0
	cmp	#0,r9
	rts	gt,nop
{	mv_s	r8,r1
	add	#1,r8
}
	sub	#1,r11
	bra	gt,`L8_942
	mv_s	#0,r0
	st_v	v2,$20100fc0
	bra	`L8_93a,nop
`L8_aa0:
	bra	`L8_93a
	mv_s	#1,r0
`L8_aa4:
	copy	r8,r1
	bra	`L8_93a
	mv_s	#2,r0
	bra	`L8_93a
	copy	r8,r1
	mv_s	#3,r0
	.cache
new_mpeXjump:
{	mv_s	#-1,r0
	rts	nop
}
{	mv_s	#-1,r0
	rts	nop
}
	jmp	$20300b68,nop
	jmp	$20300b5e,nop
	jmp	$20300b66,nop
	jmp	$20300b60,nop
	jmp	$20300bd0,nop
	jmp	$20300bc6,nop
	jmp	$20300dda,nop
	jmp	$20300d4c,nop
	jmp	$20300da0,nop
	jmp	$20300d96,nop
{	mv_s	#5,r0
	rts	nop
}
{	push	v3
	jmp	$20300bda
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
{	bra	hi,simple,nop
	mv_s	#32,r2
	btst	#31,r0
}
	bra	ne,`L8_b16,nop
	msb	r0,r2
`L8_b16:
{	mv_s	#32,r3
	btst	#31,r1
}
	bra	ne,`L8_b24,nop
	msb	r1,r3
`L8_b24:
	sub	r3,r2
{	st_s	r2,rc0
	neg	r2
}
{	mv_s	#0,r3
	ls	>>r2,r1,r2
}
`L8_b30:
	cmp	r0,r2
{	bra	hi,`L8_b40,nop
	asl	#1,r3
}
{	subm	r2,r0,r0
	or	#1,r3,r3
}
`L8_b40:
{	bra	c0ne,`L8_b30
	dec	rc0
}
	lsr	#1,r2
	nop
	rts
	mv_s	r0,r1
	mv_s	r3,r0
simple:
	rts
	mv_s	r0,r1
	mv_s	#0,r0
gcc2_compiled.:
___gnu_compiled_c:
__DRIVEGetStatus:
	.dc.s	$80006350
__I2CMasterWrite:
	.dc.s	$800061a0
_jt_ControllerPollRate:
	.dc.w	$8000,$0490
	; {	pad
	; add	#4,r16
__NPWriteDirect:
	.dc.s	$80006258
__NPDelay:
	.dc.s	$80006240
_sDiskMode:
	add	#0,r0
	add	r0,r0
_sDVDRMode:
	.dc.b	$86,$f0
__DRIVESetDiskMode:
	ld_s	rz,r29
	sub	#16,r31
{	st_v	v7,(r31)
	copy	r31,r30
}
	mv_s	#_sDiskMode,r29
	ld_s	(r29),r10
	nop
	and	#$ff00ffff,r10,r11
	and	#4,r0,r10
	cmp	#0,r10
	bra	eq,`L8_ba0
	nop
	st_s	r11,(r29)
	or	#$20000,r11,r10
	st_s	r10,(r29)
`L8_ba0:
	and	#1,r0,r10
	cmp	#0,r10
	bra	eq,`L8_bd4
	mv_s	r29,r0
	mv_s	#$800061a0,r28
	ld_s	(r29),r10
	nop
	or	#$40000,r10,r11
	and	#$ff0000,r11,r11
	and	#$ff00ffff,r10,r10
	or	r11,r10
	st_s	r10,(r29)
`L8_bd4:
	jsr	(r28)
	mv_s	#2,r1
	mv_s	#48,r2
	cmp	#0,r0
	bra	lt,`L8_c0c
	nop
	mv_s	#_sDVDRMode,r0
	jsr	(r28)
	mv_s	#2,r1
	mv_s	#48,r2
	cmp	#0,r0
	bra	lt,`L8_c0c
	nop
	mv_s	#_gState_addr,r10
	ld_s	(r10),r11
	nop
	mv_s	#1,r10
	bra	`L8_c0e
	st_s	r10,(r11)
	mv_s	#0,r0
`L8_c0c:
	mv_s	#-1,r0
`L8_c0e:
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
	bra	cc,`L8_c5e
	nop
	st_s	r9,(r2)
	mv_s	#0,r10
	st_s	r10,(r1)
	ld_s	(r6),r10
	ld_s	(r2),r11
	ld_s	(r10),r10
	bra	`L8_c9a
	add	r11,r10
	st_s	r10,(r2)
`L8_c5e:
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
	bra	ne,`L8_c90
	nop
	add	#8,r11,r10
	ld_s	(r10),r10
	bra	`L8_c98
	eor	#$ffffff,r10
	add	r29,r10
`L8_c90:
	ld_s	(r11),r11
	nop
	add	r11,r29,r10
`L8_c98:
	st_s	r10,(r2)
`L8_c9a:
	cmp	r8,r9
	bra	cc,`L8_ca6
	nop
	mv_s	#0,r0
	mv_s	#1,r0
`L8_ca6:
	ld_v	(r31),v7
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
	nop
	mv_s	r0,r28
	cmp	#0,r28
	bra	eq,`L8_ee4,nop
	ld_s	(r28),r29
	nop
	cmp	#0,r29
	bra	eq,`L8_ee4
	nop
	add	#4,r29
	ld_s	(r29),r11
	add	#32,r28,r10
	ld_s	(r10),r8
	sub	#16,r30,r16
	add	#8,r11
	ld_s	(r11),r11
	sub	#12,r30,r6
	add	#4,r8,r9
	and	#$ffffff,r11,r10
	mv_s	r16,r7
	ld_s	(r8),r11
	nop
	add	r11,r10
	st_s	r10,(r16)
	sub	#8,r30,r11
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
	st_s	r10,(r11)
	ld_s	(r9),r9
	ld_s	(r8),r8
	ld_s	(r6),r6
	nop
	cmp	#0,r6
	bra	le,`L8_d78
	nop
	cmp	r9,r6
	bra	hi,`L8_d78,nop
	ld_s	(r7),r11
	nop
	cmp	r8,r11
	bra	cs,`L8_d78
	add	r11,r6
	cmp	r8,r6
	bra	cs,`L8_d78
	add	r9,r8,r10
	cmp	r10,r6
	bra	ls,`L8_de6
	mv_s	#_DvdReadTimeout,r10
	sub	#24,r30,r12
`L8_d78:
	ld_s	(r28),r8
	nop
	add	#4,r8,r11
	ld_s	(r11),r10
	nop
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	bra	eq,`L8_db2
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
`L8_db2:
	ld_s	(r28),r10
	nop
	add	#4,r10,r11
	ld_s	(r11),r10
	nop
	add	#20,r10
	st_s	r10,(r11)
	ld_s	(r28),r10
	nop
	add	#4,r10,r0
	add	#8,r10,r29
	ld_s	(r29),r10
	ld_s	(r0),r11
	add	#160,r10
	cmp	r10,r11
	bra	ne,`L8_ee4,nop
	ld_s	(r29),r10
	nop
	st_s	r10,(r0)
	bra	`L8_ee4,nop
`L8_de6:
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
`L8_ee4:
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
	mv_s	#_DvdDriverIsInstalled_addr,r12
	ld_s	(r12),r10
	nop
	ld_s	(r10),r10
	nop
	cmp	#0,r10
	bra	eq,`L8_f68
	nop
	mv_s	#0,r16
	mv_s	#_Dvd_addr,r10
	ld_s	(r10),r29
	nop
	add	#40,r29,r10
	ld_s	(r10),r11
	nop
	cmp	#0,r11
	bra	eq,`L8_fc6
	nop
	mv_s	#_Dvd_addr,r28
	add	#36,r29,r10
	ld_s	(r10),r10
	nop
	cmp	r10,r11
	bra	ne,`L8_fc6
	nop
	mv_s	r16,r0
	bra	`L8_1288,nop
`L8_f68:
	mv_s	#_Dvd_addr,r28
	ld_s	(r28),r8
	nop
	mv_s	#-1,r0
	add	#44,r8,r10
	st_s	r0,(r10)
	mv_s	#__cdi_cb,r10
	ld_s	(r10),r1
	nop
	mv_s	#___AddCommClient,r11
	ld_s	(r11),r10
	nop
	jsr	(r10),nop
	mv_s	#_init_dvd,r10
	ld_s	(r10),r10
	nop
	jsr	(r10),nop
	ld_s	(r28),r28
	nop
	mv_s	#1,r11
	add	#68,r28,r10
	st_s	r11,(r10)
	ld_s	(r12),r10
	nop
	st_s	r11,(r10)
	mv_s	#_Dvd_addr,r28
`L8_fc6:
	ld_s	(r28),r11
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
	mv_s	#-1,r12
	st_s	r12,(r29)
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
	st_s	r12,(r10)
	mv_s	#_Drive_idDisk,r10
	ld_s	(r10),r0
	nop
	jsr	(r0),nop
	ld_s	(r28),r28
	cmp	#0,r0
	bra	ne,`L8_1076
	add	#16,r28,r10
	st_s	r0,(r10)
	bra	`L8_1288
	nop
	mv_s	#-1,r0
`L8_1076:
	cmp	#3,r0
	bra	ne,`L8_1088
	nop
	mv_s	#__TimeElapsed,r15
	mv_s	#4,r16
`L8_1088:
	jsr	(r15)
	mv_s	#0,r0
	mv_s	#0,r1
	add	#$1388,r0,r14
	mv_s	#1,r28
`L8_109a:
	mv_s	#__MediaWaiting,r12
	st_s	r28,(r12)
	jsr	__DCacheFlush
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
`L8_10da:
	ld_s	(r12),r10
	nop
	cmp	#0,r10
	bra	gt,`L8_10da,nop
	ld_s	(r12),r10
	nop
	cmp	#0,r10
	bra	eq,`L8_1100,nop
	jsr	(r15)
	mv_s	#0,r0
	mv_s	#0,r1
	cmp	r14,r0
	bra	ls,`L8_109a
	nop
	mv_s	#1,r28
`L8_1100:
	ld_s	(r12),r10
	nop
	cmp	#0,r10
	bra	ne,`L8_1288
	nop
	mv_s	#-1,r0
	ld_s	(r13),r8
	nop
	add	#1,r8,r10
	ld_b	(r10),r10
	nop
	lsr	#28,r10
	cmp	#0,r10
	bra	eq,`L8_1134
	nop
	mv_s	#_Dvd_addr,r10
	ld_s	(r10),r10
	bra	`L8_113e
	add	#12,r10,r11
	mv_s	#8,r10
`L8_1134:
	ld_s	(r10),r10
	nop
	add	#12,r10,r11
	mv_s	#12,r10
`L8_113e:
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
	bra	eq,`L8_11e0
	add	#20,r9,r11
	mv_s	#0,r10
	bra	`L8_11f2
	st_s	r10,(r11)
	or	#1,r16,r16
`L8_11e0:
	mv_s	#1,r10
	st_s	r10,(r11)
	ld_s	(r6),r10
	nop
	st_s	r10,(r7)
	ld_s	(r6),r10
	nop
	asl	#1,r10
	st_s	r10,(r6)
`L8_11f2:
	ld_s	(r12),r11
	nop
	ld_s	(r11),r10
	nop
	cmp	#0,r10
	bra	eq,`L8_1088
	nop
	mv_s	#__TimeElapsed,r15
	add	#4,r11,r10
	ld_s	(r10),r0
	nop
	cmp	#0,r0
	bra	eq,`L8_1088
	add	#8,r11,r10
	mv_s	#_Drive_setends,r11
	ld_s	(r11),r11
	ld_s	(r10),r1
	nop
	jsr	(r11),nop
	mv_s	#$80006350,r0
`L8_1230:
	jsr	(r0),nop
	mv_s	r0,r28
	cmp	#0,r28
	bra	ne,`L8_1230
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
`L8_1288:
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
	jsr	__DCacheFlush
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
	bra	eq,`L8_13b0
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
	bra	`L8_13d2,nop
`L8_13b0:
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
`L8_13d2:
	ld_v	(r31),v7
	nop
	st_s	r29,rz
	rts
	add	#16,r31
	nop
_i2cdata:
	add	r0,r0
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
	bra	ne,`L8_1450
	mv_s	r2,r17
	mv_s	r24,r27
	lsr	#31,r14,r11
	mv_s	#7,r29
	bra	`L8_148a
	lsr	#31,r13,r10
	mv_s	#1,r24
`L8_1450:
	cmp	#1,r18
	bra	ne,`L8_147a
	nop
	cmp	#3,r18
	cmp	#0,r14
	bra	ge,`L8_1464
	asr	#5,r15
	mv_s	r14,r10
	add	#3,r14,r10
`L8_1464:
	cmp	#0,r13
	bra	ge,`L8_1472
	asr	#2,r10,r14
	mv_s	r13,r10
	add	#3,r13,r10
`L8_1472:
	bra	`L8_14c8
	asr	#2,r10,r13
	mv_s	#7,r29
`L8_147a:
	bra	ne,`L8_149a
	nop
	cmp	#2,r18
	lsr	#31,r14,r11
	mv_s	#7,r29
	lsr	#31,r13,r10
`L8_148a:
	add	r14,r11
	add	r13,r10
	asr	#1,r11,r14
	bra	`L8_14c8
	asr	#1,r10,r13
	asr	#4,r15
`L8_149a:
	bra	eq,`L8_14ac
	nop
	cmp	#5,r18
	bra	eq,`L8_14ac
	nop
	cmp	#7,r18
	bra	le,`L8_14c6
	nop
	mv_s	#3,r29
`L8_14ac:
	add	#40,r16,r10
	mv_s	#7,r29
	ld_s	(r10),r10
	asr	#3,r15
	bits	#7,>>#8,r10
	bra	`L8_14c8
	neg	r10
	lsr	#31,r10,r27
`L8_14c6:
	asr	#2,r15
`L8_14c8:
	cmp	#0,r22
	bra	eq,`L8_14d8
	nop
	asl	#1,r29,r10
	or	#1,r10,r29
	asr	#1,r15
`L8_14d8:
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
	bra	le,`L8_1520,nop
`L8_150a:
	lsr	#31,r8,r10
	add	r8,r10
	asr	#1,r10,r8
	cmp	#$7fff,r8
	bra	gt,`L8_150a
	nop
	asl	#1,r19
`L8_1520:
	cmp	#1,r19
	bra	ne,`L8_1538
	mv_s	#$2000,r9
	mv_s	r9,r2
	lsr	#31,r8,r10
	mv_s	#0,r2
	add	r8,r10
	asr	#1,r10,r9
`L8_1538:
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
	bra	ne,`L8_1564
	mv_s	r7,r5
	mv_s	#3,r6
	bra	`L8_1580
	mv_s	#1,r6
	mv_s	r6,r4
`L8_1564:
	bits	#7,>>#8,r29
	cmp	#4,r29
	bra	ne,`L8_158c
	or	#$b000000,r14,r10
	or	r10,r17,r0
	mv_s	r6,r4
	mv_s	#2,r7
	mv_s	#1,r5
	mv_s	#0,r6
`L8_1580:
	or	#$b000000,r14,r10
	or	r10,r17,r0
`L8_158c:
	asl	#12,r13,r10
	or	r0,r10
	st_s	r10,(r28)
	st_s	r10,(r12)
	ld_s	(r21),r1
	nop
	cmp	#480,r1
	bra	le,`L8_15a8
	add	#4,r28
	add	#4,r12
	mv_s	#480,r1
`L8_15a8:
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
	bra	eq,`L8_1632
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
	bra	`L8_163c
	st_s	r0,(r28)
	st_s	r0,(r12)
`L8_1632:
	mv_s	#$50000000,r10
	st_s	r10,(r28)
	st_s	r10,(r12)
`L8_163c:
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
	bra	eq,`L8_16a0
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
	bra	`L8_16d8
	or	#32,r0,r10
	st_s	r10,(r12)
`L8_16a0:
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
`L8_16d8:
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
__cdi_cb:
	add	r0,r0
	add	r0,r0
_DVDcurrent_addr:
	add	r0,r0
	add	r0,r0
_buf_addr:
	add	r0,r0
	add	r0,r0
_DvdQueue_addr:
	add	r0,r0
	add	r0,r0
_Dvd_addr:
	add	r0,r0
	add	r0,r0
_DvdDriverIsInstalled_addr:
	add	r0,r0
	add	r0,r0
_DVDMedia_addr:
	add	r0,r0
	add	r0,r0
_dvdfh_addr:
	add	r0,r0
	add	r0,r0
_dvddev_addr:
	add	r0,r0
	add	r0,r0
__MediaMPE_addr:
	add	r0,r0
	add	r0,r0
_gState_addr:
	add	r0,r0
	add	r0,r0
_DvdReadTimeout:
	add	r0,r0
	add	r0,r0
__AddTimeClient:
	add	r0,r0
	add	r0,r0
__DRIVEFreezeCDI:
	add	r0,r0
	add	r0,r0
_Drive_readPSNs:
	add	r0,r0
	add	r0,r0
___AddCommClient:
	add	r0,r0
	add	r0,r0
_init_dvd:
	add	r0,r0
	add	r0,r0
_Drive_idDisk:
	add	r0,r0
	add	r0,r0
_ResetDriveSeekOrStop:
	add	r0,r0
	add	r0,r0
_Drive_setends:
	add	r0,r0
	add	r0,r0
_pot_delay_cb_addr:
	add	r0,r0
	add	r0,r0
_req_cb_addr:
	add	r0,r0
	add	r0,r0
_err_cb_addr:
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
__new__DMALinear:
{	push	v1
	lsr	#28,r1,r5
}
{	push	v0
	cmp	#4,r5
}
{	bra	ne,odma,nop
	ld_s	dcachectl,r0
}
	.nocache
mdma:
	ld_s	mdmactl,r1
{	pad
	pad
	pad
	bits	#3,>>#28,r0
}
{	pad
	pad
	bra	ne,mdma,nop
	bits	#4,>>#0,r1
	ld_s	sp,r3
}
{	pad
	pad
	pad
	pad
	bra	ne,mdma,nop
	ld_s	dcachectl,r0
}
	st_s	r3,mdmacptr
`L8_17a4:
	ld_s	mdmactl,r1
	nop
	bits	#4,>>#0,r1
	bra	ne,`L8_17a4,nop
{	rts
	pop	v0
}
	pop	v1
	nop
	.cache
odma:
	ld_s	odmactl,r1
	bits	#3,>>#28,r0
{	bra	ne,odma,nop
	bits	#4,>>#0,r1
	ld_s	sp,r3
}
	bra	ne,odma
	ld_s	dcachectl,r0
	nop
	ld_s	intctl,r0
	cmp	#$202fffff,r2
	bra	mi,`L8_1820
	mv_s	#68,r1
	st_s	#136,intctl
	mv_s	#odma+$76,r2
	ld_v	(r2),v1
	sub	#16,r2
	push	v1
	ld_v	(r2),v1
	sub	#32,r3,r2
	push	v1
	jmp	(r2)
	pop	v1
	pop	v1
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
	add	r0,r0
`L8_1820:
	st_s	r3,odmacptr
	lsr	#1,r0
	eor	#-1,r0
`L8_1828:
	ld_s	odmactl,r3
	and	r1,r0
	bits	#4,>>#0,r3
	bra	ne,`L8_1828,nop
	st_s	r0,intctl
{	rts
	pop	v0
}
	pop	v1
	nop

	.segment	PATCH

patch:
	.dc.s	$10000,$1f0000,v1.0.31check,v1.0.31patch,$10000,$220000,v1.0.34check,v1.0.34patch
	.dc.s	$10000,$250000,v1.0.37check,v1.0.37patch,$10000,$290000,v1.0.41check,v1.0.41patch
	.dc.s	$10002,$340000,v1.2.52check,v1.2.52patch,$10002,$390000,v1.2.57check,v1.2.57patch
	.dc.s	$10002,$3b0000,v1.2.59check,v1.2.59patch,$10002,$3d0000,v1.2.61check,v1.2.61patch
	.dc.s	$10003,$100000,v1.3.16check,v1.3.16patch,$10003,$ffffffff,v1.3.40check,v1.3.40patch
	.dc.s	0,0,0,0
v1.0.31check:
	.dc.s	$8076f414,1,v1.0.31check1,0,$8076f420,1,v1.0.31check2,1
	.dc.s	$80775eb4,3,v1.0.31check3,0,$80776600,4,v1.0.31check4,0
	.dc.s	$80775d0c,2,v1.0.31check5,0,$80775f6c,3,v1.0.31check6,1
	.dc.s	$8076e414,1,v1.0.31check7,0,$8076e248,4,v1.0.31check8,1
	.dc.s	$80769e7c,2,v1.00_mediaopen_check,1,$8076b5a0,1,v1.00_createdma_check,2
	.dc.s	0,0,0,0
v1.0.31patch:
	.dc.s	$8076f414,1,v1.0.31patch1,0,$8076f420,1,v1.0.31patch2,1
	.dc.s	$80775eb4,3,v1.0.31patch3,0,$80776600,4,v1.0.31patch4,0
	.dc.s	$80775d0c,2,v1.0.31patch5,0,$80775f6c,3,v1.0.31patch6,1
	.dc.s	$8076e414,1,v1.0.31patch7,0,$8076e248,4,v1.0.31patch8,1
	.dc.s	$80769e7c,2,v1.00_mediaopen_patch,1,$8076b5a0,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.0.34check:
	.dc.s	$80775fb4,3,v1.0.34check1,0,$80776700,4,v1.0.34check2,0
	.dc.s	$80775e0c,2,v1.0.34check3,0,$8077606c,3,v1.0.34check4,1
	.dc.s	$8076e4b4,1,v1.0.31check7,0,$8076e2e8,4,v1.0.31check8,1
	.dc.s	$80769f1c,2,v1.00_mediaopen_check,1,$8076b640,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.0.34patch:
	.dc.s	$80775fb4,3,v1.0.34patch1,0,$80776700,4,v1.0.34patch2,0
	.dc.s	$80775e0c,2,v1.0.34patch3,0,$8077606c,3,v1.0.34patch4,1
	.dc.s	$8076e4b4,1,v1.0.31patch7,0,$8076e2e8,4,v1.0.31patch8,1
	.dc.s	$80769f1c,2,v1.00_mediaopen_patch,1,$8076b640,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.0.37check:
	.dc.s	$80775fb4,3,v1.0.37check1,0,$80776700,4,v1.0.37check2,0
	.dc.s	$80775e0c,2,v1.0.37check3,0,$8077606c,3,v1.0.37check4,1
	.dc.s	$8076e4b4,1,v1.0.37check7,0,$8076e2e8,4,v1.0.37check8,1
	.dc.s	$80769f1c,2,v1.00_mediaopen_check,1,$8076b640,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.0.37patch:
	.dc.s	$80775fb4,3,v1.0.37patch1,0,$80776700,4,v1.0.37patch2,0
	.dc.s	$80775e0c,2,v1.0.37patch3,0,$8077606c,3,v1.0.37patch4,1
	.dc.s	$8076e4b4,1,v1.0.31patch7,0,$8076e2e8,4,v1.0.31patch8,1
	.dc.s	$80769f1c,2,v1.00_mediaopen_patch,1,$8076b640,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.0.41check:
	.dc.s	$80775fb4,3,v1.0.41check1,0,$80776700,4,v1.0.41check2,0
	.dc.s	$80775e0c,2,v1.0.41check3,0,$8077606c,3,v1.0.41check4,1
	.dc.s	$8076e4b4,1,v1.0.37check7,0,$8076e2e8,4,v1.0.37check8,1
	.dc.s	$80769f1c,2,v1.00_mediaopen_check,1,$8076b640,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.0.41patch:
	.dc.s	$80775fb4,3,v1.0.41patch1,0,$80776700,4,v1.0.41patch2,0
	.dc.s	$80775e0c,2,v1.0.41patch3,0,$8077606c,3,v1.0.41patch4,1
	.dc.s	$8076e4b4,1,v1.0.31patch7,0,$8076e2e8,4,v1.0.31patch8,1
	.dc.s	$80769f1c,2,v1.00_mediaopen_patch,1,$8076b640,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.2.52check:
	.dc.s	$8078d444,2,v1.2.52check1,1,$8079af14,3,v1.2.52check2,0
	.dc.s	$8079afa4,3,v1.2.52check3,1,$8079af44,3,v1.2.52check4,0
	.dc.s	$8079afd8,2,v1.2.52check5,1,$80795060,5,v1.2.52check6,0
	.dc.s	$807957e0,3,v1.2.52check7,0,$80794eb0,4,v1.2.52check8,0
	.dc.s	$80795134,3,v1.2.52check9,0,$80795534,3,v1.2.52check10,1
	.dc.s	$80791980,1,rc1_bug_check,1,$8076123c,4,v1.2.52check11,0
	.dc.s	$80761078,5,v1.2.52check12,1,$8078eb80,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.2.52patch:
	.dc.s	$8078d444,2,v1.2.52patch1,1,$8079af14,3,v1.2.52patch2,0
	.dc.s	$8079afa4,3,v1.2.52patch3,1,$8079af44,3,v1.2.52patch4,0
	.dc.s	$8079afd8,2,v1.2.52patch5,1,$80795060,5,v1.2.52patch6,0
	.dc.s	$807957e0,3,v1.2.52patch7,0,$80794eb0,4,v1.2.52patch8,0
	.dc.s	$80795134,3,v1.2.52patch9,0,$80795534,3,v1.2.52patch10,1
	.dc.s	$80791980,$16,rc1_bug_fix,1,$8076123c,4,v1.2.52patch11,0
	.dc.s	$80761078,5,v1.2.52patch12,1,$8078eb80,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.2.57check:
	.dc.s	$8078d484,2,v1.2.52check1,1,$8079b094,3,v1.2.57check1,0
	.dc.s	$8079b124,3,v1.2.57check2,1,$8079b0c4,3,v1.2.57check3,0
	.dc.s	$8079b158,2,v1.2.57check4,1,$80795168,4,v1.2.57check6,0
	.dc.s	$807958e0,3,v1.2.57check7,0,$80794f70,4,v1.2.57check8,0
	.dc.s	$80795228,3,v1.2.57check9,0,$80795634,3,v1.2.57check10,1
	.dc.s	$807919c0,1,rc1_bug_check,1,$8076123c,4,v1.2.52check11,0
	.dc.s	$80761078,5,v1.2.52check12,1,$8078ebc0,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.2.57patch:
	.dc.s	$8078d484,2,v1.2.52patch1,1,$8079b094,3,v1.2.57patch1,0
	.dc.s	$8079b124,3,v1.2.57patch2,1,$8079b0c4,3,v1.2.57patch3,0
	.dc.s	$8079b158,2,v1.2.57patch4,1,$80795168,4,v1.2.57patch6,0
	.dc.s	$807958e0,3,v1.2.57patch7,0,$80794f70,4,v1.2.57patch8,0
	.dc.s	$80795228,3,v1.2.57patch9,0,$80795634,3,v1.2.57patch10,1
	.dc.s	$807919c0,$16,rc1_bug_fix,1,$8076123c,4,v1.2.52patch11,0
	.dc.s	$80761078,5,v1.2.52patch12,1,$8078ebc0,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.2.59check:
	.dc.s	$8078d484,2,v1.2.52check1,1,$8079b094,3,v1.2.59check1,0
	.dc.s	$8079b124,3,v1.2.59check2,1,$8079b0c4,3,v1.2.59check3,0
	.dc.s	$8079b158,2,v1.2.59check4,1,$8079516c,3,v1.2.59check6,0
	.dc.s	$807958e0,3,v1.2.59check7,0,$80794f70,4,v1.2.59check8,0
	.dc.s	$80795228,3,v1.2.59check9,0,$80795634,3,v1.2.59check10,1
	.dc.s	$807919c0,1,rc1_bug_check,1,$8076123c,4,v1.2.52check11,0
	.dc.s	$80761078,5,v1.2.52check12,1,$8078ebc0,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.2.59patch:
	.dc.s	$8078d484,2,v1.2.52patch1,1,$8079b094,3,v1.2.59patch1,0
	.dc.s	$8079b124,3,v1.2.59patch2,1,$8079b0c4,3,v1.2.59patch3,0
	.dc.s	$8079b158,2,v1.2.59patch4,1,$8079516c,3,v1.2.59patch6,0
	.dc.s	$807958e0,3,v1.2.59patch7,0,$80794f70,4,v1.2.59patch8,0
	.dc.s	$80795228,3,v1.2.59patch9,0,$80795634,3,v1.2.59patch10,1
	.dc.s	$807919c0,$16,rc1_bug_fix,1,$8076123c,4,v1.2.52patch11,0
	.dc.s	$80761078,5,v1.2.52patch12,1,$8078ebc0,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.2.61check:
	.dc.s	$8079b0f4,3,v1.2.61check1,0,$8079b124,3,v1.2.61check2,1
	.dc.s	$8079b184,3,v1.2.61check3,0,$8079b1b8,2,v1.2.61check4,1
	.dc.s	$807951cc,3,v1.2.61check6,0,$80795940,3,v1.2.61check7,0
	.dc.s	$80794fd0,4,v1.2.61check8,0,$80795288,3,v1.2.61check9,0
	.dc.s	$80795694,3,v1.2.61check10,1,$8076123c,4,v1.2.52check11,0
	.dc.s	$80761078,5,v1.2.52check12,1,$8078ebc0,2,v1.00_createdma_check,1
	.dc.s	0,0,0,0
v1.2.61patch:
	.dc.s	$8079b0f4,3,v1.2.61patch1,0,$8079b124,3,v1.2.61patch2,1
	.dc.s	$8079b184,3,v1.2.61patch3,0,$8079b1b8,2,v1.2.61patch4,1
	.dc.s	$807951cc,3,v1.2.61patch6,0,$80795940,3,v1.2.61patch7,0
	.dc.s	$80794fd0,4,v1.2.61patch8,0,$80795288,3,v1.2.61patch9,0
	.dc.s	$80795694,3,v1.2.61patch10,1,$8076123c,4,v1.2.52patch11,0
	.dc.s	$80761078,5,v1.2.52patch12,1,$8078ebc0,2,createdma_patch,1
	.dc.s	0,0,0,0
v1.3.40check:
	.dc.s	$8079c4b4,3,v1.3.40check1,0,$8079c4e4,3,v1.3.40check2,1
	.dc.s	$8079c544,3,v1.3.40check3,0,$8079c578,2,v1.3.40check4,1
	.dc.s	$8078e8e0,2,v1.00_createdma_check,1,0,0,0,0
v1.3.40patch:
	.dc.s	$8079c4b4,3,v1.3.40patch1,0,$8079c4e4,3,v1.3.40patch2,1
	.dc.s	$8079c544,3,v1.3.40patch3,0,$8079c578,2,v1.3.40patch4,1
	.dc.s	$8078e8e0,2,createdma_patch,1,0,0,0,0
v1.3.16check:
	.dc.s	$8078e0a0,2,SDK_createdma_check,1,$80794b38,4,SDK_startread_check,1
	.dc.s	0,0,0,0
v1.3.16patch:
	.dc.s	$8078e0a0,2,createdma_patch,1,$80794b38,4,startread_patch,1
	.dc.s	0,0,0,0
v1.0.31check1:
	.dc.s	$205d9007
v1.0.31check2:
	.dc.w	$9085,$b802
	; bra	eq,$00000e5e,nop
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
	.dc.w	$9185,$b802
	; bra	le,$00000e96,nop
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
	mv_s	#$800002a0,r5
{	jsr	(r5)
	mv_s	r3,r4
}
	mv_s	#0,r1
v1.0.37check7:
	mv_s	#1,r0
	nop
v1.0.37check8:
	mv_s	#1,r0
	mv_s	#$800002a0,r5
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
{	jsr	$800002a0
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
{	mv_s	#$80775c80,r8
	addm	r11,r8,r0
}
{	jsr	(r8)
	ld_s	(r29),r29
}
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
	bra	eq,v1.2.52check5,nop
v1.00_mediaopen_patch:
	mv_s	r12,r2
	cmp	#0,r0
	bra	ne,v1.2.52patch5,nop
v1.2.52check1:
	.dc.s	$d82dd84c,$2000909a
v1.2.52patch1:
	.dc.s	$d82dd84c,$2000901a
	.nocache
v1.2.52check2:
	mv_s	#$f0023a38,r2
	mv_s	#orig_mpeXi_length,r3
	.cache
v1.2.52patch2:
	mv_s	#new_mpe0i,r2
	mv_s	#new_mpeXi_length,r3
v1.2.52check3:
	mv_s	#$f0024598,r2
	mv_s	#orig_mpeXi_length,r3
v1.2.52patch3:
	mv_s	#new_mpeXi,r2
	mv_s	#new_mpeXi_length,r3
v1.2.52check4:
	mv_s	#$f0023f58,r2
	mv_s	#orig_mpeXjump_length,r3
	.nocache
v1.2.52patch4:
	mv_s	#new_mpe0jump,r2
	mv_s	#new_mpeXjump_length,r3
v1.2.52check5:
{	pad
	mv_s	#$f0024ab8,r2
}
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
	mv_s	#orig_mpeXi_length,r3
v1.2.57patch1:
	mv_s	#new_mpe0i,r2
	mv_s	#new_mpeXi_length,r3
	.nocache
v1.2.57check2:
	mv_s	#$f00247b8,r2
	mv_s	#orig_mpeXi_length,r3
	.cache
v1.2.57patch2:
	mv_s	#new_mpeXi,r2
	mv_s	#new_mpeXi_length,r3
v1.2.57check3:
	mv_s	#$f0024178,r2
	mv_s	#orig_mpeXjump_length,r3
v1.2.57patch3:
	mv_s	#new_mpe0jump,r2
	mv_s	#new_mpeXjump_length,r3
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
	mv_s	#orig_mpeXi_length,r3
v1.2.59patch1:
	mv_s	#new_mpe0i,r2
	mv_s	#new_mpeXi_length,r3
	.nocache
v1.2.59check2:
	mv_s	#$f00247d8,r2
	mv_s	#orig_mpeXi_length,r3
	.cache
v1.2.59patch2:
	mv_s	#new_mpeXi,r2
	mv_s	#new_mpeXi_length,r3
v1.2.59check3:
	mv_s	#$f0024198,r2
	mv_s	#orig_mpeXjump_length,r3
v1.2.59patch3:
	mv_s	#new_mpe0jump,r2
	mv_s	#new_mpeXjump_length,r3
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
v1.2.61check1:
	mv_s	#$f0023cf8,r2
	mv_s	#orig61_mpeXi_length,r3
	.cache
v1.2.61patch1:
	mv_s	#new_mpe0i,r2
	mv_s	#new_mpeXi_length,r3
v1.2.61check2:
	mv_s	#$f0024208,r2
	mv_s	#orig_mpeXjump_length,r3
v1.2.61patch2:
	mv_s	#new_mpe0jump,r2
	mv_s	#new_mpeXjump_length,r3
v1.2.61check3:
	mv_s	#$f0024848,r2
	mv_s	#orig61_mpeXi_length,r3
	.nocache
v1.2.61patch3:
	mv_s	#new_mpeXi,r2
	mv_s	#new_mpeXi_length,r3
v1.2.61check4:
{	pad
	mv_s	#$f0024d58,r2
}
v1.2.61patch4:
{	pad
	mv_s	#new_mpeXjump,r2
}
	.cache
v1.2.61check6:
	mv_s	#$80794e60,r12
	jsr	(r5)
	st_s	r11,(r29)
v1.2.61patch6:
	mv_s	#_Dvd_LSNToPSN,r12
	jsr	(r5)
	st_s	r11,(r29)
v1.2.61check7:
	mv_s	#$80794e60,r29
	jsr	(r29)
	sub	r11,r0
	.nocache
v1.2.61patch7:
	mv_s	#_Dvd_LSNToPSN,r29
	jsr	(r29)
	sub	r11,r0
	.cache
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
v1.2.61patch9:
	mv_s	#$80782440,r10
	mv_s	#_start_read,r8
	.nocache
v1.2.61check10:
	mv_s	#$80795304,r18
	jsr	(r18)
	mv_s	r1,r14
	.cache
v1.2.61patch10:
	mv_s	#_Dvd_initDrive,r18
	jsr	(r18)
	mv_s	r1,r14
	.nocache
v1.2.52check11:
	mv_s	r3,r4
	mv_s	#1,r0
	mv_s	#$80006240,r6
	jsr	(r6)
	mv_s	#0,r1
	.cache
v1.2.52check12:
	mv_s	#1,r0
	mv_s	#$80006240,r6
	jsr	(r6)
	mv_s	#0,r1
	mv_s	#$8076109a,r3
	.nocache
v1.2.52patch11:
	.dc.w	$9401,$b600
	; mv_s.l	#1,r0
	mv_s	r3,r4
	jsr	$80006240
	mv_s	#0,r1
	.cache
v1.2.52patch12:
	mv_s	#0,r1
	mv_s	#$8076109a,r3
	.dc.w	$9401,$b600
	; mv_s.l	#1,r0
	jsr	$80006240,nop
	.nocache
v1.3.40check1:
	mv_s	#$f0025758,r2
	mv_s	#orig61_mpeXi_length,r3
	.cache
v1.3.40patch1:
	mv_s	#new_mpe0i,r2
	mv_s	#new_mpeXi_length,r3
v1.3.40check2:
	mv_s	#$f0025c68,r2
	mv_s	#orig_mpeXjump_length,r3
v1.3.40patch2:
	mv_s	#new_mpe0jump,r2
	mv_s	#new_mpeXjump_length,r3
v1.3.40check3:
	mv_s	#$f00262a8,r2
	mv_s	#orig61_mpeXi_length,r3
	.nocache
v1.3.40patch3:
	mv_s	#new_mpeXi,r2
	mv_s	#new_mpeXi_length,r3
v1.3.40check4:
{	pad
	mv_s	#$f00267b8,r2
}
v1.3.40patch4:
{	pad
	mv_s	#new_mpeXjump,r2
}
v1.3.40check5:
	ld_s	rz,r29
	sub	#16,r31
	st_v	v7,(r31)
{	mv_s	r31,r30
	sub	#48,r31
}
{	st_v	v3,(r31)
	sub	#16,r31
}
	.cache
v1.00_createdma_check:
v1.02_createdma_check:
v1.03_createdma_check:
	ld_s	rz,r29
	sub	#16,r31
	st_v	v7,(r31)
SDK_createdma_check:
	.dc.s	$d11d161f,$97fcac10
SDK_startread_check:
	sub	#16,r31
{	st_v	v7,(r31)
	sub	#48,r31
}
createdma_patch:
	jmp	_createDMAregs,nop
	nop
	nop
startread_patch:
	jmp	_start_read
	nop
	nop
	nop
	nop
rc1_bug_check:
	sub	#16,r31
	ld_s	rz,r15
rc1_bug_fix:
rc1_HALCommHandler:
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
	bra	ne,`L9_1468,nop
{	ld_v	(r31),v3
	add	#16,r31
}
{	ld_v	(r31),v1
	add	#16,r31
}
	ld_v	(r31),v0
	add	#16,r31
	rts	nop
`L9_1468:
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
	.dc.w	$8100
	; nop
rc1_HALCommHandler_end:

	.endif
