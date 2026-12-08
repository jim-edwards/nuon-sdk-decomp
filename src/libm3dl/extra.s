; extra.s: libm3dl's extra, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.export	_MPR_mpeinfo
	.export	_MPT_TransformMatrix
	.export	_MPT_Tx
	.export	_MPT_Ty
	.export	_MPT_Tz
	.export	_MPT_ScaleX
	.export	_MPT_ScaleY
	.export	_MPT_OffX
	.export	_MPT_OffY
	.export	_MPT_NearZ
	.export	_MPT_FarZ
	.export	_MPT_FogNZ
	.export	_MPT_FogMulZ
	.export	_MPT_Ambient
	.export	_MPT_MatrixStack

	.segment	data
	.align.v

_MPT_Ambient:
	.ds.s	1
_MPT_MatrixStack:
	.ds.s	1

	.segment	intdata
	.align.v

_MPR_mpeinfo:
_MPR_startmpe:
	.ds.b	2
_MPR_endmpe:
	.ds.b	2
_MPR_actmpe:
	.ds.s	3
_MPT_TransformMatrix:
	.ds.s	3
_MPT_Tx:
	.ds.s	4
_MPT_Ty:
	.ds.s	4
_MPT_Tz:
	.ds.s	1
_MPT_ScaleX:
	.ds.s	1
_MPT_ScaleY:
	.ds.s	1
_MPT_OffX:
	.ds.s	1
_MPT_OffY:
	.ds.s	1
_MPT_NearZ:
	.ds.s	1
_MPT_FarZ:
	.ds.s	1
_MPT_FogNZ:
	.ds.s	1
_MPT_FogMulZ:
	.ds.s	1
