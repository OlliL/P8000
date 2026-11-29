# 166 The bss order of the old compilers: the symbol order of their assembler

## Status

active (2026-11-29, paused 160 for it; owner: solve it now, before more bss hacks are built)

## Goal

The sources of the programs of the old compilers in their natural form: the declarations in the order of their
historical source (dcheck.c as V7, cpp.c as System III), the commons of codgen where PCC has them (defined in the
header of every module) and no bss*.c files, while every program stays byte-identical. The cause is the assembler of
the old compilers, which wrote the symbol table of an object in the slot order of the hash table of the PLZ assembler
/bin/as; ld allocates the commons in that order (OLDCC_LOG.md, 2026-11-29, "the bss order ...").

## Done when

- The old cas writes the symbol table in the order of as (a switch of the old cas, measured: OLDCC.md section 3).
- dcheck.c, cpp.c and codgen (and every other program of v0, v0a, v0p, vc that has a bss arrangement) in the natural
  form; no bss*.c; byte-identical (checkall ALL OK); `oldcc.sh matrix` run; SYMPTOMS.md S-DATA-BSS updated.

## Read first

- OLDCC_LOG.md, 2026-11-29 "the bss order of the programs of the old cas: the symbol order of the PLZ assembler"
  (the measurements, the rule, the next steps).
- host/recon/asorder.py (the model), host/recon/asorder.d/README.md (the data), host/recon/asorder.d/plzsym.c (C draft).

## Known

- The rule (exact on 200 random names and on dcheck): see asorder.py. The assembler of the C compilers had the EPU
  names in its table (cpp: 47 of 57 commons in place with them, 32 without).
- dcheck: the V7 order gives the bss of /etc/dcheck exactly.

## Steps

1. cpp: why 10 of the 57 commons are not in place (the symbols of the original module: labels, strings, the order of
   first appearance in its .s; or another order of the WEGA cpp.c: Plexus, old cpp sources).
2. codgen: the commons as PCC has them (mfile2/common in the header of every module); the model over the modules in
   link order (ld: first mention in link order).
3. The switch in the old cas (src/cmd/cas, the build of old/cas; host/cas/casold), with plzsym.c as the base.
4. The sources in the natural form, one program at a time, each byte-identical; then the list of all bss arrangements of
   the programs of the old compilers (grep "in the order of the original", bss*.c) worked off.
5. Matrix, checkall, the documents (OLDCC.md section 3, SYMPTOMS.md, KNOWLEDGE.md).

## Decisions

- Owner 2026-11-29: solve the bss order now; the PCC commons as PCC had them, the bss*.c files go.

## Log

- 2026-11-29: the rule of as found (differential trace of /bin/as, the code read), model and draft written; paused.
