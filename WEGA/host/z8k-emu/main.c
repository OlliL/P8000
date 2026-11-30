/* main.c - the start: arguments, environment, the first guest program (split from wega.c, increment 162 step 0a) */
#include "wega.h"

int main(int argc, char **argv)
{
	static Z8K cpu;
	Z8K *c = &cpu;
	int i, err;
	Exec x;
	char hb[1100];
	const char *hp, *argv0 = NULL;

	envv = calloc(64, sizeof *envv);
	envv[nenv++] = "PATH=/bin:/usr/bin";
	envv[nenv++] = "HOME=/";
	for (i = 1; i < argc && argv[i][0] == '-'; i++) {
		if (!strcmp(argv[i], "-r") && i + 1 < argc) root = argv[++i];
		else if (!strcmp(argv[i], "-t")) c->trace = 1;
		else if (!strcmp(argv[i], "-T")) c->trace = 2;
		else if (!strcmp(argv[i], "-v")) c->verbose = 1;
		else if (!strcmp(argv[i], "-e") && i + 1 < argc && nenv < 62) {
			/* a name that is there already (PATH, HOME) is replaced: getenv of the guest takes the first */
			const char *e = argv[++i], *q = strchr(e, '=');
			int k, n = q ? (int)(q - e) : (int)strlen(e);
			for (k = 0; k < nenv; k++)
				if (!strncmp(envv[k], e, n) && envv[k][n] == '=') break;
			if (k < nenv) envv[k] = (char *)e;
			else envv[nenv++] = (char *)e;
		}
		else if (!strcmp(argv[i], "-0") && i + 1 < argc) argv0 = argv[++i];
		else if (!strcmp(argv[i], "--")) { i++; break; }
		else { fprintf(stderr, "usage: z8k-emu [-r ROOT] [-t|-T] [-v] [-e NAME=VALUE] [-0 ARGV0] PROGRAM [ARG...]\n"); return 2; }
	}
	if (i >= argc) { fprintf(stderr, "usage: z8k-emu [-r ROOT] [-t|-T] [-v] [-e NAME=VALUE] [-0 ARGV0] PROGRAM [ARG...]\n"); return 2; }
	if (*root) {
		char t[1100];
		if (*guesttmp())
			snprintf(t, sizeof t, "%s", guesttmp());
		else
			snprintf(t, sizeof t, "%s/tmp", root);
		mkdir(t, 0777);
		host_check_case(t, "the guest /tmp");
	}
	{
		char cwd[1024];
		if (getcwd(cwd, sizeof cwd)) host_check_case(cwd, "the working directory");
	}
	{
		const char *f = getenv("Z8K_ROOTLOG");
		char cwd[1024];
		if (f && *f) {
			if (f[0] == '/' || !getcwd(cwd, sizeof cwd))
				snprintf(rootlogf, sizeof rootlogf, "%s", f);
			else
				snprintf(rootlogf, sizeof rootlogf, "%s/%s", cwd, f);
		}
		f = getenv("Z8K_WRITELOG");
		if (f && *f) {
			if (f[0] == '/' || !getcwd(cwd, sizeof cwd))
				snprintf(writelogf, sizeof writelogf, "%s", f);
			else
				snprintf(writelogf, sizeof writelogf, "%s/%s", cwd, f);
		}
	}
	c->syscall = sys_call;
	c->trap = sig_trap;
	sig_start();
	run_alive();
	um_start();
	{
		char cwd[1024];
		const char *ov = getenv("Z8K_OVERLAY");
		char od[1100];
		struct stat ost;
		snprintf(od, sizeof od, "%s/tmp", ov ? ov : "");	/* the host directory of the guest /tmp (tmpclash.py: names in different ones do not clash) */
		tmplog("start %s root %s cwd %s tmp %s", argv[i], root, getcwd(cwd, sizeof cwd) ? cwd : "?",
		       ov && *ov && stat(od, &ost) == 0 && S_ISDIR(ost.st_mode) ? od : *guesttmp() ? guesttmp() : "-");
	}
	hp = hostpath(argv[i], hb, sizeof hb);
	err = exec_open(hp, &x);
	if (err) { fprintf(stderr, "z8k-emu: %s: %s\n", argv[i], strerror(err)); return 126; }
	if (argv0) argv[i] = (char *)argv0;	/* -0: the guest's argv[0] (as a shell would give it), not the path */
	um_exec(hp);
	exec_map(c, &x, argv + i, envv);
	ktab_cpu = c;
	ktab_start(argv[i], argv + i);
	free(x.file);
	for (;;) {
		int r = z8k_step(c);
		if (brkend && !c->segmode && c->r[15] < brkend) {	/* the stack grew into the data */
			fprintf(stderr, "Memory fault\n");
			return 128 + SIGSEGV;
		}
		if (r) { z8k_dump(c, stderr); return 255; }
		if (c->halted) return 0;
		if (sig_any) sig_deliver(c);
	}
}
