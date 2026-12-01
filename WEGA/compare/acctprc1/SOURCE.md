# acctprc1: the source

`/usr/lib/acct/acctprc1` of WEGA (SCCS `@[$]acctprc1.c	1.2  01/04/83 10:03:28 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/acctprc1.c` is System III's acctprc1.c with the WEGA sccsid in front; not compared.

Not built (owner 2026-12-01, the rule for the acct programs: as acctwtmp): no rule in `src/cmd/acct/Makefile`, no libc
extended. The libc of the original has the fltioc of acctcon2 (frames open) and a 78-byte strncmp, of which no fitting
version exists (findings.json, increment 168).
