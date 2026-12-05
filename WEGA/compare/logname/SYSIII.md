# logname against System III

`/usr/bin/logname` of WEGA against `cmd/logname.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]logname.c\t2.1  01/24/83 17:57:30 - 87wega3.2` (the first data behind the crt0 stamp).
- Without LOGNAME: `fprintf(stderr, "LOGNAME not set\n")` before `exit(1)` (System III exits silently).
