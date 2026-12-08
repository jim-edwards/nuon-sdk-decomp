; crtend.s: what programs end with: the end of the constructor and
; destructor lists, the heap's start, and the sizes of VM Labs' BIOS patch
; code. Written from SDK release 2's crtend.o with tools/nuon-asmsrc.py.

	.export	orig_mpeXi_length
	.export	orig61_mpeXi_length
	.export	new_mpeXi_length
	.export	orig_mpeXjump_length
	.export	new_mpeXjump_length

orig_mpeXi_length = $520
orig61_mpeXi_length = $510
new_mpeXi_length = $540
orig_mpeXjump_length = $40
new_mpeXjump_length = $40

	.segment	ctors

	.dc.s	0

	.segment	dtors

	.dc.s	0

	.segment	heap
	.align	32

	.ds.s	1
