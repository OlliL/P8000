# acctcom against System III

`/usr/bin/acctcom` of WEGA against `cmd/acct/acctcom.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]acctcom.c\t1.2  01/24/83 16:42:25 - 87wega3.2` in front of the comment.
- `getgrnam` for -g with a group name (System III declares and calls `getgrname`, which no library has).
- Linked with `lib/a1.a` (every module by ccv1l, as acctcon1), whose cat, regex, regcmp, substr are WEGA's of libPW
  (the Z8000 forms: cat and regex with the registers and the stack of the variable arguments, `_cat`, `_zregex`;
  substr without its Sccsid); regex.c as of 01/83: `alp`, `aep` of __advance and `aset` of __cclass not declared (as
  System III), `cur` in front of `in` in _zregex and two debug printf there (`start for --p1 = %s`, `val = %d`).
- Built by ccv1 (crt0 3.1 01/24/83) with libc-v4 (getgrnam, getgrent, fltioc 0_3, freopen, atof, ecvt 0_2, pow10 added).

## Open

- __getrnge: the test of `*k == -1` after `*k++` reads the old k from r5 in the original (a v1 compiler that keeps
  the register of a parameter after an inc of its frame place); ccv1l reloads (2 bytes; findings.json).
