# split against System III

`/usr/bin/split` of WEGA against `cmd/split.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]split.c\t1.4  07/24/82 03:07:27 - 87wega3.2` (the first data of the binary).
- The options: every letter of an argument beginning with `-` is a key: the digits build `count` (a long, `count*10 + c -
  '0'`), `c` counts characters instead of lines, `-` is skipped, any other letter gives `split: Bad key character X` on
  the standard output (printf). A count of 0 becomes 10000 with -c, else 1000. System III takes `-n` by atoi and a
  lone `-` for the standard input.
- The output names: when the suffix reaches `zz`, the file `...zz` is opened with "a" for every further piece (System
  III runs on past zz).
- The loop: `} while(!cflg && c != '\n');` (with -c every character is a unit).
- Written from the binary (no WEGA source known); byte-identical with ccv0, the oldv7 stdio.h and the symbol order of
  the old cas -H.
