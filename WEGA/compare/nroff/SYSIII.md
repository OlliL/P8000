# nroff against System III

`/usr/bin/nroff` of WEGA: the nroff of System III (`usr/src/cmd/text/roff.d`, version string `nroff: 1.115`; the Plexus copy
is the same) as built on 07/08/83, every source with the SCCS line `2.1  07/08/83 ... - 87wega3.2`. Measured 2026-12-07.
Sources in `src/cmd/text/roff.d` (the troff of System III is not built: WEGA's troff is V7's, `troff.d`).

## The source

- n1.c ... n10.c, ni.c, nii.c, ntab.c, hytab.c with `-DNROFF` (`unix` is defined by the cc), the hash tables nrtab.dt and
  rqtab.dt by bldtab as in the makefile of System III; ccvm (183 of 223 functions of the size of the original), libc-v9.a
  with abs added, crt0 3.2 07/08/83, `ld -i`.
- suftab.o is linked as a module of its own behind hytab.o (its SCCS line and its tables in the data, after hytab's), as V7
  does; the code still reads `/usr/lib/suftab` (getsuf, rdsufb: not INCORE), so the linked tables are dead data.

## Changes of WEGA

- `<setret.h>`, `ret_buf`, `setret`, `longret` for `<setjmp.h>` (n1.c, n2.c), as in nroffv7.
- main (n1.c): `printf("can't find compacted tmp file %s\n", cmpctf);` in front of the prstr of that message (printf is
  the first library member of the original).

## Changes for the bytes

- ptout1 (n10.c): `if(xfont == ulfont) if(!(*t.iton & 0377))` for the `&&` of System III (the division behind it in rr4,
  S-REG-SCRATCH).

## Open

The clusters K1 (the v_* registers: the original computes HASH of a constant at run time), K2 (scratch registers behind a
label), K3 (register slots of ccvm) in `findings.json`. K1 is a difference of behaviour too: our compilers fold v_pn to 37
(long arithmetic) where findr gives 99, so `\n%` reads another register (the case options of the corpus); the shipped build
has HASH with a long mask under `-DSHIPPED` (tdef.hd).
