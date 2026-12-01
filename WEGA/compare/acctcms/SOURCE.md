# acctcms: the source

`/usr/lib/acct/acctcms` of WEGA (SCCS `@[$]acctcms.c	1.2  01/04/83 09:37:35 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/acctcms.c` is System III's acctcms.c with the WEGA sccsid in front, with expand.c of System III's acct/lib
(`src/cmd/acct/lib`). acctdef.h defines KCORE only for pdp11 and vax: the Z8000 form is not known.

Not built (owner 2026-12-01, the rule for the acct programs: as acctwtmp): no rule in `src/cmd/acct/Makefile`, no libc
extended. The libc of the original has fltioc (the one of acctcon2, frames open) and a 78-byte strncmp, of which no
fitting version exists (findings.json, increment 168).
