# sdiff against System III

`/usr/bin/sdiff` of WEGA against `cmd/sdiff.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]sdiff.c\t2.1  07/28/82 15:40:30 - 87wega3.2` (System III has none) in front of the includes; the
  code is System III unchanged.
- Built by ccv0 with the bss in PLZ order (`$(PLZ)`), libc-v1.a with popen 0_2 in front (popen and pclose stand in front
  of fgets) and dup2.

## Open

- The bss: `_odes` lies behind `_diffcmd` in the original (PLZ slot 518), ours on 471: the slot 471 was taken when the
  assembler of WEGA entered `_odes`; no name of the source gives it. Increment 172 (as `_dummy` of dc).
