/* cover.c - Z8K_COVER=FILE: which instructions each program image executed (the corpus of a program measures with it
   how much of the original its cases reach). A record per image a process ran (at its exec of the next one and at its
   end), appended to FILE as one line: the guest path, then the addresses (hex, segment << 16 | offset) of the first
   word of every instruction executed. A forked child writes its own record. host/tools/cover.py merges them. */
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <unistd.h>
#include "z8k.h"

#define COVER_BITS (1u << 23)	/* 128 segments of 64K */

static const char *cfile;
static Z8K *ccpu;
static char cpath[1024];

static void cover_atexit(void)
{
	if (ccpu) cover_flush(ccpu);
}

void cover_start(Z8K *c, const char *path)
{
	if (!cfile) {
		cfile = getenv("Z8K_COVER");
		if (!cfile) cfile = "";
		if (*cfile) atexit(cover_atexit);
	}
	if (!*cfile) return;
	if (!c->cover) c->cover = calloc(COVER_BITS / 8, 1);
	else memset(c->cover, 0, COVER_BITS / 8);
	snprintf(cpath, sizeof cpath, "%s", path);
	ccpu = c;
}

void cover_flush(Z8K *c)
{
	size_t n = 0, cap = 4096;
	char *b;
	int fd;
	unsigned i;

	if (!c->cover || !*cpath) return;
	b = malloc(cap);
	n = snprintf(b, cap, "%s", cpath);
	for (i = 0; i < COVER_BITS / 8; i++) {
		unsigned bit;
		if (!c->cover[i]) continue;
		for (bit = 0; bit < 8; bit++) {
			if (!(c->cover[i] & (1u << bit))) continue;
			if (n + 16 > cap) b = realloc(b, cap *= 2);
			n += snprintf(b + n, cap - n, " %x", i * 8 + bit);
		}
	}
	b[n++] = '\n';
	fd = open(cfile, O_WRONLY | O_APPEND | O_CREAT, 0644);
	if (fd >= 0) {
		flock(fd, LOCK_EX);
		if (write(fd, b, n) != (ssize_t)n) { /* nothing to do */ }
		flock(fd, LOCK_UN);
		close(fd);
	}
	free(b);
	memset(c->cover, 0, COVER_BITS / 8);
}
