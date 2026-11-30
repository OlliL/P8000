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
- `index` instead of `strchr`.

ccv1 and libc-v16 (libc-v9 with kill, setpgrp, index behind strlen, ctype_ behind errlst, shared with labelit and more;
owner 2026-11-30) give the bytes of the original.
