/* sys.c - the system call entry: guest memory access, arguments, results, the table of the calls (split from wega.c, increment 162 step 0a) */
#include "wega.h"

static uint8_t *dblk(Z8K *c, unsigned seg);
static uint32_t a_long(Args *a);
static int sc_long(Z8K *c, uint32_t v);
static int sc_res(Z8K *c, long v);
static int sys_call_impl(Z8K *c, unsigned n);
static void sc_trace_open(const char *gp, const char *hp);

/* ---------------------------------------------------------------- memory */

static uint8_t *dblk(Z8K *c, unsigned seg) { return z8k_block(c, 1, seg); }

void gread(Z8K *c, Ad a, void *dst, size_t n)
{
	uint8_t *d = dst, *m = dblk(c, a.seg);
	while (n--) { *d++ = m[a.off]; a.off++; }
}
void gwrite(Z8K *c, Ad a, const void *src, size_t n)
{
	const uint8_t *s = src;
	uint8_t *m = dblk(c, a.seg);
	while (n--) { m[a.off] = *s++; a.off++; }
}
uint16_t gw(Z8K *c, Ad a) { uint8_t b[2]; gread(c, a, b, 2); return (b[0] << 8) | b[1]; }
void gputw(Z8K *c, Ad a, uint16_t v) { uint8_t b[2] = { v >> 8, v }; gwrite(c, a, b, 2); }
void gputl(Z8K *c, Ad a, uint32_t v) { gputw(c, a, v >> 16); a.off += 2; gputw(c, a, v); }

int gstr(Z8K *c, Ad a, char *buf, size_t max)
{
	size_t i = 0;
	uint8_t *m = dblk(c, a.seg);
	for (;;) {
		char ch = m[a.off++];
		if (i + 1 < max) buf[i++] = ch;
		if (!ch) break;
	}
	buf[i < max ? i : max - 1] = 0;
	return i;
}

/* ---------------------------------------------------------------- syscalls */

uint16_t a_int(Args *a) { return a->c->r[a->i++]; }
static uint32_t a_long(Args *a) { uint32_t h = a->c->r[a->i++]; return (h << 16) | a->c->r[a->i++]; }
Ad a_ptr(Args *a)
{
	Ad p;
	if (a->c->segmode) { p.seg = (a->c->r[a->i] >> 8) & 0x7F; p.off = a->c->r[a->i + 1]; a->i += 2; }
	else { p.seg = 0; p.off = a->c->r[a->i++]; }
	return p;
}

int sc_ok(Z8K *c, uint32_t v) { c->r[4] = v; c->fl &= ~F_C; return 0; }
int sc_ok2(Z8K *c, uint16_t a, uint16_t b) { c->r[4] = a; c->r[5] = b; c->fl &= ~F_C; return 0; }
static int sc_long(Z8K *c, uint32_t v) { c->r[4] = v >> 16; c->r[5] = v; c->fl &= ~F_C; return 0; }
int sc_err(Z8K *c, int e) { c->r[4] = e; c->r[5] = 0; c->fl |= F_C; return 0; }
static int sc_res(Z8K *c, long v) { return v < 0 ? sc_err(c, errno) : sc_ok(c, v); }

/* Z8K_TMPLOG=FILE: one line per event, appended with one write (parallel processes): the pids the guest sees, its
   programs and what it does below /tmp, to find clashes of temporary files between parallel guest processes */
void tmplog(const char *fmt, ...)
{
	static int fd = -2;
	char line[1400];
	struct timespec ts;
	va_list ap;
	int n;

	if (fd == -2) {
		const char *f = getenv("Z8K_TMPLOG");
		fd = f ? open(f, O_WRONLY | O_CREAT | O_APPEND, 0644) : -1;
		if (fd >= 0) {	/* the guest's descriptor numbers are the host's: this one must not take a low number (csh counts on 3, 4, ...) */
			int hi = fcntl(fd, F_DUPFD_CLOEXEC, 500);
			close(fd);
			fd = hi;
		}
	}
	if (fd < 0)
		return;
	clock_gettime(CLOCK_REALTIME, &ts);
	n = snprintf(line, sizeof line, "%ld.%06ld %d ", (long)ts.tv_sec, ts.tv_nsec / 1000, (int)getpid());
	va_start(ap, fmt);
	n += vsnprintf(line + n, sizeof line - n - 1, fmt, ap);
	va_end(ap);
	if (n > (int)sizeof line - 2)
		n = sizeof line - 2;
	line[n++] = '\n';
	if (write(fd, line, n) < 0)
		return;
}

static int sys_call_impl(Z8K *c, unsigned n)
{
	Args a = { c, 0 };
	char gp[1024], hb[1100], gp2[1024], hb2[1100], hbw[1100];	/* hbw: a name of ROOT moved into the layer (layer_cow) */
	const char *hp;
	Ad p, p2;
	int i, j, k;
	Dir *d;
	static unsigned char buf[65536];

	if (um_on && (k = um_call(c, n)) != -2)
		return k;
	switch (n) {
	case 0: {	/* sysiret: the return of a signal handler (machdep.c) */
		Ad sp;
		sp.seg = c->segmode ? (c->r[14] >> 8) & 0x7F : 0;
		sp.off = c->r[15];
		i = gw(c, sp);
		sp.off += 2; c->pc = gw(c, sp);
		sp.off += 2; c->fl = gw(c, sp) & 0xFC;
		if (c->segmode) c->pcseg = (i >> 8) & 0x7F;
		c->r[15] += 6;
		return 0; }
	case 1:		/* exit */
		i = a_int(&a);
		tmplog("exit %d", i & 0xFF);
		ktab_exit();
		exit(i & 0xFF);
	case 2: {	/* fork */
		int ng = 0;
		pid_t pid;
		if (piddir()) { gpid(getpid()); ng = pid_child(my_g, ++fork_k); }	/* the parent has its number, then the child's */
		pid = fork();
		if (pid < 0) return sc_err(c, errno);
		if (pid == 0) {	/* the child: nothing pending (a new process) */
			if (ng) { my_g = ng; fork_k = 0; pid_set(getpid(), ng); }
			run_alive_pid();	/* the lock on DIR/alive is inherited: the run waits for this process too */
			ktab_fork();	/* an entry of its own in the process table of the machine */
			for (i = 1; i < 20; i++) sig_pend[i] = 0;
			sig_any = 0;
			memset(kids, 0, sizeof kids);
			return sc_ok(c, gpid(getppid())); }	/* child runs the following jr */
		c->pc += 2;						/* parent skips it */
		if (ng) { pid_set(pid, ng); pidlog("fork %d by %d", ng, gpid(getpid())); }
		kidadd(pid);
		tmplog("fork child %d guest %u", (int)pid, (unsigned)gpid(pid));
		return sc_ok(c, ng ? ng : gpid(pid)); }
	case 3:		/* read */
		i = a_int(&a); p = a_ptr(&a); j = a_int(&a);
		if (j > (int)sizeof buf) j = sizeof buf;
		if ((d = dirof(i)) != NULL) {	/* a directory: from its WEGA image */
			k = d->len - d->pos < j ? d->len - d->pos : j;
			if (k < 0) k = 0;
			memcpy(buf, d->buf + d->pos, k);
			d->pos += k;
		} else {
			k = dev_rw(i, 0, buf, j);	/* a device whose driver reads itself (md) */
			if (k == -2) k = read(conhost(i, 0), buf, j);
			else if (k < 0) { errno = -k; k = -1; }
		}
		if (k < 0) return sc_err(c, errno);
		gwrite(c, p, buf, k);
		return sc_ok(c, k);
	case 4:		/* write */
		i = a_int(&a); p = a_ptr(&a); j = a_int(&a);
		if (j > (int)sizeof buf) j = sizeof buf;
		gread(c, p, buf, j);
		k = dev_rw(i, 1, buf, j);
		if (k == -2) k = write(conhost(i, 1), buf, j);
		else if (k < 0) { errno = -k; k = -1; }
		return sc_res(c, k);
	case 5:		/* open */
		p = a_ptr(&a); i = a_int(&a);
		gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		sc_trace_open(gp, hp);
		if ((k = dev_open_file(hp, i)) != -2)	/* a special file: its device through the switch */
			return k < 0 ? sc_err(c, -k) : sc_ok(c, k);
		if (((i & 3) != 0 || (i & 01400)) && !(hp = layer_cow(hp, hbw, sizeof hbw, LAYER_MOD)))	/* writing: the layer, not ROOT */
			return sc_err(c, errno);
		if (i & 0400) {		/* FCREAT, FEXCL, FTRUNC of the kernel's open (sys2.c copen); the mode is the third argument */
			int cm = a_int(&a);
			k = open(hp, open_acc(i) | O_CREAT | ((i & 02000) ? O_EXCL : 0) | ((i & 01000) ? O_TRUNC : 0), cm & 0777);
		} else
			k = open(hp, open_acc(i) | ((i & 01000) ? O_TRUNC : 0));
		if (istmp(gp)) tmplog("open %s mode %d -> %d", gp, i & 3, k < 0 ? -errno : k);
		if (k < 0) return sc_err(c, errno);
		dirload(k, hp);
		return sc_ok(c, k);
	case 8:		/* creat */
		p = a_ptr(&a); i = a_int(&a);
		gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if ((k = dev_open_file(hp, 1)) != -2)	/* a special file: its device opened for writing */
			return k < 0 ? sc_err(c, -k) : sc_ok(c, k);
		if (!(hp = layer_cow(hp, hbw, sizeof hbw, LAYER_MOD)))
			return sc_err(c, errno);
		k = open(hp, O_WRONLY | O_CREAT | O_TRUNC, i & 07777);
		tmplog("creat %s -> %d", gp, k < 0 ? -errno : k);
		return sc_res(c, k);
	case 6: {	/* close */
		Dir **dp;
		i = a_int(&a);
		for (dp = &dirs; *dp; dp = &(*dp)->next)
			if ((*dp)->fd == i) {
				d = *dp;
				*dp = d->next;
				free(d->buf);
				free(d);
				break;
			}
		devclose(i);
		if (i >= 0 && i <= 2) stdcon[i] = 0;
		return sc_res(c, close(i)); }
	case 7: {	/* wait */
		int st; pid_t pid;
		ktab_wait(1);
		pid = wait(&st);
		ktab_wait(0);
		if (pid < 0) return sc_err(c, errno);
		kiddel(pid);
		return sc_ok2(c, gpid(pid), wstat(st) & 0xFFFF); }
	case 9:		/* link */
		p = a_ptr(&a); p2 = a_ptr(&a);
		gstr(c, p, gp, sizeof gp); gstr(c, p2, gp2, sizeof gp2);
		{
			const char *h1 = hostpath(gp, hb, sizeof hb), *h2 = hostpath(gp2, hb2, sizeof hb2);
			struct stat sd;
			int r;
			char hb1w[1100];
			if (lstat(h1, &sd) < 0 || !S_ISDIR(sd.st_mode)) {	/* a file: its copy in the layer gets the new name there */
				if (!(h1 = layer_cow(h1, hb1w, sizeof hb1w, LAYER_MOD)) || !(h2 = layer_cow(h2, hbw, sizeof hbw, LAYER_NEW)))
					return sc_err(c, errno);
			} else if (lstat(h2, &sd) < 0 && errno == ENOENT && layer_isroot(h1))
				return sc_err(c, EPERM);	/* the rename below of a directory of ROOT under a layer: the tree stays as it is */
			/* a link to a directory (mv dir1 dir2 as root: link, then unlink of the old name): the host cannot link a
			   directory, it is renamed, and the unlink of the old name that follows is taken as done (dirmoved) */
			if (lstat(h1, &sd) == 0 && S_ISDIR(sd.st_mode) && lstat(h2, &sd) < 0 && errno == ENOENT) {
				if (rename(h1, h2) < 0)
					return sc_err(c, errno);
				snprintf(dirmoved, sizeof dirmoved, "%s", h1);
				return sc_ok(c, 0);
			}
			r = link(h1, h2);
			if (istmp(gp) || istmp(gp2)) tmplog("link %s %s -> %d", gp, gp2, r < 0 ? -errno : 0);
#ifdef __APPLE__
			/* macOS refuses a link to a directory (EPERM) before it finds the name taken */
			if (r < 0 && (errno == EEXIST || errno == EPERM)) {
#else
			if (r < 0 && errno == EEXIST) {
#endif
				struct stat s1, s2;
				/* Linux mkdir has already created the WEGA mkdir "."/".." links. */
				if (stat(h1, &s1) == 0 && stat(h2, &s2) == 0 &&
				    S_ISDIR(s1.st_mode) && s1.st_dev == s2.st_dev && s1.st_ino == s2.st_ino)
					return sc_ok(c, 0);
			}
			return sc_res(c, r);
		}
	case 10:	/* unlink */
		p = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		{
			struct stat st;
			const char *base = strrchr(hp, '/');
			base = base ? base + 1 : hp;
			if (*dirmoved && !strcmp(hp, dirmoved)) {	/* the old name of a directory link (case 9) */
				*dirmoved = 0;
				return sc_ok(c, 0);
			}
			if (lstat(hp, &st) == 0 && S_ISDIR(st.st_mode) && (!strcmp(base, ".") || !strcmp(base, "..")))
				return sc_ok(c, 0);	/* WEGA rmdir unlinks dir/.. and dir/. first; the host removes them with the directory */
			if ((k = layer_remove(hp)) != 0)	/* a name of ROOT under a layer: hidden, not removed */
				return k < 0 ? sc_err(c, errno) : sc_ok(c, 0);
			if (lstat(hp, &st) == 0 && S_ISDIR(st.st_mode)) {
				k = rmdir(hp);
				if (k == 0) layer_whiteout(hp);
				return sc_res(c, k);
			}
			k = unlink(hp);
			tmplog("unlink %s -> %d", gp, k < 0 ? -errno : 0);
			if (k == 0) layer_whiteout(hp);
			return sc_res(c, k);
		}
	case 11: {	/* exec */
		Ad pa, pv;
		pa = a_ptr(&a); pv = a_ptr(&a);
		return do_exec(c, pa, pv, 0, pv); }
	case 59: {	/* exece */
		Ad pa, pv, pe;
		pa = a_ptr(&a); pv = a_ptr(&a); pe = a_ptr(&a);
		return do_exec(c, pa, pv, 1, pe); }
	case 12: {	/* chdir */
		int r;
		p = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		r = chdir(hostpath(gp, hb, sizeof hb));
		if (r == 0 && ((getenv("Z8K_OVERLAY") && *getenv("Z8K_OVERLAY")) || devtab_active())) {	/* the guest's idea of the directory (see gcwd) */
			char abs[sizeof gcwd + sizeof gp];
			if (gp[0] == '/') gcwd_normalize(gcwd, sizeof gcwd, gp);
			else if (gcwd[0]) { snprintf(abs, sizeof abs, "%s/%s", gcwd, gp); gcwd_normalize(gcwd, sizeof gcwd, abs); }
		}
		return sc_res(c, r); }
	case 13: {	/* time; "time SECONDS" of the machine fixes it (reproducible builds: ver.c is made by chkout from $D$) */
		long ft;
		return sc_long(c, run_time(&ft) ? ft : (long)time(NULL)); }
	case 35: {	/* ftime(tp): struct timeb (seconds, milliseconds, Timezone, Dstflag) as the kernel of WEGA: -60, 0 (conf/wpar.c) */
		long ft; struct timespec ts; uint8_t b[10] = { 0 };
		p = a_ptr(&a);
		clock_gettime(CLOCK_REALTIME, &ts);
		if (run_time(&ft)) { ts.tv_sec = ft; ts.tv_nsec = 0; }
		i = (int)(ts.tv_nsec / 1000000);
		for (j = 0; j < 4; j++) b[j] = (uint8_t)(ts.tv_sec >> (24 - 8 * j));
		b[4] = (uint8_t)(i >> 8); b[5] = (uint8_t)i;
		b[6] = (uint8_t)(-60 >> 8); b[7] = (uint8_t)-60;
		gwrite(c, p, b, sizeof b);
		return sc_ok(c, 0); }
	case 14:	/* mknod (mkdir uses this for directories); a device: a special file (dev.c), the number j = major << 8 | minor */
		p = a_ptr(&a); i = a_int(&a); j = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if (!(hp = layer_cow(hp, hbw, sizeof hbw, LAYER_NEW)))
			return sc_err(c, errno);
		if ((i & S_IFMT) == S_IFDIR) return sc_res(c, mkdir(hp, i & 07777));
		if ((i & S_IFMT) == S_IFBLK || (i & S_IFMT) == S_IFCHR) {
			k = spec_put(hp, (i & S_IFMT) == S_IFBLK ? 'b' : 'c', (j >> 8) & 255, j & 255, i & 07777);
			return k < 0 ? sc_err(c, -k) : sc_ok(c, 0);
		}
		return sc_res(c, mknod(hp, i, j));
	case 15:	/* chmod */
		p = a_ptr(&a); i = a_int(&a); gstr(c, p, gp, sizeof gp);
		if (!(hp = layer_cow(hostpath(gp, hb, sizeof hb), hbw, sizeof hbw, LAYER_MOD)))
			return sc_err(c, errno);
		return sc_res(c, chmod(hp, i & 07777));
	case 16:	/* chown: ignored */
		return sc_ok(c, 0);
	case 17:	/* break */
		if (c->segmode) {
			/* argument is a segmented address (seg word, offset); a zero
			 * segment word asks for the main data segment (see break.c) */
			uint16_t sw = a_int(&a), off = a_int(&a);
			if (!(sw & 0x8000) && sw == 0) return sc_ok2(c, mainseg << 8, segsz[mainseg]);
			{
				unsigned sno = (sw >> 8) & 0x7F, ncl = (off + 255) >> 8;
				if (!segused[sno]) return sc_err(c, ENOMEM);
				if (ncl * 256 > segsz[sno]) segsz[sno] = ncl * 256;
				return sc_ok(c, 0);
			}
		}
		i = a_int(&a);
		/* as the kernel: the data must end below the 256-byte click the stack occupies */
		if (i != 0 && (uint16_t)i > (c->r[15] & 0xFF00)) return sc_err(c, ENOMEM);
		if (i != 0) brkend = (uint16_t)i;
		return sc_ok(c, 0);
	case 18:	/* stat */
		{ struct stat st; p = a_ptr(&a); p2 = a_ptr(&a);
		  gstr(c, p, gp, sizeof gp);
		  hp = hostpath(gp, hb, sizeof hb);
		  if (stat(hp, &st) < 0) return sc_err(c, errno);
		  if (S_ISDIR(st.st_mode)) st.st_size = dirlen(hp);
		  spec_stat(hp, &st);	/* before rootfix: the owners are found by the host's st_dev */
		  rootfix(hp, &st);
		  put_stat(c, p2, &st); return sc_ok(c, 0); }
	case 28:	/* fstat */
		{ struct stat st; i = a_int(&a); p = a_ptr(&a);
		  if (dev_fstat(i, &st)) { put_stat(c, p, &st); return sc_ok(c, 0); }
		  if (fstat(i, &st) < 0) return sc_err(c, errno);
		  if (S_ISDIR(st.st_mode) && (d = dirof(i)) != NULL) st.st_size = d->len;
		  rootfix(fdpath(i, hb, sizeof hb), &st);
		  put_stat(c, p, &st); return sc_ok(c, 0); }
	case 19: {	/* lseek */
		int fd = a_int(&a); int32_t off = a_long(&a); int wh = a_int(&a);
		off_t r;
		if ((d = dirof(fd)) != NULL) {	/* a directory: the position in its WEGA image */
			r = (wh == 0 ? 0 : wh == 1 ? d->pos : d->len) + off;
			if (r < 0) { errno = EINVAL; r = -1; } else d->pos = r;
		} else
			r = lseek(fd, off, wh);
		if (r < 0) return sc_err(c, errno);
		return sc_long(c, r); }
	case 38: {	/* fcntl */
		int fd  = a_int(&a);
		int cmd = a_int(&a);
		int arg = a_int(&a);

		int r = fcntl(fd, cmd, arg);

		if (r < 0)
			return sc_err(c, errno);

		return sc_long(c, r); }
	case 20: {	/* getpid: r4 the pid, r5 the parent's (getppid of the libc); a parent that has no number yet is process 1 */
		int me = gpid(getpid()), par = 1;
		tmplog("getpid guest %u", (unsigned)me);
		if (piddir()) {
			char f[1100], b[16];
			int fd;
			ssize_t n;
			snprintf(f, sizeof f, "%s/h%ld", piddir(), (long)getppid());
			if ((fd = open(f, O_RDONLY)) >= 0) { n = read(fd, b, sizeof b - 1); close(fd); if (n > 0) { b[n] = 0; par = atoi(b); } }
		} else
			par = gpid(getppid());
		return sc_ok2(c, me, par); }
	case 21: {	/* mount(spec, dir, ronly) (sys3.c smount: getmdev, then EBUSY for a device or directory in use) */
		struct stat st;
		pid_t pid;
		int w;
		char hd[1200], img[1100];
		p = a_ptr(&a); p2 = a_ptr(&a); gstr(c, p, gp, sizeof gp); gstr(c, p2, gp2, sizeof gp2);
		mnt_load();
		if (!*mntf) return sc_err(c, EBUSY);
		if ((k = dev_of_path(gp)) < 0) return sc_err(c, -k);	/* getmdev: a block special file */
		if (strncmp(devent[k].model, "image:", 6)) return sc_err(c, ENXIO);
		hp = hostpath(gp2, hb, sizeof hb);
		if (stat(hp, &st) < 0) return sc_err(c, errno);
		for (i = 0; i < nmnt; i++)
			if (mnts[i].ent == k || !strcmp(mnts[i].g, gp2)) return sc_err(c, EBUSY);
		if (nmnt >= 16) return sc_err(c, EBUSY);
		snprintf(hd, sizeof hd, "%s.%d", mntf, k);
		snprintf(img, sizeof img, "%s", devent[k].model + 6);
		if ((pid = fork()) == 0) {	/* the file system unpacked (wegafs.py; an old one removed first) */
			const char *t = getenv("Z8K_WEGAFS");
			execlp("sh", "sh", "-c", "rm -rf \"$1\" \"$1.owners\" && exec python3 \"$2\" extract \"$3\" \"$1\"", "sh", hd,
			       t && *t ? t : "wegafs.py", img, (char *)0);
			_exit(127);
		}
		if (pid < 0 || waitpid(pid, &w, 0) < 0 || !WIFEXITED(w) || WEXITSTATUS(w)) return sc_err(c, EINVAL);
		if (um_on) {	/* the owners of the files: from the file system */
			char ol[1300], hp2[2300];
			FILE *f;
			unsigned uid, gid, mode;
			snprintf(ol, sizeof ol, "%s.owners", hd);
			if ((f = fopen(ol, "r")) != NULL) {
				while (fscanf(f, "%u %u %o %1023s", &uid, &gid, &mode, gp) == 4) {
					snprintf(hp2, sizeof hp2, "%s%s", hd, strcmp(gp, "/") ? gp : "");
					if (lstat(hp2, &st) == 0) um_setown(&st, uid, gid);
				}
				fclose(f);
			}
		}
		mnts[nmnt].ent = k;
		snprintf(mnts[nmnt].g, sizeof mnts[nmnt].g, "%s", gp2);
		snprintf(mnts[nmnt].h, sizeof mnts[nmnt].h, "%s", hd);
		nmnt++;
		mnt_save();
		return sc_ok(c, 0); }
	case 22: {	/* umount(spec): EINVAL when the device is not mounted; the unpacked tree is removed */
		pid_t pid;
		int w;
		p = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		mnt_load();
		if ((k = dev_of_path(gp)) < 0) return sc_err(c, -k);
		for (i = 0; i < nmnt && mnts[i].ent != k; i++) ;
		if (i == nmnt) return sc_err(c, EINVAL);
		if ((pid = fork()) == 0) {
			execlp("sh", "sh", "-c", "chmod -R u+rwx \"$1\" 2>/dev/null; rm -rf \"$1\" \"$1.owners\"", "sh", mnts[i].h, (char *)0);
			_exit(127);
		}
		if (pid > 0) waitpid(pid, &w, 0);
		mnts[i] = mnts[--nmnt];
		mnt_save();
		return sc_ok(c, 0); }
	case 23: case 46: return sc_ok(c, 0);
	case 24: return sc_ok2(c, getuid(), geteuid());
	case 47: return sc_ok2(c, getgid(), getegid());
	case 27: i = a_int(&a); return sc_ok(c, alarm(i));
	case 29: pause(); return sc_err(c, EINTR);
	case 30: {	/* utime */
		struct utimbuf ub; uint8_t b[8];
		p = a_ptr(&a); p2 = a_ptr(&a);
		gstr(c, p, gp, sizeof gp);
		gread(c, p2, b, 8);
		ub.actime = be32(b); ub.modtime = be32(b + 4);
		if (!(hp = layer_cow(hostpath(gp, hb, sizeof hb), hbw, sizeof hbw, LAYER_MOD)))
			return sc_err(c, errno);
		return sc_res(c, utime(hp, &ub)); }
	case 33:	/* access */
		p = a_ptr(&a); i = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		{	/* a special file: the permission of "others" (without the user model the guest is not the owner of a device) */
			struct stat st;
			Spec sp;
			if (stat(hp, &st) == 0 && spec_get(hp, &st, &sp))
				return ((i & 7) & ~(st.st_mode & 7)) ? sc_err(c, EACCES) : sc_ok(c, 0);
		}
		return sc_res(c, access(hp, i & 7));
	case 34: return sc_ok(c, 0);
	case 36: sync(); return sc_ok(c, 0);
	case 37: {	/* kill: the guest pid back to the host pid */
		pid_t hp;
		i = a_int(&a); j = a_int(&a);
		if ((hp = hostpid((int16_t)i)) == -1) {
			/* the processes of the process table model (the kmem image of ps) are no host processes: a signal to a number that
			   no guest process has is written to the file kill.log of the machine ("PID SIG") and granted; the signal 0 only asks */
			char klb[1100];
			const char *kl = run_file("kill.log", klb, sizeof klb);
			if (kl && *kl && (int16_t)i > 0 && j >= 0 && j < 20) {
				if (j) {
					int fd = open(kl, O_WRONLY | O_CREAT | O_APPEND, 0600);
					char ln[40];
					int n = snprintf(ln, sizeof ln, "%d %d\n", (int)(int16_t)i, j);
					if (fd >= 0) { if (write(fd, ln, n) < 0) {} close(fd); }
				}
				return sc_ok(c, 0);
			}
			return sc_err(c, ESRCH);
		}
		if (j < 0 || j >= 20) return sc_err(c, EINVAL);
		return sc_res(c, kill(hp, j ? sig_host(j) : 0)); }
	case 41:	/* dup */
		i = a_int(&a); j = a_int(&a);
		if (i & 0x40) {
			int src = i & 0x3F, con = devfd(src) >= 0 && !devof[src] && devfd(src) == console_ent();
			devclose(j);
			k = dup2(src, j);
			if (k >= 0 && devof[src]) dev_dup(src, k);	/* a copy: only the opener ends a proc model */
			else if (k > 2 && k < 256 && con) dev_setcon(k);	/* a copy of fd 0, 1, 2 as the console */
			if (k >= 0 && k <= 2) stdcon[k] = con || (devof[src] && console_on() && devof[src] - 1 == console_ent());
			return sc_res(c, k);
		}
		k = dup(i);
		if (k >= 0 && k < 256 && i >= 0 && i < 256 && devof[i]) dev_dup(i, k);
		else if (k > 2 && k < 256 && i >= 0 && i <= 2 && devfd(i) >= 0 && devfd(i) == console_ent()) dev_setcon(k);
		else if (k >= 0 && k <= 2) stdcon[k] = 0;
		return sc_res(c, k);
	case 42: {	/* pipe */
		int fd[2];
		if (pipe(fd) < 0) return sc_err(c, errno);
		return sc_ok2(c, fd[0], fd[1]); }
	case 43: {	/* times */
		struct tms t; uint8_t b[16]; clock_t r;
		p = a_ptr(&a);
		r = times(&t);
		{ uint32_t v[4] = { t.tms_utime, t.tms_stime, t.tms_cutime, t.tms_cstime };
		  for (i = 0; i < 4; i++) { b[4*i] = v[i] >> 24; b[4*i+1] = v[i] >> 16; b[4*i+2] = v[i] >> 8; b[4*i+3] = v[i]; } }
		gwrite(c, p, b, 16);
		return sc_long(c, r); }
	case 57: {	/* utssys(buf, mv, type): type 0 is uname, the utsname of the WEGA kernel (src/uts/h/ver.h, conf/ver.c+: release 3.2);
		   ustat (type 2) is not modelled: EINVAL */
		static const char u[36] = "P8000\0\0\0\0" "WEGA\0\0\0\0\0" "3.2\0\0\0\0\0\0" " 3.1 4/5";
		p = a_ptr(&a); i = a_int(&a); j = a_int(&a);
		if (j != 0) return sc_err(c, EINVAL);
		gwrite(c, p, (const uint8_t *)u, 36);
		return sc_ok(c, 0); }
	case 55: {	/* mkseg(segaddr): create a segment of the given size, returns seg<<8 */
		unsigned sno = (a_int(&a) >> 8) & 0x7F, nb = a_int(&a);
		if (!sno) {
			for (sno = 4; sno < 0x7F && segused[sno]; sno++)
				;
			if (sno >= 0x7F) return sc_err(c, ENOMEM);
		} else if (segused[sno]) {
			return sc_err(c, EEXIST);
		}
		segused[sno] = 1;
		segsz[sno] = ((nb + 255) >> 8) << 8;
		return sc_ok2(c, sno << 8, 0); }
	case 45: {	/* ssgbrk(segno, nbytes): grow a segment, returns (seg<<8, old size) */
		unsigned sno = a_int(&a) & 0x7F, nb = a_int(&a), old, ncl = (nb + 255) >> 8;
		if (!segused[sno]) return sc_err(c, ENOMEM);
		old = segsz[sno];
		if (old + ncl * 256 > 0x10000) return sc_err(c, ENOMEM);
		segsz[sno] = old + ncl * 256;
		return sc_ok2(c, sno << 8, old & 0xFFFF); }
	case 48: {	/* signal(sig, handler): ssig (sys4.c); segmented: the handler is a long (segment word, offset) */
		int sig = a_int(&a); uint32_t h = c->segmode ? a_long(&a) : a_int(&a), old;
		if (sig <= 0 || sig >= 20 || sig == 9) return sc_err(c, EINVAL);
		old = sig_kernel[sig];
		sig_kernel[sig] = h;
		sig_pend[sig] = 0;
		sig_disp(sig, h);
		return c->segmode ? sc_ok2(c, old >> 16, old & 0xFFFF) : sc_ok(c, old & 0xFFFF); }
	case 54: {	/* ioctl: through the device's driver (the console's tty ioctls, SHOWFD of fd), else ENOTTY */
		int fd = a_int(&a); unsigned cmd = (uint16_t)a_int(&a);
		p = a_ptr(&a);
		k = devioctl(c, fd, cmd, p);
		return k < 0 ? sc_err(c, -k) : sc_ok(c, 0); }
	case 49: case 50:	/* lkdata, unlk (record locks, lock.c): taken as granted. The processes of a case do not compete for a region;
				   passwd locks /etc/passwd with them */
		return sc_ok(c, 0);
	case 60: i = a_int(&a); return sc_ok(c, umask(i));
	case 61: return sc_err(c, EPERM);
	default:
		fprintf(stderr, "z8k: unimplemented system call %u at %02x:%04x\n", n, c->cur_seg, c->cur_pc);
		return sc_err(c, EINVAL);
	}
}

/* optional system call trace: Z8K_SC_TRACE=FILE (appended; every line with the host pid, the processes of a run share
   the file): the call with r0-r3 and its result as two whole lines, open also with the guest and the host path */
static int sc_tr = -1;
static FILE *sc_tf;

static int sc_trace_on(void)
{
	if (sc_tr < 0) {
		const char *p = getenv("Z8K_SC_TRACE");
		sc_tr = p != NULL && *p;
		if (sc_tr) sc_tf = fopen(p, "a");	/* a host file: the guest may close fd 2 */
		if (sc_tr && !sc_tf) sc_tr = 0;
	}
	return sc_tr;
}

static void sc_trace_open(const char *gp, const char *hp)
{
	if (!sc_trace_on()) return;
	fprintf(sc_tf, "%d open %s -> %s\n", (int)getpid(), gp, hp ? hp : "(null)");
	fflush(sc_tf);
}

int sys_call(Z8K *c, unsigned n)
{
	int rc;
	if (sc_trace_on()) {
		fprintf(sc_tf, "%d sc %u r0-3=%04x %04x %04x %04x\n", (int)getpid(), n, c->r[0], c->r[1], c->r[2], c->r[3]);
		fflush(sc_tf);
	}
	rc = sys_call_impl(c, n);
	if (sc_trace_on()) {
		fprintf(sc_tf, "%d -> %u r4=%04x r5=%04x%s\n", (int)getpid(), n, c->r[4], c->r[5], (c->fl & F_C) ? " ERR" : "");
		fflush(sc_tf);
	}
	return rc;
}
