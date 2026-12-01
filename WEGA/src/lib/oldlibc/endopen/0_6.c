/* endopen 0_6 (libc-v13, shut 11/82): 0_5 with mode[0] = 'a' for "rw" and "wr", and the create of 0_3 (no umask, no chmod) */
#include	<stdio.h>
#include	<errno.h>

FILE *
_endopen (file, mode, iop)
char *file, *mode;
register FILE *iop;
{
	extern int errno;
	register int rw;
	register int f;

	if (iop == NULL)
		return NULL;

	if ((mode[0] == 'r' && mode[1] == 'w') ||
	    (mode[0] == 'w' && mode[1] == 'r')) {
		mode[0]='a';
		mode[1]='+';
	}

	rw = mode[1] == '+';

	switch (*mode) {

	case 'w':
		f = create (file, rw);
		break;

	case 'a':
		if ((f = open (file, rw? 2: 1)) < 0) {
			if (errno == ENOENT)
				f = create (file, rw);
		}
		lseek (f, 0L, 2);
		break;

	case 'r':
		f = open (file, rw? 2: 0);
		break;

	default:
		return NULL;
	}

	if (f < 0)
		return NULL;

	iop->_cnt = 0;
	iop->_file = f;

	if (rw)
		iop->_flag |= _IORW;
	else if (*mode == 'r')
		iop->_flag |= _IOREAD;
	else
		iop->_flag |= _IOWRT;

	return iop;
}

static int
create (file, rw)
register char *file;
int rw;
{
	register int f;

	f = creat (file, 0666);
	if (rw && f >= 0) {
		close (f);
		f = open (file, 2);
	}
	return f;
}
