# 166 The bss order of the old compilers: the symbol order of their assembler

## Status

done 2026-11-30 (4b10d342): the PLZ order as -H of the old cas, the programs in their historical order, the passes with
their lists in a header; dc and ex go on in increment 172

## Goal

The sources of the programs of the old compilers in their natural form: the declarations in the order of their
historical source (dcheck.c as V7, cpp.c as System III), the commons of codgen where PCC has them (defined in the
header of every module) and no bss*.c files, while every program stays byte-identical. The cause is the assembler of
the old compilers, which wrote the symbol table of an object in the slot order of the hash table of the PLZ assembler
/bin/as; ld allocates the commons in that order (OLDCC_LOG.md, 2026-11-29, "the bss order ...").

## Done when

- The old cas writes the symbol table in the order of as with `-H` (per program, `PLZ` of the Makefiles; OLDCC.md D17). Done 2026-11-29.
- The programs whose original bss is the PLZ order in their historical form: dcheck, cpp, pwd, tail, file, find, mkstr,
  whereis, bc, chmod, clri, sum (done); dc is increment 172; byte-identical (checkall ALL OK); SYMPTOMS.md S-DATA-BSS updated. The programs
  with the order of their declarations (ranlib, chkout, clist, cparse, codgen, popt, measured) keep their sources; the
  passes have their globals as a list in a header (cparse mfile1, codgen mfile3, popt z2.h, gopt gdata.h; done 2026-11-30).

## Read first

- OLDCC_LOG.md, 2026-11-29 "the bss order of the programs of the old cas: the symbol order of the PLZ assembler"
  (the measurements, the rule, the next steps).
- host/recon/asorder.py (the model), host/recon/asorder.d/README.md (the data), host/recon/asorder.d/plzsym.c (C draft).

## Known

- The rule (exact on 200 random names, on dcheck and on cpp): see asorder.py. The assembler of the C compilers had the
  EPU names in its table, and the names of the old compilers are cut to 8 characters (cpp: all 57 commons with both;
  `_bufstack` whole puts the ten from it on behind it; without the EPU names 42). /bin/as keeps long names whole
  (probe.sh, 12 characters): where they were cut is not known.
- dcheck: the V7 order gives the bss of /etc/dcheck exactly.

## Steps

1. cpp: done (2026-11-29): the names cut to 8 characters; the System III order gives all 57.
2. codgen: measured 2026-11-29: its bss is not the PLZ order (42 increasing runs, 15 modules); nor cparse, popt. The PCC
   layout does not give it either: the model of ld (first mention in link order) gives bss3.c exactly (98 of 98); without
   bss3.c 29 of 98 in order; PCC (Plexus pcc.d) defines only 21 of the 98, the other 77 are of the Zilog code generator;
   the externs of mfile3 have another order (5 of 42). The list moved to the end of mfile3 (owner 2026-11-29: one way for the passes, as mfile1, z2.h), with this note.
   cparse: the list in mfile1 (73 globals, first in cgram1) stays: with the definitions in their modules (xdefs1, scan1,
   code1, ... as PCC) the model gives 34 of 73 in order. popt: the list in z2.h stays (a program of Zilog, no historical
   source). Measured 2026-11-29.
   gopt: gdata.c (byte arrays) became gdata.h, the list with the types, included by reader2.c only (owner 2026-11-30): in every
   module it overflows the heap of the old scparse in lpinv2.c ("malloc: Not enough core", 3 names too many). The forms of the
   tables that the modules saw each in their own way are one in mfile2.h (struct bt with two unions, fct, edge, ...).
3. Done: `-H` of the old cas (src/cmd/cas, host/cas/casold), `-:a-H` through ccv0/ccv0p, `PLZ` in the Makefiles.
4. The sources in the natural form, one program at a time, each byte-identical; then the list of all bss arrangements of
   the programs of the old compilers (grep "in the order of the original", bss*.c) worked off.
5. Matrix, checkall, the documents (OLDCC.md section 3, SYMPTOMS.md, KNOWLEDGE.md).

## Decisions

- Owner 2026-11-29: solve the bss order now; the PCC commons as PCC had them, the bss*.c files go.
- Owner 2026-11-29: no PLZ options per compiler version; an option of the old cas set per program; never in make shipped
  (checkall fails on -H in the shipped build); the quality of the sources first.

## Log

- 2026-11-29: the rule of as found (differential trace of /bin/as, the code read), model and draft written; paused.
- 2026-11-29: step 1: cpp exact with the names cut to 8 characters.
- 2026-11-29: the PLZ order per program (OLDCC_LOG.md); -H; dcheck.c in the V7 order, cpp.c with the System III positions.
- 2026-11-29: pwd, tail, file, find (System III), mkstr, whereis (BSD), bc (System III bc.y without its block) in their
  historical order with -H, chmod, clri, sum with -H (their order is the historical one): each byte-identical alone.
- 2026-11-29: dc parked as increment 172 (owner).
- 2026-11-29: codgen: no historical layout gives the order; the list as in cparse and popt at the end of mfile3, bss3.c
  gone (owner: one way for the passes); ex (exbss.c) found PLZ, to increment 172.
- 2026-11-30: gopt: gdata.h instead of gdata.c, the types made one in mfile2.h; /lib/gopt identical (measured alone); the host copy the same (gdata.h, its functions in host2.c; gcc and clang without warnings, corpus [host] 1285 of 1285).
- 2026-11-30: done (owner): 160 resumes, planned as 167 (etc), 168 (usr/lib), 169 (usr/bin).
