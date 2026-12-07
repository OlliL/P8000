# tbl against System III

`/usr/bin/tbl` of WEGA. Measured 2026-12-07.

## The source

- `usr/src/cmd/text/tbl.d` of System III (t..c and 22 C files) with the SCCS lines of WEGA in front (2.2 to 2.4 of
  11/18/83; their spacing as in the binary: t8.c and tb.c end with a blank, ti.c has `-87wega3.2`). The line
  `char notusedVERS[] = "@(#)tbl.src\t1.4"` of t1.c is still there.
- tbl.mk of System III is replaced by a Makefile of WEGA (ccvm, /lib/libc.a, the start-up file of 11/18/83, `ld -i` as
  the `-i` of tbl.mk).

## Changes for the bytes

- tu.c makeline: `shortl = (char)(table[i][c].col[0]=='\\')`: the original extends the value of the comparison as a
  byte (`tcc eq,r3; extsb r3`); the cast gives it. What WEGA's source had there is not in the bytes.

Everything else is the code and the data of System III.
