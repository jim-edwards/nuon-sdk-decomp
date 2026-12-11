// hsGRadialGradientShader: a gradient by distance from a center, out to the
// radius. SetContext maps device points to the unit circle and squares the
// stop positions; ShadeSpan steps the squared distance along the span by
// forward differences, so it needs a square root only for the tile modes.

#include "hsGGradientShader.h"
#include "hsGAttribute.h"
#include "hsXMLWriter.h"
#include "hsPrintf.h"
#include "hsStream.h"

const char* hsGRadialGradientShader::ClassName()
{
	return "hsGRadialGradientShader";
}

static void* Create_hsGRadialGradientShader(hsInputStream* stream, hsScalar textSize)
{
	return new hsGRadialGradientShader(nil, stream, textSize);
}

hsGRadialGradientShader::hsGRadialGradientShader(hsScalar stdSize) : hsGGradientShader(stdSize)
{
}

hsGRadialGradientShader::hsGRadialGradientShader(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGGradientShader(reg, stream, textSize)
{
	stream->ReadSwapScalar(2, &fCenter.fX);
	fRadius = stream->ReadSwap32();
}

hsScalar hsGRadialGradientShader::GetRadial(hsPoint2* center) const
{
	if (center)
		*center = fCenter;
	return fRadius;
}

void hsGRadialGradientShader::SetRadial(const hsPoint2* center, hsScalar radius)
{
	if (center)
		fCenter = *center;
	fRadius = radius;
}

void hsGRadialGradientShader::SetContext(const hsGBitmap* device, const hsGAttribute* attr,
											const hsMatrix33* matrix)
{
	fARGB.SetCount(fColorCount);
	fPos.SetCount(fColorCount);
	fPosScale.SetCount(fColorCount);

	hsScalar	scale = hsFixDiv(hsFixed1, fRadius);
	hsMatrix33	total, m, inverse;

	m.SetTranslate(-fCenter.fX, -fCenter.fY);
	m.Scale(scale, scale, 0, 0);
	total.SetConcat(matrix, &fLocalMatrix);
	total.Invert(&inverse);
	fInverse = m * inverse;
	fInverseType = fInverse.GetType();

	unsigned	alpha = (attr->GetColor()->fA >> 8) + 1;

	for (int i = 0; i < fColorCount; i++)
	{	const hsGColor*	c = &fColor[i];

		fARGB[i].a = (c->fA >> 8) * alpha >> 8;

		unsigned	a = (UInt8)(fARGB[i].a * alpha >> 8) + 1;

		fARGB[i].r = (c->fR >> 8) * a >> 8;
		fARGB[i].g = (c->fG >> 8) * a >> 8;
		fARGB[i].b = (c->fB >> 8) * a >> 8;

		fPos[i] = hsFixMul(fInterval[i], fInterval[i]);
		if (i > 0)
			fPosScale[i] = hsFixDiv(hsFixed1, fPos[i] - fPos[i - 1]);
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

void hsGRadialGradientShader::ShadeSpan(int y, int x, int count, hsColor32 src[])
{
	hsPoint	pt, p;

	pt.Set(hsIntToFixed(x), hsIntToFixed(y));
	fInverse.MapPoints(1, &pt, &p, fInverseType);

	hsFixed		dx = fInverse.fMap[0][0];
	hsFixed		dy = fInverse.fMap[1][0];
	hsFixed		px = p.fX;
	hsFixed		py = p.fY;
	hsColor32	c0 = fARGB[0];
	hsColor32	c1 = fARGB[1];
	TileMode	tileMode = fTileMode;
	int			n = fARGB.Count();
	const hsFixed*	pos = &fPos[0];
	hsFixed		scale = 0;
	hsFixed		dist = hsFixMul(px, px) + hsFixMul(py, py);
	hsFixed		delta = 2 * hsFixMul(px, dx) + hsFixMul(dx, dx) + 2 * hsFixMul(py, dy) + hsFixMul(dy, dy);
	hsFixed		delta2 = 2 * (hsFixMul(dx, dx) + hsFixMul(dy, dy));

	do {
		hsFixed	t = dist;

		if ((UInt32)t > hsFixed1)
		{	if (t < 0)
				t = 0;
			else
				switch (tileMode) {
				case kClampTile:
					*src = fARGB[fColorCount - 1];
					goto next;
				case kWrapTile:
					t = hsFixSqrt(t) & 0xFFFF;
					t = hsFixMul(t, t);
					break;
				case kMirrorTile:
				{	hsFixed	s = hsFixSqrt(t);

					if (s < 0)
						s = -s;
					if (s & 0x10000)
					{	s &= 0xFFFF;
						s = hsFixed1 - s;
					}
					else
						s &= 0xFFFF;
					t = hsFixMul(s, s);
					break;
				}
				case kDecalTile:
					*(UInt32*)src = 0;
					goto next;
				}
		}

		if (n > 2)
		{	for (int i = 1; i < n; i++)
				if (t <= pos[i])
				{	scale = hsFixMul(t - pos[i - 1], fPosScale[i]);
					if (scale > hsFixed1)
						scale = hsFixed1;
					c0 = fARGB[i - 1];
					c1 = fARGB[i];
					break;
				}
		}
		else
			scale = t;

		Interpolate(src, c0, c1, scale);
next:
		dist += delta;
		src++;
		delta += delta2;
	} while (--count != 0);
}

hsGStdSizeable::CreateProc hsGRadialGradientShader::GetCreateProc()
{
	return Create_hsGRadialGradientShader;
}

const char* hsGRadialGradientShader::GetName()
{
	return hsGRadialGradientShader::ClassName();
}

void hsGRadialGradientShader::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGGradientShader::Write(stream, flags);
	stream->WriteSwapScalar(2, &fCenter.fX);
	stream->WriteSwap32(fRadius);
}

hsBool hsGRadialGradientShader::WriteSVG(hsXMLWriter* xml, const char id[])
{
	if (fColorCount <= 1)
		return false;

	xml->StartElement("radialGradient");
	xml->AddAttribute("id", id);
	xml->AddScalarAttribute("cx", fCenter.fX);
	xml->AddScalarAttribute("cy", fCenter.fY);
	xml->AddScalarAttribute("r", fRadius);
	xml->AddScalarAttribute("fx", fCenter.fX);
	xml->AddScalarAttribute("fy", fCenter.fY);
	for (int i = 0; i < fColorCount; i++)
	{	char			buffer[256];
		hsStringPrintf	pf(buffer, sizeof(buffer));

		xml->StartElement("stop");
		xml->AddScalarAttribute("offset", fInterval[i]);
		pf.puts("stop-color:").put_color_svg(&fColor[i]);
		xml->AddAttribute("style", buffer);
		xml->EndElement("stop");
	}
	xml->EndElement("radialGradient");
	return true;
}
