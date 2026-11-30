# icheck: the source

`/etc/icheck` of WEGA (SCCS `@[$]icheck.c	1.2  03/11/83 14:31:42 - 87wega3.2`) is the icheck.c of V7
(unix-history-archive, `V7/usr/src/cmd/icheck.c`; System III has none), built by ccv1 with libc-v6 (atol 0_1 and l3 0_2
added for it, owner 2026-11-30). Byte-identical, measured 2026-11-30.

## WEGA's own

- The SCCS line.
- pass1: a FIFO (IFIFO) is a known mode: not counted, its blocks checked; another mode gives "bad file mode I=%u"
  (V7: "bad mode %u").
- The block numbers are compared and divided signed, as V7 does with its `long` daddr_t: WEGA's sys/param.h makes
  daddr_t `unsigned long`, so the rebuild writes `long` (chk `bno`, duped `d`, makefree `f`, `d`) and `(long)` casts on
  `s_fsize` (check, chk, makefree). The same as df alloc.

The corpus: `tests.txt` (9 cases).
