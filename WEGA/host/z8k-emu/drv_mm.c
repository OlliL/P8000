/* drv_mm.c - mm, the memory devices (src/uts/dev/mem.c): minor 0 mem (physical memory), 1 kmem (kernel memory), 2 null.
 *
 * With the memory of the machine (the line "memory FILE" of the description, run.c) mem and kmem read and write that
 * image, in the format of a crash dump: the kernel's MMU table in the first 1024 bytes (the segment descriptors at 256,
 * 4 bytes each: base in clicks of 256 bytes, limit, attributes; mmu.h struct segd), the physical memory from byte 1024.
 *   mem   the offset is a physical address: the byte at 1024 + offset; behind the end of the image a bus error (fpbyte)
 *   kmem  the offset is a kernel address, segment << 24 | offset (the name list's form, e.g. _proc 0x0300df58): the
 *         physical address through the descriptor of the segment, as kva.c of /bin/ps reads a dump: a segment above 62
 *         or with CPUI_AT is not mapped; a segment growing down (DIRW_AT) holds the offsets from (256 - limit) << 8, any
 *         other the offsets up to (limit + 1) << 8 (the rule of the hardware's MMU is not documented in this tree)
 * The kernel moves one byte at a time (passc, cpass) and stops at the first byte it cannot reach: the call fails with
 * ENXIO, the offset has moved over the bytes before it (a write: over that byte too). Without the memory of the machine
 * mem and kmem are the backend of their model (an image read as it is), null always is (EOF, writes taken). */
#include "wega.h"

static int mm_open(int e, int mode)
{
	const char *img = run_memory();
	int fd;
	if (devent[e].minor > 1 || !img) return backend_open(e, mode);
	if ((fd = open(img, mode & 3)) < 0) return -errno;
	devent[e].opens++;
	return fd;
}

/* the place in the image of the byte at offset a of mem (kmem 0) or kmem (1): its file offset, -1 a fault */
static off_t mm_place(int fd, int kmem, uint32_t a, off_t size)
{
	uint32_t pa = a;
	if (kmem) {
		unsigned seg = (a >> 24) & 0xff, off = a & 0xffff, attr, lim;
		uint8_t d[4];
		if (seg > 62 || pread(fd, d, 4, 256 + 4 * seg) != 4) return -1;
		attr = d[3];
		if (attr & 0004) return -1;			/* CPUI_AT: not for the CPU */
		if (attr & 0040) {				/* DIRW_AT: growing down */
			lim = (256u - d[2]) << 8;
			if (off < lim) return -1;
		} else {
			lim = ((unsigned)d[2] + 1) << 8;
			if (off > lim) return -1;
		}
		pa = ((uint32_t)(d[0] << 8 | d[1]) << 8) + off;
	}
	if ((off_t)pa + 1024 >= size) return -1;		/* behind the installed memory: a bus error */
	return (off_t)pa + 1024;
}

static int mm_rw(int e, int fd, int wr, uint8_t *buf, int n)
{
	struct stat st;
	off_t off, p;
	int k;
	if (devent[e].minor > 1 || !run_memory()) return -2;	/* the host fd of the model */
	if ((off = lseek(fd, 0, SEEK_CUR)) < 0 || fstat(fd, &st) < 0) return -errno;
	for (k = 0; k < n; k++) {
		if ((p = mm_place(fd, devent[e].minor == 1, (uint32_t)(off + k), st.st_size)) < 0 ||
		    (wr ? pwrite(fd, buf + k, 1, p) : pread(fd, buf + k, 1, p)) != 1) {
			if (lseek(fd, off + k + (wr ? 1 : 0), SEEK_SET) < 0) return -errno;
			return -ENXIO;
		}
	}
	if (lseek(fd, off + n, SEEK_SET) < 0) return -errno;
	return n;
}

const Driver drv_mm = { "mm", mm_open, backend_close, drv_noioctl, mm_rw };
