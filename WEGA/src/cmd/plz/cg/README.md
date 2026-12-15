# src/cmd/plz/cg: plzcg, the code generator of PLZ/SYS: Z code to s.out (increment 170, steps 4.2 to 4.4)

Built by the Makefile, byte-identical: /usr/bin/plzcg and its passes /usr/lib/plzcg2, plzcg2d, plzcg3, plzcg3d (code and
data of an overlay in a file of its own). plzcg.errs is the file of the WEGA root.

| Directory | Modules |
|---|---|
| cg0 | the resident part, in all three passes: the overlay loader (ovrlay1.s, scgov.c), start of the overlays (ssmain.s), files, flags, messages (moan), memory, PLZ.IO.N.p, io.asm.s, END.RES.p |
| cg1 | the overlay of pass 1 (in plzcg): options and files, the head and the data section of the Z code |
| cg2 | the overlay of pass 2: the Z code of a procedure to a tree, registers, instructions |
| cg3 | the overlay of pass 3: jumps and fixups, peephole, machine code, listing, object file |

The names and dates of the modules are those of the SCCS lines; cg0 and cg2 are named there (/plz/cg/cg0/scgov.c,
/plz/cg/cg2/Coerce.p), cg1 and cg3 are our guess. The names of procedures and variables are still addresses (p1234, x1234:
step 4.2b).

The PLZ/SYS sources are written by `host/recon/plzdec.py` from the machine code and the symbol files
`host/recon/plzdec.d/plzcg.res` (the resident part), `plzcg.sym`, `plzcg2.sym`, `plzcg3.sym`. By hand: PLZ.IO.N.p,
moan.wega.p (moan.unix.p with another SCCS name, in pass 2), scgov.c and the .s files.

## The link

crt0 (kind zilog), cg0, libc-v20.a, END.RES.p, the overlay; the bss at 0xa600 in every pass. `ovbase` (END.RES.p, %8E38) is
the start of the overlay data; scgov.c reads the data file from there on and execs the code file. The overlays define the
same entry names (openall, prochdr, procdata, procpet, pass2, pass3), empty where the pass does not do them. Zilog's
`ld -r` rounded each group up to 256 bytes: pad.s gives these bytes (2 behind cg0, 250 behind cg2, 74 before and 20 behind
cg3). The passes are linked with `ld -O` and split by ../asm/ovsplit.c (code rounded to 256, for as to 512). Behind cg3
come ctime, ftime and time of the libc.
