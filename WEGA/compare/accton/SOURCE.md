# accton: the source

`/usr/lib/acct/accton` of WEGA (SCCS `@[$]accton.c	1.2  01/04/83 10:02:56 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/accton.c` is System III's accton.c with the WEGA sccsid in front and a `perror("accton error:")` after the
messages of stat, "acctg not on" and "acctg not off" (the strings of the original; none after setuid). Built by ccv1r,
libc-v13 with acct, getuid, setuid (owner 2026-12-01), the old crt0. Byte-identical. The corpus: `tests.txt` (5 cases).
