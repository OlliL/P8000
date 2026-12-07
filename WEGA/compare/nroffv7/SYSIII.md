# nroffv7 and troffv7 against V7

`/usr/bin/nroffv7` and `/usr/bin/troffv7` of WEGA: the nroff and troff of V7 (`usr/src/cmd/troff` of the
unix-history-archive; System III has the later roff.d, which is /usr/bin/nroff and troff). Measured 2026-12-07. One
directory, `src/cmd/text/roffv7.d`; compare/troffv7 has the corpus and the findings of troffv7.

## The source

- V7 n1.c ... n10.c, ni.c, nii.c, ntab.c, hytab.c, suftab.c (nroffv7) and t6.c, t10.c, tab3.c (troffv7) with the SCCS lines
  of WEGA in front (n1.c 05/16/83, n2.c 10/29/82, n3.c 08/29/83, the others 09/09/83). ni.c has two: 1.3 of 09/20/83 in
  nroffv7, 1.2 of 09/09/83 in troffv7 (`#ifdef NROFF`); the code of ni.c shows no other difference.
- nroffv7: `-DNROFF -DBIG=511` (long offsets, an allocation list of 511 blocks); troffv7: neither (unsigned offsets,
  TEMP blocks). ccvm for both; nroffv7 /lib/libc.a and crt0 of 09/20/83, troffv7 libc-v9.a (ttyname, mktemp, strcat,
  strcpy of that time) and crt0 of 09/09/83; `ld -i`.
- hytab.c and suftab.c are compiled as they are: the tables lie in the data (V7's nmake moves them into the text with ed).

## Changes of WEGA

- n1.c, n2.c: `<setret.h>`, `ret_buf sjbuf`, `setret`, `longret` for setjmp.h (WEGA has no setjmp.h).
- tdef.h: `BLKBITS 0` in the BIG branch (V7: 7): the block numbers of blist are the offsets themselves.
- n1.c main: `int i, j;` for `register i, j;`.
- ni.c: `termtab` is `/usr/lib/termv7/tab37`, `tti` 19 (the tables of V7 beside those of System III in /usr/lib/term).
- n10.c ptinit: the terminal table is an s.out file: `struct s_exec x` read whole, the segment table skipped
  (`lseek(i, (long)x.s_segt, 1)`), the size of the strings from `x.s_imsize`, the second lseek past header and segment
  table.
- t6.c casefp: `struct s_exec hd` and an lseek to 26 in front of the width table (V7: 16). Written here as
  `sizeof(hd) + sizeof(int)`; the font files have the table at 40 (quirk, host/KNOWLEDGE.md). `<s.out.h>` is included
  by t6.c and n10.c (its declarations also give the frame words of ccvm in t6.c).
