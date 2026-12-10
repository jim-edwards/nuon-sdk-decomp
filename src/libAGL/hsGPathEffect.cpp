// hsGPathEffect: running an attribute's path effect while drawing: the
// handler takes the effect off the attribute (so drawing the effect's
// output doesn't run it again), lets it change the path, the frame flags
// and the width, and puts the attribute back afterwards.

#include "hsGPathEffect.h"
#include "hsGAttribute.h"

hsGPathEffectHandler::hsGPathEffectHandler(const hsGAttribute* attr)
	: fAttr((hsGAttribute*)attr)
{
	fAttr->Ref();
	fSaveFlags = attr->GetFlags();
	fSaveWidth = attr->GetFrameSize();
	fEffect = attr->GetPathEffect();
	fEffect->Ref();
	fAttr->SetPathEffect(nil);
}

hsGPathEffectHandler::~hsGPathEffectHandler()
{
	fAttr->SetPathEffect(fEffect);
	this->Restore();
	fEffect->UnRef();
	fAttr->UnRef();
}

void hsGPathEffectHandler::Restore()
{
	fAttr->SetFlags(fSaveFlags);
	fAttr->SetFrameSize(fSaveWidth);
}

hsBool hsGPathEffectHandler::InvokeEffect(const hsPath* inputPath)
{
	hsGPathEffect::Record	input, output;

	fOutputPath.Reset();
	input.fFlags = fAttr->GetFlags();
	input.fWidth = fAttr->GetFrameSize();
	input.fPath = (hsPath*)inputPath;
	output.fFlags = input.fFlags;
	output.fWidth = input.fWidth;
	output.fPath = &fOutputPath;
	if (fEffect->Filter(&input, &output) == false)
		return false;
	fAttr->SetFlags(output.fFlags);
	fAttr->SetFrameSize(output.fWidth);
	return true;
}

hsBool hsGPathEffectHandler::HandleLine(const hsPoint* start, const hsPoint* stop)
{
	hsPath	path;

	path.MoveTo(start->fX, start->fY);
	path.LineTo(stop->fX, stop->fY);
	return this->InvokeEffect(&path);
}

hsBool hsGPathEffectHandler::HandleRect(const hsRect* src)
{
	hsPath	path;

	path.AddRect(src);
	return this->InvokeEffect(&path);
}

hsBool hsGPathEffectHandler::HandlePath(const hsPath* src)
{
	return this->InvokeEffect(src);
}
