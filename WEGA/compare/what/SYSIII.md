# what against System III

`/usr/bin/what` of WEGA against `cmd/sccs/src/what.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]what.c\t2.1  01/26/83 17:15:38 - 87wega3.2` (the first data of the binary) in place of `SCCSID(@(#)what 6.6)`;
  the rest of the source is System III unchanged. The patterns stay `@(#)` and `~|^``.
- `macros.h` (src/head) is included as in System III: its `struct stat Statbuf` is the bss of the original.
