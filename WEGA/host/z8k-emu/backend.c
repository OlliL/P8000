/* backend.c - what the drivers open (increment 162, layer 4): the model a case gives a device (the model lines of the
 * table dev of the machine, "model NAME KIND[:ARG] [excl] [console]"):
 *   image:FILE   an image file: read, write, lseek on FILE (a floppy, a disk partition, the kernel memory of ps)
 *   host:PATH    a host file (e.g. /dev/null)
 *   proc:CMD     a byte stream to the model program CMD (sh -c), its stdin and stdout one socket: read waits for one byte
 *                and returns what is there (the ud driver), close shuts the stream and waits until the model has ended it
 *   console      the console of the minimal terminal (opened: the step's stdin for reading, stdout for writing)
 *   excl         a second open while it is open: ENXIO (udopen); console: only with the machine's console (the
 *                controlling terminal is the console)
 * A device without a model: ENXIO. */
#include "wega.h"

static int devproc[256];		/* per fd: a proc model's socket */
static pid_t devpid[256];		/* per fd: the process that opened the proc model (only it ends the stream) */

void backend_exit(void)
{
	int fd;
	for (fd = 0; fd < 256; fd++)
		if (devproc[fd] && devpid[fd] == getpid()) host_stream_end(fd);
}

int backend_open(int e, int mode)
{
	DevEnt *d = &devent[e];
	const char *m = d->model;
	int fd = -1;
	if (!*m) return -ENXIO;
	if (d->excl && d->opens > 0) return -ENXIO;
	if (d->needcon && !console_on()) return -ENXIO;
	if (!strncmp(m, "image:", 6) || !strncmp(m, "host:", 5)) {
		fd = open(strchr(m, ':') + 1, mode & 3);
		if (fd < 0) return -errno;
	} else if (!strcmp(m, "console")) {
		fd = dup((mode & 3) == 1 ? 1 : 0);
		if (fd < 0) return -errno;
	} else if (!strncmp(m, "proc:", 5)) {
		int sv[2];
		pid_t pid;
		static int atex;
		if (socketpair(AF_UNIX, SOCK_STREAM, 0, sv) < 0) return -errno;
		pid = fork();
		if (pid < 0) { close(sv[0]); close(sv[1]); return -EAGAIN; }
		if (pid == 0) {		/* the model is a grandchild: the guest's wait never sees it */
			if (fork() != 0) _exit(0);
			setsid();	/* a device, not a part of the job: a signal to the process group (^C) does not reach it */
			close(sv[0]);
			dup2(sv[1], 0);
			dup2(sv[1], 1);
			{	/* the model holds nothing of the guest: no socket of another model, no pipe of the caller */
				int cl;
				for (cl = 3; cl < 1024; cl++) close(cl);
			}
			execl("/bin/sh", "sh", "-c", m + 5, (char *)0);
			_exit(127);
		}
		waitpid(pid, NULL, 0);
		close(sv[1]);
		fd = sv[0];
		if (!atex) { atexit(backend_exit); atex = 1; }
		if (fd < 256) { devproc[fd] = 1; devpid[fd] = getpid(); }
	} else
		return -ENXIO;
	d->opens++;
	return fd;
}

void backend_close(int e, int fd)
{
	if (fd >= 0 && fd < 256 && devproc[fd] && devpid[fd] == getpid()) host_stream_end(fd);
	if (fd >= 0 && fd < 256) devproc[fd] = 0;
	if (e >= 0 && devent[e].opens > 0) devent[e].opens--;
}

/* a copy of a device fd (dup, dup2): only the opener ends a proc model, so the copy is no stream of its own */
void backend_dup(int from, int to)
{
	(void)from;
	if (to >= 0 && to < 256) devproc[to] = 0;
}
