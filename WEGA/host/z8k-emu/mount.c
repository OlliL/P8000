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
		const char *e = getenv("Z8K_MOUNTS");
		char cwd[1024];
		if (!e || !*e) return;
		if (e[0] == '/' || !getcwd(cwd, sizeof cwd)) snprintf(mntf, sizeof mntf, "%s", e);
		else snprintf(mntf, sizeof mntf, "%s/%s", cwd, e);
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
