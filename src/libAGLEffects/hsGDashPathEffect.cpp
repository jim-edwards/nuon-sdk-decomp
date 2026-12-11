// hsGDashPathEffect: dashes a framed path, keeping alternate on and off
// lengths (scaled with the text size) along each contour.

#include "hsGDashPathEffect.h"
#include "hsGAttribute.h"
#include "hsPathMeasure.h"
#include "hsExceptions.h"

const char* hsGDashPathEffect::ClassName()
{
	return "hsGDashPathEffect";
}

//	Copies the intervals (negative ones as 0) into the first half of
//	intervals[] and their scaled lengths into the second half, and returns
//	the dash's scaled length.
//
static hsScalar ComputeDashLength(int count, const hsScalar src[], hsScalar intervals[], hsScalar scale)
{
	hsScalar	length = 0;

	for (int i = 0; i < count; i++)
	{	if (src[i] <= 0)
			intervals[i] = 0;
		else
		{	intervals[i] = src[i];
			intervals[count + i] = hsFixMul(src[i], scale);
		}
		length += intervals[count + i];
	}
	return length;
}

hsGDashPathEffect::hsGDashPathEffect(int count, const hsScalar intervals[], hsScalar stdSize)
	: hsGPathEffect(stdSize)
{
	hsThrowIfFalse((count > 0 && intervals != nil) || count == 0);

	count &= ~1;
	fIntervalCount = count;
	fIntervals = new hsScalar[count * 2];
	fScaledIntervals = fIntervals + count;
	fDashLength = ComputeDashLength(count, intervals, fIntervals, this->GetParamScale());
}

hsGDashPathEffect::hsGDashPathEffect(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGPathEffect(reg, stream, textSize)
{
	int	count = stream->ReadSwap32();

	hsThrowIfFalse(count >= 0);

	fIntervalCount = count;
	fIntervals = new hsScalar[count * 2];
	fScaledIntervals = fIntervals + count;
	stream->ReadSwap32(count, (UInt32*)fIntervals);
	fDashLength = ComputeDashLength(count, fIntervals, fIntervals, this->GetParamScale());
}

hsGDashPathEffect::~hsGDashPathEffect()
{
	delete[] fIntervals;
}

hsBool hsGDashPathEffect::Filter(const hsGPathEffect::Record* input, hsGPathEffect::Record* output) const
{
	if (fIntervalCount == 0)
		return false;
	if (!(input->fFlags & hsGAttribute::kFrame))
		return false;

	hsPathIterator	iter(input->fPath, false);
	hsPathMeasure	meas(&iter);

	do {
		hsScalar	length = meas.GetLength();
		hsScalar	distance = 0;

		while (distance < length)
		{	for (int i = 0; i < fIntervalCount; i += 2)
			{	meas.GetSegment(distance, distance + fScaledIntervals[i], output->fPath, true);
				distance += fScaledIntervals[i] + fScaledIntervals[i + 1];
				if (distance >= length)
					break;
			}
		}
	} while (meas.NextContour());
	return true;
}

const char* hsGDashPathEffect::GetName()
{
	return hsGDashPathEffect::ClassName();
}

void hsGDashPathEffect::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGPathEffect::Write(stream, flags);
	stream->WriteSwap32(fIntervalCount);
	if (fIntervalCount > 0)
		stream->WriteSwap32(fIntervalCount, (UInt32*)fIntervals);
}

static void* CreateDashPathEffect(hsInputStream* stream, hsScalar textSize)
{
	return new hsGDashPathEffect(nil, stream, textSize);
}

hsGStdSizeable::CreateProc hsGDashPathEffect::GetCreateProc()
{
	return CreateDashPathEffect;
}
