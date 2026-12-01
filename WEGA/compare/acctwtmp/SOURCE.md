# acctwtmp: the source

`/usr/lib/acct/acctwtmp` of WEGA (SCCS `@[$]acctwtmp.c	1.2  01/04/83 10:05:56 - 87wega3.2`, crt0 3.1 01/04/83):
`src/cmd/acct/acctwtmp.c` is System III's acctwtmp.c (the same as Plexus'). main is equal with masked addresses with
ccv1, ccv1r and ccv1q.

Not built (owner 2026-12-01): no rule in `src/cmd/acct/Makefile`, no libc extended. The libc of the original is libc-v10
(rmdir, write 01/05/83) plus fseek, strncpy and time: strncpy (ccv1r, common/gen/strncpy.c) and time (time.o of the
shipped libc) are exact; fseek/0_3 (ccv1q) has the code of the original but a frame 2 bytes larger (findings.json,
increment 168).
