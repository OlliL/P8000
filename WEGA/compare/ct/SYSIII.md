# ct against System III

`/usr/bin/ct` of WEGA against `cmd/ct.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line ` @[$]ct.c\t2.1 07/27/83 11:27:30 -87wega3.2` (System III has none; a blank in front, none in front of
  87wega3.2) in front of the comment.
- `legal[] = "ATD,&%0123456789-*:#;e<w=f/? "`: the characters of a Hayes modem (ATD, comma, &, %, /, ?, the blank) are
  legal in a number (System III: `"0123456789-*:#;e<w=f"`).
- `char Lbuf[128]` in gdev (System III: 80).
- `<setret.h>`, `ret_buf env`, setret and longret for setjmp.h, jmp_buf, setjmp and longjmp (WEGA's names).
- Built by ccv1 (crt0 3.2 07/27/83), oldv7, libc-v9 (getgrgid, getgrent, getopt, fputc, strchr, setpgrp added; gets in
  front of ungetc).
