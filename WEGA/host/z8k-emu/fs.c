/* fs.c - the guest file system: path mapping (ROOT, the layer, the guest /tmp), directories as WEGA images, stat (split from wega.c, increment 162 step 0a) */
#include "wega.h"

static void rootlog(const char *g);
static const char *dotdot(const char *g, char *buf, size_t n);
static void wh_name(const char *lp, char *out, size_t n);
static const char *hostpath_rel(const char *g, char *buf, size_t n);
static unsigned ino16(ino_t ino);

const char *root = "";
char rootlogf[1100];	/* Z8K_ROOTLOG, absolute (see rootlog) */
char writelogf[1100];	/* Z8K_WRITELOG, absolute (see layer_cow) */
char dirmoved[1100];	/* the old name of a directory given a new one by link (renamed) */

/* an open directory: its WEGA image (16-byte struct direct records) and the read position in it */
Dir *dirs;

/* ------------------------------------------------------------ path mapping */

/* the guest /tmp: ROOT/tmp, or the directory Z8K_TMPDIR (one per checkall run, so that parallel runs do not share it) */
const char *guesttmp(void)
{
	static const char *t;
	if (!t) { t = getenv("Z8K_TMPDIR"); if (!t || !*t) t = ""; }
	return t;
}

/* Z8K_ROOTLOG=FILE: every guest path looked up below ROOT (not /tmp, not /dev), one line each, appended (the files of the
   tree a run depends on: the corpus runner takes them into its cache key). The file is opened for every line and closed
   again, so that the guest never sees a file descriptor of its own taken; a relative name is made absolute at the start. */

static void rootlog(const char *g)
{
	char line[1100];
	int fd, n;

	if (!*rootlogf)
		return;
	n = snprintf(line, sizeof line - 1, "%s\n", g);
	if (n > (int)sizeof line - 2)
		return;
	fd = open(rootlogf, O_WRONLY | O_CREAT | O_APPEND, 0644);
	if (fd < 0)
		return;
	if (write(fd, line, n) < 0) {
		close(fd);
		return;
	}
	close(fd);
}

/* The guest /tmp as a mount (Z8K_TMPDIR): its parent is ROOT ("/"), the parent of ROOT is ROOT, and ROOT lists tmp with
   the inode of the Z8K_TMPDIR directory (dirload), so that a program that walks up with ".." (pwd, getcwd: tar) finds
   "/tmp/NAME" for a working directory below Z8K_TMPDIR. realroot, realtmp: the canonical host paths, for comparisons. */
const char *realroot(void)
{
	static char r[PATH_MAX];
	if (!*r && *root && !realpath(root, r)) snprintf(r, sizeof r, "%s", root);
	return r;
}

const char *realtmp(void)
{
	static char t[PATH_MAX];
	if (!*t && *guesttmp() && !realpath(guesttmp(), t)) snprintf(t, sizeof t, "%s", guesttmp());
	return t;
}

/* a guest path whose ".." leaves the guest /tmp (to ROOT) or would go above ROOT, resolved by the guest's rules above;
   NULL for every other path (the host resolves it as the WEGA kernel does: a ".." after a name that is no directory is
   an error) */
static const char *dotdot(const char *g, char *buf, size_t n)
{
	char cur[PATH_MAX], comp[256];
	const char *p = g, *q, *rr = realroot(), *rt = realtmp();
	size_t k;
	char *e;
	int jump = 0;

	if (!*root || !strstr(g, ".."))
		return NULL;
	for (q = g; *q; ) {		/* only for a component that is exactly ".." */
		const char *s2 = strchr(q, '/');
		k = s2 ? (size_t)(s2 - q) : strlen(q);
		if (k == 2 && q[0] == '.' && q[1] == '.') break;
		q += k;
		while (*q == '/') q++;
	}
	if (!*q)
		return NULL;
	if (g[0] == '/')
		snprintf(cur, sizeof cur, "%s", rr);
	else if (!getcwd(cur, sizeof cur))
		return NULL;
	while (*p) {
		while (*p == '/') p++;
		if (!*p) break;
		for (k = 0; *p && *p != '/' && k < sizeof comp - 1; ) comp[k++] = *p++;
		comp[k] = 0;
		if (!strcmp(comp, "."))
			continue;
		if (!strcmp(comp, "..")) {
			if (*rt && !strcmp(cur, rt)) { snprintf(cur, sizeof cur, "%s", rr); jump = 1; }
			else if (!strcmp(cur, rr)) jump = 1;
			else if ((e = strrchr(cur, '/')) != NULL) { if (e == cur) e[1] = 0; else *e = 0; }
			continue;
		}
		if (*rt && !strcmp(cur, rr) && !strcmp(comp, "tmp")) { snprintf(cur, sizeof cur, "%s", rt); jump = 1; continue; }
		if (strlen(cur) + k + 2 >= sizeof cur) return NULL;
		strcat(cur, "/");
		strcat(cur, comp);
	}
	if (!jump)
		return NULL;
	snprintf(buf, n, "%s", cur);
	return buf;
}

/* Whiteouts of the Z8K_OVERLAY layer: when a program removes a name that the layer holds and the tree holds too (passwd removes /etc/passwd and
   links a new one), the tree's file must not show through: the layer gets an empty file .wh.NAME beside it. hostpath then takes the name
   as not there (a new name is made in the layer), a listing hides the tree's entry. */
static void wh_name(const char *lp, char *out, size_t n)
{
	const char *b = strrchr(lp, '/');
	size_t d = b ? (size_t)(b - lp + 1) : 0;
	snprintf(out, n, "%.*s.wh.%s", (int)d, lp, b ? b + 1 : lp);
}

void layer_whiteout(const char *hp)	/* after the removal of hp: a mark when hp is in the layer and the tree has the name */
{
	const char *ov = getenv("Z8K_OVERLAY");
	size_t ol = ov ? strlen(ov) : 0;
	struct stat st;
	char rp[1100], wh[1100];
	int fd;
	if (!ol || strncmp(hp, ov, ol) || hp[ol] != '/') return;
	snprintf(rp, sizeof rp, "%s%s", root, hp + ol);
	if (lstat(rp, &st) < 0) return;
	wh_name(hp, wh, sizeof wh);
	if ((fd = open(wh, O_WRONLY | O_CREAT, 0600)) >= 0) close(fd);
}

/* Copy-on-write of the Z8K_OVERLAY layer: with a layer set, nothing a guest does changes ROOT. A call that changes a name
   of the tree (one that hostpath took from ROOT, not from the layer, the guest /tmp or /dev) gets its place in the layer
   instead: the directories above it are made there (with the modes of the tree's), a file that is changed is copied there
   first (LAYER_MOD), and the removal of a name of the tree leaves a whiteout (layer_remove). Every guest path a call
   changes, of the tree or already in the layer (not /tmp, not /dev), is written to Z8K_WRITELOG (one line each,
   appended): the corpus runner holds it against what a case declares. */

static void writelog(const char *g)
{
	char line[1100];
	int fd, n;

	if (!*writelogf)
		return;
	n = snprintf(line, sizeof line - 1, "%s\n", g);
	if (n > (int)sizeof line - 2)
		return;
	fd = open(writelogf, O_WRONLY | O_CREAT | O_APPEND, 0644);
	if (fd < 0)
		return;
	if (write(fd, line, n) < 0) {
		close(fd);
		return;
	}
	close(fd);
}

/* hp a name in the layer (not its /tmp): the guest path; else NULL */
static const char *in_layer(const char *hp)
{
	const char *ov = getenv("Z8K_OVERLAY");
	size_t ol = ov ? strlen(ov) : 0;
	const char *g;

	if (!ol || strncmp(hp, ov, ol) || hp[ol] != '/')
		return NULL;
	g = hp + ol;
	if (!strncmp(g, "/tmp", 4) && (g[4] == 0 || g[4] == '/'))
		return NULL;
	return g;
}

/* hp a name of ROOT (not its /tmp): the guest path, and in lp its place in the layer; else NULL */
static const char *layer_of(const char *hp, char *lp, size_t n)
{
	const char *ov = getenv("Z8K_OVERLAY");
	size_t rl = strlen(root);
	const char *g;

	if (!ov || !*ov || !rl || strncmp(hp, root, rl) || hp[rl] != '/')
		return NULL;
	g = hp + rl;
	if (!strncmp(g, "/tmp", 4) && (g[4] == 0 || g[4] == '/'))
		return NULL;
	snprintf(lp, n, "%s%s", ov, g);
	return g;
}

/* the directories above the guest path g in the layer, each with the mode of the tree's directory (ENOENT, ENOTDIR when the
   tree has none there) */
static int layer_dirs(const char *g)
{
	const char *ov = getenv("Z8K_OVERLAY");
	char d[1100], t[1100];
	const char *s;
	struct stat st;

	for (s = strchr(g + 1, '/'); s; s = strchr(s + 1, '/')) {
		snprintf(d, sizeof d, "%s%.*s", ov, (int)(s - g), g);
		if (stat(d, &st) == 0)
			continue;
		snprintf(t, sizeof t, "%s%.*s", root, (int)(s - g), g);
		if (stat(t, &st) < 0 || !S_ISDIR(st.st_mode)) {	/* not in the tree either: the call fails as without a layer */
			errno = stat(t, &st) < 0 ? ENOENT : ENOTDIR;
			return -1;
		}
		if (mkdir(d, 0755) < 0 && errno != EEXIST)
			return -1;
		chmod(d, st.st_mode & 07777);
	}
	return 0;
}

static int layer_copy(const char *from, const char *to, const struct stat *st)
{
	char b[8192];
	ssize_t k;
	int fi, fo;
	struct timeval tv[2];

	if ((fi = open(from, O_RDONLY)) < 0)
		return -1;
	if ((fo = open(to, O_WRONLY | O_CREAT | O_EXCL, 0600)) < 0) {
		close(fi);
		return -1;
	}
	while ((k = read(fi, b, sizeof b)) > 0)
		if (write(fo, b, k) != k) {
			k = -1;
			break;
		}
	close(fi);
	if (close(fo) < 0 || k < 0)
		return -1;
	chmod(to, st->st_mode & 07777);
	tv[0].tv_sec = st->st_atime; tv[0].tv_usec = 0;
	tv[1].tv_sec = st->st_mtime; tv[1].tv_usec = 0;
	utimes(to, tv);
	return 0;
}

/* the name to change instead of hp: hp itself when it is not a name of ROOT; else its place in the layer (in buf), or NULL
   (errno set) when the layer cannot take it */
const char *layer_cow(const char *hp, char *buf, size_t n, int kind)
{
	char lp[1100];
	const char *g = layer_of(hp, lp, sizeof lp);
	struct stat st, lst;

	if (!g) {
		if ((g = in_layer(hp)) != NULL)	/* already in the layer: logged too */
			writelog(g);
		return hp;
	}
	if (layer_dirs(g) < 0)
		return NULL;
	if (kind == LAYER_MOD && lstat(lp, &lst) < 0 && lstat(hp, &st) == 0) {
		if (S_ISREG(st.st_mode)) {
			if (layer_copy(hp, lp, &st) < 0)
				return NULL;
		} else if (S_ISDIR(st.st_mode)) {
			if (mkdir(lp, st.st_mode & 07777) < 0 && errno != EEXIST)
				return NULL;
		} else {
			errno = EROFS;	/* a symbolic link or a special file of the tree: not copied */
			return NULL;
		}
	}
	writelog(g);
	snprintf(buf, n, "%s", lp);
	return buf;
}

int layer_isroot(const char *hp)	/* a name of ROOT that a change would take into the layer */
{
	char lp[1100];
	return layer_of(hp, lp, sizeof lp) != NULL;
}

/* the removal (unlink, rmdir) of hp: 0 when hp is not a name of ROOT (the caller removes it); else the tree's name is
   hidden by a whiteout in the layer: 1, or -1 with errno */
int layer_remove(const char *hp)
{
	char lp[1100], wh[1100];
	const char *g = layer_of(hp, lp, sizeof lp);
	struct stat st;
	int fd;

	if (!g) {
		if ((g = in_layer(hp)) != NULL)	/* a name in the layer: the caller removes it, logged here */
			writelog(g);
		return 0;
	}
	if (lstat(hp, &st) < 0)
		return -1;
	if (S_ISDIR(st.st_mode)) {	/* only an empty directory */
		DIR *dp = opendir(hp);
		struct dirent *de;
		int any = 0;
		if (!dp)
			return -1;
		while ((de = readdir(dp)) != NULL)
			if (strcmp(de->d_name, ".") && strcmp(de->d_name, ".."))
				any = 1;
		closedir(dp);
		if (any) {
			errno = ENOTEMPTY;
			return -1;
		}
	}
	if (layer_dirs(g) < 0)
		return -1;
	wh_name(lp, wh, sizeof wh);
	if ((fd = open(wh, O_WRONLY | O_CREAT, 0600)) < 0)
		return -1;
	close(fd);
	writelog(g);
	return 1;
}

/* The working directory as the guest knows it (an absolute guest path after a chdir to one), for the layer: the host's working directory
   is the layer's directory then, and a name that exists only in the tree (the entries a listing shows from both) is not found by a
   relative name. With Z8K_OVERLAY set a relative name is resolved as gcwd/name by the same rules as an absolute one. */
char gcwd[1100];

void gcwd_normalize(char *out, size_t n, const char *abs)	/* a/b/../c -> a/c */
{
	char tmp[1100], *seg, *save, *parts[128];
	int np = 0, i;
	size_t l = 0;
	snprintf(tmp, sizeof tmp, "%s", abs);
	for (seg = strtok_r(tmp, "/", &save); seg; seg = strtok_r(NULL, "/", &save)) {
		if (!strcmp(seg, ".")) continue;
		if (!strcmp(seg, "..")) { if (np) np--; continue; }
		if (np < 128) parts[np++] = seg;
	}
	out[0] = 0;
	for (i = 0; i < np; i++) l += snprintf(out + l, n - l, "/%s", parts[i]);
	if (!np) snprintf(out, n, "/");
}

static const char *hostpath_rel(const char *g, char *buf, size_t n)	/* NULL: not to be taken from gcwd */
{
	static int on = -1;
	char abs[1500];
	if (on < 0) { const char *o = getenv("Z8K_OVERLAY"); on = o && *o; }
	if (!on || !gcwd[0] || g[0] == '/') return NULL;
	snprintf(abs, sizeof abs, "%s/%s", gcwd[1] ? gcwd : "", g);	/* not //name below / */
	return hostpath(abs, buf, n);
}

const char *hostpath(const char *g, char *buf, size_t n)
{
	const char *dd;
	{ const char *r = hostpath_rel(g, buf, n); if (r) return r; }
	if (!g[0]) return ".";	/* the empty name is the current directory (nami.c: no component, flag 0): the glob of csh opens it */
	if (g[0] == '/' && *root && !strncmp(g, "/tmp", 4) && (g[4] == 0 || g[4] == '/')) {	/* a /tmp in the layer is the whole /tmp (before dotdot and the mount of Z8K_TMPDIR: /tmp/man/.. is then in the layer too) */
		const char *ov = getenv("Z8K_OVERLAY");
		struct stat ost;
		char od[1100];
		snprintf(od, sizeof od, "%s/tmp", ov ? ov : "");
		if (ov && *ov && stat(od, &ost) == 0 && S_ISDIR(ost.st_mode)) {	/* what is in the tree's /tmp (tmp/man) does not show through */
			snprintf(buf, n, "%s%s", ov, g);
			return buf;
		}
	}
	if ((dd = dotdot(g, buf, n)) != NULL) {
		if (g[0] == '/') rootlog(g);
		return dd;
	}
	if (g[0] != '/' || !*root) return g;
	{
		const char *mp = mnt_path(g, buf, n);
		if (mp) return mp;
	}
	if (!strncmp(g, "/dev", 4) && (g[4] == 0 || g[4] == '/')) {	/* the machine's /dev (devfs), else the host's */
		const char *df = devfs_dir();
		if (df) {
			snprintf(buf, n, "%s%s", df, g + 4);
			return buf;
		}
		if (g[4] == '/') return g;
	}
	if (!strncmp(g, "/tmp", 4) && (g[4] == 0 || g[4] == '/')) {
		if (*guesttmp()) {
			snprintf(buf, n, "%s%s", guesttmp(), g + 4);
			return buf;
		}
	}
	{	/* Z8K_OVERLAY: a layer over ROOT (the files of a case: a program at its place in the tree, /etc/mtab): a path
		   that is in the layer is taken from there, and a new name whose directory is in the layer is made there */
		static const char *ov;
		if (!ov) ov = getenv("Z8K_OVERLAY") ? getenv("Z8K_OVERLAY") : "";
		if (*ov) {
			struct stat st;
			char par[1100];
			const char *sl;
			snprintf(buf, n, "%s%s", ov, g);
			if (lstat(buf, &st) == 0)
				return buf;
			{	/* removed from the layer, and the tree has the name: it is not there (a new name is made in the layer) */
				char wh[1100];
				wh_name(buf, wh, sizeof wh);
				if (lstat(wh, &st) == 0)
					return buf;
			}
			snprintf(par, sizeof par, "%s", buf);
			sl = strrchr(par, '/');
			if (sl && sl > par + strlen(ov)) {
				par[sl - par] = 0;
				if (stat(par, &st) == 0 && S_ISDIR(st.st_mode)) {
					char rp[1100];
					snprintf(rp, sizeof rp, "%s%s", root, g);
					if (lstat(rp, &st) < 0)
						return buf;	/* a new name: in the layer */
				}
			}
		}
	}
	rootlog(g);
	snprintf(buf, n, "%s%s", root, g);
	return buf;
}

int istmp(const char *gp) { return strncmp(gp, "/tmp/", 5) == 0; }

/* a host inode as the 16 bits of WEGA; never 0, which marks a free directory slot */
/* the i-node number of the guest (16 bit) from the host's: not the low 16 bits (ext4 puts the directories of a tree into groups of
   8192 i-nodes: two directories of one tree often have the same low bits and rmdir took one for the current directory) but a
   hash of all of them */
static unsigned ino16(ino_t ino)
{
	uint32_t h;
	unsigned i;
	if (ino > 0 && ino < 0x10000) return (unsigned)ino;	/* the numbers of the guest /dev (devtab) and small host numbers stay as they are */
	h = ((uint32_t)ino ^ (uint32_t)((uint64_t)ino >> 32)) * 2654435761u;
	i = (unsigned)(h >> 16) & 0xFFFF;
	return i ? i : 0xFFFF;
}

Dir *dirof(int fd)
{
	Dir *d;
	for (d = dirs; d && d->fd != fd; d = d->next)
		;
	return d;
}

/* The size of a directory as stat gives it: the entries of its WEGA image (16 bytes each: . and .., the names of dirload), not the host's
   4096. find reads a directory in blocks up to st_size and reports "cannot read" at the end of the real entries. */
long dirlen(const char *path)
{
	DIR *dp;
	struct dirent *de;
	char *names[2048], lp[1100], wh[1100], rd[1100];
	int nn = 0, i;
	long n = 2;
	const char *ov = getenv("Z8K_OVERLAY");
	size_t ol = ov ? strlen(ov) : 0;
	if (!(dp = opendir(path))) return 0;
	while ((de = readdir(dp)) != NULL && nn < 2048) {
		if (!strcmp(de->d_name, ".") || !strcmp(de->d_name, "..") || !strncmp(de->d_name, ".wh.", 4) || !strcmp(de->d_name, ".wegafs-manifest.tsv")) continue;
		if (*rootlogf) {
			snprintf(lp, sizeof lp, "%s/%s", path, de->d_name);
			if (!strcmp(lp, rootlogf)) continue;
		}
		names[nn++] = strdup(de->d_name);
		n++;
	}
	closedir(dp);
	if (ol && !strncmp(path, ov, ol) && path[ol] == '/') {	/* a directory of the layer that is in the tree too: its names are added */
		snprintf(rd, sizeof rd, "%s%s", root, path + ol);
		if ((dp = opendir(rd)) != NULL) {
			while ((de = readdir(dp)) != NULL) {
				int have = 0;
				if (!strcmp(de->d_name, ".") || !strcmp(de->d_name, "..") || !strcmp(de->d_name, ".wegafs-manifest.tsv")) continue;
				snprintf(lp, sizeof lp, "%s/%s", path, de->d_name);
				wh_name(lp, wh, sizeof wh);
				if (access(wh, F_OK) == 0) continue;
				for (i = 0; i < nn; i++)
					if (!strncmp(names[i], de->d_name, 14) && strlen(de->d_name) <= 14) { have = 1; break; }
				if (!have) n++;
			}
			closedir(dp);
		}
	}
	for (i = 0; i < nn; i++) free(names[i]);
	return n * 16;
}

/* path (a real path) is the machine's /dev */
static int is_devfs(const char *rp)
{
	char rd[PATH_MAX];
	return devfs_dir() && realpath(devfs_dir(), rd) && !strcmp(rp, rd);
}

/* the host directory path is the guest's / (ROOT, or the directory of / in the layer) */
static int is_groot(const char *path)
{
	char rp[PATH_MAX], ro[PATH_MAX];
	const char *ov = getenv("Z8K_OVERLAY");
	if (!realpath(path, rp)) return 0;
	if (!strcmp(rp, realroot())) return 1;
	return ov && *ov && realpath(ov, ro) && !strcmp(rp, ro);
}

typedef struct { char name[64]; ino_t ino; int rank; } DevfsEnt;

static int devfs_cmp(const void *a, const void *b)
{
	const DevfsEnt *x = a, *y = b;
	return x->rank - y->rank;
}

/* the entries of the machine's /dev in the order of WEGA's /dev (devfs_rank); readdir of the host has its own order */
static int devfs_entries(DIR *dp, DevfsEnt **out)
{
	struct dirent *de;
	DevfsEnt *v = NULL, *nv;
	int n = 0, extra = 0;
	while ((de = readdir(dp)) != NULL) {
		int r;
		if (!strcmp(de->d_name, ".") || !strcmp(de->d_name, "..")) continue;
		if (!(nv = realloc(v, (n + 1) * sizeof *v))) break;
		v = nv;
		snprintf(v[n].name, sizeof v[n].name, "%.63s", de->d_name);
		v[n].ino = de->d_ino;
		r = devfs_rank(de->d_name);
		v[n].rank = r >= 0 ? r : NDEV + extra++;
		n++;
	}
	if (n > 1) qsort(v, n, sizeof *v, devfs_cmp);
	*out = v;
	return n;
}

void dirload(int fd, const char *path)
{
	struct stat st, st2;
	struct dirent *de;
	DIR *dp;
	Dir *d;
	const char *name, *dd;
	char sub[PATH_MAX], ddb[PATH_MAX], rp[PATH_MAX];
	int k, ndv = -1, idv = 0;
	DevfsEnt *dv = NULL;

	if (fstat(fd, &st) < 0 || !S_ISDIR(st.st_mode) || !(dp = opendir(path)))
		return;
	if (realpath(path, rp) && is_devfs(rp)) ndv = devfs_entries(dp, &dv);
	if (!(d = calloc(1, sizeof *d))) {
		closedir(dp);
		free(dv);
		return;
	}
	for (k = 0; ; k++) {
		if (k < 2) {
			name = k ? ".." : ".";
			snprintf(sub, sizeof sub, "%s/%s", path, name);
			if (k && (dd = dotdot(sub, ddb, sizeof ddb)) != NULL && sub[0] != '/') ;	/* relative: the guest's .. */
			else dd = sub;
			if (k && realpath(path, rp) && ((*realtmp() && !strcmp(rp, realtmp())) || !strcmp(rp, realroot()) || is_devfs(rp)))
				dd = realroot();	/* the parent of the guest /tmp, of the machine's /dev and of / is / */
			if (stat(dd, &st) < 0) continue;
		} else {
			if (ndv >= 0) {	/* the machine's /dev: in the order of the table */
				if (idv >= ndv) break;
				name = dv[idv].name;
				st.st_ino = dv[idv++].ino;
			} else {
				if (!(de = readdir(dp))) break;
				name = de->d_name;
				st.st_ino = de->d_ino;
			}
			if (!strcmp(name, ".") || !strcmp(name, "..")) continue;
			if (!strncmp(name, ".wh.", 4)) continue;	/* a whiteout of the layer (layer_whiteout) */
			/* the host's manifest of the tree is no file of the guest: its name is longer than 14, pwd cannot stat it */
			if (!strcmp(name, ".wegafs-manifest.tsv")) continue;
			if (*rootlogf) {	/* the log of Z8K_ROOTLOG is not part of the guest's directory */
				snprintf(sub, sizeof sub, "%s/%s", path, name);
				if (!strcmp(sub, rootlogf)) continue;
			}
#ifdef __APPLE__
			/* a firmlink (/private, /Users) lists the inode of the entry, stat gives the one of its target: pwd of the guest
			   compares them */
			snprintf(sub, sizeof sub, "%s/%s", path, name);
			if (lstat(sub, &st2) == 0) st.st_ino = st2.st_ino;
#endif
			if (*realtmp() && !strcmp(name, "tmp") && realpath(path, rp) && !strcmp(rp, realroot()) &&
			    stat(realtmp(), &st2) == 0)
				st.st_ino = st2.st_ino;	/* / lists tmp with the inode of the guest /tmp */
			if (!strcmp(name, "dev") && is_groot(path) && devfs_dir() && stat(devfs_dir(), &st2) == 0)
				st.st_ino = st2.st_ino;	/* and dev with the inode of the machine's /dev */
		}
		if (!(d->buf = realloc(d->buf, d->len + 16)))
			break;
		memset(d->buf + d->len, 0, 16);
		d->buf[d->len] = ino16(st.st_ino) >> 8;
		d->buf[d->len + 1] = ino16(st.st_ino);
		memcpy(d->buf + d->len + 2, name, strnlen(name, 14));
		d->len += 16;
	}
	closedir(dp);
	free(dv);
	{	/* a directory of the Z8K_OVERLAY layer that is in ROOT too lists both: the names of ROOT it does not hold are added */
		const char *ov = getenv("Z8K_OVERLAY");
		size_t ol = ov ? strlen(ov) : 0;
		if (ol && !strncmp(path, ov, ol) && path[ol] == '/') {
			char rd[PATH_MAX];
			DIR *rp2;
			snprintf(rd, sizeof rd, "%s%s", root, path + ol);
			if ((rp2 = opendir(rd))) {
				while ((de = readdir(rp2))) {
					int i, have = 0;
					name = de->d_name;
					if (!strcmp(name, ".") || !strcmp(name, "..") || !strcmp(name, ".wegafs-manifest.tsv")) continue;
					{	/* removed in the layer: the tree's entry is hidden */
						char wh[1100], lp[1100];
						snprintf(lp, sizeof lp, "%s/%s", path, name);
						wh_name(lp, wh, sizeof wh);
						if (access(wh, F_OK) == 0) continue;
					}
					for (i = 0; i + 16 <= d->len; i += 16)
						if (!strncmp((char *)d->buf + i + 2, name, 14) && strlen(name) <= 14) { have = 1; break; }
					if (have || !(d->buf = realloc(d->buf, d->len + 16))) continue;
					memset(d->buf + d->len, 0, 16);
					{
						ino_t in = de->d_ino;
						struct stat sd;
						if (!strcmp(name, "dev") && is_groot(path) && devfs_dir() && stat(devfs_dir(), &sd) == 0)
							in = sd.st_ino;	/* the machine's /dev, as above */
						d->buf[d->len] = ino16(in) >> 8;
						d->buf[d->len + 1] = ino16(in);
					}
					memcpy(d->buf + d->len + 2, name, strnlen(name, 14));
					d->len += 16;
				}
				closedir(rp2);
			}
		}
	}
	d->fd = fd;
	d->next = dirs;
	dirs = d;
}

/* the stat of a file as the guest sees it: st_dev the device of its file system (mnt_dev: the mount table of the machine;
   a host device never shows); the layer of "/" is the same directory as ROOT for the guest: "." and ".." of / are one
   (pwd compares them) */
void rootfix(const char *hp, struct stat *st)
{
	const char *ov = getenv("Z8K_OVERLAY");
	char rov[PATH_MAX];
	struct stat rs;
	int i;
	if (hp && *guesttmp() && realpath(hp, rov)) {	/* ROOT/tmp is the guest /tmp (a relative "tmp" in /: pwd stats the
							   names of / when /tmp is on another device than /) */
		char rt[PATH_MAX + 8];
		snprintf(rt, sizeof rt, "%s/tmp", realroot());
		if (!strcmp(rov, rt) && stat(realtmp(), &rs) == 0) {
			*st = rs;
			hp = realtmp();
		}
	}
	if (!hp || !ov || !*ov) goto dev;
	for (i = 0; i < 2; i++) {	/* the name as given, and the real one (F_GETPATH) */
		const char *o = ov;
		size_t ol;
		if (i) { if (!realpath(ov, rov)) return; o = rov; }
		ol = strlen(o);
		if (!strncmp(hp, o, ol) && (!hp[ol] || !strcmp(hp + ol, "/") || !strcmp(hp + ol, "/.")) &&
		    stat(realroot(), &rs) == 0) {
			st->st_ino = rs.st_ino;
			break;
		}
	}
dev:
	st->st_dev = mnt_dev(hp);	/* the device of the file system it lies on (the mount table of the machine) */
}

void put_stat(Z8K *c, Ad a, const struct stat *st)
{
	gputw(c, a, st->st_dev); a.off += 2;
	gputw(c, a, ino16(st->st_ino)); a.off += 2;
	gputw(c, a, st->st_mode); a.off += 2;
	gputw(c, a, st->st_nlink); a.off += 2;
	gputw(c, a, st->st_uid); a.off += 2;
	gputw(c, a, st->st_gid); a.off += 2;
	gputw(c, a, st->st_rdev); a.off += 2;
	gputl(c, a, st->st_size); a.off += 4;
	gputl(c, a, st->st_atime); a.off += 4;
	gputl(c, a, st->st_mtime); a.off += 4;
	gputl(c, a, st->st_ctime);
}

