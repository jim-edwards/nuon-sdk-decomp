// NuonYccColorTable: a NUON CLUT8 color table in YCC with alpha, with an
// AGL color table (in YCC or RGB) built from it on demand, and the
// conversions between RGB and YCC.

#include <stdio.h>
#include "NuonYccColorTable.h"

static hsColor32	MapYccToRgbColor32(hsColor32 color);
static hsColor32	MapRgbToYccColor32(hsColor32 color);
static hsColor32	MakeSafeYcc(hsColor32 color);
static NuonYccColor	MakeSafeYcc(NuonYccColor color);
static hsColor32	MakeSafeRgb(hsColor32 color);

inline void CopyColor32(hsColor32& dest, const hsColor32& src)
{
	dest.a = src.a;
	dest.r = src.r;
	dest.g = src.g;
	dest.b = src.b;
}

#define PIN(x, lo, hi)	hsMaximum(lo, hsMinimum(hi, x))
#define TO_BYTE(x)		((int)(PIN(x, 0.0, 1.0) * 255.0 + 0.5))

NuonYccColorTable::NuonYccColorTable(unsigned ctrlFlags)
{
	mFlags = 0;
	mCtrlFlags = ctrlFlags;
	mCount = 0;
	mAglTable = NULL;
	if (mCtrlFlags & kInitDefaultTable)
		SetDefaultColorTable();
}

NuonYccColorTable::~NuonYccColorTable()
{
	hsRefCnt_SafeUnRef(mAglTable);
}

int NuonYccColorTable::SetColors(const hsColor32 aglColors[], unsigned srcStatusFlags, const unsigned count,
									const unsigned startIndex, UInt8 nAlphaVals[])
{
	int			mode = 0;
	hsBool		makeSafe = false;
	hsBool		replaceAll = false;
	hsColor32	colors[COLOR_TABLE_DEPTH];

	if (aglColors == NULL)
		return -1;

	unsigned	stop = startIndex + count;

	if (stop > COLOR_TABLE_DEPTH)
		return -1;
	if (startIndex == 0 && stop == GetCount())
		replaceAll = true;

	if (mAglTable)
	{	if (!(srcStatusFlags & kAglTableIsYcc))
			mode = (mFlags & kAglTableIsYcc) ? 2 : 4;
		else if (!(mFlags & kAglTableIsYcc))
			mode = 1;
	}
	else if (!(srcStatusFlags & kAglTableIsYcc))
		mode = 4;

	if (!(srcStatusFlags & kColorIsSafe))
	{	if (mFlags & kColorIsSafe)
			makeSafe = true;
		else if (mCtrlFlags & kUseSafeColors)
		{	makeSafe = true;
			if (replaceAll)
				mFlags |= kColorIsSafe;
		}
		else
			mFlags &= ~kColorIsSafe;
	}
	else if ((mCtrlFlags & kUseSafeColors) && replaceAll)
		mFlags |= kColorIsSafe;

	for (unsigned i = startIndex, j = 0; i < stop; i++, j++)
	{	mNuonTable[i] = nAlphaVals ? nAlphaVals[j] : 0;
		switch (mode) {
		case 1:
			if (makeSafe)
				CopyColor32(colors[j], MakeSafeYcc(aglColors[j]));
			else
				CopyColor32(colors[j], aglColors[j]);
			mNuonTable[i] += (colors[j].r << 24) + (colors[j].g << 16) + (colors[j].b << 8);
			CopyColor32(colors[j], MapYccToRgbColor32(colors[j]));
			break;
		case 2:
			CopyColor32(colors[j], MapRgbToYccColor32(aglColors[j]));
			if (makeSafe)
				CopyColor32(colors[j], MakeSafeYcc(colors[j]));
			mNuonTable[i] += (colors[j].r << 24) + (colors[j].g << 16) + (colors[j].b << 8);
			break;
		case 4:
			if (makeSafe)
				CopyColor32(colors[j], MakeSafeRgb(aglColors[j]));
			else
				CopyColor32(colors[j], aglColors[j]);
			mNuonTable[i] += MapRgbToYcc(colors[j]);
			break;
		default:
			if (makeSafe)
				CopyColor32(colors[j], MakeSafeYcc(colors[j]));
			else
				CopyColor32(colors[j], aglColors[j]);
			mNuonTable[i] += (colors[j].r << 24) + (colors[j].g << 16) + (colors[j].b << 8);
			break;
		}
	}

	if (mAglTable)
	{	mAglTable->SetCount(stop > mAglTable->GetCount() ? stop : mAglTable->GetCount());
		mAglTable->SetColors(startIndex, count, colors);
		if (mode == 0 || mode == 2)
			mFlags |= kAglTableIsYcc;
	}
	else if (mCount < (int)stop)
		mCount = stop;
	return 0;
}

int NuonYccColorTable::SetCount(const unsigned count)
{
	if (count > COLOR_TABLE_DEPTH)
		return -1;
	if (mAglTable)
		mAglTable->SetCount(count);
	else
		mCount = count;
	return 0;
}

int NuonYccColorTable::SetColors(const NuonYccColor nColors[], unsigned srcStatusFlags, const unsigned count,
									const unsigned startIndex)
{
	hsBool		makeSafe = false;
	hsBool		replaceAll = false;
	hsColor32	colors[COLOR_TABLE_DEPTH];

	if (nColors == NULL)
		return -1;

	unsigned	stop = startIndex + count;

	if (stop > COLOR_TABLE_DEPTH)
		return -1;
	if (startIndex == 0 && stop == GetCount())
		replaceAll = true;

	if (!(srcStatusFlags & kColorIsSafe))
	{	if (mFlags & kColorIsSafe)
			makeSafe = true;
		else if (mCtrlFlags & kUseSafeColors)
		{	makeSafe = true;
			if (replaceAll)
				mFlags |= kColorIsSafe;
		}
		else
			mFlags &= ~kColorIsSafe;
	}
	else if ((mCtrlFlags & kUseSafeColors) && replaceAll)
		mFlags |= kColorIsSafe;

	for (unsigned i = startIndex, j = 0; i < stop; i++, j++)
	{	if (makeSafe)
			mNuonTable[i] = MakeSafeYcc(nColors[j]);
		else
			mNuonTable[i] = nColors[j];
		if (mAglTable)
		{	if (mFlags & kAglTableIsYcc)
			{	colors[j].r = mNuonTable[i] >> 24;
				colors[j].g = mNuonTable[i] >> 16;
				colors[j].b = mNuonTable[i] >> 8;
			}
			else
				CopyColor32(colors[j], MapYccToRgb(mNuonTable[i]));
		}
	}

	if (mAglTable)
	{	mAglTable->SetCount(stop > mAglTable->GetCount() ? stop : mAglTable->GetCount());
		mAglTable->SetColors(startIndex, count, colors);
	}
	else if (mCount < (int)stop)
		mCount = stop;
	return 0;
}

int NuonYccColorTable::SetAlphaVals(UInt8 nAlphaVals[], const unsigned count, const unsigned startIndex)
{
	unsigned	stop = startIndex + count;

	if (stop >= GetCount())
		return -1;
	for (unsigned i = startIndex; i < stop; i++)
	{	mNuonTable[i] &= ~0xFF;
		mNuonTable[i] += *nAlphaVals++;
	}
	return 0;
}

NuonAglColorTable* NuonYccColorTable::GetAglColorTable()
{
	if (mAglTable)
		return mAglTable;

	hsColor32	colors[COLOR_TABLE_DEPTH];

	if (mCtrlFlags & kMakeYccAglTable)
		mFlags |= kAglTableIsYcc;
	mAglTable = new NuonAglColorTable;
	for (int i = 0; i < mCount; i++)
	{	if (mFlags & kAglTableIsYcc)
		{	colors[i].r = mNuonTable[i] >> 24;
			colors[i].g = mNuonTable[i] >> 16;
			colors[i].b = mNuonTable[i] >> 8;
		}
		else
			colors[i] = MapYccToRgb(mNuonTable[i]);
	}
	mAglTable->SetCount(mCount);
	mAglTable->SetColors(0, mCount, colors);
	mCount = USE_AGL_COUNT;
	return mAglTable;
}

UInt8 NuonYccColorTable::ColorToIndex(const NuonYccColor color32)
{
	if (mAglTable == NULL)
		GetAglColorTable();

	hsColor32	c = MapYccToRgb(color32);

	return mAglTable->ColorToIndex(&c);
}

UInt8 NuonYccColorTable::ColorToIndex(const hsGColor* acolor)
{
	if (mAglTable == NULL)
		GetAglColorTable();
	return mAglTable->ColorToIndex(acolor);
}

void NuonYccColorTable::SetDefaultColorTable()
{
	NuonAglColorTable*	table = new NuonAglColorTable;
	int					i;

	table->SetDefaultColorTable();

	const hsColor32*	colors = table->PeekColors();

	for (i = 0; i < (int)table->GetCount() - 1; i++)
		mNuonTable[i] = MapRgbToYcc(*colors++);
	for (i = table->GetCount() - 1; i < COLOR_TABLE_DEPTH; i++)
		mNuonTable[i] = 0xFF;
	mCount = COLOR_TABLE_DEPTH;
	hsRefCnt_SafeUnRef(table);
}

NuonYccColorTable* NuonYccColorTable::MakeCaptureColorTable(unsigned numcolors, bool useYUV)
{
	NuonYccColorTable*	table = new NuonYccColorTable(useYUV ? kMakeYccAglTable : 0);
	hsColor32			colors[240];
	int					max = 191;
	int					k = 0;
	int					r, g, b, i;

	if (numcolors > 240)
		table->SetCount(240);
	else
		table->SetCount(numcolors);

	static UInt8	gByte6[6] = { 0, max / 5, max * 2 / 5, max * 3 / 5, max * 4 / 5, max };

	for (r = 0; r < 6; r++)
		for (g = 0; g < 6; g++)
			for (b = 0; b < 6; b++)
			{	colors[k].a = 0xFF;
				colors[k].r = gByte6[r];
				colors[k].g = gByte6[g];
				colors[k].b = gByte6[b];
				k++;
			}

	for (i = 1; i < 4; i++)
	{	UInt8	v = (gByte6[i] + gByte6[i + 1]) >> 1;

		colors[k].a = 0xFF; colors[k].r = v; colors[k].g = 0; colors[k].b = 0; k++;
		colors[k].a = 0xFF; colors[k].r = 0; colors[k].g = v; colors[k].b = 0; k++;
		colors[k].a = 0xFF; colors[k].r = 0; colors[k].g = 0; colors[k].b = v; k++;
		colors[k].a = 0xFF; colors[k].r = v; colors[k].g = v; colors[k].b = 0; k++;
		colors[k].a = 0xFF; colors[k].r = v; colors[k].g = 0; colors[k].b = v; k++;
		colors[k].a = 0xFF; colors[k].r = 0; colors[k].g = v; colors[k].b = v; k++;
	}

	UInt8	gray = max / 10;

	for (i = 0; i < 5; i++)
	{	colors[k].a = 0xFF; colors[k].r = gray; colors[k].g = gray; colors[k].b = gray; k++;
		gray += max / 5;
	}
	gray = gray - max / 5 + 10;
	colors[k].a = 0xFF; colors[k].r = gray; colors[k].g = gray; colors[k].b = gray;

	table->SetColors(colors, 0, table->GetCount());
	table->GetAglColorTable()->ColorToIndex(0, 0, 0);
	return table;
}

void NuonYccColorTable::SetDefaultColorTable1()
{
	int			max;
	hsColor32	c;
	int			k = 0;
	int			r, g, b, i;

	if (mCtrlFlags & kUseSafeColors)
	{	max = 255;
		mFlags |= kColorIsSafe;
	}
	else
	{	max = 191;
		mFlags &= ~kColorIsSafe;
	}

	static UInt8	gByte6[6] = { 0, max / 5, max * 2 / 5, max * 3 / 5, max * 4 / 5, max };

	c.a = 0xFF;
	for (r = 0; r < 6; r++)
		for (g = 0; g < 6; g++)
			for (b = 0; b < 6; b++)
			{	c.r = gByte6[r];
				c.g = gByte6[g];
				c.b = gByte6[b];
				mNuonTable[k++] = MapRgbToYcc(c);
			}

	for (i = 1; i < 4; i++)
	{	UInt8	v = (gByte6[i] + gByte6[i + 1]) >> 1;

		c.a = 0xFF; c.r = v; c.g = 0; c.b = 0; mNuonTable[k++] = MapRgbToYcc(c);
		c.a = 0xFF; c.r = 0; c.g = v; c.b = 0; mNuonTable[k++] = MapRgbToYcc(c);
		c.a = 0xFF; c.r = 0; c.g = 0; c.b = v; mNuonTable[k++] = MapRgbToYcc(c);
		c.a = 0xFF; c.r = v; c.g = v; c.b = 0; mNuonTable[k++] = MapRgbToYcc(c);
		c.a = 0xFF; c.r = v; c.g = 0; c.b = v; mNuonTable[k++] = MapRgbToYcc(c);
		c.a = 0xFF; c.r = 0; c.g = v; c.b = v; mNuonTable[k++] = MapRgbToYcc(c);
	}

	UInt8	gray = max / 10;

	for (i = 0; i < 5; i++)
	{	c.a = 0xFF; c.r = gray; c.g = gray; c.b = gray; mNuonTable[k++] = MapRgbToYcc(c);
		gray += max / 5;
	}
	gray = gray - max / 5 + 10;
	c.a = 0xFF; c.r = gray; c.g = gray; c.b = gray; mNuonTable[k] = MapRgbToYcc(c);
}

void NuonYccColorTable::PrintState(char* objectName, unsigned nuonColors, unsigned aglColors)
{
	int	i, n;

	printf("NuonYccColorTable ");
	printf("%s\n", objectName);
	printf("this ptr %08x   mAglColorTable ptr %08x\n", this, mAglTable);
	printf("mCtrlFlags: ");
	if (mCtrlFlags & kInitDefaultTable)
		printf("kInitDefaultTable ");
	if (mCtrlFlags & kMakeYccAglTable)
		printf("kMakeYccAglTable ");
	if (mCtrlFlags & kUseSafeColors)
		printf("kUseSafeColors ");
	printf("\n");
	printf("mFlags: ");
	if (mCtrlFlags & kAglTableIsYcc)
		printf("kAglTableIsYcc ");
	if (mCtrlFlags & kColorIsSafe)
		printf("kColorIsSafe ");
	printf("\n");
	printf("mCount %d", mCount);
	if (mAglTable)
		printf("   mAglTable count %d", mAglTable->GetCount());
	printf("\n");
	if (nuonColors)
	{	printf("Nuon Color Table (y cr cb a) \n");

		int	count = GetCount();

		for (i = 0, n = 0; i < count; i++)
		{	printf("%08x ", mNuonTable[i]);
			if (++n == 8)
			{	printf("\n");
				n = 0;
			}
		}
		printf("\n");
	}
	if (aglColors && mAglTable)
	{	printf("Agl Color Table (r/y g/cr b/cb, a)\n");

		const hsColor32*	c = mAglTable->PeekColors();
		int					count = mAglTable->GetCount();

		for (i = 0, n = 0; i < count; i++, c++)
		{	printf("%02x%02x%02x%02x ", c->r, c->g, c->b, c->a);
			if (++n == 8)
			{	printf("\n");
				n = 0;
			}
		}
		printf("\n");
	}
	printf("\n");
	fflush(stdout);
}

hsColor32 MapYccToRgb(NuonYccColor color)
{
	double		y = PIN((((color >> 24) & 0xFF) - 16.0) / 219.0, 0.0, 1.0);
	double		cr = PIN((((color >> 16) & 0xFF) - 128.0) / 224.0, -0.5, 0.5);
	double		cb = PIN((((color >> 8) & 0xFF) - 128.0) / 224.0, -0.5, 0.5);
	hsColor32	rgb;

	rgb.a = 0xFF;
	rgb.r = TO_BYTE(y + 1.4 * cr);
	rgb.g = TO_BYTE(y - 0.714 * cr - 0.344 * cb);
	rgb.b = TO_BYTE(y + 1.772 * cb);
	return rgb;
}

NuonYccColor MapRgbToYcc(hsColor32 color)
{
	double	r = color.r / 255.0;
	double	g = color.g / 255.0;
	double	b = color.b / 255.0;
	double	y = PIN(0.299 * r + 0.587 * g + 0.114 * b, 0.0, 1.0);
	double	cr = PIN(0.5 * r - 0.419 * g - 0.081 * b, -0.5, 0.5);
	double	cb = PIN(-0.169 * r - 0.331 * g + 0.5 * b, -0.5, 0.5);

	return (((int)(y * 219.0 + 0.5) + 16) << 24)
		| (((int)(cr * 224.0 + 0.5) + 128) << 16)
		| (((int)(cb * 224.0 + 0.5) + 128) << 8);
}

static hsColor32 MapYccToRgbColor32(hsColor32 color)
{
	return color;
}

static hsColor32 MapRgbToYccColor32(hsColor32 color)
{
	return color;
}

static hsColor32 MakeSafeYcc(hsColor32 color)
{
	return color;
}

static NuonYccColor MakeSafeYcc(NuonYccColor color)
{
	return color;
}

static hsColor32 MakeSafeRgb(hsColor32 color)
{
	return color;
}
