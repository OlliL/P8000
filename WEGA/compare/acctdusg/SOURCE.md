# acctdusg: the source

`/usr/lib/acct/acctdusg` of WEGA (SCCS `@[$]acctdusg.c	1.2  01/04/83 10:00:51 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/acctdusg.c` is System III's acctdusg.c with the WEGA sccsid in front and `switch((int)p)` in swapd (System
III's switch on a pointer does not compile). The own functions are equal with masked addresses with ccv1r, except
inblks (4 bytes).

Not built (owner 2026-12-01, the rule for the acct programs: as acctwtmp): no rule in `src/cmd/acct/Makefile`, no libc
extended. The libc of the original is libc-v13 with endopen 0_5, plus fgets, calloc and strncmp, of which no fitting
version exists (findings.json, increment 168).
