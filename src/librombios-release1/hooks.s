; hooks.s: the BIOS entry points as SDK release 1 has them: with the
; biostb2 table, and without __CompatibilityMode, which release 2 added in
; its place. Written from release 1's object with tools/nuon-asmsrc.py.

	.export	__CommSend
	.export	__CommSendInfo
	.export	__CommRecvInfo
	.export	__CommRecvInfoQuery
	.export	__CommSendRecv
	.export	__CommSendRecvInfo
	.export	__ControllerInitialize
	.export	__ControllerExtendedInfo
	.export	__TimeOfDay
	.export	__syncmem
	.export	__DCacheSyncRegion
	.export	__synccache
	.export	__DCacheSync
	.export	__invalidatemem
	.export	__DCacheInvalidateRegion
	.export	__flushcache
	.export	__DCacheFlush
	.export	__TimerInit
	.export	__TimeElapsed
	.export	__TimeToSleep
	.export	__MPEAlloc
	.export	__MPEAllocSpecific
	.export	__MPEFree
	.export	__MPEsAvailable
	.export	__IntSetVectorX
	.export	__IntGetVector
	.export	__VidSync
	.export	__VidSetup
	.export	__VidConfig
	.export	__VidQueryConfig
	.export	__VidChangeBase
	.export	__VidChangeScroll
	.export	__VidSetCLUTRange
	.export	__BiosInit
	.export	__BiosExit
	.export	__BiosReboot
	.export	__BiosPoll
	.export	__BiosPauseMsg
	.export	__AudioQueryChannelMode
	.export	__AudioSetChannelMode
	.export	__AudioQuerySampleRates
	.export	__AudioSetSampleRate
	.export	__AudioReset
	.export	__AudioMute
	.export	__AudioSetDMABuffer
	.export	__MemInit
	.export	__MemAdd
	.export	__MemAlloc
	.export	__MemFree
	.export	__MemLocalScratch
	.export	__MemLoadCoffX
	.export	__DownloadCoff
	.export	__StreamLoadCoff
	.export	__DMALinear
	.export	__DMABiLinear
	.export	__FileOpen
	.export	__FileClose
	.export	__FileRead
	.export	__FileWrite
	.export	__FileIoctl
	.export	__FileFstat
	.export	__FileStat
	.export	__FileIsatty
	.export	__FileLseek
	.export	__FileLink
	.export	__FileLstat
	.export	__FileUnlink
	.export	__NetAccept
	.export	__NetBind
	.export	__NetConnect
	.export	__NetGethostname
	.export	__NetGetpeername
	.export	__NetGetsockname
	.export	__NetGetsockopt
	.export	__NetListen
	.export	__NetRecv
	.export	__NetRecvfrom
	.export	__NetRecvmsg
	.export	__NetSend
	.export	__NetSendmsg
	.export	__NetSendto
	.export	__NetSethostname
	.export	__NetSetsockopt
	.export	__NetShutdown
	.export	__NetSocket
	.export	__comm_send
	.export	__CommSendDirect
	.export	__comm_recv
	.export	comm_recv
	.export	__comm_query
	.export	_serial_delay
	.export	_serial_read
	.export	_serial_write
	.export	_serial_write_direct
	.export	__MediaOpen
	.export	__MediaClose
	.export	__MediaGetDevicesAvailable
	.export	__MediaGetInfo
	.export	__MediaGetStatus
	.export	__MediaRead
	.export	__MediaWrite
	.export	__MediaIoctl
	.export	__spinwait
	.export	__CacheConfigX
	.export	__LoadGame
	.export	__LoadPE
	.export	__Dma_wait
	.export	__Dma_do
	.export	__PatchJumptable
	.export	__BiosResume
	.export	__MPEStop
	.export	__MPERun
	.export	__MPEWait
	.export	__MPEReadRegister
	.export	__MPEWriteRegister
	.export	__SetParentalControl
	.export	__GetParentalControl
	.export	__BiosGetInfo
	.export	__LoadTest
	.export	__MPELoad
	.export	__MPEAllocThread
	.export	__MediaInitMPE
	.export	__MediaShutdownMPE
	.export	__SecureForPE
	.export	__StartImageValid
	.export	__SetStartImage
	.export	__GetStartImage
	.export	__FindName
	.export	__DeviceDetect
	.export	__MPERunThread
	.export	__BiosIRMask
	.export	__ChangeDisk
	.export	__DiskChange
	.export	__GetTotalDiskSlots
	.export	__DiskGetTotalSlots
	.export	__pf_add_driver
	.export	__SetDefaultColor
	.export	__DisplayBootImage
	.export	_serial_write_cmd
	.export	__GetMemDevice
	.export	__WriteMemDevSector
	.export	__ReadMemDev
	.export	__AttachFsDevice
	.export	__DiskEject
	.export	__EjectDisk
	.export	__DiskRetract
	.export	__GetSystemSettingsBuffer
	.export	__GetSystemSetting
	.export	__SetSystemSetting
	.export	__GetSystemSettingLength
	.export	__LoadSystemSettings
	.export	__StoreSystemSettings
	.export	__mount
	.export	__MPEStatus
	.export	_kprintf
	.export	__ControllerPollRate
	.export	__VidSetOutputType
	.export	__LoadDefaultSystemSettings
	.export	__SetISRExitHook
	.export	_environ
	.export	__MediaWaiting
	.export	__LostPackets
	.export	__IntNesting

__CommSend = $80000000
__CommSendInfo = $80000008
__CommRecvInfo = $80000010
__CommRecvInfoQuery = $80000018
__CommSendRecv = $80000020
__CommSendRecvInfo = $80000028
__ControllerInitialize = $80000030
__ControllerExtendedInfo = $80000038
__TimeOfDay = $80000040
__syncmem = $80000048
__DCacheSyncRegion = $80000048
__synccache = $80000050
__DCacheSync = $80000050
__invalidatemem = $80000058
__DCacheInvalidateRegion = $80000058
__flushcache = $80000060
__DCacheFlush = $80000060
__TimerInit = $80000068
__TimeElapsed = $80000070
__TimeToSleep = $80000078
__MPEAlloc = $80000080
__MPEAllocSpecific = $80000088
__MPEFree = $80000090
__MPEsAvailable = $80000098
__IntSetVectorX = $800000a0
__IntGetVector = $800000a8
__VidSync = $800000b0
__VidSetup = $800000b8
__VidConfig = $800000c0
__VidQueryConfig = $800000c8
__VidChangeBase = $800000d0
__VidChangeScroll = $800000d8
__VidSetCLUTRange = $800000e0
__BiosInit = $800000e8
__BiosExit = $800000f0
__BiosReboot = $800000f8
__BiosPoll = $80000100
__BiosPauseMsg = $80000108
__AudioQueryChannelMode = $80000110
__AudioSetChannelMode = $80000118
__AudioQuerySampleRates = $80000120
__AudioSetSampleRate = $80000128
__AudioReset = $80000130
__AudioMute = $80000138
__AudioSetDMABuffer = $80000140
__MemInit = $80000148
__MemAdd = $80000150
__MemAlloc = $80000158
__MemFree = $80000160
__MemLocalScratch = $80000168
__MemLoadCoffX = $80000170
__DownloadCoff = $80000178
__StreamLoadCoff = $80000180
__DMALinear = $80000188
__DMABiLinear = $80000190
__FileOpen = $80000198
__FileClose = $800001a0
__FileRead = $800001a8
__FileWrite = $800001b0
__FileIoctl = $800001b8
__FileFstat = $800001c0
__FileStat = $800001c8
__FileIsatty = $800001d0
__FileLseek = $800001d8
__FileLink = $800001e0
__FileLstat = $800001e8
__FileUnlink = $800001f0
__NetAccept = $800001f8
__NetBind = $80000200
__NetConnect = $80000208
__NetGethostname = $80000210
__NetGetpeername = $80000218
__NetGetsockname = $80000220
__NetGetsockopt = $80000228
__NetListen = $80000230
__NetRecv = $80000238
__NetRecvfrom = $80000240
__NetRecvmsg = $80000248
__NetSend = $80000250
__NetSendmsg = $80000258
__NetSendto = $80000260
__NetSethostname = $80000268
__NetSetsockopt = $80000270
__NetShutdown = $80000278
__NetSocket = $80000280
__comm_send = $80000288
__CommSendDirect = $80000288
__comm_recv = $80000290
comm_recv = $80000290
__comm_query = $80000298
_serial_delay = $800002a0
_serial_read = $800002a8
_serial_write = $800002b0
_serial_write_direct = $800002b8
__MediaOpen = $800002c0
__MediaClose = $800002c8
__MediaGetDevicesAvailable = $800002d0
__MediaGetInfo = $800002d8
__MediaGetStatus = $800002e0
__MediaRead = $800002e8
__MediaWrite = $800002f0
__MediaIoctl = $800002f8
__spinwait = $80000300
__CacheConfigX = $80000308
__LoadGame = $80000310
__LoadPE = $80000318
__Dma_wait = $80000320
__Dma_do = $80000328
__PatchJumptable = $80000330
__BiosResume = $80000338
__MPEStop = $80000340
__MPERun = $80000348
__MPEWait = $80000350
__MPEReadRegister = $80000358
__MPEWriteRegister = $80000360
__SetParentalControl = $80000368
__GetParentalControl = $80000370
__BiosGetInfo = $80000378
__LoadTest = $80000380
__MPELoad = $80000388
__MPEAllocThread = $80000390
__MediaInitMPE = $80000398
__MediaShutdownMPE = $800003a0
__SecureForPE = $800003a8
__StartImageValid = $800003b0
__SetStartImage = $800003b8
__GetStartImage = $800003c0
__FindName = $800003c8
__DeviceDetect = $800003d0
__MPERunThread = $800003d8
__BiosIRMask = $800003e0
__ChangeDisk = $800003e8
__DiskChange = $800003e8
__GetTotalDiskSlots = $800003f0
__DiskGetTotalSlots = $800003f0
__pf_add_driver = $800003f8
__SetDefaultColor = $80000400
__DisplayBootImage = $80000408
_serial_write_cmd = $80000410
__GetMemDevice = $80000418
__WriteMemDevSector = $80000420
__ReadMemDev = $80000428
__AttachFsDevice = $80000430
__DiskEject = $80000438
__EjectDisk = $80000438
__DiskRetract = $80000440
__GetSystemSettingsBuffer = $80000448
__GetSystemSetting = $80000450
__SetSystemSetting = $80000458
__GetSystemSettingLength = $80000460
__LoadSystemSettings = $80000468
__StoreSystemSettings = $80000470
__mount = $80000478
__MPEStatus = $80000480
_kprintf = $80000488
__ControllerPollRate = $80000490
__VidSetOutputType = $80000498
__LoadDefaultSystemSettings = $800004a0
__SetISRExitHook = $800004a8
_environ = $80000800
__MediaWaiting = $80000804
__LostPackets = $80000808
__IntNesting = $8000080c

	.segment	biostab
	.origin	$80000000
	.align.v

	.ds.s	1396

	.segment	cookie
	.origin	$8000f000

	.ds.s	81

	.segment	biostb2
	.origin	$20100c80
	.align.v

	.ds.s	129
