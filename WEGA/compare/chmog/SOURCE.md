# chmog: the source

`/etc/chmog` of WEGA (SCCS `@[$]chmog.c	1.3  03/25/83 08:31:22 - 87wega3.2`; `/etc/chog` is a link of it) has no
known source; `src/cmd/chmog.c` is written from the binary and `chmog(M)`: by the name of the program (argv[0] behind
the last /) it sets mode, owner and group (chmog) or owner and group (chog) of the files; mode octal, owner and group as
numbers or names (getpwnam, getgrnam); a failed chmod or chown gives perror and the next file. Built by ccv1 with
libc-v6.

Open (2026-11-30): `change`, the order of the blocks of the loop over the files (findings.json; phase B). Everything else
is equal. The corpus: `tests.txt` (13 cases).
