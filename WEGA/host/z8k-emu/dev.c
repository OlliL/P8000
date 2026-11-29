/* dev.c - the devices of the guest, layers 1 and 2 of increment 162 (dev.h): the table of the machine, the special files,
 * the machine's /dev (devfs), the device fds, open, close and ioctl through the switch (devsw.c) */
#include "wega.h"

static void devtab_load(void);

DevEnt devent[NDEV];
DevName devname[NDEV];
int ndevent, ndevname, devtab_on = -1;
int devof[256];			/* per fd: 1 + the device of a device fd, 0 */
static struct stat devst[256];	/* per device fd: the stat of its special file as the guest sees it (fstat) */

/* the line s of the table (devtab.wega): an entry, or "l NAME" another name of the entry before it */
static void devtab_line(const char *s, int *last)
{
	char t[16], n[64];
	unsigned mo, u, g, ma, mi;
	if (s[0] == '#' || s[0] == '\n') return;
	if (s[0] == 'l' && s[1] == ' ' && sscanf(s, "l %63s", n) == 1) {
		if (*last >= 0 && ndevname < NDEV) {
			snprintf(devname[ndevname].name, sizeof devname[0].name, "%s", n);
			devname[ndevname++].ent = *last;
			devent[*last].nlink++;
		}
		return;
	}
	if (sscanf(s, "%15s %u %u %u %u %63s", t, &u, &g, &ma, &mi, n) == 6 && (t[0] == 'b' || t[0] == 'c') &&
	    ndevent < NDEV && ndevname < NDEV) {
		mo = strtoul(t + 4, NULL, 8);
		*last = ndevent++;
		devent[*last] = (DevEnt){ t[0], mo, u, g, ma, mi, 100 + *last, 1, "", 0, 0, 0 };
		snprintf(devname[ndevname].name, sizeof devname[0].name, "%s", n);
		devname[ndevname++].ent = *last;
	}
}

/* the backend of a device line of the machine: "BACKEND [excl] [console]" to the device of the name */
static void devtab_backend(const char *name, const char *back)
{
	char m[sizeof devent[0].model], *q;
	int ex = 0, con = 0, i;
	snprintf(m, sizeof m, "%s", back);
	for (;;) {	/* the options at the end */
		q = strrchr(m, ' ');
		if (q && !strcmp(q + 1, "excl")) { ex = 1; *q = 0; }
		else if (q && !strcmp(q + 1, "console")) { con = 1; *q = 0; }
		else break;
	}
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, name)) {
			DevEnt *e = &devent[devname[i].ent];
			snprintf(e->model, sizeof e->model, "%s", m);
			e->excl = ex;
			e->needcon = con;
		}
}

/* the /dev of the machine: WEGA's table (devent, devname) and the backends of the device lines; with the console of the
   machine the console (sio 1) and /dev/tty (sy) are it */
static void devtab_load(void)
{
	const char *p, *name, *back;
	char line[200];
	int i, last = -1;

	if (devtab_on >= 0) return;
	devtab_on = 0;
	if (!run_active()) return;
	devtab_on = 1;
	for (p = devtab_wega; *p; ) {
		size_t k = strcspn(p, "\n");
		snprintf(line, sizeof line, "%.*s\n", (int)(k < sizeof line - 2 ? k : sizeof line - 2), p);
		devtab_line(line, &last);
		p += k + (p[k] == '\n');
	}
	for (i = 0; run_device(i, &name, &back); i++) devtab_backend(name, back);
	if (run_console())
		for (i = 0; i < ndevent; i++)
			if (devent[i].type == 'c' && !devent[i].model[0] &&
			    ((devent[i].major == 8 && devent[i].minor == 1) || devent[i].major == 7))
				snprintf(devent[i].model, sizeof devent[i].model, "console");
}

int devtab_active(void)
{
	if (devtab_on < 0) devtab_load();
	return devtab_on;
}

/* a device of numbers the table does not have (a special file made by mknod): the switch takes it by its major, as the
   kernel does, without a model and without a name of /dev */
int dev_add(char type, unsigned major, unsigned minor)
{
	DevEnt *d;
	devtab_load();
	if (ndevent >= NDEV) return -1;
	d = &devent[ndevent];
	memset(d, 0, sizeof *d);
	d->type = type;
	d->major = major;
	d->minor = minor;
	return ndevent++;
}

int dev_find(char type, unsigned major, unsigned minor)
{
	int i;
	if (!devtab_active()) return -1;
	for (i = 0; i < ndevent; i++)
		if (devent[i].type == type && devent[i].major == major && devent[i].minor == minor) return i;
	return -1;
}

/* ---------------------------------------------------------------- special files */

#define SPEC_HEAD "#z8k-emu special file "	/* 22 characters, then "c 006 001" and a newline: SPEC_LEN */

int spec_get(const char *hp, const struct stat *st, Spec *s)
{
	char b[SPEC_LEN];
	int fd, n;
	if (!S_ISREG(st->st_mode) || st->st_size != SPEC_LEN) return 0;
	if ((fd = open(hp, O_RDONLY)) < 0) return 0;
	n = read(fd, b, SPEC_LEN);
	close(fd);
	if (n != SPEC_LEN || memcmp(b, SPEC_HEAD, 22) || (b[22] != 'b' && b[22] != 'c') || b[23] != ' ' || b[27] != ' ' ||
	    b[31] != '\n')
		return 0;
	for (n = 24; n < 31; n++)
		if (n != 27 && (b[n] < '0' || b[n] > '9')) return 0;
	s->type = b[22];
	s->major = (b[24] - '0') * 100 + (b[25] - '0') * 10 + (b[26] - '0');
	s->minor = (b[28] - '0') * 100 + (b[29] - '0') * 10 + (b[30] - '0');
	return s->major < 256 && s->minor < 256;
}

int spec_put(const char *hp, char type, unsigned major, unsigned minor, unsigned mode)
{
	char b[SPEC_LEN + 1];
	int fd, n;
	snprintf(b, sizeof b, SPEC_HEAD "%c %03u %03u\n", type, major & 255, minor & 255);
	if ((fd = open(hp, O_WRONLY | O_CREAT | O_EXCL, mode & 07777)) < 0) return -errno;	/* the guest's umask applies */
	n = write(fd, b, SPEC_LEN);
	close(fd);
	if (n != SPEC_LEN) { unlink(hp); return -EIO; }
	return 0;
}

int spec_stat(const char *hp, struct stat *st)
{
	Spec s;
	int u, g;
	if (!hp || !spec_get(hp, st, &s)) return 0;
	st->st_mode = (s.type == 'b' ? S_IFBLK : S_IFCHR) | (st->st_mode & 07777);
	st->st_rdev = (s.major << 8) | s.minor;
	st->st_size = 0;
	st->st_ctime = st->st_mtime;	/* the times are those the file was given (devfs: 0); the host's change time is not the guest's */
	if (owners_find(st, &u, &g)) { st->st_uid = u; st->st_gid = g; }
	st->st_dev = mnt_dev(hp);	/* the device of the file system it lies on (the machine's /dev: the root's) */
	return 1;
}

/* ---------------------------------------------------------------- the machine's /dev */

static char devfs[1100];
static int devfs_state = -1;		/* -1 not looked at, 0 none (the host's /dev), 1 made */

static void devfs_own(const char *p, unsigned u, unsigned g)	/* the owner of a name of devfs in the owners of the machine */
{
	char of[1100], l[100];
	struct stat st;
	int fd, n;
	if (!run_file("owners", of, sizeof of) || stat(p, &st) < 0) return;
	n = snprintf(l, sizeof l, "%lu %lu %u %u\n", (unsigned long)st.st_dev, (unsigned long)st.st_ino, u, g);
	if ((fd = open(of, O_WRONLY | O_APPEND | O_CREAT, 0644)) >= 0) {
		if (write(fd, l, n) < 0) {}
		close(fd);
	}
}

static int devfs_make(void)	/* made once per run, by the first process that needs it; the others wait for it */
{
	char mf[1100], tmp[1200], p[1300], first[NDEV][64];	/* the names: at most 63 characters (DevName) */
	struct stat st;
	struct utimbuf ut = { 0, 0 };
	int lk = -1, i, rc = -1;
	if (stat(devfs, &st) == 0) return 0;
	if (run_file("machine", mf, sizeof mf) && (lk = open(mf, O_RDONLY)) >= 0) flock(lk, LOCK_EX);
	if (stat(devfs, &st) == 0) { rc = 0; goto out; }
	snprintf(tmp, sizeof tmp, "%s.%d", devfs, (int)getpid());
	if (mkdir(tmp, 0755) < 0) goto out;
	chmod(tmp, 0755);
	for (i = 0; i < ndevent; i++) first[i][0] = 0;
	for (i = 0; i < ndevname; i++) {
		DevEnt *d = &devent[devname[i].ent];
		snprintf(p, sizeof p, "%s/%.63s", tmp, devname[i].name);
		if (first[devname[i].ent][0]) {	/* a further name of the device: a link */
			char f[1300];
			snprintf(f, sizeof f, "%s/%.63s", tmp, first[devname[i].ent]);
			if (link(f, p) < 0) goto out;
			continue;
		}
		if (spec_put(p, d->type, d->major, d->minor, d->mode) < 0) goto out;
		chmod(p, d->mode & 07777);	/* the mode of the table, not reduced by the umask */
		utime(p, &ut);
		devfs_own(p, d->uid, d->gid);
		snprintf(first[devname[i].ent], sizeof first[0], "%.63s", devname[i].name);
	}
	devfs_own(tmp, 0, 0);
	utime(tmp, &ut);
	if (rename(tmp, devfs) < 0) goto out;
	rc = 0;
out:
	if (lk >= 0) { flock(lk, LOCK_UN); close(lk); }
	return rc;
}

/* the place of a name in the machine's /dev: its line in the table (the order of WEGA's /dev, as ttyname finds a link
   of the console: console before tty1), a name made by the guest after them (-1 for the caller to order by itself) */
int devfs_rank(const char *name)
{
	int i;
	devtab_load();
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, name)) return i;
	return -1;
}

const char *devfs_dir(void)
{
	if (devfs_state < 0) {
		devfs_state = 0;
		if (devtab_active() && run_file("devfs", devfs, sizeof devfs) && devfs_make() == 0) devfs_state = 1;
	}
	return devfs_state ? devfs : NULL;
}

/* ---------------------------------------------------------------- the console of the machine */

int console_on(void)
{
	static int on = -1;
	if (on < 0) on = run_console();
	return on;
}

int dev_named(const char *name)	/* the device of a name of the machine's /dev, -1 */
{
	int i;
	devtab_load();
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, name)) return devname[i].ent;
	return -1;
}

int console_ent(void)
{
	int i;
	if (!devtab_active()) return -1;
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, "console")) return devname[i].ent;
	return -1;
}

static int console_stat(struct stat *st)	/* the stat of the console's special file */
{
	char p[1300];
	const char *d = devfs_dir();
	int i;
	if (!d) return -1;
	for (i = 0; i < ndevname; i++)
		if (!strcmp(devname[i].name, "console")) break;
	if (i == ndevname) return -1;
	snprintf(p, sizeof p, "%s/console", d);
	if (stat(p, st) < 0) return -1;
	spec_stat(p, st);
	return 0;
}

/* ---------------------------------------------------------------- the device fds */

int stdcon[3] = { 1, 1, 1 };	/* fd 0, 1, 2 still are the console (the machine's console): closed, or made a file by dup2 or a new open, they are not */

int devfd(int fd)	/* the device of fd, or -1 */
{
	if (fd >= 0 && fd < 256 && devof[fd]) return devof[fd] - 1;
	if (fd >= 0 && fd <= 2 && stdcon[fd] && console_on()) return console_ent();
	return -1;
}

int dev_fstat(int fd, struct stat *st)	/* 1: fd is a device, st its stat */
{
	if (fd >= 0 && fd < 256 && devof[fd]) { *st = devst[fd]; return 1; }
	if (fd >= 0 && fd <= 2 && stdcon[fd] && console_on() && console_ent() >= 0) return console_stat(st) == 0;
	return 0;
}

/* an fd that an open of /dev/... gave for the console model: a terminal reads the keyboard (host fd 0) and writes the
 * screen (host fd 1) on the same descriptor (fse opens /dev/tty O_RDWR); fds 0, 1, 2 keep their own host fds */
int conhost(int fd, int wr)
{
	if (fd > 2 && fd < 256 && devof[fd] && !strcmp(devent[devof[fd] - 1].model, "console")) return wr ? 1 : 0;
	return fd;
}

void dev_dup(int from, int to)	/* to is a copy of the device fd from (dup, dup2) */
{
	if (to < 0 || to >= 256 || from < 0 || from >= 256) return;
	devof[to] = devof[from];
	devst[to] = devst[from];
	backend_dup(from, to);
}

void dev_setcon(int fd)	/* fd is a copy of fd 0, 1, 2 as the console */
{
	if (fd < 0 || fd >= 256 || console_ent() < 0) return;
	devof[fd] = console_ent() + 1;
	if (console_stat(&devst[fd]) < 0) memset(&devst[fd], 0, sizeof devst[fd]);
	backend_dup(0, fd);
}

static const Driver *dev_driver(int e)
{
	const Driver *const *sw = devent[e].type == 'b' ? bdevsw : cdevsw;
	return devent[e].major < 16 ? sw[devent[e].major] : NULL;
}

int dev_rw(int fd, int wr, uint8_t *buf, int n)
{
	const Driver *dv;
	int e = fd >= 0 && fd < 256 && devof[fd] ? devof[fd] - 1 : -1;
	if (e < 0 || !(dv = dev_driver(e)) || !dv->rw) return -2;
	return dv->rw(e, fd, wr, buf, n);
}

int dev_open_file(const char *hp, int mode)
{
	struct stat st;
	const Driver *dv;
	Spec s;
	int e, fd;
	if (stat(hp, &st) < 0 || !spec_get(hp, &st, &s)) return -2;
	if ((e = dev_find(s.type, s.major, s.minor)) < 0) e = dev_add(s.type, s.major, s.minor);
	if (e < 0 || !(dv = dev_driver(e))) return -ENXIO;
	if ((fd = dv->open(e, mode)) < 0) return fd;
	if (fd < 256) {
		devof[fd] = e + 1;
		devst[fd] = st;
		spec_stat(hp, &devst[fd]);
	}
	return fd;
}

/* the device of a guest path (mount, umount): >= 0, -ENOENT (no such name), -ENOTBLK (no block special file) */
int dev_of_path(const char *gp)
{
	char hb[1100];
	const char *hp = hostpath(gp, hb, sizeof hb);
	struct stat st;
	Spec s;
	int e;
	if (stat(hp, &st) < 0) return -ENOENT;
	if (!spec_get(hp, &st, &s) || s.type != 'b') return -ENOTBLK;
	if ((e = dev_find(s.type, s.major, s.minor)) < 0) return -ENXIO;
	return e;
}

void devclose(int fd)
{
	int e;
	const Driver *dv;
	if (fd < 0 || fd >= 256 || !devof[fd]) return;
	e = devof[fd] - 1;
	if ((dv = dev_driver(e)) != NULL) dv->close(e, fd);
	devof[fd] = 0;
}

/* the access mode of the host's open for the flags of a guest open: O_TRUNC (FTRUNC) of a read-only open needs write access */
int open_acc(int i)
{
	return (i & 3) == 0 && (i & 01000) ? O_RDWR : (i & 3);
}

int devioctl(Z8K *c, int fd, unsigned cmd, Ad p)
{
	int e = devfd(fd);
	const Driver *dv;
	if (e < 0 || !(dv = dev_driver(e))) return -ENOTTY;
	return dv->ioctl(c, e, fd, cmd, p);
}
