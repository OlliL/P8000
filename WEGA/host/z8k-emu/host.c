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

/* macOS: the default volume is case-insensitive, and the guest programs make names that differ only in case (the cc driver:
 * cc.PID.s and cc.PID.S in /tmp): they are one file there and the passes overwrite each other's (codgen: "local ascii table
 * overflow"). A warning for a directory the guest works in (what: its name for the message), once per directory. */
void host_check_case(const char *dir, const char *what)
{
#ifdef __APPLE__
	if (dir && *dir && !getenv("Z8K_NOCASEWARN") && pathconf(dir, _PC_CASE_SENSITIVE) == 0)
		fprintf(stderr, "z8k-emu: warning: %s %s is on a case-insensitive volume: names that differ only in case "
			"(cc.N.s and cc.N.S) are one file there; use a case-sensitive one (Z8K_TMPDIR, host/tools/macvol.sh)\n", what, dir);
#else
	(void)dir; (void)what;
#endif
}

/* close of a proc model's socket: end the stream and wait until the model has ended its side (its files are written).
 * macOS (XNU): a shutdown(SHUT_WR) sometimes does not wake the model blocked in its read (measured: lost wakeup, 4 of 8 test
 * processes in 15000 rounds hang, a close of the whole end never). So if the end of the stream does not come, this end is closed
 * (the descriptor stays, on /dev/null) and the model's process is waited for. */
void host_stream_end(int fd)
{
	char b[256];
	struct stat st;
	struct pollfd pf;
	int left = 120 * 100;		/* 10 ms steps: a model that does not end must not hold the guest process forever */
#ifdef __APPLE__
	pid_t peer = 0;
	socklen_t pl = sizeof peer;
	int quiet = 30;			/* 300 ms for the end of the stream, then the fallback */
#endif

	if (fstat(fd, &st) < 0 || !S_ISSOCK(st.st_mode)) return;
#ifdef __APPLE__
	if (getsockopt(fd, 0 /* SOL_LOCAL */, 0x002 /* LOCAL_PEERPID */, &peer, &pl) < 0) peer = 0;
#endif
	shutdown(fd, SHUT_WR);
	pf.fd = fd;
	pf.events = POLLIN;
	while (left > 0) {
		int n = poll(&pf, 1, 10);
		if (n < 0 && errno != EINTR) break;
		if (n == 0) {
			left--;
#ifdef __APPLE__
			if (peer > 0 && --quiet == 0) {
				int nul = open("/dev/null", O_RDWR);
				if (nul >= 0) { dup2(nul, fd); close(nul); }
				while (left-- > 0 && !(kill(peer, 0) < 0 && errno == ESRCH))
					usleep(10000);
				return;
			}
#endif
			continue;
		}
		if (n > 0 && read(fd, b, sizeof b) <= 0) break;
	}
}
