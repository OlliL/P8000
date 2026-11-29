/* mount.c - the file systems mounted by the guest (Z8K_MOUNTS) (split from wega.c, increment 162 step 0a) */
#include "wega.h"

/* ---------------------------------------------------------------- mounted file systems
 * Z8K_MOUNTS=FILE: the table of the file systems mounted by the guest (shared by the processes of a run): a line
 * "ENTRY GUESTDIR HOSTDIR". mount (sys3.c smount) unpacks the WEGA file system of the image of a block device of the
 * guest /dev (host/tools/wegafs.py extract; Z8K_WEGAFS its path) into HOSTDIR (FILE.ENTRY); the guest paths below
 * GUESTDIR are then those below HOSTDIR. Read only: what is written there is lost at umount (the image is not changed).
 * Not modelled: ".." above the mounted directory (the host goes to the parent of HOSTDIR). */
Mnt mnts[16];
int nmnt;
char mntf[1100];

void mnt_load(void)
{
	static struct stat last;
	struct stat st;
	FILE *f;
	if (!*mntf) {
		if (!run_file("mounts", mntf, sizeof mntf)) { mntf[0] = 0; return; }	/* the file mounts of the machine of the run */
	}
	if (stat(mntf, &st) < 0) { nmnt = 0; memset(&last, 0, sizeof last); return; }
	if (st.st_mtim.tv_sec == last.st_mtim.tv_sec && st.st_mtim.tv_nsec == last.st_mtim.tv_nsec &&
	    st.st_size == last.st_size && st.st_ino == last.st_ino) return;
	last = st;
	nmnt = 0;
	if ((f = fopen(mntf, "r")) == NULL) return;
	while (nmnt < 16 && fscanf(f, "%d %1023s %1199s", &mnts[nmnt].ent, mnts[nmnt].g, mnts[nmnt].h) == 3)
		nmnt++;
	fclose(f);
}

void mnt_save(void)
{
	char t[1200];
	FILE *f;
	int i;
	snprintf(t, sizeof t, "%s.new%d", mntf, (int)getpid());
	if ((f = fopen(t, "w")) == NULL) return;
	for (i = 0; i < nmnt; i++) fprintf(f, "%d %s %s\n", mnts[i].ent, mnts[i].g, mnts[i].h);
	fclose(f);
	rename(t, mntf);
}

const char *mnt_path(const char *g, char *buf, size_t n)	/* a guest path below a mounted directory */
{
	int i, best = -1;
	size_t bl = 0;
	mnt_load();
	for (i = 0; i < nmnt; i++) {
		size_t l = strlen(mnts[i].g);
		if (!strncmp(g, mnts[i].g, l) && (g[l] == 0 || g[l] == '/') && l > bl) { best = i; bl = l; }
	}
	if (best < 0) return NULL;
	snprintf(buf, n, "%s%s", mnts[best].h, g + bl);
	return buf;
}

/* ---------------------------------------------------------------- the device of a file (st_dev)
 * Every file of the guest lies on the file system of a block device: the longest of the mounted directories that holds
 * it gives the device (WEGA's: md2 /, md0 /usr, md3 /tmp, or the mount lines of the machine; then what the guest has
 * mounted). The machine's /dev and the files outside ROOT (the working directory of a case) are on the root device. */
static int dev_num(const char *name)	/* the number (major << 8 | minor) of the block device of this name, -1 */
{
	int e = dev_named(name);
	return e >= 0 && devent[e].type == 'b' ? (int)(devent[e].major << 8 | devent[e].minor) : -1;
}

static void best_of(const char *rp, const char *dir, int dev, size_t *bl, int *best)
{
	char rd[PATH_MAX];
	size_t l;
	if (dev < 0 || !realpath(dir, rd)) return;
	l = strlen(rd);
	if (l > 1 && rd[l - 1] == '/') l--;
	if (strncmp(rp, rd, l) || (rp[l] && rp[l] != '/' && !(l == 1 && rd[0] == '/'))) return;
	if (l + 1 > *bl) { *bl = l + 1; *best = dev; }
}

unsigned mnt_dev(const char *hp)
{
	char rp[PATH_MAX], d[PATH_MAX];
	const char *mdev, *mdir, *ov = getenv("Z8K_OVERLAY");
	size_t bl = 0;
	int i, best = -1, root = -1;
	for (i = 0; run_mount(i, &mdev, &mdir); i++)
		if (!strcmp(mdir, "/")) root = dev_num(mdev);
	if (root < 0) root = 2;	/* makedev(0, 2): rootdev of the kernel (conf/wpar.c) */
	if (!hp || !realpath(hp, rp)) return root;
	for (i = 0; run_mount(i, &mdev, &mdir); i++) {
		int n = dev_num(mdev);
		if (!strcmp(mdir, "/tmp") && *guesttmp()) best_of(rp, realtmp(), n, &bl, &best);
		else {
			snprintf(d, sizeof d, "%s%s", realroot(), strcmp(mdir, "/") ? mdir : "");
			best_of(rp, d, n, &bl, &best);
		}
		if (ov && *ov) {	/* the layer over the tree: its directories are those of the tree */
			snprintf(d, sizeof d, "%s%s", ov, strcmp(mdir, "/") ? mdir : "");
			best_of(rp, d, n, &bl, &best);
		}
	}
	mnt_load();
	for (i = 0; i < nmnt; i++)	/* what the guest has mounted */
		if (mnts[i].ent >= 0 && mnts[i].ent < ndevent)
			best_of(rp, mnts[i].h, (int)(devent[mnts[i].ent].major << 8 | devent[mnts[i].ent].minor), &bl, &best);
	return best >= 0 ? (unsigned)best : (unsigned)root;
}
