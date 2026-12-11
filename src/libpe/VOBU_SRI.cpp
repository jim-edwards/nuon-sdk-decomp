// VOBU_SRI: the VOBU search information (in a DSI packet), where the VOBUs
// 1 to 15, 20, 60, 120 and 240 VOBUs forward and backward are.

#include "dvd.h"

// The VOBU n forward, in f (if there's no such step, 1 forward).
int VOBU_SRI::Find(FWDI_n &f, int n)
{
	f.SetN(n);
	switch (n) {
	case 1:		Locate(f, 76); break;
	case 2:		Locate(f, 72); break;
	case 3:		Locate(f, 68); break;
	case 4:		Locate(f, 64); break;
	case 5:		Locate(f, 60); break;
	case 6:		Locate(f, 56); break;
	case 7:		Locate(f, 52); break;
	case 8:		Locate(f, 48); break;
	case 9:		Locate(f, 44); break;
	case 10:	Locate(f, 40); break;
	case 11:	Locate(f, 36); break;
	case 12:	Locate(f, 32); break;
	case 13:	Locate(f, 28); break;
	case 14:	Locate(f, 24); break;
	case 15:	Locate(f, 20); break;
	case 20:	Locate(f, 16); break;
	case 60:	Locate(f, 12); break;
	case 120:	Locate(f, 8); break;
	case 240:	Locate(f, 4); break;
	default:
		Locate(f, 76);
		f.SetN(1);
		break;
	}
	return IsValid();
}

// The VOBU n backward, in b (if there's no such step, 1 backward).
int VOBU_SRI::Find(BWDI_n &b, int n)
{
	b.SetN(n);
	switch (n) {
	case 1:		Locate(b, 88); break;
	case 2:		Locate(b, 92); break;
	case 3:		Locate(b, 96); break;
	case 4:		Locate(b, 100); break;
	case 5:		Locate(b, 104); break;
	case 6:		Locate(b, 108); break;
	case 7:		Locate(b, 112); break;
	case 8:		Locate(b, 116); break;
	case 9:		Locate(b, 120); break;
	case 10:	Locate(b, 124); break;
	case 11:	Locate(b, 128); break;
	case 12:	Locate(b, 132); break;
	case 13:	Locate(b, 136); break;
	case 14:	Locate(b, 140); break;
	case 15:	Locate(b, 144); break;
	case 20:	Locate(b, 148); break;
	case 60:	Locate(b, 152); break;
	case 120:	Locate(b, 156); break;
	case 240:	Locate(b, 160); break;
	default:
		Locate(b, 88);
		b.SetN(1);
		break;
	}
	return IsValid();
}
