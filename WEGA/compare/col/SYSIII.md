# col against System III

`/usr/bin/col` of WEGA against `cmd/col.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]col.c\t2.1  07/23/82 22:31:27 - 87wega3.2` in place of `char *xxxvers = "@(#)col.c\t1.4"`; the rest is System III unchanged.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), libc-v1.a. emit has an unreferenced label in front of its first statement (the reload of `s`; findings.json).
