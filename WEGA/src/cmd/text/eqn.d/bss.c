/*
 * bss.c - the common data of eqn in the order of /usr/bin/eqn (the name is a guess; as bss.c of neqn; ebase lies behind rfont here). Included by e.y
 * in front of e.h, so that e.o, the first module, mentions every common first: the linker allocates them in the order of
 * their first mention. No code, no data. The commons the headers do not declare stand here by their size only; the
 * declaration in the sources is the comment.
 * The order is that of the PLZ assembler (the old cas -H) but for yyv and keytbl, which the original has one place
 * further down (increment 172); until that is understood this file sets the order and eqn is built without -H.
 */
#include <stdio.h>

int	eqnreg;
int	fromflg;
int	yyval;	/* YYSTYPE yyval */
int	lp[80];
int	yyv[150];	/* YYSTYPE yyv[YYMAXDEPTH] */
int	dbg;
int	ps;
int	yylval;	/* YYSTYPE yylval */
int	ct;
int	eht[100];
int	lfont[100];
int	rfont[100];
int	ebase[100];
int	ft;
FILE	*curfile;
int	used[100];
int	ifile;
char	**svargv;
int	linect;
int	lastchar;
int	eqline;
int	svargc;
int	eqnht;
int	noeqn;
char	in[1200];	/* char in[MAXLINE] */
char	ibuf[700];	/* char ibuf[PUSHBACK+SSIZE] */
int	deftbl[100];	/* tbl *deftbl[TBLSIZE] */
int	sp;
int	keytbl[100];	/* tbl *keytbl[TBLSIZE] */
char	token[400];	/* char token[SSIZE] */
int	restbl[100];	/* tbl *restbl[TBLSIZE] */
char	cs[420];
int	psp;
int	csp;
int	lf;
int	rf;
