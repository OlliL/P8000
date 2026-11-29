/* drv_mm.c - mm, the memory devices (src/uts/dev/mem.c): minor 0 mem (physical memory), 1 kmem (kernel memory), 2 null.
 *
 * With the memory of the machine (the line "memory FILE" of the description, run.c) mem and kmem read and write that
 * image, in the format of a crash dump: the kernel's MMU table in the first 1024 bytes (the segment descriptors at 256,
 * 4 bytes each: base in clicks of 256 bytes, limit, attributes; mmu.h struct segd), the physical memory from byte 1024.
 *   mem   the offset is a physical address: the byte at 1024 + offset; behind the end of the image a bus error (fpbyte)
 *   kmem  the offset is a kernel address, segment << 24 | offset (the name list's form, e.g. _proc 0x0300df58): the
 *         physical address (base << 8) + offset through the descriptor of the segment, by the rules of the MMU
 *         (U8010 data sheet, tmp/cpu_docs/U8010-MMU: 3.1.2, 3.1.3, 5.4): a segment holds the offsets 0 .. 256 N + 255
 *         (N the limit field), with DIRW (growing down) 256 N .. 65535; CPUI (no CPU access) and EXC (execute only)
 *         refuse every data access, RD (read only) the writes; a segment above the 64 descriptors of the dump has none.
 *         (The write warning of the lowest block of a DIRW segment suppresses nothing: the byte is written.)
 * The kernel moves one byte at a time (passc, cpass) and stops at the first byte it cannot reach: the call fails with
 * ENXIO, the offset has moved over the bytes before it (a write: over that byte too). Without the memory of the machine
 * mem and kmem are the backend of their model (an image read as it is), null always is (EOF, writes taken). */
#include "wega.h"

static int mm_open(int e, int mode)
{
	const char *img = run_memory();
	int fd;
	if (devent[e].minor == 2 && !devent[e].model[0]) {	/* null: always there */
		if ((fd = open("/dev/null", mode & 3)) < 0) return -errno;
		devent[e].opens++;
		return fd;
	}
	if (devent[e].minor > 1 || !img) return backend_open(e, mode);
	if ((fd = open(img, mode & 3)) < 0) return -errno;
	devent[e].opens++;
	return fd;
}

/* the place in the image of the byte at offset a of mem (kmem 0) or kmem (1), read or write (wr): its file offset, -1 a
   fault */
static off_t mm_place(int fd, int kmem, int wr, uint32_t a, off_t size)
{
	uint32_t pa = a;
	if (kmem) {
		unsigned seg = (a >> 24) & 0xff, off = a & 0xffff, attr;
		uint8_t d[4];
		if (seg > 63 || pread(fd, d, 4, 256 + 4 * seg) != 4) return -1;
		attr = d[3];
		if (attr & (0004 | 0010)) return -1;		/* CPUI_AT, EXC_AT: no data access of the CPU */
		if ((attr & 0001) && wr) return -1;		/* RD_AT: read only */
		if (attr & 0040) {				/* DIRW_AT: growing down, the offsets from 256 N */
			if ((off >> 8) < d[2]) return -1;
		} else if ((off >> 8) > d[2])			/* the offsets up to 256 N + 255 */
			return -1;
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
	off_t p0 = 0;
	int psz = 0, np = 0;
	uint8_t hide[256];
	if (devent[e].minor > 1 || !run_memory()) return -2;	/* the host fd of the model */
	if (!wr) {
		ktab_sync();	/* this process's own entry up to date (its time) */
		if (!ktab_view(&p0, &psz, &np, hide, 256)) np = 0;	/* the live entries this process does not see */
	}
	if ((off = lseek(fd, 0, SEEK_CUR)) < 0 || fstat(fd, &st) < 0) return -errno;
	for (k = 0; k < n; k++) {
		if ((p = mm_place(fd, devent[e].minor == 1, wr, (uint32_t)(off + k), st.st_size)) < 0 ||
		    (wr ? pwrite(fd, buf + k, 1, p) : pread(fd, buf + k, 1, p)) != 1) {
			if (lseek(fd, off + k + (wr ? 1 : 0), SEEK_SET) < 0) return -errno;
			return -ENXIO;
		}
		if (np && p >= p0 && p < p0 + (off_t)np * psz && hide[(p - p0) / psz]) buf[k] = 0;
	}
	if (lseek(fd, off + n, SEEK_SET) < 0) return -errno;
	return n;
}

const Driver drv_mm = { "mm", mm_open, backend_close, drv_noioctl, mm_rw };
