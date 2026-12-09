/* playClip: plays DVD video objects (VOBs) from the disc with the
   presentation engine (PE), the DVD player's own code, which it loads in
   place of the BIOS's media code and puts back afterwards. The callback,
   if any, gets the controller each frame and can stop, speed up or pause
   the clip. */

#include <nuon/bios.h>
#include <nuon/mediaio.h>
#include <nuon/movie.h>

/* The PE's calls. */
extern void API_NDK(void);
extern int API_FindDiskType(void);
extern void API_DVD(void);
extern void API_VideoAttributes(void *attributes, int config);
extern void API_AUDIOStreamSelection(int stream, void *attributes,
				     void *menuattributes, int mixmode);
extern void API_ForwardSpeed(int mode, int speed);
extern void API_EnterPE(void);
extern void API_PresentVOB(int vob, int start, int end, int mode);
extern unsigned API_GetFieldCounter(void);
extern int API_IsPresenting(void);
extern int API_CellReadDone(void);
extern void API_WaitMs(int ms);
extern int API_JoyPoll(void);
extern int API_Paused(void);
extern void API_PauseOn(void);
extern void API_PauseOff(void);
extern void API_ProgramChange(int mode);

extern void _LoadPE(void);
extern void _SecureForPE(void);
extern void _BiosResume(long magic);

extern int _gl_playvob_parms[5];

/* What the PE is told the disc's video and audio are. */
static unsigned short gP_CFG[2] = { 0x0200, 0 };
static unsigned short gV_atrP[2] = { 0x4300, 0 };
static unsigned short gAST_ATR[4] = { 0x00c1, 0, 0, 0 };
static unsigned short gP_AMXMD[2] = { 0x1c1c, 0 };
static unsigned short gVTS_MU_AST_ATR[12];

int gl_libmovie_status = 0;

/* Callback results. */
#define CB_STOP		1
#define CB_FASTER	2
#define CB_SLOWER	3
#define CB_PAUSE	4

#define START_TIMEOUT	180	/* fields */
#define MEDIA_GET_START	10

static void
init_presentation_engine(void)
{
	_MediaShutdownMPE();
	_LoadPE();
	_SecureForPE();
	API_EnterPE();
}

static void
setup_av_attributes(int audiotrack)
{
	API_NDK();
	while (API_FindDiskType() == 0)
		;
	API_DVD();
	API_VideoAttributes(gV_atrP, gP_CFG[0]);
	API_AUDIOStreamSelection(audiotrack, gAST_ATR, gVTS_MU_AST_ATR,
				 gP_AMXMD[0]);
	API_ForwardSpeed(3, 2);
}

static void
restore_BIOS(void)
{
	_BiosResume(0xb1500001);
	_MediaInitMPE();
}

/* Opens fname for its handle and where on the disc it starts (*sector)
   and its layer (*layer, given start). 0 if there is no such file. */
static int
locate_movie(char *fname, int start, int *sector, int *layer)
{
	int handle, size;

	handle = _MediaOpen(2, fname, 0, &size);
	if (handle) {
		_gl_playvob_parms[4] = handle;
		*layer = start;
		*sector = _MediaIoctl(handle, MEDIA_GET_START, (char *) layer);
		_MediaClose(handle);
	}
	return handle;
}

static int
_PlayVOB(int vob, int start, int length, int audiotrack,
	 int (*callback)(int))
{
	unsigned t0, t;
	int result = VOB_OK, c;

	_gl_playvob_parms[0] = vob;
	_gl_playvob_parms[1] = start;
	_gl_playvob_parms[2] = length;
	_gl_playvob_parms[3] = audiotrack;
	API_PresentVOB(vob, start, start + length, 1);
	t0 = API_GetFieldCounter();
	while (!API_IsPresenting()) {
		t = API_GetFieldCounter();
		if (t < t0) {
			t = t - 1 - t0;
			t0 = 0;
		}
		if (t - t0 > START_TIMEOUT) {
			result = VOB_TIMEOUT;
			break;
		}
	}
	while (!API_CellReadDone() && result == VOB_OK) {
		API_WaitMs(20);
		if (!API_IsPresenting())
			break;
		if (callback)
			switch (c = callback(API_JoyPoll())) {
			case CB_STOP:
				result = c;
				break;
			case CB_FASTER:
				API_ForwardSpeed(4, c);
				break;
			case CB_SLOWER:
				API_ForwardSpeed(5, 2);
				break;
			case CB_PAUSE:
				if (API_Paused())
					API_PauseOff();
				else
					API_PauseOn();
				break;
			}
	}
	API_ProgramChange(1);
	return result;
}

int
_PlayClip(char *fname, int start, int length, int audiotrack,
	  int (*app_callback)(int))
{
	int sector = 0, layer, result;

	if (!locate_movie(fname, start, &sector, &layer))
		return VOB_NOFILE;
	init_presentation_engine();
	setup_av_attributes(audiotrack);
	result = _PlayVOB(sector, layer, length, audiotrack, app_callback);
	restore_BIOS();
	return result;
}

int
_PlayClipV(VOB_File *vob, int audiotrack, int (*app_callback)(int))
{
	return _PlayClip(vob->fname, vob->start, vob->length, audiotrack,
			 app_callback);
}

int
_PlayClipList(VOB_File *list, int listsize, int audiotrack,
	      int (*app_callback)(int))
{
	int i, result;

	for (i = 0; i < listsize; i++)
		if (!locate_movie(list[i].fname, list[i].start,
				  &list[i].layer, &list[i].physsect))
			return VOB_NOFILE;
	init_presentation_engine();
	result = 0;
	for (i = 0; i < listsize; i++) {
		setup_av_attributes(audiotrack);
		result = _PlayVOB(list[i].layer, list[i].physsect,
				  list[i].length, audiotrack, app_callback);
		if (result)
			break;
	}
	restore_BIOS();
	return result;
}
