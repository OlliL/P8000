# head against System III

`/usr/bin/head` of WEGA: System III has no head. Measured 2026-12-06.

## The source

- `usr/src/cmd/head.c` of 3BSD (4BSD the same with a Berkeley sccsid) with the SCCS line of WEGA
  `@[$]head.c\t1.1  11/18/83 13:26:37 - 87wega3.2` in front; the global argc and the unused argp of 3BSD are kept (2.9BSD
  has neither).
- Built by ccvm with the libc of the system (-lc), byte-identical at the first build.
