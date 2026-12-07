# include	"curses.ext"

/*
 *	This routine scrolls the window up a line.
 *
 * 5/11/81 (Berkeley) @(#)scroll.c	1.2
 */
scroll(win)
reg WINDOW	*win; {

	reg char	*sp;
	reg int		i;
	reg char	*temp;

	if (!win->_scroll)
		return ERR;
	temp = win->_y[0];
	for (i = 0; i < win->_maxy - 1; i++)
		win->_y[i] = win->_y[i+1];
	for (sp = temp; sp - temp < win->_maxx; )
		*sp++ = ' ';
	win->_y[win->_maxy - 1] = temp;
	if (win == curscr) {
		putchar('\n');
		if (!NONL)
			win->_curx = 0;
	}
	else
		touchwin(win);
	return OK;
}
