// hsGColorTable: an indexed color table with a 4096-entry inverse table
// (4 bits each of red, green and blue to the nearest index), the default
// and 3-3-2 tables, and an error-diffusing dither into a table.

#include "hsGColorTable.h"
#include "hsMemory.h"
#include "hsExceptions.h"

static inline int PinByte(int value)
{
	if ((unsigned)value > 255) {
		if (value < 0)
			value = 0;
		else
			value = 255;
	}
	return value;
}


hsGColorTableCache::hsGColorTableCache(int count, const hsColor32 colors[])
{
	static const UInt8 gByte4[] = {
		0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
		0x88, 0x99, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF
	};

	for (int i = 0; i < 4096; i++) {
		int		r = gByte4[(i >> 8) & 15];
		int		g = gByte4[(i >> 4) & 15];
		int		b = gByte4[i & 15];
		UInt32	bestDist = 0x7FFFFFFF;
		int		bestIndex = 0;

		for (int j = 0; j < count; j++) {
			int		d = colors[j].r - r;
			UInt32	dist = d * d;

			d = colors[j].g - g;
			dist += d * d;
			d = colors[j].b - b;
			dist += d * d;

			if (dist < bestDist) {
				bestDist = dist;
				bestIndex = j;
			}
		}
		fCIndex[i] = bestIndex;
	}
}

hsGColorTableCache::hsGColorTableCache(const UInt8 cindex[])
{
	HSMemory::Copy(fCIndex, cindex, sizeof(fCIndex));
}

//////////////////////////////////////////////////////////////////////////////

enum {
	kStaticCache	= 0x01		// the cache came with the table; keep it
};

hsGColorTable::hsGColorTable() : fFlags(0), fCount(0), fColors(nil), fCache(nil)
{
}

hsGColorTable::hsGColorTable(const UInt8 cindex[])
	: fFlags(kStaticCache), fCount(0), fColors(nil)
{
	fCache = new hsGColorTableCache(cindex);
}

hsGColorTable::~hsGColorTable()
{
	delete[] fColors;
	if (fCache)
		delete fCache;
}

int operator==(const hsGColorTable& a, const hsGColorTable& b)
{
	if (&a == &b)
		return true;
	if (a.fCount != b.fCount)
		return false;

	const UInt32*	ac = a.Peek32();
	const UInt32*	bc = b.Peek32();

	for (unsigned i = 0; i < a.fCount; i++)
		if (ac[i] != bc[i])
			return false;
	return true;
}

void hsGColorTable::DirtyCache()
{
	if ((fFlags & kStaticCache) == 0 && fCache) {
		delete fCache;
		fCache = nil;
	}
}

void hsGColorTable::UpdateCache()
{
	if (fCache == nil)
		fCache = new hsGColorTableCache(fCount, fColors);
}

hsGColorTableCache* hsGColorTable::GetCache()
{
	if (fCache == nil)
		this->UpdateCache();
	return fCache;
}

void hsGColorTable::SetCount(unsigned count)
{
	if (count > 256)
		count = 256;
	if (count != fCount) {
		delete[] fColors;
		fColors = nil;
		fCount = count;
		if (count)
			fColors = new hsColor32[count];
		this->DirtyCache();
	}
}

void hsGColorTable::SetColors(unsigned index, unsigned count, const hsColor32 colors[])
{
	if (index < fCount) {
		if (index + count > fCount)
			count = fCount - index;

		unsigned	stop = index + count;

		for (unsigned i = index; i < stop; i++)
			fColors[i] = *colors++;
		this->DirtyCache();
	}
}

void hsGColorTable::SetDefaultColorTable()
{
	static const UInt8 gByte6[] = { 0x00, 0x33, 0x66, 0x99, 0xCC, 0xFF };

	this->SetCount(256);

	hsColor32*	colors = fColors;
	int			index = 0;
	int			i;

	//	6 x 6 x 6 color cube
	for (int r = 0; r < 6; r++)
		for (int g = 0; g < 6; g++)
			for (int b = 0; b < 6; b++)
				colors[index++].SetARGB(0xFF, gByte6[r], gByte6[g], gByte6[b]);

	//	half steps of red, green, blue, yellow, magenta and cyan
	for (i = 0; i < 5; i++) {
		unsigned	half = (gByte6[i] + gByte6[i + 1]) >> 1;

		colors[index++].SetARGB(0xFF, half, 0, 0);
		colors[index++].SetARGB(0xFF, 0, half, 0);
		colors[index++].SetARGB(0xFF, 0, 0, half);
		colors[index++].SetARGB(0xFF, half, half, 0);
		colors[index++].SetARGB(0xFF, half, 0, half);
		colors[index++].SetARGB(0xFF, 0, half, half);
	}

	//	grays
	UInt8	gray = 0;

	for (i = 0; i < 5; i++) {
		gray += 17;
		colors[index++].SetARGB(0xFF, gray, gray, gray);
		gray += 17;
		colors[index++].SetARGB(0xFF, gray, gray, gray);
	}
	this->DirtyCache();
}

void hsGColorTable::Set332ColorTable()
{
	static const UInt8 gExpand3To8[] = { 0x00, 0x24, 0x49, 0x6D, 0x92, 0xB6, 0xDB, 0xFF };

	this->SetCount(256);

	hsColor32*	c = fColors;

	for (unsigned i = 0; i < 64; i++) {
		UInt8	g = gExpand3To8[i & 7];
		UInt8	r = gExpand3To8[i >> 3];

		c[0].SetARGB(0xFF, r, g, 0x00);
		c[1].SetARGB(0xFF, r, g, 0x55);
		c[2].SetARGB(0xFF, r, g, 0xAA);
		c[3].SetARGB(0xFF, r, g, 0xFF);
		c += 4;
	}

	if (fCache == nil)
		fCache = new hsGColorTableCache;

	UInt8*	cindex = fCache->fCIndex;
	UInt8*	stop = cindex + sizeof(fCache->fCIndex);

	for (unsigned hash = 0; cindex < stop; hash++)
		*cindex++ = ((hash >> 9) << 5) | (((hash >> 5) & 7) << 2) | ((hash >> 2) & 3);
}

//////////////////////////////////////////////////////////////////////////////

hsGDither::hsGDither() : fCTable(nil)
{
}

hsGDither::~hsGDither()
{
	hsRefCnt_SafeUnRef(fCTable);
}

void hsGDither::SetColorTable(hsGColorTable* ctable)
{
	hsRefCnt_SafeAssign(fCTable, ctable);
	if (ctable)
		fCache = ctable->GetCache();
	fRGB[0] = fRGB[1] = fRGB[2] = 0;
}

int hsGDither::ColorToIndex(int r, int g, int b)
{
	hsGColorTable*			ctable = fCTable;
	hsGColorTableCache*		cache = fCache;
	int		rr = fRGB[0] + r;
	int		gg = fRGB[1] + g;
	int		bb = fRGB[2] + b;

	int		index = cache->ColorToIndex(PinByte(rr), PinByte(gg), PinByte(bb));
	const hsColor32&	c = ctable->IndexToColor(index);

	fRGB[0] = rr - c.r;
	fRGB[1] = gg - c.g;
	fRGB[2] = bb - c.b;
	return index;
}
