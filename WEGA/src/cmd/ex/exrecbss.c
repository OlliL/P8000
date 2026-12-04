/*
 * exrecbss.c - the common data of ex2.13recover up to nb, then pkill (as exbss.c for ex; the name is a guess). Linked first
 * behind crt0, it gives the order of the commons (the linker allocates them in the order of their first mention); no code, no
 * data. Only the places in front of pkill are listed: in the original pkill (char *pkill[2], ex.h) lies behind nb, ours (the
 * order of the PLZ assembler, exrecover.o) puts it in front of it (hash slot 941 displaced; no source form moves it, see
 * host/OLDCC_LOG.md 2026-12-04). The sizes are those of the declarations in exrecover.c and the headers of ex.
 * To be analysed again in increment 172 (dc-plz-order) with all witnesses.
 */
int	ichanged;
int	tchng;
int	endcore;
int	iblock;
char	linebuf[512];
int	oblock;
int	undkind;
char	tspace[256];
int	dirtcnt;
int	aoftspace;
int	outline;
char	obuf[512];
int	NONL;
int	hush;
char	options[432];
int	oprompt;
int	DO;
int	EO;
int	HO;
int	io;
int	SO;
char	tty[6];
int	hitin2;
int	addr1;
int	addr2;
int	ruptible;
int	vcatch;
int	globp;
int	bestfd;
int	cntodd;
int	LINES;
int	tfile;
int	cntln;
int	tline;
int	UP;
int	intty;
int	iblock2;
int	XX;
int	IP;
char	names[54];
int	nleft;
int	Pline;
int	fendcore;
int	inglobal;
int	endline;
int	shudclob;
int	UPPERCASE;
int	cntnull;
int	destcol;
int	ppid;
int	rpid;
int	normtty;
int	DA;
int	pid;
int	OCOLUMNS;
int	MA;
int	MI;
int	TA;
int	die;
int	TI;
int	CA;
int	EI;
char	H[386];
char	ttytype[16];
int	undap1;
char	direct[32];
int	unddel;
int	unddol;
int	oldhup;
int	input;
int	DB;
char	nb[512];
char	pkill[4];
