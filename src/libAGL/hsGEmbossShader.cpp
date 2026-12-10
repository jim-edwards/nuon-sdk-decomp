// hsGEmbossShader: shading through an embossed mask (a 3D mask: three
// planes, the coverage, a light to multiply by and a highlight to add),
// over another shader's colors or a single color.

#include "hsGShader.h"
#include "hsGMask.h"

class hsGEmbossShader : public hsGInternalShader {
	hsGMask		fMask;
	hsGShader*	fShader;
	hsColor32	fColor;
	UInt32		fPlaneSize;
public:
			hsGEmbossShader(const hsGMask* mask, hsGShader* shader, hsColor32 color);
	virtual		~hsGEmbossShader();

	virtual void	ShadeSpan(int y, int x, int count, hsColor32 src[]);
};

hsGEmbossShader::hsGEmbossShader(const hsGMask* mask, hsGShader* shader, hsColor32 color)
{
	fMask = *mask;
	fPlaneSize = fMask.fRowBytes * fMask.fBounds.Height();
	fShader = shader;
	hsRefCnt_SafeRef(shader);
	fColor = color;
}

hsGEmbossShader::~hsGEmbossShader()
{
	hsRefCnt_SafeUnRef(fShader);
}

void hsGEmbossShader::ShadeSpan(int y, int x, int count, hsColor32 src[])
{
	const UInt8*	alpha = fMask.fImage + (y - fMask.fBounds.fTop) * fMask.fRowBytes
				+ (x - fMask.fBounds.fLeft);

	if (fShader) {
		fShader->ShadeSpan(y, x, count, src);

		const UInt8*	mul = alpha + fPlaneSize;
		const UInt8*	add = mul + fPlaneSize;

		for (int i = 0; i < count; i++) {
			hsColor32&	c = src[i];
			int		ca = c.a;

			if (ca == 0)
				continue;

			int	a = (UInt8)alpha[i];

			if (a)
				a = (a * (ca + 1)) >> 8;
			if (a == 0) {
				*(UInt32*)&c = 0;
				continue;
			}

			int	m = mul[i] + 1;
			int	plus = (add[i] * ca) >> 8;
			int	r = ((c.r * m) >> 8) + plus;
			int	g = ((c.g * m) >> 8) + plus;
			int	b = ((c.b * m) >> 8) + plus;

			if ((unsigned)r > (unsigned)a)
				r = a;
			if ((unsigned)g > (unsigned)a)
				g = a;
			if ((unsigned)b > (unsigned)a)
				b = a;
			c.SetARGB(a, r, g, b);
		}
	} else {
		const UInt8*	mul = alpha + fPlaneSize;
		const UInt8*	add = mul + fPlaneSize;
		int		scale = fColor.a + 1;

		for (int i = 0; i < count; i++) {
			int	a = (UInt8)alpha[i];

			if (a)
				a = (a * scale) >> 8;
			if (a == 0) {
				*(UInt32*)&src[i] = 0;
				continue;
			}

			int	m = mul[i] + 1;
			int	plus = (add[i] * scale) >> 8;
			int	r = ((fColor.r * m) >> 8) + plus;
			int	g = ((fColor.g * m) >> 8) + plus;
			int	b = ((fColor.b * m) >> 8) + plus;

			if ((unsigned)r > (unsigned)a)
				r = a;
			if ((unsigned)g > (unsigned)a)
				g = a;
			if ((unsigned)b > (unsigned)a)
				b = a;
			src[i].SetARGB(a, r, g, b);
		}
	}
}
