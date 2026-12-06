# cu against System III

`/usr/bin/cu` of WEGA against `cmd/cu.c` of System III. Measured 2026-12-06.

## Not the System III source

- WEGA's cu (3.6 12/21/83) has the debug option -d and its traces (`call tilda`, `tdmp`, `Lock-file unlinked`, ...):
  the Plexus `cmd/cu.c` (System III with the `#ifdef ddt` traces), built with `-Dddt`. Source: `src/cmd/cu.c` from Plexus.

## WEGA's own (against Plexus)

- The SCCS line `@[$]cu.c\t3.6  12/21/83 12:18:03 - 87wega3.2` in front of the comment.
- `legal[] = "0123456789 ATDK&%*:#;-e<f=w,/?"` (the characters of a Hayes modem) for the test of telno (Plexus
  `"0123456789=-"`), declared behind `lock[...]` (the string of `sizeof(LOCK)` lies in front of it); msg[20] says
  `Only digits, '&', '%', ' '(space) or '-'s in telno` and is shown with legal as its argument. The name legal is a guess.
- `sflag`: set by -s; find_dev keeps the speed of -s and does not take the one of L-devices. The name is a guess.
- The lock file holds the login name and the terminal (`getlogin()`, `ttyname(0)+5`, each with a newline), not the pid.
- `dvc[128]` in main, `buf[128]` in find_dev (with the trace `L-devices: %s\n`), `cul[20]`, `cua[20]`; find_dev builds
  cua from the line name (`/dev/` and the second field), only `0` in the third field clears it (no `/` path).
- connect: CSTOPB in the line's flags, CS8 with parity (Plexus CS7) and PARODD cleared for even parity; no DIALER
  program (`system()` of a regular file as the ACU); a number starting with `K` is dialled over the line itself
  (`\r\r`, `K`, then each character with 2 seconds between); the trace says `connect ends with` (Plexus `eith`).
- tilda: `~.` sends `\r\nlogout\r\n` (Plexus five ^D on a direct line only).
- r_char strips the parity bit (`cx.c &= 0177`).
- die: HUPCL set, CLOCAL cleared, TCSETAF on the line before its close.
- Built by the shipped cc (crt0 3.2 12/21/83) with libc-v15.
