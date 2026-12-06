# timex against System III

`/usr/bin/timex` of WEGA against `cmd/sa/timex.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]timex.c\t1.2  02/17/83 15:46:31 - 87wega3.2` (System III has none) in front of the includes.
- `<nlist.h>` of WEGA (`nl_name` a pointer, `nl_value` a long) instead of `<a.out.h>`; `setup[]` without the `#ifdef vax`
  and `pdp11` variants, ended by an entry with the name `""`; `nlist("/wega", setup)`.
- One more line of the report: `disk3 I/O` (`ia[3]`), behind disk2.
- `struct iostat` of the System III `sys/elog.h` in the file: WEGA has no `sys/elog.h` (a guess on where the
  declaration stood; the bytes do not tell).
- Only timex of the System III directory `sa` is on WEGA (no sadc, sar, sag): `src/cmd/timex.c`.
- Built by ccv1 (crt0 3.1 02/17/83), oldv7, libc-v9.
