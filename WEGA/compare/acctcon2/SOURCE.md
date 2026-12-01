# acctcon2: the source

`/usr/lib/acct/acctcon2` of WEGA (SCCS `@[$]acctcon2.c	1.2  01/04/83 09:59:16 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/acctcon2.c` is System III's acctcon2.c with the WEGA sccsid in front (`ctmp.h` of System III beside it).
main is equal with masked addresses with ccv1r.

Not built (owner 2026-12-01, as acctwtmp): no rule in `src/cmd/acct/Makefile`, no libc extended. The libc of the
original is libc-v13 plus fltioc (in front of rdwr) and atof, ecvt, pow10 (after ungetc; the objects of the shipped
libc, exact). fltioc by ccv1l with the oldv7 stdio.h and three source forms has the size and the code of the original,
but every frame 2 bytes larger (findings.json, increment 168).
