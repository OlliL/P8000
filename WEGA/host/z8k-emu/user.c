/* user.c - the user model: uid and gid, permissions, owners ("user UID GID" of the machine) */
#include "wega.h"

static int um_inroot(const char *hp);
static void um_owner(const char *hp, struct stat *st);
static int um_perm(const char *hp, int m, int uid, int gid);
static void um_parent(const char *hp, char *dir, size_t n);
static int um_isowner(const char *hp, struct stat *st);
static const char *um_cow(const char *hp, char *buf, size_t n, int kind);

int um_on, um_ruid, um_euid, um_rgid, um_egid, um_fuid, um_fgid;	/* the user model (see um_start) */

/* ---------------------------------------------------------------- users
 * The model of the kernel's users ("user UID GID" of the machine; without it the guest sees the host's ids and the host decides): the
 * real and effective ids of the guest (sys4.c getuid, setuid, getgid, setgid), the owner of every file as the guest
 * sees it, and the permissions decided as the kernel does (fio.c access, owner, suser; sys4.c chmod, chown, utime;
 * namei: a new name needs write permission on its directory; mknod only for the super-user). The host operation runs
 * with the rights of the host user, who owns every file of the case and of ROOT: where the host mode is in the way of
 * what the guest may do (root writes a file of mode 444), the emulator gives the host user the right for the moment.
 * The owners: a table of host (device, inode) -> uid, gid in the file owners of the machine (shared by the processes of a run,
 * appended to); a file without an entry belongs to root (0, 0) below ROOT outside the guest /tmp (a model choice: the
 * owners of the original tree are not in it), to the user of the machine elsewhere. setuid and setgid
 * of a program take effect at exec. Not modelled: the search permission of the directories of a path. */
static char um_ownf[1100];

void um_start(void)
{
	int u, g;
	if (!run_user(&u, &g)) return;	/* the machine of the run (run.c): "user UID GID", the owners in its file owners */
	um_on = 1;
	um_ruid = um_euid = um_fuid = u;
	um_rgid = um_egid = um_fgid = g;
	if (!run_file("owners", um_ownf, sizeof um_ownf)) um_ownf[0] = 0;
}

static int um_inroot(const char *hp)	/* below ROOT and not in the guest /tmp */
{
	char r[PATH_MAX];
	size_t n;
	if (!*root || !realpath(hp, r)) return 0;
	n = strlen(realroot());
	if (strncmp(r, realroot(), n) || (r[n] && r[n] != '/')) return 0;
	{
		char t[PATH_MAX];
		snprintf(t, sizeof t, "%s", *guesttmp() ? realtmp() : "");
		if (!*t) snprintf(t, sizeof t, "%s/tmp", realroot());
		n = strlen(t);
		if (!strncmp(r, t, n) && (!r[n] || r[n] == '/')) return 0;
	}
	return 1;
}

static void um_owner(const char *hp, struct stat *st)	/* st_uid, st_gid as the guest sees them */
{
	FILE *f;
	unsigned long d, i;
	int u, g, found = 0;
	if (*um_ownf && (f = fopen(um_ownf, "r")) != NULL) {
		while (fscanf(f, "%lu %lu %d %d", &d, &i, &u, &g) == 4)
			if (d == (unsigned long)st->st_dev && i == (unsigned long)st->st_ino) {
				found = u >= 0;
				st->st_uid = u; st->st_gid = g;
			}
		fclose(f);
	}
	if (found) return;
	if (hp && um_inroot(hp)) { st->st_uid = 0; st->st_gid = 0; }
	else { st->st_uid = um_fuid; st->st_gid = um_fgid; }
}

/* the owner of a host file in the owners of the machine, with or without the user model (the special files of devfs) */
int owners_find(const struct stat *st, int *uid, int *gid)
{
	char of[1100];
	FILE *f;
	unsigned long d, i;
	int u, g, found = 0;
	if (!run_file("owners", of, sizeof of) || !(f = fopen(of, "r"))) return 0;
	while (fscanf(f, "%lu %lu %d %d", &d, &i, &u, &g) == 4)
		if (d == (unsigned long)st->st_dev && i == (unsigned long)st->st_ino) {
			found = u >= 0;
			*uid = u; *gid = g;
		}
	fclose(f);
	return found;
}

/* layer_cow with the owner: the copy of a file of ROOT in the layer keeps the owner the guest saw */
static const char *um_cow(const char *hp, char *buf, size_t n, int kind)
{
	struct stat so, sn;
	int had = lstat(hp, &so) == 0;
	const char *lp = layer_cow(hp, buf, n, kind);
	if (lp && lp != hp && had && lstat(lp, &sn) == 0) {
		um_owner(hp, &so);
		um_setown(&sn, so.st_uid, so.st_gid);
	}
	return lp;
}

void um_setown(const struct stat *st, int u, int g)	/* u < 0: the inode is gone */
{
	char l[100];
	int fd, n;
	if (!*um_ownf) return;
	n = snprintf(l, sizeof l, "%lu %lu %d %d\n", (unsigned long)st->st_dev, (unsigned long)st->st_ino, u, g);
	if ((fd = open(um_ownf, O_WRONLY | O_APPEND | O_CREAT, 0644)) >= 0) {
		if (write(fd, l, n) < 0) {}
		close(fd);
	}
}

static int um_perm(const char *hp, int m, int uid, int gid)	/* fio.c access: m 4 read, 2 write, 1 exec; 0 or EACCES */
{
	struct stat st;
	int mm = m << 6;
	if (stat(hp, &st) < 0) return errno;
	if (uid == 0) return 0;
	um_owner(hp, &st);
	if (uid != (int)st.st_uid) {
		mm >>= 3;
		if (gid != (int)st.st_gid) mm >>= 3;
	}
	return (st.st_mode & mm) ? 0 : EACCES;
}

static void um_parent(const char *hp, char *dir, size_t n)
{
	const char *sl = strrchr(hp, '/');
	if (!sl) snprintf(dir, n, ".");
	else if (sl == hp) snprintf(dir, n, "/");
	else snprintf(dir, n, "%.*s", (int)(sl - hp), hp);
}

/* the host operation; when the host refuses it (EACCES) what the guest may do, once more with the right given to the
   host user on `on` for the moment (its mode afterwards as before) */

static int um_isowner(const char *hp, struct stat *st)	/* fio.c owner: the owner or the super-user; else EPERM */
{
	if (stat(hp, st) < 0) return errno;
	um_owner(hp, st);
	return (um_euid == (int)st->st_uid || um_euid == 0) ? 0 : EPERM;
}

void um_exec(const char *hp)	/* set-user-id, set-group-id: the effective ids become the owner's (sys1.c) */
{
	struct stat st;
	if (!um_on || stat(hp, &st) < 0) return;
	um_owner(hp, &st);
	if (st.st_mode & S_ISUID) um_euid = st.st_uid;
	if (st.st_mode & S_ISGID) um_egid = st.st_gid;
}


/* the calls the model changes; -2: not one of them (the normal code runs) */
int um_call(Z8K *c, unsigned n)
{
	Args a = { c, 0 };
	char gp[1024], hb[1100], gp2[1024], hb2[1100], dir[1100], hbw[1100], hbw2[1100];	/* hbw, hbw2: names of ROOT moved into the layer */
	const char *hp, *hp2;
	struct stat st;
	Ad p, p2;
	int i, j, k, e;
	switch (n) {
	case 24: return sc_ok2(c, um_ruid, um_euid);
	case 47: return sc_ok2(c, um_rgid, um_egid);
	case 23:	/* setuid */
		i = a_int(&a);
		if (um_ruid == i || um_euid == 0) { um_ruid = um_euid = i; return sc_ok(c, 0); }
		return sc_err(c, EPERM);
	case 46:	/* setgid */
		i = a_int(&a);
		if (um_rgid == i || um_euid == 0) { um_rgid = um_egid = i; return sc_ok(c, 0); }
		return sc_err(c, EPERM);
	case 18:	/* stat: the owner of the model */
		p = a_ptr(&a); p2 = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if (stat(hp, &st) < 0) return sc_err(c, errno);
		um_owner(hp, &st);
		spec_stat(hp, &st);	/* before rootfix: the owners are found by the host's st_dev */
		rootfix(hp, &st);
		if (S_ISDIR(st.st_mode)) st.st_size = dirlen(hp);
		put_stat(c, p2, &st);
		return sc_ok(c, 0);
	case 28:	/* fstat */
		i = a_int(&a); p = a_ptr(&a);
		if (devfd(i) >= 0 || fstat(i, &st) < 0) return -2;
		hp = fdpath(i, hb, sizeof hb);
		um_owner(hp, &st);
		rootfix(hp, &st);
		if (S_ISDIR(st.st_mode)) { Dir *dd = dirof(i); if (dd) st.st_size = dd->len; }
		put_stat(c, p, &st);
		return sc_ok(c, 0);
	case 5:		/* open: read and write permission */
		p = a_ptr(&a); i = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		int cm = (i & 0400) ? a_int(&a) : 0;	/* FCREAT: the mode of a new file is the third argument */
		if (stat(hp, &st) < 0) {
			if (!(i & 0400) || errno != ENOENT) return sc_err(c, errno);
			um_parent(hp, dir, sizeof dir);
			if ((e = um_perm(dir, 2, um_euid, um_egid))) return sc_err(c, e);
			if (!(hp = layer_cow(hp, hbw, sizeof hbw, LAYER_NEW))) return sc_err(c, errno);
			k = UM_RETRY(dir, S_IWUSR | S_IXUSR, open(hp, open_acc(i) | O_CREAT | O_EXCL, cm & 0777));
			if (k < 0) return sc_err(c, errno);
			if (fstat(k, &st) == 0) um_setown(&st, um_euid, um_egid);
			return sc_ok(c, k);
		}
		if ((i & 0400) && (i & 02000)) return sc_err(c, EEXIST);	/* FEXCL */
		if ((i & 3) != 1 && (e = um_perm(hp, 4, um_euid, um_egid))) return sc_err(c, e);
		if (((i & 3) != 0 || (i & 01000)) && (e = um_perm(hp, 2, um_euid, um_egid))) return sc_err(c, e);
		if ((k = dev_open_file(hp, i)) != -2)	/* a special file: its device through the switch */
			return k < 0 ? sc_err(c, -k) : sc_ok(c, k);
		if (((i & 3) != 0 || (i & 01000)) && !(hp = um_cow(hp, hbw, sizeof hbw, LAYER_MOD))) return sc_err(c, errno);
		k = UM_RETRY(hp, (i & 3) == 0 && !(i & 01000) ? S_IRUSR : (i & 3) == 1 ? S_IWUSR : S_IRUSR | S_IWUSR,
			     open(hp, open_acc(i) | ((i & 01000) ? O_TRUNC : 0)));
		if (k < 0) return sc_err(c, errno);
		dirload(k, hp);
		return sc_ok(c, k);
	case 8:		/* creat: an existing file needs write permission, a new name write permission on its directory */
		p = a_ptr(&a); i = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if (stat(hp, &st) == 0) {
			if ((e = um_perm(hp, 2, um_euid, um_egid))) return sc_err(c, e);
			if ((k = dev_open_file(hp, 1)) != -2)	/* a special file: its device opened for writing */
				return k < 0 ? sc_err(c, -k) : sc_ok(c, k);
			if (!(hp = um_cow(hp, hbw, sizeof hbw, LAYER_MOD))) return sc_err(c, errno);
			k = UM_RETRY(hp, S_IWUSR, open(hp, O_WRONLY | O_TRUNC));
			return k < 0 ? sc_err(c, errno) : sc_ok(c, k);
		}
		um_parent(hp, dir, sizeof dir);
		if ((e = um_perm(dir, 2, um_euid, um_egid))) return sc_err(c, e);
		if (!(hp = layer_cow(hp, hbw, sizeof hbw, LAYER_NEW))) return sc_err(c, errno);
		k = UM_RETRY(dir, S_IWUSR | S_IXUSR, open(hp, O_WRONLY | O_CREAT | O_TRUNC, i & 07777));
		if (k < 0) return sc_err(c, errno);
		if (fstat(k, &st) == 0) um_setown(&st, um_euid, um_egid);
		return sc_ok(c, k);
	case 14:	/* mknod: the super-user only (a fifo: every user); the new name needs write permission on its directory */
		p = a_ptr(&a); i = a_int(&a); j = a_int(&a); gstr(c, p, gp, sizeof gp);
		if (um_euid != 0 && (i & S_IFMT) != S_IFIFO) return sc_err(c, EPERM);
		hp = hostpath(gp, hb, sizeof hb);
		um_parent(hp, dir, sizeof dir);
		if (!(hp = layer_cow(hp, hbw, sizeof hbw, LAYER_NEW))) return sc_err(c, errno);
		if ((i & S_IFMT) == S_IFBLK || (i & S_IFMT) == S_IFCHR) {	/* a device: a special file (dev.c) */
			k = UM_RETRY(dir, S_IWUSR | S_IXUSR, spec_put(hp, (i & S_IFMT) == S_IFBLK ? 'b' : 'c', (j >> 8) & 255, j & 255, i & 07777) < 0 ? -1 : 0);	/* errno: the open's */
		} else
			k = UM_RETRY(dir, S_IWUSR | S_IXUSR, (i & S_IFMT) == S_IFDIR ? mkdir(hp, i & 07777) : mknod(hp, i, j));
		if (k < 0) return sc_err(c, errno);
		if (stat(hp, &st) == 0) um_setown(&st, um_euid, um_egid);
		return sc_ok(c, 0);
	case 10:	/* unlink: write permission on the directory */
		p = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		if (*dirmoved) return -2;
		hp = hostpath(gp, hb, sizeof hb);
		if (lstat(hp, &st) < 0) return sc_err(c, errno);
		um_parent(hp, dir, sizeof dir);
		if ((e = um_perm(dir, 2, um_euid, um_egid))) return sc_err(c, e);
		if (S_ISDIR(st.st_mode)) {
			const char *b = strrchr(hp, '/');
			b = b ? b + 1 : hp;
			if (um_euid != 0) return sc_err(c, EPERM);	/* a directory: the super-user only (sys2.c unlink) */
			if (!strcmp(b, ".") || !strcmp(b, "..")) return sc_ok(c, 0);
		}
		if ((k = layer_remove(hp)) != 0)	/* a name of ROOT under a layer: hidden, not removed */
			return k < 0 ? sc_err(c, errno) : sc_ok(c, 0);
		if (S_ISDIR(st.st_mode))
			k = UM_RETRY(dir, S_IWUSR | S_IXUSR, rmdir(hp));
		else
			k = UM_RETRY(dir, S_IWUSR | S_IXUSR, unlink(hp));
		if (k < 0) return sc_err(c, errno);
		layer_whiteout(hp);
		if (st.st_nlink <= 1 || S_ISDIR(st.st_mode)) um_setown(&st, -1, -1);
		return sc_ok(c, 0);
	case 9:		/* link: write permission on the directory of the new name; a directory: the super-user only */
		p = a_ptr(&a); p2 = a_ptr(&a); gstr(c, p, gp, sizeof gp); gstr(c, p2, gp2, sizeof gp2);
		hp = hostpath(gp, hb, sizeof hb); hp2 = hostpath(gp2, hb2, sizeof hb2);
		if (stat(hp, &st) < 0) return sc_err(c, errno);
		if (S_ISDIR(st.st_mode) && um_euid != 0) return sc_err(c, EPERM);
		um_parent(hp2, dir, sizeof dir);
		if ((e = um_perm(dir, 2, um_euid, um_egid))) return sc_err(c, e);
		if (S_ISDIR(st.st_mode) && access(hp2, F_OK) < 0 && errno == ENOENT && layer_isroot(hp))
			return sc_err(c, EPERM);	/* the rename of a directory of ROOT under a layer: the tree stays as it is */
		if (!S_ISDIR(st.st_mode) && (!(hp = um_cow(hp, hbw, sizeof hbw, LAYER_MOD)) || !(hp2 = layer_cow(hp2, hbw2, sizeof hbw2, LAYER_NEW))))
			return sc_err(c, errno);
		if (S_ISDIR(st.st_mode)) {	/* a directory link: a rename (as the normal code), both directories given */
			char dir1[1100];
			struct stat s2;
			if (lstat(hp2, &s2) == 0 || errno != ENOENT) return -2;
			um_parent(hp, dir1, sizeof dir1);
			k = UM_RETRY(dir, S_IWUSR | S_IXUSR, UM_RETRY(dir1, S_IWUSR | S_IXUSR, rename(hp, hp2)));
			if (k < 0) return sc_err(c, errno);
			snprintf(dirmoved, sizeof dirmoved, "%s", hp);
			return sc_ok(c, 0);
		}
		k = UM_RETRY(dir, S_IWUSR | S_IXUSR, link(hp, hp2));
		return k < 0 ? sc_err(c, errno) : sc_ok(c, 0);
	case 15:	/* chmod: the owner or the super-user; the sticky bit for the super-user only */
		p = a_ptr(&a); i = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if ((e = um_isowner(hp, &st))) return sc_err(c, e);
		if (um_euid) i &= ~S_ISVTX;
		if (!(hp = um_cow(hp, hbw, sizeof hbw, LAYER_MOD))) return sc_err(c, errno);
		return chmod(hp, i & 07777) < 0 ? sc_err(c, errno) : sc_ok(c, 0);
	case 16:	/* chown: the owner or the super-user; set-id bits cleared unless the super-user */
		p = a_ptr(&a); i = a_int(&a); j = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if ((e = um_isowner(hp, &st))) return sc_err(c, e);
		if (!(hp = um_cow(hp, hbw, sizeof hbw, LAYER_MOD)) || lstat(hp, &st) < 0) return sc_err(c, errno);
		um_setown(&st, (uint16_t)i, (uint16_t)j);
		if (um_euid && (st.st_mode & (S_ISUID | S_ISGID))) chmod(hp, st.st_mode & 07777 & ~(S_ISUID | S_ISGID));
		return sc_ok(c, 0);
	case 33:	/* access: with the real ids (sys4.c saccess) */
		p = a_ptr(&a); i = a_int(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if (stat(hp, &st) < 0) return sc_err(c, errno);
		for (k = 4; k; k >>= 1)
			if ((i & k) && (e = um_perm(hp, k, um_ruid, um_rgid))) return sc_err(c, e);
		return sc_ok(c, 0);
	case 12:	/* chdir: search permission */
		p = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if (stat(hp, &st) < 0) return sc_err(c, errno);
		if (!S_ISDIR(st.st_mode)) return sc_err(c, ENOTDIR);
		if ((e = um_perm(hp, 1, um_euid, um_egid))) return sc_err(c, e);
		return -2;
	case 30:	/* utime: the owner or the super-user (or, for the time now, who may write) */
		p = a_ptr(&a); p2 = a_ptr(&a); gstr(c, p, gp, sizeof gp);
		hp = hostpath(gp, hb, sizeof hb);
		if ((e = um_isowner(hp, &st))) return sc_err(c, e);
		return -2;
	}
	return -2;
}
