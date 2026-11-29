/* run.c - the machine of a run (increment 162 step 1): Z8K_MACHINE=DIR, the run directory that every process of a run shares.
 *
 * DIR/machine describes the machine, one line each (a # starts a comment):
 *   user UID GID     the guest runs as this WEGA user (the user model, user.c)
 *   time SECONDS     the clock of the guest stands at SECONDS since 1970
 *   console          fds 0, 1, 2 are the console of the minimal terminal (dev.c)
 *   console keep     the settings of the console belong to the run: DIR/console holds them for every process
 *   pids             the process numbers are the same in every run: DIR/pids (proc.c; the runner makes it new per step)
 *   mount DEV DIR    the file system of the block device DEV (a name of the machine's /dev) is mounted on the guest
 *                    directory DIR when the machine starts (the device of every file below DIR, st_dev); without a mount
 *                    line the mounts of WEGA (/etc/rc, the names of its /dev): md2 /, md0 /usr, md3 /tmp. The tree of
 *                    such a directory is the host's (ROOT, the guest /tmp), not the bytes of the device.
 *   memory FILE      the memory of the machine: FILE (a path of the host, relative to DIR) in the format of a WEGA crash
 *                    dump (the kernel's MMU table in the first 1024 bytes, the descriptors at 256; the physical memory
 *                    from 1024): /dev/mem and /dev/kmem read and write it (drv_mm.c)
 *   device NAME BACKEND [excl] [console]
 *                    the device of the name NAME of /dev gets the backend (backend.c: image:FILE, host:PATH, proc:CMD,
 *                    console; FILE relative to DIR); excl: one open at a time; console: only with the console
 * The /dev of the machine is WEGA's (devtab.wega, built in: devtab_gen.c); a device without a backend: ENXIO, except
 * null (always there), the console and /dev/tty (with "console": the minimal terminal) and the disks (drv_md.c).
 * The other files of DIR are the state of the run:
 *   devfs/           the machine's /dev as the guest sees it (dev.c: made by the first process)
 *   mounts, mounts.N the file systems mounted by the guest (mount.c)
 *   owners           the owners of the files (user.c)
 *   console          the console settings (with "console keep")
 *   kill.log         the signals to numbers that no guest process has (the processes of a process table model)
 *   pids/            the process numbers (with "pids"; may be a link to a directory per step, resolved at the start)
 *   alive            every process of the run holds a shared lock (flock) on it for its life time and has written its host
 *                    pid to it: the runner waits for the exclusive lock (the processes a program left running in the
 *                    background, uucp's uucico) before it reads the result; a fork inherits the lock
 * Without Z8K_MACHINE: no user model, the host's clock, no console, the host's /dev, nothing kept between processes. */
#define NRDEV 64
#include "wega.h"

static int loaded, have;
static char rdir[1100];
static int r_user, r_uid, r_gid, r_time, r_console, r_keep, r_pids;
static long r_secs;
static int r_nmount;
static char r_memory[1200];
static char r_mdev[8][64], r_mdir[8][64];
static int r_ndev;
static char r_dname[NRDEV][64], r_dback[NRDEV][1200];

static void run_load(void)
{
	const char *e;
	char f[1200], line[1400], k[32], a[1100], b[1100];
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
		n = sscanf(line, "%31s %1099s %1099s", k, a, b);
		if (n <= 0) continue;
		if (!strcmp(k, "user") && n == 3) { r_user = 1; r_uid = atoi(a); r_gid = atoi(b); }
		else if (!strcmp(k, "time") && n == 2) { r_time = 1; r_secs = strtol(a, NULL, 0); }
		else if (!strcmp(k, "console") && n == 1) r_console = 1;
		else if (!strcmp(k, "console") && n == 2 && !strcmp(a, "keep")) { r_console = 1; r_keep = 1; }
		else if (!strcmp(k, "pids") && n == 1) r_pids = 1;
		else if (!strcmp(k, "memory") && n >= 2) {	/* the rest of the line: a path may hold blanks */
			char *q, *t;
			int off = 0;
			sscanf(line, "%*s %n", &off);
			q = line + off;
			for (t = q + strlen(q); t > q && (t[-1] == '\n' || t[-1] == ' ' || t[-1] == '\t'); ) *--t = 0;
			if (q[0] == '/') snprintf(r_memory, sizeof r_memory, "%.1199s", q);
			else snprintf(r_memory, sizeof r_memory, "%.1000s/%.190s", rdir, q);
		}
		else if (!strcmp(k, "device") && n == 3 && r_ndev < NRDEV) {	/* device NAME BACKEND...: the rest of the line */
			char *q, *t;
			int off = 0;
			sscanf(line, "%*s %*s %n", &off);
			q = line + off;
			for (t = q + strlen(q); t > q && (t[-1] == '\n' || t[-1] == ' ' || t[-1] == '\t'); ) *--t = 0;
			snprintf(r_dname[r_ndev], sizeof r_dname[0], "%.63s", a);
			if (!strncmp(q, "image:", 6) && q[6] != '/')	/* a file of the run directory */
				snprintf(r_dback[r_ndev++], sizeof r_dback[0], "image:%.1000s/%.190s", rdir, q + 6);
			else
				snprintf(r_dback[r_ndev++], sizeof r_dback[0], "%.1199s", q);
		}
		else if (!strcmp(k, "mount") && n == 3 && r_nmount < 8 && a[0] != '/' && b[0] == '/') {
			snprintf(r_mdev[r_nmount], sizeof r_mdev[0], "%.63s", a);
			snprintf(r_mdir[r_nmount++], sizeof r_mdir[0], "%.63s", b);
		}
		else {
			fprintf(stderr, "z8k: %s: unknown line: %s", f, line);
			exit(126);
		}
	}
	fclose(fp);
}

/* the process is part of the run: the shared lock on DIR/alive (a descriptor above the guest's: 500 and up, not
   inherited by a host program the emulator starts), its pid appended */
static int alive_fd = -1;

/* the pid of this process to DIR/alive (the runner kills what is still running when its time is up) */
void run_alive_pid(void)
{
	char b[32];
	int n;
	if (alive_fd < 0) return;
	n = snprintf(b, sizeof b, "%ld\n", (long)getpid());
	if (write(alive_fd, b, n) != n) { /* only for the runner's last resort */ }
}

void run_alive(void)
{
	char f[1200];
	int fd, hi;
	run_load();
	if (!have) return;
	snprintf(f, sizeof f, "%s/alive", rdir);
	if ((fd = open(f, O_WRONLY | O_CREAT | O_APPEND, 0644)) < 0) return;
	hi = fcntl(fd, F_DUPFD_CLOEXEC, 500);
	close(fd);
	if (hi < 0) return;
	if (flock(hi, LOCK_SH) < 0) { close(hi); return; }
	alive_fd = hi;
	run_alive_pid();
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

/* the i-th file system mounted when the machine starts: its device (a name of /dev) and directory; 0 behind the last */
int run_mount(int i, const char **dev, const char **dir)
{
	static const char *const wdev[] = { "md2", "md0", "md3" }, *const wdir[] = { "/", "/usr", "/tmp" };
	run_load();
	if (!r_nmount) {	/* the mounts of WEGA */
		if (i < 0 || i >= 3) return 0;
		*dev = wdev[i];
		*dir = wdir[i];
		return 1;
	}
	if (i < 0 || i >= r_nmount) return 0;
	*dev = r_mdev[i];
	*dir = r_mdir[i];
	return 1;
}

/* the memory image of the machine (NULL: none) */
const char *run_memory(void) { run_load(); return r_memory[0] ? r_memory : NULL; }

int run_console(void) { run_load(); return r_console; }
int run_console_keep(void) { run_load(); return r_keep; }
int run_pids(void) { run_load(); return r_pids; }

/* the run has a machine (its /dev is WEGA's, not the host's) */
int run_active(void) { run_load(); return have; }

/* the i-th device line: the name and the backend with its options (excl, console at the end); 0 behind the last */
int run_device(int i, const char **name, const char **back)
{
	run_load();
	if (i < 0 || i >= r_ndev) return 0;
	*name = r_dname[i];
	*back = r_dback[i];
	return 1;
}
