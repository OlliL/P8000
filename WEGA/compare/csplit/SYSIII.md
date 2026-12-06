# csplit against System III

`/usr/bin/csplit` of WEGA against `cmd/csplit.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]csplit.c\t2.1  11/18/83 13:02:58 - 87wega3.2` (System III has none) in front of the comment.
- Otherwise the System III source unchanged; built by ccvm (crt0 3.2 11/18/83) with the shipped libc (byte-identical
  at once: the sccsid is the one more symbol entry that `OLDCC_REGSLOTS.md` predicted for csplit).
