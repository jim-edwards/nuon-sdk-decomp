// hsThread: the monitor, a lock its holder can take again (NUON has no
// threads, so hsThread and hsMutex themselves are the system's).

#include "hsThread.h"

hsMonitor::~hsMonitor()
{
}

hsBool hsMonitor::IsActive() const
{
	return hsThread::GetCurrID() == fID;
}

void hsMonitor::Enter()
{
	if (fID == hsThread::GetCurrID())
		fCount += 1;
	else {
		fMutex.Lock();
		fCount = 1;
		fID = hsThread::GetCurrID();
	}
}

void hsMonitor::Leave()
{
	if (--fCount == 0) {
		fID = nil;
		fMutex.Unlock();
	}
}
