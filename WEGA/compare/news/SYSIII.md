# news against System III

`/usr/bin/news` of WEGA against `cmd/news.c` of System III. Measured 2026-12-05 (byte-identical).

## WEGA's own

- The SCCS line `@[$]news.c	2.2  11/18/83 13:39:32 - 87wega3.2` (the first data of the binary).
- The items are in `/usr/lib/news` (System III `/usr/news`).
- `setret.h`, `ret_buf`, `setret`, `longret` instead of `setjmp.h` (WEGA has no setjmp).
- `setbuf(stdout, NULL)`: stdout unbuffered; the array `stdbuf` stays declared, unused.
- A pause after 22 lines of the items: the global `lines` (in front of `n_count`), set to 0 in `initialize`, counted by
  `more()` after each `\r` or `\n` of an item; at 22 a bell, `<CR> to continue`, then stdin is read up to a newline
  (`char c`: at the end of stdin getchar gives EOF, which as a char is never a newline: the loop does not end). The
  names `lines` and `more` are guesses.
