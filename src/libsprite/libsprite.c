/* libsprite: the sprite engine's interface. Sprites are kept in priority
   queues; SPRDraw hands the display list to the sprite program running on
   one or more MPEs, each drawing a horizontal slice of the screen. */

#include <string.h>
#include <nuon/dma.h>
#include <nuon/mpe.h>
#include <nuon/bios.h>
#include <nuon/cache.h>
#include <nuon/comm.h>
#include <nuon/sprite.h>
#include <nuon/intr.h>

extern volatile long SpriteBase;
extern char spritec_start[], spritec_size[];
extern char sprited_start[], sprited_size[];
extern void SPRCommHandler(void);
extern int GetTGASize(char *tga, long *width, long *height);
extern int ReadTGA(char *tga, long dmaflags, void *base, int xoff, int yoff,
	unsigned long *clut, unsigned long transparent);

RASTER_INFO rinfo;
RASTER_INFO minfo[3];
SPRITE spriteBlock[256];
PriorityQueue freeSprites;
PriorityQueue usedSprites;
PriorityQueue displayList;
int startMPE;
int endMPE;
/* The MPEs that have finished drawing: SPRCommHandler sets their bits. */
volatile int MPEMask;
int idleMask;
int sliceH;
SPRITE srcinfo;
RASTER_INFO destinfo;

void
SPRFooLinkIt(void)
{
	int dummy1 = SpriteBase;
}

void
SPRFill(int initx, int inity, int wide, int high, int color)
{
	int x, y;
	int lastx = initx + wide;
	int lasty = inity + high;

	for (x = initx; x < lastx; x += 8)
		for (y = inity; y < lasty; y += 8)
			_raw_plotpixel(rinfo.dmaflags, rinfo.dest, (8 << 16) | x, (8 << 16) | y, color);
}

int
SPRInit(int startmpe, int endmpe, int sliceHeight)
{
	int i;

	sliceH = sliceHeight;
	startMPE = startmpe;
	endMPE = endmpe;
	for (i = startmpe; i <= endMPE; i++) {
		MPEMask |= 1 << i;
		_MPELoad(i, (void *)0x20300000, spritec_start, (long)spritec_size);
		_MPELoad(i, (void *)0x20100000, sprited_start, (long)sprited_size);
		_MPERun(i, (void *)0x20300000);
	}
	idleMask = MPEMask;
	QInitMem(spriteBlock, 256, sizeof(SPRITE));
	QInit(&freeSprites, &spriteBlock[0].q);
	QInit(&usedSprites, 0);
	QInit(&displayList, 0);
	for (i = 0; i < 256; i++)
		spriteBlock[i].parent = &freeSprites;
	_IntSetVector(4, SPRCommHandler);
	return 0;
}

int
SPRSetDestScreen(void *scr, long dmaflags, int minx, int miny, int maxx, int maxy, int bgColor)
{
	int i, sh, y;

	rinfo.dmaflags = dmaflags;
	rinfo.dest = scr;
	rinfo.clip_max_x = maxx;
	rinfo.clip_max_y = maxy;
	rinfo.clip_min_x = minx;
	rinfo.clip_min_y = miny;
	rinfo.bgColor = bgColor;
	sh = (maxy - miny + 1) / (endMPE - startMPE + 1);
	y = miny;
	for (i = startMPE; i <= endMPE; i++) {
		minfo[i].dmaflags = dmaflags;
		minfo[i].dest = scr;
		minfo[i].clip_min_x = minx;
		minfo[i].clip_max_x = maxx;
		minfo[i].clip_min_y = y;
		minfo[i].clip_max_y = y + sh - 1;
		y += sh;
	}
	return 0;
}

int
SPRInstallTGAImage(char *tga, int mode, SPR_IMAGE_INFO *info, int transColorRGB)
{
	char *scr;
	long width, height;
	long dmafl;
	long type;

	GetTGASize(tga, &width, &height);
	if (mode)
		type = 4;
	else
		type = 2;
	scr = _MemAlloc(width * height * type, 512, 1);
	dmafl = ((width / 8) << 16) | (type << 4) | 0xc800;
	ReadTGA(tga, dmafl, scr, 0, 0, 0, transColorRGB);
	info->img = scr;
	info->dmaflags = dmafl | (1 << 13);
	info->width = width;
	info->height = height;
	return 0;
}

int
SPRSetSourceImage(char *scr, int dmafl, int width, int height, SPR_IMAGE_INFO *info)
{
	info->img = scr;
	info->dmaflags = dmafl | (1 << 13);
	info->width = width;
	info->height = height;
	return 0;
}

SPRITE *
SPRCreateSprite(SPR_IMAGE_INFO *info, int x, int y, int w, int h)
{
	SPRITE *newspr;

	newspr = (SPRITE *)QGetHead(&freeSprites);
	if (newspr) {
		bzero(newspr, sizeof(SPRITE));
		newspr->src_x = x << 16;
		newspr->src_y = y << 16;
		newspr->w = w;
		newspr->h = h;
		newspr->source = info->img;
		newspr->dmaflags = info->dmaflags;
		newspr->tint = 0x10808000;
		newspr->transColor = 0x00808000;
		newspr->q.priority = 0;
		newspr->parent = &usedSprites;
		QAdd(&usedSprites, &newspr->q);
		return newspr;
	}
	return NULL;
}

SPRITE *
SPRCloneSprite(SPRITE *s)
{
	SPRITE *newspr;

	newspr = (SPRITE *)QGetHead(&freeSprites);
	if (newspr) {
		bcopy(s, newspr, sizeof(SPRITE));
		QAdd(&usedSprites, &newspr->q);
		return newspr;
	}
	return NULL;
}

int
SPRAddSprite(SPRITE *sprite, int x, int y, int angle, int xscale, int yscale, int type, int tc, int depth)
{
	if (sprite->parent != &usedSprites)
		return -1;
	QRemove(&usedSprites, &sprite->q);
	sprite->x = x;
	sprite->y = y;
	sprite->xscale = xscale;
	sprite->yscale = yscale;
	sprite->angle = angle;
	sprite->trans = type;
	sprite->transColor = tc;
	sprite->q.priority = depth;
	QAdd(&displayList, &sprite->q);
	sprite->parent = &displayList;
	return 0;
}

int
SPRModifySprite(SPRITE *sprite, int x, int y, int angle, int xscale, int yscale, int type, int tc, int depth)
{
	QRemove(sprite->parent, &sprite->q);
	sprite->x = x;
	sprite->y = y;
	sprite->xscale = xscale;
	sprite->yscale = yscale;
	sprite->angle = angle;
	sprite->trans = type;
	sprite->transColor = tc;
	sprite->q.priority = depth;
	QAdd(sprite->parent, &sprite->q);
	return 0;
}

int
SPRRemoveSprite(SPRITE *sprite)
{
	if (sprite->parent != &displayList)
		return -1;
	QRemove(&displayList, &sprite->q);
	QAdd(&usedSprites, &sprite->q);
	sprite->parent = &usedSprites;
	return 0;
}

int
SPRDeleteSprite(SPRITE *sprite)
{
	if (sprite->parent == &freeSprites)
		return 0;
	QRemove(&usedSprites, &sprite->q);
	QAdd(&freeSprites, &sprite->q);
	sprite->parent = &freeSprites;
	return 0;
}

void
SPRSetSpriteSource(SPRITE *sprite, int x, int y, int w, int h)
{
	sprite->src_x = x << 16;
	sprite->src_y = y << 16;
	sprite->w = w;
	sprite->h = h;
}

void
SPRSetSpriteXY(SPRITE *sprite, int x, int y)
{
	sprite->x = x;
	sprite->y = y;
}

void
SPRSetSpriteScale(SPRITE *sprite, int xscale, int yscale)
{
	sprite->xscale = xscale;
	sprite->yscale = yscale;
}

void
SPRSetSpriteRotation(SPRITE *sprite, int angle)
{
	sprite->angle = angle;
}

void
SPRSetSpriteType(SPRITE *sprite, int type)
{
	sprite->trans = type;
}

void
SPRSetSpriteTColor(SPRITE *sprite, int tc)
{
	sprite->transColor = tc;
}

void
SPRSetSpriteDepth(SPRITE *sprite, int depth)
{
	QRemove(sprite->parent, &sprite->q);
	sprite->q.priority = depth;
	QAdd(sprite->parent, &sprite->q);
}

void
SPRDraw(int clrScreen, int wait)
{
	int m;
	int sr;

	_DCacheSync();
	if (clrScreen)
		SPRFill(rinfo.clip_min_x, rinfo.clip_min_y, rinfo.clip_max_x - rinfo.clip_min_x + 1,
			rinfo.clip_max_y - rinfo.clip_min_y + 1, rinfo.bgColor);
	DISABLE_INTERRUPTS(sr);
	MPEMask = 0;
	RESTORE_INTERRUPTS(sr);
	/* Each MPE gets its slice number and the MPE count. (n is block-local:
	   the original's debug info doesn't name it.) */
	{
		int n = 0;
		for (m = startMPE; m <= endMPE; m++, n++)
			_CommSendDirect((long)&rinfo, (long)displayList.list, sliceH << 16,
				endMPE - startMPE + 1 + (n << 16), m, 0);
	}
	if (wait)
		while (MPEMask != idleMask)
			;
}

void
SPRWait(void)
{
	while (MPEMask != idleMask)
		;
}

int
SPRBlitter(char *src, long src_dmaflags, int src_x, int src_y, int src_w, int src_h,
	char *dest, long dest_dmaflags, int dest_x, int dest_y,
	int scalex, int scaley, int angle,
	int clip_min_x, int clip_min_y, int clip_max_x, int clip_max_y,
	int type, int transColor)
{
	int m;
	int sr;

	srcinfo.q.next = NULL;
	srcinfo.src_x = src_x << 16;
	srcinfo.src_y = src_y << 16;
	srcinfo.x = dest_x;
	srcinfo.y = dest_y;
	srcinfo.xscale = scalex;
	srcinfo.yscale = scaley;
	srcinfo.w = src_w;
	srcinfo.h = src_h;
	srcinfo.source = src;
	srcinfo.dmaflags = src_dmaflags;
	srcinfo.trans = type;
	srcinfo.tint = 0x10808000;
	srcinfo.transColor = transColor;
	destinfo.dest = dest;
	destinfo.dmaflags = dest_dmaflags;
	destinfo.clip_min_x = clip_min_x;
	destinfo.clip_min_y = clip_min_y;
	destinfo.clip_max_x = clip_max_x;
	destinfo.clip_max_y = clip_max_y;
	_DCacheSync();
	DISABLE_INTERRUPTS(sr);
	MPEMask = 0;
	RESTORE_INTERRUPTS(sr);
	{
		int n = 0;
		for (m = startMPE; m <= endMPE; m++, n++)
			_CommSendDirect((long)&destinfo, (long)&srcinfo, (sliceH << 16) | 1,
				endMPE - startMPE + 1 + (n << 16), m, 0);
	}
	while (MPEMask != idleMask)
		;
	return 0;
}
