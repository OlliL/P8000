/* host.c - what differs between the hosts (Linux, macOS) (split from wega.c, increment 162 step 0a) */
#include "wega.h"

/* the host path of an open file (NULL: unknown): F_GETPATH on macOS, /proc/self/fd elsewhere */
const char *fdpath(int fd, char *buf, size_t n)
{
#ifdef F_GETPATH
	(void)n;
	return fcntl(fd, F_GETPATH, buf) == 0 ? buf : NULL;
#else
	char l[32];
	ssize_t k;
	snprintf(l, sizeof l, "/proc/self/fd/%d", fd);
	k = readlink(l, buf, n - 1);
	if (k <= 0) return NULL;
	buf[k] = 0;
	return buf;
#endif
}
