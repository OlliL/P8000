static char sccsid[] = "@[$]getty.c\t2.5  01/03/84 08:13:27 - 87wega3.2";

/*
 * getty -- adapt to terminal speed on dialup, and call login
 *	
 *	invoked as "/etc/getty name type delay" where
 *		name :  character  string (length <= 14) e.g. tty3
 *		type :  single character
 *		delay : number of seconds to complete getty before
 *			sudden death and hang-up. A non-zero value
 *			implies a dial-up line
 */

#include <termio.h>
#include <ctype.h>
#include <signal.h>
#include <fcntl.h>
#include <utmp.h>
#include <sys/utsname.h>

#define XONLY '!'
#define TTYPE *argv[2-argp]
#define TDELAY argv[3-argp]
#define NARGS argc+argp

#define UTMP "/etc/utmp"
#define WTMP "/usr/adm/wtmp"

struct termio tmode;

struct	tab {
	char	tname;		/* this table name */
	char	nname;		/* successor table name */
	unsigned short	iiflag;		/* initial input mode */
	unsigned short	ioflag;		/* initial output mode */
	unsigned short	icflag;		/* initial control mode */
	unsigned short	ilflag;		/* initial local mode */
	unsigned short	fiflag;		/* final input mode */
	unsigned short	foflag;		/* final output mode */
	unsigned short	fcflag;		/* final control mode */
	unsigned short	flflag;		/* final local mode */
	char	line;			/* line discipline */
	char	*message;	/* login message */
} itab[] = {

/* table '0'-1-2-'3' 300,150,110,1200 */

	'0', 1,
	0, OPOST,
	B1200|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B300|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	1, 2,
	0, OPOST,
	B300|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B1200|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	2, 3,
	0, OPOST,
	B150|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B150|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	3, '0',
	0, OPOST,
	B110|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B110|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	'-', '-',
	0, OPOST|CR1|ONLRET,
	B110|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IUCLC|IXON, OPOST|CR1|OLCUC|ONLCR|TAB3,
	B110|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|XCASE|ECHO|ECHOK,
	0,
	"\n\r",
	'1', '1',
	0, OPOST|CR1|ONLRET,
	B150|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|IXON, OPOST|CR1|ONLRET|FF1|TAB1,
	B150|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOK,
	0,
	"\n\r\033:\006\006\017",
	'2', '2',
	0, OPOST,
	B9600|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B9600|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	'3', '5',
	0, OPOST,
	B1200|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B1200|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	'5', '3',
	0, OPOST,
	B300|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B300|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	'4', '4',
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B300|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B300|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOK,
	0,
	"\n\r",
	'6', '6',
	0, OPOST,
	B2400|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	B2400|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r",
	'7', '7',
	0, OPOST,
	EXTA|CREAD|CS8|CSTOPB|HUPCL, ECHOK,
	IGNPAR|ISTRIP|ICRNL|IXON, OPOST|ONLCR|TAB3,
	EXTA|CREAD|CS8|CSTOPB|HUPCL, ISIG|ICANON|ECHO|ECHOE|ECHOK,
	0,
	"\n\r"
};

#define	NITAB	sizeof itab/sizeof itab[0]

char	name[16];
char	*line;
char	*ttype;
char	buf[100];
int	crmod;
int	upper;
int	lower;
int	bailout();
int	hupclr();
int	stin;	/* standard input file */
int	stout;	/* standard output file */
int	sterr;	/* diagnostic output file */
char	*ttyname();
char	*strrchr();
char	rline[20]="/dev/";
char	*line;

char partab[] = {
	0001,0201,0201,0001,0201,0001,0001,0201,
	0202,0004,0003,0205,0005,0206,0201,0001,
	0201,0001,0001,0201,0001,0201,0201,0001,
	0001,0201,0201,0001,0201,0001,0001,0201,
	0200,0000,0000,0200,0000,0200,0200,0000,
	0000,0200,0200,0000,0200,0000,0000,0200,
	0000,0200,0200,0000,0200,0000,0000,0200,
	0200,0000,0000,0200,0000,0200,0200,0000,
	0200,0000,0000,0200,0000,0200,0200,0000,
	0000,0200,0200,0000,0200,0000,0000,0200,
	0000,0200,0200,0000,0200,0000,0000,0200,
	0200,0000,0000,0200,0000,0200,0200,0000,
	0000,0200,0200,0000,0200,0000,0000,0200,
	0200,0000,0000,0200,0000,0200,0200,0000,
	0200,0000,0000,0200,0000,0200,0200,0000,
	0000,0200,0200,0000,0200,0000,0000,0201
};

struct tab *tabp;

main(argc, argv)
char **argv;
{
	int argp=0;
	char tname;
	struct utsname un;

	signal (SIGALRM, bailout);
	signal (SIGHUP, hupclr);
	stout = -1;

	if(isatty(0))
	{
		line=ttyname(0);
		argp++;
	}
	else
	{
		close(0);
		if(argc==1)
			err(300);
		line=rline;
		strcat (line, argv[1]);
	}

/* updates to wtmp etc. */
	rmut();

/* If the term type arg is special, exit only,
   this is so you can update utmp without spawning 
   an open line
*/
	if(TTYPE == XONLY) hangup(line, (NARGS>3 ? atoi (TDELAY) : 2));

/* check for existence of line */

	if(access(line,0) != 0)	err(300);
	chown(line,0,0);
	chmod(line,0622);


	switch(stin=open(line,O_RDWR)){
		case -1:
			err(300);
		case 0:	/*no file descriptors before this*/
			break;
		default:
			close(stin);
	}

	close(1);
	close(2);
	stout=dup(0);
	sterr=dup(0);

	/* get terminal class from second argument */
	tname = (NARGS > 2 ? TTYPE : '0');
	uname(&un);

	/* set alarm from third argument; zero implies no hangup;
		non-zero: seconds to complete before hangup (typically 60) */
	alarm (NARGS>3 ? atoi (TDELAY) : 0);

	for (;;) {
		for(tabp = itab; tabp < &itab[NITAB]; tabp++)
			if(tabp->tname == tname)
				break;
		if(tabp >= &itab[NITAB])
			tabp = itab;
		tmode.c_iflag=tabp->iiflag;
		tmode.c_oflag=tabp->ioflag;
		tmode.c_cflag=tabp->icflag;
		tmode.c_lflag=tabp->ilflag;
		tmode.c_line = tabp->line;
		tmode.c_cc[VINTR] = CINTR;
		tmode.c_cc[VQUIT] = CQUIT;
		tmode.c_cc[VERASE] = CERASE;
		tmode.c_cc[VKILL] = CKILL;
		tmode.c_cc[VMIN] = 1;
		tmode.c_cc[VTIME] = 1;
		ioctl(0, TCSETAF, &tmode);
		ttype = gettype(line);
		strcpy(buf, getcl(ttype));
		strcat(buf, tabp->message);
		strcat(buf, un.nodename);
		strcat(buf, " login: ");
#ifndef UGETTY
		puts(buf);
#endif
		if(getname()) {
			tmode.c_iflag=tabp->fiflag;
			tmode.c_oflag=tabp->foflag;
			tmode.c_cflag=tabp->fcflag;
			tmode.c_lflag=tabp->flflag;
			tmode.c_cc[VINTR] = CINTR;
			tmode.c_cc[VQUIT] = CQUIT;
			tmode.c_cc[VERASE] = CERASE;
			tmode.c_cc[VKILL] = CKILL;
			tmode.c_cc[VEOF] = CEOF;
			tmode.c_cc[VEOL] = CNUL;
			if(crmod) {
				tmode.c_iflag |= ICRNL;
				tmode.c_oflag |= ONLCR;
				tmode.c_oflag &= ~ONLRET;
			}
			if(upper) {
				tmode.c_iflag |= IUCLC;
				tmode.c_oflag |= OLCUC;
				tmode.c_lflag |= XCASE;
			}
			if(lower) {
				tmode.c_iflag &= ~IUCLC;
				tmode.c_oflag &= ~OLCUC;
				tmode.c_lflag &= ~XCASE;
			}
			ioctl(0, TCSETAF, &tmode);
#ifndef UGETTY
			if ((tabp->ilflag&ECHO) == 0)
				putchr('\n');
#endif
			execl("/etc/login","login",name,(NARGS>3?TDELAY:"60"),0);
			err(300);
		}
		tname = tabp->nname;
		sleep(2);
	}
}

getname()
{
	register char *np;
	register c;
	char cs;

	crmod = 0;
	upper = 0;
	lower = 0;
	np = name;
	for (;;) {
		if (read(0, &cs, 1) <= 0)
			err(10);
		if ((c = cs&0177) == 0)
			return(0);
		if (c==CEOF)
			err(6);
		if (c=='\r' || c=='\n' || np >= &name[16])
			break;
		if (c==CERASE) {
#ifndef UGETTY
			putchr('\b');
			putchr(' ');
			putchr('\b');
#endif
			if (np > name)
				np--;
			continue;
		}
		if (c==CKILL) {
#ifndef UGETTY
			putchr('\r');
			putchr('\n');
#endif
			np = name;
			continue;
		}
#ifndef UGETTY
		if ((tabp->ilflag&ECHO) == 0)
			putchr(c);
#endif
		if (islower(c))
			lower++;
		else if (isupper(c)) {
			upper++;
			c = _tolower(c);
		} else if(c == ' ')
			c = '_';
		*np++ = c;
	}
	*np = 0;
	if (c == '\r')
		crmod++;
	return(1);
}

puts(as)
char *as;
{
	register char *s;
	if (stout == -1)  /* error case only */
		err(300);

	s = as;
	while (*s)
		putchr(*s++);
}

putchr(cc)
{
	char c;
	c = cc;
	c |= partab[c&0177] & 0200;
	write(stout, &c, 1);
}
hangup(line, delay)
char *line;
int delay;
{
	if(delay == 0) exit(0);
	signal(SIGHUP, SIG_DFL);
	alarm(delay);
	open(line, O_RDWR);
	bailout();
}
bailout ()
{
		tmode.c_cflag = B0|HUPCL;
		ioctl(0, TCSETA, &tmode);
		exit(1);
}
utscan(utf,lnam)
register utf;
char *lnam;
{
	register i;
	struct utmp wtmp;

	lseek(utf, (long)0, 0);
	while(read(utf, (char *)&wtmp, sizeof(wtmp)) == sizeof(wtmp))
	{
		for(i=0; i<8; i++)
			if(wtmp.ut_line[i] != lnam[i])
				goto contin;
		lseek(utf, -(long)sizeof(wtmp), 1);
		return(1);
		contin:;
	}
	return(0);
}

rmut()
{
	register utf, i;
	struct utmp wtmp;
	char *lnam;

	lnam = strrchr(line,'/') + 1;

	for(i=0; i<8; i++)
	{
		wtmp.ut_name[i] = '\0';
		wtmp.ut_line[i] = lnam[i];
	}
	time(&wtmp.ut_time);

	utf = open(UTMP, O_RDWR|O_CREAT, 0644);
	if(utscan(utf,lnam) != 0)
		write(utf, &wtmp, sizeof(wtmp));
	else
	{
		fcntl(utf, F_SETFL, fcntl(utf, F_GETFL, 0) | O_APPEND);
		write(utf, &wtmp, sizeof(wtmp));
	}

	close(utf);
	utf = open(WTMP, O_WRONLY|O_CREAT|O_APPEND);
	write(utf, &wtmp, sizeof(wtmp));
	close(utf);
}
err(secs)
int secs;
{
	sleep(secs);
	exit(9);
}
hupclr(){
	err(0);
}
