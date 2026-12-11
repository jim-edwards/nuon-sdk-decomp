// hsGWobblePathEffect: replaces each contour with points spaced a period
// apart along it, each pushed sideways by the deviation (alternating sides,
// jittered at random), joined by lines or, when smoothed, by curves.
// A negative period gives the number of points directly.

#include "hsGWobblePathEffect.h"
#include "hsGAttribute.h"
#include "hsPathMeasure.h"
#include "hsStream.h"

const char* hsGWobblePathEffect::ClassName()
{
	return "hsGWobblePathEffect";
}

hsGWobblePathEffect::hsGWobblePathEffect(const hsGWobbleEffectRecord* record, hsScalar stdSize)
	: hsGPathEffect(stdSize)
{
	if (record)
		fRecord = *record;
	else
		fRecord.Reset();
}

hsGWobblePathEffect::hsGWobblePathEffect(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGPathEffect(reg, stream, textSize)
{
	stream->ReadSwapScalar(4, &fRecord.fPeriod);
}

void hsGWobblePathEffect::SetWobble(const hsGWobbleEffectRecord* record)
{
	if (record)
		fRecord = *record;
	else
		fRecord.Reset();
}

void hsGWobblePathEffect::WobbleContour(hsPathMeasure* src, hsPath* dst, hsBool isClosed,
										hsScalar period, hsScalar deviation) const
{
	hsPoint		pos;
	hsVector	tan;
	hsPoint		start, prevPos;
	hsVector	prevTan;
	hsScalar	length = src->GetLength();

	if (length == 0)
		return;

	int	count;

	if (period > 0)
		count = hsFixedRound(hsFixDiv(length, period));
	else
		count = -hsFixedRound(period);

	if (isClosed)
	{	count = hsMaximum(count, 3);
		count += count & 1;
	}
	else
		count = hsMaximum(count, 2);

	hsScalar	step = length / count;
	hsScalar	d = 0;
	hsBool		smooth = fRecord.fSmooth > hsFixed1 / 1000;
	hsBool		first = true;

	int	points = count + 1;

	for (int i = 0; i < points; i++)
	{	hsScalar	half = step / 2;

		src->GetPosTan(d + hsFixMul(half, fRAND.NextSFixed(fRecord.fRandom)), &pos, &tan);

		hsScalar	amount = deviation / 2;

		amount += hsFixMul(amount, fRAND.NextSFixed(fRecord.fRandom));
		pos.fX += hsFixMul(tan.fY, amount);
		pos.fY -= hsFixMul(tan.fX, amount);
		if (smooth)
		{	tan.fX = hsFixMul(tan.fX, hsFixMul(half, fRecord.fSmooth));
			tan.fY = hsFixMul(tan.fY, hsFixMul(half, fRecord.fSmooth));
		}
		if (first)
		{	dst->MoveTo(pos);
			first = false;
			start = pos;
		}
		else
		{	if (isClosed && i == points - 1)
				pos = start;
			if (smooth)
				dst->CurveTo(prevPos + prevTan, pos - tan, pos);
			else
				dst->LineTo(pos);
		}
		prevPos = pos;
		prevTan = tan;
		d += step;
		deviation = -deviation;
	}
	if (isClosed)
		dst->Close();
}

hsBool hsGWobblePathEffect::Filter(const hsGPathEffect::Record* input, hsGPathEffect::Record* output) const
{
	hsScalar	period = this->ScaleParam(fRecord.fPeriod);
	hsScalar	deviation = this->ScaleParam(fRecord.fDeviation);

	if (period > -hsFixed1 && period <= hsFixed1 / 1000)
		return false;

	UInt32	frame = input->fFlags & hsGAttribute::kFrame;
	hsBool	forceClosed = frame == 0;

	if (fRecord.fRandom > 0)
		fRAND.SetSeed(period * deviation);

	hsPathIterator	iter(input->fPath, forceClosed);
	hsPathMeasure	meas(&iter);

	do {
		this->WobbleContour(&meas, output->fPath, forceClosed || iter.IsClosed(), period, deviation);
	} while (meas.NextContour());
	return true;
}

const char* hsGWobblePathEffect::GetName()
{
	return hsGWobblePathEffect::ClassName();
}

void hsGWobblePathEffect::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGPathEffect::Write(stream, flags);
	stream->WriteSwapScalar(4, &fRecord.fPeriod);
}

static void* CreateWobblePathEffect(hsInputStream* stream, hsScalar textSize)
{
	return new hsGWobblePathEffect(nil, stream, textSize);
}

hsGStdSizeable::CreateProc hsGWobblePathEffect::GetCreateProc()
{
	return CreateWobblePathEffect;
}
