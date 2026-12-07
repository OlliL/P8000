/*
 * printw and friends
 *
 * 1/26/81 (Berkeley) @(#)printw.c	1.1
 *
 * As the zmenu of WEGA has them (written from the binary): the arguments in registers are passed on as in the
 * printf of the libc of the time (oldlibc printf 0_5.c): _doprnt(fmt, regs, &args, 1, iop).
 */

# include	"curses.ext"

/*
 *	This routine implements a printf on the standard screen.
 */
printw(fmt, a1, a2, a3, a4, a5)
char	*fmt; {

	int	regs[5];

	regs[0] = a1;
	regs[1] = a2;
	regs[2] = a3;
	regs[3] = a4;
	regs[4] = a5;
	return _sprintw(stdscr, fmt, regs[0], regs[1], regs[2], regs[3], regs[4]);
}

/*
 *	This routine implements a printf on the given window.
 */
wprintw(win, fmt, a1, a2, a3, a4, a5)
WINDOW	*win;
char	*fmt; {

	int	regs[5];

	regs[0] = a1;
	regs[1] = a2;
	regs[2] = a3;
	regs[3] = a4;
	regs[4] = a5;
	return _sprintw(win, fmt, regs[0], regs[1], regs[2], regs[3], a5);
}
/*
 *	This routine actually executes the printf and adds it to the window
 *
 *	This is really a modified version of "sprintf".  As such,
 * it assumes that sprintf interfaces with the other printf functions
 * in a certain way.  If this is not how your system works, you
 * will have to modify this routine to use the interface that your
 * "sprintf" uses.
 */
_sprintw(win, fmt, a1, a2, a3, a4, args)
WINDOW	*win;
char	*fmt; {

	FILE	junk;
	char	buf[512];
	int	regs[4];

	junk._flag = _IOWRT + _IOSTRG;
	junk._ptr = buf;
	junk._cnt = 32767;
	regs[0] = a1;
	regs[1] = a2;
	regs[2] = a3;
	regs[3] = a4;
	_doprnt(fmt, regs, &args, 1, &junk);
	putc('\0', &junk);
	return waddstr(win, buf);
}
