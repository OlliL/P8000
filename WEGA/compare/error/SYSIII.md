# error against System III

`/usr/bin/error` of WEGA: System III has no error (`cmd/sh/error.c` is a part of sh). Measured 2026-12-06.

## The source

- The error of 4BSD (`cmd/error`, the six files of 10/16/80), with the SCCS lines of WEGA (1.1 02/04/83) in place of
  the Berkeley ones: its messages (`%d files contain errors:`, `File "%s" has %d total error messages.`) are those of
  4BSD; 4.1cBSD and 2.9BSD have other texts and more functions. Source: `src/cmd/error/`.

## WEGA's own (against 4BSD)

- richieccom of 4.1cBSD (errorinput.c 1.7) behind ccom, called in eaterrors behind ccom (`file:line:` of the Ritchie
  compiler).
- unquote (a guessed name) at the end of errorinput.c, called first on each line in eaterrors: a quoted first word
  loses its quotes.
- Built by ccv1 (crt0 3.1 02/04/83), errorsubr.c by ccv1l, oldv7; the library: libc-v16 with getpwuid, rdwr,
  getlogin, ttyslot, qsort added and freopen in front of fgets, but index must lie in front of strcat for error and
  behind strlen for init: error stays partial, no library of its own (owner 2026-12-06).
