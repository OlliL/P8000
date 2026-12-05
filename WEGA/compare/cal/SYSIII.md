# cal against System III

`/usr/bin/cal` of WEGA against `cmd/cal.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]cal.c\t1.1  07/23/82 22:14:38 - 87wega3.2` (the first data of the binary).
- jan1: `if(yr > 1800) { d -= (yr-1701)/100; ...` where System III has `y` (the copy in a register) in both places; the code of the original compares the parameter register. Whether WEGA changed it or the source of the time had it, the binary does not tell.
