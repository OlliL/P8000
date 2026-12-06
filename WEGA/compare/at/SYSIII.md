# at against System III

`/usr/bin/at` of WEGA: built from V7 at.c (System III's at is another program). Measured 2026-12-06.

## The source

- `usr/src/cmd/at.c` of V7 (32V the same) with the SCCS line of WEGA `@[$]at.c\t1.3  11/01/82 08:09:08 - 87wega3.2` in
  front, and the changes of WEGA:
  - a script whose first character is `#` is a script of the C shell: its first line is copied first, and the
    environment is written as `setenv NAME 'VALUE'` (else NAME=VALUE as V7); the locals `int i` (the index into an
    environment string) and `int csh` (= 0) stand in front of and behind the V7 locals;
  - the memo file is made mode 0440 at the end (V7 leaves it 0644).
- makeuday: an unreferenced label `nw:` in front of `now = ...` (S-REG-SCRATCH, as whatis, getNAME, apropos of 11/01/82).
- Built by ccv0 ($(PLZ), oldv7), the start-up of 11/82 (crt0 stamp1), libc-v11 with cuexit in front of getenv, ctime 0_2
  between them and chmod behind brk; byte-identical.
