/* drv_fd.c - fd, the floppy disk (src/uts/dev/fd.c): block and raw, the drive in the low two bits of the minor, the format
 * in the upper four; the image of the drive's disk is the model (the runner links it to the disk in the drive) */
#include "wega.h"

/* the blocks of 512 bytes of a floppy by its format (fd.c fdblocks: the upper 4 bits of the minor) */
static const int fdblocks[16] = { 0, 500, 640, 320, 800, 1280, 1440, 1600, 720, 360, 720 };

static int fd_ioctl(Z8K *c, int e, int fd, unsigned cmd, Ad p)	/* fdioctl: SHOWFD, else EINVAL */
{
	int b = fdblocks[(devent[e].minor >> 4) & 15];
	(void)fd;
	if (cmd != (('f' << 8) | 0) || !b) return -EINVAL;
	gputw(c, p, b);
	return 0;
}

const Driver drv_fd = { "fd", backend_open, backend_close, fd_ioctl, NULL };
