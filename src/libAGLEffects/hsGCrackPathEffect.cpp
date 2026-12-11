// hsGCrackPathEffect: breaks a path into segments a period apart and
// joins each pair with a V-shaped crack, its gap and depth jittered at
// random.

#include "hsGCrackPathEffect.h"
#include "hsGAttribute.h"
#include "hsPathMeasure.h"
#include "hsRandom.h"

const char* hsGCrackPathEffect::ClassName()
{
	return "hsGCrackPathEffect";
}

hsGCrackPathEffect::hsGCrackPathEffect(hsScalar period, hsScalar depth, hsScalar gap, hsScalar rand,
										hsScalar stdSize) : hsGPathEffect(stdSize)
{
	fPeriod = period;
	fDepth = depth;
	fGap = gap;
	fRand = rand;
}

hsGCrackPathEffect::hsGCrackPathEffect(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGPathEffect(reg, stream, textSize)
{
	fPeriod = stream->ReadSwap32();
	fDepth = stream->ReadSwap32();
	fGap = stream->ReadSwap32();
	fRand = stream->ReadSwap32();
}

hsBool hsGCrackPathEffect::Filter(const hsGPathEffect::Record* input, hsGPathEffect::Record* output) const
{
	hsScalar	period = this->ScaleParam(fPeriod);
	hsScalar	depth = this->ScaleParam(fDepth);
	hsScalar	gap = this->ScaleParam(fGap);
	hsScalar	randScale = fRand;

	if (period <= hsFixed1 / 1000 || hsABS(depth) <= hsFixed1 / 1000 ||
		(input->fFlags & hsGAttribute::kFrame))
		return false;

	hsPathIterator	iter(input->fPath, false);
	hsPathMeasure	meas(&iter);
	hsRandom		rnd;

	if (gap < 0)
		gap = -gap;
	if (gap > period)
		gap = period;
	period -= gap;
	if (period <= hsFixed1 / 1000)
		period = 0;
	if (randScale < 0)
		randScale = 0;
	else if (randScale > hsFixed1)
		randScale = hsFixed1;

	do {
		hsScalar	length = meas.GetLength();
		hsBool		newContour = true;

		for (hsScalar d = 0; d < length; d += period + gap)
		{	hsScalar	crack = gap + rnd.NextSFixed() * (gap / 2) * randScale;
			hsScalar	crackDepth = depth + rnd.NextSFixed() * (depth / 2) * randScale;
			hsScalar	stop = d + (period + gap) - crack;
			hsPoint		pos, end;
			hsVector	tan;

			meas.GetSegment(d, stop, output->fPath, newContour);
			newContour = false;
			meas.GetPosTan(stop + crack / 2, &pos, &tan);
			meas.GetPosTan(stop + crack, &end, nil);
			output->fPath->LineTo(pos.fX + hsFixMul(crackDepth, tan.fY), pos.fY - hsFixMul(crackDepth, tan.fX));
			output->fPath->LineTo(end);
		}
	} while (meas.NextContour());
	return true;
}

const char* hsGCrackPathEffect::GetName()
{
	return hsGCrackPathEffect::ClassName();
}

void hsGCrackPathEffect::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGPathEffect::Write(stream, flags);
	stream->WriteSwap32(fPeriod);
	stream->WriteSwap32(fDepth);
	stream->WriteSwap32(fGap);
	stream->WriteSwap32(fRand);
}

static void* CreateCrackPathEffect(hsInputStream* stream, hsScalar textSize)
{
	return new hsGCrackPathEffect(nil, stream, textSize);
}

hsGStdSizeable::CreateProc hsGCrackPathEffect::GetCreateProc()
{
	return CreateCrackPathEffect;
}
