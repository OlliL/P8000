# getty: the source

`/etc/getty` of WEGA (SCCS `@[$]getty.c	2.5  01/03/84 08:13:27 - 87wega3.2`) is the getty.c of Plexus
(`tmp/plexus/cmd/getty.c`: System III with `bailout`, `utmp`/`wtmp` and `chown`/`chmod` of the line), as WEGA changed
it, linked with `ttytype.c` (the one of login: `typeof`, `gettype`, `getcl`) and the termcap of libtermlib. Measured
2026-11-30.

## WEGA's own

- The speed table: 12 entries ('0', 1, 2, 3, '-', '1', '2', '3', '5', '4', '6', '7'), all CS8|CSTOPB|HUPCL with OPOST
  only in the initial modes, the messages "\n\r" (table '1': "\n\r\033:\006\006\017"); the search as the STOCKIII form
  (no uitab of gettytab.c).
- The prompt: the clear string of the terminal type (`getcl(gettype(line))`, /etc/ttytype, /etc/termcap), the message,
  the node name of `uname` and " login: ", put together in `buf[100]` and written by one `puts`.
- `chown(line, 0, 0)`; `sleep(2)` before the next table; no `CR2`/`ONOCR` in the final modes.
- getname: the erase character echoes backspace, blank, backspace; the echo of the character comes after erase and kill;
  `islower`, `isupper`, `_tolower`.
- `rmut`: `register utf, i`.

The shipped cc and libc.a give the bytes of the original; `ttytype.c` is built by the shipped cc here (gttytype.o; login
builds it with ccv1).
