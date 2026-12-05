# checkeq against System III

`/usr/bin/checkeq` of WEGA against `cmd/checkeq.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]checkeq.c\t2.1  01/19/83 23:23:19 - 87wega3.2` (the first data of the binary); the rest of the source is System III unchanged.
- The fgets linked has a frame word more than every compiler gives (libc-v3, fgets 0_4, cut from this program).
