# look against System III

`/usr/bin/look` of WEGA: System III has no look. Measured 2026-12-06.

## The source

- `usr/src/cmd/look.c` of V7 (32V, 3BSD, 2.9BSD the same) with the SCCS line of WEGA `@[$]look.c\t1.3  04/20/83
  14:58:07 - 87wega3.2` in front, and the changes of WEGA:
  - the binary search runs with `dict = 0, fold = 1` (the options are kept in ofold and odict) and key is made after the
    fseek to the end;
  - the last loop puts the options back and makes key again for every line; a line that does not match ends the loop only
    when the first letter of the word (lower case) is less than that of the line, else the next line is tried.
- The names ofold, odict, c1, c2 are guessed (ccv1 without PLZ: the declaration order is the bss order).
- Built by ccv1 (oldv7) with libc-v9 and puts 0_2 (puts.c of ../libc by ccv1) behind ffltioc, byte-identical.
