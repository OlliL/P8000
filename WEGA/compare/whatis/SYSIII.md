# whatis against its source

System III has no whatis; `/usr/bin/whatis` of WEGA is Berkeley's (`2BSD/src/whatis.c` of the unix-history-archive;
3BSD, 4BSD and 4.1cBSD have the same code). Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]whatis.c\t1.1  11/01/82 08:28:20 - 87wega3.2` in place of the copyright comment; the rest is 2BSD unchanged.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), the start-up file of 11/82 (crt0.list stamp1), libc-v11.a with
  toupper 0_2 (toupper.c alone, ccv0) and tolower 0_2 (ccv0p) as two modules in place of toupper 0_1 (ex takes both). whatis() has an unreferenced label in front of its first statement (findings.json).
