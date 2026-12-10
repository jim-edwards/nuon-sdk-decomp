// hsFixMath: fixed-point arithmetic: 16.16 (hsFixed) and 2.30 (hsFract)
// multiplication and division, square and cube roots, and sines and
// arcsines from tables.

#include "hsFixedTypes.h"
#include "hsWide.h"

#define hsFixedTwoPi	(0x6487E)

extern "C" {

hsFixed hsFixMul(hsFixed a, hsFixed b)
{
	hsWide	w;
	hsWide	r = *w.Mul(a, b);

	return r.RoundRight(16)->AsLong();
}

hsFixed hsFixDiv(hsFixed a, hsFixed b)
{
	int	neg = 0;

	if (a < 0) {
		a = -a;
		neg = 1;
	}
	if (b < 0) {
		b = -b;
		neg ^= 1;
	}

	// a << 16, rounded, as 64 bits, divided by b one bit at a time
	Int32	hi = UInt32(a) >> 16;
	UInt32	lo = a << 16;
	UInt32	sum = lo + (b >> 1);
	hsFixed	result = 0;

	if (sum < lo)
		hi += 1;
	lo = sum;
	if (hi >= b)
		result = 0x7fffffff;
	else
		for (int i = 31; i >= 0; i--) {
			hi = (hi << 1) | (lo >> 31);
			result <<= 1;
			lo <<= 1;
			if (hi >= b) {
				result |= 1;
				hi -= b;
			}
		}
	return neg ? -result : result;
}

hsFract hsFracMul(hsFract a, hsFract b)
{
	hsWide	w;
	hsWide	r = *w.Mul(a, b);

	return r.RoundRight(30)->AsLong();
}

hsFract hsFracDiv(hsFract a, hsFract b)
{
	hsWide	w;

	return w.Set(a)->ShiftLeft(30)->Div(b)->AsLong();
}

Int32 hsMulDiv32(Int32 numer1, Int32 numer2, Int32 denom)
{
	hsWide	w;

	return w.Mul(numer1, numer2)->Div(denom)->AsLong();
}

Int32 hsMagnitude32(Int32 x, Int32 y)
{
	hsWide	a, b;

	return a.Mul(x, x)->Add(b.Mul(y, y))->Sqrt();
}

// sin(i/255 of 90 degrees), 16.16, truncated (computed as floats)
hsFixed SinTable[] = {
	0, 403, 807, 1211, 1614, 2018, 2421, 2825,
	3228, 3631, 4034, 4437, 4839, 5242, 5644, 6046,
	6448, 6850, 7251, 7652, 8053, 8454, 8854, 9254,
	9653, 10052, 10451, 10849, 11247, 11645, 12042, 12438,
	12834, 13230, 13625, 14020, 14414, 14807, 15200, 15593,
	15985, 16376, 16766, 17156, 17546, 17934, 18322, 18709,
	19096, 19482, 19867, 20251, 20635, 21018, 21400, 21781,
	22161, 22541, 22919, 23297, 23674, 24050, 24425, 24799,
	25172, 25545, 25916, 26286, 26655, 27024, 27391, 27757,
	28122, 28486, 28849, 29211, 29572, 29932, 30290, 30648,
	31004, 31359, 31713, 32066, 32417, 32768, 33116, 33464,
	33811, 34156, 34500, 34842, 35184, 35524, 35862, 36199,
	36535, 36870, 37203, 37534, 37864, 38193, 38521, 38846,
	39171, 39494, 39815, 40135, 40453, 40770, 41086, 41399,
	41711, 42022, 42331, 42638, 42944, 43248, 43551, 43852,
	44151, 44448, 44744, 45038, 45331, 45621, 45910, 46198,
	46483, 46767, 47049, 47329, 47607, 47884, 48158, 48431,
	48702, 48971, 49239, 49504, 49768, 50030, 50289, 50547,
	50803, 51057, 51309, 51560, 51808, 52054, 52298, 52541,
	52781, 53019, 53256, 53490, 53722, 53952, 54180, 54406,
	54630, 54852, 55072, 55290, 55506, 55719, 55931, 56140,
	56347, 56552, 56755, 56956, 57155, 57351, 57545, 57738,
	57927, 58115, 58301, 58484, 58665, 58844, 59020, 59195,
	59367, 59537, 59704, 59870, 60033, 60193, 60352, 60508,
	60662, 60814, 60963, 61110, 61255, 61397, 61537, 61675,
	61810, 61943, 62074, 62202, 62328, 62452, 62573, 62692,
	62808, 62922, 63034, 63143, 63250, 63354, 63456, 63556,
	63653, 63748, 63841, 63931, 64018, 64103, 64186, 64266,
	64344, 64420, 64493, 64563, 64631, 64697, 64760, 64821,
	64879, 64935, 64988, 65039, 65087, 65133, 65176, 65217,
	65256, 65292, 65325, 65357, 65385, 65411, 65435, 65456,
	65475, 65491, 65504, 65516, 65524, 65531, 65534, 65536,
};

hsFixed hsFixedCos(hsFixed s)
{
	return hsFixedSin(s + hsFixedPiOver2);
}

hsFixed hsFixedSin(hsFixed s)
{
	int	neg = 0;

	if (s < 0) {
		neg = 1;
		s = -s;
	}
	// a quarter turn is 255 table steps: an index 0..1020 into the turn
	int	i = (hsFixMul(s % hsFixedTwoPi, 0xa25689) + 0x8000) >> 16;

	if (i > 1020)
		i %= 1020;
	if (i > 765) {
		i = 1020 - i;
		neg ^= 1;
	} else if (i > 510) {
		i -= 510;
		neg ^= 1;
	} else if (i > 255)
		i = 510 - i;
	s = SinTable[i];
	if (neg)
		s = -s;
	return s;
}

// asin(i/255), 16.16, truncated
hsFixed ASinTable[] = {
	0, 257, 514, 771, 1028, 1285, 1542, 1799,
	2056, 2313, 2570, 2827, 3085, 3342, 3599, 3857,
	4114, 4372, 4629, 4887, 5145, 5403, 5661, 5919,
	6177, 6435, 6693, 6952, 7210, 7469, 7728, 7986,
	8245, 8504, 8764, 9023, 9283, 9542, 9802, 10062,
	10322, 10583, 10843, 11104, 11365, 11626, 11887, 12148,
	12410, 12672, 12933, 13196, 13458, 13721, 13984, 14247,
	14510, 14774, 15037, 15301, 15566, 15830, 16095, 16360,
	16626, 16891, 17157, 17423, 17690, 17957, 18224, 18491,
	18759, 19027, 19295, 19564, 19833, 20103, 20372, 20642,
	20913, 21184, 21455, 21727, 21999, 22271, 22544, 22817,
	23091, 23365, 23639, 23914, 24189, 24465, 24741, 25018,
	25295, 25573, 25851, 26130, 26409, 26689, 26969, 27249,
	27531, 27812, 28095, 28377, 28661, 28945, 29229, 29515,
	29800, 30087, 30374, 30661, 30950, 31239, 31528, 31818,
	32109, 32401, 32693, 32986, 33280, 33575, 33870, 34166,
	34463, 34760, 35058, 35358, 35658, 35958, 36260, 36562,
	36866, 37170, 37475, 37781, 38088, 38396, 38705, 39015,
	39326, 39638, 39951, 40265, 40580, 40896, 41213, 41532,
	41851, 42172, 42494, 42817, 43141, 43467, 43793, 44122,
	44451, 44782, 45114, 45447, 45782, 46119, 46456, 46796,
	47137, 47479, 47823, 48169, 48516, 48865, 49215, 49568,
	49922, 50278, 50636, 50996, 51358, 51722, 52088, 52456,
	52826, 53198, 53573, 53950, 54329, 54710, 55094, 55481,
	55870, 56262, 56657, 57054, 57454, 57858, 58264, 58673,
	59086, 59502, 59921, 60344, 60771, 61201, 61635, 62073,
	62515, 62962, 63412, 63868, 64328, 64793, 65263, 65738,
	66219, 66705, 67198, 67696, 68201, 68713, 69232, 69758,
	70291, 70833, 71384, 71943, 72512, 73091, 73681, 74282,
	74895, 75521, 76160, 76814, 77485, 78172, 78878, 79604,
	80353, 81126, 81927, 82758, 83624, 84529, 85480, 86484,
	87552, 88698, 89944, 91320, 92881, 94730, 97137, 102943,
};

hsFixed hsFixedACos(hsFixed s)
{
	return hsFixedPiOver2 - hsFixedASin(s);
}

hsFixed hsFixedASin(hsFixed s)
{
	int	neg = 0;

	if (s < 0) {
		neg = 1;
		s = -s;
	}
	if (s > hsFixed1)
		s = hsFixed1;
	s = ASinTable[(s * 255 + 0x8000) >> 16];
	if (neg)
		s = -s;
	return s;
}

// The square roots: two bits of the value into the remainder at a time.
UInt16 hsSqrt32(UInt32 value)
{
	UInt32	root = 0;
	UInt32	rem = 0;

	for (int i = 16; i != 0; i--) {
		rem = (rem << 2) | TOP2BITS(value);
		value <<= 2;
		UInt32	test = root << 2;
		root <<= 1;
		if (test < rem) {
			rem -= test + 1;
			root |= 1;
		}
	}
	return root;
}

hsFract hsFracSqrt(hsFract value)
{
	UInt32	root = 0;
	UInt32	rem = 0;

	for (int i = 31; i != 0; i--) {
		rem = (rem << 2) | TOP2BITS(value);
		value <<= 2;
		UInt32	test = root << 2;
		root <<= 1;
		if (test < rem) {
			rem -= test + 1;
			root |= 1;
		}
	}
	return root;
}

// The cube roots: three bits of the value into the remainder at a time.
UInt16 hsCubeRoot32(UInt32 value)
{
	UInt32	root = 0;
	UInt32	rem = TOP2BITS(value);
	int	i = 11;

	value <<= 2;
	for (; i != 0; i--) {
		root <<= 1;
		UInt32	test = root * root + root;
		test += test << 1;
		if (test < rem) {
			rem -= test + 1;
			root |= 1;
		}
		rem = (rem << 3) | TOP3BITS(value);
		value <<= 3;
	}
	return root;
}

hsFract hsFracCubeRoot(hsFract value)
{
	UInt32	root = 0;
	int	i = 31;
	int	neg = 0;

	if (value < 0) {
		neg = 1;
		value = -value;
	}

	// the remainder, 64 bits
	UInt32	remHi = 0;
	UInt32	remLo = value >> 30;

	value <<= 2;
	for (; i != 0; i--) {
		root <<= 1;

		hsWide	test, t;

		test.Mul(root, root)->Add(root);
		t = test;
		test.ShiftLeft(1)->Add(&t);

		UInt32	hi = test.fHi;
		UInt32	lo = test.fLo;

		if (WIDE_LESSTHAN(hi, lo, remHi, remLo)) {
			WIDE_ADDPOS(hi, lo, 1);
			WIDE_SUBWIDE(remHi, remLo, hi, lo);
			root |= 1;
		}
		WIDE_SHIFTLEFT(remHi, remLo, remHi, remLo, 3);
		remLo |= TOP3BITS(value);
		value <<= 3;
	}
	if (neg)
		root = -root;
	return root;
}

}
