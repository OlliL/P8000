# src/cmd/plz: the PLZ family (Programming Language Zilog)

PLZ/ASM and PLZ/SYS of WEGA in one tree, after the pattern of `src/cmd/cc` (owner 2026-12-12, increment 170). The
programs are binaries of Zilog (ZEUS 3.21) patched in their strings for WEGA (`host/KNOWLEDGE.md`, "The PLZ files of the
root"); the language and the tools: `host/PLZ.md`.

```
README.md    this file
nplz.c       the driver /usr/bin/plz (SCCS /z/joseph/u/nplz.c 1.2; not yet)
asm/         PLZ/ASM: /bin/as (plzasm 1.6) with its pass 2 (as2, asz2, as2d, asz2d; being written: asm/README.md)
sys/         PLZ/SYS: /usr/bin/plzsys (not yet)
cg/          the code generator (Zilog /plz/cg/...): plzcg, plzcg2, plzcg3 with their d files (not yet);
             plzcg.errs
uimage/      zobj to a.out (ztoc.1.c; not yet)
common/      what asm, sys and cg share (PLZ.IO.N.p, io.asm.s, the overlay loader), when the first two use it
```

## Building PLZ sources

- A PLZ/SYS module `x.p` becomes the object `x.o` by the driver: `$(PLZ) $(PFLAGS) -c x.p` (PLZ=plz, PFLAGS empty: the
  macros of WEGA's make, which knows the suffix .p but has no rule for it). plz runs /lib/cpp, plzsys, plzcg and uimage;
  the object is the same as of `plzsys x.p; plzcg x.z; uimage t.out -o x.o` (measured 2026-12-12). The options -nd and
  -nc of plzsys change the Z code and the zobj file, not the object.
- A PLZ/ASM module `x.s` is assembled by `$(AS) $(ASFLAGS) -o x.o x.s` (AS=as, ASFLAGS=-u: the rule `.s.o` of WEGA's
  make).
- Under the emulator the tools are the originals of the root (host/tools/wbin.sh: plz, plzsys, plzcg, uimage, as).
- The rule in a Makefile of this tree:

      PLZ = plz
      PFLAGS =
      .SUFFIXES: .p
      .NOTPARALLEL:
      .p.o:
      	$(PLZ) $(PFLAGS) -c $<

- `.NOTPARALLEL`: plz writes x.i.p, x.z, x.t beside the source and a file `T_<pid>G` in the working directory; the
  process numbers of the emulator repeat, so two plz in one directory at the same time can meet (measured 2026-12-12,
  Z8K_SC_TRACE). Its files in the guest /tmp are removed by plz.
- Compare one built program with the original procedure by procedure: `host/recon/plzcmp.py` (the PLZ procedures
  found by their prologue `push @r15,r14; ld r14,r15`).
