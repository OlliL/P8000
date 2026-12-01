# accton: the source

`/usr/lib/acct/accton` of WEGA (SCCS `@[$]accton.c	1.2  01/04/83 10:02:56 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/accton.c` is System III's accton.c with the WEGA sccsid in front and a `perror("accton error:")` after the
messages of stat, "acctg not on" and "acctg not off" (the strings of the original; none after setuid). Built by ccv1r,
libc-v10 extended by the members of libc-v13 it takes (scanf, doscan 0_3, ungetc 0_2, ctype_, tolower 0_1, strncpy 0_3, acct, getuid, setuid; owner 2026-12-01), the old crt0. Byte-identical. The corpus: `tests.txt` (5 cases).
