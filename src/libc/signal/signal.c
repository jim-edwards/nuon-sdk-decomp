/* signal: NUON programs have no signals to catch. */

#include <signal.h>

_sig_func_ptr
signal(int sig, _sig_func_ptr func)
{
	return SIG_ERR;
}
