# ptx against System III

`/usr/bin/ptx` of WEGA against `cmd/ptx.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]ptx.c\t2.1  07/24/82 02:42:23 - 87wega3.2` (System III has none) in front of the includes.
- The default ignore file `DEFLTX` is `/usr/lib/cref/eign` (System III: `/usr/lib/eign`); WEGA has no /usr/lib/eign.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), libc-v1.a (calloc 0_1 and mktemp 0_2 added for it).
