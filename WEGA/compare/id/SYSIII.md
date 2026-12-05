# id against System III

`/usr/bin/id` of WEGA against `cmd/id.c` of System III. Measured 2026-12-06.

## WEGA's own

- The SCCS line `@[$]id.c\t2.1  05/05/83 18:40:43 - 87wega3.2` (System III has none) in front of the includes; the rest
  is System III unchanged.
- Built by ccv1 (crt0 3.1 05/05/83), libc-v6.a (getgid, getegid, geteuid added for it).
