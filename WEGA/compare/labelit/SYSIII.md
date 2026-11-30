# labelit against System III

`/etc/labelit` of WEGA against `cmd/labelit.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]labelit.c	2.2  02/11/83 23:34:34 - 87wega3.2` (the first data of the binary).
- IFTAPE also takes `/dev/rct` (the cartridge tape), and tests `rmt` a second time (dead).
- The messages: "Tape volume: %s, tape %d of %d tapes" (System III "reel %d of %d reels"), "Date last updated: %s"
  ("Date last mounted"), "labelit: cannot write label" (with the colon).

Everything else is the System III source unchanged: ccv1 and libc-v16.a (the members of libc-v4 labelit needs, with the
sleep of the shipped libc; owner 2026-11-30) give the bytes of the original.
