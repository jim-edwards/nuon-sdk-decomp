// hsRegion: AlphaMask::Rgn, a region kept as its bounds plus, when it
// isn't a single rectangle, a list of runs. The runs are bands: the
// region's top, then for each band its bottom, its spans' left and right
// edges and a sentinel, and a final sentinel. Boolean operations walk two
// regions' bands together with Operator, and setPath fills a path into a
// BuildRgnBlitter that writes the runs.

#include "hsRegion.h"
#include "hsExceptions.h"
#include "hsPath.h"
#include "hsGBlitter.h"
#include "HSScan.h"
#include "hsTLoops.h"

using namespace AlphaMask;

#define kRunTypeSentinel	0x7FFF
#define kRectRegionRuns		6

template <class T> inline void hsTSwap(T& a, T& b)
{
	T	c = a;
	a = b;
	b = c;
}

//	The runs of a rectangle: top, bottom, left, right and two sentinels.
//
static inline Rgn::RunType* BuildRectRuns(const hsIntRect& bounds, Rgn::RunType runs[kRectRegionRuns])
{
	runs[0] = bounds.fTop;
	runs[1] = bounds.fBottom;
	runs[2] = bounds.fLeft;
	runs[3] = bounds.fRight;
	runs[4] = kRunTypeSentinel;
	runs[5] = kRunTypeSentinel;
	return runs;
}

//	True when two bands have the same spans (each starts at its first left
//	edge and ends with a sentinel).
//
static inline bool SameSpans(const Rgn::RunType* a, const Rgn::RunType* b)
{
	for (;;)
	{	if (a[0] == kRunTypeSentinel)
			return b[0] == kRunTypeSentinel;
		if (a[0] != b[0] || a[1] != b[1])
			return false;
		a += 2;
		b += 2;
	}
}

//	Writes the spans where the count of regions covering x (bit 0 for the
//	first, bit 1 for the second) is from min to max, and a sentinel.
//
static inline Rgn::RunType* OperateOnSpans(const Rgn::RunType a_x[], const Rgn::RunType b_x[],
											Rgn::RunType dst[], int min, int max)
{
	int	inside = 0;

	for (;;)
	{	int	x = 0;

		for (;;)
		{	int	ax = *a_x;
			int	bx = *b_x;

			if (ax <= bx)
			{	x = *a_x++;
				inside ^= 1;
			}
			if (bx <= ax)
			{	x = *b_x++;
				inside ^= 2;
			}
			if (x == kRunTypeSentinel)
			{	*dst++ = kRunTypeSentinel;
				return dst;
			}
			if (inside >= min && inside <= max)
				break;
		}
		*dst++ = x;
		do {
			Rgn::RunType	ax = *a_x;
			Rgn::RunType	bx = *b_x;

			if (ax <= bx)
			{	x = *a_x++;
				inside ^= 1;
			}
			if (bx <= ax)
			{	x = *b_x++;
				inside ^= 2;
			}
		} while (inside >= min && inside <= max);
		*dst++ = x;
	}
}

//	Steps back from the sentinel that ends a band's spans to the entry
//	before the band (the previous band's bottom, or the region's top).
//
static inline const Rgn::RunType* PrevBand(const Rgn::RunType* runs, const Rgn::RunType* p)
{
	if (p > runs)
	{	do {
			p -= 2;
		} while (p > runs && *p != kRunTypeSentinel);
		p += 1;
	}
	return p;
}

//	Fills a path into runs: each scanline's spans become a band, and a
//	band whose spans match the one above it just extends that one.
//
class BuildRgnBlitter : public hsGBlitter {
	Rgn::RunType	fCurrY;
	Rgn::RunType*	fStorage;
	Rgn::RunType*	fCurrBase;		// the current band's bottom
	Rgn::RunType*	fPrevBase;		// the band above, if it can be extended
	Rgn::RunType*	fCurrRun;		// where the next span goes
public:
					BuildRgnBlitter(Int32 maxRuns);
	virtual			~BuildRgnBlitter() { delete[] fStorage; }

	virtual void	Blit(int y, int x, int count);
	Rgn::RunType*	finalize(Int32& count);

	void			closeCurrBase(bool canExtend)
					{
						*fCurrRun++ = kRunTypeSentinel;
						if (fPrevBase && SameSpans(fPrevBase + 1, fCurrBase + 1))
						{	*fPrevBase = fCurrY + 1;
							fCurrRun = fCurrBase + 1;
							return;
						}
						if (canExtend)
							fPrevBase = fCurrBase;
						*fCurrBase = fCurrY + 1;
						fCurrBase = fCurrRun;
						fCurrRun += 1;
					}
};

//////////////////////////////////////////////////////////////////////////////

Rgn::Rgn() : runs_(nil), spanerator_(nil)
{
	bounds_.Set(0, 0, 0, 0);
	count_ = kEmptyRegionCount;
	runs_ = nil;
	spanerator_ = nil;
}

Rgn::Rgn(const hsIntRect& bounds) : runs_(nil), spanerator_(nil)
{
	if (bounds.IsEmpty())
	{	bounds_.Set(0, 0, 0, 0);
		count_ = kEmptyRegionCount;
	}
	else
	{	bounds_ = bounds;
		count_ = kRectRegionCount;
	}
}

Rgn::Rgn(const Rgn& src) : spanerator_(nil)
{
	bounds_ = src.bounds_;
	count_ = src.count_;
	if (count_ > 0)
	{	runs_ = new RunType[count_];
		hsTFastForward(runs_, src.runs_, count_);
	}
	else
		runs_ = nil;
}

Rgn::Rgn(Int32 count, const RunType runs[], const hsIntRect* bounds) : spanerator_(nil)
{
	if (bounds)
		bounds_ = *bounds;
	else
	{	const RunType*	p = runs + 1;

		bounds_.fTop = runs[0];
		bounds_.fLeft = 0x7FFF;
		bounds_.fRight = -0x8000;
		for (;;)
		{	if (*p == kRunTypeSentinel)
				goto done;
			bounds_.fBottom = *p++;
			if (*p != kRunTypeSentinel)
			{	if (*p < bounds_.fLeft)
					bounds_.fLeft = *p;
				do {
					p += 2;
				} while (*p != kRunTypeSentinel);
				if (p[-1] > bounds_.fRight)
					bounds_.fRight = p[-1];
			}
			p++;
		}
	done:
		;
	}
	count_ = count;
	runs_ = new RunType[count];
	hsTFastForward(runs_, runs, count);
}

Rgn::~Rgn() throw()
{
	if (spanerator_)
		delete spanerator_;
	delete[] runs_;
}

bool Rgn::equal(const Rgn& rgn) const
{
	if (count_ != rgn.count_)
		return false;
	if (bounds_ != rgn.bounds_)
		return false;
	for (int i = 0; i < count_; i++)
		if (runs_[i] != rgn.runs_[i])
			return false;
	return true;
}

Rgn& Rgn::operator=(const Rgn& src)
{
	Rgn	tmp(src);

	this->swap(tmp);
	return *this;
}

Rgn& Rgn::setEmpty() throw()
{
	bounds_.Set(0, 0, 0, 0);
	count_ = kEmptyRegionCount;
	if (runs_)
	{	delete[] runs_;
		runs_ = nil;
		if (spanerator_)
		{	delete spanerator_;
			spanerator_ = nil;
		}
	}
	return *this;
}

Rgn& Rgn::setRect(const hsIntRect& rect) throw()
{
	if (rect.IsEmpty())
		return this->setEmpty();

	bounds_ = rect;
	count_ = kRectRegionCount;
	if (runs_)
	{	delete[] runs_;
		runs_ = nil;
		if (spanerator_)
		{	delete spanerator_;
			spanerator_ = nil;
		}
	}
	return *this;
}

Rgn& Rgn::setRect(Int32 left, Int32 top, Int32 right, Int32 bottom) throw()
{
	hsIntRect	rect = { left, top, right, bottom };

	return this->setRect(rect);
}

Rgn& Rgn::setRect(const hsRect& r) throw()
{
	hsIntRect	rect;

	r.Round(&rect);
	return this->setRect(rect);
}

Rgn& Rgn::setPath(const hsPath& path, Rgn::Mode mode)
{
	hsRect	r;

	if (path.IsRect(&r))
	{	hsIntRect	ir;

		r.Round(&ir);
		if (mode == kIntersect_Mode)
			return this->sect(ir);
		return this->setRect(ir);
	}

	int	edges = 0;
	{
		hsPathIterator	iter(&path, true);
		hsPath::Verb	verb;

		while ((verb = iter.Next()) != hsPath::kDone_PathVerb)
		{	if (verb == hsPath::kLineTo_PathVerb)
				edges += 1;
			else if (verb == hsPath::kQuadTo_PathVerb)
				edges += 2;
			else if (verb == hsPath::kCurveTo_PathVerb)
				edges += 3;
		}
	}

	hsRect	bounds;
	path.GetBounds(&bounds, false);

	Int32	count = edges * (hsFixedRound(bounds.fBottom) - hsFixedRound(bounds.fTop));
	if (count == 0)
		return this->setEmpty();

	BuildRgnBlitter	blitter(count);

	HSScan::FillPath(&path, nil, &blitter);

	RunType*	runs = blitter.finalize(count);

	if (mode == kIntersect_Mode)
	{	Rgn	tmp;

		tmp.setRuns(count, runs);
		this->sect(tmp);
	}
	else
		this->setRuns(count, runs);
	return *this;
}

Rgn& Rgn::setRuns(Int32 count, const RunType runs[], const hsIntRect* bounds)
{
	if (count < kRectRegionRuns)
		this->setEmpty();
	else if (count == kRectRegionRuns)
		this->setRect(runs[2], runs[0], runs[3], runs[1]);
	else
	{	Rgn	tmp(count, runs, bounds);

		this->swap(tmp);
	}
	return *this;
}

bool Rgn::contains(Int32 x, Int32 y) const
{
	if (!bounds_.Contains(x, y))
		return false;
	if (count_ == kRectRegionCount)
		return true;

	for (Iterator iter(*this); !iter.done(); iter.next())
	{	const hsIntRect&	r = iter.rect();

		if (r.fTop > y)
			return false;
		if (r.fBottom > y && r.fRight > x)
			return r.fLeft <= x;
	}
	return false;
}

bool Rgn::contains(const hsIntRect& rect) const
{
	if (rect.IsEmpty() || !bounds_.Contains(&rect))
		return false;
	if (count_ == kRectRegionCount)
		return true;

	Iterator	iter(*this);
	Int32		left = rect.fLeft;
	Int32		top = rect.fTop;
	Int32		right = rect.fRight;
	Int32		bottom = rect.fBottom;

	for (; !iter.done(); iter.next())
	{	const hsIntRect&	r = iter.rect();

		if (r.fTop > top)
			return false;
		if (r.fBottom > top && r.fRight > left)
		{	if (r.fLeft > left || r.fRight < right)
				return false;
			if (r.fBottom >= bottom)
				return true;
			top = r.fBottom;
		}
	}
	return false;
}

bool Rgn::clipSpan(Int32 y, Int32& left, Int32& right) const
{
	if (count_ == kEmptyRegionCount || left >= bounds_.fRight || right < bounds_.fLeft ||
		y >= bounds_.fBottom || y < bounds_.fTop)
		return false;

	if (count_ == kRectRegionCount)
	{	if (left < bounds_.fLeft)
			left = bounds_.fLeft;
		if (right > bounds_.fRight)
			right = bounds_.fRight;
		return true;
	}

	if (spanerator_ == nil)
		spanerator_ = new Spanerator(this);
	return spanerator_->clipSpan(y, left, right);
}

void Rgn::rectBlit(const hsIntRect& rect, hsGBlitter& blitter) const
{
	for (Recterator iter(*this, rect); !iter.done(); iter.next())
	{	const hsIntRect&	r = iter.rect();

		blitter.BlitTile(r.fTop, r.fLeft, r.Width(), r.Height());
	}
}

Rgn::Operator::~Operator()
{
	delete[] result_;
}

Rgn::RunType* Rgn::Operator::operator()(const Rgn& rgnA, const Rgn& rgnB, Int32& outCount)
{
	RunType			sentinel = kRunTypeSentinel;
	const RunType*	noRuns = &sentinel;
	RunType			tmpA[kRectRegionRuns], tmpB[kRectRegionRuns];
	const RunType*	a_runs = rgnA.runs_;
	const RunType*	b_runs = rgnB.runs_;
	int				a_count = rgnA.count_;
	int				b_count = rgnB.count_;

	if (a_runs == nil)
	{	a_runs = BuildRectRuns(rgnA.bounds_, tmpA);
		a_count = kRectRegionRuns;
	}
	if (b_runs == nil)
	{	b_runs = BuildRectRuns(rgnB.bounds_, tmpB);
		b_count = kRectRegionRuns;
	}

	result_ = new RunType[3 * hsMaximum(a_count, b_count)];

	RunType*	prevRow = nil;
	bool		firstRow = true;
	RunType*	row = result_ + 1;
	int			a_top = *a_runs++;
	int			b_top = *b_runs++;
	int			a_bot = *a_runs++;
	int			b_bot = *b_runs++;
	int			top, bot;

	for (;;)
	{	const RunType*	a_x = a_runs;
		const RunType*	b_x = b_runs;
		int				advance = 0;

		if (a_top < b_top)
		{	top = a_top;
			b_x = noRuns;
			if (a_bot <= b_top)
			{	bot = a_bot;
				advance = 1;
			}
			else
				bot = b_top;
			a_top = bot;
		}
		else if (b_top < a_top)
		{	top = b_top;
			a_x = noRuns;
			if (b_bot <= a_top)
			{	bot = b_bot;
				advance = 2;
			}
			else
				bot = a_top;
			b_top = bot;
		}
		else
		{	top = a_top;
			if (a_bot < b_bot)
			{	bot = a_bot;
				advance = 1;
				b_top = bot;
			}
			else if (b_bot < a_bot)
			{	bot = b_bot;
				advance = 2;
				a_top = bot;
			}
			else
			{	bot = a_bot;
				advance = 3;
			}
		}

		*row = bot;
		if (bot == kRunTypeSentinel)
			break;

		//	this band's spans

		RunType*	rowRuns = row + 1;
		RunType*	dst = OperateOnSpans(a_x, b_x, rowRuns, min_, max_);

		//	step past the bands that end here

		if (advance & 1)
		{	while (*a_runs != kRunTypeSentinel)
				a_runs++;
			a_runs++;
			a_top = a_bot;
			a_bot = *a_runs;
			if (a_bot == kRunTypeSentinel)
			{	a_runs++;
				a_top = a_bot;
			}
		}
		if (advance & 2)
		{	while (*b_runs != kRunTypeSentinel)
				b_runs++;
			b_runs++;
			b_top = b_bot;
			b_bot = *b_runs;
			if (b_bot == kRunTypeSentinel)
			{	b_runs++;
				b_top = b_bot;
			}
		}

		if (firstRow)
		{	if (dst == row + 2)		// nothing yet
				continue;
			result_[0] = top;
			firstRow = false;
		}
		if (prevRow && SameSpans(prevRow + 1, rowRuns))
			*prevRow = bot;
		else
		{	prevRow = row;
			row = dst;
		}
	}

	if (firstRow)
		outCount = 1;
	else
	{	RunType*	stop = row;

		if (row[-2] != kRunTypeSentinel && row[-3] == bot)
			stop = row - 2;
		*stop = kRunTypeSentinel;
		outCount = (stop - result_) + 1;
	}
	return result_;
}

Rgn& Rgn::sect(const hsIntRect& rectA, const hsIntRect& rectB)
{
	hsIntRect	r;

	if (r.Intersect(&rectA, &rectB))
		return this->setRect(r);
	return this->setEmpty();
}

Rgn& Rgn::sect(const Rgn& rgn, const hsIntRect& rect)
{
	Rgn	tmp(rect);

	return this->sect(rgn, tmp);
}

Rgn& Rgn::sect(const Rgn& rgnA, const Rgn& rgnB)
{
	hsIntRect	r;

	if (rgnA.isEmpty() || rgnB.isEmpty() || !r.Intersect(&rgnA.bounds_, &rgnB.bounds_))
		this->setEmpty();
	else if (rgnA.isRect() && rgnB.isRect())
		this->setRect(r);
	else if (rgnA.fastContains(rgnB.bounds_))
		*this = rgnB;
	else if (rgnB.fastContains(rgnA.bounds_))
		*this = rgnA;
	else
	{	Operator	oper(3, 3);
		Int32		count;
		RunType*	runs = oper(rgnA, rgnB, count);

		this->setRuns(count, runs);
	}
	return *this;
}

Rgn& Rgn::join(const hsIntRect& rectA, const hsIntRect& rectB)
{
	Rgn	a(rectA);
	Rgn	b(rectB);

	return this->join(a, b);
}

Rgn& Rgn::join(const Rgn& rgn, const hsIntRect& rect)
{
	Rgn	tmp(rect);

	return this->join(rgn, tmp);
}

Rgn& Rgn::join(const Rgn& rgnA, const Rgn& rgnB)
{
	if (rgnA.isEmpty())
		*this = rgnB;
	else if (rgnB.isEmpty())
		*this = rgnA;
	else
	{	hsIntRect	r = rgnA.bounds_;

		r.Union(&rgnB.bounds_);

		Operator	oper(1, 3);
		Int32		count;
		RunType*	runs = oper(rgnA, rgnB, count);

		this->setRuns(count, runs, &r);
	}
	return *this;
}

Rgn& Rgn::diff(const hsIntRect& rectA, const hsIntRect& rectB)
{
	if (rectB.Contains(&rectA))
		this->setEmpty();
	else if (!(rectA && rectB))
		this->setRect(rectA);
	else
	{	Rgn	a(rectA);
		Rgn	b(rectB);

		this->diff(a, b);
	}
	return *this;
}

Rgn& Rgn::diff(const Rgn& rgn, const hsIntRect& rect)
{
	Rgn	tmp(rect);

	return this->diff(rgn, tmp);
}

Rgn& Rgn::diff(const hsIntRect& rect, const Rgn& rgn)
{
	Rgn	tmp(rect);

	return this->diff(tmp, rgn);
}

Rgn& Rgn::diff(const Rgn& rgnA, const Rgn& rgnB)
{
	if (rgnA.isEmpty() || rgnB.isEmpty())
		*this = rgnA;
	else
	{	Operator	oper(1, 1);
		Int32		count;
		RunType*	runs = oper(rgnA, rgnB, count);

		this->setRuns(count, runs);
	}
	return *this;
}

Rgn& Rgn::exor(const hsIntRect& rectA, const hsIntRect& rectB)
{
	if (rectA == rectB)
		this->setEmpty();
	else
	{	Rgn	a(rectA);
		Rgn	b(rectB);

		this->exor(a, b);
	}
	return *this;
}

Rgn& Rgn::exor(const Rgn& rgn, const hsIntRect& rect)
{
	Rgn	tmp(rect);

	return this->exor(rgn, tmp);
}

Rgn& Rgn::exor(const Rgn& rgnA, const Rgn& rgnB)
{
	if (rgnA.isEmpty())
		*this = rgnB;
	else if (rgnB.isEmpty())
		*this = rgnA;
	else
	{	Operator	oper(1, 2);
		Int32		count;
		RunType*	runs = oper(rgnA, rgnB, count);

		this->setRuns(count, runs);
	}
	return *this;
}

Rgn& Rgn::offset(Int32 dx, Int32 dy, Rgn* result)
{
	if (result)
	{	*result = *this;
		return result->offset(dx, dy);
	}
	if ((dx == 0 && dy == 0) || this->isEmpty())
		return *this;

	bounds_.Offset(dx, dy);
	if (count_ != kRectRegionCount)
	{	RunType*	runs = runs_;
		RunType		rdx = dx;
		RunType		rdy = dy;

		*runs++ += rdy;
		do {
			*runs++ += rdy;
			while (*runs != kRunTypeSentinel)
			{	runs[0] += rdx;
				runs[1] += rdx;
				runs += 2;
			}
			runs++;
		} while (*runs != kRunTypeSentinel);
	}
	return *this;
}

void Rgn::swap(Rgn& other) throw()
{
	hsTSwap(bounds_, other.bounds_);
	hsTSwap(count_, other.count_);
	hsTSwap(runs_, other.runs_);
	hsTSwap(spanerator_, other.spanerator_);
}

//////////////////////////////////////////////////////////////////////////////

Rgn::Iterator::Iterator(const Rgn& rgn)
{
	if (rgn.isEmpty())
	{	done_ = true;
		return;
	}
	done_ = false;
	rect_ = rgn.bounds_;
	if (rgn.isRect())
	{	runs_ = nil;
		return;
	}
	runs_ = rgn.runs_;
	rect_.fTop = runs_[0];
	rect_.fBottom = runs_[1];
	rect_.fLeft = runs_[2];
	rect_.fRight = runs_[3];
	runs_ += 4;
}

void Rgn::Iterator::next()
{
	if (runs_ == nil)
		done_ = true;
	if (done_)
		return;

	const RunType*	runs = runs_;

	if (runs[0] < kRunTypeSentinel)	// another span in this band
	{	rect_.fLeft = runs[0];
		rect_.fRight = runs[1];
		runs += 2;
	}
	else							// the next band
	{	runs += 1;
		if (runs[0] == kRunTypeSentinel)
		{	done_ = true;
			return;
		}
		if (runs[1] == kRunTypeSentinel)	// an empty band
		{	rect_.fTop = runs[0];
			runs += 2;
		}
		else
			rect_.fTop = rect_.fBottom;
		rect_.fBottom = runs[0];
		rect_.fLeft = runs[1];
		rect_.fRight = runs[2];
		runs += 3;
	}
	runs_ = runs;
}

Rgn::Recterator::Recterator(const Rgn& rgn, const hsIntRect& clip) : iter_(rgn), clip_(clip)
{
	while (!iter_.done() && iter_.rect().fBottom <= clip.fTop)
		iter_.next();
	done_ = iter_.done();
	if (!done_ && !rect_.Intersect(&iter_.rect(), &clip))
		this->next();
}

void Rgn::Recterator::next()
{
	if (done_)
		return;
	for (iter_.next(); !iter_.done(); iter_.next())
	{	if (iter_.rect().fTop >= clip_.fBottom)
		{	done_ = true;
			return;
		}
		if (rect_.Intersect(&iter_.rect(), &clip_))
			return;
	}
	done_ = true;
}

void Rgn::Spanerator::reset(const Rgn* rgn)
{
	fRgn = rgn;
	if (rgn)
	{	fHead = rgn->runs_;
		fTail = fHead + 1;
	}
}

inline bool Rgn::Spanerator::findSpan(Int32 y)
{
	const Rgn*	rgn = fRgn;

	if (y < rgn->bounds_.fTop || y >= rgn->bounds_.fBottom)
		return false;

	const RunType*	head = fHead;
	const RunType*	tail = fTail;

	if (y < *head)
	{	do {
			tail = head;
			head = PrevBand(rgn->runs_, tail - 1);
		} while (y < *head);
	}
	else
	{	while (y >= *tail)
		{	head = tail;

			const RunType*	p = head;

			while (*p++ != kRunTypeSentinel)
				;
			tail = p;
		}
	}
	fHead = head;
	fTail = tail;
	return tail[1] != kRunTypeSentinel;
}

bool Rgn::Spanerator::clipSpan(Int32 y, Int32& left, Int32& right)
{
	if (fRgn == nil)
		return false;

	RunType	iy = y;

	if ((iy < *fHead || iy >= *fTail) && !this->findSpan(y))
		return false;

	Int32			l = (RunType)left;
	Int32			r = (RunType)right;
	const RunType*	runs = fTail + 1;

	while (runs[0] < r)
	{	if (runs[1] > l)
		{	if (l < runs[0])
				left = runs[0];
			if (r > runs[1])
				right = runs[1];
			return true;
		}
		runs += 2;
	}
	return false;
}

Rgn::Walker::Walker(const Rgn& rgn) : fRgn(rgn)
{
	hsThrowIfNilParam(rgn.runs_);
	this->resetToStart();
}

void Rgn::Walker::resetToStart()
{
	const RunType*	runs = fRgn.runs_;

	fHead = runs;
	fTail = runs + 1;
	fCurr = runs + 2;
	fCurrBot = *fHead + 1;
	fDone = false;
}

bool Rgn::Walker::nextSpan(Int32& y, Int32& left, Int32& right)
{
	if (fDone)
		return false;

	const RunType*	curr = fCurr;

	if (*curr == kRunTypeSentinel)
	{	const RunType*	tail = fTail;

		if (fCurrBot < *tail)		// the next scanline of this band
		{	fCurrBot += 1;
			curr = tail + 1;
		}
		else						// the next band with spans
		{	if (curr[1] == kRunTypeSentinel)
			{	fDone = true;
				return false;
			}
			do {
				fHead = fTail;
				fTail = curr + 1;
				curr += 2;
				fCurrBot = *fHead + 1;
			} while (*curr == kRunTypeSentinel);
		}
	}
	y = fCurrBot - 1;
	left = curr[0];
	right = curr[1];
	fCurr = curr + 2;
	return true;
}

void Rgn::Walker::resetToEnd()
{
	fCurr = fRgn.runs_ + fRgn.count_ - 2;
	fTail = PrevBand(fRgn.runs_, fCurr);
	fHead = PrevBand(fRgn.runs_, fTail - 1);
	fCurrBot = *fTail;
	fDone = false;
}

bool Rgn::Walker::prevSpan(Int32& y, Int32& left, Int32& right)
{
	if (fDone)
		return false;

	const RunType*	curr = fCurr - 2;

	if (curr == fRgn.runs_ || *curr == kRunTypeSentinel)
	{	fCurrBot -= 1;
		if (fCurrBot > *fHead)		// the scanline above in this band
		{	const RunType*	p = fTail;

			while (*p++ != kRunTypeSentinel)
				;
			curr = p - 3;
		}
		else						// the band above with spans
		{	if (fHead == fRgn.runs_)
			{	fDone = true;
				return false;
			}
			do {
				curr = fTail - 3;
				fTail = fHead;
				fHead = PrevBand(fRgn.runs_, fHead - 1);
			} while (fTail[1] == kRunTypeSentinel);
			fCurrBot = *fTail;
		}
	}
	y = fCurrBot - 1;
	left = curr[0];
	right = curr[1];
	fCurr = curr;
	return true;
}

//////////////////////////////////////////////////////////////////////////////

BuildRgnBlitter::BuildRgnBlitter(Int32 maxRuns)
{
	fStorage = new Rgn::RunType[maxRuns * 6 + 2];
	fCurrBase = fStorage + 1;
	fPrevBase = nil;
	fCurrRun = nil;
}

void BuildRgnBlitter::Blit(int y, int x, int count)
{
	if (fCurrRun == nil)
	{	fStorage[0] = y;
		fCurrRun = fStorage + 2;
	}
	else if (y > fCurrY)
	{	this->closeCurrBase(y == fCurrY + 1);
		if (y > fCurrY + 1)		// an empty band for the skipped rows
		{	fPrevBase = nil;
			*fCurrBase = y;
			*fCurrRun = kRunTypeSentinel;
			fCurrBase += 2;
			fCurrRun += 2;
		}
	}

	if (y == fCurrY && fCurrRun > fCurrBase + 2 && fCurrRun[-1] == x)
		fCurrRun[-1] = x + count;		// extends the span before it
	else
	{	fCurrRun[0] = x;
		fCurrRun[1] = x + count;
		fCurrRun += 2;
		fCurrY = y;
	}
}

Rgn::RunType* BuildRgnBlitter::finalize(Int32& count)
{
	if (fCurrRun == nil)
		fCurrBase = fStorage;
	else
		this->closeCurrBase(false);
	*fCurrBase = kRunTypeSentinel;
	count = (fCurrBase - fStorage) + 1;
	return fStorage;
}
