# oldcurses: libcurses-v1.a in .., the screen library of zmenu (WEGA 3.1, no SCCS lines), by v0 (ccv0) with the stdio.h of
# ../../head/oldv7. WEGA's /usr/lib/libcurses.a is the later 4.2BSD one (../libcurses).
#
# The sources are the curses of 4.1cBSD (usr/src/usr.lib/libcurses of the unix-history-archive: curses.h, curses.ext,
# cr_ex.h and the members) in an older state, between 4BSD and 4.1cBSD, as zmenu has it (written from the binary):
#   addch.c    no wrefresh before scroll at the bottom of a scrolling window
#   cr_put.c   plod: the character under the cursor only when outline, outcol are not in front of the window
#   cr_tty.c   the tables of 4.1cBSD (MS, UC), the code of 4BSD: no XTABS in gettmode, no sg/ug in zap, no getcap
#   newwin.c   that of 4BSD without win->_flags = 0 in makenew
#   printw.c   the arguments in registers passed on as the printf of the time does (oldlibc printf 0_5.c)
#   refresh.c  the clear of the screen sets ly, lx, curscr->_curx, curscr->_cury one by one; curscr loses _STANDOUT too
#   scroll.c   no win->_cury--; a window other than curscr is touched (touchwin)
#   cr_tty.c   tspace[256] (as 2.9BSD)
#   overwrite.c that of vnews and vls (07/82): the rectangle common to both windows, as overlay of 4.1cBSD (not in zmenu)
# The order of the archive is the order of the members in zmenu (overwrite.o: that of vnews).
#
#   make        ../libcurses-v1.a
#   make clean

CCV0 = ccv0
# the symbol order of the PLZ assembler (the old cas, -:a-H): the commons of curses.o in the bss, the global symbols
PLZ = -:a-H
AR = ar
CFLAGS = -O -I../../head/oldv7
OBJS = clear.o endwin.o initscr.o cr_tty.o delwin.o longname.o newwin.o overwrite.o printw.o addstr.o addch.o clrtoeol.o move.o \
	standout.o refresh.o cr_put.o erase.o scroll.o curses.o touchwin.o

all: ../libcurses-v1.a

../libcurses-v1.a: $(OBJS)
	rm -f $@
	$(AR) r $@ $(OBJS)

$(OBJS): curses.h curses.ext

.c.o:
	$(CCV0) $(PLZ) $(CFLAGS) -c $<

clean:
	rm -f ../libcurses-v1.a $(OBJS)

.PHONY: all clean
