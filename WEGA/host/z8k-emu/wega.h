/*
 * wega.h - what the files of the WEGA side of z8k-emu share (increment 162 step 0a: wega.c split by subject).
 *
 * wega.c - s.out loader and WEGA system call emulation on top of z8k.c.
 *
 * Usage: z8k-emu [-r ROOT] [-t|-T] [-v] [-e NAME=VALUE] PROGRAM [ARG...]
 *
 * PROGRAM is a WEGA s.out executable (E707/E711 non-segmented, E607/E611
 * segmented).  Absolute path names used by the guest are looked up below
 * ROOT (the directory holding the original WEGA tree: bin, lib, usr, ...).
 * Everything else (processes, pipes, descriptors) maps 1:1 onto Linux.
 *
 * System call ABI (see KNOWLEDGE.md): `sc #n`, arguments in r0, r1, ...
 * (a 32-bit value takes two registers, a segmented pointer is a register pair),
 * result in r4/r5, carry set on error with the error number in r4.
 */
#ifndef WEGA_H
#define WEGA_H

#define _GNU_SOURCE
#include <errno.h>
#include <stdarg.h>
#include <stdio.h>
#include <fcntl.h>
#include <signal.h>
#include <poll.h>
#include <sys/resource.h>
#include <stdlib.h>
#include <string.h>
#include <dirent.h>
#include <limits.h>
#include <sys/stat.h>
#include <sys/times.h>
#include <sys/wait.h>
#include <sys/file.h>
#include <time.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <utime.h>
#include <sys/time.h>
#include "z8k.h"
#include "host.h"

typedef struct { uint8_t seg; uint16_t off; } Ad;

typedef struct { Z8K *c; int i; } Args;
typedef struct {
	int magic, segmented, sep, flags, nseg, overlay;
	uint32_t entry, bss;
	struct { int no, coff, doff, boff, code, data, bssz, atr; } sg[128];
	uint8_t *file; long size;
	long textoff;
} Exec;
typedef struct Dir {
	int fd;
	uint8_t *buf;
	long len, pos;
	struct Dir *next;
} Dir;
typedef struct { int ent; char g[1024]; char h[1200]; } Mnt;
typedef struct { char name[64]; int ent; } DevName;
typedef struct { char type; unsigned mode, uid, gid, major, minor, ino, nlink; char model[1200]; int excl, needcon, opens; } DevEnt;

#define SG_CODE 1
#define SG_DATA 2
#define SG_BSS 4
#define SG_STACK 8
/*
 * The guest sees a process id as a 16-bit int: the host pid itself would be cut to 16 bits, so a host pid that is a multiple
 * of 65536 became 0 (the parent of a fork took itself for the child: cc ran popt in place of the rest of the chain) and one
 * above 32767 negative (fork() < 0). gpid maps a host pid to 1..GPIDMAX, the same in every emulator process (getpid, the
 * result of fork and wait); pids up to GPIDMAX stay as they are. kill maps back through the processes this one knows.
 * GPIDMAX is the last number the WEGA kernel gives (newproc, src/uts/sys/slp.c: mpid goes back to 0 at 30000); /bin/kill
 * takes no number above 32000 ("usage"), so a guest number of 32001..32767 made `kill -16 $$` of the signal test fail.
 */
#define GPIDMAX	29999
#define NKIDS 64
#define NDEV 160
#define UM_RETRY(on, bits, expr) ({ long _r = (expr); \
	if (_r < 0 && errno == EACCES) { struct stat _s; \
		if (stat(on, &_s) == 0 && chmod(on, (_s.st_mode | (bits)) & 07777) == 0) { \
			_r = (expr); int _e = errno; chmod(on, _s.st_mode & 07777); errno = _e; } } _r; })

extern char **envv;
extern int nenv;
extern uint8_t  segused[128];
extern uint32_t segsz[128];
extern int mainseg;
extern unsigned brkend;
extern const char *root;
extern char rootlogf[1100];
extern char writelogf[1100];
extern char dirmoved[1100];
extern Dir *dirs;
extern char gcwd[1100];
extern Mnt mnts[16];
extern int nmnt;
extern char mntf[1100];
extern uint32_t sig_kernel[32];
extern volatile sig_atomic_t sig_pend[20], sig_any;
extern int my_g, fork_k;
extern pid_t kids[NKIDS];
extern DevEnt devent[NDEV];
extern DevName devname[NDEV];
extern int ndevent, ndevname, devtab_on;
extern int devof[256];
extern int stdcon[3];
extern int um_on, um_ruid, um_euid, um_rgid, um_egid, um_fuid, um_fgid;

void gread(Z8K *c, Ad a, void *dst, size_t n);
void gwrite(Z8K *c, Ad a, const void *src, size_t n);
uint16_t gw(Z8K *c, Ad a);
void gputw(Z8K *c, Ad a, uint16_t v);
void gputl(Z8K *c, Ad a, uint32_t v);
int gstr(Z8K *c, Ad a, char *buf, size_t max);
uint16_t a_int(Args *a);
Ad a_ptr(Args *a);
int sc_ok(Z8K *c, uint32_t v);
int sc_ok2(Z8K *c, uint16_t a, uint16_t b);
int sc_err(Z8K *c, int e);
void tmplog(const char *fmt, ...);
int sys_call(Z8K *c, unsigned n);
uint32_t be32(const uint8_t *p);
int exec_open(const char *host, Exec *x);
void exec_map(Z8K *c, Exec *x, char **argv, char **envp);
int do_exec(Z8K *c, Ad path, Ad argvp, int haveenv, Ad envp);
const char *guesttmp(void);
const char *realroot(void);
const char *realtmp(void);
void layer_whiteout(const char *hp);
#define LAYER_NEW 0	/* layer_cow: a new name (mkdir, mknod, the new name of link) */
#define LAYER_MOD 1	/* layer_cow: a name that is changed (open for writing, creat, chmod, utime): the tree's file is copied first */
const char *layer_cow(const char *hp, char *buf, size_t n, int kind);
int layer_remove(const char *hp);
int layer_isroot(const char *hp);
void gcwd_normalize(char *out, size_t n, const char *abs);
const char *hostpath(const char *g, char *buf, size_t n);
int istmp(const char *gp);
Dir *dirof(int fd);
long dirlen(const char *path);
void dirload(int fd, const char *path);
void rootfix(const char *hp, struct stat *st);
void put_stat(Z8K *c, Ad a, const struct stat *st);
void mnt_load(void);
void mnt_save(void);
const char *mnt_path(const char *g, char *buf, size_t n);
int sig_host(int w);
void sig_disp(int w, uint32_t h);
void sig_start(void);
void sig_exec(void);
int wstat(int st);
void sig_deliver(Z8K *c);
int sig_trap(Z8K *c, int w);
const char *piddir(void);
int pid_child(int parent, int k);
void pid_set(pid_t host, int g);
void pidlog(const char *fmt, ...);
int gpid(pid_t pid);
void kidadd(pid_t pid);
void kiddel(pid_t pid);
pid_t hostpid(int g);
int devtab_active(void);
int console_on(void);
int console_ent(void);
int devfd(int fd);
int dev_fstat(int fd, struct stat *st);
int conhost(int fd, int wr);
void dev_dup(int from, int to);
void dev_setcon(int fd);
int dev_of_path(const char *gp);
void devclose(int fd);
int open_acc(int i);
int devioctl(Z8K *c, int fd, unsigned cmd, Ad p);
void backend_dup(int from, int to);
const char *fdpath(int fd, char *buf, size_t n);
void host_stream_end(int fd);
void host_check_case(const char *dir, const char *what);
int owners_find(const struct stat *st, int *uid, int *gid);
void um_start(void);
void um_setown(const struct stat *st, int u, int g);
void um_exec(const char *hp);
int um_call(Z8K *c, unsigned n);

/* run.c: the machine of the run (Z8K_MACHINE) */
const char *run_file(const char *name, char *buf, size_t n);
int run_user(int *uid, int *gid);
int run_time(long *secs);
int run_console(void);
int run_console_keep(void);
int run_pids(void);
void run_alive(void);
int run_mount(int i, const char **dev, const char **dir);
const char *run_memory(void);
unsigned mnt_dev(const char *hp);
int dev_named(const char *name);
void run_alive_pid(void);
int run_active(void);
extern Z8K *ktab_cpu;
void ktab_start(const char *path, char *const *argv);
void ktab_fork(void);
void ktab_exec(const char *path, char *const *argv);
void ktab_wait(int waiting);
void ktab_sync(void);
void ktab_exit(void);
int ktab_view(off_t *p0, int *size, int *count, uint8_t *hide, int max);
int run_device(int i, const char **name, const char **back);
extern const char devtab_wega[];

#include "dev.h"

#endif
