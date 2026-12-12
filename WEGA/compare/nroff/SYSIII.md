# nroff against System III

`/usr/bin/nroff` of WEGA: the nroff of System III (`usr/src/cmd/text/roff.d`, version string `nroff: 1.115`; the Plexus copy
is the same) as built on 07/08/83, every source with the SCCS line `2.1  07/08/83 ... - 87wega3.2`. Measured 2026-12-07.
Sources in `src/cmd/text/roff.d` (the troff of System III is not built: WEGA's troff is V7's, `troff.d`).

## The source

- n1.c ... n10.c, ni.c, nii.c, ntab.c, hytab.c with `-DNROFF` (`unix` is defined by the cc), the hash tables nrtab.dt and
  rqtab.dt by bldtab as in the makefile of System III; ccv1m (the passes of v1 with the cparse v1m: host/OLDCC.md, v1m,
  D82, D83), libc-v9.a with abs added, crt0 3.2 07/08/83, `ld -i`. Byte-identical (2026-12-12).
- suftab.o is linked as a module of its own behind hytab.o (its SCCS line and its tables in the data, after hytab's), as V7
  does; the code still reads `/usr/lib/suftab` (getsuf, rdsufb: not INCORE), so the linked tables are dead data.

## Changes of WEGA

- `<setret.h>`, `ret_buf`, `setret`, `longret` for `<setjmp.h>` (n1.c, n2.c), as in nroffv7.
- main (n1.c): `printf("can't find compacted tmp file %s\n", cmpctf);` in front of the prstr of that message (printf is
  the first library member of the original).

## Changes for the bytes

- n1.c: `int sjbuf[3]` for `ret_buf sjbuf` (the bss of the original: three words, the jmp_buf of System III; setret stores
  nine, a quirk, host/KNOWLEDGE.md; `-DSHIPPED`: ret_buf).
- n1.c: `#include <stdio.h>` and `<ctype.h>` behind `<sys/stat.h>`: the register slots of OLD_D1S (control, getrq, getch0,
  cnum) need the entries of stdio.h and one to eight more in front of main (pwd.h, time.h, ctype.h fit alike: a guess
  among equivalent headers; WEGA's printf in main suggests stdio.h).
- n4.c: an unused `int j;` in front of `register i` in caserr and an unused `int k;` between the register locals of
  casenr (odd forms, S-ODD-FORM): caserr has a frame word in the original that no count of global entries gives (malloc
  of the symbol entries; casenr keeps its words with the second one).
