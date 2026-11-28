/* run.c - the machine of a run (increment 162 step 1): Z8K_MACHINE=DIR, the run directory that every process of a run shares.
 *
 * DIR/machine describes the machine, one line each (a # starts a comment):
 *   user UID GID     the guest runs as this WEGA user (the user model, user.c)
 *   time SECONDS     the clock of the guest stands at SECONDS since 1970
 *   console          fds 0, 1, 2 are the console of the minimal terminal (dev.c)
 *   console keep     the settings of the console belong to the run: DIR/console holds them for every process
 *   pids             the process numbers are the same in every run: DIR/pids (proc.c; the runner makes it new per step)
 * The other files of DIR are the state of the run:
 *   dev              the guest /dev (the table of devtab.wega and the model lines; without it /dev is the host's)
 *   mounts, mounts.N the file systems mounted by the guest (mount.c)
 *   owners           the owners of the files (user.c)
 *   console          the console settings (with "console keep")
 *   kill.log         the signals to numbers that no guest process has (the processes of a process table model)
 *   pids/            the process numbers (with "pids"; may be a link to a directory per step, resolved at the start)
 * Without Z8K_MACHINE: no user model, the host's clock, no console, the host's /dev, nothing kept between processes. */
#include "wega.h"

static int loaded, have;
static char rdir[1100];
static int r_user, r_uid, r_gid, r_time, r_console, r_keep, r_pids;
static long r_secs;

static void run_load(void)
{
	const char *e;
	char f[1200], line[256], k[32], a[64], b[64];
	FILE *fp;
	if (loaded) return;
	loaded = 1;
	e = getenv("Z8K_MACHINE");
	if (!e || !*e) return;
	if (e[0] == '/') snprintf(rdir, sizeof rdir, "%s", e);
	else {
		char cwd[1024];
		if (!getcwd(cwd, sizeof cwd)) cwd[0] = 0;
		snprintf(rdir, sizeof rdir, "%s/%s", cwd, e);
	}
	have = 1;
	snprintf(f, sizeof f, "%s/machine", rdir);
	if (!(fp = fopen(f, "r"))) return;	/* a run directory without a description: the defaults */
	while (fgets(line, sizeof line, fp)) {
		char *h = strchr(line, '#');
		int n;
		if (h) *h = 0;
		n = sscanf(line, "%31s %63s %63s", k, a, b);
		if (n <= 0) continue;
		if (!strcmp(k, "user") && n == 3) { r_user = 1; r_uid = atoi(a); r_gid = atoi(b); }
		else if (!strcmp(k, "time") && n == 2) { r_time = 1; r_secs = strtol(a, NULL, 0); }
		else if (!strcmp(k, "console") && n == 1) r_console = 1;
		else if (!strcmp(k, "console") && n == 2 && !strcmp(a, "keep")) { r_console = 1; r_keep = 1; }
		else if (!strcmp(k, "pids") && n == 1) r_pids = 1;
		else {
			fprintf(stderr, "z8k: %s: unknown line: %s", f, line);
			exit(126);
		}
	}
	fclose(fp);
}

/* DIR/name of the run (NULL without a run directory) */
const char *run_file(const char *name, char *buf, size_t n)
{
	run_load();
	if (!have) return NULL;
	snprintf(buf, n, "%s/%s", rdir, name);
	return buf;
}

int run_user(int *uid, int *gid)
{
	run_load();
	if (!r_user) return 0;
	*uid = r_uid;
	*gid = r_gid;
	return 1;
}

int run_time(long *secs)
{
	run_load();
	if (!r_time) return 0;
	*secs = r_secs;
	return 1;
}

int run_console(void) { run_load(); return r_console; }
int run_console_keep(void) { run_load(); return r_keep; }
int run_pids(void) { run_load(); return r_pids; }

/* DIR/dev when the run has a /dev of its own (NULL: the host's) */
const char *run_devtab(char *buf, size_t n)
{
	struct stat st;
	if (!run_file("dev", buf, n)) return NULL;
	return stat(buf, &st) == 0 ? buf : NULL;
}
