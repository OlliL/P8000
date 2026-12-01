# wtmpfix: the source

`/usr/lib/acct/wtmpfix` of WEGA (SCCS `@[$]wtmpfix.c	1.2  01/04/83 10:06:59 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/wtmpfix.c` is System III's wtmpfix.c with the WEGA sccsid in front. Every own function is equal with
masked addresses with ccv1q (also ccv1, ccv1l, ccv1c; not ccv1r).

Not built (owner 2026-12-01, the rule for the acct programs: as acctwtmp): no rule in `src/cmd/acct/Makefile`, no libc
extended. The libc of the original is libc-v10 plus ftell (in front of rdwr), ctime, getenv, calloc, ctype_, mktemp,
getpid; ctime+getenv and calloc exist in no fitting version (findings.json, increment 168).
