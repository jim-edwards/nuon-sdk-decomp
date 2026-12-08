; sbrk.s: VM Labs' C library sbrk, which grows the heap.
	.import	_heap_start
	.import	_heap_start
	.export	_sbrk
	.export	_set_heaptop
	.export	_get_heaptop

	.import	_heap_start
	.export	_sbrk
	.export	_set_heaptop
	.export	_get_heaptop

	.segment	text

_sbrk:
	mv_s	#__heap_end,r1
	ld_s	(r1),r2
	nop
	cmp	#0,r2
	bra	ne,`L1_16,nop
	mv_s	#_heap_start,r2
`L1_16:
	add	r0,r2,r3
	mv_s	#__heap_max,r4
	ld_s	(r4),r4
	add	r0,r2,r3
	cmp	r3,r4
	bra	cs,`L1_42,nop
	sub	r2,r31,r8
	sub	r3,r31,r9
	eor	r8,r9,r10
	bra	mi,`L1_42,nop
	rts
	st_s	r3,(r1)
	mv_s	r2,r0
`L1_42:
	rts
	mv_s	#0,r0
	nop
_set_heaptop:
	mv_s	#__heap_max,r1
	ld_s	(r1),r2
	rts
	st_s	r0,(r1)
	mv_s	r2,r0
_get_heaptop:
	mv_s	#__heap_end,r1
	rts
	ld_s	(r1),r0
	nop

	.segment	data

__heap_end:
	.dc.s	0
__heap_max:
	.dc.s	$80750000
