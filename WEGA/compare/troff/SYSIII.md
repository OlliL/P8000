# troff against V7

`/usr/bin/troff` of WEGA: the troff of V7 (`usr/src/cmd/troff`) as built on 07/26/82; the later build of the same
sources is troffv7 (compare/nroffv7/SYSIII.md). Measured 2026-12-07. Sources in `src/cmd/text/troff.d`.

## The source

- V7 n1.c ... n5.c, t6.c, n7.c ... n9.c, t10.c, ni.c, nii.c, tab3.c, hytab.c, suftab.c with the SCCS lines of WEGA in front, all
  `1.1  07/26/82`. Without NROFF and without BIG, as troffv7. ccv0 (`-H`), libc-v1.a, no stamp in the start-up file, `ld -i`.
- The changes of WEGA that troffv7 has are there already: `<setret.h>` for setjmp.h, `int i, j;` in main, `struct s_exec`
  and the lseek to 26 in casefp (t6.c).

## Changes for the bytes

- Unreferenced labels where the original takes a parameter from its frame home: mesg, findr, hseg, setfield (st:; the
  four functions with a static local), roman and abc (nz:), getcw (ft:).
- t10.c ptps: `((j & 0200) != 0)` for `(!(j & 0200))` of V7: the original computes the reverse of V7's source there
  (quirk, host/KNOWLEDGE.md); with V7's line the corpus differs (1 of 13).

## Open

- 11 functions (findings.json), all codgen: which register a product or a masked copy takes (caseso, casedi, atoi1,
  quant, donum, chkpn, setov, mesg), what is still known in a register (roman0, setfont), the form of ptps.
- The order of the commons: `-H` gives most of it, several names lie elsewhere and the bss is 2 bytes larger
  (7170 for 7168); not looked at closer (increment 172).
