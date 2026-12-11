// hsGGradientShader: the colors and stop positions every gradient shares,
// and hsGLinearGradientShader, a gradient along the line between two
// points. SetContext maps device points onto that line's unit interval;
// ShadeSpan steps the blend between two stops along the span and looks up
// the next pair of stops only when it runs past the current one.

#include "hsGGradientShader.h"
#include "hsGAttribute.h"
#include "hsXMLWriter.h"
#include "hsPrintf.h"
#include "hsStream.h"
#include "hsExceptions.h"

const char* hsGLinearGradientShader::ClassName()
{
	return "hsGLinearGradientShader";
}

static void* Create_hsGLinearGradientShader(hsInputStream* stream, hsScalar textSize)
{
	return new hsGLinearGradientShader(nil, stream, textSize);
}

//	The matrix that takes start to (0, 0) and stop to (1, 0).
//
static void MapToUnitInterval(const hsPoint* start, const hsPoint* stop, hsMatrix33* m)
{
	hsFixed	dx = stop->fX - start->fX;
	hsFixed	dy = stop->fY - start->fY;
	hsFixed	scale = hsFixDiv(hsFixed1, hsMagnitude32(dx, dy));
	hsFixed	cosine = hsFixMul(dx, scale);
	hsFixed	sine = hsFixMul(dy, scale);

	m->fMap[0][0] = hsFixMul(cosine, scale);
	m->fMap[0][1] = hsFixMul(sine, scale);
	m->fMap[0][2] = hsFixMul(-(hsFixMul(cosine, start->fX) + hsFixMul(sine, start->fY)), scale);
	m->fMap[1][0] = -sine;
	m->fMap[1][1] = cosine;
	m->fMap[1][2] = hsFixMul(sine, start->fX) - hsFixMul(cosine, start->fY);
	m->fMap[2][0] = 0;
	m->fMap[2][1] = 0;
	m->fMap[2][2] = hsFract1;
}

hsGGradientShader::hsGGradientShader(hsScalar stdSize) : hsGShader(stdSize), fColorCount(0)
{
}

hsGGradientShader::hsGGradientShader(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGShader(reg, stream, textSize)
{
	fColorCount = stream->ReadSwap32();
	fColor.SetCount(fColorCount);
	fInterval.SetCount(fColorCount);
	if (fColorCount > 0)
	{	stream->ReadSwapScalar(fColorCount, &fInterval[0]);
		stream->ReadSwap16(fColorCount << 2, (UInt16*)&fColor[0]);
	}
	fTileMode = (TileMode)stream->ReadByte();
}

int hsGGradientShader::GetGradient(hsGColor colors[], hsScalar intervals[], TileMode* repeat)
{
	if (colors)
		for (int i = 0; i < fColorCount; i++)
			colors[i] = fColor[i];
	if (intervals)
		for (int i = 0; i < fColorCount; i++)
			intervals[i] = fInterval[i];
	if (repeat)
		*repeat = fTileMode;
	return fColorCount;
}

void hsGGradientShader::SetGradient(int count, const hsGColor colors[], const hsScalar intervals[],
									TileMode repeat)
{
	hsThrowIfFalse(count == 0 || (count > 0 && colors != nil));
	hsThrowIfFalse(count <= 2 || intervals != nil);

	fColorCount = count;
	fColor.SetCount(count);
	fInterval.SetCount(count);
	for (int i = 0; i < count; i++)
	{	fColor[i] = colors[i];
		if (intervals)
			fInterval[i] = intervals[i];
	}
	fTileMode = repeat;
	if (count == 2)
	{	fInterval[0] = 0;
		fInterval[1] = hsFixed1;
	}
}

hsBool hsGGradientShader::IsOpaque()
{
	if (fTileMode == kDecalTile)
		return false;
	for (int i = 0; i < fColorCount; i++)
		if (fARGB[i].a != 0xFF)
			return false;
	return true;
}

void hsGGradientShader::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGShader::Write(stream, flags);
	stream->WriteSwap32(fColorCount);
	if (fColorCount)
	{	stream->WriteSwapScalar(fColorCount, &fInterval[0]);
		stream->WriteSwap16(fColorCount << 2, (UInt16*)&fColor[0]);
	}
	stream->WriteByte(fTileMode);
}

//////////////////////////////////////////////////////////////////////////////

hsGLinearGradientShader::hsGLinearGradientShader(hsScalar stdSize) : hsGGradientShader(stdSize)
{
}

hsGLinearGradientShader::hsGLinearGradientShader(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGGradientShader(reg, stream, textSize)
{
	stream->ReadSwapScalar(4, &fPoint[0].fX);
}

void hsGLinearGradientShader::GetPoints(hsPoint2* start, hsPoint2* stop) const
{
	if (start)
		*start = fPoint[0];
	if (stop)
		*stop = fPoint[1];
}

void hsGLinearGradientShader::SetPoints(const hsPoint2* start, const hsPoint2* stop)
{
	if (start)
		fPoint[0] = *start;
	if (stop)
		fPoint[1] = *stop;
}

void hsGLinearGradientShader::SetContext(const hsGBitmap* device, const hsGAttribute* attr,
											const hsMatrix33* matrix)
{
	fARGB.SetCount(fColorCount);
	fPos.SetCount(fColorCount);
	fPosDx.SetCount(fColorCount);
	fPosScale.SetCount(fColorCount);

	hsMatrix33	total, unit, inverse;

	MapToUnitInterval(&fPoint[0], &fPoint[1], &unit);
	total.SetConcat(matrix, &fLocalMatrix);
	total.Invert(&inverse);
	fInverse = unit * inverse;
	fInverseType = fInverse.GetType();

	hsFixed		dx = fInverse.fMap[0][0];
	unsigned	alpha = (attr->GetColor()->fA >> 8) + 1;

	for (int i = 0; i < fColorCount; i++)
	{	fARGB[i].a = (fColor[i].fA >> 8) * alpha >> 8;

		unsigned	a = (UInt8)(fARGB[i].a * alpha >> 8) + 1;

		fARGB[i].r = (fColor[i].fR >> 8) * a >> 8;
		fARGB[i].g = (fColor[i].fG >> 8) * a >> 8;
		fARGB[i].b = (fColor[i].fB >> 8) * a >> 8;

		fPos[i] = fInterval[i];
		if (i > 0)
		{	fPosDx[i] = hsFixDiv(dx, fInterval[i] - fInterval[i - 1]);
			fPosScale[i] = hsFixDiv(hsFixed1, fPos[i] - fPos[i - 1]);
		}
	}
}

static inline void Interpolate(hsColor32* dst, hsColor32 c0, hsColor32 c1, hsFixed scale)
{
	int	a = c0.a, r = c0.r, g = c0.g, b = c0.b;

	dst->a = a + ((c1.a - a) * scale >> 16);
	dst->r = r + ((c1.r - r) * scale >> 16);
	dst->g = g + ((c1.g - g) * scale >> 16);
	dst->b = b + ((c1.b - b) * scale >> 16);
}

void hsGLinearGradientShader::ShadeSpan(int y, int x, int count, hsColor32 src[])
{
	hsPoint	pt, p;

	pt.Set(hsIntToFixed(x), hsIntToFixed(y));
	fInverse.MapPoints(1, &pt, &p, fInverseType);

	hsFixed		dx = fInverse.fMap[0][0];
	TileMode	tileMode = fTileMode;
	hsFixed		t = p.fX;
	hsFixed		scale = 0x7FFFFFFF;
	hsFixed		dscale = 0;
	hsFixed		u = 0;
	hsColor32	c0, c1;

	do {
		if ((UInt32)scale > hsFixed1)
		{	switch (tileMode) {
			case kClampTile:
				u = t;
				if (t < 0)
				{	*src = fARGB[0];
					goto next;
				}
				if (t > 0xFFFF)
				{	*src = fARGB[fColorCount - 1];
					goto next;
				}
				break;
			case kWrapTile:
				u = t & 0xFFFF;
				break;
			case kMirrorTile:
			{	hsFixed	m = t;

				if (m < 0)
					m = -m;
				if (m & 0x10000)
				{	m &= 0xFFFF;
					m = hsFixed1 - m;
				}
				else
					m &= 0xFFFF;
				u = m;
				break;
			}
			case kDecalTile:
				if ((UInt32)t > 0xFFFF)
				{	*(UInt32*)src = 0;
					goto next;
				}
				u = t;
				break;
			}

			for (int i = 1; i < fColorCount; i++)
				if (u <= fPos[i])
				{	scale = hsFixMul(u - fPos[i - 1], fPosScale[i]);
					if (scale > hsFixed1)
						scale = hsFixed1;
					dscale = fPosDx[i];
					if (tileMode == kMirrorTile && (t & 0x10000))
						dscale = -dscale;
					c0 = fARGB[i - 1];
					c1 = fARGB[i];
					break;
				}
		}
		Interpolate(src, c0, c1, scale);
next:
		src++;
		t += dx;
		scale += dscale;
	} while (--count != 0);
}

hsGStdSizeable::CreateProc hsGLinearGradientShader::GetCreateProc()
{
	return Create_hsGLinearGradientShader;
}

const char* hsGLinearGradientShader::GetName()
{
	return hsGLinearGradientShader::ClassName();
}

void hsGLinearGradientShader::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGGradientShader::Write(stream, flags);
	stream->WriteSwapScalar(4, &fPoint[0].fX);
}

hsBool hsGLinearGradientShader::WriteSVG(hsXMLWriter* xml, const char id[])
{
	if (fColorCount <= 1)
		return false;

	xml->StartElement("linearGradient");
	xml->AddAttribute("id", id);
	xml->AddScalarAttribute("x1", fPoint[0].fX);
	xml->AddScalarAttribute("y1", fPoint[0].fY);
	xml->AddScalarAttribute("x2", fPoint[1].fX);
	xml->AddScalarAttribute("y2", fPoint[1].fY);

	const char*	spread = nil;

	switch (fTileMode) {
	case kClampTile:
		break;
	case kWrapTile:
		spread = "repeat";
		break;
	case kMirrorTile:
		spread = "reflect";
		break;
	case kDecalTile:
		break;
	}
	if (spread)
		xml->AddAttribute("spreadMethod", spread);

	for (int i = 0; i < fColorCount; i++)
	{	char			buffer[256];
		hsStringPrintf	pf(buffer, sizeof(buffer));

		xml->StartElement("stop");
		xml->AddScalarAttribute("offset", fInterval[i]);
		pf.puts("stop-color:").put_color_svg(&fColor[i]);
		xml->AddAttribute("style", buffer);
		xml->EndElement("stop");
	}
	xml->EndElement("linearGradient");
	return true;
}
