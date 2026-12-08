; mprinltb.s: libm3dl's mprinltb, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	MPR_AlphaBackup
	.import	MPR_DGRBA
	.import	MPR_DUVZ
	.import	MPR_ExtraColor
	.import	MPR_InnerT
	.import	MPR_RecipLUT
	.import	MPR_TransPix
	.import	MPR_WXCLXHYCTY
	.import	_dummy_size
	.import	_dummy_start
	.import	_inn021_size
	.import	_inn021_start
	.import	_inn023_size
	.import	_inn023_start
	.import	_inn024_size
	.import	_inn024_start
	.import	_inn026_size
	.import	_inn026_start
	.import	_inn029_size
	.import	_inn029_start
	.import	_inn02B_size
	.import	_inn02B_start
	.import	_inn02C_size
	.import	_inn02C_start
	.import	_inn02E_size
	.import	_inn02E_start
	.import	_inn031_size
	.import	_inn031_start
	.import	_inn033_size
	.import	_inn033_start
	.import	_inn034_size
	.import	_inn034_start
	.import	_inn036_size
	.import	_inn036_start
	.import	_inn039_size
	.import	_inn039_start
	.import	_inn03B_size
	.import	_inn03B_start
	.import	_inn03C_size
	.import	_inn03C_start
	.import	_inn03E_size
	.import	_inn03E_start
	.import	_inn061_size
	.import	_inn061_start
	.import	_inn063_size
	.import	_inn063_start
	.import	_inn064_size
	.import	_inn064_start
	.import	_inn066_size
	.import	_inn066_start
	.import	_inn06B_size
	.import	_inn06B_start
	.import	_inn06E_size
	.import	_inn06E_start
	.import	_inn071_size
	.import	_inn071_start
	.import	_inn073_size
	.import	_inn073_start
	.import	_inn074_size
	.import	_inn074_start
	.import	_inn076_size
	.import	_inn076_start
	.import	_inn07B_size
	.import	_inn07B_start
	.import	_inn07E_size
	.import	_inn07E_start
	.import	_inn080_size
	.import	_inn080_start
	.import	_inn084_size
	.import	_inn084_start
	.import	_inn0A1_size
	.import	_inn0A1_start
	.import	_inn0A3_size
	.import	_inn0A3_start
	.import	_inn0A4_size
	.import	_inn0A4_start
	.import	_inn0A6_size
	.import	_inn0A6_start
	.import	_inn0A9_size
	.import	_inn0A9_start
	.import	_inn0AB_size
	.import	_inn0AB_start
	.import	_inn0AC_size
	.import	_inn0AC_start
	.import	_inn0AE_size
	.import	_inn0AE_start
	.import	_inn0B1_size
	.import	_inn0B1_start
	.import	_inn0B3_size
	.import	_inn0B3_start
	.import	_inn0B4_size
	.import	_inn0B4_start
	.import	_inn0B6_size
	.import	_inn0B6_start
	.import	_inn0B9_size
	.import	_inn0B9_start
	.import	_inn0BB_size
	.import	_inn0BB_start
	.import	_inn0BC_size
	.import	_inn0BC_start
	.import	_inn0BE_size
	.import	_inn0BE_start
	.import	_inn0E1_size
	.import	_inn0E1_start
	.import	_inn0E3_size
	.import	_inn0E3_start
	.import	_inn0E4_size
	.import	_inn0E4_start
	.import	_inn0E6_size
	.import	_inn0E6_start
	.import	_inn0EB_size
	.import	_inn0EB_start
	.import	_inn0EE_size
	.import	_inn0EE_start
	.import	_inn0F1_size
	.import	_inn0F1_start
	.import	_inn0F3_size
	.import	_inn0F3_start
	.import	_inn0F4_size
	.import	_inn0F4_start
	.import	_inn0F6_size
	.import	_inn0F6_start
	.import	_inn0FB_size
	.import	_inn0FB_start
	.import	_inn0FE_size
	.import	_inn0FE_start
	.import	_inn121_size
	.import	_inn121_start
	.import	_inn123_size
	.import	_inn123_start
	.import	_inn124_size
	.import	_inn124_start
	.import	_inn126_size
	.import	_inn126_start
	.import	_inn129_size
	.import	_inn129_start
	.import	_inn12B_size
	.import	_inn12B_start
	.import	_inn12C_size
	.import	_inn12C_start
	.import	_inn12E_size
	.import	_inn12E_start
	.import	_inn131_size
	.import	_inn131_start
	.import	_inn133_size
	.import	_inn133_start
	.import	_inn134_size
	.import	_inn134_start
	.import	_inn136_size
	.import	_inn136_start
	.import	_inn139_size
	.import	_inn139_start
	.import	_inn13B_size
	.import	_inn13B_start
	.import	_inn13C_size
	.import	_inn13C_start
	.import	_inn13E_size
	.import	_inn13E_start
	.import	_inn161_size
	.import	_inn161_start
	.import	_inn163_size
	.import	_inn163_start
	.import	_inn164_size
	.import	_inn164_start
	.import	_inn166_size
	.import	_inn166_start
	.import	_inn16B_size
	.import	_inn16B_start
	.import	_inn16E_size
	.import	_inn16E_start
	.import	_inn171_size
	.import	_inn171_start
	.import	_inn173_size
	.import	_inn173_start
	.import	_inn174_size
	.import	_inn174_start
	.import	_inn176_size
	.import	_inn176_start
	.import	_inn17B_size
	.import	_inn17B_start
	.import	_inn17E_size
	.import	_inn17E_start
	.import	_inn180_size
	.import	_inn180_start
	.import	_inn184_size
	.import	_inn184_start
	.import	_inn1A1_size
	.import	_inn1A1_start
	.import	_inn1A3_size
	.import	_inn1A3_start
	.import	_inn1A4_size
	.import	_inn1A4_start
	.import	_inn1A6_size
	.import	_inn1A6_start
	.import	_inn1A9_size
	.import	_inn1A9_start
	.import	_inn1AB_size
	.import	_inn1AB_start
	.import	_inn1AC_size
	.import	_inn1AC_start
	.import	_inn1AE_size
	.import	_inn1AE_start
	.import	_inn1B1_size
	.import	_inn1B1_start
	.import	_inn1B3_size
	.import	_inn1B3_start
	.import	_inn1B4_size
	.import	_inn1B4_start
	.import	_inn1B6_size
	.import	_inn1B6_start
	.import	_inn1B9_size
	.import	_inn1B9_start
	.import	_inn1BB_size
	.import	_inn1BB_start
	.import	_inn1BC_size
	.import	_inn1BC_start
	.import	_inn1BE_size
	.import	_inn1BE_start
	.import	_inn1E1_size
	.import	_inn1E1_start
	.import	_inn1E3_size
	.import	_inn1E3_start
	.import	_inn1E4_size
	.import	_inn1E4_start
	.import	_inn1E6_size
	.import	_inn1E6_start
	.import	_inn1EB_size
	.import	_inn1EB_start
	.import	_inn1EE_size
	.import	_inn1EE_start
	.import	_inn1F1_size
	.import	_inn1F1_start
	.import	_inn1F3_size
	.import	_inn1F3_start
	.import	_inn1F4_size
	.import	_inn1F4_start
	.import	_inn1F6_size
	.import	_inn1F6_start
	.import	_inn1FB_size
	.import	_inn1FB_start
	.import	_inn1FE_size
	.import	_inn1FE_start
	.import	_inn221_size
	.import	_inn221_start
	.import	_inn223_size
	.import	_inn223_start
	.import	_inn224_size
	.import	_inn224_start
	.import	_inn226_size
	.import	_inn226_start
	.import	_inn229_size
	.import	_inn229_start
	.import	_inn22B_size
	.import	_inn22B_start
	.import	_inn22C_size
	.import	_inn22C_start
	.import	_inn22E_size
	.import	_inn22E_start
	.import	_inn231_size
	.import	_inn231_start
	.import	_inn233_size
	.import	_inn233_start
	.import	_inn234_size
	.import	_inn234_start
	.import	_inn236_size
	.import	_inn236_start
	.import	_inn239_size
	.import	_inn239_start
	.import	_inn23B_size
	.import	_inn23B_start
	.import	_inn23C_size
	.import	_inn23C_start
	.import	_inn23E_size
	.import	_inn23E_start
	.import	_inn261_size
	.import	_inn261_start
	.import	_inn263_size
	.import	_inn263_start
	.import	_inn264_size
	.import	_inn264_start
	.import	_inn266_size
	.import	_inn266_start
	.import	_inn26B_size
	.import	_inn26B_start
	.import	_inn26E_size
	.import	_inn26E_start
	.import	_inn271_size
	.import	_inn271_start
	.import	_inn273_size
	.import	_inn273_start
	.import	_inn274_size
	.import	_inn274_start
	.import	_inn276_size
	.import	_inn276_start
	.import	_inn27B_size
	.import	_inn27B_start
	.import	_inn27E_size
	.import	_inn27E_start
	.import	_inn280_size
	.import	_inn280_start
	.import	_inn284_size
	.import	_inn284_start
	.import	_inn2A1_size
	.import	_inn2A1_start
	.import	_inn2A3_size
	.import	_inn2A3_start
	.import	_inn2A4_size
	.import	_inn2A4_start
	.import	_inn2A6_size
	.import	_inn2A6_start
	.import	_inn2A9_size
	.import	_inn2A9_start
	.import	_inn2AB_size
	.import	_inn2AB_start
	.import	_inn2AC_size
	.import	_inn2AC_start
	.import	_inn2AE_size
	.import	_inn2AE_start
	.import	_inn2B1_size
	.import	_inn2B1_start
	.import	_inn2B3_size
	.import	_inn2B3_start
	.import	_inn2B4_size
	.import	_inn2B4_start
	.import	_inn2B6_size
	.import	_inn2B6_start
	.import	_inn2B9_size
	.import	_inn2B9_start
	.import	_inn2BB_size
	.import	_inn2BB_start
	.import	_inn2BC_size
	.import	_inn2BC_start
	.import	_inn2BE_size
	.import	_inn2BE_start
	.import	_inn2E1_size
	.import	_inn2E1_start
	.import	_inn2E3_size
	.import	_inn2E3_start
	.import	_inn2E4_size
	.import	_inn2E4_start
	.import	_inn2E6_size
	.import	_inn2E6_start
	.import	_inn2EB_size
	.import	_inn2EB_start
	.import	_inn2EE_size
	.import	_inn2EE_start
	.import	_inn2F1_size
	.import	_inn2F1_start
	.import	_inn2F3_size
	.import	_inn2F3_start
	.import	_inn2F4_size
	.import	_inn2F4_start
	.import	_inn2F6_size
	.import	_inn2F6_start
	.import	_inn2FB_size
	.import	_inn2FB_start
	.import	_inn2FE_size
	.import	_inn2FE_start
	.export	MPR_INTable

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
PIX_MPEG = 0
PIX_4B = 1
PIX_16B = 2
PIX_8B = 3
PIX_32B = 4
PIX_16B_WITHZ = 5
PIX_32B_WITHZ = 6
MPR_dummy = $20300da8
MPR_inn021 = $20300da8
MPR_inn023 = $20300da8
MPR_inn024 = $20300da8
MPR_inn026 = $20300da8
MPR_inn029 = $20300da8
MPR_inn02B = $20300da8
MPR_inn02C = $20300da8
MPR_inn02E = $20300da8
MPR_inn031 = $20300da8
MPR_inn033 = $20300da8
MPR_inn034 = $20300da8
MPR_inn036 = $20300da8
MPR_inn039 = $20300da8
MPR_inn03B = $20300da8
MPR_inn03C = $20300da8
MPR_inn03E = $20300da8
MPR_inn061 = $20300da8
MPR_inn063 = $20300da8
MPR_inn064 = $20300da8
MPR_inn066 = $20300da8
MPR_inn06B = $20300da8
MPR_inn06E = $20300da8
MPR_inn071 = $20300da8
MPR_inn073 = $20300da8
MPR_inn074 = $20300da8
MPR_inn076 = $20300da8
MPR_inn07B = $20300da8
MPR_inn07E = $20300da8
MPR_inn080 = $20300da8
MPR_inn084 = $20300da8
MPR_inn0A1 = $20300da8
MPR_inn0A3 = $20300da8
MPR_inn0A4 = $20300da8
MPR_inn0A6 = $20300da8
MPR_inn0A9 = $20300da8
MPR_inn0AB = $20300da8
MPR_inn0AC = $20300da8
MPR_inn0AE = $20300da8
MPR_inn0B1 = $20300da8
MPR_inn0B3 = $20300da8
MPR_inn0B4 = $20300da8
MPR_inn0B6 = $20300da8
MPR_inn0B9 = $20300da8
MPR_inn0BB = $20300da8
MPR_inn0BC = $20300da8
MPR_inn0BE = $20300da8
MPR_inn0E1 = $20300da8
MPR_inn0E3 = $20300da8
MPR_inn0E4 = $20300da8
MPR_inn0E6 = $20300da8
MPR_inn0EB = $20300da8
MPR_inn0EE = $20300da8
MPR_inn0F1 = $20300da8
MPR_inn0F3 = $20300da8
MPR_inn0F4 = $20300da8
MPR_inn0F6 = $20300da8
MPR_inn0FB = $20300da8
MPR_inn0FE = $20300da8
MPR_inn121 = $20300da8
MPR_inn123 = $20300da8
MPR_inn124 = $20300da8
MPR_inn126 = $20300da8
MPR_inn129 = $20300da8
MPR_inn12B = $20300da8
MPR_inn12C = $20300da8
MPR_inn12E = $20300da8
MPR_inn131 = $20300da8
MPR_inn133 = $20300da8
MPR_inn134 = $20300da8
MPR_inn136 = $20300da8
MPR_inn139 = $20300da8
MPR_inn13B = $20300da8
MPR_inn13C = $20300da8
MPR_inn13E = $20300da8
MPR_inn161 = $20300da8
MPR_inn163 = $20300da8
MPR_inn164 = $20300da8
MPR_inn166 = $20300da8
MPR_inn16B = $20300da8
MPR_inn16E = $20300da8
MPR_inn171 = $20300da8
MPR_inn173 = $20300da8
MPR_inn174 = $20300da8
MPR_inn176 = $20300da8
MPR_inn17B = $20300da8
MPR_inn17E = $20300da8
MPR_inn180 = $20300da8
MPR_inn184 = $20300da8
MPR_inn1A1 = $20300da8
MPR_inn1A3 = $20300da8
MPR_inn1A4 = $20300da8
MPR_inn1A6 = $20300da8
MPR_inn1A9 = $20300da8
MPR_inn1AB = $20300da8
MPR_inn1AC = $20300da8
MPR_inn1AE = $20300da8
MPR_inn1B1 = $20300da8
MPR_inn1B3 = $20300da8
MPR_inn1B4 = $20300da8
MPR_inn1B6 = $20300da8
MPR_inn1B9 = $20300da8
MPR_inn1BB = $20300da8
MPR_inn1BC = $20300da8
MPR_inn1BE = $20300da8
MPR_inn1E1 = $20300da8
MPR_inn1E3 = $20300da8
MPR_inn1E4 = $20300da8
MPR_inn1E6 = $20300da8
MPR_inn1EB = $20300da8
MPR_inn1EE = $20300da8
MPR_inn1F1 = $20300da8
MPR_inn1F3 = $20300da8
MPR_inn1F4 = $20300da8
MPR_inn1F6 = $20300da8
MPR_inn1FB = $20300da8
MPR_inn1FE = $20300da8
MPR_inn221 = $20300da8
MPR_inn223 = $20300da8
MPR_inn224 = $20300da8
MPR_inn226 = $20300da8
MPR_inn229 = $20300da8
MPR_inn22B = $20300da8
MPR_inn22C = $20300da8
MPR_inn22E = $20300da8
MPR_inn231 = $20300da8
MPR_inn233 = $20300da8
MPR_inn234 = $20300da8
MPR_inn236 = $20300da8
MPR_inn239 = $20300da8
MPR_inn23B = $20300da8
MPR_inn23C = $20300da8
MPR_inn23E = $20300da8
MPR_inn261 = $20300da8
MPR_inn263 = $20300da8
MPR_inn264 = $20300da8
MPR_inn266 = $20300da8
MPR_inn26B = $20300da8
MPR_inn26E = $20300da8
MPR_inn271 = $20300da8
MPR_inn273 = $20300da8
MPR_inn274 = $20300da8
MPR_inn276 = $20300da8
MPR_inn27B = $20300da8
MPR_inn27E = $20300da8
MPR_inn280 = $20300da8
MPR_inn284 = $20300da8
MPR_inn2A1 = $20300da8
MPR_inn2A3 = $20300da8
MPR_inn2A4 = $20300da8
MPR_inn2A6 = $20300da8
MPR_inn2A9 = $20300da8
MPR_inn2AB = $20300da8
MPR_inn2AC = $20300da8
MPR_inn2AE = $20300da8
MPR_inn2B1 = $20300da8
MPR_inn2B3 = $20300da8
MPR_inn2B4 = $20300da8
MPR_inn2B6 = $20300da8
MPR_inn2B9 = $20300da8
MPR_inn2BB = $20300da8
MPR_inn2BC = $20300da8
MPR_inn2BE = $20300da8
MPR_inn2E1 = $20300da8
MPR_inn2E3 = $20300da8
MPR_inn2E4 = $20300da8
MPR_inn2E6 = $20300da8
MPR_inn2EB = $20300da8
MPR_inn2EE = $20300da8
MPR_inn2F1 = $20300da8
MPR_inn2F3 = $20300da8
MPR_inn2F4 = $20300da8
MPR_inn2F6 = $20300da8
MPR_inn2FB = $20300da8
MPR_inn2FE = $20300da8

	.segment	data
	.align.sv

MPR_INTable:
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn021_start,_inn021_size,_dummy_start,_dummy_size,_inn023_start,_inn023_size
	.dc.s	_inn024_start,_inn024_size,_dummy_start,_dummy_size,_inn026_start,_inn026_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn029_start,_inn029_size,_dummy_start,_dummy_size,_inn02B_start,_inn02B_size
	.dc.s	_inn02C_start,_inn02C_size,_dummy_start,_dummy_size,_inn02E_start,_inn02E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn031_start,_inn031_size,_dummy_start,_dummy_size,_inn033_start,_inn033_size
	.dc.s	_inn034_start,_inn034_size,_dummy_start,_dummy_size,_inn036_start,_inn036_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn039_start,_inn039_size,_dummy_start,_dummy_size,_inn03B_start,_inn03B_size
	.dc.s	_inn03C_start,_inn03C_size,_dummy_start,_dummy_size,_inn03E_start,_inn03E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn061_start,_inn061_size,_dummy_start,_dummy_size,_inn063_start,_inn063_size
	.dc.s	_inn064_start,_inn064_size,_dummy_start,_dummy_size,_inn066_start,_inn066_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn06B_start,_inn06B_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn06E_start,_inn06E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn071_start,_inn071_size,_dummy_start,_dummy_size,_inn073_start,_inn073_size
	.dc.s	_inn074_start,_inn074_size,_dummy_start,_dummy_size,_inn076_start,_inn076_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn07B_start,_inn07B_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn07E_start,_inn07E_size,_dummy_start,_dummy_size
	.dc.s	_inn080_start,_inn080_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_inn084_start,_inn084_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn0A1_start,_inn0A1_size,_dummy_start,_dummy_size,_inn0A3_start,_inn0A3_size
	.dc.s	_inn0A4_start,_inn0A4_size,_dummy_start,_dummy_size,_inn0A6_start,_inn0A6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn0A9_start,_inn0A9_size,_dummy_start,_dummy_size,_inn0AB_start,_inn0AB_size
	.dc.s	_inn0AC_start,_inn0AC_size,_dummy_start,_dummy_size,_inn0AE_start,_inn0AE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn0B1_start,_inn0B1_size,_dummy_start,_dummy_size,_inn0B3_start,_inn0B3_size
	.dc.s	_inn0B4_start,_inn0B4_size,_dummy_start,_dummy_size,_inn0B6_start,_inn0B6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn0B9_start,_inn0B9_size,_dummy_start,_dummy_size,_inn0BB_start,_inn0BB_size
	.dc.s	_inn0BC_start,_inn0BC_size,_dummy_start,_dummy_size,_inn0BE_start,_inn0BE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn0E1_start,_inn0E1_size,_dummy_start,_dummy_size,_inn0E3_start,_inn0E3_size
	.dc.s	_inn0E4_start,_inn0E4_size,_dummy_start,_dummy_size,_inn0E6_start,_inn0E6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn0EB_start,_inn0EB_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn0EE_start,_inn0EE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn0F1_start,_inn0F1_size,_dummy_start,_dummy_size,_inn0F3_start,_inn0F3_size
	.dc.s	_inn0F4_start,_inn0F4_size,_dummy_start,_dummy_size,_inn0F6_start,_inn0F6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn0FB_start,_inn0FB_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn0FE_start,_inn0FE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn121_start,_inn121_size,_dummy_start,_dummy_size,_inn123_start,_inn123_size
	.dc.s	_inn124_start,_inn124_size,_dummy_start,_dummy_size,_inn126_start,_inn126_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn129_start,_inn129_size,_dummy_start,_dummy_size,_inn12B_start,_inn12B_size
	.dc.s	_inn12C_start,_inn12C_size,_dummy_start,_dummy_size,_inn12E_start,_inn12E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn131_start,_inn131_size,_dummy_start,_dummy_size,_inn133_start,_inn133_size
	.dc.s	_inn134_start,_inn134_size,_dummy_start,_dummy_size,_inn136_start,_inn136_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn139_start,_inn139_size,_dummy_start,_dummy_size,_inn13B_start,_inn13B_size
	.dc.s	_inn13C_start,_inn13C_size,_dummy_start,_dummy_size,_inn13E_start,_inn13E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn161_start,_inn161_size,_dummy_start,_dummy_size,_inn163_start,_inn163_size
	.dc.s	_inn164_start,_inn164_size,_dummy_start,_dummy_size,_inn166_start,_inn166_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn16B_start,_inn16B_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn16E_start,_inn16E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn171_start,_inn171_size,_dummy_start,_dummy_size,_inn173_start,_inn173_size
	.dc.s	_inn174_start,_inn174_size,_dummy_start,_dummy_size,_inn176_start,_inn176_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn17B_start,_inn17B_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn17E_start,_inn17E_size,_dummy_start,_dummy_size
	.dc.s	_inn180_start,_inn180_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_inn184_start,_inn184_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn1A1_start,_inn1A1_size,_dummy_start,_dummy_size,_inn1A3_start,_inn1A3_size
	.dc.s	_inn1A4_start,_inn1A4_size,_dummy_start,_dummy_size,_inn1A6_start,_inn1A6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn1A9_start,_inn1A9_size,_dummy_start,_dummy_size,_inn1AB_start,_inn1AB_size
	.dc.s	_inn1AC_start,_inn1AC_size,_dummy_start,_dummy_size,_inn1AE_start,_inn1AE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn1B1_start,_inn1B1_size,_dummy_start,_dummy_size,_inn1B3_start,_inn1B3_size
	.dc.s	_inn1B4_start,_inn1B4_size,_dummy_start,_dummy_size,_inn1B6_start,_inn1B6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn1B9_start,_inn1B9_size,_dummy_start,_dummy_size,_inn1BB_start,_inn1BB_size
	.dc.s	_inn1BC_start,_inn1BC_size,_dummy_start,_dummy_size,_inn1BE_start,_inn1BE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn1E1_start,_inn1E1_size,_dummy_start,_dummy_size,_inn1E3_start,_inn1E3_size
	.dc.s	_inn1E4_start,_inn1E4_size,_dummy_start,_dummy_size,_inn1E6_start,_inn1E6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn1EB_start,_inn1EB_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn1EE_start,_inn1EE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn1F1_start,_inn1F1_size,_dummy_start,_dummy_size,_inn1F3_start,_inn1F3_size
	.dc.s	_inn1F4_start,_inn1F4_size,_dummy_start,_dummy_size,_inn1F6_start,_inn1F6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn1FB_start,_inn1FB_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn1FE_start,_inn1FE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn221_start,_inn221_size,_dummy_start,_dummy_size,_inn223_start,_inn223_size
	.dc.s	_inn224_start,_inn224_size,_dummy_start,_dummy_size,_inn226_start,_inn226_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn229_start,_inn229_size,_dummy_start,_dummy_size,_inn22B_start,_inn22B_size
	.dc.s	_inn22C_start,_inn22C_size,_dummy_start,_dummy_size,_inn22E_start,_inn22E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn231_start,_inn231_size,_dummy_start,_dummy_size,_inn233_start,_inn233_size
	.dc.s	_inn234_start,_inn234_size,_dummy_start,_dummy_size,_inn236_start,_inn236_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn239_start,_inn239_size,_dummy_start,_dummy_size,_inn23B_start,_inn23B_size
	.dc.s	_inn23C_start,_inn23C_size,_dummy_start,_dummy_size,_inn23E_start,_inn23E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn261_start,_inn261_size,_dummy_start,_dummy_size,_inn263_start,_inn263_size
	.dc.s	_inn264_start,_inn264_size,_dummy_start,_dummy_size,_inn266_start,_inn266_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn26B_start,_inn26B_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn26E_start,_inn26E_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn271_start,_inn271_size,_dummy_start,_dummy_size,_inn273_start,_inn273_size
	.dc.s	_inn274_start,_inn274_size,_dummy_start,_dummy_size,_inn276_start,_inn276_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn27B_start,_inn27B_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn27E_start,_inn27E_size,_dummy_start,_dummy_size
	.dc.s	_inn280_start,_inn280_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_inn284_start,_inn284_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn2A1_start,_inn2A1_size,_dummy_start,_dummy_size,_inn2A3_start,_inn2A3_size
	.dc.s	_inn2A4_start,_inn2A4_size,_dummy_start,_dummy_size,_inn2A6_start,_inn2A6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn2A9_start,_inn2A9_size,_dummy_start,_dummy_size,_inn2AB_start,_inn2AB_size
	.dc.s	_inn2AC_start,_inn2AC_size,_dummy_start,_dummy_size,_inn2AE_start,_inn2AE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn2B1_start,_inn2B1_size,_dummy_start,_dummy_size,_inn2B3_start,_inn2B3_size
	.dc.s	_inn2B4_start,_inn2B4_size,_dummy_start,_dummy_size,_inn2B6_start,_inn2B6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn2B9_start,_inn2B9_size,_dummy_start,_dummy_size,_inn2BB_start,_inn2BB_size
	.dc.s	_inn2BC_start,_inn2BC_size,_dummy_start,_dummy_size,_inn2BE_start,_inn2BE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn2E1_start,_inn2E1_size,_dummy_start,_dummy_size,_inn2E3_start,_inn2E3_size
	.dc.s	_inn2E4_start,_inn2E4_size,_dummy_start,_dummy_size,_inn2E6_start,_inn2E6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn2EB_start,_inn2EB_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn2EE_start,_inn2EE_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_inn2F1_start,_inn2F1_size,_dummy_start,_dummy_size,_inn2F3_start,_inn2F3_size
	.dc.s	_inn2F4_start,_inn2F4_size,_dummy_start,_dummy_size,_inn2F6_start,_inn2F6_size,_dummy_start,_dummy_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn2FB_start,_inn2FB_size
	.dc.s	_dummy_start,_dummy_size,_dummy_start,_dummy_size,_inn2FE_start,_inn2FE_size,_dummy_start,_dummy_size

	.segment	dummy
	.origin	$20300da8

	ld_s	MPR_InnerT,r0
	nop
	sub	#MPR_INTable,r0,r0
	lsr	#3,r0
	breakpoint
{	addr	#0,rx
	dec	rc0
	sub_sv	v0,v0
}
`L2_14:
	bra	c0ne,`L2_14
	st_pz	v0,(xy)
{	addr	#$10000,rx
	dec	rc0
}
	rts
	nop
	nop

	.segment	inn021
	.origin	$20300da8

{	addr	#0,rx
	dec	rc0
}
`L3_2:
{	bra	c0ne,`L3_2
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r3
}
{	addr	r21,rv
	dec	rc0
	rts
	add	r23,r31
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
}
{	subm	r1,r1,r1
	sub	r0,r0
}

	.segment	inn023
	.origin	$20300da8

	ld_p	(uv),v0
	addr	r20,ru
	lsr	#1,r0
`L4_8:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L4_8
	ld_p	(uv),v0
	sub	r20,#0,r10
}
{	rts
	addm	r23,r31,r31
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r10,ru
	subm	r1,r1,r1
	sub	r0,r0
}

	.segment	inn024
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	subm	r9,r6,r6
	sub	r9,r5
}
`L5_16:
{	bra	c0ne,`L5_16
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	dec	rc0
	addm	r23,r31,r31
	sub	r20,#0,r11
}
{	addr	r21,rv
	sub_p	v2,v0,v1
	rts
}
{	addr	r11,ru
	subm	r1,r1,r1
	neg	r21
}
{	addr	r21,rv
	subm	r0,r0,r0
	neg	r21
}

	.segment	inn026
	.origin	$20300da8

{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v3,v3
}
{	or	#1,<>#3,r13
	subm	r20,r15,r15
}
{	mv_s	r13,r14
	lsr	#1,r0
}
`L6_14:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L6_14
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r11
}
{	rts
	sub_p	v3,v1,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r15,ru
	subm	r1,r1,r1
	sub	r0,r0
}
	mul	r2,r0,>>acshift,r0

	.segment	inn029
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
`L7_34:
{	sub	#9,r13,r14
	mv_s	r28,r4
}
{	as	>>r14,r30,r14
	mul	r15,r4,>>r11,r4
	mv_s	r29,r5
}
{	mul	r15,r5,>>r11,r5
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r4,ru
	ld_w	(r14),r14
	mul	#1,r31,>>acshift,r7
	add	r20,r28
}
{	mvr	r5,rv
	dec	rc0
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
{	bra	c0ne,`L7_34
	add	#1,r13,r11
}
{	rts
	subm	r15,r3,r15
	mv_s	#0,r0
	add	r23,r31
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn02B
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L8_4a:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L8_4a
	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn02C
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
`L9_42:
{	sub	#9,r13,r14
	mv_s	r28,r4
}
{	as	>>r14,r30,r14
	mul	r15,r4,>>r11,r4
	mv_s	r29,r5
}
{	mul	r15,r5,>>r11,r5
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r4,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r5,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
{	bra	c0ne,`L9_42
	add	#1,r13,r11
}
{	sub_p	v2,v1,v1
	subm	r15,r3,r15
	mv_s	r31,r7
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn02E
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L10_52:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L10_52
	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	sub_p	v2,v1,v1
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn031
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L11_54:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L11_54
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	subm	r1,r1,r1
	sub	r0,r0
}

	.segment	inn033
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L12_68:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
}
{	bra	c0ne,`L12_68
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	rts
	sub	r20,#$8000,r11
}
{	addr	r11,ru
	sub	r21,#$8000,r15
	subm	r1,r1,r1
}
{	add	r23,r3,r31
	addr	r15,rv
	subm	r0,r0,r0
}

	.segment	inn034
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	mv_s	#$20000000,r15
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L13_5c:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
	addm	r23,r31,r31
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	sub	r15,r29
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L13_5c
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r15,r30
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	subm	r0,r0,r0
	sub	r1,r1
}

	.segment	inn036
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r11
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	r23,r31,r3
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
	addr	#$ffff0000,rx
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L14_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
	sub	r11,r29
}
{	bra	c0ne,`L14_70
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
	sub	r11,r30
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	rts
	sub	r20,#$8000,r11
}
{	addr	r11,ru
	sub	r21,#$8000,r15
	subm	r1,r1,r1
}
{	add	r23,r3,r31
	addr	r15,rv
	subm	r0,r0,r0
}

	.segment	inn039
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
	sub	#9,r7,r3
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mv_s	r7,r19
}
{	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	mvr	#$ffff8000,rv
}
{	mul	r15,r1,>>r11,r1
	as	>>r3,r30,r3
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
`L15_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r7,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r11,r1
	mv_s	r7,r19
}
{	mul_p	rv,v3,>>#30,v3
	as	>>r3,r30,r3
}
{	mvr	r1,rv
	dec	rc0
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	bra	c0ne,`L15_70
	add_p	v3,v1,v1
	mv_s	r31,r7
	addm	r23,r31,r31
	addr	r0,ru
}
{	rts
	ld_w	(r3),r27
	addr	#$ffff8000,rv
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add	r22,r30
}
{	sub	r22,>>#-1,r30
	subm	r0,r0,r0
	mv_s	#0,r1
}

	.segment	inn03B
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
`L16_80:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
}
{	mv_s	r31,r11
	addr	r11,rv
}
{	bra	c0ne,`L16_80
	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
}
{	add_p	v1,v2,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r20,r28,r28
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	add	r22,r30
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	mv_s	#0,r1
	sub	r22,>>#-1,r30
	subm	r20,r28,r28
}

	.segment	inn03C
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
	sub	#9,r7,r3
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
{	mul	r27,r15,>>r19,r15
	sub_p	v4,v4,v4
}
{	add	#1,r19,r11
	mv_s	#$20000000,r17
}
{	sub	r15,#$40000000,r15
	mv_s	r17,r18
}
{	mul	r27,r15,>>#29,r15
	mv_s	r7,r19
}
{	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	mvr	#$ffff8000,rv
}
{	mul	r15,r1,>>r11,r1
	as	>>r3,r30,r3
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
`L17_78:
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r7,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r11,r1
	mv_s	r7,r19
}
{	mul_p	rv,v3,>>#30,v3
	as	>>r3,r30,r3
}
{	mvr	r1,rv
	dec	rc0
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	bra	c0ne,`L17_78
	add_p	v3,v1,v1
	mv_s	r31,r7
	addm	r23,r31,r31
	addr	r0,ru
}
{	rts
	sub_p	v4,v1,v1
	ld_w	(r3),r27
	addr	#$ffff8000,rv
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add	r22,r30
}
{	sub	r22,>>#-1,r30
	subm	r0,r0,r0
	mv_s	#0,r1
}

	.segment	inn03E
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v4,v4
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
	or	#1,<>#3,r17
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	or	#1,<>#3,r18
}
`L18_88:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	sub_p	v4,v1,v1
	mvr	#$ffff8000,rv
}
{	mv_s	r31,r11
	addr	r11,rv
}
{	bra	c0ne,`L18_88
	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
}
{	add_p	v1,v2,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r20,r28,r28
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	add	r22,r30
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	mv_s	#0,r1
	sub	r22,>>#-1,r30
	subm	r20,r28,r28
}

	.segment	inn061
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L19_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L19_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L19_30:
{	bra	c0eq,`L19_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L19_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L19_4a:
{	bra	c0eq,`L19_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L19_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L19_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	addr	#0,rx
	dec	rc0
}
`L19_7a:
{	bra	c0ne,`L19_7a
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r3
}
{	addr	r21,rv
	dec	rc0
	rts
	add	r23,r31
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
}
{	ld_s	MPR_TransPix,r0
	sub	r1,r1
}

	.segment	inn063
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L20_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L20_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L20_36:
{	bra	c0eq,`L20_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L20_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L20_58:
{	bra	c0eq,`L20_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L20_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L20_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
	ld_p	(uv),v0
	addr	r20,ru
	lsr	#1,r0
`L20_90:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L20_90
	ld_p	(uv),v0
	sub	r20,#0,r10
}
{	addm	r23,r31,r31
	addr	r20,ru
	rts
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	ld_s	MPR_TransPix,r0
	addr	r10,ru
	sub	r1,r1
}

	.segment	inn064
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L21_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L21_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L21_3e:
{	bra	c0eq,`L21_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L21_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L21_62:
{	bra	c0eq,`L21_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L21_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L21_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	subm	r9,r6,r6
	sub	r9,r5
}
`L21_aa:
{	bra	c0ne,`L21_aa
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	r21,rv
	addm	r23,r31,r31
	sub	r20,#0,r11
}
{	addr	#$10000,rx
	dec	rc0
	sub_p	v2,v0,v1
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r11,ru
	neg	r21
}
{	addr	r21,rv
	subm	r1,r1,r1
	neg	r21
}

	.segment	inn066
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L22_3c
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L22_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L22_3c:
{	bra	c0eq,`L22_28
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L22_3c
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L22_62:
{	bra	c0eq,`L22_7a
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L22_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L22_7a:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v3,v3
}
{	or	#1,<>#3,r13
	subm	r20,r15,r15
}
{	mv_s	r13,r14
	lsr	#1,r0
}
`L22_a6:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L22_a6
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r11
}
{	rts
	sub_p	v3,v1,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	ld_s	MPR_TransPix,r0
	addr	r15,ru
	sub	r1,r1
}

	.segment	inn06B
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	bra	`L23_68
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
	nop
`L23_50:
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
	bra	c0eq,`L23_c0,nop
	sub	r7,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
`L23_68:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	eq,`L23_50
	mv_s	r28,r0
	subm	r15,r3,r15
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L23_68
	sub	#9,r13,r14
}
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L23_c0:
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn06E
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	bra	`L24_70
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
	nop
`L24_58:
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
	bra	c0eq,`L24_cc,nop
	sub	r7,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
`L24_70:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	eq,`L24_58
	mv_s	r28,r0
	subm	r15,r3,r15
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L24_70
	sub	#9,r13,r14
}
{	sub_p	v2,v1,v1
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L24_cc:
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn071
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L25_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L25_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L25_30:
{	bra	c0eq,`L25_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L25_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L25_4a:
{	bra	c0eq,`L25_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L25_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L25_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L25_cc:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L25_cc
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	sub	r1,r1
}

	.segment	inn073
	.origin	$20300da8

	addr	#$ffff8000,ru
	addr	#$ffff8000,rv
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L26_28:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
}
	sat	#24,r15,r15
	sub_sv	v0,v1
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#22,r11
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L26_28
	mul	r31,r11,>>#0,r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#0,r1
	addr	#$ffff8000,rv
}

	.segment	inn074
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L27_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L27_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L27_3e:
{	bra	c0eq,`L27_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L27_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L27_62:
{	bra	c0eq,`L27_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L27_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L27_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	mv_s	#$20000000,r15
	addr	r11,ru
	add	r20,r11,r7
}
{	st_s	r12,rc0
	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L27_ee:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
	addm	r23,r31,r31
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	sub	r15,r29
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L27_ee
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r15,r30
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	sub	r1,r1
}

	.segment	inn076
	.origin	$20300da8

{	addr	#$ffff8000,ru
	sub	r30,r30
}
{	addr	#$ffff8000,rv
	or	#1,<>#3,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L28_30:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
}
	sat	#24,r15,r15
	sub_sv	v0,v1
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#22,r11
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L28_30
	mul	r31,r11,>>#0,r11
	sub	r30,r9
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	sub	r30,r10
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#0,r1
	addr	#$ffff8000,rv
}

	.segment	inn07B
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
	addr	#$ffff8000,rv
`L29_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	ftst	#$7ff,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L29_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L29_128:
{	bra	c0ne,`L29_70
	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
{	add_p	v1,v2,v2
	addr	#$ffff8000,rv
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	rts
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn07E
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
	addr	#$ffff8000,rv
`L30_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	ftst	#$7ff,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L30_130
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
	mv_s	#$20000000,r18
}
{	mul_p	rv,v2,>>#30,v2
	mvr	r11,rv
	mv_s	r31,r11
	sub	r18,r5
}
	mv_s	#0,r11
`L30_130:
{	bra	c0ne,`L30_70
	ld_p	(uv),v4
	addr	#$ffff8000,ru
	sub	r18,r6
}
{	add_p	v1,v2,v2
	addr	#$ffff8000,rv
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	rts
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn080
	.origin	$20300da8

{	addr	#0,rx
	dec	rc0
}
`L31_2:
{	bra	c0ne,`L31_2
	mv_v	v6,v0
	add_p	v4,v6,v6
}
{	rts
	mv_s	r31,r3
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
	dec	rc0
	add	r23,r31
}
{	subm	r0,r0,r0
	sub	r1,r1
}

	.segment	inn084
	.origin	$20300da8

{	mv_s	#$20000000,r9
	sub	r8,r8
}
{	mv_s	r9,r10
	addr	#0,rx
	dec	rc0
}
`L32_c:
{	bra	c0ne,`L32_c
	mv_s	r31,r3
	sub_p	v2,v6,v0
}
{	rts
	add_p	v4,v6,v6
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
	dec	rc0
	add	r23,r31
}
{	subm	r0,r0,r0
	sub	r1,r1
}

	.segment	inn0A1
	.origin	$20300da8

{	ld_p	(uv),v0
	sub	r20,#0,r10
	addr	r20,ru
}
{	sub	r21,#0,r11
	addr	r21,rv
	dec	rc0
}
`L33_10:
{	bra	c0ne,`L33_10
	ld_p	(uv),v0
	mul_p	v6,v0,>>#30,v1
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
	rts
}
{	addr	r10,ru
	sub	r1,r1
}
{	addr	r11,rv
	sub	r0,r0
}

	.segment	inn0A3
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
}
	addr	r21,rv
	lsr	#1,r4
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L34_1e:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L34_1e
	ld_p	(r0),v1
	addr	r21,rv
}
{	ld_p	(uv),v0
	addm	r23,r31,r31
	add_p	v4,v6,v6
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	addr	r3,ru
	sub	r1,r1
}
{	addr	r7,rv
	sub	r0,r0
}

	.segment	inn0A4
	.origin	$20300da8

{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mul_p	v6,v0,>>#30,v3
	mv_s	r9,r10
	add_p	v4,v6,v6
}
`L35_18:
{	bra	c0ne,`L35_18
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	addr	r21,rv
	dec	rc0
	addm	r23,r31,r31
	sub_p	v2,v3,v1
}
{	mul_p	v6,v0,>>#30,v3
	add_p	v4,v6,v6
	st_pz	v1,(xy)
	addr	#$10000,rx
}
{	rts
	sub	r20,#0,r11
}
{	addr	r11,ru
	sub	r21,#0,r11
	subm	r1,r1,r1
}
{	addr	r11,rv
	sub_p	v4,v6,v6
	subm	r0,r0,r0
}

	.segment	inn0A6
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v3,v3
}
{	addr	r21,rv
	or	#1,<>#3,r13
}
{	mv_s	r13,r14
	lsr	#1,r4
}
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L36_26:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L36_26
	ld_p	(r0),v1
	addr	r21,rv
	add_p	v4,v6,v6
}
{	ld_p	(uv),v0
	sub_p	v3,v2,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	addr	r3,ru
	sub	r1,r1
}
{	addr	r7,rv
	sub	r0,r0
}

	.segment	inn0A9
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	r28,r0
	sub	#9,r13,r14
}
`L37_3a:
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	#1,r13,r11
}
	msb	r30,r13
{	sub	r15,r3,r15
	mul_p	v6,v1,>>#30,v1
	mv_s	r31,r7
}
{	bra	c0ne,`L37_3a
	mul	r14,r15,>>#29,r15
	sub	#9,r13,r14
	mv_s	r28,r0
}
	rts
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	mv_s	#0,r0
	subm	r1,r1,r1
	sub	r22,r30
}

	.segment	inn0AB
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L38_56:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L38_56
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn0AC
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	r28,r0
	sub	#9,r13,r14
}
`L39_42:
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	#1,r13,r11
}
	msb	r30,r13
{	sub	r15,r3,r15
	mul_p	v6,v1,>>#30,v1
	mv_s	r31,r7
}
{	bra	c0ne,`L39_42
	mul	r14,r15,>>#29,r15
	sub	#9,r13,r14
	mv_s	r28,r0
}
{	rts
	sub_p	v2,v1,v1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	mv_s	#0,r0
	subm	r1,r1,r1
	sub	r22,r30
}

	.segment	inn0AE
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L40_5e:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L40_5e
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	sub_p	v2,v1,v1
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn0B1
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L41_54:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L41_54
	mul_p	v6,v7,>>#30,v7
}
{	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	subm	r1,r1,r1
	sub	r0,r0
}

	.segment	inn0B3
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L42_68:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
	dec	rc0
}
{	bra	c0ne,`L42_68
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	rts
	sub	r20,#$8000,r11
}
{	addr	r11,ru
	sub	r21,#$8000,r15
	subm	r1,r1,r1
}
{	add	r23,r3,r31
	addr	r15,rv
	subm	r0,r0,r0
}

	.segment	inn0B4
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	subm	r20,r20,r20
	copy	r20,r7
}
{	addr	r11,rv
	mv_s	#$20000000,r21
	copy	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	copy	r21,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
`L43_5a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	mul_p	v6,v7,>>#30,v7
}
{	bra	c0ne,`L43_5a
	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
}
{	sub_p	v5,v7,v7
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
{	rts
	sub	r7,#$8000,r7
	ld_v	MPR_DUVZ,v5
}
{	addr	r7,ru
	sub	r11,#$8000,r11
	subm	r1,r1,r1
}
{	addr	r11,rv
	subm	r0,r0,r0
	add	r23,r31
}
	addr	r20,ru

	.segment	inn0B6
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	addr	r7,ru
	subm	r20,r20,r20
	copy	r20,r11
}
{	addr	r7,rv
	mv_s	#$40000000,r19
	copy	r21,r15
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r21
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
	copy	r21,r22
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	sub	r23,r31,r3
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
`L44_78:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
}
{	bra	c0ne,`L44_78
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	sub_p	v5,v7,v7
	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
{	rts
	sub	r11,#$8000,r11
	ld_v	MPR_DUVZ,v5
}
{	addr	r11,ru
	sub	r15,#$8000,r15
	subm	r1,r1,r1
}
{	add	r23,r3,r31
	addr	r15,rv
	subm	r0,r0,r0
}

	.segment	inn0B9
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
	sub	#9,r7,r3
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mvr	#$ffff8000,ru
}
{	mv_s	r28,r0
	mvr	#$ffff8000,rv
}
{	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	mul	r15,r1,>>r19,r1
	as	>>r3,r30,r3
	mv_s	r7,r19
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
	addm	r20,r28,r28
}
`L45_78:
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r11,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r19,r1
	mv_s	r11,r19
}
{	mul_p	rv,v3,>>#30,v3
	mvr	#$ffff8000,rv
	as	>>r3,r30,r3
	mv_s	r31,r7
}
{	mv_s	r30,r15
	addr	r0,ru
	dec	rc0
	add	#MPR_RecipLUT-$100,r3,r3
}
{	add_p	v3,v1,v1
	addm	r23,r31,r31
	addr	r1,rv
}
{	bra	c0ne,`L45_78
	ld_w	(r3),r27
	mul_p	v6,v1,>>#30,v1
	add	r22,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r20,r28,r28
}
{	sub	r22,>>#-1,r30
	mv_s	#0,r1
}
{	mv_s	#0,r0
	subm	r20,r28,r28
}

	.segment	inn0BB
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
`L46_90:
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	mv_s	r7,r3
	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mv_s	#1,r19
	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
	add	r22,r30
}
{	addr	r11,rv
	mv_s	r31,r11
	msb	r30,r7
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v1,v2,v2
	addm	r3,r19,r19
}
{	bra	c0ne,`L46_90
	mul_p	v6,v2,>>#30,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	add	r20,r28
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	lsr	#1,r0
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	mv_s	#0,r1
	sub	r22,>>#-1,r30
	subm	r20,r28,r28
}

	.segment	inn0BC
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
	sub	#9,r7,r3
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mvr	#$ffff8000,ru
}
{	mv_s	r28,r0
	mvr	#$ffff8000,rv
}
{	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	mul	r15,r1,>>r19,r1
	as	>>r3,r30,r3
	mv_s	r7,r19
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
	addm	r20,r28,r28
}
`L47_78:
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r11,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r19,r1
	mv_s	r11,r19
}
{	mul_p	rv,v3,>>#30,v3
	mvr	#$ffff8000,rv
	as	>>r3,r30,r3
	mv_s	r31,r7
}
{	mv_s	r30,r15
	addr	r0,ru
	dec	rc0
	add	#MPR_RecipLUT-$100,r3,r3
}
{	add_p	v3,v1,v1
	addm	r23,r31,r31
	mv_s	#$20000000,r12
	addr	r1,rv
}
{	ld_w	(r3),r27
	mul_p	v6,v1,>>#30,v1
	add	r22,r30
}
{	bra	c0ne,`L47_78
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
}
{	subm	r12,r6,r6
	sub	r12,r5
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r20,r28,r28
}
{	sub	r22,>>#-1,r30
	mv_s	#0,r1
}
{	mv_s	#0,r0
	subm	r20,r28,r28
}

	.segment	inn0BE
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
`L48_90:
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	mv_s	#$20000000,r3
	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
	add	r20,r28
}
{	addr	r11,rv
	mv_s	r31,r11
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v1,v2,v2
	addm	r22,r30,r30
}
{	mul_p	v6,v2,>>#30,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	msb	r30,r7
}
{	bra	c0ne,`L48_90
	ld_p	(uv),v3
	addr	#$ffff0000,ru
	lsr	#1,r0
}
{	subm	r3,r10,r10
	sub	r3,r9
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	mv_s	#0,r1
	sub	r22,>>#-1,r30
	subm	r20,r28,r28
}

	.segment	inn0E1
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L49_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L49_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L49_30:
{	bra	c0eq,`L49_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L49_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L49_4a:
{	bra	c0eq,`L49_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L49_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L49_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	sub	r20,#0,r10
	addr	r20,ru
}
{	sub	r21,#0,r11
	addr	r21,rv
	dec	rc0
}
`L49_88:
{	bra	c0ne,`L49_88
	ld_p	(uv),v0
	mul_p	v6,v0,>>#30,v1
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r10,ru
}
{	addr	r11,rv
	sub	r1,r1
}

	.segment	inn0E3
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L50_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L50_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L50_36:
{	bra	c0eq,`L50_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L50_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L50_58:
{	bra	c0eq,`L50_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L50_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L50_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
}
	addr	r21,rv
	lsr	#1,r4
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L50_a6:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L50_a6
	ld_p	(r0),v1
	addr	r21,rv
}
{	ld_p	(uv),v0
	addm	r23,r31,r31
	add_p	v4,v6,v6
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r3,ru
}
{	addr	r7,rv
	sub	r1,r1
}

	.segment	inn0E4
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L51_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L51_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L51_3e:
{	bra	c0eq,`L51_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L51_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L51_62:
{	bra	c0eq,`L51_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L51_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L51_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mul_p	v6,v0,>>#30,v3
	mv_s	r9,r10
	add_p	v4,v6,v6
}
`L51_ac:
{	bra	c0ne,`L51_ac
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	addr	r21,rv
	dec	rc0
	addm	r23,r31,r31
	sub_p	v2,v3,v1
}
{	mul_p	v6,v0,>>#30,v3
	add_p	v4,v6,v6
	st_pz	v1,(xy)
	addr	#$10000,rx
}
{	rts
	sub	r20,#0,r11
}
{	addr	r11,ru
	sub	r21,#0,r11
	ld_s	MPR_TransPix,r0
}
{	addr	r11,rv
	sub_p	v4,v6,v6
	subm	r1,r1,r1
}

	.segment	inn0E6
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L52_3c
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L52_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L52_3c:
{	bra	c0eq,`L52_28
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L52_3c
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L52_62:
{	bra	c0eq,`L52_7a
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L52_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L52_7a:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v3,v3
}
{	addr	r21,rv
	or	#1,<>#3,r13
}
{	mv_s	r13,r14
	lsr	#1,r4
}
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L52_b8:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L52_b8
	ld_p	(r0),v1
	addr	r21,rv
	add_p	v4,v6,v6
}
{	ld_p	(uv),v0
	sub_p	v3,v2,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r3,ru
}
{	addr	r7,rv
	sub	r1,r1
}

	.segment	inn0EB
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L53_56:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	ne,`L53_9a
	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
	sub	#9,r13,r14
	mv_s	#0,r7
`L53_9a:
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L53_56
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn0EE
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L54_5e:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	ne,`L54_a2
	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
	sub	#9,r13,r14
	mv_s	#0,r7
`L54_a2:
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L54_5e
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	sub_p	v2,v1,v1
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#0,r1
	sub	r22,r30
}

	.segment	inn0F1
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L55_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L55_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L55_30:
{	bra	c0eq,`L55_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L55_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L55_4a:
{	bra	c0eq,`L55_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L55_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L55_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L55_cc:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L55_cc
	mul_p	v6,v7,>>#30,v7
}
{	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	sub	r1,r1
}

	.segment	inn0F3
	.origin	$20300da8

	addr	#$ffff8000,ru
	addr	#$ffff8000,rv
{	ld_p	(uv),v0
	addr	#$10000,ru
	sub_p	v4,v6,v6
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L56_30:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
	addm	r16,r24,r24
}
{	sat	#24,r15,r15
	addm	r17,r25,r25
}
{	addm	r18,r26,r26
	sub_sv	v0,v1
}
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
{	mul_p	v6,v2,>>#30,v2
	lsr	#22,r11
}
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L56_30
	mul	r31,r11,>>#0,r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#0,r1
	addr	#$ffff8000,rv
	add_p	v4,v6,v6
}

	.segment	inn0F4
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L57_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L57_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L57_3e:
{	bra	c0eq,`L57_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L57_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L57_62:
{	bra	c0eq,`L57_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L57_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L57_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	subm	r20,r20,r20
	copy	r20,r7
}
{	addr	r11,rv
	mv_s	#$20000000,r21
	copy	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	copy	r21,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
`L57_ee:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	mul_p	v6,v7,>>#30,v7
}
{	bra	c0ne,`L57_ee
	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
}
{	sub_p	v5,v7,v7
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
{	rts
	sub	r7,#$8000,r7
	ld_v	MPR_DUVZ,v5
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	sub	r11,#$8000,r11
}
{	addr	r11,rv
	subm	r1,r1,r1
	add	r23,r31
}

	.segment	inn0F6
	.origin	$20300da8

{	addr	#$ffff8000,ru
	sub	r30,r30
}
{	addr	#$ffff8000,rv
	or	#1,<>#3,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	sub_p	v4,v6,v6
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L58_30:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
	addm	r16,r24,r24
}
{	sat	#24,r15,r15
	addm	r17,r25,r25
}
{	addm	r18,r26,r26
	sub_sv	v0,v1
}
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
{	mul_p	v6,v2,>>#30,v2
	lsr	#22,r11
}
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L58_30
	mul	r31,r11,>>#0,r11
	sub	r30,r9
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	sub	r30,r10
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#0,r1
	addr	#$ffff8000,rv
	add_p	v4,v6,v6
}

	.segment	inn0FB
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v6,v6
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
	add	r22,r30
}
{	msb	r30,r7
	addr	#$ffff8000,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#1,r0
`L59_88:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	and	#$7ff,r16,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L59_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	ld_sv	MPR_DGRBA,v4
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	add_p	v4,v6,v6
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L59_128:
{	ld_p	(uv),v4
	add	#1,r7,r19
	addr	#$ffff8000,ru
}
{	addr	#$ffff8000,rv
	add_p	v1,v2,v2
}
{	mul_p	v6,v2,>>#30,v2
	add	r22,r30
}
{	bra	c0ne,`L59_88
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	lsr	#1,r0
}
{	rts
	ld_sv	MPR_DGRBA,v4
	sub	r0,r0
}
{	st_s	#0,acshift
	sub	r22,>>#-1,r30
}
{	add_p	v4,v6,v6
	mv_s	#0,r1
}

	.segment	inn0FE
	.origin	$20300da8

	msb	r30,r7
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v6,v6
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
	add	r22,r30
}
{	msb	r30,r7
	addr	#$ffff8000,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#1,r0
`L60_88:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	and	#$7ff,r16,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L60_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	ld_sv	MPR_DGRBA,v4
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	add_p	v4,v6,v6
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L60_128:
{	ld_p	(uv),v4
	add	#1,r7,r19
	addr	#$ffff8000,ru
}
{	addr	#$ffff8000,rv
	add_p	v1,v2,v2
}
{	mv_s	#$20000000,r3
	mul_p	v6,v2,>>#30,v2
	add	r22,r30
}
{	bra	c0ne,`L60_88
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	subm	r3,r10,r10
	sub	r3,r9
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	lsr	#1,r0
}
{	rts
	ld_sv	MPR_DGRBA,v4
	sub	r0,r0
}
{	st_s	#0,acshift
	sub	r22,>>#-1,r30
}
{	add_p	v4,v6,v6
	mv_s	#0,r1
}

	.segment	inn121
	.origin	$20300da8

{	addr	#0,rx
	dec	rc0
}
`L61_2:
{	bra	c0ne,`L61_2
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r3
}
{	addr	r21,rv
	dec	rc0
	rts
	add	r23,r31
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
}
{	mv_s	#1,r1
	sub	r0,r0
}

	.segment	inn123
	.origin	$20300da8

	ld_p	(uv),v0
	addr	r20,ru
	lsr	#1,r0
`L62_8:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L62_8
	ld_p	(uv),v0
	sub	r20,#0,r10
}
{	rts
	addm	r23,r31,r31
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r10,ru
	mv_s	#1,r1
	sub	r0,r0
}

	.segment	inn124
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	subm	r9,r6,r6
	sub	r9,r5
}
`L63_16:
{	bra	c0ne,`L63_16
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	dec	rc0
	addm	r23,r31,r31
	sub	r20,#0,r11
}
{	addr	r21,rv
	sub_p	v2,v0,v1
	rts
}
{	addr	r11,ru
	mv_s	#1,r1
	neg	r21
}
{	addr	r21,rv
	subm	r0,r0,r0
	neg	r21
}

	.segment	inn126
	.origin	$20300da8

{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v3,v3
}
{	or	#1,<>#3,r13
	subm	r20,r15,r15
}
{	mv_s	r13,r14
	lsr	#1,r0
}
`L64_14:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L64_14
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r11
}
{	rts
	sub_p	v3,v1,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r15,ru
	mv_s	#1,r1
	sub	r0,r0
}

	.segment	inn129
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
`L65_34:
{	sub	#9,r13,r14
	mv_s	r28,r4
}
{	as	>>r14,r30,r14
	mul	r15,r4,>>r11,r4
	mv_s	r29,r5
}
{	mul	r15,r5,>>r11,r5
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r4,ru
	ld_w	(r14),r14
	mul	#1,r31,>>acshift,r7
	add	r20,r28
}
{	mvr	r5,rv
	dec	rc0
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
{	bra	c0ne,`L65_34
	add	#1,r13,r11
}
{	rts
	subm	r15,r3,r15
	mv_s	#0,r0
	add	r23,r31
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn12B
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L66_4a:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L66_4a
	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn12C
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
`L67_42:
{	sub	#9,r13,r14
	mv_s	r28,r4
}
{	as	>>r14,r30,r14
	mul	r15,r4,>>r11,r4
	mv_s	r29,r5
}
{	mul	r15,r5,>>r11,r5
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r4,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r5,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
{	bra	c0ne,`L67_42
	add	#1,r13,r11
}
{	sub_p	v2,v1,v1
	subm	r15,r3,r15
	mv_s	r31,r7
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn12E
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L68_52:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L68_52
	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	sub_p	v2,v1,v1
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn131
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L69_54:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L69_54
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	mv_s	#1,r1
	sub	r0,r0
}

	.segment	inn133
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L70_6a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
}
{	bra	c0ne,`L70_6a
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	rts
	sub	r20,#$8000,r11
}
{	addr	r11,ru
	sub	r21,#$8000,r15
	subm	r0,r0,r0
}
{	addm	r23,r3,r31
	addr	r15,rv
	or	#1,r1,r1
}

	.segment	inn134
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	mv_s	#$20000000,r15
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L71_5c:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
	addm	r23,r31,r31
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	sub	r15,r29
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L71_5c
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r15,r30
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	subm	r0,r0,r0
	mv_s	#1,r1
}

	.segment	inn136
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r11
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	r23,r31,r3
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
	addr	#$ffff0000,rx
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L72_72:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
	sub	r11,r29
}
{	bra	c0ne,`L72_72
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
	sub	r11,r30
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	rts
	sub	r20,#$8000,r11
}
{	addr	r11,ru
	sub	r21,#$8000,r15
	subm	r0,r0,r0
}
{	mv_s	#1,r1
	add	r23,r3,r31
	addr	r15,rv
}

	.segment	inn139
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	st_s	r27,MPR_AlphaBackup
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mv_s	r7,r19
}
{	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	mvr	#$ffff8000,rv
}
{	mul	r15,r1,>>r11,r1
	as	>>r3,r30,r3
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
`L73_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r7,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r11,r1
	mv_s	r7,r19
}
{	mul_p	rv,v3,>>#30,v3
	as	>>r3,r30,r3
}
{	mvr	r1,rv
	dec	rc0
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	bra	c0ne,`L73_70
	add_p	v3,v1,v1
	mv_s	r31,r7
	addm	r23,r31,r31
	addr	r0,ru
}
{	ld_w	(r3),r27
	addr	#$ffff8000,rv
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	subm	r0,r0,r0
	sub	r22,>>#-1,r30
}
	add	#1,r0,r1

	.segment	inn13B
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
`L74_80:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
}
{	mv_s	r31,r11
	addr	r11,rv
}
{	bra	c0ne,`L74_80
	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
}
{	add_p	v1,v2,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r20,r28,r28
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	subm	r0,r0,r0
	sub	r22,>>#-1,r30
}
{	st_s	#0,acshift
	add	#1,r0,r1
	subm	r20,r28,r28
}

	.segment	inn13C
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	st_s	r27,MPR_AlphaBackup
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
{	mul	r27,r15,>>r19,r15
	sub_p	v4,v4,v4
}
{	add	#1,r19,r11
	mv_s	#$20000000,r17
}
{	sub	r15,#$40000000,r15
	mv_s	r17,r18
}
{	mul	r27,r15,>>#29,r15
	mv_s	r7,r19
}
{	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	mvr	#$ffff8000,rv
}
{	mul	r15,r1,>>r11,r1
	as	>>r3,r30,r3
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
`L75_80:
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r7,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r11,r1
	mv_s	r7,r19
}
{	mul_p	rv,v3,>>#30,v3
	as	>>r3,r30,r3
}
{	mvr	r1,rv
	dec	rc0
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	bra	c0ne,`L75_80
	add_p	v3,v1,v1
	mv_s	r31,r7
	addm	r23,r31,r31
	addr	r0,ru
}
{	sub_p	v4,v1,v1
	ld_w	(r3),r27
	addr	#$ffff8000,rv
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	subm	r0,r0,r0
	sub	r22,>>#-1,r30
}
	add	#1,r0,r1

	.segment	inn13E
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v4,v4
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
	or	#1,<>#3,r17
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	or	#1,<>#3,r18
}
`L76_90:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	sub_p	v4,v1,v1
	mvr	#$ffff8000,rv
}
{	mv_s	r31,r11
	addr	r11,rv
}
{	bra	c0ne,`L76_90
	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
}
{	add_p	v1,v2,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r20,r28,r28
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
	subm	r0,r0,r0
}
{	add	#1,r0,r1
	subm	r20,r28,r28
	st_s	#0,acshift
}

	.segment	inn161
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L77_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L77_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L77_30:
{	bra	c0eq,`L77_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L77_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L77_4a:
{	bra	c0eq,`L77_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L77_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L77_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	addr	#0,rx
	dec	rc0
}
`L77_7a:
{	bra	c0ne,`L77_7a
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r3
}
{	addr	r21,rv
	dec	rc0
	rts
	add	r23,r31
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
}
{	ld_s	MPR_TransPix,r0
	or	#1,r1,r1
}

	.segment	inn163
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L78_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L78_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L78_36:
{	bra	c0eq,`L78_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L78_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L78_58:
{	bra	c0eq,`L78_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L78_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L78_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
	ld_p	(uv),v0
	addr	r20,ru
	lsr	#1,r0
`L78_90:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L78_90
	ld_p	(uv),v0
	sub	r20,#0,r10
}
{	addm	r23,r31,r31
	addr	r20,ru
	rts
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	ld_s	MPR_TransPix,r0
	addr	r10,ru
	or	#1,r1,r1
}

	.segment	inn164
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L79_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L79_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L79_3e:
{	bra	c0eq,`L79_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L79_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L79_62:
{	bra	c0eq,`L79_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L79_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L79_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	subm	r9,r6,r6
	sub	r9,r5
}
`L79_aa:
{	bra	c0ne,`L79_aa
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	r21,rv
	addm	r23,r31,r31
	sub	r20,#0,r11
}
{	addr	#$10000,rx
	dec	rc0
	sub_p	v2,v0,v1
	rts
}
{	mv_s	#1,r1
	addr	r11,ru
	neg	r21
}
{	ld_s	MPR_TransPix,r0
	addr	r21,rv
	neg	r21
}

	.segment	inn166
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L80_40
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L80_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L80_40:
{	bra	c0eq,`L80_28
	ld_p	(uv),v0
	addm	r23,r31,r31
	cmp	#0,r0
}
{	bra	eq,`L80_40
	addr	r20,ru
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L80_68:
{	bra	c0eq,`L80_80
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L80_68
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L80_80:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v3,v3
}
{	or	#1,<>#3,r13
	subm	r20,r15,r15
}
{	mv_s	r13,r14
	lsr	#1,r0
}
`L80_ac:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L80_ac
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r11
}
{	rts
	sub_p	v3,v1,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	ld_s	MPR_TransPix,r0
	addr	r15,ru
	or	#1,r1,r1
}

	.segment	inn16B
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	bra	`L81_68
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
	nop
`L81_50:
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
	bra	c0eq,`L81_c0,nop
	sub	r7,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
`L81_68:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	eq,`L81_50
	mv_s	r28,r0
	subm	r15,r3,r15
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L81_68
	sub	#9,r13,r14
}
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L81_c0:
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn16E
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	bra	`L82_70
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
	nop
`L82_58:
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
	bra	c0eq,`L82_cc,nop
	sub	r7,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
`L82_70:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	eq,`L82_58
	mv_s	r28,r0
	subm	r15,r3,r15
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L82_70
	sub	#9,r13,r14
}
{	sub_p	v2,v1,v1
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L82_cc:
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn171
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L83_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L83_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L83_30:
{	bra	c0eq,`L83_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L83_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L83_4a:
{	bra	c0eq,`L83_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L83_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L83_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L83_cc:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L83_cc
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	add	r23,r31
}
{	or	#1,r1,r1
	addr	r11,rv
}

	.segment	inn173
	.origin	$20300da8

	addr	#$ffff8000,ru
	addr	#$ffff8000,rv
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L84_28:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
}
	sat	#24,r15,r15
	sub_sv	v0,v1
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#22,r11
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L84_28
	mul	r31,r11,>>#0,r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#1,r1
	addr	#$ffff8000,rv
}

	.segment	inn174
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L85_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L85_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L85_3e:
{	bra	c0eq,`L85_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L85_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L85_62:
{	bra	c0eq,`L85_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L85_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L85_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	mv_s	#$20000000,r15
	addr	r11,ru
	add	r20,r11,r7
}
{	st_s	r12,rc0
	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L85_ee:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
	addm	r23,r31,r31
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	sub	r15,r29
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L85_ee
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r15,r30
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	or	#1,r1,r1
}

	.segment	inn176
	.origin	$20300da8

{	addr	#$ffff8000,ru
	sub	r30,r30
}
{	addr	#$ffff8000,rv
	or	#1,<>#3,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L86_30:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
}
	sat	#24,r15,r15
	sub_sv	v0,v1
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#22,r11
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L86_30
	mul	r31,r11,>>#0,r11
	sub	r30,r9
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	sub	r30,r10
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#1,r1
	addr	#$ffff8000,rv
}

	.segment	inn17B
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
	addr	#$ffff8000,rv
`L87_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	ftst	#$7ff,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L87_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L87_128:
{	bra	c0ne,`L87_70
	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
{	add_p	v1,v2,v2
	addr	#$ffff8000,rv
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	rts
}
{	ld_s	MPR_AlphaBackup,r27
	subm	r0,r0,r0
	sub	r22,r30
}
{	add	#1,r0,r1
	st_s	#0,acshift
}

	.segment	inn17E
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
	addr	#$ffff8000,rv
`L88_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	ftst	#$7ff,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L88_130
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
	mv_s	#$20000000,r18
}
{	mul_p	rv,v2,>>#30,v2
	mvr	r11,rv
	mv_s	r31,r11
	sub	r18,r5
}
	mv_s	#0,r11
`L88_130:
{	bra	c0ne,`L88_70
	ld_p	(uv),v4
	addr	#$ffff8000,ru
	sub	r18,r6
}
{	add_p	v1,v2,v2
	addr	#$ffff8000,rv
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	rts
}
{	ld_s	MPR_AlphaBackup,r27
	subm	r0,r0,r0
	sub	r22,r30
}
{	add	#1,r0,r1
	st_s	#0,acshift
}

	.segment	inn180
	.origin	$20300da8

{	addr	#0,rx
	dec	rc0
}
`L89_2:
{	bra	c0ne,`L89_2
	mv_v	v6,v0
}
{	rts
	mv_s	r31,r3
	add_p	v4,v6,v6
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
	dec	rc0
	add	r23,r31
}
{	mv_s	#1,r1
	subm	r0,r0,r0
}

	.segment	inn184
	.origin	$20300da8

{	mv_s	#$20000000,r9
	sub	r8,r8
}
{	mv_s	r9,r10
	addr	#0,rx
	dec	rc0
}
`L90_c:
{	bra	c0ne,`L90_c
	mv_s	r31,r3
	sub_p	v2,v6,v0
}
{	rts
	add_p	v4,v6,v6
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
	dec	rc0
	add	r23,r31
}
{	mv_s	#1,r1
	subm	r0,r0,r0
}

	.segment	inn1A1
	.origin	$20300da8

{	ld_p	(uv),v0
	sub	r20,#0,r10
	addr	r20,ru
}
{	sub	r21,#0,r11
	addr	r21,rv
	dec	rc0
}
`L91_10:
{	bra	c0ne,`L91_10
	ld_p	(uv),v0
	mul_p	v6,v0,>>#30,v1
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
	rts
}
{	addr	r10,ru
	or	#1,r1,r1
}
{	addr	r11,rv
	sub	r0,r0
}

	.segment	inn1A3
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
}
	addr	r21,rv
	lsr	#1,r4
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L92_1e:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L92_1e
	ld_p	(r0),v1
	addr	r21,rv
}
{	ld_p	(uv),v0
	addm	r23,r31,r31
	add_p	v4,v6,v6
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	addr	r3,ru
	or	#1,r1,r1
}
{	addr	r7,rv
	sub	r0,r0
}

	.segment	inn1A4
	.origin	$20300da8

{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mul_p	v6,v0,>>#30,v3
	mv_s	r9,r10
	add_p	v4,v6,v6
}
`L93_18:
{	bra	c0ne,`L93_18
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	addr	r21,rv
	dec	rc0
	addm	r23,r31,r31
	sub_p	v2,v3,v1
}
{	mul_p	v6,v0,>>#30,v3
	add_p	v4,v6,v6
	st_pz	v1,(xy)
	addr	#$10000,rx
}
{	rts
	sub	r20,#0,r11
	mv_s	#1,r1
}
{	addr	r11,ru
	sub	r21,#0,r11
}
{	addr	r11,rv
	sub_p	v4,v6,v6
	subm	r0,r0,r0
}

	.segment	inn1A6
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v3,v3
}
{	addr	r21,rv
	or	#1,<>#3,r13
}
{	mv_s	r13,r14
	lsr	#1,r4
}
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L94_26:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L94_26
	ld_p	(r0),v1
	addr	r21,rv
	add_p	v4,v6,v6
}
{	ld_p	(uv),v0
	sub_p	v3,v2,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	addr	r3,ru
	or	#1,r1,r1
}
{	addr	r7,rv
	sub	r0,r0
}

	.segment	inn1A9
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	r28,r0
	sub	#9,r13,r14
}
`L95_3a:
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	#1,r13,r11
}
	msb	r30,r13
{	sub	r15,r3,r15
	mul_p	v6,v1,>>#30,v1
	mv_s	r31,r7
}
{	bra	c0ne,`L95_3a
	mul	r14,r15,>>#29,r15
	sub	#9,r13,r14
	mv_s	r28,r0
}
	rts
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	subm	r0,r0,r0
	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn1AB
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L96_56:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L96_56
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn1AC
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	r28,r0
	sub	#9,r13,r14
}
`L97_42:
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	#1,r13,r11
}
	msb	r30,r13
{	sub	r15,r3,r15
	mul_p	v6,v1,>>#30,v1
	mv_s	r31,r7
}
{	bra	c0ne,`L97_42
	mul	r14,r15,>>#29,r15
	sub	#9,r13,r14
	mv_s	r28,r0
}
{	rts
	sub_p	v2,v1,v1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	subm	r0,r0,r0
	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn1AE
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L98_5e:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L98_5e
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	sub_p	v2,v1,v1
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn1B1
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L99_54:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L99_54
	mul_p	v6,v7,>>#30,v7
}
{	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	mv_s	#1,r1
	sub	r0,r0
}

	.segment	inn1B3
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L100_6a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
	dec	rc0
}
{	bra	c0ne,`L100_6a
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	rts
	sub	r20,#$8000,r11
}
{	addr	r11,ru
	sub	r21,#$8000,r15
	subm	r0,r0,r0
}
{	addm	r23,r3,r31
	addr	r15,rv
	or	#1,r1,r1
}

	.segment	inn1B4
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	subm	r20,r20,r20
	copy	r20,r7
}
{	addr	r11,rv
	mv_s	#$20000000,r21
	copy	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	copy	r21,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
`L101_5a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	mul_p	v6,v7,>>#30,v7
}
{	bra	c0ne,`L101_5a
	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
}
{	sub_p	v5,v7,v7
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
{	rts
	sub	r7,#$8000,r7
	ld_v	MPR_DUVZ,v5
}
{	addr	r7,ru
	sub	r11,#$8000,r11
	subm	r0,r0,r0
}
{	addr	r11,rv
	mv_s	#1,r1
	add	r23,r31
}

	.segment	inn1B6
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	addr	r7,ru
	subm	r20,r20,r20
	st_s	r27,MPR_AlphaBackup
	copy	r20,r11
}
{	addr	r7,rv
	mv_s	#$40000000,r19
	copy	r21,r15
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r21
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
	copy	r21,r22
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	sub	r23,r31,r3
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
`L102_80:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
}
{	bra	c0ne,`L102_80
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	sub_p	v5,v7,v7
	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
{	rts
	sub	r11,#$8000,r11
	ld_v	MPR_DUVZ,v5
}
{	addr	r11,ru
	sub	r15,#$8000,r15
	subm	r0,r0,r0
}
{	ld_s	MPR_AlphaBackup,r27
	addm	r23,r3,r31
	addr	r15,rv
	or	#1,r1,r1
}

	.segment	inn1B9
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	sub	#9,r7,r3
	st_s	r27,MPR_AlphaBackup
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mvr	#$ffff8000,ru
}
{	mv_s	r28,r0
	mvr	#$ffff8000,rv
}
{	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	mul	r15,r1,>>r19,r1
	as	>>r3,r30,r3
	mv_s	r7,r19
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
	addm	r20,r28,r28
}
`L103_80:
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r11,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r19,r1
	mv_s	r11,r19
}
{	mul_p	rv,v3,>>#30,v3
	mvr	#$ffff8000,rv
	as	>>r3,r30,r3
	mv_s	r31,r7
}
{	mv_s	r30,r15
	addr	r0,ru
	dec	rc0
	add	#MPR_RecipLUT-$100,r3,r3
}
{	add_p	v3,v1,v1
	addm	r23,r31,r31
	addr	r1,rv
}
{	bra	c0ne,`L103_80
	ld_w	(r3),r27
	mul_p	v6,v1,>>#30,v1
	add	r22,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r20,r28,r28
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
	subm	r0,r0,r0
}
{	add	#1,r0,r1
	subm	r20,r28,r28
}

	.segment	inn1BB
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
`L104_90:
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	mv_s	r7,r3
	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mv_s	#1,r19
	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
	add	r22,r30
}
{	addr	r11,rv
	mv_s	r31,r11
	msb	r30,r7
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v1,v2,v2
	addm	r3,r19,r19
}
{	bra	c0ne,`L104_90
	mul_p	v6,v2,>>#30,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	add	r20,r28
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	lsr	#1,r0
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	ld_s	MPR_AlphaBackup,r27
	subm	r0,r0,r0
	sub	r22,>>#-1,r30
}
{	st_s	#0,acshift
	add	#1,r0,r1
	subm	r20,r28,r28
}

	.segment	inn1BC
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	sub	#9,r7,r3
	st_s	r27,MPR_AlphaBackup
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mvr	#$ffff8000,ru
}
{	mv_s	r28,r0
	mvr	#$ffff8000,rv
}
{	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	mul	r15,r1,>>r19,r1
	as	>>r3,r30,r3
	mv_s	r7,r19
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
	addm	r20,r28,r28
}
`L105_80:
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r11,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r19,r1
	mv_s	r11,r19
}
{	mul_p	rv,v3,>>#30,v3
	mvr	#$ffff8000,rv
	as	>>r3,r30,r3
	mv_s	r31,r7
}
{	mv_s	r30,r15
	addr	r0,ru
	dec	rc0
	add	#MPR_RecipLUT-$100,r3,r3
}
{	add_p	v3,v1,v1
	addm	r23,r31,r31
	mv_s	#$20000000,r12
	addr	r1,rv
}
{	ld_w	(r3),r27
	mul_p	v6,v1,>>#30,v1
	add	r22,r30
}
{	bra	c0ne,`L105_80
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
}
{	subm	r12,r6,r6
	sub	r12,r5
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r20,r28,r28
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
	subm	r0,r0,r0
}
{	add	#1,r0,r1
	subm	r20,r28,r28
}

	.segment	inn1BE
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
`L106_90:
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	mv_s	#$20000000,r3
	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
	add	r20,r28
}
{	addr	r11,rv
	mv_s	r31,r11
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v1,v2,v2
	addm	r22,r30,r30
}
{	mul_p	v6,v2,>>#30,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	msb	r30,r7
}
{	bra	c0ne,`L106_90
	ld_p	(uv),v3
	addr	#$ffff0000,ru
	lsr	#1,r0
}
{	subm	r3,r10,r10
	sub	r3,r9
}
{	rts
	st_pz	v2,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
	subm	r0,r0,r0
}
{	st_s	#0,acshift
	add	#1,r0,r1
	subm	r20,r28,r28
}

	.segment	inn1E1
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L107_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L107_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L107_30:
{	bra	c0eq,`L107_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L107_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L107_4a:
{	bra	c0eq,`L107_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L107_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L107_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	sub	r20,#0,r10
	addr	r20,ru
}
{	sub	r21,#0,r11
	addr	r21,rv
	dec	rc0
}
`L107_88:
{	bra	c0ne,`L107_88
	ld_p	(uv),v0
	mul_p	v6,v0,>>#30,v1
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r10,ru
}
{	addr	r11,rv
	or	#1,r1,r1
}

	.segment	inn1E3
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L108_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L108_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L108_36:
{	bra	c0eq,`L108_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L108_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L108_58:
{	bra	c0eq,`L108_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L108_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L108_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
}
	addr	r21,rv
	lsr	#1,r4
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L108_a6:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L108_a6
	ld_p	(r0),v1
	addr	r21,rv
}
{	ld_p	(uv),v0
	addm	r23,r31,r31
	add_p	v4,v6,v6
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r3,ru
}
{	or	#1,r1,r1
	addr	r7,rv
}

	.segment	inn1E4
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L109_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L109_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L109_3e:
{	bra	c0eq,`L109_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L109_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L109_62:
{	bra	c0eq,`L109_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L109_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L109_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mul_p	v6,v0,>>#30,v3
	mv_s	r9,r10
	add_p	v4,v6,v6
}
`L109_ac:
{	bra	c0ne,`L109_ac
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	addr	r21,rv
	dec	rc0
	addm	r23,r31,r31
	sub_p	v2,v3,v1
}
{	mul_p	v6,v0,>>#30,v3
	add_p	v4,v6,v6
	st_pz	v1,(xy)
	addr	#$10000,rx
}
{	rts
	sub	r20,#0,r11
	mv_s	#1,r1
}
{	addr	r11,ru
	sub	r21,#0,r11
	ld_s	MPR_TransPix,r0
}
{	addr	r11,rv
	sub_p	v4,v6,v6
}

	.segment	inn1E6
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L110_3c
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L110_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L110_3c:
{	bra	c0eq,`L110_28
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L110_3c
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L110_62:
{	bra	c0eq,`L110_7a
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L110_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L110_7a:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v3,v3
}
{	addr	r21,rv
	or	#1,<>#3,r13
}
{	mv_s	r13,r14
	lsr	#1,r4
}
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L110_b8:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L110_b8
	ld_p	(r0),v1
	addr	r21,rv
	add_p	v4,v6,v6
}
{	ld_p	(uv),v0
	sub_p	v3,v2,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r3,ru
}
{	addr	r7,rv
	or	#1,r1,r1
}

	.segment	inn1EB
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L111_56:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	ne,`L111_9a
	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
	sub	#9,r13,r14
	mv_s	#0,r7
`L111_9a:
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L111_56
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn1EE
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L112_5e:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	ne,`L112_a2
	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
	sub	#9,r13,r14
	mv_s	#0,r7
`L112_a2:
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L112_5e
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	sub_p	v2,v1,v1
	mul	r15,r1,>>r11,r1
}
{	rts
	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	mv_s	#0,r0
	add	r23,r31
}
{	mv_s	#1,r1
	sub	r22,r30
}

	.segment	inn1F1
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L113_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L113_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L113_30:
{	bra	c0eq,`L113_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L113_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L113_4a:
{	bra	c0eq,`L113_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L113_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L113_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L113_cc:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L113_cc
	mul_p	v6,v7,>>#30,v7
}
{	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
	rts
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	add	r23,r31
}
{	addr	r11,rv
	or	#1,r1,r1
}

	.segment	inn1F3
	.origin	$20300da8

	addr	#$ffff8000,ru
	addr	#$ffff8000,rv
{	ld_p	(uv),v0
	addr	#$10000,ru
	sub_p	v4,v6,v6
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L114_30:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
	addm	r16,r24,r24
}
{	sat	#24,r15,r15
	addm	r17,r25,r25
}
{	addm	r18,r26,r26
	sub_sv	v0,v1
}
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
{	mul_p	v6,v2,>>#30,v2
	lsr	#22,r11
}
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L114_30
	mul	r31,r11,>>#0,r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#1,r1
	addr	#$ffff8000,rv
	add_p	v4,v6,v6
}

	.segment	inn1F4
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L115_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L115_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L115_3e:
{	bra	c0eq,`L115_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L115_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L115_62:
{	bra	c0eq,`L115_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L115_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L115_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	subm	r20,r20,r20
	copy	r20,r7
}
{	addr	r11,rv
	mv_s	#$20000000,r21
	copy	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	copy	r21,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
`L115_ee:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	mul_p	v6,v7,>>#30,v7
}
{	bra	c0ne,`L115_ee
	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
}
{	sub_p	v5,v7,v7
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
{	rts
	ld_v	MPR_DUVZ,v5
	sub	r7,#$8000,r7
}
{	ld_s	MPR_TransPix,r0
	addr	r7,ru
	sub	r11,#$8000,r11
}
{	or	#1,r1,r1
	addm	r23,r31,r31
	addr	r11,rv
}

	.segment	inn1F6
	.origin	$20300da8

{	addr	#$ffff8000,ru
	sub	r30,r30
}
{	addr	#$ffff8000,rv
	or	#1,<>#3,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	sub_p	v4,v6,v6
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	asl	#21,r0,r3
}
`L116_30:
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	mul	#1,r4,>>#1,r4
	asl	#21,r4,r7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	asl	#21,r12,r15
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	asl	#21,r8,r11
}
{	ld_p	(r12),v3
	sat	#24,r3,r3
}
{	ld_p	(r8),v2
	sat	#24,r7,r7
	addm	r16,r24,r24
}
{	sat	#24,r15,r15
	addm	r17,r25,r25
}
{	addm	r18,r26,r26
	sub_sv	v0,v1
}
{	sat	#24,r11,r11
	mul_sv	ru,v1,>>#30,v1
}
	sub_sv	v2,v3
{	mul_sv	ru,v3,>>#30,v3
	addr	r20,ru
	add_sv	v0,v1
}
	sub_sv	v1,v2
	add_sv	v2,v3
{	mul_sv	rv,v3,>>#30,v3
	addr	r21,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	add_sv	v1,v3,v2
	ld_p	(uv),v1
	addr	#$10000,rv
}
{	mul_p	v6,v2,>>#30,v2
	lsr	#22,r11
}
{	mul	#1,r0,>>#1,r0
	sat	#2,r11,r11
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L116_30
	mul	r31,r11,>>#0,r11
	sub	r30,r9
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	sub	r30,r10
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	asl	#22,r0,r3
	rts
}
{	mv_s	#0,r0
	addr	#$8000,ru
}
{	mv_s	#1,r1
	addr	#$ffff8000,rv
	add_p	v4,v6,v6
}

	.segment	inn1FB
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v6,v6
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
	add	r22,r30
}
{	msb	r30,r7
	addr	#$ffff8000,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#1,r0
`L117_8c:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	and	#$7ff,r16,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L117_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	ld_sv	MPR_DGRBA,v4
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	add_p	v4,v6,v6
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L117_128:
{	ld_p	(uv),v4
	add	#1,r7,r19
	addr	#$ffff8000,ru
}
{	addr	#$ffff8000,rv
	add_p	v1,v2,v2
}
{	mul_p	v6,v2,>>#30,v2
	add	r22,r30
}
{	bra	c0ne,`L117_8c
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	lsr	#1,r0
}
{	rts
	ld_sv	MPR_DGRBA,v4
	sub	r22,>>#-1,r30
	subm	r0,r0,r0
}
{	ld_s	MPR_AlphaBackup,r27
	add	#1,r0,r1
}
{	st_s	#0,acshift
	add_p	v4,v6,v6
}

	.segment	inn1FE
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v6,v6
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
	add	r22,r30
}
{	msb	r30,r7
	addr	#$ffff8000,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#1,r0
`L118_8c:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	and	#$7ff,r16,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L118_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	ld_sv	MPR_DGRBA,v4
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	add_p	v4,v6,v6
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L118_128:
{	ld_p	(uv),v4
	add	#1,r7,r19
	addr	#$ffff8000,ru
}
{	addr	#$ffff8000,rv
	add_p	v1,v2,v2
}
{	mv_s	#$20000000,r3
	mul_p	v6,v2,>>#30,v2
	add	r22,r30
}
{	bra	c0ne,`L118_8c
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	subm	r3,r10,r10
	sub	r3,r9
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	lsr	#1,r0
}
{	rts
	ld_sv	MPR_DGRBA,v4
	sub	r22,>>#-1,r30
	subm	r0,r0,r0
}
{	ld_s	MPR_AlphaBackup,r27
	add	#1,r0,r1
}
{	st_s	#0,acshift
	add_p	v4,v6,v6
}

	.segment	inn221
	.origin	$20300da8

	ld_s	rc0,r7
{	addr	#0,rx
	dec	rc0
}
`L119_4:
{	bra	c0ne,`L119_4
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r3
}
{	addr	r21,rv
	dec	rc0
	add	r23,r31
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
}
{	st_s	#$10400000,linpixctl
	subm	r11,r11,r11
	copy	r7,r3
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L119_48:
{	bra	c0eq,`L119_8c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L119_48
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L119_8c:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn223
	.origin	$20300da8

	ld_p	(uv),v0
{	ld_s	rc0,r3
	addr	r20,ru
}
	lsr	#1,r0
`L120_a:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L120_a
	ld_p	(uv),v0
	sub	r20,#0,r10
}
{	addm	r23,r31,r31
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r10,ru
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L120_58:
{	bra	c0eq,`L120_9c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L120_58
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L120_9c:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn224
	.origin	$20300da8

	ld_s	rc0,r3
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	subm	r9,r6,r6
	sub	r9,r5
}
`L121_18:
{	bra	c0ne,`L121_18
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	dec	rc0
	addm	r23,r31,r31
	sub	r20,#0,r11
}
{	addr	r21,rv
	sub_p	v2,v0,v1
}
{	addr	r11,ru
	sub	r21,#0,r10
}
{	addr	r10,rv
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L121_68:
{	bra	c0eq,`L121_ac
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L121_68
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L121_ac:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn226
	.origin	$20300da8

{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v3,v3
}
{	ld_s	rc0,r3
	or	#1,<>#3,r13
	subm	r20,r15,r15
}
	lsr	#1,r0
`L122_14:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r14
}
{	bra	c0ne,`L122_14
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r11
}
{	sub_p	v3,v1,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r15,ru
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L122_68:
{	bra	c0eq,`L122_ac
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L122_68
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L122_ac:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn229
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
`L123_34:
{	sub	#9,r13,r14
	mv_s	r28,r4
}
{	as	>>r14,r30,r14
	mul	r15,r4,>>r11,r4
	mv_s	r29,r5
}
{	mul	r15,r5,>>r11,r5
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r4,ru
	ld_w	(r14),r14
	mul	#1,r31,>>acshift,r7
	add	r20,r28
}
{	mvr	r5,rv
	dec	rc0
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
{	bra	c0ne,`L123_34
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	mv_s	#0,r0
	add	r23,r31
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L123_b8:
{	bra	c0eq,`L123_fc
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L123_b8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L123_fc:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn22B
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L124_4a:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L124_4a
	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L124_d8:
{	bra	c0eq,`L124_11c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L124_d8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L124_11c:
{	ld_s	xyctl,r2
	add	r23,r31
}
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn22C
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
`L125_42:
{	sub	#9,r13,r14
	mv_s	r28,r4
}
{	as	>>r14,r30,r14
	mul	r15,r4,>>r11,r4
	mv_s	r29,r5
}
{	mul	r15,r5,>>r11,r5
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r4,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r5,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
{	bra	c0ne,`L125_42
	add	#1,r13,r11
}
{	sub_p	v2,v1,v1
	subm	r15,r3,r15
	mv_s	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L125_c8:
{	bra	c0eq,`L125_10c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L125_c8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L125_10c:
{	rts
	st_s	#$200000,linpixctl
	add	r23,r31
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn22E
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L126_52:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L126_52
	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	sub_p	v2,v1,v1
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L126_e0:
{	bra	c0eq,`L126_124
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L126_e0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L126_124:
{	ld_s	xyctl,r2
	add	r23,r31
}
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn231
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L127_54:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L127_54
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
	add	r23,r31
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L127_e0:
{	bra	c0eq,`L127_124
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L127_e0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L127_124:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn233
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L128_6a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
}
{	bra	c0ne,`L128_6a
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r20,#$8000,r11
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,ru
	sub	r21,#$8000,r15
}
{	add	r23,r3,r31
	ld_s	MPR_WXCLXHYCTY,r3
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L128_140:
{	bra	c0eq,`L128_184
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L128_140
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L128_184:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn234
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	mv_s	#$20000000,r15
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L129_5c:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
	addm	r23,r31,r31
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	sub	r15,r29
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L129_5c
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r15,r30
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
	add	r23,r31
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L129_f0:
{	bra	c0eq,`L129_134
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L129_f0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L129_134:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn236
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r11
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	r23,r31,r3
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
	addr	#$ffff0000,rx
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L130_72:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
	sub	r11,r29
}
{	bra	c0ne,`L130_72
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
	sub	r11,r30
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r20,#$8000,r11
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,ru
	sub	r21,#$8000,r15
}
{	add	r23,r3,r31
	ld_s	MPR_WXCLXHYCTY,r3
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L130_150:
{	bra	c0eq,`L130_194
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L130_150
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L130_194:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn239
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	st_s	r27,MPR_AlphaBackup
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mv_s	r7,r19
}
{	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	mvr	#$ffff8000,rv
}
{	mul	r15,r1,>>r11,r1
	as	>>r3,r30,r3
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
`L131_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r7,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r11,r1
	mv_s	r7,r19
}
{	mul_p	rv,v3,>>#30,v3
	as	>>r3,r30,r3
}
{	mvr	r1,rv
	dec	rc0
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	bra	c0ne,`L131_70
	add_p	v3,v1,v1
	mv_s	r31,r7
	addm	r23,r31,r31
	addr	r0,ru
}
{	ld_w	(r3),r27
	addr	#$ffff8000,rv
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
	ld_sv	MPR_DGRBA,v4
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L131_158:
{	bra	c0eq,`L131_19c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L131_158
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L131_19c:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn23B
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
`L132_80:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
}
{	mv_s	r31,r11
	addr	r11,rv
}
{	bra	c0ne,`L132_80
	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
}
{	add_p	v1,v2,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r20,r28,r28
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
{	ld_sv	MPR_DGRBA,v4
	sub	r20,r28
}
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L132_182:
{	bra	c0eq,`L132_1c4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L132_182
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L132_1c4:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn23C
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	st_s	r27,MPR_AlphaBackup
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
{	mul	r27,r15,>>r19,r15
	sub_p	v4,v4,v4
}
{	add	#1,r19,r11
	mv_s	#$20000000,r17
}
{	sub	r15,#$40000000,r15
	mv_s	r17,r18
}
{	mul	r27,r15,>>#29,r15
	mv_s	r7,r19
}
{	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	mvr	#$ffff8000,rv
}
{	mul	r15,r1,>>r11,r1
	as	>>r3,r30,r3
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
`L133_80:
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r7,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19,r11
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r11,r1
	mv_s	r7,r19
}
{	mul_p	rv,v3,>>#30,v3
	as	>>r3,r30,r3
}
{	mvr	r1,rv
	dec	rc0
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	bra	c0ne,`L133_80
	add_p	v3,v1,v1
	mv_s	r31,r7
	addm	r23,r31,r31
	addr	r0,ru
}
{	sub_p	v4,v1,v1
	ld_w	(r3),r27
	addr	#$ffff8000,rv
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
	ld_sv	MPR_DGRBA,v4
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L133_16a:
{	bra	c0eq,`L133_1ac
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L133_16a
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L133_1ac:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn23E
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v4,v4
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
	or	#1,<>#3,r17
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	or	#1,<>#3,r18
}
`L134_90:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	sub_p	v4,v1,v1
	mvr	#$ffff8000,rv
}
{	mv_s	r31,r11
	addr	r11,rv
}
{	bra	c0ne,`L134_90
	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
}
{	add_p	v1,v2,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r20,r28,r28
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
{	ld_sv	MPR_DGRBA,v4
	sub	r20,r28
}
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L134_192:
{	bra	c0eq,`L134_1d4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L134_192
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L134_1d4:
{	rts
	st_s	#$200000,linpixctl
}
{	st_s	#0,acshift
	sub	r0,r0
}
	sub	r1,r1

	.segment	inn261
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L135_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L135_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L135_30:
{	bra	c0eq,`L135_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L135_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L135_4a:
{	bra	c0eq,`L135_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L135_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L135_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
	ld_s	rc0,r7
{	addr	#0,rx
	dec	rc0
}
`L135_7c:
{	bra	c0ne,`L135_7c
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r3
}
{	addr	r21,rv
	dec	rc0
	add	r23,r31
}
{	st_pz	v0,(xy)
	addr	#$10000,rx
}
{	st_s	#$10400000,linpixctl
	subm	r11,r11,r11
	copy	r7,r3
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L135_c0:
{	bra	c0eq,`L135_104
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L135_c0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L135_104:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn263
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L136_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L136_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L136_36:
{	bra	c0eq,`L136_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L136_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L136_58:
{	bra	c0eq,`L136_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L136_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L136_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
	ld_p	(uv),v0
{	ld_s	rc0,r3
	addr	r20,ru
}
	lsr	#1,r0
`L136_92:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L136_92
	ld_p	(uv),v0
	sub	r20,#0,r10
}
{	addm	r23,r31,r31
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	addr	r10,ru
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L136_e0:
{	bra	c0eq,`L136_124
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L136_e0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L136_124:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn264
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L137_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L137_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L137_3e:
{	bra	c0eq,`L137_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L137_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L137_62:
{	bra	c0eq,`L137_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L137_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L137_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	subm	r9,r6,r6
	sub	r9,r5
}
`L137_aa:
{	bra	c0ne,`L137_aa
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	r21,rv
	addm	r23,r31,r31
	sub	r20,#0,r11
}
{	addr	#$10000,rx
	dec	rc0
	sub_p	v2,v0,v1
}
{	addr	r11,ru
	sub	r21,#0,r10
	ld_s	MPR_WXCLXHYCTY,r3
}
{	addr	r10,rv
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L137_108:
{	bra	c0eq,`L137_14c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L137_108
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L137_14c:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn266
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L138_40
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L138_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L138_40:
{	bra	c0eq,`L138_28
	ld_p	(uv),v0
	addm	r23,r31,r31
	cmp	#0,r0
}
{	bra	eq,`L138_40
	addr	r20,ru
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L138_68:
{	bra	c0eq,`L138_80
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L138_68
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L138_80:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v3,v3
}
{	or	#1,<>#3,r13
	subm	r20,r15,r15
}
{	mv_s	r13,r14
	lsr	#1,r0
}
`L138_ac:
{	ld_p	(r0),v1
	addr	r21,rv
	dec	rc0
}
{	bra	c0ne,`L138_ac
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r11
}
{	sub_p	v3,v1,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	lsr	#1,r0
}
{	ld_s	MPR_WXCLXHYCTY,r3
	addr	r15,ru
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L138_100:
{	bra	c0eq,`L138_144
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L138_100
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L138_144:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn26B
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	bra	`L139_68
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
	nop
`L139_50:
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
	bra	c0eq,`L139_c0,nop
	sub	r7,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
`L139_68:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	eq,`L139_50
	mv_s	r28,r0
	subm	r15,r3,r15
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L139_68
	sub	#9,r13,r14
}
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L139_c0:
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L139_100:
{	bra	c0eq,`L139_144
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L139_100
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L139_144:
{	ld_s	xyctl,r2
	add	r23,r31
}
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn26E
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	bra	`L140_70
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
	nop
`L140_58:
{	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
	bra	c0eq,`L140_cc,nop
	sub	r7,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
`L140_70:
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	eq,`L140_58
	mv_s	r28,r0
	subm	r15,r3,r15
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	bra	c0ne,`L140_70
	sub	#9,r13,r14
}
{	sub_p	v2,v1,v1
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
`L140_cc:
{	st_pz	v1,(xy)
	addr	#$10000,rx
	as	>>r14,r30,r14
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L140_108:
{	bra	c0eq,`L140_14c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L140_108
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L140_14c:
{	rts
	st_s	#$200000,linpixctl
	add	r23,r31
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn271
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L141_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L141_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L141_30:
{	bra	c0eq,`L141_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L141_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L141_4a:
{	bra	c0eq,`L141_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L141_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L141_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L141_cc:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L141_cc
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
	add	r23,r31
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L141_158:
{	bra	c0eq,`L141_19c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L141_158
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L141_19c:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn273
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L142_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L142_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L142_36:
{	bra	c0eq,`L142_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L142_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L142_58:
{	bra	c0eq,`L142_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L142_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L142_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
	sub	#1,>>#-15,r7
}
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L142_f0:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
}
{	bra	c0ne,`L142_f0
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r20,#$8000,r11
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,ru
	sub	r21,#$8000,r15
}
{	add	r23,r3,r31
	ld_s	MPR_WXCLXHYCTY,r3
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L142_1c8:
{	bra	c0eq,`L142_20c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L142_1c8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L142_20c:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn274
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L143_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L143_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L143_3e:
{	bra	c0eq,`L143_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L143_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L143_62:
{	bra	c0eq,`L143_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L143_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L143_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	mv_s	#$20000000,r15
	addr	r11,ru
	add	r20,r11,r7
}
{	st_s	r12,rc0
	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L143_ee:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
	addm	r23,r31,r31
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	sub	r15,r29
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L143_ee
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r15,r30
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
	add	r23,r31
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L143_180:
{	bra	c0eq,`L143_1c4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L143_180
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L143_1c4:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn276
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L144_3c
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L144_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L144_3c:
{	bra	c0eq,`L144_28
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L144_3c
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L144_62:
{	bra	c0eq,`L144_7a
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L144_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L144_7a:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
	sub	#1,>>#-15,r7
}
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r11
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	r23,r31,r3
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
	addr	#$ffff0000,rx
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L144_102:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	addr	#$10000,rx
	sub	r11,r29
}
{	bra	c0ne,`L144_102
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
	sub	r11,r30
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r20,#$8000,r11
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,ru
	sub	r21,#$8000,r15
}
{	add	r23,r3,r31
	ld_s	MPR_WXCLXHYCTY,r3
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L144_1e0:
{	bra	c0eq,`L144_224
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L144_1e0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L144_224:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn27B
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
	addr	#$ffff8000,rv
`L145_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	ftst	#$7ff,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L145_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L145_128:
{	bra	c0ne,`L145_70
	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
{	add_p	v1,v2,v2
	addr	#$ffff8000,rv
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,r30
}
	ld_sv	MPR_DGRBA,v4
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L145_188:
{	bra	c0eq,`L145_1cc
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L145_188
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L145_1cc:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
{	st_s	#0,acshift
	or	#$200000,r2,r2
}
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn27E
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
}
	addr	#$ffff8000,rv
`L146_70:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	#1,r7,r19
	addm	r20,r28,r28
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	r15,r27,>>#29,r27
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	ftst	#$7ff,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L146_130
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
	mv_s	#$20000000,r18
}
{	mul_p	rv,v2,>>#30,v2
	mvr	r11,rv
	mv_s	r31,r11
	sub	r18,r5
}
	mv_s	#0,r11
`L146_130:
{	bra	c0ne,`L146_70
	ld_p	(uv),v4
	addr	#$ffff8000,ru
	sub	r18,r6
}
{	add_p	v1,v2,v2
	addr	#$ffff8000,rv
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,r30
}
	ld_sv	MPR_DGRBA,v4
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L146_190:
{	bra	c0eq,`L146_1d4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L146_190
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L146_1d4:
{	rts
	st_s	#$200000,linpixctl
}
{	st_s	#0,acshift
	sub	r0,r0
}
	sub	r1,r1

	.segment	inn280
	.origin	$20300da8

	ld_s	rc0,r3
	nop
{	addr	#0,rx
	dec	rc0
}
`L147_6:
{	bra	c0ne,`L147_6
	mv_v	v6,v1
}
{	mv_s	r31,r7
	add_p	v4,v6,v6
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	dec	rc0
	add	r23,r31
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L147_42:
{	bra	c0eq,`L147_84
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L147_42
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L147_84:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn284
	.origin	$20300da8

{	ld_s	rc0,r3
	sub_sv	v2,v2
}
	or	#1,<>#3,r9
{	addr	#0,rx
	dec	rc0
	copy	r9,r10
}
`L148_c:
{	bra	c0ne,`L148_c
	mv_s	r31,r7
	sub_p	v2,v6,v1
}
	add_p	v4,v6,v6
{	st_pz	v1,(xy)
	addr	#$10000,rx
	dec	rc0
	add	r23,r31
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L148_4a:
{	bra	c0eq,`L148_8c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L148_4a
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L148_8c:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2A1
	.origin	$20300da8

{	ld_p	(uv),v0
	sub	r20,#0,r10
	addr	r20,ru
}
	ld_s	rc0,r3
{	sub	r21,#0,r11
	addr	r21,rv
	dec	rc0
}
`L149_12:
{	bra	c0ne,`L149_12
	ld_p	(uv),v0
	mul_p	v6,v0,>>#30,v1
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
	addr	r10,ru
{	st_s	#$10400000,linpixctl
	subm	r11,r11,r11
	addr	r11,rv
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L149_60:
{	bra	c0eq,`L149_a4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L149_60
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L149_a4:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2A3
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
}
	addr	r21,rv
	lsr	#1,r4
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L150_1e:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L150_1e
	ld_p	(r0),v1
	addr	r21,rv
}
{	ld_p	(uv),v0
	addm	r23,r31,r31
	add_p	v4,v6,v6
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
}
{	addr	r3,ru
	ld_s	MPR_WXCLXHYCTY,r3
}
{	addr	r7,rv
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L150_78:
{	bra	c0eq,`L150_bc
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L150_78
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L150_bc:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2A4
	.origin	$20300da8

	ld_s	rc0,r3
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mul_p	v6,v0,>>#30,v3
	mv_s	r9,r10
	add_p	v4,v6,v6
}
`L151_1a:
{	bra	c0ne,`L151_1a
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	addr	r21,rv
	dec	rc0
	addm	r23,r31,r31
	sub_p	v2,v3,v1
}
{	mul_p	v6,v0,>>#30,v3
	add_p	v4,v6,v6
	st_pz	v1,(xy)
	addr	#$10000,rx
}
	sub	r20,#0,r11
{	addr	r11,ru
	sub	r21,#0,r11
}
{	addr	r11,rv
	st_s	#$10400000,linpixctl
	subm	r11,r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub_p	v4,v6,v6
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L151_7a:
{	bra	c0eq,`L151_bc
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L151_7a
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L151_bc:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2A6
	.origin	$20300da8

{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v3,v3
}
{	addr	r21,rv
	or	#1,<>#3,r13
}
{	mv_s	r13,r14
	lsr	#1,r4
}
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L152_26:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L152_26
	ld_p	(r0),v1
	addr	r21,rv
	add_p	v4,v6,v6
}
{	ld_p	(uv),v0
	sub_p	v3,v2,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
}
{	addr	r3,ru
	ld_s	MPR_WXCLXHYCTY,r3
}
{	addr	r7,rv
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L152_82:
{	bra	c0eq,`L152_c4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L152_82
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L152_c4:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2A9
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	r28,r0
	sub	#9,r13,r14
}
`L153_3a:
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	#1,r13,r11
}
	msb	r30,r13
{	sub	r15,r3,r15
	mul_p	v6,v1,>>#30,v1
	mv_s	r31,r7
}
{	bra	c0ne,`L153_3a
	mul	r14,r15,>>#29,r15
	sub	#9,r13,r14
	mv_s	r28,r0
}
	nop
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L153_c8:
{	bra	c0eq,`L153_10c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L153_c8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L153_10c:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2AB
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L154_56:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L154_56
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	mul	r15,r1,>>r11,r1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L154_e8:
{	bra	c0eq,`L154_12c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L154_e8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L154_12c:
{	ld_s	xyctl,r2
	add	r23,r31
}
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2AC
	.origin	$20300da8

	msb	r30,r13
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
	copy	r30,r15
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
{	subm	r15,r3,r15
	add	r22,r30
}
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	mv_s	r28,r0
	sub	#9,r13,r14
}
`L155_42:
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r21,r29,r29
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	#1,r13,r11
}
	msb	r30,r13
{	sub	r15,r3,r15
	mul_p	v6,v1,>>#30,v1
	mv_s	r31,r7
}
{	bra	c0ne,`L155_42
	mul	r14,r15,>>#29,r15
	sub	#9,r13,r14
	mv_s	r28,r0
}
	sub_p	v2,v1,v1
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L155_d2:
{	bra	c0eq,`L155_114
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L155_d2
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L155_114:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2AE
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L156_5e:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mul	#1,r31,>>acshift,r7
}
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L156_5e
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	sub_p	v2,v1,v1
	mul	r15,r1,>>r11,r1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L156_f8:
{	bra	c0eq,`L156_13c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L156_f8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L156_13c:
{	rts
	st_s	#$200000,linpixctl
	add	r23,r31
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2B1
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L157_54:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L157_54
	mul_p	v6,v7,>>#30,v7
}
{	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
	addm	r23,r31,r31
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L157_f2:
{	bra	c0eq,`L157_134
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L157_f2
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L157_134:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2B3
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L158_6a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
	dec	rc0
}
{	bra	c0ne,`L158_6a
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
	ld_s	MPR_AlphaBackup,r27
{	sub	r20,#$8000,r11
	addm	r23,r3,r31
}
{	addr	r11,ru
	ld_s	MPR_WXCLXHYCTY,r3
	sub	r21,#$8000,r15
}
{	ld_sv	MPR_DGRBA,v4
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L158_148:
{	bra	c0eq,`L158_18c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L158_148
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L158_18c:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2B4
	.origin	$20300da8

	mv_s	#$ffff8000,r11
{	addr	r11,ru
	subm	r20,r20,r20
	copy	r20,r7
}
{	addr	r11,rv
	mv_s	#$20000000,r21
	copy	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	copy	r21,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
`L159_5a:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	mul_p	v6,v7,>>#30,v7
}
{	bra	c0ne,`L159_5a
	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
}
{	sub_p	v5,v7,v7
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
{	ld_v	MPR_DUVZ,v5
	sub	r7,#$8000,r7
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
	sub	r11,#$8000,r11
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
	addm	r23,r31,r31
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L159_118:
{	bra	c0eq,`L159_15c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L159_118
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L159_15c:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2B6
	.origin	$20300da8

	mv_s	#$ffff8000,r7
{	addr	r7,ru
	subm	r20,r20,r20
	st_s	r27,MPR_AlphaBackup
	copy	r20,r11
}
{	addr	r7,rv
	mv_s	#$40000000,r19
	copy	r21,r15
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r21
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
	copy	r21,r22
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	sub	r23,r31,r3
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
`L160_80:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
}
{	bra	c0ne,`L160_80
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	sub_p	v5,v7,v7
	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
	ld_s	MPR_AlphaBackup,r27
{	ld_v	MPR_DUVZ,v5
	sub	r11,#$8000,r11
	addm	r23,r3,r31
}
{	addr	r11,ru
	ld_s	MPR_WXCLXHYCTY,r3
	sub	r15,#$8000,r15
}
{	ld_sv	MPR_DGRBA,v4
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L160_168:
{	bra	c0eq,`L160_1ac
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L160_168
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L160_1ac:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2B9
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	sub	#9,r7,r3
	st_s	r27,MPR_AlphaBackup
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mvr	#$ffff8000,ru
}
{	mv_s	r28,r0
	mvr	#$ffff8000,rv
}
{	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	mul	r15,r1,>>r19,r1
	as	>>r3,r30,r3
	mv_s	r7,r19
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
	addm	r20,r28,r28
}
`L161_80:
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r11,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r19,r1
	mv_s	r11,r19
}
{	mul_p	rv,v3,>>#30,v3
	mvr	#$ffff8000,rv
	as	>>r3,r30,r3
	mv_s	r31,r7
}
{	mv_s	r30,r15
	addr	r0,ru
	dec	rc0
	add	#MPR_RecipLUT-$100,r3,r3
}
{	add_p	v3,v1,v1
	addm	r23,r31,r31
	addr	r1,rv
}
{	bra	c0ne,`L161_80
	ld_w	(r3),r27
	mul_p	v6,v1,>>#30,v1
	add	r22,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r20,r28,r28
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
{	ld_sv	MPR_DGRBA,v4
	sub	r20,r28
}
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L161_170:
{	bra	c0eq,`L161_1b4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L161_170
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L161_1b4:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2BB
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
`L162_90:
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	mv_s	r7,r3
	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mv_s	#1,r19
	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
	add	r22,r30
}
{	addr	r11,rv
	mv_s	r31,r11
	msb	r30,r7
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v1,v2,v2
	addm	r3,r19,r19
}
{	bra	c0ne,`L162_90
	mul_p	v6,v2,>>#30,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	add	r20,r28
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	lsr	#1,r0
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
{	ld_sv	MPR_DGRBA,v4
	sub	r20,r28
}
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L162_1a0:
{	bra	c0eq,`L162_1e4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L162_1a0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L162_1e4:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
{	st_s	#0,acshift
	or	#$200000,r2,r2
}
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2BC
	.origin	$20300da8

{	mv_s	r30,r15
	msb	r30,r7
}
{	sub	#9,r7,r3
	st_s	r27,MPR_AlphaBackup
}
{	as	>>r3,r30,r3
	addm	r22,r30,r30
}
{	mv_s	r7,r19
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_w	(r3),r27
	msb	r30,r7
}
	sub	#9,r7,r3
	mul	r27,r15,>>r19,r15
	add	#1,r19
	sub	r15,#$40000000,r15
{	mul	r27,r15,>>#29,r15
	mvr	#$ffff8000,ru
}
{	mv_s	r28,r0
	mvr	#$ffff8000,rv
}
{	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	mul	r15,r1,>>r19,r1
	as	>>r3,r30,r3
	mv_s	r7,r19
}
{	addr	r0,ru
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r3,r3
}
{	addr	r1,rv
	ld_w	(r3),r27
	addm	r22,r30,r30
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
	addm	r20,r28,r28
}
`L163_80:
{	ld_p	(uv),v1
	addr	#$10000,rv
	sub	#9,r11,r3
	addm	r21,r29,r29
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	r27,r15,>>r19,r15
	add	#1,r19
}
{	ld_p	(uv),v2
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	sub	r15,#$40000000,r15
}
{	sub_p	v2,v3,v3
	mul	r27,r15,>>#29,r15
}
{	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
	mv_s	r28,r0
	mvr	#$ffff8000,ru
}
{	sub_p	v1,v2,v2
	mv_s	r29,r1
	mul	r15,r0,>>r19,r0
}
{	add_p	v2,v3,v3
	mul	r15,r1,>>r19,r1
	mv_s	r11,r19
}
{	mul_p	rv,v3,>>#30,v3
	mvr	#$ffff8000,rv
	as	>>r3,r30,r3
	mv_s	r31,r7
}
{	mv_s	r30,r15
	addr	r0,ru
	dec	rc0
	add	#MPR_RecipLUT-$100,r3,r3
}
{	add_p	v3,v1,v1
	addm	r23,r31,r31
	mv_s	#$20000000,r12
	addr	r1,rv
}
{	ld_w	(r3),r27
	mul_p	v6,v1,>>#30,v1
	add	r22,r30
}
{	bra	c0ne,`L163_80
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r11
}
{	subm	r12,r6,r6
	sub	r12,r5
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r20,r28,r28
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
{	ld_sv	MPR_DGRBA,v4
	sub	r20,r28
}
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L163_180:
{	bra	c0eq,`L163_1c4
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L163_180
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L163_1c4:
{	rts
	st_s	#$200000,linpixctl
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2BE
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
	ld_w	(r3),r15
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
{	msb	r30,r7
	mvr	#$ffff8000,ru
}
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
{	as	>>r3,r30,r3
	mvr	#$ffff8000,rv
}
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	addr	r27,ru
	add	r20,r28
}
{	mul	r15,r30,>>acshift,r27
	addr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add	r22,r30
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	msb	r30,r7
}
`L164_90:
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	add	r21,r29
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	mvr	#$ffff8000,ru
}
{	mv_s	#$20000000,r3
	add_p	v3,v2,v2
	addr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	mvr	#$ffff8000,rv
	add	r20,r28
}
{	addr	r11,rv
	mv_s	r31,r11
	add	#1,r7,r19
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v1,v2,v2
	addm	r22,r30,r30
}
{	mul_p	v6,v2,>>#30,v2
	ld_p	(uv),v1
	addr	#$10000,rv
	msb	r30,r7
}
{	bra	c0ne,`L164_90
	ld_p	(uv),v3
	addr	#$ffff0000,ru
	lsr	#1,r0
}
{	subm	r3,r10,r10
	sub	r3,r9
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
{	ld_s	MPR_AlphaBackup,r27
	sub	r22,>>#-1,r30
}
{	ld_sv	MPR_DGRBA,v4
	sub	r20,r28
}
	ld_s	MPR_WXCLXHYCTY,r3
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L164_1a8:
{	bra	c0eq,`L164_1ec
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L164_1a8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L164_1ec:
{	rts
	st_s	#$200000,linpixctl
}
{	st_s	#0,acshift
	sub	r0,r0
}
	sub	r1,r1

	.segment	inn2E1
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L165_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L165_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L165_30:
{	bra	c0eq,`L165_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L165_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L165_4a:
{	bra	c0eq,`L165_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L165_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L165_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v0
	sub	r20,#0,r10
	addr	r20,ru
}
	ld_s	rc0,r3
{	sub	r21,#0,r11
	addr	r21,rv
	dec	rc0
}
`L165_8a:
{	bra	c0ne,`L165_8a
	ld_p	(uv),v0
	mul_p	v6,v0,>>#30,v1
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	copy	r31,r7
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
	addm	r23,r31,r31
}
	addr	r10,ru
{	st_s	#$10400000,linpixctl
	addr	r11,rv
	subm	r11,r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L165_d8:
{	bra	c0eq,`L165_11c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L165_d8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L165_11c:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2E3
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L166_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L166_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L166_36:
{	bra	c0eq,`L166_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L166_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L166_58:
{	bra	c0eq,`L166_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L166_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L166_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
}
	addr	r21,rv
	lsr	#1,r4
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L166_a6:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L166_a6
	ld_p	(r0),v1
	addr	r21,rv
}
{	ld_p	(uv),v0
	addm	r23,r31,r31
	add_p	v4,v6,v6
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
}
{	addr	r3,ru
	ld_s	MPR_WXCLXHYCTY,r3
}
{	addr	r7,rv
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L166_100:
{	bra	c0eq,`L166_144
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L166_100
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L166_144:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2E4
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L167_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L167_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L167_3e:
{	bra	c0eq,`L167_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L167_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L167_62:
{	bra	c0eq,`L167_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L167_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L167_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
	ld_s	rc0,r3
{	ld_p	(uv),v0
	addr	r20,ru
	sub_sv	v2,v2
}
{	addr	r21,rv
	dec	rc0
	or	#1,<>#3,r9
}
{	mul_p	v6,v0,>>#30,v3
	mv_s	r9,r10
	add_p	v4,v6,v6
}
`L167_ae:
{	bra	c0ne,`L167_ae
	ld_p	(uv),v0
	addr	r20,ru
	copy	r31,r7
}
{	addr	r21,rv
	dec	rc0
	addm	r23,r31,r31
	sub_p	v2,v3,v1
}
{	mul_p	v6,v0,>>#30,v3
	add_p	v4,v6,v6
	st_pz	v1,(xy)
	addr	#$10000,rx
}
	sub	r20,#0,r11
{	addr	r11,ru
	sub	r21,#0,r11
}
{	addr	r11,rv
	st_s	#$10400000,linpixctl
	subm	r11,r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	sub	r27,r11,r15
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub_p	v4,v6,v6
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L167_110:
{	bra	c0eq,`L167_154
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L167_110
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L167_154:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn2E6
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L168_3c
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L168_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L168_3c:
{	bra	c0eq,`L168_28
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L168_3c
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L168_62:
{	bra	c0eq,`L168_7a
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L168_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L168_7a:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
}
{	ld_p	(uv),v1
	addr	r20,ru
	sub_sv	v3,v3
}
{	addr	r21,rv
	or	#1,<>#3,r13
}
{	mv_s	r13,r14
	lsr	#1,r4
}
{	ld_p	(r4),v1
	sub	r20,#0,r3
}
{	ld_p	(uv),v0
	sub	r21,#0,r7
}
	mul_p	v6,v1,>>#30,v2
`L168_b8:
{	addr	r20,ru
	dec	rc0
	mv_s	r31,r11
	lsr	#1,r0
}
{	bra	c0ne,`L168_b8
	ld_p	(r0),v1
	addr	r21,rv
	add_p	v4,v6,v6
}
{	ld_p	(uv),v0
	sub_p	v3,v2,v2
	addm	r23,r31,r31
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	mul_p	v6,v1,>>#30,v2
}
{	addr	r3,ru
	ld_s	MPR_WXCLXHYCTY,r3
}
{	addr	r7,rv
	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L168_118:
{	bra	c0eq,`L168_15c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L168_118
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L168_15c:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn2EB
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
	ld_w	(r14),r14
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
}
	add	#1,r13,r11
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L169_56:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	ne,`L169_9a
	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
	sub	#9,r13,r14
	mv_s	#0,r7
`L169_9a:
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L169_56
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	mul	r15,r1,>>r11,r1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L169_f2:
{	bra	c0eq,`L169_134
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L169_f2
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L169_134:
{	ld_s	xyctl,r2
	add	r23,r31
}
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2EE
	.origin	$20300da8

{	msb	r30,r13
	subm	r23,r31,r31
}
	sub	#9,r13,r14
	as	>>r14,r30,r14
	add	#MPR_RecipLUT-$100,r14,r14
{	ld_w	(r14),r14
	sub_sv	v2,v2
}
{	addm	r22,r30,r30
	copy	r30,r15
}
{	mv_s	#$40000000,r3
	mul	r14,r15,>>r13,r15
	or	#1,<>#3,r9
}
{	mv_s	r9,r10
	add	#1,r13,r11
}
	sub	r15,r3,r15
{	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
{	sub	#9,r13,r14
	mv_s	r28,r0
}
{	as	>>r14,r30,r14
	mul	r15,r0,>>r11,r0
	mv_s	r29,r1
}
{	mul	r15,r1,>>r11,r1
	mv_s	r30,r15
	add	#MPR_RecipLUT-$100,r14,r14
}
`L170_5e:
{	mvr	r0,ru
	ld_w	(r14),r14
	add	r20,r28
}
{	mvr	r1,rv
	dec	rc0
	addm	r23,r31,r31
	add	r22,r30
}
{	ld_p	(uv),v1
	mul	r14,r15,>>r13,r15
	add	r21,r29
}
	add	#1,r13,r11
{	ftst	#$7ff,r4
	mv_s	r31,r7
}
{	bra	ne,`L170_a2
	subm	r15,r3,r15
	mv_s	r28,r0
	lsr	#1,r4
}
{	ld_p	(r4),v1
	mul	r14,r15,>>#29,r15
	msb	r30,r13
}
	sub	#9,r13,r14
	mv_s	#0,r7
`L170_a2:
{	mul_p	v6,v1,>>#30,v1
	as	>>r14,r30,r14
}
{	bra	c0ne,`L170_5e
	mv_s	r29,r1
	mul	r15,r0,>>r11,r0
	add	#MPR_RecipLUT-$100,r14,r14
}
{	mv_s	r30,r15
	sub_p	v2,v1,v1
	mul	r15,r1,>>r11,r1
}
{	st_pz	v1,(xy)
	addr	#$10000,rx
	add_p	v4,v6,v6
}
{	ld_s	MPR_WXCLXHYCTY,r3
	sub	r22,r30
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L170_100:
{	bra	c0eq,`L170_144
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L170_100
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L170_144:
{	rts
	st_s	#$200000,linpixctl
	add	r23,r31
}
	sub	r0,r0
	sub	r1,r1

	.segment	inn2F1
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L171_30
	or	#1,<>#-16,r4
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
}
{	addr	r21,rv
	sub	r12,r12
}
`L171_1c:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L171_30:
{	bra	c0eq,`L171_1c
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L171_30
	addr	r20,ru
}
	add	r4,r9
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L171_4a:
{	bra	c0eq,`L171_60
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L171_4a
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	nop
`L171_60:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	add	r20,r11,r7
}
{	addr	r11,rv
	add	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	neg	r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	neg	r11
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
`L171_cc:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	bra	c0ne,`L171_cc
	mul_p	v6,v7,>>#30,v7
}
{	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r20,ru
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r21,rv
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
	addm	r23,r31,r31
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L171_16a:
{	bra	c0eq,`L171_1ac
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L171_16a
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L171_1ac:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2F3
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	bra	`L172_36
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L172_22:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L172_36:
{	bra	c0eq,`L172_22
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L172_36
	addr	r20,ru
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L172_58:
{	bra	c0eq,`L172_70
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L172_58
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L172_70:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
	sub	#1,>>#-15,r7
}
{	mv_s	#$40000000,r19
	addr	r7,ru
}
{	st_s	r27,MPR_AlphaBackup
	sub	r23,r31,r3
	addr	r7,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
`L172_f0:
{	ld_p	(uv),v0
	addr	#$10000,ru
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
	dec	rc0
}
{	bra	c0ne,`L172_f0
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r20,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r21,rv
}
	ld_s	MPR_AlphaBackup,r27
{	sub	r20,#$8000,r11
	addm	r23,r3,r31
}
{	addr	r11,ru
	ld_s	MPR_WXCLXHYCTY,r3
	sub	r21,#$8000,r15
}
{	ld_sv	MPR_DGRBA,v4
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L172_1d0:
{	bra	c0eq,`L172_214
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L172_1d0
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L172_214:
	ld_s	xyctl,r2
	ld_s	MPR_TransPix,r0
{	rts
	and	#$10000000,r2,r2
}
	or	#$200000,r2,r2
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2F4
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	sub_sv	v1,v1
}
{	or	#1,<>#-16,r4
	subm	r23,r31,r31
}
{	ld_p	(uv),v0
	addr	r20,ru
	mul	#2,r20,>>acshift,r8
	copy	r4,r5
}
{	bra	`L173_3e
	addr	r21,rv
	copy	r4,r6
}
{	dotp	v0,v1,>>#32,r3
	sub_sv	v4,v6
}
	sub	r12,r12
`L173_2a:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	mv_s	r9,r0
	addr	r11,rv
	sub	r1,r1
}
`L173_3e:
{	bra	c0eq,`L173_2a
	ld_p	(uv),v0
	cmp	#0,r3
}
{	bra	eq,`L173_3e
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	dotp	v0,v1,>>#32,r3
	add	r4,r9
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L173_62:
{	bra	c0eq,`L173_7c
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r3
}
{	bra	ne,`L173_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
	dotp	v0,v1,>>#32,r3
}
	nop
`L173_7c:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	mv_s	#$ffff8000,r11
}
{	st_s	r12,rc0
	addr	r11,ru
	subm	r20,r20,r20
	copy	r20,r7
}
{	addr	r11,rv
	mv_s	#$20000000,r21
	copy	r21,r11
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	copy	r21,r22
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	mul_p	ru,v1,>>#30,v1
	addr	#$ffff0000,rx
}
{	sub_p	v2,v3,v3
	mv_s	#$40000000,r3
}
{	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
	mv_s	r3,r19
	sub	r23,r31
}
{	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
`L173_ee:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	sub_p	v7,v2,v2
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	add_p	v3,v2,v2
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul_p	r19,v2,>>#30,v4
	add	r23,r31
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	sub_p	v0,v1,v1
}
{	add_p	v4,v7,v7
	ld_sv	MPR_DGRBA,v4
	mul_p	ru,v1,>>#30,v1
	addr	#$10000,rx
}
{	sub_p	v2,v3,v3
	mul_p	v6,v7,>>#30,v7
}
{	bra	c0ne,`L173_ee
	add_p	v4,v6,v6
	mul_p	ru,v3,>>#30,v3
	addr	r7,ru
}
{	sub_p	v5,v7,v7
	mv_s	r3,r19
}
{	st_pz	v7,(xy)
	add_p	v0,v1,v7
	mul_sv	rv,v4,>>#30,v4
	addr	r11,rv
}
{	ld_v	MPR_DUVZ,v5
	sub	r7,#$8000,r7
}
{	addr	r7,ru
	ld_s	MPR_WXCLXHYCTY,r3
	sub	r11,#$8000,r11
}
{	ld_sv	MPR_DGRBA,v4
	addr	r11,rv
	addm	r23,r31,r31
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L173_1a8:
{	bra	c0eq,`L173_1ec
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L173_1a8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L173_1ec:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn2F6
	.origin	$20300da8

{	mv_s	#$ffff0000,r9
	subm	r23,r31,r31
	sub_sv	v1,v1
}
{	bra	`L174_3c
	ld_p	(uv),v0
	addr	r20,ru
	or	#1,<>#-16,r4
}
{	addr	r21,rv
	addm	r20,r20,r8
	sub_sv	v4,v6
}
{	bits	#10,>>#0,r0
	subm	r12,r12,r12
}
`L174_28:
{	mv_s	r21,r11
	rts
	neg	r8
}
{	st_s	r12,MPR_WXCLXHYCTY
	addr	r8,ru
	neg	r11
}
{	addr	r11,rv
	mv_s	r9,r0
	sub	r1,r1
}
`L174_3c:
{	bra	c0eq,`L174_28
	ld_p	(uv),v0
	cmp	#0,r0
}
{	bra	eq,`L174_3c
	addr	r20,ru
	addm	r23,r31,r31
	add_sv	v4,v6
}
{	addm	r4,r9,r9
	bits	#10,>>#0,r0
}
{	addr	r21,rv
	dec	rc0
}
	ld_s	ru,r10
	ld_s	rv,r11
`L174_62:
{	bra	c0eq,`L174_7a
	ld_p	(uv),v0
	addm	r4,r12,r12
	cmp	#0,r0
}
{	bra	ne,`L174_62
	addr	r20,ru
}
{	addr	r21,rv
	dec	rc0
}
	bits	#10,>>#0,r0
`L174_7a:
{	st_s	r12,MPR_WXCLXHYCTY
	mul	#1,r12,>>#16,r12
	sub	r21,>>#-1,r11
}
{	st_s	r9,MPR_TransPix
	mvr	r11,rv
	sub	r8,r10
}
{	mvr	r10,ru
	st_s	r12,rc0
	sub	#1,>>#-15,r7
}
{	addr	r7,ru
	subm	r20,r20,r20
	st_s	r27,MPR_AlphaBackup
	copy	r20,r11
}
{	addr	r7,rv
	mv_s	#$40000000,r19
	copy	r21,r15
}
{	ld_p	(uv),v0
	addr	#$10000,ru
	lsr	#1,r19,r21
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	mul	#1,r19,>>acshift,r7
	copy	r21,r22
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	mul	#1,r0,>>#1,r0
	sub	r23,r31,r3
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	addr	#$ffff0000,rx
}
{	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
	ld_p	(r12),v3
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
`L174_110:
{	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
	add_p	v0,v1,v1
	mul_p	r7,v3,>>#30,v3
}
{	ld_p	(uv),v7
	addr	#$10000,rv
	sub_p	v1,v2,v2
	mul	#1,r19,>>acshift,r7
}
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	add_p	v3,v2,v2
	mul	#1,r0,>>#1,r0
}
{	ld_p	(uv),v2
	addr	#$ffff0000,rv
	lsr	#1,r28,r27
	mul_p	r31,v2,>>#30,v7
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	add	r23,r3
}
{	add_p	v1,v7,v7
	ld_p	(r27),v1
	mul	#1,r8,>>#1,r8
}
{	ld_p	(r12),v3
	mul_p	v6,v7,>>#30,v7
	add_p	v4,v6,v6
	addr	#$10000,rx
}
{	bra	c0ne,`L174_110
	ld_p	(r8),v2
	sub_p	v0,v1,v1
	mul	#1,r3,>>acshift,r31
}
{	sub_p	v5,v7,v7
	mul_sv	ru,v1,>>#30,v1
	addr	r11,ru
}
{	st_pz	v7,(xy)
	sub_p	v2,v3,v3
	mul_sv	rv,v4,>>#30,v7
	addr	r15,rv
}
	ld_s	MPR_AlphaBackup,r27
{	ld_v	MPR_DUVZ,v5
	sub	r11,#$8000,r11
	addm	r23,r3,r31
}
{	addr	r11,ru
	ld_s	MPR_WXCLXHYCTY,r3
	sub	r15,#$8000,r15
}
{	ld_sv	MPR_DGRBA,v4
	addr	r15,rv
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L174_1f8:
{	bra	c0eq,`L174_23c
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L174_1f8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L174_23c:
{	rts
	st_s	#$200000,linpixctl
}
	ld_s	MPR_TransPix,r0
	sub	r1,r1

	.segment	inn2FB
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v6,v6
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
	add	r22,r30
}
{	msb	r30,r7
	addr	#$ffff8000,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#1,r0
`L175_8c:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	and	#$7ff,r16,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L175_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	ld_sv	MPR_DGRBA,v4
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	add_p	v4,v6,v6
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L175_128:
{	ld_p	(uv),v4
	add	#1,r7,r19
	addr	#$ffff8000,ru
}
{	addr	#$ffff8000,rv
	add_p	v1,v2,v2
}
{	mul_p	v6,v2,>>#30,v2
	add	r22,r30
}
{	bra	c0ne,`L175_8c
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	lsr	#1,r0
}
{	ld_sv	MPR_DGRBA,v4
	sub	r22,>>#-1,r30
}
	ld_s	MPR_AlphaBackup,r27
{	ld_s	MPR_WXCLXHYCTY,r3
	add_p	v4,v6,v6
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L175_1a8:
{	bra	c0eq,`L175_1ec
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L175_1a8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L175_1ec:
	ld_s	xyctl,r2
	sub	r0,r0
{	rts
	and	#$10000000,r2,r2
}
{	st_s	#0,acshift
	or	#$200000,r2,r2
}
{	st_s	r2,linpixctl
	sub	r1,r1
}

	.segment	inn2FE
	.origin	$20300da8

{	msb	r30,r7
	st_s	r27,MPR_AlphaBackup
}
	sub	#9,r7,r3
	as	>>r3,r30,r3
	add	#MPR_RecipLUT-$100,r3,r3
{	ld_w	(r3),r15
	sub_p	v4,v6,v6
}
{	st_s	r7,acshift
	add	#1,r7,r19
}
{	mul	r15,r30,>>acshift,r27
	add	r22,r30
}
	msb	r30,r7
	sub	r27,#$40000000,r27
{	mul	r15,r27,>>#29,r27
	sub	#9,r7,r3
}
	as	>>r3,r30,r3
{	mv_s	r27,r1
	mul	r28,r27,>>r19,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	mul	r29,r1,>>r19,r1
	ld_w	(r3),r15
}
{	st_s	r7,acshift
	mvr	r27,ru
}
{	mul	r15,r30,>>acshift,r27
	mvr	r1,rv
	add	#1,r7,r19
}
{	ld_p	(uv),v4
	addr	#$ffff8000,ru
	add	r22,r30
}
{	msb	r30,r7
	addr	#$ffff8000,rv
}
{	ld_p	(uv),v0
	addr	#$10000,ru
}
{	ld_p	(uv),v1
	addr	#$10000,rv
}
	lsr	#1,r0
`L176_8c:
{	ld_p	(uv),v3
	addr	#$ffff0000,ru
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_p	(uv),v2
	mul	#1,r4,>>#1,r4
	sub	r27,#$40000000,r27
}
{	ld_p	(r0),v0
	mul	#1,r12,>>#1,r12
	sub	#9,r7,r3
}
{	ld_p	(r4),v1
	mul	#1,r8,>>#1,r8
	as	>>r3,r30,r3
}
{	ld_p	(r12),v3
	mul	r15,r27,>>#29,r27
	add	#MPR_RecipLUT-$100,r3,r3
}
{	ld_p	(r8),v2
	sub_p	v0,v1,v1
}
{	st_s	r7,acshift
	mul_p	ru,v1,>>#30,v1
	and	#$7ff,r16,r16
}
{	mv_s	r27,r11
	sub_p	v2,v3,v3
	mul	r28,r27,>>r19,r27
}
{	ld_w	(r3),r15
	mul_p	ru,v3,>>#30,v3
	add_p	v0,v1,v1
}
{	bra	ne,`L176_128
	sub_p	v1,v2,v2
	mul	r29,r11,>>r19,r11
	ld_sv	MPR_DGRBA,v4
}
{	add_p	v3,v2,v2
	mvr	r27,ru
	dec	rc0
	mul	r15,r30,>>acshift,r27
}
{	mul_p	rv,v2,>>#30,v2
	add_p	v4,v6,v6
	mvr	r11,rv
	mv_s	r31,r11
}
	mv_s	#0,r11
`L176_128:
{	ld_p	(uv),v4
	add	#1,r7,r19
	addr	#$ffff8000,ru
}
{	addr	#$ffff8000,rv
	add_p	v1,v2,v2
}
{	mv_s	#$20000000,r3
	mul_p	v6,v2,>>#30,v2
	add	r22,r30
}
{	bra	c0ne,`L176_8c
	ld_p	(uv),v0
	addr	#$10000,ru
	msb	r30,r7
}
{	ld_p	(uv),v1
	addr	#$10000,rv
	subm	r3,r10,r10
	sub	r3,r9
}
{	st_pz	v2,(xy)
	addr	#$10000,rx
	addm	r23,r31,r31
	lsr	#1,r0
}
{	ld_sv	MPR_DGRBA,v4
	sub	r22,>>#-1,r30
}
	ld_s	MPR_AlphaBackup,r27
{	ld_s	MPR_WXCLXHYCTY,r3
	add_p	v4,v6,v6
}
{	st_s	#$10400000,linpixctl
	sub	r11,r11
}
{	ld_p	MPR_ExtraColor,v3
	mvr	r11,rx
	or	#1,<>#2,r11
}
{	ld_pz	(xy),v1
	lsr	#16,r3
}
{	st_s	r3,rc0
	mul_p	r27,v3,>>#30,v2
	sub	r27,r11,r15
}
{	mul_p	r15,v1,>>#30,v1
	addr	#$10000,rx
	dec	rc0
	add	r19,r27
}
`L176_1b8:
{	bra	c0eq,`L176_1fc
	ld_pz	(xy),v0
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v1,v1
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r15,v0,>>#30,v0
	add	r19,r27
}
{	bra	c0ne,`L176_1b8
	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	dec	rc0
	sub	r27,r11,r15
}
{	add_p	v2,v0,v0
	mul_p	r27,v3,>>#30,v2
}
{	st_pz	v0,(xy)
	addr	#$20000,rx
	mul_p	r15,v1,>>#30,v1
	add	r19,r27
}
`L176_1fc:
{	rts
	st_s	#$200000,linpixctl
}
{	st_s	#0,acshift
	sub	r0,r0
}
	sub	r1,r1
