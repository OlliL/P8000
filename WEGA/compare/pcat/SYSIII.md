# pcat against System III

`/usr/bin/pcat` of WEGA against `cmd/pcat.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]pcat.c\t2.1  07/28/82 15:01:40 - 87wega3.2` (the first data of the binary).
- setjmp.h and jmp_buf: WEGA has setret/longret (`setret.h`); `env` is 18 bytes in the bss of the original (nine words,
  what setret stores), declared as `int env[9]` (the ret_buf of the shipped setret.h has ten words; which header pcat had
  in 07/82 is a guess). The code that uses env (COMPATABILITY, the old packing of the pdp11) is not compiled.
