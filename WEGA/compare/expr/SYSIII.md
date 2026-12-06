# expr against System III

`/usr/bin/expr` of WEGA against `cmd/expr.c` of System III. Measured 2026-12-06.

## Not the System III source

- System III has a hand-written parser (`expres`, `ltoa`, `<regexp.h>`); WEGA's SCCS line names `expr.y 1.2 11/18/83`,
  and the binary has yyparse with the debug strings of the yaccpar. The source is V7 `expr.y` (the same in 32V, 3BSD),
  built by the yacc of WEGA (`src/cmd/Makefile`: y.tab.c -> expr.c).
- What System III changed is not in WEGA: negative operands for arithmetic, `ltoa`, the error prefix `expr: `.

## WEGA's own (against V7 expr.y)

- The SCCS line `@[$]expr.y\t1.2  11/18/83 15:57:11 - 87wega3.2` in a `%{ %}` block at the top.
- YYSTYPE is `%union { char *s; }`: `%token <s> A_STRING` on a line of its own (after `SUBSTR LENGTH INDEX NOARG MATCH`),
  `%type <s> expr`, `yylval.s = p` in yylex.
- `operators[i]` in yylex (V7: `operator[i]`, which does not compile).
- `case LEQ: i = i<=0` in rel (V7: `i>=0`, the bug of V7; 4.2BSD and Ultrix fixed it the same way).
- `char *ltoa();` of System III expr.c behind `long atol();`, never used (it gives ccvm the symbol entry that moves the
  register word from advance to compile, `findings.json`).
- Built by ccvm (crt0 3.2 11/18/83) with the shipped libc.
