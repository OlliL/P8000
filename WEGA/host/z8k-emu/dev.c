/* dev.c - the guest /dev (Z8K_DEVTAB), the device models, the console (split from wega.c, increment 162 step 0a) */
#include "wega.h"

static void devtab_load(void);
static void devfd_set(int fd, int e);
static void devproc_end(int fd);
static void devexit(void);
static const char *con_statefile(void);
static void con_load(void);
static void con_save(void);

/* ------------------------------------------------------------ devices (increment 117) */

/*
 * The guest /dev (Z8K_DEVTAB=FILE): a table in the form of devtab.wega (TYPE+MODE OWNER GROUP MAJOR MINOR NAME, "l NAME"
 * another name of the entry before), followed by lines "model NAME KIND[:ARG] [excl] [console]" that give a device its
 * model:
 *   image:FILE   a floppy image: read, write, lseek on FILE
 *   host:PATH    a host file (e.g. /dev/null)
 *   proc:CMD     a byte stream to the model program CMD (sh -c), its stdin and stdout one socket: read waits for one byte
 *                and returns what is there (the ud driver), close shuts the stream and waits until the model has ended it
 *   console      the console of the minimal terminal (opened: the step's stdin for reading, stdout for writing)
 *   excl         a second open while it is open: ENXIO (udopen); console: only with Z8K_CONSOLE (the controlling
 *                terminal is the console)
 * Without a model an open gives ENXIO; a name not in the table does not exist. Without Z8K_DEVTAB /dev/ is the host's.
 * Z8K_CONSOLE=1: fds 0, 1, 2 are the console (isatty, the tty ioctls, fstat gives its numbers: ttyname finds it).
 * Z8K_CONSOLE_STATE=FILE: the settings of the console are kept in FILE for every process and run (con_load, con_save).
 */
DevEnt devent[NDEV];
DevName devname[NDEV];
int ndevent, ndevname, devtab_on = -1;
int devof[256];			/* per fd: 1 + the entry of a device fd, 0 */
static int devproc[256];		/* per fd: a proc model's socket */
static pid_t devpid[256];		/* per fd: the process that opened the proc model (only it ends the stream) */

static void devtab_load(void)
{
	char fb[1100];
	const char *f = run_devtab(fb, sizeof fb);	/* the /dev of the machine of the run (run.c): its file dev */
	FILE *fp;
	char line[800], t[16], n[64], m[600];
	unsigned mo, u, g, ma, mi;
	int i, last = -1;

	devtab_on = 0;
	if (!f || !*f || !(fp = fopen(f, "r")))
		return;
	devtab_on = 1;
	while (fgets(line, sizeof line, fp)) {
		if (line[0] == '#' || line[0] == '\n') continue;
		if (sscanf(line, "l %63s", n) == 1 && line[1] == ' ') {
			if (last >= 0 && ndevname < NDEV) {
				snprintf(devname[ndevname].name, sizeof devname[0].name, "%s", n);
				devname[ndevname++].ent = last;
				devent[last].nlink++;
			}
			continue;
		}
		if (!strncmp(line, "model ", 6)) {	/* model NAME KIND[:ARG with blanks] [excl] [console] */
			int ex = 0, con = 0, k;
			char *q;
			if (sscanf(line + 6, "%63s %n", n, &k) < 1) continue;
			snprintf(m, sizeof m, "%s", line + 6 + k);
			for (q = m + strlen(m); q > m && (q[-1] == '\n' || q[-1] == ' '); ) *--q = 0;
			for (;;) {	/* the options at the end */
				q = strrchr(m, ' ');
				if (q && !strcmp(q + 1, "excl")) { ex = 1; *q = 0; }
				else if (q && !strcmp(q + 1, "console")) { con = 1; *q = 0; }
				else break;
			}
			for (i = 0; i < ndevname; i++)
				if (!strcmp(devname[i].name, n)) {
					DevEnt *e = &devent[devname[i].ent];
					snprintf(e->model, sizeof e->model, "%s", m);
					e->excl = ex;
					e->needcon = con;
				}
			continue;
		}
		if (sscanf(line, "%15s %u %u %u %u %63s", t, &u, &g, &ma, &mi, n) == 6 && (t[0] == 'b' || t[0] == 'c') &&
		    ndevent < NDEV && ndevname < NDEV) {
			mo = strtoul(t + 4, NULL, 8);
			last = ndevent++;
			devent[last] = (DevEnt){ t[0], mo, u, g, ma, mi, 100 + last, 1, "", 0, 0, 0 };
			snprintf(devname[ndevname].name, sizeof devname[0].name, "%s", n);
			devname[ndevname++].ent = last;
		}
	}
	fclose(fp);
}

int devtab_active(void)
{
	if (devtab_on < 0) devtab_load();
	return devtab_on;
}

/* the entry of a guest path /dev/NAME (with the table), -1 for none, -2 when the path is no /dev name */
int devlookup(const char *g0)
{
	int i;
	char abs[1500], norm[1500];
	const char *g = g0;
	/* a relative name after chdir("/dev") (ps goes to /dev and stats the names of the listing): gcwd/name */
	if (g0[0] && g0[0] != '/' && gcwd[0] && devtab_active()) {
		snprintf(abs, sizeof abs, "%s/%s", gcwd, g0);
		gcwd_normalize(norm, sizeof norm, abs);
		g = norm;
	}
	if (!devtab_active() || strncmp(g, "/dev/", 5) || !g[5] || strchr(g + 5, '/'))
		return -2;
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, g + 5)) return devname[i].ent;
	return -1;
}

int console_on(void)
{
	static int on = -1;
	if (on < 0) on = run_console();
	return on;
}

int console_ent(void)
{
	int i;
	if (!devtab_active()) return -1;
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, "console")) return devname[i].ent;
	return -1;
}

void dev_stat(int e, struct stat *st)
{
	DevEnt *d = &devent[e];
	memset(st, 0, sizeof *st);
	st->st_dev = DEVDEV;
	st->st_ino = d->ino;
	st->st_mode = (d->type == 'b' ? S_IFBLK : S_IFCHR) | d->mode;
	st->st_nlink = d->nlink;
	st->st_uid = d->uid;
	st->st_gid = d->gid;
	st->st_rdev = (d->major << 8) | d->minor;
}

/* the fd is a device: its entry, or -1 */
int stdcon[3] = { 1, 1, 1 };	/* fd 0, 1, 2 still are the console (Z8K_CONSOLE): closed, or made a file by dup2 or a new open, they are not */

int devfd(int fd)
{
	if (fd >= 0 && fd < 256 && devof[fd]) return devof[fd] - 1;
	if (fd >= 0 && fd <= 2 && stdcon[fd] && console_on()) return console_ent();
	return -1;
}

/* an fd that an open of /dev/... gave for the console model: a terminal reads the keyboard (host fd 0) and writes the
 * screen (host fd 1) on the same descriptor (fse opens /dev/tty O_RDWR); fds 0, 1, 2 keep their own host fds */
int conhost(int fd, int wr)
{
	if (fd > 2 && fd < 256 && devof[fd] && !strcmp(devent[devof[fd] - 1].model, "console")) return wr ? 1 : 0;
	return fd;
}

static void devfd_set(int fd, int e)
{
	if (fd >= 0 && fd < 256) { devof[fd] = e + 1; devproc[fd] = 0; }
}

/* close of a proc model's socket: end the stream and wait until the model has ended its side (its files are written).
 * macOS (XNU): a shutdown(SHUT_WR) sometimes does not wake the model blocked in its read (measured: lost wakeup, 4 of 8 test
 * processes in 15000 rounds hang, a close of the whole end never). So if the end of the stream does not come, this end is closed
 * (the descriptor stays, on /dev/null) and the model's process is waited for. */
static void devproc_end(int fd)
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

void devclose(int fd)
{
	if (fd < 0 || fd >= 256 || !devof[fd]) return;
	if (devproc[fd] && devpid[fd] == getpid()) devproc_end(fd);
	if (devent[devof[fd] - 1].opens > 0) devent[devof[fd] - 1].opens--;
	devof[fd] = 0;
	devproc[fd] = 0;
}

static void devexit(void)
{
	int fd;
	for (fd = 0; fd < 256; fd++)
		if (devproc[fd] && devpid[fd] == getpid()) devproc_end(fd);
}

/* open of a device entry: the host fd, or -errno */
/* the access mode of the host's open for the flags of a guest open: O_TRUNC (FTRUNC) of a read-only open needs write access */
int open_acc(int i)
{
	return (i & 3) == 0 && (i & 01000) ? O_RDWR : (i & 3);
}

int devopen(int e, int mode)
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
		if (!atex) { atexit(devexit); atex = 1; }
		devfd_set(fd, e);
		devproc[fd] = 1;
		devpid[fd] = getpid();
		d->opens++;
		return fd;
	} else
		return -ENXIO;
	devfd_set(fd, e);
	d->opens++;
	return fd;
}

/* the guest /dev as a directory: "." and ".." then every name with the inode of its entry */
int devdir(const char *path)
{
	char rp[PATH_MAX], want[PATH_MAX];
	if (!devtab_active() || !*root || !realpath(path, rp)) return 0;
	snprintf(want, sizeof want, "%s/dev", realroot());
	return !strcmp(rp, want);
}

/* the tty ioctls of the console: the settings are kept (the minimal terminal does not act on them yet) */
static uint8_t con_sgtty[6] = { 13, 13, '#', '@', 0, 010 | 020 };	/* B9600, erase #, kill @, ECHO|CRMOD */
static uint8_t con_tchars[6] = { 0177, 034, 021, 023, 004, 0377 };
static uint8_t con_termio[18] = { 0x05, 0x26, 0x00, 0x05, 0x00, 0xbd, 0x00, 0x3b, 0, 0177, 034, '#', '@', 004, 0, 0, 0, 0 };

/* Z8K_CONSOLE_STATE=FILE: the settings of the console live in FILE (sgtty, tchars, termio: 30 bytes), read before every
   get and written after every set, so that every process of the run (a fork is a host fork) and every later run with the
   same FILE sees what one of them set; without FILE (or before the first set) the settings are the model's above */
static const char *con_statefile(void)
{
	static int done;
	static char f[1100];
	static int on;
	if (!done) { done = 1; on = run_console_keep() && run_file("console", f, sizeof f); }	/* "console keep" */
	return on ? f : NULL;
}

static void con_load(void)
{
	const char *f = con_statefile();
	uint8_t b[30];
	FILE *fp;
	if (!f || !(fp = fopen(f, "rb"))) return;
	if (fread(b, 1, 30, fp) == 30) {
		memcpy(con_sgtty, b, 6);
		memcpy(con_tchars, b + 6, 6);
		memcpy(con_termio, b + 12, 18);
	}
	fclose(fp);
}

static void con_save(void)
{
	const char *f = con_statefile();
	char tmp[1100];
	FILE *fp;
	if (!f) return;
	snprintf(tmp, sizeof tmp, "%s.%d", f, (int)getpid());	/* written whole and renamed: a reader never sees half of it */
	if (!(fp = fopen(tmp, "wb"))) return;
	fwrite(con_sgtty, 1, 6, fp);
	fwrite(con_tchars, 1, 6, fp);
	fwrite(con_termio, 1, 18, fp);
	fclose(fp);
	rename(tmp, f);
}

/* the blocks of 512 bytes of a floppy by its format (src/uts/dev/fd.c fdblocks: the upper 4 bits of the minor) */
static const int fdblocks[16] = { 0, 500, 640, 320, 800, 1280, 1440, 1600, 720, 360, 720 };

int devioctl(Z8K *c, int fd, unsigned cmd, Ad p)
{
	int e = devfd(fd);
	if (e >= 0 && devent[e].major == 1) {	/* the floppy driver (fd.c fdioctl): SHOWFD, else EINVAL */
		int b = fdblocks[(devent[e].minor >> 4) & 15];
		if (cmd != (('f' << 8) | 0) || !b) return -EINVAL;
		gputw(c, p, b);
		return 0;
	}
	if (e < 0 || e != console_ent())
		return -ENOTTY;
	con_load();
	switch (cmd) {
	case ('t' << 8) | 8: gwrite(c, p, con_sgtty, 6); return 0;			/* TIOCGETP */
	case ('t' << 8) | 9: case ('t' << 8) | 10: gread(c, p, con_sgtty, 6); con_save(); return 0;	/* TIOCSETP, TIOCSETN */
	case ('t' << 8) | 18: gwrite(c, p, con_tchars, 6); return 0;			/* TIOCGETC */
	case ('t' << 8) | 17: gread(c, p, con_tchars, 6); con_save(); return 0;	/* TIOCSETC */
	case ('t' << 8) | 16: case ('t' << 8) | 2: return 0;				/* TIOCFLUSH, TIOCHPCL */
	case ('T' << 8) | 1: gwrite(c, p, con_termio, 18); return 0;			/* TCGETA */
	case ('T' << 8) | 2: case ('T' << 8) | 3: case ('T' << 8) | 4: gread(c, p, con_termio, 18); con_save(); return 0;	/* TCSETA, TCSETAW, TCSETAF */
	case ('T' << 8) | 5: case ('T' << 8) | 6: case ('T' << 8) | 7: return 0;	/* TCSBRK, TCXONC, TCFLSH */
	}
	return -EINVAL;
}

/* fd was opened on path: when it is a directory, build its WEGA image, "." and ".." first */
