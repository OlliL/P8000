# init against System III

`/etc/init` of WEGA against `cmd/init.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]init.c	2.5  04/14/83 17:53:06 - 87wega3.2`.
- An environment for the children: `envp[]` (HOME=/, PATH=:/bin:/usr/bin:/etc, TERM=XX, SHELL=/bin/csh, LOGNAME=wega),
  `environ = envp`, the TERM value the type of /dev/console (`gettype` of ttytype.c, as login and getty; it brings in the
  termcap of libtermlib).
- argv[0] starting with `m`: the first state is 2.
- From state 1 to 2: the process group of the entry `co` gets SIGTERM, one second later SIGKILL.
- Only SIGHUP (STx) changes to state 1 (System III: also SIGPWR, and a run of rc with `x`); `chst` is a switch;
  `setsigs` catches `sigs[0]` (SIGINT) and SIGHUP too.
- RC is `"/etc/rc "` with `" < /dev/console > /dev/console 2>&1"` behind it; RCLIM 3600 (System III 300).
- `perror("INIT")` before the message when an exec fails (iexec, runrc).
- `strchr` as in System III (until 2026-12-08 written as `index`: the two members are equal with their addresses
  masked; only the order of libc-v9, strchr behind strlen as in ct of the same day, tells them apart).

ccv1 and libc-v9 (the libc of its time: login, ct, text_nf; owner 2026-12-08; until then libc-v16) give the bytes of
the original.
