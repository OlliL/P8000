# 172 dc: the PLZ order and the name on slot 500

## Status

planned (2026-11-29, parked from 166 by the owner: decide it when every program of the tree is restored, PLZ/ASM and
PLZ/SYS included, 170)

## Goal

/bin/dc from the System III sources (dc.c split into dc1.c and dc2.c as WEGA has them, dc.h as System III) with the old cas
`-H`, byte-identical; or the proof that dc keeps the order of its declarations.

## Done when

- dc.h as in System III (no WEGA arrangement of the commons), `$(PLZ)` in dc/Makefile, /bin/dc byte-identical (checkall);
  or the measurement that excludes the PLZ order, recorded in OLDCC_LOG.md, and dc.h stays as it is.

## Read first

- OLDCC_LOG.md, 2026-11-29 "the PLZ order is per program: -H of the old cas" (the dc measurement).
- OLDCC.md D17 (the option -H), host/recon/asorder.py (the model).

## Known

- With the System III dc.h and -H: the code exact, 48 of the 49 commons of dc1.o in place; `_dummy` (hash 406; 406 MOD and
  453 R2 taken) takes slot 500, before `_symlst` (503) and `_headmor` (583). The original has it behind `_headmor` and in
  front of `_nbytes` (615): slot 594, which needs slot 500 taken when `_dummy` is entered (547 is FREMSTEP) and 594 free.
- Not the name on 500: any identifier of dc1.c, dc2.c, dc.h, the System III dc.c; the 22 directives of /bin/cas (its
  keyword table has 403 words, the others are those of as), entered before or after the names of as. The only label that
  hashes to 500 directly is `L97`; the labels come behind the `.comm` lines in the .s of ccv0.
- An extra permanent name on 500 keeps dcheck and cpp exact (model).
- The unstripped programs of zeus321_root (cpp 1.7 of 02/85, lp, prs, get, delta, val) are later builds with the order of
  their declarations and long names whole: no witness of the 1982 table.

## Steps

1. When 170 and 160 are done: the conditions of every program with the PLZ order (slots that must be taken or free, as
   for dc) over all of them; a name of the table takes its slot in every module.
2. Candidates for slot 500: the names of the PLZ assembler and of plzcg/plzsys (their tables), symbols the compiler of
   1982 wrote and ccv0 does not (labels, strings, names of the functions declared in dc.h).
3. Then dc.h as in System III with -H, or the old order kept with the reason.

## Decisions

- Owner 2026-11-29: dc is parked here; the other programs of 166 go on.

## Log

- 2026-11-29: created from 166.
