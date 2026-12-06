# sed against System III

`/usr/bin/sed` of WEGA. Measured 2026-12-06.

## The source

- `usr/src/cmd/sed` of System III (sed0.c, sed1.c, sed.h; the RE code from `<regexp.h>`) with the SCCS lines of WEGA in
  front: `@[$]sed0.c\t1.2  11/18/83 14:19:06 - 87wega3.2`, `@[$]sed1.c\t1.2  11/18/83 14:26:09 - 87wega3.2`. The code and
  the data are those of System III; no change of WEGA is visible in the bytes.
- V7 sed (own compile/advance, no regexp.h) gives other functions and another layout: not the base.
- sed0.c: `int rline(), cmp();` in front of main: two symbol entries the frame words of ccvm need (fcomp); which
  declarations the original had is not in the bytes.
- sed1.c: two unused structs of 11 int members (spare1 behind `<regexp.h>`, spare2 in front of dosub): 12 entries each for
  the frame words of ccvm in execute and dosub; the names invented, the form one among equivalent ones.
- sed.mk of System III is replaced by a Makefile of WEGA (ccvm, /lib/libc.a, the start-up file of 11/18/83).
