/* sout.c - the s.out loader and exec (split from wega.c, increment 162 step 0a) */
#include "wega.h"

static uint16_t be16(const uint8_t *p);
static void clear_mem(Z8K *c);
static char *gptr_str(Z8K *c, Ad base, int n);
static char **gvec(Z8K *c, Ad base, int *count);

char **envv;			/* guest default environment */
int nenv;
int plexus;			/* current program uses the Plexus system call ABI */
uint8_t  segused[128];		/* segment exists (program image or mkseg) */
uint32_t segsz[128];		/* current size in bytes of each program segment (segmented mode) */
int mainseg;			/* the segment break() reports (last non-stack data segment) */
unsigned brkend;			/* nonsegmented: the end of the data set by break() */

/* ------------------------------------------------------------- s.out load */


static uint16_t be16(const uint8_t *p) { return (p[0] << 8) | p[1]; }
uint32_t be32(const uint8_t *p) { return ((uint32_t)be16(p) << 16) | be16(p + 2); }


int exec_open(const char *host, Exec *x)
{
	FILE *f = fopen(host, "rb");
	long n;
	if (!f) return errno;
	fseek(f, 0, SEEK_END); n = ftell(f); fseek(f, 0, SEEK_SET);
	x->file = malloc(n ? n : 1);
	if ((long)fread(x->file, 1, n, f) != n) { fclose(f); free(x->file); return EIO; }
	fclose(f);
	x->size = n;
	x->plexus = 0; x->overlay = 0;
	if (n < 16) { free(x->file); return ENOEXEC; }
	x->magic = be16(x->file);
	if (x->magic >= 0x107 && x->magic <= 0x109) {
		/* Plexus/PDP-11 style a.out: magic, text, data, bss, syms, entry, -, flag.
		   0407 combined I&D, 0410/0411 separate I&D (non-segmented only) */
		x->segmented = 0; x->sep = x->magic != 0x107; x->plexus = 1;
		x->bss = be16(x->file + 6); x->entry = be16(x->file + 10); x->flags = 0;
		x->nseg = 1;
		x->sg[0].no = 0; x->sg[0].coff = 0; x->sg[0].doff = 0; x->sg[0].boff = 0;
		x->sg[0].code = be16(x->file + 2); x->sg[0].data = be16(x->file + 4);
		x->sg[0].bssz = be16(x->file + 6); x->sg[0].atr = 7;
		x->textoff = 16;
		if (16 + x->sg[0].code + x->sg[0].data > n) { free(x->file); return ENOEXEC; }
		return 0;
	}
	if (n < 24) { free(x->file); return ENOEXEC; }
	switch (x->magic) {
	case 0xE607: x->segmented = 1; x->sep = 0; break;
	case 0xE611: x->segmented = 1; x->sep = 1; break;
	case 0xE707: x->segmented = 0; x->sep = 0; break;
	case 0xE711: x->segmented = 0; x->sep = 1; break;
	case 0xE705: x->segmented = 0; x->sep = 1; x->overlay = 1; break;
	default: free(x->file); return ENOEXEC;
	}
	{
		int segt = be16(x->file + 10), i;
		x->bss = be32(x->file + 6);
		x->entry = be32(x->file + 14);
		x->flags = be16(x->file + 18);
		x->nseg = segt / 16;
		if (x->nseg > 128 || 24 + segt > n) { free(x->file); return ENOEXEC; }
		for (i = 0; i < x->nseg; i++) {
			const uint8_t *p = x->file + 24 + 16 * i;
			x->sg[i].no = p[0]; x->sg[i].coff = p[1]; x->sg[i].doff = p[2]; x->sg[i].boff = p[3];
			x->sg[i].code = be16(p + 4); x->sg[i].data = be16(p + 6);
			x->sg[i].bssz = be16(p + 8); x->sg[i].atr = be16(p + 10);
		}
		x->textoff = 24 + segt;
	}
	return 0;
}

static void clear_mem(Z8K *c)
{
	int i;
	for (i = 0; i < 128; i++) {
		if (c->imem[i]) { if (c->dmem[i] == c->imem[i]) c->dmem[i] = NULL; free(c->imem[i]); c->imem[i] = NULL; }
		if (c->dmem[i]) { free(c->dmem[i]); c->dmem[i] = NULL; }
	}
}

/* build the process image from an opened executable */
void exec_map(Z8K *c, Exec *x, char **argv, char **envp)
{
	long toff, doff;
	int i, stkseg = (x->flags & 0x20) ? 0x7F : 0x3F;	/* SF_7FSTK selects segment 0x7F, else the stack is in segment 0x3F */
	clear_mem(c);
	plexus = x->plexus;
	memset(segsz, 0, sizeof segsz);
	memset(segused, 0, sizeof segused);
	memset(c->r, 0, sizeof c->r);
	z8k_epu_reset(c);
	c->fl = 0;
	c->segmode = x->segmented;
	c->sepid = x->sep && !x->segmented;
	toff = x->textoff;
	for (i = 0, doff = toff; i < x->nseg; i++) doff += x->sg[i].code;
	for (i = 0; i < x->nseg; i++) {
		int no = x->segmented ? x->sg[i].no : 0;
		uint8_t *im, *dm;
		int dataoff;
		im = z8k_block(c, 0, no);
		if (c->sepid) dm = z8k_block(c, 1, no); else dm = im;
		if (x->sg[i].code) memcpy(im + x->sg[i].coff * 256, x->file + toff, x->sg[i].code);
		toff += x->sg[i].code;
		if (x->sg[i].doff) dataoff = x->sg[i].doff * 256;
		else if (c->sepid) dataoff = 0;
		else dataoff = x->sg[i].coff * 256 + x->sg[i].code;
		if (x->plexus && c->sepid && x->magic == 0x108) {
			/* 0410: data addresses start at the text size and wrap around 64K in D space */
			uint32_t t = x->sg[i].code, n1 = x->sg[i].data;
			if (t + n1 > 0x10000) { memcpy(dm + t, x->file + doff, 0x10000 - t); memcpy(dm, x->file + doff + (0x10000 - t), t + n1 - 0x10000); }
			else memcpy(dm + t, x->file + doff, n1);
			dataoff = t & 0xFFFF;
		} else if (x->sg[i].data) memcpy(dm + dataoff, x->file + doff, x->sg[i].data);
		doff += x->sg[i].data;
		(void)SG_CODE; (void)SG_DATA; (void)SG_BSS;
		if (x->sg[i].atr & SG_STACK) stkseg = no;
		{
			uint32_t ext = (uint32_t)dataoff + x->sg[i].data + x->sg[i].bssz;
			uint32_t cex = x->sg[i].coff * 256 + x->sg[i].code;
			if (cex > ext) ext = cex;
			ext = (ext + 255) & ~255u;
			segused[no & 127] = 1;
			if (ext > segsz[no & 127]) segsz[no & 127] = ext;
			if (!(x->sg[i].atr & SG_STACK) && (x->sg[i].data || x->sg[i].bssz)) mainseg = no;
		}
	}
	/* stack with argc, argv, envp, strings (see crt0.s) */
	{
		int argc = 0, ne = 0, k;
		size_t strbytes = 0;
		Ad sp;
		uint16_t top = 0xFFFE;
		int ptrsz = x->segmented ? 4 : 2;
		unsigned nptr;
		uint16_t base;
		uint16_t soff;
		while (argv[argc]) argc++;
		while (envp[ne]) ne++;
		for (k = 0; k < argc; k++) strbytes += strlen(argv[k]) + 1;
		for (k = 0; k < ne; k++) strbytes += strlen(envp[k]) + 1;
		strbytes = (strbytes + 1) & ~1u;
		nptr = (argc + 1 + ne + 1) * ptrsz + 2;
		soff = top - strbytes;
		base = (soff - nptr) & ~1u;
		sp.seg = x->segmented ? stkseg : 0;
		sp.off = base;
		gputw(c, sp, argc);
		{
			Ad p = sp; Ad s;
			s.seg = sp.seg; s.off = soff;
			p.off += 2;
			for (k = 0; k < argc + ne; k++) {
				char *str = k < argc ? argv[k] : envp[k - argc];
				if (k == argc) { if (x->segmented) gputl(c, p, 0); else gputw(c, p, 0); p.off += ptrsz; }
				if (x->segmented) gputl(c, p, ((uint32_t)s.seg << 24) | s.off); else gputw(c, p, s.off);
				p.off += ptrsz;
				gwrite(c, s, str, strlen(str) + 1);
				s.off += strlen(str) + 1;
			}
			if (k == argc) { if (x->segmented) gputl(c, p, 0); else gputw(c, p, 0); p.off += ptrsz; }
			if (x->segmented) gputl(c, p, 0); else gputw(c, p, 0);
		}
		if (x->segmented) { c->r[14] = stkseg << 8; c->r[15] = base; }
		else c->r[15] = base;
	}
	if (x->segmented) { c->pcseg = (x->entry >> 24) & 0x7F; c->pc = x->entry & 0xFFFF; }
	else { c->pcseg = 0; c->pc = x->entry & 0xFFFF; }
	c->halted = 0;
}


/* Fetch string number n of a guest pointer array (argv/envp); returns NULL at the terminator. */
static char *gptr_str(Z8K *c, Ad base, int n)
{
	char s[2048];
	Ad p = base;
	if (c->segmode) {
		uint32_t v;
		p.off += n * 4;
		v = ((uint32_t)gw(c, p) << 16) | gw(c, (Ad){ p.seg, p.off + 2 });
		if (v == 0)
			return NULL;
		gstr(c, (Ad){ (v >> 24) & 0x7F, v & 0xFFFF }, s, sizeof s);
	} else {
		uint16_t v;
		p.off += n * 2;
		v = gw(c, p);
		if (v == 0)
			return NULL;
		gstr(c, (Ad){ 0, v }, s, sizeof s);
	}
	return strdup(s);
}

/* Copy a whole guest pointer array into a NULL-terminated host vector. */
static char **gvec(Z8K *c, Ad base, int *count)
{
	char **v = NULL, *s;
	int n = 0;
	while ((s = gptr_str(c, base, n)) != NULL) {
		v = realloc(v, (n + 2) * sizeof *v);
		v[n++] = s;
	}
	if (!v)
		v = malloc(2 * sizeof *v);
	v[n] = NULL;
	*count = n;
	return v;
}

int do_exec(Z8K *c, Ad path, Ad argvp, int haveenv, Ad envp)
{
	char gp[1024], hb[1100], **av, **ev;
	int na, ne = 0, e, i;
	Exec x;
	const char *hp;
	gstr(c, path, gp, sizeof gp);
	hp = hostpath(gp, hb, sizeof hb);
	tmplog("exec %s", gp);
	if (piddir()) pidlog("exec %d %s", gpid(getpid()), gp);
	if (access(hp, X_OK) < 0) return sc_err(c, errno);
	e = exec_open(hp, &x);
	av = NULL;
	for (i = 0; e == ENOEXEC && i < 4; i++) {	/* a text file that starts with #!: the kernel runs the program named there, with the file as its argument */
		char l[256], ip[300], *q, *arg = NULL, **nv;
		size_t n;
		FILE *f = fopen(hp, "rb");
		if (!f) break;
		n = fread(l, 1, sizeof l - 1, f);
		fclose(f);
		l[n] = 0;
		if (n < 3 || l[0] != '#' || l[1] != '!') break;
		if ((q = strchr(l, '\n')) != NULL) *q = 0;
		q = l + 2;
		while (*q == ' ' || *q == '\t')
			q++;
		{ char *w = q; while (*w && *w != ' ' && *w != '\t') w++; if (*w) { *w++ = 0; while (*w == ' ' || *w == '\t') w++; if (*w) arg = w; } }
		if (!*q) break;
		if (!strchr(q, '/')) {	/* no path: /bin, then /usr/bin (seen on the real system: #!sh in /usr/bin/sccsdiff) */
			char t[300];
			snprintf(t, sizeof t, "/bin/%s", q);
			if (access(hostpath(t, hb, sizeof hb), X_OK) < 0) snprintf(t, sizeof t, "/usr/bin/%s", q);
			snprintf(ip, sizeof ip, "%s", t);
		} else
			snprintf(ip, sizeof ip, "%s", q);
		if (!av) av = gvec(c, argvp, &na);
		nv = malloc((na + 4) * sizeof *nv);
		nv[0] = strdup(ip);
		{ int k = 1; if (arg) nv[k++] = strdup(arg); nv[k++] = strdup(gp); for (int j = 1; j < na; j++) nv[k++] = av[j]; free(av[0]); free(av); nv[k] = NULL; av = nv; na = k; }
		snprintf(gp, sizeof gp, "%s", ip);
		hp = hostpath(gp, hb, sizeof hb);
		if (access(hp, X_OK) < 0) { e = errno; break; }
		e = exec_open(hp, &x);
	}
	if (e) return sc_err(c, e);
	/* copy argument and environment strings out of the old image */
	if (!av) av = gvec(c, argvp, &na);
	if (getenv("Z8K_EXEC_TRACE")) {
		fprintf(stderr, "exec %s", gp);
		for (i = 0; i < na; i++) fprintf(stderr, " %s", av[i]);
		fprintf(stderr, "\n");
	}
	ev = haveenv ? gvec(c, envp, &ne) : envv;
	if (x.overlay) {
		/* overlay (N_MAGIC4): replace the code of the running separate I&D
		   program and continue at the overlay entry; data, stack and registers stay */
		if (!c->sepid || x.nseg < 1) { free(x.file); return sc_err(c, ENOMEM); }
		{
			uint8_t *im = z8k_block(c, 0, 0);
			memset(im, 0, 0x10000);
			memcpy(im + x.sg[0].coff * 256, x.file + x.textoff, x.sg[0].code);
			c->pc = x.entry & 0xFFFE;
			c->halted = 0;
		}
		free(x.file);
		for (i = 0; i < na; i++) free(av[i]);
		free(av);
		if (haveenv) { for (i = 0; i < ne; i++) free(ev[i]); free(ev); }
		return 0;
	}
	um_exec(hp);
	exec_map(c, &x, av, ev);
	sig_exec();
	free(x.file);
	for (i = 0; i < na; i++) free(av[i]);
	free(av);
	if (haveenv) { for (i = 0; i < ne; i++) free(ev[i]); free(ev); }
	return 0;
}
