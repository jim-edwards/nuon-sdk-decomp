// hsGView: a clip and a matrix, nested inside a parent view, that can be
// applied to (or pushed onto) a device.

#include "hsGView.h"
#include "hsGDevice.h"

hsGView::hsGView(hsGView* parent)
{
	fParent = parent;
	hsRefCnt_SafeRef(parent);
	this->Reset();
}

hsGView::~hsGView()
{
	hsRefCnt_SafeUnRef(fParent);
}

void hsGView::SetParent(hsGView* parent)
{
	hsRefCnt_SafeAssign(fParent, parent);
}

void hsGView::ClipRect(hsScalar left, hsScalar top, hsScalar right, hsScalar bottom)
{
	fClipRect.Set(left, top, right, bottom);
	fClipIsFull = false;
}

void hsGView::ClipRect(const hsRect* rect)
{
	if (rect) {
		fClipRect = *rect;
		fClipIsFull = false;
	}
}

void hsGView::Translate(hsScalar dx, hsScalar dy)
{
	hsMatrix	m;

	fMatrix.SetConcat(&fMatrix, m.SetTranslate(dx, dy));
}

void hsGView::Scale(hsScalar sx, hsScalar sy, hsScalar px, hsScalar py)
{
	hsMatrix	m;

	fMatrix.SetConcat(&fMatrix, m.SetScale(sx, sy, px, py));
}

void hsGView::Rotate(hsScalar degrees, hsScalar px, hsScalar py)
{
	hsMatrix	m;

	fMatrix.SetConcat(&fMatrix, m.SetRotate(degrees, px, py));
}

void hsGView::Skew(hsScalar sx, hsScalar sy, hsScalar px, hsScalar py)
{
	hsMatrix	m;

	fMatrix.SetConcat(&fMatrix, m.SetSkew(sx, sy, px, py));
}

void hsGView::Concat(const hsMatrix* matrix)
{
	if (matrix)
		fMatrix.SetConcat(&fMatrix, matrix);
}

hsMatrix* hsGView::GetMatrix(hsMatrix* matrix)
{
	if (matrix)
		*matrix = fMatrix;
	return matrix;
}

void hsGView::SetMatrix(const hsMatrix* matrix)
{
	if (matrix)
		fMatrix = *matrix;
}

void hsGView::Apply(hsGDevice* device)
{
	if (device) {
		if (fParent)
			fParent->Apply(device);
		if (fClipIsFull == false)
			device->ClipRect(&fClipRect);
		device->Concat(&fMatrix);
	}
}

void hsGView::Push(hsGDevice* device)
{
	if (device) {
		device->Save();
		this->Apply(device);
	}
}
