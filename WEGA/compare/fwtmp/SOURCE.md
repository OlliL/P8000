# fwtmp: the source

`/usr/lib/acct/fwtmp` of WEGA (SCCS `@[$]fwtmp.c	1.2  01/04/83 10:06:23 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/fwtmp.c` is System III's fwtmp.c with the WEGA sccsid in front. main and inp are equal with masked
addresses with ccv1r.

Not built (owner 2026-12-01, the rule for the acct programs: as acctwtmp): no rule in `src/cmd/acct/Makefile`, no libc
extended. The libc of the original is libc-v13 plus fgets (in front of rdwr, 122 bytes) and ctime+getenv (1286 bytes, as
in wtmpfix); neither exists in a fitting version (findings.json, increment 168).
