# ctags against System III

`/usr/bin/ctags` of WEGA: System III has no ctags. The binary is the one of Zilog (ZEUS 3.21 has the same bytes, with the
SCCS trailer "Zilog Inc"). Measured 2026-12-06.

## The sources

- `ctags.c` 1.2 03/06/83: ctags.c of 3BSD (`usr/src/cmd/ctags.c`; the messages with "Duplicate function in file \"%s\"" and
  "Duplicate function name in files") with the changes of Zilog:
  - the usage `[-awu]` (3BSD: `[-au]`, though -w is there);
  - -u: the fgrep line without blanks (as 4BSD), and after the tags are written `mv %s OTAGS ; sort OTAGS > %s ; rm OTAGS`;
  - `char line[4096]` (3BSD 256);
  - "ctags: too many functions to sort" on stderr;
  - find_funcs: a file whose name ends in `.f` or `.r` goes to the lex scanner of ftags.lex (F_funcs), which calls pfnote
    for each function (4BSD has its own Fortran code, PF_funcs: not taken).
- `ftags.lex` 1.1: a lex scanner with the start conditions FUNC, NAME, REST: a line that starts with program, subroutine,
  function or a typed function (integer, real, complex, character, logical with `*n` of one to three digits, double
  precision with one blank at most) in upper or lower case, the name, the rest of the line. No source of it is known:
  written from the tables of the binary (the DFA decoded and compared state by state; lex of the tree); the names of the
  start conditions, of fline and append are guessed.
- `yywrap.c` 1.1: `return (1)`.
