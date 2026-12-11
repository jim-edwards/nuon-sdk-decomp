// hsGRegisterAll: registers the effect classes (and the bitmap shader)
// with a registry, so streams that name them can recreate them.

#include "hsGRegisterAll.h"
#include "hsGBitmapShader.h"
#include "hsGBloaterizer.h"
#include "hsGBlurMaskFilter.h"
#include "hsGDashPathEffect.h"
#include "hsGEmbossMaskFilter.h"
#include "hsGExtruderizer.h"
#include "hsGGradientShader.h"
#include "hsGScatterMaskFilter.h"
#include "hsGShaderMaskFilter.h"
#include "hsGWobblePathEffect.h"

void hsGRegisterAll(hsRegistry* registry)
{
	hsRegister_Class(hsGBitmapShader, registry);
	hsRegister_Class(hsGBloaterizer, registry);
	hsRegister_Class(hsGBlurMaskFilter, registry);
	hsRegister_Class(hsGDashPathEffect, registry);
	hsRegister_Class(hsGEmbossMaskFilter, registry);
	hsRegister_Class(hsGExtruderizer, registry);
	hsRegister_Class(hsGLinearGradientShader, registry);
	hsRegister_Class(hsGRadialGradientShader, registry);
	hsRegister_Class(hsGScatterMaskFilter, registry);
	hsRegister_Class(hsGShaderMaskFilter, registry);
	hsRegister_Class(hsGWobblePathEffect, registry);
}
