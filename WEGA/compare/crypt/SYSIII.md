# crypt against System III

`/usr/bin/crypt` of WEGA against `cmd/crypt.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]crypt.c\t2.2 10/25/82 13:23:26 - 87wega3.2` (the first data of the binary); the rest of the source is System III unchanged.
- The getpass linked is V7's (sgtty, the standard input when /dev/tty does not open), not the termio one of the shipped libc.
