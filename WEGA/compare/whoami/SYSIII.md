# whoami against System III

`/usr/bin/whoami` of WEGA: System III has no whoami. Measured 2026-12-06.

## The source

- `usr/src/cmd/whoami.c` of 4BSD (4.2BSD the same) with the SCCS line of WEGA `@[$]whoami.c\t1.2  11/18/83 15:04:40 -
  87wega3.2` in place of the Berkeley one, and: the user id goes into a variable first (`uid = getuid();` the frame word
  of the original), the message is "/etc/passwd file is corrupt" (Berkeley: "Intruder alert."). Not 2.9BSD: that one
  prints the group too.
- Built by ccvm with the libc of the system (-lc), byte-identical.
