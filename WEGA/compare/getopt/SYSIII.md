# getopt against System III

`/usr/bin/getopt` of WEGA against `cmd/getopt.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]getopt.c\t2.1  07/28/82 14:18:26 - 87wega3.2` (the first data of the binary); the rest of the source is System III unchanged.
- getopt(3) and fputc of the libc of 07/82 lie right behind main (libc-v1: getopt 0_2, fputc 0_2, both ccv0 with the oldv7 stdio.h).
