; dvdJumpTable.s: the presentation engine's API entry points, at fixed addresses in the player
; Written from SDK release 2's object with tools/nuon-asmsrc.py.

	.export	_API_EnterPE
	.export	_API_NDK
	.export	_API_DVD
	.export	_API_VCD
	.export	_API_CDA
	.export	_API_VLM
	.export	_API_SVR
	.export	_API_DVD_AUDIO
	.export	_API_GetCGMS
	.export	_API_SetCGMS
	.export	_API_Eject
	.export	_API_Retract
	.export	_API_IsNDK
	.export	_API_IsDVD
	.export	_API_IsDVD_AUDIO
	.export	_API_IsVCD
	.export	_API_IsCDA
	.export	_API_IsVLM
	.export	_API_IsSVR
	.export	_API_JoyReset
	.export	_API_JoyPoll
	.export	_API_IsSet
	.export	_API_WasSet
	.export	_API_WasReleased
	.export	_API_JoyData
	.export	_API_JoyXData
	.export	_API_JoyYData
	.export	_API_STC
	.export	_API_GetMsClk
	.export	_API_SetMsClk
	.export	_API_WaitMs
	.export	_API_GetFieldCounter
	.export	_API_HostGetChar
	.export	_API_HostPutChar
	.export	_API_HostPeekChar
	.export	_API_HostQuery
	.export	_API_HostPeek
	.export	_API_HostWrite
	.export	_API_TryHostSend
	.export	_API_EchoEnable
	.export	_API_EchoDisable
	.export	_API_FindDiskType
	.export	_API_DriveReset
	.export	_API_TitleKey
	.export	_API_SearchDisk
	.export	_API_DMA_Read32
	.export	_API_DVD_IFO_Read
	.export	_API_DVD_SetEndOfDataSector
	.export	_API_DVD_SetEndOfLayer0Sector
	.export	_API_DVD_DiskIsOppositeTrack
	.export	_API_DVD_DiskIsParallelTrack
	.export	_API_CSS_ReadKeyA
	.export	_API_CSS_ReadKeyB
	.export	_API_StopDrive
	.export	_API_DVD_ReadPSNsToCDI
	.export	_API_DiskType
	.export	_API_DVD_IsDiskOppositeTrack
	.export	_API_DVD_DriveSetDiskMode
	.export	_API_ReadPSNs
	.export	_API_FastReadPSNs
	.export	_API_ReadCPR_MAI
	.export	_API_StartReadPSNs
	.export	_API_ReadPSNsDone
	.export	_API_ResetReadPSNs
	.export	_API_TrickType
	.export	_API_I2C_StartMasterRead
	.export	_API_I2C_StartMasterWrite
	.export	_API_I2C_StartMasterWriteThenRead
	.export	_API_I2C_MasterWriteDone
	.export	_API_I2C_MasterReadDone
	.export	_API_I2C_MasterWriteThenReadDone
	.export	_API_I2C_MasterReset
	.export	_API_FindVMG_Key
	.export	_API_VMG
	.export	_API_FindTitleKey
	.export	_API_VTSN
	.export	_API_RLBN_To_PSN
	.export	_API_LSN_To_PSN
	.export	_API_FindUDFFile
	.export	_API_FirstLSN
	.export	_API_FirstDataSector
	.export	_API_DVD_Mount
	.export	_API_DVD_UnMount
	.export	_API_HasDVDVideo
	.export	_API_HasDVDAudio
	.export	_API_SelectDVDVideo
	.export	_API_SelectDVDAudio
	.export	_API_FindDiskKey
	.export	_API_SetDiskKey
	.export	_API_SetTitleKey
	.export	_API_SetEndOfDataSector
	.export	_API_SetEndOfLayer0Sector
	.export	_API_DVD_TempRead
	.export	_API_DVD_ReadBlock
	.export	_API_DVD_ReadBlocks
	.export	_API_FP_Ready
	.export	_API_FP_Send
	.export	_API_HaveIRInput
	.export	_API_IR_Receive
	.export	_API_PollIRController
	.export	_API_FlashErase
	.export	_API_HaveFlash
	.export	_API_FlashBusy
	.export	_API_FlashRead
	.export	_API_FlashWrite
	.export	_API_FetchNVData
	.export	_API_StoreNVData
	.export	_API_Start
	.export	_API_GetControlEvent
	.export	_API_TranslateEvent
	.export	_API_FLDisplay
	.export	_API_MemScratch
	.export	_API_StackInfoAddress
	.export	_API_CommXmit
	.export	_API_DVD_IFO_ReadBlocks
	.export	_API_IsTrayOut
	.export	_API_DVD_ReMount
	.export	_API_LoadPE
	.export	_API_SetPowerState
	.export	_API_DVD_DriveIsTrayChanging
	.export	_API_CancelAPS
	.export	_API_TVSystem
	.export	_API_IsTrayEmpty
	.export	_API_ReadPSNsOK
	.export	_API_SetDiskType
	.export	_API_GetTitleKey
	.export	_API_FlashSectorSize
	.export	_API_GetError
	.export	_API_AUDIOSetDACSize
	.export	_API_AUDIOSetOutChannels
	.export	_API_AUDIOSetIEC958Output
	.export	_API_AUDIOSetLevelTrim
	.export	_API_AUDIOSetMasterVolume
	.export	_API_AUDIOSetCenterChannelBoost
	.export	_API_AUDIOSetMute
	.export	_API_AUDIOSetAC3CompressionMode
	.export	_API_AUDIOSetAC3DynamicRange
	.export	_API_AUDIOSetAC3DownmixMode
	.export	_API_AUDIOSetPrologicSurroundDelay
	.export	_API_AUDIOSetUserSpeakerDelay
	.export	_API_AUDIOSetPrologicAutobalance
	.export	_API_AUDIOTestToneMode
	.export	_API_AUDIOSetKaraokeMode
	.export	_API_AUDIOUserSpeakerSetting
	.export	_API_AUDIOGetBSI
	.export	_API_AUDIOSetMuteSlopes
	.export	_API_AUDIOSetAutoChannelMatchMode
	.export	_API_AUDIOSetDualMonoMode
	.export	_API_AUDIOSetStereoType
	.export	_API_AUDIOSetDynamicRangeControl
	.export	_API_AUDIOSetCDDAMode
	.export	_API_AUDIOSetLPCMMode
	.export	_API_AUDIOSetAutoMuteSlopes
	.export	_API_AUDIOStartPCM
	.export	_API_AUDIOStopPCM
	.export	_API_AUDIOPausePCM
	.export	_API_AUDIOResumePCM
	.export	_API_AUDIOGetStatusCountPCM
	.export	_API_AUDIOSetGainPCM
	.export	_API_AUDIOGetDecoderInfo
	.export	_API_AUDIOSetHDCDState
	.export	_API_AUDIOSetAutoMute
	.export	_API_AUDIO2XAllowed
	.export	_API_AUDIODTSBitstreamAllowed
	.export	_API_AUDIOGetSlopeStatus
	.export	_API_AUDIOSetCGMS
	.export	_API_AUDIOSetSPDIFSampleSize
	.export	_API_AUDIOSetKaraokeParameters
	.export	_API_CDDAIsAudioCD
	.export	_API_CDDASpectrumAnalyzer
	.export	_API_VLMEnter
	.export	_API_VLMExit
	.export	_API_VLMChangeEffect
	.export	_API_CDDAMount
	.export	_API_CDDAUnMount
	.export	_API_CDDAInit
	.export	_API_CDDAEject
	.export	_API_CDDAPlayMSF
	.export	_API_CDDAPlayTrack
	.export	_API_CDDAFastForward
	.export	_API_CDDAFastReverse
	.export	_API_CDDAPlaybackControl
	.export	_API_CDDAStop
	.export	_API_CDDAPause
	.export	_API_CDDAGetCurrentPlaymode
	.export	_API_CDDAGetTrackinfo
	.export	_API_CDDAGetDiskinfo
	.export	_API_CDDAGetCurrentQ
	.export	_API_CDDAStartReadLeadIn
	.export	_API_CDDAContinueReadLeadIn
	.export	_API_CDDAStopReadLeadIn
	.export	_API_CDDAGetLeadInData
	.export	_API_CDDAStartTOCParse
	.export	_API_VLMChangeParameter
	.export	_API_VLMGetParameter
	.export	_API_CDDAAnalyzerChangeParameter
	.export	_API_CDDAPlaybackBoundary
	.export	_API_MP3
	.export	_API_MP3Mount
	.export	_API_MP3Unmount
	.export	_API_MP3NumAlbums
	.export	_API_MP3GetAlbum
	.export	_API_MP3GetTrack
	.export	_API_MP3Play
	.export	_API_MP3Stop
	.export	_API_MP3Pause
	.export	_API_MP3SpeedControl
	.export	_API_MP3RawReadSectors
	.export	_API_MP3GetStatus
	.export	_API_IsMP3
	.export	_API_VLMSetCategory
	.export	_API_VLMTranslateEffectNumber
	.export	_API_MP3ReadExtendedTrackInfo
	.export	_API_VLMInstallEffects
	.export	_API_StepOneFrame
	.export	_API_AUDIOStreamSelection
	.export	_API_SetSPPalette
	.export	_API_SPStreamSelection
	.export	_API_VideoAttributes
	.export	_API_ChangeAngle
	.export	_API_Speed
	.export	_API_Rate
	.export	_API_ForwardSpeed
	.export	_API_BackwardSpeed
	.export	_API_IsForward
	.export	_API_IsReverse
	.export	_API_PauseOn
	.export	_API_PauseOff
	.export	_API_Paused
	.export	_API_ReleaseVOBU_Still
	.export	_API_StillOff
	.export	_API_StopDVD
	.export	_API_SetButton
	.export	_API_PresentCell
	.export	_API_CellReadDone
	.export	_API_StartCellStill
	.export	_API_CellStillDone
	.export	_API_VOBU_UOP_CTL
	.export	_API_IsPresenting
	.export	_API_InVOBU_Still
	.export	_API_GetVOBU_Count
	.export	_API_FetchNAVPACK
	.export	_API_PTM
	.export	_API_S_PTM
	.export	_API_E_PTM
	.export	_API_ELTM
	.export	_API_GetVOBU_EA
	.export	_API_SetVOBU_Count
	.export	_API_HideButton
	.export	_API_ProgramChange
	.export	_API_SetAngle
	.export	_API_ButtonDisplayMode
	.export	_API_NAVPACKADR
	.export	_API_GetNavPackAdr
	.export	_API_GetButtonCMD
	.export	_API_Button
	.export	_API_ButtonActivate
	.export	_API_SelectAndActivate
	.export	_API_UpperButton
	.export	_API_LowerButton
	.export	_API_LeftButton
	.export	_API_RightButton
	.export	_API_NumberOfButtons
	.export	_API_AutoActionButton
	.export	_API_ButtonSelect
	.export	_API_ButtonGroup
	.export	_API_AllowFOSL
	.export	_API_FreezeDisplayMode
	.export	_API_SlowDisplayMode
	.export	_API_TrickDisplayMode
	.export	_API_VOBU_Jump
	.export	_API_GetAngle
	.export	_API_AllowFSTA
	.export	_API_GetAudioStreamNumber
	.export	_API_GetSPStreamNumber
	.export	_API_PresentVOB
	.export	_API_SetScreenFit
	.export	_API_VOBU_HasVideo
	.export	_API_SetAudioStreamNumber
	.export	_API_CSS
	.export	_API_PresentStream
	.export	_API_CancelProcessedFrame
	.export	_API_DisplayProcessedFrame
	.export	_API_DisplayingFrame
	.export	_API_PresentDualStream
	.export	_API_GetNonVideoNavPackAdr
	.export	_API_SetPECompatLevel
	.export	_API_ButtonOffsetNo
	.export	_API_DVDA_PresentCell
	.export	_API_DVDA_CellReadDone
	.export	_API_DVDA_IsPresenting
	.export	_API_DVDA_ProgramChange
	.export	_API_DVDA_Stop
	.export	_API_DVDA_ReadASVU
	.export	_API_DVDA_IsReadASVUCompleted
	.export	_API_DVDA_DisplayASV
	.export	_API_DVDA_SetVideoEffectASV
	.export	_API_DVDA_GetHLI
	.export	_API_DVDA_GetNewRTI
	.export	_API_DVDA_PTM
	.export	_API_DVDA_AudioAttribute
	.export	_API_DVDA_ButtonDisplayMode
	.export	_API_DVDA_HideButton
	.export	_API_DVDA_GetButtonCMD
	.export	_API_DVDA_Button
	.export	_API_DVDA_ButtonActivate
	.export	_API_DVDA_SelectAndActivate
	.export	_API_DVDA_UpperButton
	.export	_API_DVDA_LowerButton
	.export	_API_DVDA_LeftButton
	.export	_API_DVDA_RightButton
	.export	_API_DVDA_NumberOfButtons
	.export	_API_DVDA_AutoActionButton
	.export	_API_DVDA_SetButton
	.export	_API_DVDA_ButtonSelect
	.export	_API_DVDA_ButtonGroup
	.export	_API_DVDA_SetSPPalette
	.export	_API_DVDA_SPStreamSelection
	.export	_API_DVDA_IsDisplayASVCompleted
	.export	_API_DVDA_SelectButton
	.export	_API_NTC
	.export	_API_IsNTC
	.export	_API_SVR_Stop
	.export	_API_SVR_PlayStartupImage
	.export	_API_SVR_StartupImageSize
	.export	_API_SVR_StartupImageAddr
	.export	_API_HostFileOpen
	.export	_API_HostFileWrite
	.export	_API_HostFileClose
	.export	_API_StartMPE
	.export	_API_Recv
	.export	_API_PE_Version
	.export	_API_IRReset
	.export	_API_IRSetPollRate
	.export	_API_IRSetMode
	.export	_API_IRGetMode
	.export	_API_IRFlush
	.export	_API_FLReset
	.export	_API_FLSetMode
	.export	_API_FLGetMode
	.export	_API_GetNumOfTray
	.export	_API_GetTrayStatus
	.export	_API_TrayOpen
	.export	_API_TrayClose
	.export	_API_SelectDisc
	.export	_API_UpdateSysInfo
	.export	_API_HostFileRead
	.export	_API_HostFileDone
	.export	_API_HostFilePointer
	.export	_API_STB
	.export	_API_IsSTB
	.export	_API_IOCTL
	.export	_API_AllowGoToPSN
	.export	_API_FindSectorKey
	.export	_API_PlayElementaryStream
	.export	_API_GetSTB_GraphicsOperation
	.export	_API_GetSTB_DisplayControlOperation
	.export	_API_GetSTB_MPEG_Operation
	.export	_API_GetSTB_MiscOperation
	.export	_API_GetSTB_SND_Operation
	.export	_API_SetHostResponse
	.export	_API_STB_ProgramChange
	.export	_API_STB_IsPresenting
	.export	_API_STB_SequenceDone
	.export	_API_STB_PlayPESVideo
	.export	_API_STB_PlayPESAudio
	.export	_API_STB_StopPESVideo
	.export	_API_STB_StopPESAudio
	.export	_API_DMA_Write
	.export	_API_SourceType
	.export	_API_STB_DRMInit
	.export	_API_STB_DRMDecryptTest
	.export	_API_STB_DRMDestroy
	.export	_API_GetSTB_DRM_Operation
	.export	_API_GetSTB_STC_Operation
	.export	_API_STB_STCDelta
	.export	_API_GetExtControlEvent
	.export	_API_DENCGetAttribute
	.export	_API_DENCSetAttribute
	.export	_API_STB_TrickMode
	.export	_API_HostPutString
	.export	_API_STB_Clock
	.export	_API_STB_ResetErrorCounters
	.export	_API_STB_GetErrorCounterAddress
	.export	_API_STB_CaptionSet
	.export	_API_DriveIOControl
	.export	_API_VCDMount
	.export	_API_VCDUnMount
	.export	_API_VCDPlayMSF
	.export	_API_VCDSetVideoStreamID
	.export	_API_VCDStopPlay
	.export	_API_VCDPause_On
	.export	_API_VCDPause_Off
	.export	_API_VCDSetAutoPause
	.export	_API_VCDJumpToFirstIPicture
	.export	_API_VCDCheckCDSector
	.export	_API_VCDGetCDSector
	.export	_API_VCDGetIPictureCount
	.export	_API_VCDSetIPictureCount
	.export	_API_VCDGetCurMSF
	.export	_API_VCDGetCurSeqHdrMSF
	.export	_API_VCDGetCurVidPTS
	.export	_API_VCDSingleStep
	.export	_API_VCDReadQChannel
	.export	_API_VCDReadSeqHdr
	.export	_API_VCDAbortStayAtLocation
	.export	_API_VCDSetMSF
	.export	_API_VCDGetVideoInfo
	.export	_API_VCDClearVideoInfo
	.export	_API_VCDIsPickupStay
	.export	_API_VCDIsPaused
	.export	_API_VCDGetTOCInfo
	.export	_API_VCDIsPresenting
	.export	_API_VCDIsReadingData
	.export	_API_VCDGetCurEndMSF
	.export	_API_VCDGetCurAudPTS
	.export	_API_VCDGetCurPTM
	.export	_API_VCDGetCurVid_S_PTM
	.export	_API_VCDGetCurAud_S_PTM
	.export	_API_VCDMoveToLeadIn
	.export	_API_VCDForwardSpeed
	.export	_API_VCDBackwardSpeed
	.export	_API_VCDFastForward
	.export	_API_VCDFastReverse
	.export	_API_VCDSlowDisplayMode
	.export	_API_VCDFreezeDisplayMode
	.export	_API_VCDTrickDisplayMode
	.export	_API_VCDSpeed
	.export	_API_VCDPaused
	.export	_API_VCDIsForward
	.export	_API_VCDIsFast
	.export	_API_VCDIsPlayComplete
	.export	_API_VCDPlayTrack
	.export	_API_VCDGetCurTrack
	.export	_API_VCDMenuBuffer
	.export	_API_VCDSetPlayComplete
	.export	_API_VCDResetTOC
	.export	_API_VCDSegmentContent
	.export	_API_GetZoom
	.export	_API_SetZoom
	.export	_API_GetDisplaySize
	.export	_API_GetEffectiveDisplaySize
	.export	_API_GetSourceShift
	.export	_API_SetSourceShift
	.export	_API_GetDisplayShift
	.export	_API_SetDisplayShift
	.export	_API_ResetMainDisplayWindow
	.export	_API_SetMainDisplayWindow
	.export	_API_OSD_BufferAddress
	.export	_API_AltOSD_BufferAddress
	.export	_API_OSD_BufferSize
	.export	_API_SetAndShowOSD
	.export	_API_ShowOSD
	.export	_API_HideOSD
	.export	_API_SetClutRange
	.export	_API_SetClut
	.export	_API_SetMain32bpp
	.export	_API_SetPixelSourceAttributes
	.export	_API_HideMain
	.export	_API_SetMainFilterPref
	.export	_API_CC_Enable
	.export	_API_SetBorder
	.export	_API_ScreenFit
	.export	_API_ScreenFitOff
	.export	_API_DisplayFrameInfo
	.export	_API_PermitSP
	.export	_API_PermitMain
	.export	_API_PermitOSD
	.export	_API_BlackLevelOn
	.export	_API_SetSourceAspect
	.export	_API_GetSourceAspect
	.export	_API_SetDisplayAspectPref
	.export	_API_GetDisplayAspectPref
	.export	_API_GetPermittedDisplayModes
	.export	_API_GetDisplayFmt
	.export	_API_SetScreenFitParams
	.export	_API_InScreenFit
	.export	_API_ImageEdit_BufferAddress
	.export	_API_SelectMainSource
	.export	_API_InquireMainSource
	.export	_API_VidCurrentField
	.export	_API_VidShutdown
	.export	_API_SetVideoLevelClamp
	.export	_API_SetSourceMpeg
	.export	_API_EnterScreenSaver
	.export	_API_ExitScreenSaver
	.export	_API_SetMainFieldMap
	.export	_API_GetMainFieldMap
	.export	_API_raw_plotpixel
	.export	_API_DMA_Pixel
	.export	_API_FIFORoom
	.export	_API_FIFOReset
	.export	_API_EnableAPS
	.export	_PTR_fgnd_sp
	.export	_PTR_bgnd_sp
	.export	_PTR_cur_sp
	.export	_PTR_nxt_sp
	.export	_PTR_STC
	.export	_PTR_VCDMenuBuffer
	.export	_PTR_DVDTrackBuffer
	.export	_PTR_NavPackBuffer
	.export	_PTR_SPBuffer
	.export	_PTR_NavigationBuffer
	.export	_PTR_DMA_ulongBuffer

_API_EnterPE = $80008000
_API_NDK = $80008008
_API_DVD = $80008010
_API_VCD = $80008018
_API_CDA = $80008020
_API_VLM = $80008028
_API_SVR = $80008030
_API_DVD_AUDIO = $80008038
_API_GetCGMS = $80008040
_API_SetCGMS = $80008048
_API_Eject = $80008050
_API_Retract = $80008058
_API_IsNDK = $80008060
_API_IsDVD = $80008068
_API_IsDVD_AUDIO = $80008070
_API_IsVCD = $80008078
_API_IsCDA = $80008080
_API_IsVLM = $80008088
_API_IsSVR = $80008090
_API_JoyReset = $80008098
_API_JoyPoll = $800080a0
_API_IsSet = $800080a8
_API_WasSet = $800080b0
_API_WasReleased = $800080b8
_API_JoyData = $800080c0
_API_JoyXData = $800080c8
_API_JoyYData = $800080d0
_API_STC = $800080d8
_API_GetMsClk = $800080e0
_API_SetMsClk = $800080e8
_API_WaitMs = $800080f0
_API_GetFieldCounter = $800080f8
_API_HostGetChar = $80008100
_API_HostPutChar = $80008108
_API_HostPeekChar = $80008110
_API_HostQuery = $80008118
_API_HostPeek = $80008120
_API_HostWrite = $80008128
_API_TryHostSend = $80008130
_API_EchoEnable = $80008138
_API_EchoDisable = $80008140
_API_FindDiskType = $80008148
_API_DriveReset = $80008150
_API_TitleKey = $80008158
_API_SearchDisk = $80008160
_API_DMA_Read32 = $80008168
_API_DVD_IFO_Read = $80008170
_API_DVD_SetEndOfDataSector = $80008178
_API_DVD_SetEndOfLayer0Sector = $80008180
_API_DVD_DiskIsOppositeTrack = $80008188
_API_DVD_DiskIsParallelTrack = $80008190
_API_CSS_ReadKeyA = $80008198
_API_CSS_ReadKeyB = $800081a0
_API_StopDrive = $800081a8
_API_DVD_ReadPSNsToCDI = $800081b0
_API_DiskType = $800081b8
_API_DVD_IsDiskOppositeTrack = $800081c0
_API_DVD_DriveSetDiskMode = $800081c8
_API_ReadPSNs = $800081d0
_API_FastReadPSNs = $800081d8
_API_ReadCPR_MAI = $800081e0
_API_StartReadPSNs = $800081e8
_API_ReadPSNsDone = $800081f0
_API_ResetReadPSNs = $800081f8
_API_TrickType = $80008200
_API_I2C_StartMasterRead = $80008208
_API_I2C_StartMasterWrite = $80008210
_API_I2C_StartMasterWriteThenRead = $80008218
_API_I2C_MasterWriteDone = $80008220
_API_I2C_MasterReadDone = $80008228
_API_I2C_MasterWriteThenReadDone = $80008230
_API_I2C_MasterReset = $80008238
_API_FindVMG_Key = $80008240
_API_VMG = $80008248
_API_FindTitleKey = $80008250
_API_VTSN = $80008258
_API_RLBN_To_PSN = $80008260
_API_LSN_To_PSN = $80008268
_API_FindUDFFile = $80008270
_API_FirstLSN = $80008278
_API_FirstDataSector = $80008280
_API_DVD_Mount = $80008288
_API_DVD_UnMount = $80008290
_API_HasDVDVideo = $80008298
_API_HasDVDAudio = $800082a0
_API_SelectDVDVideo = $800082a8
_API_SelectDVDAudio = $800082b0
_API_FindDiskKey = $800082b8
_API_SetDiskKey = $800082c0
_API_SetTitleKey = $800082c8
_API_SetEndOfDataSector = $800082d0
_API_SetEndOfLayer0Sector = $800082d8
_API_DVD_TempRead = $800082e0
_API_DVD_ReadBlock = $800082e8
_API_DVD_ReadBlocks = $800082f0
_API_FP_Ready = $800082f8
_API_FP_Send = $80008300
_API_HaveIRInput = $80008308
_API_IR_Receive = $80008310
_API_PollIRController = $80008318
_API_FlashErase = $80008320
_API_HaveFlash = $80008328
_API_FlashBusy = $80008330
_API_FlashRead = $80008338
_API_FlashWrite = $80008340
_API_FetchNVData = $80008348
_API_StoreNVData = $80008350
_API_Start = $80008358
_API_GetControlEvent = $80008360
_API_TranslateEvent = $80008368
_API_FLDisplay = $80008370
_API_MemScratch = $80008378
_API_StackInfoAddress = $80008380
_API_CommXmit = $80008388
_API_DVD_IFO_ReadBlocks = $80008390
_API_IsTrayOut = $80008398
_API_DVD_ReMount = $800083a0
_API_LoadPE = $800083a8
_API_SetPowerState = $800083b0
_API_DVD_DriveIsTrayChanging = $800083b8
_API_CancelAPS = $800083c0
_API_TVSystem = $800083c8
_API_IsTrayEmpty = $800083d0
_API_ReadPSNsOK = $800083d8
_API_SetDiskType = $800083e0
_API_GetTitleKey = $800083e8
_API_FlashSectorSize = $800083f0
_API_GetError = $800083f8
_SVC_API_BASE = $80008000
_API_AUDIOSetDACSize = $80008400
_API_AUDIOSetOutChannels = $80008408
_API_AUDIOSetIEC958Output = $80008410
_API_AUDIOSetLevelTrim = $80008418
_API_AUDIOSetMasterVolume = $80008420
_API_AUDIOSetCenterChannelBoost = $80008428
_API_AUDIOSetMute = $80008430
_API_AUDIOSetAC3CompressionMode = $80008438
_API_AUDIOSetAC3DynamicRange = $80008440
_API_AUDIOSetAC3DownmixMode = $80008448
_API_AUDIOSetPrologicSurroundDelay = $80008450
_API_AUDIOSetUserSpeakerDelay = $80008458
_API_AUDIOSetPrologicAutobalance = $80008460
_API_AUDIOTestToneMode = $80008468
_API_AUDIOSetKaraokeMode = $80008470
_API_AUDIOUserSpeakerSetting = $80008478
_API_AUDIOGetBSI = $80008480
_API_AUDIOSetMuteSlopes = $80008488
_API_AUDIOSetAutoChannelMatchMode = $80008490
_API_AUDIOSetDualMonoMode = $80008498
_API_AUDIOSetStereoType = $800084a0
_API_AUDIOSetDynamicRangeControl = $800084a8
_API_AUDIOSetCDDAMode = $800084b0
_API_AUDIOSetLPCMMode = $800084b8
_API_AUDIOSetAutoMuteSlopes = $800084c0
_API_AUDIOStartPCM = $800084c8
_API_AUDIOStopPCM = $800084d0
_API_AUDIOPausePCM = $800084d8
_API_AUDIOResumePCM = $800084e0
_API_AUDIOGetStatusCountPCM = $800084e8
_API_AUDIOSetGainPCM = $800084f0
_API_AUDIOGetDecoderInfo = $800084f8
_API_AUDIOSetHDCDState = $80008500
_API_AUDIOSetAutoMute = $80008508
_API_AUDIO2XAllowed = $80008510
_API_AUDIODTSBitstreamAllowed = $80008518
_API_AUDIOGetSlopeStatus = $80008520
_API_AUDIOSetCGMS = $80008528
_API_AUDIOSetSPDIFSampleSize = $80008530
_API_AUDIOSetKaraokeParameters = $80008538
_AUDIO_API_BASE = $80008400
_API_CDDAIsAudioCD = $80008800
_API_CDDASpectrumAnalyzer = $80008808
_API_VLMEnter = $80008810
_API_VLMExit = $80008818
_API_VLMChangeEffect = $80008820
_API_CDDAMount = $80008828
_API_CDDAUnMount = $80008830
_API_CDDAInit = $80008838
_API_CDDAEject = $80008840
_API_CDDAPlayMSF = $80008848
_API_CDDAPlayTrack = $80008850
_API_CDDAFastForward = $80008858
_API_CDDAFastReverse = $80008860
_API_CDDAPlaybackControl = $80008868
_API_CDDAStop = $80008870
_API_CDDAPause = $80008878
_API_CDDAGetCurrentPlaymode = $80008880
_API_CDDAGetTrackinfo = $80008888
_API_CDDAGetDiskinfo = $80008890
_API_CDDAGetCurrentQ = $80008898
_API_CDDAStartReadLeadIn = $800088a0
_API_CDDAContinueReadLeadIn = $800088a8
_API_CDDAStopReadLeadIn = $800088b0
_API_CDDAGetLeadInData = $800088b8
_API_CDDAStartTOCParse = $800088c0
_API_VLMChangeParameter = $800088c8
_API_VLMGetParameter = $800088d0
_API_CDDAAnalyzerChangeParameter = $800088d8
_API_CDDAPlaybackBoundary = $800088e0
_API_MP3 = $800088e8
_API_MP3Mount = $800088f0
_API_MP3Unmount = $800088f8
_API_MP3NumAlbums = $80008900
_API_MP3GetAlbum = $80008908
_API_MP3GetTrack = $80008910
_API_MP3Play = $80008918
_API_MP3Stop = $80008920
_API_MP3Pause = $80008928
_API_MP3SpeedControl = $80008930
_API_MP3RawReadSectors = $80008938
_API_MP3GetStatus = $80008940
_API_IsMP3 = $80008948
_API_VLMSetCategory = $80008950
_API_VLMTranslateEffectNumber = $80008958
_API_MP3ReadExtendedTrackInfo = $80008960
_API_VLMInstallEffects = $80008968
_CDA_API_BASE = $80008800
_API_StepOneFrame = $80008c00
_API_AUDIOStreamSelection = $80008c08
_API_SetSPPalette = $80008c10
_API_SPStreamSelection = $80008c18
_API_VideoAttributes = $80008c20
_API_ChangeAngle = $80008c28
_API_Speed = $80008c30
_API_Rate = $80008c38
_API_ForwardSpeed = $80008c40
_API_BackwardSpeed = $80008c48
_API_IsForward = $80008c50
_API_IsReverse = $80008c58
_API_PauseOn = $80008c60
_API_PauseOff = $80008c68
_API_Paused = $80008c70
_API_ReleaseVOBU_Still = $80008c78
_API_StillOff = $80008c80
_API_StopDVD = $80008c88
_API_SetButton = $80008c90
_API_PresentCell = $80008c98
_API_CellReadDone = $80008ca0
_API_StartCellStill = $80008ca8
_API_CellStillDone = $80008cb0
_API_VOBU_UOP_CTL = $80008cb8
_API_IsPresenting = $80008cc0
_API_InVOBU_Still = $80008cc8
_API_GetVOBU_Count = $80008cd0
_API_FetchNAVPACK = $80008cd8
_API_PTM = $80008ce0
_API_S_PTM = $80008ce8
_API_E_PTM = $80008cf0
_API_ELTM = $80008cf8
_API_GetVOBU_EA = $80008d00
_API_SetVOBU_Count = $80008d08
_API_HideButton = $80008d10
_API_ProgramChange = $80008d18
_API_SetAngle = $80008d20
_API_ButtonDisplayMode = $80008d28
_API_NAVPACKADR = $80008d30
_API_GetNavPackAdr = $80008d38
_API_GetButtonCMD = $80008d40
_API_Button = $80008d48
_API_ButtonActivate = $80008d50
_API_SelectAndActivate = $80008d58
_API_UpperButton = $80008d60
_API_LowerButton = $80008d68
_API_LeftButton = $80008d70
_API_RightButton = $80008d78
_API_NumberOfButtons = $80008d80
_API_AutoActionButton = $80008d88
_API_ButtonSelect = $80008d90
_API_ButtonGroup = $80008d98
_API_AllowFOSL = $80008da0
_API_FreezeDisplayMode = $80008da8
_API_SlowDisplayMode = $80008db0
_API_TrickDisplayMode = $80008db8
_API_VOBU_Jump = $80008dc0
_API_GetAngle = $80008dc8
_API_AllowFSTA = $80008dd0
_API_GetAudioStreamNumber = $80008dd8
_API_GetSPStreamNumber = $80008de0
_API_PresentVOB = $80008de8
_API_SetScreenFit = $80008df0
_API_VOBU_HasVideo = $80008df8
_API_SetAudioStreamNumber = $80008e00
_API_CSS = $80008e08
_API_PresentStream = $80008e10
_API_CancelProcessedFrame = $80008e18
_API_DisplayProcessedFrame = $80008e20
_API_DisplayingFrame = $80008e28
_API_PresentDualStream = $80008e30
_API_GetNonVideoNavPackAdr = $80008e38
_API_SetPECompatLevel = $80008e40
_API_ButtonOffsetNo = $80008e48
_DVD_API_BASE = $80008c00
_API_DVDA_PresentCell = $80009000
_API_DVDA_CellReadDone = $80009008
_API_DVDA_IsPresenting = $80009010
_API_DVDA_ProgramChange = $80009018
_API_DVDA_Stop = $80009020
_API_DVDA_ReadASVU = $80009028
_API_DVDA_IsReadASVUCompleted = $80009030
_API_DVDA_DisplayASV = $80009038
_API_DVDA_SetVideoEffectASV = $80009040
_API_DVDA_GetHLI = $80009048
_API_DVDA_GetNewRTI = $80009050
_API_DVDA_PTM = $80009058
_API_DVDA_AudioAttribute = $80009060
_API_DVDA_ButtonDisplayMode = $80009068
_API_DVDA_HideButton = $80009070
_API_DVDA_GetButtonCMD = $80009078
_API_DVDA_Button = $80009080
_API_DVDA_ButtonActivate = $80009088
_API_DVDA_SelectAndActivate = $80009090
_API_DVDA_UpperButton = $80009098
_API_DVDA_LowerButton = $800090a0
_API_DVDA_LeftButton = $800090a8
_API_DVDA_RightButton = $800090b0
_API_DVDA_NumberOfButtons = $800090b8
_API_DVDA_AutoActionButton = $800090c0
_API_DVDA_SetButton = $800090c8
_API_DVDA_ButtonSelect = $800090d0
_API_DVDA_ButtonGroup = $800090d8
_API_DVDA_SetSPPalette = $800090e0
_API_DVDA_SPStreamSelection = $800090e8
_API_DVDA_IsDisplayASVCompleted = $800090f0
_API_DVDA_SelectButton = $800090f8
_DVDA_API_BASE = $80009000
_API_NTC = $80009200
_API_IsNTC = $80009204
_NTC_API_BASE = $80009200
_API_SVR_Stop = $80009400
_API_SVR_PlayStartupImage = $80009408
_API_SVR_StartupImageSize = $80009410
_API_SVR_StartupImageAddr = $80009418
_API_HostFileOpen = $80009420
_API_HostFileWrite = $80009428
_API_HostFileClose = $80009430
_API_StartMPE = $80009438
_API_Recv = $80009440
_API_PE_Version = $80009448
_API_IRReset = $80009450
_API_IRSetPollRate = $80009458
_API_IRSetMode = $80009460
_API_IRGetMode = $80009468
_API_IRFlush = $80009470
_API_FLReset = $80009478
_API_FLSetMode = $80009480
_API_FLGetMode = $80009488
_API_GetNumOfTray = $80009490
_API_GetTrayStatus = $80009498
_API_TrayOpen = $800094a0
_API_TrayClose = $800094a8
_API_SelectDisc = $800094b0
_API_UpdateSysInfo = $800094b8
_API_HostFileRead = $800094c0
_API_HostFileDone = $800094c8
_API_HostFilePointer = $800094d0
_API_STB = $800094d8
_API_IsSTB = $800094e0
_API_IOCTL = $800094e8
_API_AllowGoToPSN = $800094f0
_API_FindSectorKey = $800094f8
_API_PlayElementaryStream = $80009500
_API_GetSTB_GraphicsOperation = $80009508
_API_GetSTB_DisplayControlOperation = $80009510
_API_GetSTB_MPEG_Operation = $80009518
_API_GetSTB_MiscOperation = $80009520
_API_GetSTB_SND_Operation = $80009528
_API_SetHostResponse = $80009530
_API_STB_ProgramChange = $80009538
_API_STB_IsPresenting = $80009540
_API_STB_SequenceDone = $80009548
_API_STB_PlayPESVideo = $80009550
_API_STB_PlayPESAudio = $80009558
_API_STB_StopPESVideo = $80009560
_API_STB_StopPESAudio = $80009568
_API_DMA_Write = $80009570
_API_SourceType = $80009578
_API_STB_DRMInit = $80009580
_API_STB_DRMDecryptTest = $80009588
_API_STB_DRMDestroy = $80009590
_API_GetSTB_DRM_Operation = $80009598
_API_GetSTB_STC_Operation = $800095a0
_API_STB_STCDelta = $800095a8
_API_GetExtControlEvent = $800095b0
_API_DENCGetAttribute = $800095b8
_API_DENCSetAttribute = $800095c0
_API_STB_TrickMode = $800095c8
_API_HostPutString = $800095d0
_API_STB_Clock = $800095d8
_API_STB_ResetErrorCounters = $800095e0
_API_STB_GetErrorCounterAddress = $800095e8
_API_STB_CaptionSet = $800095f0
_API_DriveIOControl = $800095f8
_SVR_API_BASE = $80009400
_API_VCDMount = $80009800
_API_VCDUnMount = $80009808
_API_VCDPlayMSF = $80009810
_API_VCDSetVideoStreamID = $80009818
_API_VCDStopPlay = $80009820
_API_VCDPause_On = $80009828
_API_VCDPause_Off = $80009830
_API_VCDSetAutoPause = $80009838
_API_VCDJumpToFirstIPicture = $80009840
_API_VCDCheckCDSector = $80009848
_API_VCDGetCDSector = $80009850
_API_VCDGetIPictureCount = $80009858
_API_VCDSetIPictureCount = $80009860
_API_VCDGetCurMSF = $80009868
_API_VCDGetCurSeqHdrMSF = $80009870
_API_VCDGetCurVidPTS = $80009878
_API_VCDSingleStep = $80009880
_API_VCDReadQChannel = $80009888
_API_VCDReadSeqHdr = $80009890
_API_VCDAbortStayAtLocation = $80009898
_API_VCDSetMSF = $800098a0
_API_VCDGetVideoInfo = $800098a8
_API_VCDClearVideoInfo = $800098b0
_API_VCDIsPickupStay = $800098b8
_API_VCDIsPaused = $800098c0
_API_VCDGetTOCInfo = $800098c8
_API_VCDIsPresenting = $800098d0
_API_VCDIsReadingData = $800098d8
_API_VCDGetCurEndMSF = $800098e0
_API_VCDGetCurAudPTS = $800098e8
_API_VCDGetCurPTM = $800098f0
_API_VCDGetCurVid_S_PTM = $800098f8
_API_VCDGetCurAud_S_PTM = $80009900
_API_VCDMoveToLeadIn = $80009908
_API_VCDForwardSpeed = $80009910
_API_VCDBackwardSpeed = $80009918
_API_VCDFastForward = $80009920
_API_VCDFastReverse = $80009928
_API_VCDSlowDisplayMode = $80009930
_API_VCDFreezeDisplayMode = $80009938
_API_VCDTrickDisplayMode = $80009940
_API_VCDSpeed = $80009948
_API_VCDPaused = $80009950
_API_VCDIsForward = $80009958
_API_VCDIsFast = $80009960
_API_VCDIsPlayComplete = $80009968
_API_VCDPlayTrack = $80009970
_API_VCDGetCurTrack = $80009978
_API_VCDMenuBuffer = $80009980
_API_VCDSetPlayComplete = $80009988
_API_VCDResetTOC = $80009990
_API_VCDSegmentContent = $80009998
_VCD_API_BASE = $80009800
_API_GetZoom = $80009c00
_API_SetZoom = $80009c08
_API_GetDisplaySize = $80009c10
_API_GetEffectiveDisplaySize = $80009c18
_API_GetSourceShift = $80009c20
_API_SetSourceShift = $80009c28
_API_GetDisplayShift = $80009c30
_API_SetDisplayShift = $80009c38
_API_ResetMainDisplayWindow = $80009c98
_API_SetMainDisplayWindow = $80009ca0
_API_OSD_BufferAddress = $80009ca8
_API_AltOSD_BufferAddress = $80009cb0
_API_OSD_BufferSize = $80009cb8
_API_SetAndShowOSD = $80009cc0
_API_ShowOSD = $80009cc8
_API_HideOSD = $80009cd0
_API_SetClutRange = $80009ce0
_API_SetClut = $80009ce8
_API_SetMain32bpp = $80009cf0
_API_SetPixelSourceAttributes = $80009cf8
_API_HideMain = $80009d00
_API_SetMainFilterPref = $80009d08
_API_CC_Enable = $80009d28
_API_SetBorder = $80009d30
_API_ScreenFit = $80009d38
_API_ScreenFitOff = $80009d40
_API_DisplayFrameInfo = $80009d48
_API_PermitSP = $80009d50
_API_PermitMain = $80009d58
_API_PermitOSD = $80009d60
_API_BlackLevelOn = $80009d68
_API_SetSourceAspect = $80009d70
_API_GetSourceAspect = $80009d78
_API_SetDisplayAspectPref = $80009d80
_API_GetDisplayAspectPref = $80009d88
_API_GetPermittedDisplayModes = $80009d90
_API_GetDisplayFmt = $80009d98
_API_SetScreenFitParams = $80009da0
_API_InScreenFit = $80009da8
_API_ImageEdit_BufferAddress = $80009db0
_API_SelectMainSource = $80009db8
_API_InquireMainSource = $80009dc0
_API_VidCurrentField = $80009dc8
_API_VidShutdown = $80009dd0
_API_SetVideoLevelClamp = $80009de0
_API_SetSourceMpeg = $80009de8
_API_EnterScreenSaver = $80009df0
_API_ExitScreenSaver = $80009df8
_API_SetMainFieldMap = $80009e00
_API_GetMainFieldMap = $80009e08
_API_raw_plotpixel = $80009e18
_API_DMA_Pixel = $80009e20
_API_FIFORoom = $80009e28
_API_FIFOReset = $80009e30
_API_EnableAPS = $80009e38
_VIDEO_API_BASE = $80009c00
_API_NotImplemented = $80009e10
_PTR_fgnd_sp = $8000a000
_PTR_bgnd_sp = $8000a004
_PTR_cur_sp = $8000a008
_PTR_nxt_sp = $8000a00c
_PTR_STC = $8000a010
_PTR_VCDMenuBuffer = $8000a014
_PTR_DVDTrackBuffer = $8000a018
_PTR_NavPackBuffer = $8000a01c
_PTR_SPBuffer = $8000a020
_PTR_NavigationBuffer = $8000a024
_PTR_DMA_ulongBuffer = $8000a028
_PTR_BASE = $8000a000
