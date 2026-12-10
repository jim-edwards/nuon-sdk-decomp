// hsGDevice: the device base class. It keeps the stack of views that
// Save() and Restore() push and pop: each view has its own matrix
// (starting as a copy of the one below it) and a list of clip paths.
// The drawing primitives do nothing here; subclasses draw.

#include "hsGDevice.h"
#include "hsPath.h"
#include "hsGAttribute.h"
#include "hsExceptions.h"

class hsGDevice_PathElem {
public:
	hsGDevice_PathElem*	fNext;
	hsPath				fPath;

	hsGDevice_PathElem(hsGDevice_PathElem* next, const hsPath* path, const hsMatrix* matrix);

	hsGDevice_PathElem*	Add(const hsPath* path, const hsMatrix* matrix);
};

hsGDevice_PathElem::hsGDevice_PathElem(hsGDevice_PathElem* next, const hsPath* path, const hsMatrix* matrix)
{
	fNext = next;
	if (matrix)
		fPath.Transform(matrix, path);
	else
		fPath = *path;
}

//	Add the path (transformed by the matrix, if there is one) to the front of
//	the list, unless the list already has it. Returns the new head.
//
hsGDevice_PathElem* hsGDevice_PathElem::Add(const hsPath* path, const hsMatrix* matrix)
{
	hsPath	tmp;

	if (matrix) {
		tmp.Transform(matrix, path);
		path = &tmp;
	}
	for (hsGDevice_PathElem* elem = this; elem; elem = elem->fNext)
		if (elem->fPath == *path)
			return this;
	return new hsGDevice_PathElem(this, path, nil);
}

//////////////////////////////////////////////////////////////////////////////

class hsGDevice_Data {
public:
	hsGDevice_Data*		fPrev;
	hsMatrix			fMatrix;
	hsGDevice_PathElem*	fClip;

	hsGDevice_Data(hsGDevice_Data* prev);
	~hsGDevice_Data();

	void	Concat(const hsMatrix* matrix);
	void	AddClipPath(const hsPath* path, hsBool applyCTM);
	void	PushInto(hsGDevice* device) const;
};

hsGDevice_Data::hsGDevice_Data(hsGDevice_Data* prev)
{
	fPrev = prev;
	fClip = nil;
	if (prev)
		fMatrix = prev->fMatrix;
	else
		fMatrix.Reset();
}

hsGDevice_Data::~hsGDevice_Data()
{
	hsGDevice_PathElem*	elem = fClip;

	while (elem) {
		hsGDevice_PathElem*	next = elem->fNext;
		delete elem;
		elem = next;
	}
}

void hsGDevice_Data::Concat(const hsMatrix* matrix)
{
	fMatrix.SetConcat(&fMatrix, matrix);
}

void hsGDevice_Data::AddClipPath(const hsPath* path, hsBool applyCTM)
{
	const hsMatrix*	matrix = applyCTM ? &fMatrix : nil;

	fClip = fClip->Add(path, matrix);
}

void hsGDevice_Data::PushInto(hsGDevice* device) const
{
	for (const hsGDevice_Data* data = this; data; data = data->fPrev)
		for (hsGDevice_PathElem* elem = data->fClip; elem; elem = elem->fNext)
			device->ClipPath(&elem->fPath, true);
	device->Concat(&fMatrix);
}

//////////////////////////////////////////////////////////////////////////////

hsGDevice::hsGDevice()
{
	fData = new hsGDevice_Data(nil);
}

hsGDevice::~hsGDevice()
{
	hsGDevice_Data*	data = fData;

	while (data) {
		hsGDevice_Data*	prev = data->fPrev;
		delete data;
		data = prev;
	}
}

void hsGDevice::Save()
{
	fData = new hsGDevice_Data(fData);
}

void hsGDevice::SaveLayer(const hsRect* bounds, UInt32 flags, const hsGAttribute* attr)
{
	this->Save();
}

void hsGDevice::Restore()
{
	hsGDevice_Data*	data = fData;

	hsThrowIfNilParam(data);

	hsGDevice_Data*	prev = data->fPrev;

	delete data;
	hsThrowIfNilParam(prev);
	fData = prev;
}

void hsGDevice::Concat(const hsMatrix* matrix)
{
	fData->Concat(matrix);
}

void hsGDevice::ClipPath(const hsPath* path, hsBool applyCTM)
{
	fData->AddClipPath(path, applyCTM);
}

hsMatrix* hsGDevice::GetTotalMatrix(hsMatrix* matrix)
{
	if (matrix)
		*matrix = fData->fMatrix;
	return matrix;
}

hsBool hsGDevice::GetTotalInverse(hsMatrix* inverse)
{
	hsMatrix	total, tmp;

	this->GetTotalMatrix(&total);
	if (inverse == nil)
		inverse = &tmp;
	return total.Invert(inverse);
}

void hsGDevice::MapPoints(int count, const hsPoint src[], hsPoint dst[])
{
	hsMatrix	matrix;

	this->GetTotalMatrix(&matrix)->MapPoints(count, src, dst);
}

hsBool hsGDevice::InvertPoints(int count, const hsPoint src[], hsPoint dst[])
{
	hsMatrix	inverse;

	if (this->GetTotalInverse(&inverse)) {
		inverse.MapPoints(count, src, dst);
		return true;
	}
	return false;
}

void hsGDevice::MapRect(const hsRect* src, hsRect* dst)
{
	hsMatrix	matrix;

	this->GetTotalMatrix(&matrix)->MapRect(src, dst);
}

hsBool hsGDevice::InvertRect(const hsRect* src, hsRect* dst)
{
	hsMatrix	inverse;

	if (this->GetTotalInverse(&inverse)) {
		inverse.MapRect(src, dst);
		return true;
	}
	return false;
}

void hsGDevice::DrawColor(const hsGColor* color)
{
	if (color) {
		hsGAttribute	attr;

		attr.SetColor(color);
		this->DrawFull(&attr);
	}
}

void hsGDevice::DrawARGB(hsGColorValue alpha, hsGColorValue red, hsGColorValue green, hsGColorValue blue)
{
	hsGAttribute	attr;

	attr.SetARGB(alpha, red, green, blue);
	this->DrawFull(&attr);
}

void hsGDevice::PushInto(hsGDevice* target) const
{
	if (target) {
		target->Save();
		fData->PushInto(target);
	}
}

void hsGDevice::Translate(hsScalar dx, hsScalar dy)
{
	hsMatrix	matrix;

	this->Concat(matrix.SetTranslate(dx, dy));
}

void hsGDevice::Scale(hsScalar sx, hsScalar sy, hsScalar px, hsScalar py)
{
	hsMatrix	matrix;

	this->Concat(matrix.SetScale(sx, sy, px, py));
}

void hsGDevice::Rotate(hsScalar degrees, hsScalar px, hsScalar py)
{
	hsMatrix	matrix;

	this->Concat(matrix.SetRotate(degrees, px, py));
}

void hsGDevice::Skew(hsScalar sx, hsScalar sy, hsScalar px, hsScalar py)
{
	hsMatrix	matrix;

	this->Concat(matrix.SetSkew(sx, sy, px, py));
}

void hsGDevice::ClipRect(const hsRect* rect)
{
	hsPath	path;

	path.AddRect(rect);
	this->ClipPath(&path);
}

void hsGDevice::DrawFull(const hsGAttribute* attr)
{
}

void hsGDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* attr)
{
}

void hsGDevice::DrawRect(const hsRect* r, const hsGAttribute* attr)
{
}

void hsGDevice::DrawPath(const hsPath* p, const hsGAttribute* attr)
{
}

void hsGDevice::DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
}

void hsGDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
}

void hsGDevice::DrawPosText(UInt32 length, const void* text, const hsPoint pos[], const hsPoint tan[], const hsGAttribute* attr)
{
}
