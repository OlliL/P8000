# expand against its source

System III has no expand; `/usr/bin/expand` of WEGA is Berkeley's, the version of 2BSD (`2BSD/src/expand.c` of the
unix-history-archive; 4.1cBSD and later compare with `tabstops[nstops-1]`, 2BSD and WEGA with `tabstops[nstops]`).
Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]expand.c\t1.1  11/01/82 08:19:09 - 87wega3.2` in place of the copyright comment; the rest is 2BSD unchanged.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), the start-up file of 11/82 (crt0.list stamp1), libc-v11.a.
