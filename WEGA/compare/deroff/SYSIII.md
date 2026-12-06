# deroff against System III

`/usr/bin/deroff` of WEGA against `cmd/deroff.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]deroff.c\t1.2  07/23/82 23:11:41 - 87wega3.2` in front of `char *xxxvers` of System III, which
  stays (its string is in the data).
- Otherwise the System III source unchanged; built by ccv0 ($(PLZ), oldv7) with libc-v1 (puts 0_1 behind ffltioc,
  strchr 0_1 of getopt 0_2 behind strlen).
