# getNAME against System III

`/usr/bin/getNAME` of WEGA: System III has no getNAME. Measured 2026-12-06.

## The source

- `usr/src/ucb/getNAME.c` of 2.9BSD (2BSD the same but for `#ifdef V6` around retrofit.h) with the SCCS line of WEGA
  `@[$]getNAME.c\t1.1  11/01/82 08:20:48 - 87wega3.2` in front. Not 3BSD or 4BSD: those have -t (tocrc, strcmp), the
  original has not.
- getfrom: an unreferenced label `st:` in front of freopen: the original loads the parameter again from the frame
  (S-REG-RELOAD); whatis and apropos of the same day (11/01/82) need the same label at the first use of a parameter.
- Built by ccv0 ($(PLZ), oldv7), the start-up of 11/82 (crt0 stamp1, `src/lib/libc/nonseg/crt/crt0.list`), libc-v11,
  byte-identical.
