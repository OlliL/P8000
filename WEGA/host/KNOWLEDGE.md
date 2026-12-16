# WEGA tool chain: what we know

For the procedure of reconstructing a binary (function starts, libc cut, own code, C work file, findings,
split, link) read `host/HOWTO_reconstruct.md` first. This file holds the facts.

## Directory layout

- `WEGA/src/...`  WEGA source code, as it would sit in /usr/src of a WEGA
  system, compiled by the WEGA tools (cc, scc, cas, as, ld, gld, ...) and
  meant to build with WEGA's own `make` as well. Layout as in V7
  (/usr/src/cmd): a command with one source file is a file in `src/cmd/`
  (`ar.c`, `tar.c`, ...); a command with several files or its own libc part
  has its own subdirectory with its own Makefile (`doscopy`, `standalone`,
  `BOOT0`, `cas`, `cc`, `size`, `strip`, `ranlib`). Where
  several shipped versions of a command exist (`pburn` 1.4/2.1/2.3/2.6,
  `copydisk`, `format`, `verify` 1.5/1.6, `standalone/sa.diags` p8000/p8000c),
  every version has its own subdirectory and the Makefile one level up builds
  the version shipped with WEGA 3.1. Start-up variants are in
  `src/lib/libc/nonseg/crt/`, libc.a and slibc.a in `src/lib/libc` (`src/lib/README.md`), the other libc versions (libc states inside
  size, strip, ranlib, cc) in `src/lib/oldlibc`, headers in `src/head`, kernel in `src/uts`. Objects
  and programs are built next to the sources. `make` there needs the tool
  variables (`CC SCC CAS AS LD GLD AR STRIP`; `src/cmd/cas` also `SLD`,
  `YACC`); `src/make_cmd_linux.sh` is the owner's wrapper that runs `make`
  with the original tools under z8k-emu and the host driver `host/cc/cc` as
  `CC` (it holds the owner's local paths; the generic recipe is in `CLAUDE.md`).
- `WEGA/host/...` the Linux side. `z8k-emu` (the oracle that runs the original
  binaries), `tools` (analysis scripts), and the Linux-native cross tools
  `cc`, `scc` (the drivers), `popt`, `cas`, `ar` and `ranlib`, `strip`, `size`
  (`binutils`): their source is in the same directory, they behave like the
  WEGA originals and replace the emulator calls later. Check scripts and
  `Makefile` targets: `make -C WEGA/host check` (cc, ar, binutils, cas, popt,
  libc, oldcc). `make -C WEGA/host checkall` builds `src` with the original
  tools under the emulator (`host/tools/wbin.sh`), installs it into an empty root
  and compares every file with the original (`cas` differs, see "cas: decompilation").
- `WEGA/contrib/...` third-party and own extras, unchanged.

Living document. Goal: rebuild the WEGA tool chain (cc, scc, cas, as, ld, sld,
gld, ar, ranlib, libc, ...) as C that builds on modern Linux and produces
byte-identical objects and binaries. Long-term goal: the whole WEGA OS as
sources. See `HANDOFF_wega_disasm.md` for the state and the next steps, and
`../CLAUDE.md` for how to compile and where to look things up.

Facts here come from documents (man pages, WEGA-Dienstprogramme Band A/B)
or from measurements on the original files. Guesses are marked as such.

## Inputs (not in git)

Copyrighted material and original binaries stay out of the repository.
Local copies used in the work:

- WEGA man pages (man0..man7, manM), German. They are also inside the file
  tree below as packed files (`usr/man/man1/gld.1.z`); the original `pcat`
  reads them under the oracle: `z8k-emu -r ROOT /usr/bin/pcat
  /usr/man/man1/gld.1`.
- WEGA-Dienstprogramme Band A (calling conventions, Teil 7) and Band B
  (cas assembler, Teil 2; C specifics, Teil 5), transcribed by the owner
  (may contain typos).
- The WEGA file tree from the owner's machine, as an original tar and as a
  big-endian binary cpio (uuencoded). Not a stock install, but all tool
  chain files are present. tar and cpio agree byte for byte on every tool
  chain file; only runtime files (utmp, wtmp, logs, core) differ. This tree
  is the reference for every "identical": the version
  subdirectories under `src/cmd` build exactly the versions found here (the
  owner calls them the versions shipped with WEGA 3.1; the SCCS ids in the
  binaries end in `87wega3.2`; the suffix is a literal string in the binaries, not an
  identifier with a meaning: the owner reports that the WEGA developers edited out what looked like ZEUS or
  Zilog provenance from the binaries, so such strings are reproduced as they are, not interpreted or corrected).
- WEGA 3.1 start and floppy disks (images and raw conversions). The owner
  compared `BOOT0` and `standalone/sa.diags` with them; `sa.diags` is not
  part of the file tree.
- Z8000/Z8001/Z8002 CPU manuals (scans with OCR text) and the books named in
  the old handoff (Leventhal, Moore, Mateosian). Not in git.
- Kernel sources (KERN 3.2, EAW/ZFT 1985-89) with the owner's hand
  decompilations of 17 files (author "O.Lehmann", based on Plexus/V7):
  clist.s mem.c partab.c sys.c tt0.c tty.c acct.c break.c lock.c nami.c
  sig.c subr.c sys2.c sys3.c sys4.c sysent.c ureg.c. These are test input,
  never a reference for byte equality.

Note: the `*.o.asm` kernel listings from 2009 were made with MAME's
debugger disassembler (not with WEGA's adb) and decode segmented code as
non-segmented. Not used.

## Ground rules from the owner

The rules for the work (language, git, Makefiles, originals, Plexus) are in `WEGA/CLAUDE.md`. Not repeated here.

## Files of the tool chain

All binaries are stripped (`SF_STRIP`: no relocation, no symbols).
Size = s_imsize, I&D = combined (E?07) or separate (E?11).

| file | magic | mode | text | data | bss | modules (SCCS ids in the binary) |
|---|---|---|---|---|---|---|
| /bin/cc | E707 | nonseg | 11228 | 2940 | 2192 | driver |
| /bin/scc | E707 | nonseg | 11240 | 2966 | 2192 | driver |
| /lib/cpp | E707 | nonseg | 13064 | 3418 | 23766 | cpp.c 1.5, cpy.y 1.2, yylex.c 1.1 |
| /lib/clist | E707 | nonseg | 5328 | 550 | 1800 | clist.c (no SCCS line; src/cmd/clist.c written from the binary), libc-v2 |
| /lib/cparse | E711 | nonseg | 48896 | 18584 | 28804 | cgram1.y 2.5, code1.c, comm1.c, local1.c, optim1.c, pftn1.c, scan1.c, sym1.c, trees1.c, vinit1.c, xdefs1.c, common, optim |
| /lib/scparse | E711 | nonseg | 49152 | 18634 | 28804 | same module set as cparse |
| /lib/codgen | E711 | nonseg | 53760 | 27084 | 17522 | allo3, comm3, lcl3, local3, match3, optim3, order3, rdr3, reader3, regallo3, regs3, table3, table3.nzcc, tr3, wrt3 |
| /lib/scodgen | E711 | nonseg | 54784 | 28730 | 17512 | as codgen, table3.szcc instead of table3.nzcc |
| /lib/gopt | E611 | seg (4 segments) | 65534+... | | 42496 | alias2, beta2, comm2, debug2, dom2, ebbo2, flow2, init2, live2, lpind2, lpinv2, quads2, rdr2, reader2, reg2, wrtil2 |
| /lib/popt, /lib/spopt | E711 | nonseg | 22272 / 22528 | 3308 / 3312 | 3420 | z20.c 1.3, z21.c 1.4, z22.c 1.6, z23.c 1.6 |
| /bin/cas | E611 | seg (segs 4,5,7,8,9) | 46848 | 38360+1280+1280+1280 | 12328 | parser.y, main.c, getops.c, ifile.c, ofile.c, pst.c, assemble.c, error.c, expr.c, gen.c, instr.c, itable.c, jpr.c, jpr2.c, listing.c, locntr.c, nodes.c, ntable.c, optim.c, p2loop.c, scanner.c, ssymtab.c, stable.c, subr.c, symbols.c, table1.c, table2.c |
| /bin/ld | E711 | nonseg | 18944 | 2748 | 27082 | ld.c 1.18, copyname.c 1.3, printname.c 1.5, symbols.c 1.8, crt0.s |
| /bin/sld | E611 | seg | 38912 | 7090 | 31054+63488 | ld.c, ldm.c, dump.c, ext.c, swap.c, copyname.c, printname.c, symbols.c, malloc.c, scrt0.s |
| /bin/gld | E607 | seg | 22924 | 4652 | 4680 | gld.c, malloc.c |
| /bin/ar | E707 | nonseg | 10060 | 2296 | 1738 | ar.c 2.2, malloc.c 3.3, crt0.s |
| /usr/bin/ranlib | E707 | nonseg | 7124 | 568 | 9560 | ranlib.c 1.1 |
| /bin/nm | E707 | nonseg | 10870 | 1116 | 9278 | nm.c 2.6, malloc.c, crt0.s |
| /bin/size | E707 | nonseg | 5652 | 518 | 5124 | size.c 2.1, crt0.s |
| /usr/bin/strip | E707 | nonseg | 8146 | 886 | 5198 | strip.c 1.2, crt0.s |
| /usr/bin/objhdr, objdu | E707 | nonseg | 6926 / 8684 | 1280 / 1488 | 1036 / 1046 | objhdr.c 1.5, objdu.c 1.3 |

Runtime and libraries: crt0.o, mcrt0.o, scrt0.o, smcrt0.o, libc.a (180
members), slibc.a (185), libm.a / slibm.a (17), liby.a / sliby.a,
libl.a / slibl.a, doprnt.o / sdoprnt.o, cnvt.o / scnvt.o, the full
/usr/include. Each library contains a member `Library.SC` with the SCCS
ids of the member sources (e.g. `crt0.s Rev 3.2`, `fgets.c 2.1`). libc.a
has no `__.SYMDEF` (not ranlib'ed). Missing on the machine: libu8000.a /
slibu8000.a (native disassembler library, disasm(3)), lint1/lint2.
(`/usr/lib/yaccpar` is there: the original `yacc` runs with it, see "Done:
parser".)

Oracle pairs with original source and object: `/usr/sys/dev/{lp,udev1..6}.c`
vs members of `/usr/sys/dev/LIB2`; `/usr/sys/conf/wpar.c` vs `wpar.o`
(built with `scc -O -c`, see `make.wega`); `bstart.c` vs `bstart.o`.
The kernel sources cover most members of LIB1/LIB2. Each kernel object
carries its revision string (e.g. `_breakwstr`).

The kernel assembler sources (mch.s, event.s, fpe.s, ...) are PLZ/ASM
(`as`), not cas syntax. They are still a ground truth for encodings.

## Compiler pipeline (cc(1), scc(1))

- `cc` (Z8002 code): `/lib/cpp` -> `/lib/cparse` -> [`/lib/gopt`, `-Ol`
  loops, `-Or` registers and loops] -> `/lib/codgen` -> [`/lib/popt`, `-O`]
  -> `cas -u -o x.o` -> `ld -X -e start /lib/crt0.o ... /lib/libc.a`.
  `/lib/clist` for `-Sl`. Profiling `-p` uses mcrt0.o. Temp files /tmp/cc.?.
- `scc` (Z8001 code): `/lib/cpp` -> `/lib/scparse` -> `/lib/scodgen` ->
  [`/lib/spopt`] -> `cas -o x.o` -> `sld -X -e start /lib/scrt0.o ...
  /lib/slibc.a`. No global optimizer.
- PCC derived (System III C): void, enum, struct assignment, unsigned char,
  initialised bit fields. `u8000` predefined as 1.
- Register variables r8..r14 (nonseg, 7) / r8..r13 (seg, 6); `register
  char` ignored. int/short 16, long 32, pointer 16 (nonseg) / 32 (seg),
  float 32, double 64 (80 bit in registers).

### Code generator output (strings in scodgen)

The code generator prints cas source through format strings, e.g.:

```
	.psec data / .data / .even / L%d: / .addr L%d     (switch tables)
	.psec / .code
	~L1 := %u / ~L2 := %u                               (frame sizes)
	}	/* %s */                                         (end of local block)
	ldm	%s,_stkseg+%d(fp),#%d / ldm _stkseg+%d(fp),%s,#%d
	ld	r%d,|_stkseg+~L1+%u|(fp)
	inc	fp,#~L2 / add fp,#~L2 / dec fp,#~L2 / sub fp,#~L2
	tcc	eq,A1 ... tcc ugt,A1, tcc feq,A1 ... (float compares)
	.extern	__fltuse
	.line	%d	%s
	extsl rq4 / subl rr4,rr4 / ldk A1,#0
```

So: each function is a local block `{ ... }`, stack frame offsets are
written as `_stkseg+~L1+n` with `fp` (frame pointer register name), in
segmented mode as short-offset indexed addresses `|_stkseg+...|(fp)`.
Floating point uses EPU mnemonics (`fadd`, `fldd`, ...).

## Calling conventions (Band A Teil 7, Band B Teil 5)

- Scratch r0..r7. Safe r8..r14 (nonseg) / r8..r13 (seg).
- Stack pointer r15 (nonseg) / rr14 (seg); optional frame pointer r14 / rr12.
- Arguments left to right into r7, r6, ... r2: the highest free register of
  matching length whose byte subregisters are all free (long -> rr6, rr4,
  rr2); floating point into fr3..fr0. Once one argument is on the stack, all
  following ones are too. Results from r2 upward (long in rr2), fr0 upward.
- Floating point arguments (measured 2026-10-27 with `scc -O -S`): a `double` parameter comes in f3 for the last one, then
  f2, f1, f0 for the earlier ones (K&R order). The caller stores the value and loads it with `fldd f3,mem`; the callee spills
  each with `fldd` at the prologue. Word arguments follow the word rule (r6 for the first in the test, r5 r4 r3 r2 after a long).
  Varargs (`...`) are not in the old cc: the message printer 0x79ca takes the long format in rr6, four words (r5..r2) and four
  doubles (f0..f3). Its prologue spills the doubles (`fstd` at the frame) and the words, then copies the words to an argument
  block (words at 0x36, doubles at 0x3e..0x55) and calls the format core 0x7c26 with that block; 0x7c26 walks it like
  `_doprnt` in `src/lib/libc/common/stdio/doprnt.c` (`*(double *)ap`, `_align` for longs).
- Argument blocks of a call (measured 2026-10-27): a block of words and doubles that is passed by address is built
  with separate scalar locals (`int wb0; ... double db0;`) and the address of the first one is passed in the call
  (`&wb0`). Arrays or structs passed by address are stored through a pointer (not frame-direct). Shown by 0x79ca.
- Saved registers in the frame as after `sub r15,#2n; ldm @r15,rx,#n`.
- One register serves as frame and stack pointer; no frame chain.
  setjmp/longjmp are replaced by setret/longret.
- Big endian.

## cas assembler (Band B Teil 2, cas(1))

- Two passes, yacc parser (`parser.y`, error "Yacc stack overflow"),
  intermediate file /tmp/as*. Symbols enter the symbol table in order of
  definition.
- Options: `-d` internal labels into the symbol table, `-l` listing,
  `-o objfile`, `-u` undefined symbols become external.
- Labels: `L:` internal, `L::` global, `~L:` local (only inside `{ }`),
  `.extern`, `.comm size,names`. Assignment `:=`, global `::=`.
  Numbers `%FA2E`, `%(8)7726`, `%(2)1001`. Comments `//` and `/* */`.
  Separators blank, tab, `;`. Strings with escapes incl. `\%nn`.
- Operators: unary `+ - ^B ^C ^F ^FD ^FS ^S ^O`, binary `* / ^< ^> ^$ ^| ^X
  + -`, all unsigned 32 bit. `<<seg>>offset` long segmented address,
  `|addr|` short offset.
- Directives: `.seg .nonseg .even .odd .line .comm .extern .code .data .bss
  .psec [name] .csec name .asec .byte .word .long .quad .extend .addr .blkb
  .blkw .blkl`, debugger `.stable .stabn .stabp .stabr`. Start state: data
  area of the unnamed psec. Up to 256 sections.
- `JPR`/`CALLR` pseudo instructions: JR/CALR when the target is in the same
  section and in range, else JP/CALL. Decided early (long) when `.=` is used
  or a difference of two relocatables spans an optimisable jump.
- cas(1) lists as unsupported in this release: floating constants and
  `^F ^FD ^FS`, `.quad .extend .asec .csec`, `.psec` in nonseg mode,
  `.line`, `\` continuation, `^B ^C`. (To be checked against the binary;
  the code generator does emit `.line`.)

## s.out object format (a.out(5), /usr/include/s.out.h)

- Header `struct s_exec`, 24 bytes, big endian: `int s_magic; long s_imsize;
  long s_bss; unsigned s_segt; unsigned s_syms; long s_entry; unsigned
  s_flag; unsigned s_codesz; unsigned s_unused`.
- Magic: E607 / E611 / E605 segmented (combined / separate I&D / overlay),
  E707 / E711 / E705 nonseg, E507 / E511 / E505 8 bit.
- Flags: SF_STRIP 1, SF_OPREP 2, SF_Z8 4, SF_Z80 8, SF_SEND 0x10,
  SF_7FSTK 0x20.
- Segment table at 0x18, `struct segt` 16 bytes: `char sg_segno, sg_coff,
  sg_doff, sg_boff; unsigned sg_code, sg_data, sg_bss; int sg_atr; long
  sg_unused`. sg_atr: CODE 1, DATA 2, BSS 4, STACK 8, OCODE 0x10, ODATA
  0x20, OBSS 0x40, BOUND 0x80.
- Then text of all segments, data of all segments, relocation (same size
  as the image, one word per word, absent if SF_STRIP), symbols.
  Verified: file size = 24 + s_segt + 2 * s_imsize + s_syms for all kernel
  and library objects.
- Relocation word: bit 3 = 1 external: bits 2-0 kind (0 16 bit value /
  offset, 1 segment part, 2 short segmented address, 3 12 bit relative
  CALR, 4 16 bit relative LDR/LDAR), bits 15-4 symbol index. Bit 3 = 0:
  bits 2-1 area (abs, text, data, bss); bit 0 = 1 segmented: bits 15-8
  segment table index, bits 6-4 kind as above.
- In the code, a long segmented address to an external symbol is stored as
  `8000 0000` (segment bit set, offset = addend).
- `struct s_nlist` 14 bytes: `long sn_value; char sn_type; char sn_segt;
  char sn_name[8]`. Long names: `sn_name[0]` has bit 7 set, low 7 bits =
  length including the length byte; the name continues over the following
  entries, zero padded to whole entries. Types N_UNDF 0, N_ABS 1, N_CODE 2,
  N_DATA 3, N_BSS 4, N_REG 0x14, N_SN 0x1E, N_FN 0x1F, flags N_EXT 0x20,
  N_SEG 0x40. Undefined external with value != 0: common of that size.
- The symbol number in an external relocation word counts 14-byte entries,
  so a long name that spills into following entries also uses up their
  numbers (e.g. section name `udev2_s_p` takes two). Verified: with this
  numbering all 13882 external relocations of the libraries point to
  undefined symbols.
- Objects from PLZ/ASM (`as`) carry section name symbols (N_SN) like
  `udev2_s_p` / `udev2_s_d`.
- Segmented C objects (scc) have two segment table entries (code in segment
  0, data in segment 1; data symbols have values 0x01xxxxxx). A
  hand-written cas object (clist.o) has one entry with code and data.

## ar format (ar(5), /usr/include/ar.h)

`ARMAG` 0177545 (0xFF65), then per member `struct ar_hdr { char
ar_name[14]; long ar_date; char ar_uid; char ar_gid; int ar_mode; long
ar_size; }` (26 bytes), data padded to even length. ranlib adds a first
member `__.SYMDEF` (entries of 12 bytes, see the ranlib section; checked
against the `__.SYMDEF` that the original ranlib produces under the oracle,
see "ranlib, strip, size on the host").

## ld / sld / gld (ld(1), sld(1), gld(1))

- ld: nonseg and 8 bit. Options -b, -d, -e, -i, -l x (/lib, /usr/lib,
  /z/bin/lib), -N s|l, -o, -r, -s, -t, -u, -w, -x, -X (keep locals except
  section names and names starting with `L`). Reserved _etext, _edata, _end.
  Libraries are searched once in order.
- ld and sld take no archive member for a common (an undefined name with a size): measured 2026-11-29
  (`host/recon/matrixfind.py --log`, the names of code of each program before strip against the members taken):
  /bin/chkin (ld) has not the member of _tmpnam and _tmpfile, /bin/ps (sld) not that of _swap, though each defines
  a name that is a common of the program.
- sld: segmented; -M/-R map sections to segments, segments 0..127;
  `__.SYMDEF` is searched repeatedly. Kernel link: `sld -Ns -o wega -e start
  -X -i -Ms62 ...`.
- Which linker (measured): `scc` links with `/bin/sld`, with `-X -e start -z`. The string `gld` does
  not occur in the `/bin/scc` binary, so `gld` is not part of the `scc` pipeline (the driver `host/cc`
  built as `scc` is checked against the original, 74 command lines identical). `gld` is for very
  large programs and is called by hand (owner). Do not confuse the two (`sld`, not `gld`).
- gld (gld(1), `gld.1 1.0`, "segmented U8001 loader for very large programs"):
  segmented like sld; sections can be placed in logical segments, the
  default mapping is text in segments 0-31, data 32-63, bss 64-95, stack
  segment 128; segments can grow to `0xFFFE` by system calls. Options `-e label`, `-l x` (= `/lib/slibx.a`, then
  `/usr/lib`, `/z/bin/lib`), `-L path`, `-o name`, `-s`, `-t`, `-w`, `-M`
  (prints the library modules loaded). Libraries are searched at the position
  of their name; `__.SYMDEF` is searched repeatedly. No relocation information
  stays in the output (cannot be used for another gld run); no output file
  when references stay unresolved; `_stkseg` is reserved. WEGA programs use
  `-e start` with `/lib/scrt0.o`. Verified use: `pburn` 2.1 is compiled with
  `scc -c` and linked with `gld /lib/scrt0.o <objects> /lib/slibc.a -o pburn`;
  the result is byte-identical to `/bin/pburn`.

### ld on the host (`host/ld/nonseg`, taken over from `src/cmd/ld`; measured with the original `/bin/ld`, ld.c 1.18)

`host/ld/nonseg` is `src/cmd/ld` ported by the rules of `HANDOFF_wega_disasm.md` (146 command lines identical to the original in the corpus
`compare/ld`, also built with the sanitizers; `-Wall -Wextra` fgets). It has everything of the source (8 bit objects E507/E511, `-T`, `-v`). The
structures that come from or go to a file, and the names that run over several entries of the symbol table, are kept as the byte image of the
Z8000 (big endian) and read with `rd16`/`rd32`; the integers of the program are `int16_t`/`int32_t`. Where the original reads outside its
data the host does the same on defined data: `areas[4]` (a kind of 4 in `place_sec`) is an all-zero entry, `libpath` has 26 bytes (the name
"/z/bin/lib/libxxxxxxxx.a" runs into `spare7054`), `sym16` has 10 entries (140 bytes) behind it for a long name at its end, `symhash[]` entries
behind a long name are null and are skipped where the original stores 0 at address 0. The heap of the original (64 KB: "Symbol table overflow",
"table of contents overflow") is `malloc`/`realloc` here. Facts found in the binary and by comparison:

- **Two passes.** Pass 1 runs while the arguments are read (an option and a file are handled in the order of the command line, `-u`/`-e`
  enter their symbol at that point): it collects the global symbols and the sizes. Pass 2 (after the options) reads the files again in
  load order and writes the image. Output: header, text, data, relocation (only with `-r`), symbols. Without `-r` the output has
  `SF_STRIP` (the relocation is dropped) but keeps the symbols (`-s` drops them).
- **Global symbol table** = array of 14 byte entries (`s_nlist`); a long name continues in the following entries (first name byte
  `0x80 | (length+1)`, the entry number of a symbol counts these slots, so a relocation index is the slot). Order = order of first
  mention (also a reference); the symbols are written in this order after the local ones. With `-Ns` the names are stored whole but
  compared by their first 8 characters.
- **Stale byte.** The `segt` byte (offset 5) of a global entry is never written: it keeps what the slot held before. The entries of an
  archive member that was dropped (it defined nothing that was undefined) stay in the array, so an entry that reuses their slots carries
  an old byte (for example `0x74` from a long name). `host/ld` keeps this byte per slot (`stale5`) to write identical files.
- **Locals** are copied from the objects in load order, each file after an `N_FN` entry (file name: the base name, or the member name,
  cut to 8 characters; value = start of its text). `-x` and `-s` drop all of them, `-X` drops `N_SN` and names that begin with `L`, `-S` keeps
  only the types 0, 2, 3, 4.
- **Archives.** Without `__.SYMDEF` the members are scanned once in order: a member is loaded when it defines a symbol that is undefined
  at that moment (its symbols are entered tentatively and removed again if nothing was needed; only a larger common size of an
  existing undefined symbol survives). With `__.SYMDEF` (12 byte entries `{long offset, char name[8]}`, a long name continues in the
  following entries and starts with the length byte `0x80|len+1`) the table is scanned again and again until nothing is loaded; a
  `__.SYMDEF` older than the archive file gives "out of date (warning)" and a plain scan. The original `ranlib` loses most long
  names (see the ranlib section), so the tests make the tables with `host/ld/test/mklib.py`.
- **Commons and special symbols.** An undefined symbol with a value is a common of that size; unless `-r` (or `-d` with `-r`) it is
  allocated (size rounded up to even, in table order) in front of the bss, whose symbols follow it. `_etext`, `_edata`, `_end` are only
  looked up, never entered: they are defined (code: text size, data: data size, bss: bss size) when they are undefined with value 0,
  otherwise the message "-- Multiply defined" is given.
- **Undefined symbols** (value 0, not the three above) without `-r`: the list "Undefined:" and one name per line go to stderr, the
  output becomes a relocatable one internally (relocation kept, `-s`, `-O`, `-b`, `-t` dropped), and the output file is removed because
  the exit status is 1.
- **Relocation** (E711 objects, data addresses start at 0, bss addresses at the data size): internal text/data/bss words get the base
  of their area, external words the value of the symbol; with `-r` an external word of a still undefined symbol keeps its kind and gets
  the index `slot + number of local slots`, a defined one becomes an internal relocation of the type of the symbol. The kinds 1 to 4
  (segment part, short address, relative) are not changed by `ld`.
- **Areas** (`-b`, `-t`, `-i`): records 0 program (anchor), 1 text, 2 data, 3 bss (commons in front). An area starts where the area it
  follows ends (text follows the anchor, data the text, bss the data; with `-i` the text starts at 0 and the data follows the anchor).
  `-bX [sel]` sets the start (rounded up to 256, the warning "top or bottom rounded" is given), `-tX` sets the end (start = (X - size)
  & 0xFF00, size rounded up to 256). An area in front of an area with a selector is padded so that its end is a multiple of 256; with
  `-i` and without `-r` the text size is rounded up to 256. `-b`/`-t` without a selector (letters `t`, `d`, `b`) is moved to the text
  (data with `-i`) and overrides the selectors of the other areas ("warning, -b overrides -bt"). The areas must not overlap ("X and Y
  areas overlap", error). The segment table holds the padded sizes; `OCODE`/`ODATA`/`OBSS` (0x10/0x20/0x40) and `coff`/`doff`/`boff` (address
  / 256) are set for the areas with a selector. `-r` overrides `-b`/`-t`.
- **Exit status.** It is the level of the last message (0 warning, 1 error), not "any error": the warning "only 8 characters of name
  are significant" that comes while the undefined list is printed turns the status back to 0. A fatal error (bad option, cannot open,
  Bad format, ...) ends with status 4, no arguments with 4, "cannot create output" with 2.
- **Checks in pass 2:** a symbol defined with another type or value than in the table gives "- Multiply defined" (error).

### sld on the host (`host/ld/seg`, taken over from `src/cmd/sld`; measured with the original `/bin/sld`, ld.c 3.8)

`host/ld/seg` is `src/cmd/sld` ported by the same rules (91 command lines identical in the corpus `compare/sld`, also with the sanitizers; `-Wall -Wextra`
fgets; all options of the source: `-f`, `-A`, `-b`, `-t`, `-M`). Differences from the original source: `get_block(-1)` (the index -1 of `copy_blocks`) is an
all-zero block, the words of the output are written big endian, a segment record of `p1seg`/`p2seg` is decoded from and encoded to its 16 byte image, the
value of a symbol is a long whose high word is the segment (`map_sym`, the high word is cleared by `& 0xffff`), 16 bit sums are cut where the original
adds `unsigned` words (`middle`), and `load1` has the two parameters the callers pass (the original declares a third that nobody passes). Earlier it was
an independent reconstruction that wrote the same files on 91 command lines (`make -C host/ld check`), among them the `cas` link of `src/cmd/cas`
(`-i -s -e start -z -Mt4 -Md5 -Mb5 ... -Md7 stable.o ...`) and the kernel link of `usr/sys/conf/make.wega` (`-Ns -e start -X -i -Ms62`, the
objects of the system and its LIB1/LIB2, a `ver.o` of our own). It shares the symbol table, archive and message logic with `ld.c`
(see "ld on the host"); `sld` is another program (it has `dump.c`, `ext.c`, `ldm.c`; the debug dump strings are in the binary but no
option reaches them). Facts:

- **Objects.** Segmented objects have one segment table entry per section kind (scc: entry 0 code, entry 1 data; `signal.o`: 3 entries). A
  symbol value is `entry << 24 | offset`, the `segt` byte is the entry; commons are undefined symbols with the size as value. In an entry
  that holds code and data (cas with one `.psec`) the data offsets count from the start of the entry: subtract the code size (and the
  data size for bss), as in a combined `ld` object.
- **Streams and chains.** `-M n` sets the start segment of text, data and bss (with `-i`: text n, data and bss n+1), `-Mt/-Md/-Mb n` one of
  them; the options act on the files that follow, the rightmost conflicting one wins. Default: all 0, with `-i` text 0, data and bss 1.
  The sections of one start segment form a chain of segments. A section that does not fit (limit 0xFFFE bytes per segment, code + data +
  bss) goes to the lowest segment number that is neither in use nor the start of a chain.
- **Placement.** Text: first fit over the chain. Data: first fit from the last segment of the chain that holds text on (so data does not
  fall back into an earlier segment). Bss of the files and the commons together form one block: if it fits behind the last segment it
  goes there, else it gets a segment of its own (the number above all used ones) when it fits into one segment, else it is split
  next-fit from the last segment on. Inside a segment: code, data, bss. A segment is padded by a full or partial 256 (new size =
  `(size | 0xFF) + 1`, at most 0xFFFE), the pad belongs to the last area (bss, else data, else code); the segment made for the bss block is
  not padded (the old sld of yacc 06/83, sldo with OLD_SLDP, pads the segment the bss block did not fit behind, when all
  blocks are placed). Not seen the same way in the original: more than one start segment overflowing in combined mode (it writes segment 0xFF
  and `_end` = 0), a `-M` that changes between the files with large sections, `-M` with the `:t`/`:b` offsets and the `+file+` lists, `-f`,
  `-A`, `-b`, `-t`: not implemented.
- **Table.** Entries in the order of the segment numbers; the image is, per segment, its code and then its data (not all code first).
  `atr`: 1 code, 2 data, 4 bss, 8 stack; a stack in a segment that also holds other areas ors the 8 in. `-R n` makes an empty entry
  (atr 4) and reserves the number. Header: magic E611 with `-i`, E605 with `-O`, else E607; flag 1 (no relocation), 0x20 with `-z`
  (stack segment 127, no entry); entry = the symbol of `-e`, else offset 0 of the lowest text segment.
- **Stack.** `_stkseg` is defined by the linker (type 0x61, segt = segment). A stack entry is made only when `_stkseg` is referenced or `-Ms n` was
  given (without a reference: "sld: warning: _stkseg undefined" on stdout, status 1). Segment: `-z` 127; `-Ms n`; one used segment: that
  one; a plain `-M n` (or no `-M`) without `-i`, `-R` and `-Mt/-Md/-Mb`: the highest segment with code or data (no entry); else a new entry
  above everything used or named in `-M`/`-R`.
- **Symbols.** Defined externals get type | 0x40 (`SEG`), area symbols value `seg << 24 | offset` and `segt` = seg; `_etext`, `_edata`,
  `_end` = the end of the text, data, bss in the last segment of the chain that has such an area (the original gives 0 when it is an overflow
  segment that also holds earlier areas). The `segt` byte of the other symbols (abs, undefined) is the one of the object **plus the number of
  segment table entries of the files loaded before** (so `_u` of the kernel has 62 + 6). Locals: `N_FN` (value: start of the text of the file, 0
  without text) and the symbols of the file, area symbols moved; `-X` keeps `N_SN` here (unlike `ld`), drops names with `L`.
- **Relocation.** Kind 0 offset: add the offset; kind 1 segment part: `(x & 0x8000) | seg << 8`; kind 2 short address: `seg << 8 | (low byte + offset) & 0xFF`.
- **Undefined symbols and `-r`.** The output is relocatable (flag 0, relocation words kept, commons not allocated, the reserved symbols stay
  undefined, no padding, all external symbols type | 0x40, `segt` of the object without the entry base), and the file stays (status 1, "Undefined:"
  on stderr; unlike `ld`). `-r -d` defines commons and `_etext`, `_edata`, `_end`. A relocation word keeps the output **segment number** in bits 15-8;
  an external word of an undefined symbol gets `slot + number of local slots` as index. With `-i` and no `-z` the stack entry is also made when
  the output is relocatable by undefined symbols (not with an explicit `-r`).

### gld on the host (`host/ld/gld.c`, measured with the original `/bin/gld`, gld.c V1.0 06/22/88, ZFT-KEAW)

The source of the WEGA developers was `ld.c` of 4.3BSD (1986; 171, 2026-12-16), made to write s.out; not `sld` and not the `ld` of V7.

`gld.c` writes the same files and messages as `/bin/gld` (`make -C host/ld check`). `gld` is a loader of its own, not the `sld` with another
mapping: no `-i -r -R -z -M n -d`, no relocation output, no stack segment entry; fixed mapping text segments 0-31, data 32-63, bss and
commons 64-95. Options (the letters of one argument are scanned one by one): `-L` (a directory attached: `-Ldir`; the rest of the argument
is not looked at), `-M` (prints the file names and, with a tab, the loaded members), `-e sym`, `-l x`, `-o file`, `-s`, `-t`, `-w`; `-X -i -x
-z` are accepted and ignored. All messages go to the standard output. Facts:

- **Messages.** `error(level, text)`: "gld:" in front of the first message only (until an error or warning has set the status), then the
  file name, `(member)` for level 0/1, `: `, the text. Level 1 ends the program (status 4, removes `l.out`), level 0 is a warning (the
  final status becomes 2, the output file keeps mode 0666 & ~umask instead of 0777 & ~umask), -1 a message only. Undefined symbols:
  `Undefined:` and the names, then level 1 with an empty text ("gld:" alone on the line).
- **Passes.** Pass 1 loads the objects and the needed archive members in argument order and builds the symbol table (symbols of the
  output in table order, locals are dropped, `segt` byte always 0, the 0x80 of an archive definition is dropped on output). Between the
  passes: `_stkseg` (if referenced) becomes ABS|EXT 0x7F000000, commons are allocated in the bss in table order (an even address when the
  size is at least 2; the symbol becomes BSS|EXT), the three current segments are padded to a multiple of 256, undefined symbols are
  reported. Pass 2 reads the loaded objects again in the same order and copies and relocates the text and data.
- **Placement.** Per entry of an object, in order: code, data, bss go behind what is in the current segment of their kind; when
  `size + new >= 0xFFFE` the segment is padded to a multiple of 256 (at most 0xFFFE) and the next number is used (limit 32 text, 32 data,
  32 bss segments: "too many text segments"). A symbol value is `segment << 24 | offset` of the area it is in; data offsets are not
  corrected by a code size (objects of the compilers have one entry per area). The image of an object holds code and data entry by
  entry (not all code first); this holds for `sld` too (fixed in `sld.c`, `tools/sout.py`).
- **Output.** Header magic E611, flag 0x21, `entry` = value of the `-e` symbol (a warning "entry point not in text" when it is not a text
  symbol; 0 without `-e`), `imsize` = text + data, then the segment table (text, data, bss segments, even when empty), the images, the
  symbols (not with `-s`). The file is written as `l.out` and renamed to `a.out` unless `-o` is given (then it is written under that
  name, an existing executable file keeps its mode).
- **Symbols.** The first definition wins; a common is replaced by a definition of another type (a definition of type text is ignored
  when the common has a non-zero size). Archive: with a table of contents (`__.SYMDEF`) the entries are scanned repeatedly while symbols
  were added; the name is the C string at `e+4` of the 12 byte entry (so long names never match); an entry whose symbol is defined by a
  plain object gives "- warning  symbol (x) redefined" (not with `-w`). Without a table every member is tried once in order; a member
  is loaded when it defines a symbol that is undefined or a common. A table older than the archive: "warning: table of contents is out
  of date" and the members are tried as without a table (the table itself skipped). The member `Library.SC` is skipped. Pass 2 warns
  "   name: gld:file:  - warning: multiply defined" (`-w` silences) when a definition differs from the first one.
- **Relocation.** Same word format as `ld`/`sld` (kind 0 offset, 1 segment, 2 short, 3 12 bit relative, 4 16 bit relative). Kind 3 and 4
  against an external symbol print "extern 12bit rel. adr. name" (16bit: "extern 16bit rel. adr. name") on every use, fail with "external
  relativ adress(12|16) to another segment" and (12 bit) "relativ adress(12) to large". Kinds 2-4 of an internal reference only print
  "aufgeloeste short seg adress", "aufgeloeste 12bit rel. adress", "aufgeloeste 16bit rel.adress" and change nothing.
- **Not reproduced.** The original writes undefined data when no object was loaded at all (the table of segments is allocated with the
  first object: `gld libq.a` alone gives a header with segment number 127 and sizes of unrelated memory); the host stops with an error.
  The original hangs (or runs very long) when a single section comes near 64K (`gld` with one 60000 byte text); not investigated.

### sld: cut of the original (2026-10-27)

- `/bin/sld` (E611, stripped): segment 0 code 38912 bytes, segment 1 data 7090, bss 31054 (segment 1) and 63488 (segment 2).
  Data offsets in segment 0 addresses: `off & 0x7fff` (the `%8000` form). Stack segment 127 is `_stkseg`.
- Own code 0x0018..0x8680 (34408 bytes) assembles byte-identical as one block (`src/cmd/sld/sld_own.s`, `host/recon/libc.py cut -s`).
  Since 2026-10-27 the start 0x18..0x55 is `scrt0.o` (template `src/lib/libc/nonseg/crt/scrt0.s.in`); `sld_own.s` is 0x56..0x8680 (34346 bytes, verified from 0x56).
- Data references of the own code (decoded with the segmented flag, as the cut does): 348 direct and 58 indexed references
  into segment 1 (data), 442 direct into segment 2 (bss), 1816 stack references (segment 127). Data references do not say
  which module owns the code: a global of one module is used by code of another. The SCCS modules of the data (scrt0.s,
  copyname.c, dump.c, ext.c, ld.c, ldm.c, printname.c, swap.c, symbols.c, malloc.c) have no code boundaries yet.
  Correction: an earlier reading "only three direct data addresses" came from decoding with the non-segmented flag.
- Function boundaries of the own code (`compare/sld/findings.json`): 94 functions, entries = call targets and proven
- Start-up code of the segmented programs (2026-10-27, measured): the 62 bytes at 0x18..0x55 of `/bin/sld` are the same code as
  the start of `/bin/ps`, `/bin/pstat` and `/usr/bin/yacc` (stamp `@[$]scrt0.s`, revision 3.2). They differ only in the segment of
  `_environ` (sld and yacc: segment 2, byte 0x82; ps and pstat: segment 0, byte 0x80) and in the relocated words. The code takes
  argc and argv from the stack and sets `_environ` to argv + 4 * (argc + 1); it calls `_main` and then `__callex`, exit by `sc #1`.
  Template `src/lib/libc/nonseg/crt/scrt0.s.in` (ENVSEG, REVNUM, STAMPTIME); it assembles to these 62 bytes, and the stamp line equals
  the one in the program (sld and ps checked). Rows in `crt0.list` with template `scrt0`; `host/tools/crt0list.py` finds them.
  The SCCS list of the library (`Library.SC` in `lib/slibc.a`) carries the stamp 09/12/83 00:05:11 for scrt0.s (not a program).
  `_environ` (2026-12-05): `/lib/scrt0.o` declares it as a common of 4 bytes (`nm`: `0004 C _environ`), and sld allocates the
  commons in the order of first mention: scrt0 comes first, so `_environ` takes offset 0 of the commons segment (ENVSEG),
  where the code stores it (`ldl <<ENVSEG>>%0000,rr2`). The template has `.comm 4,_environ` since then: yacc needs it (all of
  its segment 2 was 4 bytes low without it); sld had the 4 bytes as `long spare0` in copyname.c (removed; the host copy
  of sld keeps no such variable either: its corpus [host] is unchanged), ps and pstat (ENVSEG 0) stay identical.
  starts. The start code 0x18 is not `/lib/scrt0.o`: `scrt0.o` (code 66 bytes) has the word pair `5df8 0000` after its first
  word, which sld lacks; the stack operands are 0x7f04/0x7f06 in sld and 0x0004/0x0006 in scrt0.o (relocated words of the
  stack segment, so the values may differ at link time: guess, not checked).
- Call form (checked with `compare/sld/fncheck.py`): scc emits `calr` for a callee defined in the same object within
  reach, `call` for an undefined callee or one out of reach (the original calls 0x3408 from 0x71c0 with `call`, the distance
  is above the calr range). The form of the final sld is therefore decided by the whole-file compile.
- Segment operands in the object are `<<0>>` (not linked); the stack is `<<127>>` after the link. Compare without segments.
- Stream layout of the input side (read from 0x7808 and 0x30a4, not yet confirmed by a draft): a long pointer to the next
  character at offset 0 (advanced by its low word at offset 2), a word count of the characters left at offset 4; count
  below zero refills through 0x86fa (filbuf-like, the stream as argument), a character pushed back goes through 0x8688
  (ungetc-like). The output side of 0x30a4 uses the same count at offset 4 and refills through 0x2f3a (`dseek`).
  `dseek` (2026-10-27, draft matches the instructions up to layout and register forms): the object at offset 12 is a
  pointer to one of two buffers (0x0004 and 0x020a, a counter word at offset 0 and the block number at offset 2). It seeks
  to block (v >> 8) * 512 on the file `infil`, reads 512 bytes into the buffer at +6, stores the word count (bytes / 2) at +4,
  and sets the pointer at offset 6 of the object to buffer + 6 + 2 * low byte of v.
  The write buffer of 0x3ac6 (flush) has another layout (word at offset 2, pointer at offset 4, end at offset 6).
- Word buffer object used by 0x30a4 (callers 0x2820, 0x287c, 0x2ef0, 0x3384 pass the address: base 0x0414, and 0x0424 at
  the second use): word count at +4 (0x0418, decremented by 0x30a4 and by 0x2e76), long pointer at +6 (0x041a, copied from by
  0x2e76), second word count at +10 (0x041e), and the counter at base-4 (0x0410) incremented on the refill path. The value
  returned by 0x30a4 is stored as a word by the caller (0x2e76). Layout from the callers; confirmed by the draft of 0x30a4 (get in sld.c, D2): the refill call f2f3a(object, (word at +2 + 1) << 8, -1) is equal.
- Field scanner 0x7808 (`scan_field` in sld.c, D2/D5): called only from 0x7578 in the deferred scanf front end 0x7526. Arguments:
  `rr6` = destination (may be 0), `rr4` = conversion word in the low half (`c`, `s`, `[` as 0x63, 0x73, 0x5b) and the field
  width in the high half (0x7530 with `%c` means width 1), `rr2` = input stream (layout above), and a pointer to the
  result count as fourth argument (on the stack). Returns 1 when a field was stored, else 0. The character class table
  0x17ba (filled by make_ccl 0x7956) decides the skipped and the stopping characters.
- Message function 0x79ca (own code, deferred): every call (about 90 sites) passes the format in `rr6` and up to four
  argument words in `r5`, `r4`, `r3`, `r2` (in that order; a long argument is the pair `r4:r5` or `r2:r3`), e.g. `ld r5,..`
  `ld r4,..` `ld r3,..` `ld r2,..` then `ldl rr6,#fmt` and `call 79CA`. It saves the argument registers into its frame and
  passes a pointer to them to 0x7c26 (the formatting core, deferred). Inferred from the call sites, not from its body.
- Error function 0x3408 (own code): the callers seen set `r7` (the level) and `rr4` (the message) and nothing else (not checked for all call sites); the printf
  arguments that 0x3408 passes on are therefore whatever the caller left in `r2`, `r3`, `r5`, the stack (a quirk to check).
  Layout read from the code (2026-10-27, `error` in `sld.c`): level `r7`, message `rr4`, two words `r2`, `r3`, three stack
  words after the frame; it prints the program name (`pname`), the file name (`pE4C0`) and the text `archdr` through the message
  printer 0x79ca, the message with the words (`r5` = the word from `r3`, `r4` = from `r2`, `r3` and `r2` from the stack, one more on
  the stack), a closing line, then calls `delexit` for level above 1 and stores the level in `errlev`.
- 0x85f8 (last own function) has no `ret`: it falls into the shipped ffltioc, whose first word 9e08 is a `ret`.
- libc part 0x8680..0x9800: the members of `/lib/slibc.a` except printf and doprnt, another revision
  (`src/lib/oldslibc`, `slibc-v9.a`; README.md there).
- Sources of the cut use the names of `host/tools/link_libc_seg.py` (module starts by module name, others `f<addr>`).

## codgen / scodgen (`/lib/codgen`, `/lib/scodgen`): reconstruction status

Second pass of a Portable C Compiler (PCC) derivation: `cparse` (pass 1) writes three files, `codgen` reads them and prints cas source.
`cc` calls `cparse -E base <x.p`, which creates `base.I` (the trees, text), `base.D` (initialised data, text) and `base.S` (symbol table,
binary, big endian), then `codgen [-l] [-p] [-R] -E base <base.I >x.s`; `gopt` (cc -O1..5) rewrites `base.I` in between. `-R`: register
variables for -O3/-O5, `-l`/`-p`: line numbers, profiling. `codgen` is E711 (non-segmented programs), `scodgen` generates Z8001 code.
Module versions (strings in the binary): reader3.c 2.5, rdr3.c 2.1, local3.c 2.4, order3.c 2.4, match3.c 2.4, allo3.c 2.4, regallo3.c 2.5,
comm3.c 2.1, common 2.5, table3.c 2.2 with table3.nzcc.c 2.4 (scodgen: table3.szcc), wrt3.c 2.4, regs3.c 2.5, lcl3.c 2.4, tr3.c 2.3,
optim3.c 2.4, all 08/83-10/83. The names follow PCC (`reader`, `match`, `allo`, `order`, `local`, `table`, `optim`, `comm2`). This is not
the Plexus `pcc` (it prints `csv2`/`cret2`); the Plexus sources only help to read the structure (private reference).

### Status (current)

Status of codgen and scodgen: `compare/codgen/FINDINGS.md`; both are byte-identical with v0p (`OLDCC.md`).

### codgen fidelity: method and reading rules
- **Limit of "D only (pattern-verified)"**: `patterns.py` checks the kind of each differing instruction, every extra or missing
  instruction included (`explained()`), and the order of moved blocks (`structure_flags`). The length gap is not a warning of its own:
  the 20 functions with a length difference (`acon`, `rsinsert`, `rsmerge`, `tcmd`, `markcall`, `conput`, `treeeq`, `shtemp`, `mapregs`,
  `makeblock`, `oregfix`, `readsyms`, `setstr`, `init`, `ncopy`, `fixstarg`, `argsort`, `rdsym`) were checked one by one in round
  "20 new cases": all their extra instructions are reloads (D3), frame changes (D1), byte operations (D8), the table form of a switch
  (D6) or the boolean value form (D7), with no unexplained instruction. The check is at the level of instruction kinds: `explained()`
  accepts a generic reload such as `ld rS,F` as D3 without proof of its purpose, so the verdict is a pattern verdict, not a proof of the
  per-instruction behaviour. A function whose original body is not cut at its last `ret` gets an explicit end (`orig_end` in
  findings.json, e.g. `rdsym` 0x1b64); `extent(..., explicit=True)` keeps the internal returns.

- The pairing is by name (object markers and source order, `locate.py`), then by the instruction multiset with addresses, frame offsets,
  call targets and scratch registers masked (`confirm.py`, `patterns.py`).
- The original declares `register` variables in an order that determines the registers: declaration order from r14 downwards (a `long`
  takes a pair); K&R parameters first, then the locals. A register parameter is copied from r7, r6, ... into its register at the entry.
- Some original functions keep register variables that nothing uses (`offstar` without SEG: `l`; `rfree`: `prev`; `oreg2`, `eread`,
  `fbegin`, `buildstar`, `rsbuild`). The source is shared with the SEG variant, so they are kept as `spareN` declarations.
- In leaf functions the shipped cc puts register variables into scratch registers where the original uses r8-r14 (D2). Those cannot match.
- The saved register sets (`ldm`) are equal for all non-leaf functions checked.
- Static functions without a symbol (only reached by `calr`) are named by their caller (`static_<address>` until named).
- Frame layout (segmented scodgen, measured on /lib/gopt 2026-11-21, `host/recon/framemap.py`): from 0 up the area for the stack
  arguments of the calls (`~L1`), then the saved register parameters, then the locals in the order of their declaration (the
  first declared has the lowest offset; a `char` takes the low byte of its word), then the locals of inner blocks (sibling
  blocks share places), then the temporaries of the expressions (`paroff`, reset at each statement), then the saved
  registers (`ldm`). An unused local still takes its place: a frame of the original larger than ours means an unused
  local (or a register variable that is an auto in the original), smaller means one too many (or one variable used for two
  purposes). `calr` reaches only a function of the same assembly file (the module boundary). A masked compare (fnc.py)
  hides all of this, and the wrong global, member or constant too: the strict compare of the linked file finds it.

### Function map of `/lib/codgen` (addresses of the original)

Module map by the version strings in the data, the string pools and the `calr`s (a `calr` never crosses a module: all 303 of the
program stay inside these ranges): `reader3.c` 0x2a (`options` .. `argprep`), `rdr3.c` with `rdr` 0x19ac, `local3.c` 0x2780 (`psuffix` ..
`mycanon`, the forwarder `main` 0x4868), `order3.c` 0x487e (`stoasg` ..), `match3.c` 0x5e92, `allo3.c` 0x66bc, `regallo3.c` 0x73f0, `comm3.c` with
`common` 0x854c, `table3.c` with `table3.nzcc.c` (no code), `wrt3.c` 0x8c0c, `regs3.c` 0x910e, `lcl3.c` 0xa7e0 (`gswitch`, `chk`, `clocal`), `tr3.c`
0xaece, `optim3.c` with `optim` 0xb178, then the C library from 0xbbc4 in the order of libc.a. Our source has these modules since 2026-11-02;
which of `wrt3`/`regs3` holds the functions without strings near the border is free, the bytes do not depend on it.

Operator numbers: `CM` (comma of the arguments) is 56, `COMOP` 59, `QUEST` 21, `UCALL` 72, `FCALL` 73, `UFCALL` 75, `INIT` 116;
`ULE .. UGT` are 86-89 and `FEQ .. FGT` 90-95.

`main3.c`: `options` 0x002a, `init` 0x019e, `main` 0x023c (the command loop; `{` begins a function: reads the sizes, the data file section,
the symbol file; `.` a statement tree into `delay`; a non-option argument is reopened as stdin and, a quirk of the original, scanned again
after the end of the input). `rdr3.c`: `rdin` 0x269a/0x26ae, `eread` 0x2480, the loaders of the symbol file (`rdsym` 0x1a86, `readsyms`
0x1b64, `readtab`, `readnums`, `readmems`, sorted tag list with binary search) and `mapnm` 0x20c0, `rddata` 0x19ac. `efcode3.c`: the function
exit and entry text (`efcode` 0x28f6, `epilog` 0x2990, `prolog` 0x2aca, `regargs` 0x2c0e).

`/lib/codgen` in detail: `reader3.c` (`codgen` 0x0aaa, `prcook`, `order` 0x0ba2 with the PCC structure and the tables at data 0x140/0x1a4,
`store` 0x1084, `constore`, `markcall`, `stoarg`, `cbranch` 0x12bc, `ffld` 0x15d0, `oreg2` 0x175e, `canon` 0x1884, `argprep` 0x18be,
`delay` 0x0838 with `delay1`/`delay2`), `gen3.c` (`gencall`, `genscall`, `nextcook`, `lastchance`, `icright` 0x46d0, `canon2` 0x46fe,
`mycanon` 0x4804, `stoasg` 0x487e, `mkadrs` 0x48a0), `optim3.c` (`optim` 0xb178, the second pass; `conval` 0xb774, `treeeq` 0xb9ea,
`convelim` 0xba7c), `comm3.c`.

**Symbol table file `base.S`** (binary, big endian; `rdr3`, functions at 0x1a86..0x2090): a long G (offset of the last section = the global
symbols), then sections up to the end of the file, one per function (`{`) and the global one last. A section: word flag (member table
present), long bytes of symbols, long bytes of the ascii table, word bytes of the number table, word bytes of the member table, then the
22 byte symbol entries (11 words: name offset, type, class/flags, ..., the tag in `w8 >> 4 & 0xFFF`, last word 0xFFFF), the ascii table
(names, NUL terminated), the number table (2 byte entries), the member table (6 byte entries). The symbols are sorted by tag for the
lookups (binary search at 0x1f82). `base.D` is copied to the output in pieces: a 7 digit count, TAB, LF, then that many bytes; one piece at
each `{` and `}`.

**Intermediate file `base.I`** (text; numbers decimal and tab terminated). A record starts with one character (table at data 0x98 in
codgen: `# . / B C F L R S T [ ] { }`):
- `{ n TAB autooff TAB size TAB nreg TAB`: begin of a function (generates the prologue); `}`: end (epilogue, `~L1`, `~L2` lines).
- `[ autooff TAB maxtreg TAB x TAB` begin and `]` end of a block; `. lineno TAB "file"` followed by an expression tree;
  `L n TAB` label, `B n TAB` branch label, `F n`, `S n`, `T n`, `R a TAB b [TAB c]`, `C n TAB l1 TAB l2 ... TAB` switch table, `# text` and
  `/ text` copied or ignored lines.
- A tree node in prefix order: `op TAB [lval TAB] [rval TAB] type(octal) TAB name LF`; `lval` for leaves, `rval` except for binary nodes,
  `stsize TAB stalign LF` instead of the name for STASG, STARG, STCALL, USTCALL (101, 102, 103, 105). Then the left subtree and the right
  subtree (binary nodes). Operator numbers and arity come from a table of 12 byte entries (op, name[8], flags; flags & 0xE: 2 leaf, 4 unary,
  8 binary) at data 0x3b92 (89 operators: NAME 2, STRING 3, ICON 4, FCON 5, + 6, ... PROC 118).
- `host/tools/cgread.py` reads these files with these rules (100 of 100 corpus files).

**Options** of codgen (list at data 0x58): `E M O R a e f l o p r s t u x y`; `-E base` names the files.

**Constants** (the same values and names as the PCC pass 2, in octal): shapes SANY 01, SAREG 02, STAREG 04, SBREG 010, STBREG 020, SCC 040,
SNAME 0100, SCON 0200, SFLD 0400, SOREG 01000, STARNM 02000, STARREG 04000, INTEMP 010000, FORARG 020000, SWADD 040000, SPECIAL 0100000;
types TCHAR 01, TSHORT 02, TINT 04, TLONG 010, TFLOAT 020, TDOUBLE 040, TPOINT 0100, TUCHAR 0200, TUSHORT 0400, TUNSIGNED 01000,
TULONG 02000, TANY 010000, TSTRUCT 020000. A node is 0x12 bytes: op, rall (0x2000 = none), type, +6, +8 (symbol of a NAME), +0xA (struct
size, TEMP number), lval (long, +0xC), left (+0xE), rval (+0x10). `src/cmd/cc/codgen/mfile3` has them.

**Table.** The templates are an array of 10 word entries `op visit lshape ltype rshape rtype needs nx rewrite cstring` behind the version
string `table3.nzcc.c` (codgen: 150 entries, sentinel "/*NULL*/") or `table3.szcc.c` (scodgen: 174 entries, sentinel "/*hi mom*/"). The
text of a template begins with its number as a comment (`/* 000 */` ...), which shows in the output. `host/tools/codgentab.py <original>`
writes the table as C source (`table3.nzcc.c`, `table3.szcc.c`, the SCCS names of the original; `table3.c` includes one of them by `#ifdef SEG`).

**Test harness.** `host/tools/corpus.sh codgen` (and `scodgen`): for every C source the original `cc -S -:d` (`scc`) keeps
`x.I .D .S`; `codgen -E x <x.I` of ours and of the original are compared (assembler text, messages and exit status).

### codgen / scodgen: register machinery (function map of `/lib/codgen`)

Register classes (`rclass(type, reg)` at 0x6bf4): 2 word register r0-r7, 3 long register (rr), 4 float register f0-f3 (regs 16-19), 6 word
variable register r8+, 7 long variable register, 8 float variable register (20-23). `rstatus[]` (data 0x27da): r0-r7 0x6 (SAREG|STAREG), r8-r15 0x2,
f0-f3 0x18, f4-f7 0x8. The register status list nodes are 14 bytes: reg (byte 0), class (byte 1), byte 3 busy count, next pointer at +0xA; a pool
of nodes (0xa2d8..0xa79a) feeds two lists: 0xa154 the registers that are free (built by `rsbuild` 0x7458 in the order rr2 rr4 rr6 rr0, f0-f3, r14, rr8 rr10 rr12,
f4-f7 for every function) and 0xa166 the ones in use. Function map (address, PCC name where it is the same job):

| address | function |
|---|---|
| 0x66bc | rbusy(r, t): count a register as busy; a word register inside a long one splits the long entry (errors "rbusy: register %d not free", "... not found on rslist") |
| 0x6792 | freeparm(k): k words of the parameter area of a call (`tmpoff`, errors against `maxoff`) |
| 0x67e8 | allo(p, q): resources for an entry: `needs` nibbles count A registers (bits 0-3), B registers (4-7), temps (8-9, 10-11); fills `resc[0..2]` (0x12 byte nodes at 0x8f24) |
| 0x6ba6 | argument offset (`paroff`, `parmax`) |
| 0x6bf4 | rclass(type, reg) |
| 0x98e4 | nxwork(p, nx) (the messages call it "regfile"): what the register lists know after the template ran, selected by the field `nx` of the entry (35 cases, a jump table at 0x5f2e): 8-15 the left or an operand now holds what the other holds, 18-32 forget the contents of registers (word, long, REG node), 33/34 move r4/r5/rr4 that a call destroys to other registers (the code is there twice); done in `regfile3.c` (helpers 0x9722-0x989e) |
| 0x9308 | tmpcleanup: the table of temporaries at 0xa7be (8 byte entries, 80) loses the finished ones (the last entry takes the place); done in `tmp3.c` with tmpdump 0x93f4 |
| 0x3cf2 | rmove(to, from, type): prints `ld rTO,rFROM` (`/* rmove */`) and copies symbol/offset/kind in the register lists; done in `local3.c` (it uses `tsuffix` 0x2796, the type suffix b/l/s/d of `out3.c`, which sets the modes V and W) |
| 0x6c4e | getreg for a node (register variable or free register, "register jam") |
| 0x6d5a | freereg(p, r, cookie): look for a free or reusable register |
| 0x6e78 | usable(p, side, r): does the operand already live in register r |
| 0x6efa / 0x6f76 | rfree for the registers of a node / rfree(r, t) |
| 0x7058 | reclaim(p, rewrite, cookie): after the code was printed, rewrite the tree by RLEFT/RRIGHT/RESC1-3 (bits 0-4 of rewrite), result in a register: REG node, type adjusted (SHORT to INT 3->4, 13->14), fix of the reg class |
| 0x73f0 | the other half of a register pair (r ^ 1) |
| 0x740c, 0x7458, 0x750c | rsinit, rsbuild, rsdump (debug table "Reg No. Type Symbol usecount offset addr dtype") |
| 0x75e0, 0x7650, 0x7790 | new list node by class, ordered insert into the list, overlap test of a class and a register (error "roverlap: illegal base type") |
| 0x7790 | roverlap(class, reg, node): do register reg of class and the register of the node overlap |
| 0x7916 | regjam(class, reg, flag, sym): take a used but unbusy node (or split one, or free the smaller registers inside a long one) for a symbol |
| 0x7c10 | getreg(class, reg, flag, sym): a register of the class (reg -1 = any); register variables (classes 5-8) by name; a node that still holds the symbol; a free node; split a larger free node (long into words, word into bytes); with flag 0x1000 regjam |
| 0x7f50 | rsreturn(class, reg): a register is free again, moved from the use list to the free list, merged with its partner (reg ^ 1) into a node of the next class |
| 0x811e, 0x815e, 0x81c4, 0x81fe, 0x8502 | nullsyms, rsfreeall, rspush (save the use list, up to 3), rsmerge (restore and merge with what the code in between used), rsrestart (rebuild the lists, re-get the registers of the saved list with flag 0x2000); all done in `regallo3.c`, with rsdump 0x750c, rsmatch 0x83ec and rsrelall 0x84b6 (`rsrelall` loops only for a negative count: dead code). rspush, rsmatch, rsrelall, rsrestart and rsdump are never called in codgen (no `call` to them in the binary) |
| 0x49f0 | sucomp(p): the register need of a subtree in two bytes of the node, `su` (word registers, byte 6) and `fsu` (float registers, byte 7); `fregs` 8 at 0x8f8a and `ffregs` 4 at 0x8f88; a call takes all, leaves 0, assignments, long `* / %`, `&&`/`||` and the general binary case have their own formulas (as in the PCC `sucomp`, but twice) |
| 0x51c0, 0x5222 | mkrall(p, r), rallo(p, down): register preferences down the tree (jump table of 20 operators at 0x33d6; the long `* / %` get 0x1006/0x1004/0x1002, RET 0x1002 or 0x1010, floats only count `fltused` 0x33d4) |
| 0x5338, 0x53fa, 0x547a | orderadd (orders the operands of an address sum, returns how many), offstar(p), niceuty(p) |
| 0x54c4, 0x5678, 0x56c6, 0x576e, 0x57b0 | setbin, setstr, setasg, lmuldiv, setasop (they return 1 when they ordered something, 0 when the table can be used); same names and jobs as in the Plexus `order.c`, but the bodies differ (two need numbers, `istnode` = REG with `rstatus & 0x14`) |
| 0x59d4, 0x59de | getlab (`crslab` 0x3426, starts at 10000), deflab |
| 0x59f4 .. 0x5e90 | genargs(p): the first arguments of a call go to registers (r7 downwards, floats f3 downwards): argscan 0x5a4c collects (register, node) pairs at 0xa1a0, argsort 0x5bcc, fixstarg 0x5c1c, argstrip 0x5c7a, argplace 0x5d2c (orders what needs most first, prints `extsb` / `ldb rh,#0` for char arguments) |
| 0x847a | rsrelease(list): the nodes of a list go back to the pool (87 nodes at 0xa2d8) |

## Z8000 decoder (tools/z8k.py)

Own table, written from the Z8000 encoding rules, segmented and
nonsegmented (in segmented mode address registers are pairs: `@rr2`,
`rr14(#d)`, `rr2(r4)`; I/O indirect stays `@rN`).

Validation:

- Linear sweep over the text of all 469 objects in libc, slibc, libm,
  slibm, liby, libl, LIB1, LIB2, BOOTLIB: 42601 instructions, none
  undecodable; every one of the 17221 relocation entries lands on an
  operand word of the matching role (segment word, offset word, short
  address, CALR opcode, LDR displacement). This checks instruction lengths
  and address forms, including the EPU instructions.
- Against the original PLZ/ASM kernel sources (mch.s, fpe.s): `di vi,nvi` is
  7C00, `ei vi,nvi` 7C04; `rldb rl1,rh1` is BE19 (first operand in nibble
  3); `tccb c,rh1` AE17; `resflg c` 8D83, `resflg p` 8D13; `ldctlb
  rh0,flags` 8C01, `ldctlb flags,rh0` 8C09.
- EPU (floating point) instructions 0E/0F/4E/4F/8E/8F: template word + one
  word (+ address for 4E/4F). `tools/epugen.py` derives the register-form templates by brute force
  from the original `as -f` (needs the emulator; output `tools/epu_data.py`), `tools/epu.py` decodes
  them (`fld r8,f3` = 8F30 8804: bare `fld` = extended, `flds`/`fldd` = single/double; reg-reg
  forms are size independent). `tools/s2as.py obj.o` writes a PLZ/ASM source (`as -f`) from an
  object; ecvt.o rebuilds byte-identical that way. sdis.py still prints EPU as `.word`.

## Tools (tools/)

- `recon/strictcmp.py` (the strict comparison of a model with the original, ranges from findings.json): a function
  without `-O` (cas parser.y, assemble.c) has its prologue at its end and its entry jumps there; the range of the
  original then starts with the prologue block of the function in front. strictcmp moves such a range behind its
  leading prologue block (frame saves up to the jump) and its end behind the next; calls go to the moved entry. An
  unnamed range of findings.json ("(module addr)") without a symbol of ours is the tail of the function in front.
  `-V` prints the diffs of all differing functions in one run.
- `recon/findings.py PROG`: status exact/masked/open from strictcmp for the programs of PROGS and for every program
  whose findings.json has `comparison` (cas, measured on its model in RECON_TMP); notes only by hand.
- `sout.py` s.out reader: header, segment table, symbols, relocations
  (`-r`), hex (`-x`).
- `war.py` ar reader: `list`, `extract`.
- `cpio_be.py` reader for big-endian binary cpio archives.
- `wegafs.py` the WEGA file system (System III) in an image (floppy, partition): info, ls, cat, extract (the owners in
  DIR.owners), format (byte for byte WEGA's /etc/mkfs, measured for 100 ... 65000 blocks: BLOCKS/25 i-node blocks, m/n
  1 72, s_tfree one too high), put, mkdir (valid: WEGA's fsck finds nothing; not the kernel's choice of blocks); built
  like `udosfs.py`; the same trees as `mame/tools/wegafs.py` on all 17 WEGA 3.1 disks. The
  installation floppies are such file systems; their files carry the owners of the original (e.g. uucp: uid 2,
  set-user-id).
- `sstrings.py` NUL-terminated strings from the data sections.
- `z8k.py` Z8000 decoder.
- `check_reloc.py` decoder self-check against relocations.
- `cmpmod.py`, `cmpdata.py`, `cmpyacc.py` compare a module/data/yacc tables with a range of a binary (cas work, see "cas: decompilation").
- `swcmp.py` lists the switches of two segmented programs (case value -> body) and compares them; noisy, see its text.
- `libc.py members` which libc members a linked program contains and which libc version it was linked with (`--catalog` for
  the table in `src/lib/oldlibc/CATALOG.md`), see "oldlibc" below.
- `sdis.py` symbolic disassembler for objects: labels from the symbol
  table, relocated operands as symbol+addend, synthetic labels for internal
  branch targets, `-l` adds addresses and code words. Output close to the
  code generator's cas syntax, e.g. `ldm _stkseg+2(r15),r10,#4`.
- `sdis.py -l` of a segmented program lists every segment one after the other, each from its own offset 0: the data
  segment follows the code under the same addresses (`// segment table entry N`). A script that reads the listing by address
  must stop at the second entry (`host/recon/seglstcmp.py` does), else the data words overwrite the code (2026-12-05).
- `host/recon/seglstcmp.py`: per-function masked comparison of a segmented program with one code segment (our build
  matched to the original's function starts by its first instructions); used for yacc.

## Observations from disassembly

- scc function prologue/epilogue (lp.o): `dec r15,#n` / `ldm
  _stkseg+2(r15),r10,#4` ... `ldm r10,_stkseg+2(r15),#4` / `inc r15,#n` /
  `ret`. Calls to functions in the same module use `calr`, others `call`
  with a long segmented address.
- LIB2 member udev2.o (16 bytes, jp _unexint) is built from the PLZ/ASM
  file udev2.d.s, not from udev2.c.

## Reference: lcc (WEGA/contrib/lcc)

A later C compiler for WEGA (sources from the Akademie der Wissenschaften
Berlin, ZKI; the owner fixed bugs in it). Not our target: it generates
different code. Useful as a reference for:

- PCC structure: `cmd/comp/common` (cgram.y, scan.c, trees.c, pftn.c,
  reader.c, match.c, allo.c, cost.c, sty.y) and the Z8000 back end
  `cmd/comp/u8k` (local.c, local2.c, table.c). It is a newer PCC (pcc2 with
  sty table generator). The WEGA code generator uses the same template
  language (`AL`, `AR`, `A1`, `U1`, `Z...` escapes, e.g. `\tZtZi\tUL,AR\n`,
  `\tld\tAL,A1\n`), so zzzcode()/local2.c show how such escapes work.
- cas syntax in real use: `lib/libc/u8k` is written in cas (`.seg`,
  `sp := r15`, `SP := rr14`, `{ ... }` blocks, `|_stkseg+4|(sp)`,
  `ret nc`, `jp c,cerror`). A cas test corpus.
- WEGA system call interface (segmented): arguments in r0.. (e.g. `ldm
  r0,|_stkseg+4|(sp),#4` for read), `sc #n` with V7 numbers (exit 1, fork
  2, read 3, break 17, ...), result in r4 (r4/r5), carry set on error with
  errno in r4 and a device error in r5; fork returns twice (`sc #2; jr L1`).
  lcc's own calling convention passes arguments on the stack, unlike scc.
- `cmd/ar.c` (ar format), `cmd/lld.c` (a BSD ld "string table version"
  adapted to s.out, not WEGA's ld).

## Oracle: z8k-emu (z8k-emu/)

A user-mode Z8001/Z8002 interpreter in C that runs the original WEGA
executables on Linux. It is the reference ("oracle") for everything we
reconstruct: run the original tool, run our rebuilt tool, compare the output
byte for byte.

    z8k-emu [-r ROOT] [-t|-T] [-v] [-e NAME=VALUE] [-0 ARGV0] PROGRAM [ARG...]

`ROOT` is the extracted WEGA disk image; absolute guest paths are looked up
below it (`/dev/*` goes to the host, `ROOT/tmp` is created). `-t` traces every
instruction (`-T` also those of the floating point emulator), `-v` reports
lazily allocated segments, `-0` gives the guest another argv[0].
Models built for the corpora (increment 120, `z8k-emu/README.md`): a link to a
directory renames it (mv dir1 dir2); the guest /tmp of `Z8K_TMPDIR` is a mount
whose `..` is ROOT, so that /bin/pwd finds /tmp/NAME (without it pwd walks the
host tree with 14-character names and 16-bit inodes and prints a wrong path).

Results (all byte-identical to the objects shipped with WEGA, see
`z8k-emu/selftest.sh`, `make check-oracle`):

- `scc -O -c` reproduces kernel LIB2 members lp, bio, mem, partab, sys, md, ud,
  fd and `conf/wpar.o`.
- `cc -c` and `cc -O -c` both reproduce `conf/bstart.o`.
- Of the hand decompilations (by the WEGA developers, completed by the owner; list of the developers' sources:
  `increments/171-odd-forms.md`), `mem.c`, `partab.c` and `sys.c` compile to
  objects identical to the shipped ones (so those three are in fact exact).
- `tty.c` differs (our copy is the owner's revised "4.2+" source), `udev*.o` in
  LIB2 are only dummy objects (`dev/Makefile`: "use dummy objects").
- `cc -O -o hello hello.c` links and the result runs (exit status 5 as expected),
  so the whole pipeline cpp, cparse, codgen, popt, cas, ld works unmodified.
- ar, size run correctly; nothing in the tool chain needed more than the
  system calls listed below.
- The whole `src/cmd` builds under the oracle (`CC SCC CAS AS LD SLD GLD YACC AR STRIP`
  all run as `z8k-emu -r ROOT <tool>`). The segmented chain `scc` -> `gld` (E607/E611, `gld` called by hand) reproduces
  `pburn` 2.1 byte for byte. `make` itself runs on the host, not in the
  emulator.
- Paths: absolute guest paths are looked up below ROOT, relative ones refer
  to the host working directory (so builds happen in place in `src/cmd`);
  guest `/tmp` is `ROOT/tmp`. A file outside ROOT and outside the working
  directory is invisible to the guest.

### Loader

- Magic E707/E607 combined, E711/E611 separate I&D. For non-segmented E711 the
  instruction and data spaces are separate 64K spaces (data at 0).
- File layout: header (24), segment table (16 per entry), text of all segments in
  table order, data of all segments. Per segment: code at `coff*256`, data
  right behind the code (or at `doff*256` if set), bss behind the data.
  Combined binaries place data directly after the text (no padding) - the
  rebuilt `ar` and `size` ran correctly with this, so it is right.
- Initial stack (non-segmented, top 0xFFFE): `argc`, `argv[]`, NULL, `envp[]`,
  NULL, then the strings, argv[0] first (crt0 clears the word below argv[0]).
  Segmented: same with 32-bit pointers `seg<<24|off`, stack segment 0x7F (flag
  7FSTK); SP is rr14 = (0x7F00, offset).
- Entry: `s_entry` (`seg<<24|off` for segmented).

### System call ABI (verified in libc/slibc stubs and in the kernel sources)

- `sc #n` is the word `7F00|n`. Numbers from `sys/sysent.c` (System III based,
  e.g. 1 exit, 2 fork, 3 read, 4 write, 5 open, 6 close, 7 wait, 8 creat, 11 exec,
  17 break, 19 seek, 28 fstat, 38 fcntl, 41 dup, 42 pipe, 45 ssgbrk, 48 signal,
  59 exece). `fcntl` (38: fd, cmd, arg) passes straight to the host `fcntl`
  (added 2026-10-18).
- The kernel reads the arguments from the saved registers r0, r1, ... in order
  (`machdep.c: scfunc`): a 16-bit value takes one register, a 32-bit value two,
  a pointer one (non-segmented) or two (segmented: segment word `0sssssss 00000000`,
  offset). The libc stubs shuffle the compiler's argument registers (r7, r6, r5/rr4,
  r3 ...) into r0.. first, e.g. `lseek(fd, long off, whence)`: r0 fd, rr1(r1,r2) off,
  r3 whence.
- Result in r4 (r5 for a second value: wait = pid, status; pipe = two fds; lseek,
  time = rr4). Error: carry set, error number in r4. `cerror` stores it in `_errno`.
- `fork`: the stub is `sc #2; jr L; <parent code>`; the child continues at the
  `jr` (r4 = parent value, carry clear), the parent skips the `jr` (r4 = child pid).
- `signal` stub installs per-signal trampolines (`calr` table) and passes the
  trampoline address (or 0/1) to the kernel, which returns the old value in r4.
- `ssgbrk(seg, nbytes)` grows a segment in 256 byte clicks and returns
  (seg<<8, old size). `break` in segmented mode takes a segmented address.
- `struct stat` is 26 bytes: dev, ino, mode, nlink, uid, gid, rdev (16 bit each),
  size, atime, mtime, ctime (32 bit each), big endian.

### EPU (floating point)

EPU instructions (0E/0F/4E/4F/8E/8F) run through a C port of the kernel's
floating point emulator `src/uts/conf/fpe.s` (2026-10-22; the emulator of the shipped kernel:
`usr/sys/conf/fpe.o` and `wega` built from it are byte-identical): `z8k-emu/fpe2c.py`
translates it instruction by instruction into `z8k-emu/fpe_gen.c`, which
`z8k-emu/epu.c` runs on a second CPU context with the semantics of the CPU
core, `struct state` and `u.u_fpstate` in its memory, like `uniminstr` in
`trap.c`. `gettext`, `getmem`, `putmem` come from `mch.s` (word counts) and are
written in C. Details and limits: `z8k-emu/README.md`.

- Checked on the host with random operands against exact arithmetic (Python
  fractions): add, sub, div, sqrt correctly rounded to 64 bits; fint, BCD and
  integer conversion, over/underflow, special values, segmented and
  non-segmented addressing, the varargs spill `4FFC 8303 off` give sensible
  results.
- Quirk of `fpe.s` (reproduced, not fixed): in `mulno`, when the mantissa
  product is below 2, the normalising shift takes bit 55 (`addb rl0,rl0`)
  instead of bit 63 and the guard byte rh0 is not shifted, so about 1 in 5
  extended products has a wrong last bit.
- Not checked: whether `fpe.s` is the code of the shipped kernel (compare with
  the kernel object on the disk image), and the run of `/lib/cparse` on
  `src/cmd/doscopy/dosopn.c` (no WEGA tree on the development machine).
- Defaults: control registers 0 (round to nearest, projective infinity, no
  traps); exec sets the registers to 1.0 (`setregs()` in `sys1.c`). SIGFPE and
  SIGSEG from the emulator stop z8k-emu with a message (no signal handlers).

### Not yet emulated

- Signal handlers installed by the guest (signals keep their host default or
  are ignored for SIG_IGN), terminal ioctls (always ENOTTY), I/O and
  privileged instructions (user mode only).
- Flags that nothing in the tool chain looked at are approximate: V after
  shifts and rotates, C/V after `div`, DA/H after anything but byte add/sub.
  The `cpir`/`cpsir` family sets Z = condition true, P/V = counter reached zero.

## macOS host (arm64, Apple clang, BSD tools; since 2026-11-27)

`make all` and `make checkall` run on macOS and Linux; what differs is guarded by `__APPLE__`, a shim or `uname`.

- Volume: `checkall.sh` makes and mounts a case-sensitive APFS image (`host/tools/macvol.sh`) for the corpus store, and a scratch image of its own for CHECK_TMP (`macvol.sh scratch`): after a run that passed it is detached and deleted (`macvol.sh drop`, seconds; `rm -rf` of the 10 GB of small files took over 10 minutes), after a failed run it stays mounted for the logs. The scratch volume is mounted in a directory of its own (`/private/tmp/ws/NAME`, CHECK_TMP is `/private/tmp/ws/NAME/c`; the paths are short on purpose: the guest cc breaks on long ones with "local ascii table overflow", the build log of the matrix bakes them in), not beside the persistent one: the root of every APFS volume is i-node 2 and the emulator gives all host volumes the same st_dev, so the guest `pwd` (walks `..` by dev and i-node) took the other volume's name from `/private/tmp` (corpus `pwd` UNSTABLE). If dropping the volume fails, checkall ends with status 1.
  The default volume is case-insensitive: the cc driver keeps `cc.PID.s` (assembler) and `cc.PID.S` (symbol table) side by side
  (in the guest /tmp without `-:d`), one file there, so codgen stops with "local ascii table overflow" or "error in reading symbol
  table file" (measured 2026-11-30: `cc -s tail.c` with ROOT/tmp on the default volume; fine with `Z8K_TMPDIR` on the image).
  z8k-emu warns when its /tmp or working directory is on such a volume (`host_check_case`; `Z8K_NOCASEWARN=1` silences it).
  It is mounted `noatime`: with atime updates the host sets the atime of a file to today while the guest clock is 1989, `find -atime +N`
  in `man.dbmgr` then never matches and the csh loop of the mandbmgr corpus runs without end.
- Shims for what BSD lacks (`host/tools/shim/`: timeout, touch -d, stat, wc, od; PATH only on macOS); `sed` has no newline in the
  replacement text and no `-i` without a suffix (Makefiles of ps, pstat use awk), `cmp -n` reports EOF at the exact length.
- XNU: `shutdown(SHUT_WR)` on a socketpair does not always wake a reader that already blocks on the other end (lost wakeup, seen
  as hanging doscat, dosformat, getud). `devproc_end` in `z8k-emu/dev.c` closes the end after 300 ms without EOF and waits for the
  model (`LOCAL_PEERPID`); the model child closes all inherited descriptors; `ud8.py` takes EPIPE as EOF.
- `long double` is 64 bit: `host/cc/cparse/local1.c` uses a software extended format (see the quirks table, `wega_atof`).
- Binaries must be the same on every build, the cache key of a corpus holds the hash of the candidate: `host/cas` links with
  `-Wl,-S` on macOS (`-g` puts the mtimes of the objects in the binary).
- The cache key of a case that names a `device:` holds the hash of the model (`models/ud8.py`, `model_key` in `corpusrun.py`).
- No `/proc`: `corpus_prune.py` uses `ps`. The corpora expect no fixed uid/gid (`@UID@` tokens in the cases).

## The 8-bit part and /dev/ud (increment 117)

Sources: `UDOS/WEGA/koppeldoc` and `K.*.S` (beside `WEGA/`: the coupling software of the 8-bit part, version 3.1,
1989), `src/uts/dev/ud.c`, `koppel.s`, `src/man/man4/fd.4`, `ud.4`, `devnames.4`, the UDOS Systemhandbuch chapter 5.

- The P8000 has two computer boards: the 16-bit one (U8000, WEGA) and the 8-bit one (U880, UDOS, the floppy drives,
  the EPROM programmer). The coupling software runs on the 8-bit board; it is the UDOS procedure file `WEGA` of the WEGA
  start disk (ud(4)). WEGA reaches it through the driver `ud` (character device, major 2): `/dev/ud`.
- Requests (koppeldoc 1.2 b, ud(4)): `L` LOAD (receive a UDOS file: getud), `S` SEND (send a UDOS file: putud), `P`
  PROM (pburn), `R`/`W` READ/WRITE floppy blocks (the kernel's floppy driver), `F` FORMAT, `V` VERIFY, `C` COPYDISK.
- Floppies (fd(4)): driver `fd`, major 1, block (`/dev/fd*`) and raw character (`/dev/rfd*`) devices. Minor: bits 4-7
  the format number, bits 0-1 the drive (0, 1 built in; 2, 3 an external unit). Formats: 1 = 48ss26 (77 tracks, 26 x
  128, 8 inch, drives 2, 3 only), 2 = 48ds16, 3 = 48ss16, 4 = 48ds5 (raw only), 5 = 96ds16, 6 = 96ds9 (standard, `fdx`),
  7 = 96ds5 (raw only), 8 = 48ds9, 9 = 48ss9, 10 = 96ss9 (48/96: 40/80 tracks; ss/ds: sides; N: sectors per track; 9 x
  512, 16 x 256, 5 x 1024). Example of fd(4): `mknod fd296ds9 b 1 98` (6 << 4 | 2). `/dev/tardev`, `/dev/dumpdev` are
  links to raw floppy devices; without them tar uses `/dev/rfd1` (devnames(4)).
- The floppy commands (format, verify, copydisk, tar on a floppy, dump, restor) are meant for the system console only
  (fd(4)).
- The UDOS file system (NDOS; `host/tools/udosfs.py` reads it): UDOS floppies are 96ds16 (80 cylinders, 2 sides, 16
  sectors of 256 bytes: 655360 bytes). A disk address is two bytes, (sector, track): the sector 0..31 counted over both
  sides (16..31: side 1), the track the cylinder. Numbers of two bytes are low byte first (the record length 100H is
  stored 00 01). Sector 0 of track 0 holds the boot code and the volume label (offset 90H, e.g. "P8000SYS"). The
  directory is a file with its descriptor at (0, 16H): records of entries (a byte: bits 0-5 the length of the name, bit
  7 secret; the name; the address of the descriptor), FFH after the last entry. The descriptor (256 bytes): 06/07 back
  to the directory record, 08/09 first and 0A/0B last data record, 0C type (bit 4 B, 5 A, 6 D, 7 P, bits 0-3 subtype),
  0D/0E number of records, 0F/10 record length (80H to 1000H), 11/12 block length, 13 properties (bit 2 F, 3 R, 4 S, 5
  L, 6 E, 7 W), 14/15 entry point, 16/17 bytes in the last record, 18-1F and 20-27 dates of creation and change (6
  digits YYMMDD and two filler bytes), 80/81 the first pointer sector. A pointer sector: two-byte addresses of the data
  records (in the first one bytes 00/01 are the address of the descriptor), FA/FB the offset of the last entry, FC/FD
  the previous pointer sector (the first one: the descriptor), FE/FF the next one (FFFFH: none). A record longer than
  256 bytes occupies consecutive sectors from its address. The allocation map is on the disk (UDOS Systemhandbuch, FORMAT: 9 sectors are
  always used, 7 for the directory and 2 for the allocation map and the usage statistics), in track 17H: sector 0
  holds the disk name (24 bytes, CR filled; NDOS uses it to tell whether the map in memory belongs to the disk) and from
  18H the map, sector 1 the rest of the map (88 bytes), from 5CH 27 bytes 77H, at 77H/78H the number of used sectors, at
  79H-7BH 01 20H 50H (32 sectors per track, 80 tracks), at 7CH/7DH the number of free sectors. The map has one bit per
  sector, track by track, the high bit first, 1 used; on a system disk it also holds the 38 sectors of the system (the
  boot loader and the GET/SAVE package of the monitor) that belong to no file. Checked on 8 sample disks (the map equals
  the sectors of the files on every data disk) and with UDOS in MAME (STATUS shows the two counts). Measured: `udossys.cqm` (UDOS system disk, 75 files) and `w31start.cqm` (WEGA start
  disk, 57 files), converted with `dskconv -itype copyqm -otype raw`; the lists agree with `mame/LOG.md` section 8, and
  `MON8_1_3.1`, `MON16_1H_3.1_UDOS`, `MON8_1_3.1_UDOS` read from them are byte-identical with the ROM dumps of MAME,
  `sa.install` (records of 200H) with `/sa.install` of the WEGA tree.

- The `ud` driver (`src/uts/dev/ud.c`): open fails with ENXIO unless WEGA was started from the start disk (`udos ==
  2`), the controlling terminal is the console, and no other process has a coupling device open (`ksflag`); read waits
  for one byte and returns every byte that has arrived; write passes the bytes on.
- WEGA's `/dev` (the file CONTENTS of the installation floppy root1, copied to `host/z8k-emu/devtab.wega`): `md*`/`rmd*`
  (major 0), the floppies `fd*`/`rfd*` (major 1; `fd0`, `rfd0`, `fd1`, `rfd1` are links to the 96ds9 devices, `tardev`
  and `dumpdev` to `rfd196ds9`), `ud` (c 2 0), `mem`, `kmem`, `null` (c 6 0..2), `lp`, `rlp` (c 9 3, 67), `tty` (c 7 0),
  `tty0`..`tty7` (c 8 0..7) with `console` = c 8 1 (`tty1` another name of it).
- Requests L and S (the remote telegram, `K.ACT.S`; the WEGA side `putud.c`, `getud.c`): the request letter, the 8-bit
  part answers ACK; the flag byte (WEGA: 01H binary, 04H descriptor transfer (putud -f, a UDOS procedure file), 08H all
  binary, 10H executable; the 8-bit part makes the UDOS type P for binary+exec, B for binary, A otherwise), ACK; the
  file name as STX NAME ETX and the xor of the name as checksum (a wrong checksum: NAK, the name again; the 8-bit part
  keeps 32 characters; a name with ';', blank, tab or empty is error 46H). L (putud, the 8-bit part writes): the file is
  opened for output with record length 200H (an error: "File NAME Error XX" on the 8-bit console, CAN); ACK; blocks of
  at most 64 bytes as STX, count high, count low, the data, ETX, xor checksum; ACK or NAK; WEGA ends with CAN (ESC: abort
  everything); the 8-bit part closes the file (an ASCII file gets FFH as its end mark) and answers ACK. putud turns
  newlines into returns for ASCII files and sets the executable flag from the Unix mode.
- Measured with UDOS and WEGA in MAME (`/mnt/share/git/mame/mame`, `host/tools/mamerun.py`, 2026-11-16):
  `format_disk` of udosfs.py is byte-identical with a disk formatted by `FORMAT D=1` (the filler of its dates 00 00);
  UDOS reads disks written by udosfs.py (STATUS, CAT, PRINT, COPY of a file with 2 pointer sectors: equal); NDOS
  places a file on a fresh disk from track 13H on, downwards, the records of a track staggered by about 5 to 6 sectors
  (not modelled). Under WEGA (start disk, single-user mode): putud makes a new file on the last drive with a disk
  (drive 1 with disks in 0 and 1, also when drive 0 has more room); putud onto an existing file replaces it with the
  type and record length asked for, without error 48, the date of creation stays; getud of a file of the other kind is
  error 48; getud changes the date of last change of the file it read; the 8-bit part prints "File NAME Error XX" on
  the console; the descriptor of a file written by putud is the one of the model (record length 200H, counts,
  segment, HIGADR, 30H-79H FFH, the last record filled with FFH); the system date of the 8-bit part was 890706, the
  filler of the dates 00 00. The EPROM programmer is not emulated by MAME (nothing on PIO1): pburn is checked against
  the sources only.
- Further sample floppies (owner, 2026-11-16; shipped disks and one of sources): `irts14/24/34`, `src`, `udosprog`,
  `wgaend12` (`.cqm` beside the others). Read by udosfs.py without a fault (record count = pointer entries on all 8
  disks); chains of 2 and 3 pointer sectors (`FORTRAN`, `FORLIB.OBJ` on udosprog, `LIB1`, `wega` on wgaend12 and the
  start disk); every directory has 5 records, 2 to 4 of them start with FFH (all entries deleted). An ASCII file ends
  with FFH directly behind its byte count (the FFH is not counted). `src.cqm` holds the sources of the coupling
  software (`K.*.S`, `koppeldoc`: equal to `UDOS/WEGA/` of the repository, with CR line ends) and files written from
  WEGA with putud (Unix names `p8t.5.*.s`, `p8tld`, `readme` type A, `makefile`, `s.menu.c`, `udosprom.o` type B):
  record length 200H (the RL of K.ACT.S), ASCII with CR line ends, binary with LF, block length 0, properties 0, the
  rest of the last record filled with FFH (CLRBUF of K.ACT.S presets the buffer with FFH; a file written under UDOS
  keeps other bytes there). Disks without a system have no boot sector: track 0 holds file data.
- Request P (pburn 2.1 `pb.devud.c`, `K.PROM.S` prom, `K.P8000.S`): every action opens /dev/ud anew. The header: `P`,
  the action (1 read, 2 write, 3 erase check, 4 CRC, 5 board), the EPROM type (0 2708, 1 2716, 7 2732, 8 2732A, 9 2764,
  10 2764A, 11 27128, 12 27128A, 13 27256, 15 27512), start address and length (high byte first), Vpp (1 25 V, 2 21 V,
  3 12.5 V), the program mode (1 standard speed: read back after writing, 0 high speed); the 8-bit part answers `q`.
  Write: the data in blocks of 64 bytes, each answered `q`; a byte that does not take its value (an EPROM bit goes
  only from 1 to 0) is status 3 and a question (`n` stops); FFH bytes are not programmed; then the status (0, or 1 the
  card does not take the type, 2 short circuit), in standard speed mode the result of the read back. Read: the status,
  then the data in blocks of 64, each answered by one byte. Erase check: 0 or 3 (not erased). CRC: 0, 3 (not empty) or
  the error, then the two bytes of the CRC (the SDLC polynomial, start FFFFH: CRC-CCITT; `sdlc` of K.P8000.S checked on
  "123456789" = 29B1H). Board: `1` (the old card: types 0, 1, 7-9) or `2` (the new card: 1, 7-13, 15); the card tells
  itself by its PIO (FFH old, 00H new).
- Requests F, V, C (format, verify, copydisk 1.5; `K.BLK.S` BLKFO), R, W (`K.BLK.S` RBLOCK/BLKRD, WBLOCK/BLKWT; the kernel's
  floppy driver): F, V: the minor number of the device; C: the minors of source and destination. TYP takes the format
  from the upper 4 bits of the minor (the table of the monitor; types 8, 9, 10 by table 6 with another geometry, types
  above 10 as 6), the drive from the low bits. Track by track: F formats (side 0, and side 1 of a double sided format)
  and reads back; C formats the destination track, reads the source track, writes it and reads it back (so the
  destination is formatted even when the source cannot be read); V reads. The answer: ACK, or the error code of the
  floppy routine (C2 not ready, C3 write protected, C4 sector error, C5 track error, C6 data transfer error; UDOS
  Systemhandbuch); an error of the source of C with bit 5 (E2, E4 ...: copydisk prints the code & DFH). R, W: the
  minor, a block number (blocks of 512 bytes; the position in the disk is linear: cylinder by cylinder, side 0 then 1)
  and a length, both high byte first; R: ACK, the data, then one byte from WEGA; W: the data, then ACK or the error.
- NDOS OPEN (UDOS Systemhandbuch 5.3.4): modes INPUT 0 (C7 file not found), OUTPUT 1 (an existing file is cleared),
  NEW 2 (D0 duplicate file), APPEND 3, UPDATE 4; errors C2 not ready, C3 protection, CC unit already open, D1 wrong
  disk, CA pointer error, D2 invalid attribute, D3 disk full, D6 file already open, D8 properties protection, D9 invalid
  open request, DA insufficient memory ("Belegungsplaene": NDOS keeps the allocation of a disk in memory); warnings 81,
  82, 84.

## Bugs and quirks of the originals

Defects of the shipped programs found while rebuilding them, one line each; the details are in
the named section. "Kept" means the rebuilt or emulated program does the same, "not reproduced"
means it does something fixed instead (only possible where the original's result is undefined). The quirks that the
shipped build fixes (`-DSHIPPED`) stand in a table of their own: "Quirks fixed in the shipped build" below.

| Program | Bug or quirk | Rebuild | Details |
|---------|--------------|---------|---------|
| `/bin/adb` | frsize (findfn.c, the frame size of a routine) returns the frame of a long jump target as `frsize(&b); return;`: the value is what the call left in r2 (a return without value; the frame has no return temporary, which is how the source form was found, a guess) | kept | compare/adb/findings.json |
| `/lib/clist` | an unused global array of 256 bytes (the first of the bss, name `buf` guessed); `\t.line` lines are found by their first 6 bytes, the number is read at column 7 and the name after the next tab, without a bound (a `.line` line without a tab runs past its end); the `.line` lines stay in the listing | kept | `compare/clist/findings.json` |
| `/bin/local` | a Zilog binary of 02/84 with its SCCS line overwritten (`@[$]aaaaaaaaaaaabbbb/local.c 1.5 ... - ............`: path and trailer patched as the Zilog marks of the ZEUS binaries); the unused frame words s, t of argcat | kept (the line as the bytes have it) | `compare/local/findings.json` |
| `/bin/ed` | built without PWB, but eopen still reads the first LBSIZE bytes of the file of the start and of each `e` (`fflg`: there the tab specification was looked for) into `funny` and seeks back: a dead read whose result is never used (WEGA removed only the fspec test) | kept | `compare/ed/SYSIII.md` |
| `/bin/ls` | its own `_doprnt` (integers and strings, four arguments: fmt, argp, stkap, nreg) replaces the one of libc, whose printf member is still linked for `fprintf`: `fprintf(stderr, usage)` calls it with six arguments, so the usage line goes through pputchar to the standard output; and main opens `/etc/passwd` (or `/etc/group`) into `pwdf`, which nothing reads any more (the names come from getpwuid and getgrgid) | kept | `compare/ls/SYSIII.md` |
| `/bin/login` | `quiet` (a `-` before the name: no motd) is an uninitialised auto int, so the motd is skipped by chance; `typeof` calls `fclose(f)` also when `/etc/ttytype` could not be opened (f NULL); `getcl` (termcap `cl`) is never called but links termcap in, and would return a pointer into its own stack frame; `if (pwd->pw_uid == 0)` with an empty body; `struct termio ttyb` unused | kept | compare/login/findings.json, SYSIII.md |
| `/bin/ps` | `within` declares its bounds unsigned while the callers pass longs (the low word of the lower bound and its high word are the bounds); `kvseek` tests `getmmu() == -1`, but getmmu returns 0 on an error; `access` keeps two unused locals and returns 1, not the word; an empty function behind `przom`; the `s` and `c` options stay in the getopt string without a case; with `-k` a swapped process gets a zeroed user block | kept | compare/ps/findings.json, SYSIII.md |
| `/bin/ps` (`kvtop`, kva.c: `-k` on a dump) | the limit test differs from the MMU (U8010 data sheet 3.1.2, 5.4: a segment holds the offsets 0 .. 256 N + 255, with DIRW 256 N .. 65535): kvtop takes `off > (N + 1) << 8` as outside, so the offset `(N + 1) << 8` (one block behind the segment) passes; with DIRW it refuses `off < (256 - N) << 8` instead of `off < N << 8` | kept (kva.c); the emulator's /dev/kmem follows the MMU (`host/z8k-emu/drv_mm.c`): ps on the live kernel and `ps -k` on the same dump can differ at a limit | `compare/ps/findings.json` |
| `/bin/csh` | texec copies the interpreter of a `#!/path` line over the string `vp[0]` points to (the value of `$shell` or the constant "/bin/csh", which then holds the new path for later scripts); an escape in echo suppresses the blank behind its word; `printf("")` behind psecs; the local `x` of echo and the global `nouse` are never used; `exportpath` puts a `:` behind the last directory too | kept | `compare/csh/SYSIII.md`, `compare/csh/findings.json` |
| `/bin/dc` | pushp tests `stkptr == stkend` before `*++stkptr = p`: the 101st value is written to `stack[STKSZ]`, one behind the array, then "out of stack space" (corpus deep-stack); in the original the word behind is harmless | as the original (System III dc.h, the bss of -H) | fixed under `-DSHIPPED` (`stack[STKSZ+1]`, owner 2026-12-09): the shipped build has the commons in declaration order, where `stkptr` follows `stack` and the write destroyed it |
| `/bin/adb` | readsym loops forever on a name of more than 127 characters (readchar only while there is room); setsym calls findsym(&dot) before the header is read and divides the length of the segment symbol table by its entry size twice (nsyms); chgdmap takes the bss size of segtab[j] with the loop index j (not set for a nonsegmented program); $v reads 42 longs of var; access's lseek is not declared long (its result compared as int); unused locals (chkget t, chkmap i, printregs a, symcopy i, j, k, l, printtrace narg..dynam) and globals (callpc, lastframe, savpc, localval, symcnt, savframe: names guessed) hold their frame and bss words | kept | `compare/adb/SYSIII.md`, `compare/adb/findings.json` |
| `/bin/gld` | round(archdr.ar_size, sizeof (short)) passes an int where round takes a long (the high word is whatever r4 holds); load2arg walks back to the last / of the file name and uses it for nothing (lld makes its file symbol there); the -t trace prints tsize, dsize, bsize (longs) with %X; the identification string says 6/22/88, younger than the rest of WEGA 3.1 | kept | `src/cmd/gld.c`, `contrib/lcc/cmd/lld.c` |
| `/bin/more` (`page`) | checkf's magic numbers (0x505 ... 0x711, 0177545) are compared with the first byte sign extended and the second shifted, so no WEGA s.out header (E707 gives 0xffe7) is recognised as "Not a text file"; without a terminal on the standard error (reopen: ttyname, freopen) it stops with "Can't reopen stderr for reading" (exit 5), also when the output is no terminal; execute passes three arguments to execl (the callers' fourth is lost: none has one); the help file and vi through hard-wired paths | kept | `compare/more/findings.json` |
| `/bin/pstat` | doinode calls calloc twice (the first table is lost); dotty passes no stream to fprintf ("cannot determine the number of sio ports") and does not test calloc; dousr seeks with kpseek on a dump and then with lseek again (-u reads the dump at the physical offset without its header); dotext prints x_caddr (int) with %8lx, doproc p_sig (long) with %3d; the usage names neither -u nor -f; swapb (byte swap of a long with a debug printf) is never called; unused locals (main i, getnum x) | kept | `src/cmd/pstat/pstat.c` |
| `/bin/fsc`, `/bin/fc` | fc prints the usage of fsc; a child whose execv fails returns 2 from compute into main and so removes errlist and errmsg of the parent and exits with 2 | kept | `src/cmd/fse/fsc.c`, `src/cmd/fse/fc.c` |
| `/bin/sh` | execscr copies the path of a `#!/path` line through the local pointer `shell`, which is not set on that path (uninitialised); rplnode (unset) copies the predecessor's strings with strcpy over the removed node's strings (a longer one overwrites memory); `loginsh` is set and never read; the messages "not a login shell" and "no more processes..." are never used | kept | `compare/sh/SYSIII.md`, `compare/sh/findings.json` |
| `/usr/lib/libcisam.a`, `slibcisam.a` (`error`) | writes `sizeof` of the message, its NUL byte too | kept | `compare/libcisam/findings.json` |
| `/usr/lib/libcisam.a`, `slibcisam.a` (`freeopen`, `freefile`) | `freeopen(op)` clears the flags of the global `openp`, not of `op`; `freefile(fp)` drops the buffers of `filep`, not of `fp` (the same file in the callers) | kept | `compare/libcisam/findings.json` |
| `/usr/lib/libcisam.a`, `slibcisam.a` (`isperror`) | `is_errlist` has 14 messages: EFNAME (114) and ENOLOK (115) print "Unknown error" | kept | `compare/libcisam/findings.json` |
| `/usr/lib/libscreen.a`, `slibscreen.a` (`wpagefor`) | the line read when the page is full is dropped: after `^f` the next page starts with the line behind it; any other key returns without clearing the rest of the page | kept | `compare/libscreen/SYSIII.md` |
| `/usr/lib/libscreen.a`, `slibscreen.a` (`wscrolf`, `wscrolb`, `wpageback`) | empty functions (screen.h names them as the macros scrolf, scrolb, pageback); `qmsg` ("Type ?<CR> for help") is defined but not used in the library | kept | `compare/libscreen/SYSIII.md` |
| `/usr/lib/libscreen.a`, `slibscreen.a` (`whelp`) | when `wresscrn` fails (no saved screen, or a smaller window) it returns 0 without `goback`: the prompt line is not cleared and the cursor not put back | kept | `compare/libscreen/SYSIII.md` |
| `/usr/lib/libcurses.a`, `slibcurses.a` (`_sprintw`) | `char *fmt, *a1, a2, ..., a10`: from the second argument after the format every one is cut to a byte with its sign (`printw("%d %d", 1, 300)` gives `1 44`, from the code; measured by zmenu: a string at ff17 becomes 0017); in slibcurses `printw` passes 4-byte values and `_sprintw` reads them from 2-byte slots | kept; fixed under SHIPPED (a2 to a10 `char *`, printw.c) | `compare/libcurses/SYSIII.md` |
| `/usr/lib/libcurses.a`, `slibcurses.a` (`printw`, `scanw` and the mv and w forms) | at most ten arguments after the format; `scanw` returns OK, not the count of `sscanf` | kept | `compare/libcurses/SYSIII.md` |
| `/usr/lib/libcurses.a`, `slibcurses.a` (`subwin`) | a window that does not fit writes "returning ERR (1)" and a SUBWIN line of numbers to stderr (debug output outside `# ifdef DEBUG`) | kept | `compare/libcurses/SYSIII.md` |
| `/usr/lib/libtermlib.a`, `slibtermlib.a` (`tnchktc`) | `while (q && *q != ':')` tests the pointer, not the character: a tc= name without a following `:` runs on behind the name buffer | kept | `compare/libtermlib/SYSIII.md` |
| `/usr/lib/cref/upost` (`main`, `edl`) | the usage message names the program `cpost`; `-d` (1..9) is checked and then not used (edl takes one argument); a file that does not open is read as fd -1 ("read error"); a last line without a tab is dropped; `exit()` without a value | kept | `compare/upost` usage, digit-option, no-tab, nofile |
| `/usr/lib/diff3prog` (`main`) | without arguments `*argv[1]` reads through a null pointer; "can't open" goes to stdout, "arg count" to stderr; "too many changes" ends with exit 0; main ends without exit | kept | `compare/diff3prog` arg-count, no-file |
| `/usr/lib/diffh` (`main`, `dopen`) | a first name `-` is taken for the flags ("must have 2 file arguments"), so the standard input works only as the second name; `- -` is reached only behind a flag | kept | `compare/diffh` minus-first, minus-minus, stdin |
| `/usr/lib/uucp/uuclean` (`main`) | `-p` tests `&argv[1][2] != '\0'` (a pointer, always true): an empty prefix is stored; `-n` goes through atoi into a 16-bit int, so 100000 hours become a negative age and every file with a prefix goes; the age is taken from st_ctime | kept | `compare/uuclean` hours-overflow |
| `/usr/lib/acct/accton` (`main`) | `perror("accton error:")` after three messages prints `accton error:: ...` (the colon twice); no perror after the failed setuid | kept | `compare/accton` |
| `/usr/lib/acct/wtmpfix` (`err`) | `err(f, m1, m2, m3)` takes ints; the messages "Input truncated at offset %ld" and "New date expected at offset %ld" pass the long `recno`: the long comes in rr4, `%ld` prints r6 and r5 (a register, not the offset: 3942174, 8037 in the corpus) | kept; `make shipped`: sprintf of the long, then err("%s") | `compare/wtmpfix` (fixed:) |
| `/usr/lib/lp`, `lp_ban`, `lp_nf`, `text`, `text_nf` (`bsopt`) | a form feed counts the page twice (`page++` before and after the status counters): Dpgsdone grows by 2 per form feed | kept | `compare/lp` (src/cmd/backend/backend.c) |
| `/usr/lib/lp`, `lp_ban`, `lp_nf`, `text`, `text_nf` (`sitefile`) | without /etc/sitefile (or with an empty first line) the length is 0 and `120 / len` (text: 58) divides by zero; in lp the function is dead code | kept | `compare/lp_ban` (the emulator gives 0: four empty lines) |
| `/usr/lib/text`, `text_nf` (`setopt`) | -t: after the title copy `*p = 0` writes into the option word (p, not the end of the title q); -T copies 63 bytes but ends the string at sttyargs[31] | kept | `compare/text` |
| `/usr/lib/text`, `text_nf` (`dostty`) | the argument vector of stty has 50 slots, the loop fills up to index 51 | kept | `compare/text` |
| `/usr/lib/atrun` (`main`) | `close(fp)` with the FILE pointer of the job file (not fileno): close gets an address as descriptor and fails, the stream stays open until exit | kept | `compare/atrun` |
| `/usr/lib/uucp/uusetty` (`main`) | with a speed argument: `chmod(buf, 0622)` after the loop, buf holding the sprintf of `c:/etc/UGETTY tty speed` (or nothing written when no line matched), not the device /dev/tty | kept | `compare/uusetty` |
| `/usr/lib/uucp/uuxqt` (`cmdok`) | the commands come from /usr/lib/uucp/L-cmd; the list Cmds[] of 3BSD (rmail lpr opr fsend fget) and the local `char **ptr` stay unused (dead data, a dead frame word) | kept | `compare/uuxqt` |
| `/usr/lib/acct/acctmerg` (`prtacct`) | `fmtv` (-v) has `%u %lu` for `ta_pc` (long) and `ta_sc`: it prints the high word of ta_pc, then its low word and ta_sc as one long; ta_dc and ta_fee take the places of ta_sc and ta_dc, ta_fee is not printed | kept, also in `make shipped` (there written out, see the next table) | `compare/acctmerg` |
| `/usr/lib/libtermlib.a`, `slibtermlib.a` (`tnchktc`) | `hopcount` is never set back: after 32 tc= indirections in all calls of a program together, every further one fails with "Infinite tc= loop" | kept | `compare/libtermlib/SYSIII.md` |
| `/usr/lib/libmp.a`, `slibmp.a` (`sdiv`) | `if(qval[qlen-1]==0) qlen--;` reads `qval[-1]` for a zero-length dividend (2.11BSD tests `qlen &&` first) | kept | `compare/libmp/SYSIII.md` |
| `/usr/lib/libPW.a` (`xfree`) | the second coalesce test (with the block in front) repeats the first, `ptr + ptr->f_size == np`, instead of `cp + cp->f_size == ptr`: a freed block is joined with the one in front only when it is also joined with the one behind, and then wrongly | kept | `compare/libPW/SYSIII.md` |
| `/usr/lib/slibPW.a` (`xalloc`) | `Lastbrk = cp + SIZINCRO` and `cp + asize` add on a `struct fb *` (6 bytes a unit): Lastbrk stands 6 times too far; `xfree` compares `ptr + ptr->f_size` and `cp + cp->f_size` in the same unit | kept | `compare/libPW/SYSIII.md` |
| `/usr/lib/libPW.a`, `slibPW.a` (`regex`) | an argument behind the register ones is read as `stk[__bravar[in-NREGS]]` (the variable number of another bracket) instead of `stk[__bravar[in]-NREGS]`, and the register array is taken up to index NREGS (one beyond) | kept | `compare/libPW/SYSIII.md` |
| `/usr/lib/libPW.a`, `slibPW.a` (`regcmp`) | the walk over the arguments switches to the stack one argument late (`++n > 6`, beyond `regs[5]`); nonsegmented it goes on at `&regs[5]`, not at the stack arguments | kept | `compare/libPW/SYSIII.md` |
| `/lib/libm.a`, `/lib/slibm.a` (`exp`) | WEGA set `maxf` to 709 (System III: 10000): `exp(x)` for 709 < x <= 709.78 sets ERANGE and returns HUGE although the result is representable | kept | "libm.a, slibm.a" |
| `/bin/cas` (`jdeps`) | for a forward jump a jpr that stands exactly at the label counts as growth of the distance (`>=`), so a jump at distance 256 whose target is a long jpr becomes long; the old cas has `>` | kept (`host/cas`), `OLD_CAS` for the old one | `OLDCC.md`, D17 |
| `/bin/cas` | with many undecided jpr/callr entries (about 250 jprs that jump to one label) `optim` runs out of memory: `jump optimization: Not enough core` (`newrec`, `ssgbrk`); the old cas stops at 255 entries before it | not reproduced: the host takes the records from `malloc` and has no limit; the sources of the corpus stay below it (`old_max.s` only for the old cas) | `compare/cas/progcfg.py` |
| `/bin/cas` against its manual | manual 3.4.5 says `.=` and a difference of labels force jump optimization before the end of pass 1; the shipped cas does neither (nor does the ZEUS cas): an old text | kept | `OLDCC.md`, D17 |
| kernel `fpe.s` (`mulno`) | a mantissa product below 2 is normalised with bit 55 instead of bit 63 and an unshifted guard byte: wrong last bit in about 1 of 5 extended `fmul` results | kept (z8k-emu) | "EPU (floating point)", `z8k-emu/README.md` |
| `/lib/gopt` (`cc -Or`) | register pointer parameters get a wrong frame offset (`ld r4,~L1+-1275(fp)`); same output on the real hardware | kept (emulated binary) | "gopt (-Or) output with register pointer parameters" |
| `/bin/cas` | after more than one semantic error in a statement, `error()` returns a long whose low word is a leftover of `r3`, the parser uses it as a pointer | not reproduced (`errnode`) | "cas: decompilation", "cas on the host" |
| `/bin/cas` | value of a rule after a syntax error is a stack leftover | not reproduced (`synnode`) | "cas on the host" |
| `/bin/cas` | `jpr cc` without an address, `^O n` with `-^`: assembles leftover register contents | not reproduced | "cas on the host" |
| `/bin/cas` | an unclosed string, `.byte ""`, `"\%4"`: the scanner runs past the end, `Out of nodes`; the pool is not emptied, so the next statement fails too | messages kept | "cas: decompilation", "cas on the host" |
| `/bin/cas` | does not terminate on a syntax error in the last statement of a file without newline, an unclosed comment or string, and some tokens (`<<`, `^$`, `5\|3`) | not reproduced (stops at end of file) | "cas: decompilation", "cas on the host" |
| `/bin/cas` | a `}` too many uses the memory in front of the block stack | not reproduced (level stays 0) | "cas on the host" |
| `/usr/bin/ranlib` | the old `readsym` linked into it reads the pieces of a long name over the symbol itself: most long names are missing in `__.SYMDEF`, some entries are garbage (238 entries for `libc.a` instead of ~290) | kept | "ranlib, strip, size on the host" |
| `/bin/rm` (`rm -i` without files, `interact`) | the question for a directory is `printf("%s--directory: ")` without its argument: the name printed is whatever r6 holds (the address of the stat buffer) | kept (`src/cmd/rm.c`) | `src/cmd/rm.c` |
| `/bin/size` | `n` (number of segment table entries) is `unsigned`: a file with an empty segment table makes `for(i = 0; i <= n - 1; i++)` run 65536 times over `segt[256]`, and more than 256 entries overflow the table. | host: the loop runs `n` times, the table has room for 4095 entries; no such file exists in the system. |
| `/lib/cpp` | `tobinary` (numbers in `#if`) gives the hexadecimal digits a-f the values 0..5 instead of 10..15 (`t = c-'a'` without the 10, then the code falls into the next case, which is `A-F`), and a digit that is not valid in the base ends the number with a message "Illegal number". | kept as it is (`yylex.c`). |
| `/lib/cpp` | The arithmetic of `#if` is 16 bit (`YYSTYPE` int): products and sums wrap at 16 bit (`#if 65536 == 0` is true, `0x10000 == 0` too, `#if 4294967297 == 1`); the DIV of the Z8000 leaves the register pair unchanged for a divisor 0 and for `-32768 / -1`, so `x / 0` is `x`, `x % 0` is 0 (-1 for a negative `x`) and `-32768 % -1` is -1; a shift count is the low byte of the right operand as a signed number (below 0 the other way, 16 or more shifts everything out). | kept: host `cpy.y` computes in `int16_t` with `div16`, `mod16`, `shift16`; checked against the original with 400 expressions. |
| `/bin/cc`, `/bin/scc` | `alloc` falls off its end without `return p` (the pointer is still in the return register), `cutsuf` leaves `r` unset for a name without `.`, `main` reads `argv[i + 1]` of `-o` with `i` never set (the register holds 0 there), a NULL `argv[i + 1]` is read as a zero byte at address 0, an error in a `-:` option falls into the case `-N`; the buffers are too small for long names (`cmd` 200, the temporary names 26, `fbuf` 20, the messages 100: overflow into the next variables; two more `-I` of the compiler passes overflow `cmd` in their vc builds: "Can't create /tmp/cc.NNN.p/lib/cpp", so src/cmd/cc includes mip by relative paths). | kept as far as it is visible: `alloc` returns `p`, `cutsuf` cuts at the start (`r = p`), `i = 0`, `getsuf(NULL)` is 0, the fall into `-N` is unreachable (error exits); the buffers are larger (256, `cmd` 2048): no overflow, a name that is too long works. |
| `/usr/bin/strip` | The file that `strip` writes back is never closed (`strip` ends without `fclose(f)`): the WEGA stdio has 20 FILEs, so from the 17th file of one call on `strip` fails (`cannot recreate NAME`, then `unable to open NAME` for the rest). | fixed: the host `strip` closes it, no limit; the corpus (`compare/binutils`) has at most 16 files per call. |
| `/lib/popt`, `/lib/spopt` | `procopt` calls `markregs(p[3], ...)` with a character where a pointer is expected (the branch does not occur with cc output) and writes `b[]` behind its end; the numbers (`getnum`, label numbers, constants of `compare`) are 16 bit. | host: `markregs(p + 3, ...)`, `b[]` is larger, `short` for the 16 bit numbers. |
| `/lib/popt`, `/lib/spopt` | The old libc `sprintf` returns its first argument (`strlen(sprintf(...))` in `procopt`); `alloc` rounds to 2 bytes and the memory comes zeroed from the break; the heap is reset after every function. | host: `regname()` and `strlen` of the buffer; `alloc` rounds to 16 and clears; chunks of `malloc`, `heapcore()` gives the "NK core" figure of `-d` (not compared by the corpus). |
| `/usr/bin/strip` | `hflag` is uninitialised without an option; for 8-bit objects with relocation removal the result depends on uninitialised variables (`int c` of `rcopy`: one byte read into it, two bytes written from it; the frame address of `c` is even, measured 2026-10-31 with ccv1); the output file is left open | `hflag` kept in `src/cmd/strip`; host strip refuses 8-bit objects and closes the file | "size and strip", "ranlib, strip, size on the host" |
| `cc` (shipped and old, the pass is not determined) | the quotient of a signed int division widened to long is zero-extended (`s = n/8`: `ldk r4,#0`; `s = n`, `s = n*4`: `exts`): wrong for a negative quotient | kept (cparse genswitch has it) | `OLDCC_LOG.md` 2026-11-02 |
| `/bin/cc` | `-o` as last argument leaves `outfile` NULL (reads the byte at address 0); `-l...` is passed to ld with the byte in front overwritten by `-` | kept | "cc (compiler driver, /bin/cc)" |
| `/lib/popt` | `killreg()` always looks at rr0 (`n % 1`); nodes without operand text read the code at address 0; the "preceded by alnum" test of `procopt` has no effect; the `rN(` recursion passes a character as a pointer | kept, except the `rN(` recursion in host/cc/popt; src/cmd/cc/popt keeps the recursion too (`markregs(p[3], b, a)`, since 2026-11-01) | `popt/NOTES.md`, "Quirks that are reproduced on purpose" |
| `/lib/popt` (z22.c `dest`) | the EXTS case tests `sub == 0` twice; the second arm can never run (dead code, probably two names for the value 0; a guess) | kept | `OLDCC_LOG.md` 2026-11-02 |
| `/lib/popt`, `/lib/spopt` | `conloc` has 20 bytes and is followed by the counters `ndirect`, `nbrbr`: an operand of 21 or more characters overwrites them (visible in `-d`: "10496 operations made more direct"); spopt's movedat() starts with `clrb @r9` (r9 = what the caller left) | kept (counters), not reproduced (`clrb`) | `popt/NOTES.md`, "spopt" |
| `/bin/ld` | the `segt` byte (offset 5) of a global symbol entry is never written, it keeps what the slot held before (leftover of a long name or an earlier entry) and lands in the output | kept (`stale5`) | "ld on the host" |
| `/bin/ld` | the exit status is the level of the last message, not the worst one; fatal errors exit with 4 | kept | "ld on the host" |
| `/bin/sld` | same stale `segt` byte as `ld`; additionally the byte of a non-area symbol is the object's `segt` plus the segment table entries of the files loaded before (68 for `_u` of the kernel) | kept | "sld on the host" |
| `/bin/sld` | `_edata` and `_end` are 0 when the last chain segment is an overflow segment that also holds earlier areas | kept | "sld on the host" |
| `/bin/sld` | more than one start segment overflowing in combined mode (`-i`/`-Ms` with large sections): the output gets segment 0xFF and `_end` = 0 | not reproduced | "sld on the host" |
| `/bin/sld` (`ldrsym`) | `_etext`, `_edata` and `_end` are the sizes of the areas added up: the start of the area is left out, so with an address (`-M4:b0x1000`, `-bt`) they are too low by it | kept; plzld gives the true ends | 170-plz.md 5.4.2 |
| `/bin/sld` (`lay_out`) | the slot of -M and the number that is given out are two counters; an overflow or overlay in a segment moves them apart: the segments behind it get other numbers than -M says (`-Mt4` gives 6) and lose the address of `:t`, `:b` (or take that of the next number); a bss chain behind a spilled segment gets no number (0xFF, no entry in the table) | kept; plzld keeps to -M | 170-plz.md 5.4.2 |
| `/bin/sld` (`load2td`) | a short segmented address of an external: `(value + 0xff) & word` instead of `value + (word & 0xff)`: the offset of the symbol is lost unless it is a multiple of 0x100 (measured 2026-12-15: `|tab+4|` of an external at 0x82 gives offset 0) | kept; plzld adds | 170-plz.md 5.4.2 |
| `/bin/sld` (`load2td`) | a short segmented address written out (`|<<3>>%12|` of as: the relocation word 0x0021, absolute) loses its segment: the case of the short addresses does not test for an absolute word, as that of the offsets does (`(w13 & 0xe) == 0`); 0x0312 becomes 0x0012 | kept; plzld leaves the word as it is | measured 2026-12-15, 170-plz.md 5.4.5 |
| `/bin/sld` | `-Ms n` without a reference to `_stkseg`: the warning `sld: warning: _stkseg undefined` goes to stdout, not stderr, and the status is 1 although the file is written | kept | "sld on the host" |
| `/bin/sld` | endload: an unreachable call in the option switch (behind `case 'R': goto next;`): codgen frees all registers at it, so the switch register r2 is free again in the bodies placed behind the switch; popt drops the call | kept (src/cmd/sld, findings.json) | sld findings |
| `/bin/sld` | scan_m_opt `-M`: the leaf name after `strrchr(p, '/')` is taken without the slash (`q++`) | kept | sld findings |
| `/bin/sld` | without input files `-o t` writes a 131096-byte file (uninitialised tables) | not reproduced | "sld on the host" |
| `/bin/sld` | a `-M` that changes between files with large sections gives an extra 256 bytes of padding in some cases, cause not yet understood | not reproduced | "sld on the host" |
| `/bin/sld` (libc `_atoip`, 0x85f8, number parser of doprnt) | with a leading `-` the digit loop counts the original length (one character more than the rest after the sign), the return value uses the shortened count | kept (old `doprnt` in `src/lib/oldslibc`) | `src/lib/oldslibc/README` |
| `/bin/sld` (`mlist_add`, 0x410c, insert into the name table) | when the name is already in the list (compare result 0) the attribute words are written at the step counter (0x0e of the frame), not at the index of the entry found (0x0a); with a new name both are the same | kept (`mlist_add` in `src/cmd/sld/ldm.c`) | `compare/sld/findings.json` |
| `/bin/sld` (`read_words`, 0x0f26) | the test of the read result for -1 is dead: the result is first turned into a flag (`!= 0`) and the flag is tested against -1, so a read error is never reported and the -1 byte goes through as data | kept (`read_words` in `src/cmd/sld/ld.c`) | `compare/sld/findings.json` |
| `/bin/sld` (`alloc_resv`, 0x4968) | in the second branch the original increments r3 (`inc r3,#10`), the value is overwritten before any use: dead code of the compiler output | kept (not a source form found) | `compare/sld/findings.json` |
| `/bin/sld` (`lookup_name`, 0x6a58) | two counters (`0x06`, `0x0a` of the frame) are incremented on the name flag and never read: write-only locals of the compiler output | kept (spare locals in `lookup_name`) | `compare/sld/findings.json` |
| `/bin/sld` (`pack_entry` 0x6866, `walk_entries` 0x01d2, `swab12` 0x3b1e; libc `scanf` 0x7212, `fscanf` 0x724e, one more) | six functions without any caller and without an address reference in the program (dead code); 0x7212 and 0x724e are the library members `scanf`/`fscanf` | rebuilt (kept, as in the original) | `compare/sld/findings.json` |
| `/bin/sld` (`warn_sym_redef`, 0x3b58) | the test of the symbol type is `!c & 0x20` (the source meant `!(c & 0x20)`): `!c` is 0 or 1, so the test is `(!c) & 0x20` = always 0 and only `c == 0x20` can return | kept (the same expression in `src/cmd/sld/ld.c`) | `compare/sld/findings.json` |
| `/bin/sld` (`put_pad`, 0x64d0) | the function ends without a `return` in the loop path (the value that comes back is not defined); the callers ignore it | kept (`int put_pad` without a final `return`) | `src/cmd/sld/ldm.c` |
| `/bin/sld` (variables) | the bss has unused gaps and variables never referenced (`spare0`, `spare4b8`, `spare4c4`, `spare4d0`, `sparef314`, `unused15d8`, `unused484`, `unused3be`): they are leftovers of removed code and are rebuilt so that all variable addresses stay equal | kept (`src/cmd/sld/copyname.c`) | "sld: the structs" |
| `/bin/ld` (`main`, 0x009c) | the option `-v name` is not in the man page: it takes an argument; when the name is an object already in the table, the load is rolled back to that entry (`restore`) after the arguments so far are parsed again, otherwise the name is added as an object (`record`); `-l` writes `-` over the character before the `l` while the library is loaded (`load1arg(s + j - 1)`), and `-e` and `-u` take the symbol from the next argument | kept (main is exact in `src/cmd/ld/ld.c`) | `compare/ld/findings.json` |
| `/bin/ld` (`middle`, 0x0b6e) | `ldrsym` is called with three arguments (symbol, long value, character) while its definition in symbols.c has four (x is not passed); the callee reads x from the frame | kept (the caller is exact in `src/cmd/ld/ld.c`) | `compare/ld/findings.json` |
| `/bin/ld` (`readhdr`, 0x1f64) | for objects that are not 8-bit (e707/e711) the text size is rounded to even and stored back, the data size is rounded only for the bss offset (`cbrel`) and not stored back: `filhdr.fdsize` gets the unrounded data size | kept (`readhdr` exact in `src/cmd/ld/ld.c`; the earlier rebuild stored the rounded size) | `compare/ld/findings.json` |
| `/bin/ld` (`chk_ranlib`, 0x294e) | a register variable is declared and never used (r14 is saved and restored, nothing else) | kept (`register int r;`) | same |
| `/bin/ld` (`slookup` 0x26ac, `pslookup` 0x26ca) | no return statement: the callers use the value that lookup_name left in r2 | kept (exact) | `src/cmd/ld/symbols.c` |
| `/bin/ld` (`reg_sect_addr`, 0x0370) | `sscanf(u, "%o%c", &secorg[k])` (and `%d%c`, `%x%c`) passes no pointer for the `%c`; the character after the number is stored through whatever is in the argument slot, and the result is 1 only when nothing follows the number | kept (exact) | same |
| `/bin/ld` (`copy`, 0x1a12) | the copy loop runs only while `read` returns more than 1 byte, so a last block of exactly one byte is not copied | kept (exact) | same |
| `/bin/ld` (`-i`, nonseg) | a text over 64 KiB is not reported: `sg_code` of the segment table (unsigned) wraps (65536 > 0), `s_imsize` keeps the true size; the program runs into zeros (2026-11-21: the vc scodgen of the tree build, linked with OLDPRINTF, hung on oldslibc errlst.c) | kept; `src/cmd/cc/codgen/Makefile` stops when sg_code is 0 | `host/OLDCC_LOG.md` 2026-11-21 |
| `/bin/gld` | in the second pass every `l` (and `e`, `o`) in an option argument counts: `-L/usr/lib` is read as `-lib` and fails with "cannot open"; an `o` or `e` skips the next argument | kept | "gld on the host" |
| `/bin/gld` | a common with a size is not replaced by a text definition; a member found through a table of contents is loaded by name of at most 8 characters only (long names never match) | kept | "gld on the host" |
| `/bin/gld` | the symbol "rollback" of a rejected archive member leaves a stale pointer when the table was empty: the next rejected member gives "symfree botch" (`gld lib.a` without a first object) | kept | "gld on the host" |
| `/bin/gld` | `kind 3`/`4` relocations against external symbols print debug lines ("extern 12bit rel. adr. name") on every use; internal short/relative relocations print "aufgeloeste ..." and are not resolved | kept | "gld on the host" |
| `/bin/gld` | no object loaded at all: header and segment table are written from unallocated memory; sections of about 50000 bytes: "out of memory(load2td)"; a section near 64K: hangs | not reproduced | "gld on the host" |
| `/bin/sld`, `/bin/gld` | the code and data of an object are stored entry by entry (not all code first); `tools/sout.py` and `host/ld/sld.c` had assumed all code first | fixed | "gld on the host" |
| `/lib/codgen` 0x6fca..0x7056 | dead code: a routine that no call, `calr` or table in the binary refers to (checked by `sdis.py -l`, no label, no word 0x6fca outside code); it prints the names of the set bits of its word argument (0x0000 and 0x1000 print fixed texts), with a column counter (0x65a0) and a buffer (0x659e) | not reproduced (`prcookie`, a debug routine named in a comment of `allo3.c`; no counterpart in the rebuild) | `compare/codgen/findings.json` |
| `/lib/codgen` 0x854c..0x856e | dead code: `fprintf(stderr, "system call error: ")`, then a call with the argument (0xcba0), then `errexit(0x40)`; no call, `calr`, jump or word in the binary refers to it (checked with `sdis.py -l` and a byte search) | not reproduced (no counterpart in the rebuild) | `compare/codgen/findings.json` |
| `/lib/codgen`, `/lib/scodgen` freereg (allo3.c) | `cookie & NASL \| NBSL` (and the three tests like it) is `(cookie & NASL) \| NBSL` by precedence: always true, so the left side is taken and the float branch never; rebuilt as written (`sic` comment) |
| `/lib/scodgen` | `conval` folds the difference of two pointer constants as `(a - b) & 0xFF` (the high word is cleared), the sum as `& 0x7F00FFFF`; the mask of MINUS looks like a slip | kept (`-DSEG`), not reached by the test files | "scodgen runs" |
| `/lib/spopt` | `movedat` starts with `*prev = 0` through a register pointer that is not set, so it clears one byte at the address the caller left in r9, and it does not clear its list head `hd` on the stack, so the test of `hd.forw` reads whatever stands there. The native build keeps this. |
| `/lib/codgen`, `/lib/scodgen` | a file name argument (no `-`) is reopened as stdin and, after the end of the input, scanned and reopened again for ever (the index is not advanced); only `-E name` with stdin is used | kept | "codgen runs" |
| `/lib/codgen`, `/lib/scodgen` | `rsinsert` has no `else return`, with another mode than 1 or 2 it uses `a` and `b` unset; `tcopy` calls `rbusy((r >> 8) - 1, 4)` with two arguments, the name and offset are what the registers still hold from the call before; `eread` tests the operator class against 0x73 (CBRANCH) instead of the operator; `tbytes` has a dead compare for pointers; `reclaim` has no ULONG test for the second register (`sic`); `allo` reads `resc[k]` one past the last register; `rbusy` counts the node in front of the long register it split | kept | "codgen" |
| `/lib/codgen`, `/lib/scodgen` | an empty function at 0x778e that nobody calls (a left-over `rcount_reset`; `stmt()` clears the loop counter `nrecur` at 0x8fd0 inline) | kept as an empty `rcount_reset()` for the layout | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | functions declare `register` variables that nothing uses (`offstar` without SEG, `rfree`, `oreg2`, `eread`, `fbegin`, `buildstar`, `rsbuild`): they cost a saved register each | kept as `spareN` declarations | "codgen fidelity" |
| `/lib/codgen` | `oregput` without SEG clears an unused local (`bar`, used only by the segmented version) | kept | "codgen fidelity" |
| `/lib/codgen` | `tbytes` without SEG tests `(t & 0x30) == 0x10` and then returns 2 either way (the compare has no effect); `bsize` returns `t` after its `cerror` | `bsize` kept; `tbytes` test not reproduced yet (guess: shared SEG source) | "codgen fidelity" |
| `/lib/codgen` | `stoarg` compares its second argument with 0x46 and 0x67 and does nothing in either case (an empty `if`) | kept | "codgen fidelity" |
| `/lib/codgen` | `structsz` (frame of the structure return) is a `long`; `mkhash` reads `symtab` again for every store (old popt keeps no register contents, D3) | `structsz` long; the reloads cannot be reproduced | "codgen fidelity" |
| `/lib/codgen` | `szty` and `tbytes` without SEG still test `(t & 0x30) == 0x10` and return the same value on both paths (the compare has no effect); the jump table of `szty` starts at type 4 (guess: a `case 4` returning 1) | kept (shared SEG source) | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `indope` entries are 12 bytes in the original (`op`, name inline, flags at offset 10); an earlier version of our `ops_*.c` used 6 bytes (pointer to the name) | rebuilt as `struct indope { int op; char name[8]; int flags; }`, `codgentab.py` writes `{ op, "NAME", flags }` | "codgen fidelity" |
| `/lib/codgen` | `member` (tr3.c) loads `m->sclass` and the low word of `m->ssize` into register variables and never uses them, keeps one more unused register, and works on `p` alone (`p = p->left`, `p = clocal(n)`) | kept as `cl`, `sz`, `spare` (names and sources guessed from the offsets) | "codgen fidelity" |
| `/lib/codgen` | `member` adds 16 to the type of the result as `p->type = p->type + 16` (load, `inc`, store; `+=` would give `inc` in memory) | kept | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `readmems` stores `gnumbytes / 2` in a global at 0x9060 that nothing reads, and builds the destination pointer `symtab + dest * 22` in a local before the `fseek` | kept (`gnumcount`, `dp`) | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `nullsyms` tests `mode != 1` first, for every node: `nullist: illegal case` (cerror, which exits) is reported for any node when `mode` is not 1, and only then `if (n->cls <= 4) n->sym = 0`; the callers never pass another mode (`nullsyms` is not called in codgen) | kept: the test of `mode` comes first, as in the original | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `fcmd` (0xa1ba, `lcl3.c`, command F: release a register variable or temporary): a third register variable is reserved and never used; the else branch has no `s = 0` (a dead store in the source) | kept: `register int spare;`, the `s = 0` removed | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `stmt` (0x75a, `reader3.c`): `fwalkd(p->right, parminit, 0)` (the case of the function definition, op 118) is called with two arguments: `sub r5,r5` for the zero is missing in the original; the callee `fwalkd` reads `down` from r5, which holds what the caller left there | kept: the call with two arguments | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `allo` takes the busy mark off the register node with `rfind(...)->busy = 0` without testing the result: it writes through a null pointer (address 3) when the register is not on the list; `zzzcode` case `S` (structure assignment) sets the mark with `rfind(...)->busy = 1` in the same way (slibc `malloc.c`). Data byte 3 is `sccsid[1]` of reader3.c (behind the word of crt0), so the write is harmless there; the loops count down `need` itself (and a copy `b`), and the size of a temporary is one expression expanded twice (a macro) | src/cmd/cc/codgen: kept (`TEMPWORDS`, no `if (s)`); host/cc/codgen: `if (s)` / `if (rp2)` (the null write crashed the host, 2026-11-14) | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `reclaim`: after a second register for a long result the type is set to UNSIGNED (14) in every case, also after `if (type == 5) type = 4` (the jump of the first case goes to the store of 14; `else if (type == 15)` has an empty body); the test `p->op == OREG` after the rewrite has an empty body (the OREG case is treated like the others: the function ends) | kept (empty `else if`, `switch` with `case OREG: default:`) | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `roverlap` (0x7790): for the classes 2 and 6 (and 7 in its case 3 part) a node of another class has no return statement: the switch ends and the function returns the value left in r2 by the jump-table dispatch (the address of the case code, 0x7826 for class 2, 0x77f6 for class 6; not 0, not a boolean); for class 3 and 7 with a node class other than 1-3 the default `cerror` is reached by falling through (from the disassembly, not run) | kept: `break` (no return) and `default:` after the fallthrough cases, the same code | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `rsreturn` (0x7f50): the search loop for the first node of the same class and register is followed by `cls = n->cls` (the parameter register r14 is reused for the class of the node); the partner loop (0x804e) has no null test: `while (b->cls == cls)` reads the class of the next node even when the list has ended (crash if the list ends with a node of the same class) | kept: same loop without `&&` | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `rsreturn`: after the partner loop a branch `if (b == a)` (0x80d4) that is never taken: the first node has the class of the loop, so the loop either returns or moves on | kept (dead code) | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `rsreturn`: the weight table `rweight` is indexed by the register number itself (no `& 7`, 0x8002 `add r2,r2`) | kept: `rweight[reg]` | "codgen fidelity" |
| `/lib/codgen`, `/lib/scodgen` | `reclaim` copies `p->op` into `want` before it frees the registers and uses `want` for the `lval` of a CCODES result; it builds the list of candidates with a pointer (`*ap++`) into a local array of 6 | kept | "codgen fidelity" |
| `/lib/codgen` | The result depends on the order of the data: built with another bss order, codgen gave wrong `ldm` lines on 2 and a compiler loop on 1 of 269 files, scodgen failed on 5 files more than with the original's order (measured 2026-11-02, cause not looked at; a guess: `saveorig`, `savecls`, `savereg` have 2 entries in the original, `nsave` can reach more). | sizes and order of the common data as in the original (the list at the end of `mfile3`) | `OLDCC_LOG.md` 2026-11-02 |
| `/lib/codgen` | Dead code and data: `rwprint` 0x6fca with its names, `syserr` 0x854c (fprintf, `perror`, `errexit`), which pull `perror` and `errlst` into the program, the tables `tnames` 0x5e2 and `ocnames` 0x3564 of debug names, and words that nothing reads (`unused1` ... in the sources; names are ours). `eread` writes a flag at 0x24b0 behind a test that is never true (`dope & 0xE` against 0x73), read by nobody. | kept | `OLDCC_LOG.md` 2026-11-02 |
| `/lib/codgen` | `ftitle` (our name; was `ifname`) holds 16 bytes in the data, directly in front of the version string `common`: a longer file name of a `#line` overwrites that string (harmless). | kept in the data; the host build has 256 bytes (macOS: a long `#line` name ran into `nerrors`, exit 103, 2026-11-27) | `OLDCC_LOG.md` 2026-11-02 |
| `/lib/codgen` | `clocal`, a static or extern-like name (`sclass` 3, 6 with bit 2 of `sflags`): `return` without a value (`jp` to the end, r2 holds 1), the caller goes on with that as a node. Not hit on the corpus. | kept (`return;`) | `OLDCC_LOG.md` 2026-11-02 |
| `/lib/codgen`, `/lib/scodgen` | The rewrite of a field access or an address of a static (`mapregs` in `lcl3.c`, the `STREF` and `UAND` cases) copies only some fields of the replacement node (`op`, `type`, `sname`, `lval`, `rval`). The original's `lval` and `rval` overlay `left` and `right`, so the operands come along by accident. | kept in the original; the host copy copies the whole node | `host/cc/codgen` |
| `/lib/codgen`, `/lib/scodgen` | Reads through a null symbol pointer (a `NAME` that is a label, an `ICON` without symbol in `mkoreg`/`oreg2`, `zzzcode` for an `OREG`): the original reads the zero page (a zero word, so `sclass == 3` and `nameoff` are false). `rweight[8]` is indexed with the registers 8..15 and 16 (class 4: the value is not used). `clocal` has `return;` without value. | kept (same result): the host tests the symbol first; `rweight[16]` with defined values, the key only computed for class 3 | `host/cc/codgen`, `KNOWLEDGE.md` "codgen host version" |
| `/lib/codgen` (v1 and later) | an element of an array of arrays whose column index holds an assignment, `t[f(a)-'a'][(j = f(b)-'a')/2]` (`char t[26][13]`): the column is stored into a temporary that is never added, and the address of the row is doubled (`mult rr4,#13; add r5,t; add r5,r5`). Measured 2026-12-07: ccv1, ccv1l, ccvm and the shipped cc do it, ccv0 and ccv0p add the column (`add r3,tmp; add r2,r3`) | kept; troff's dilook is written in steps under `-DSHIPPED` | nroffv7, troffv7 and troff dilook (n8.c) |
| `/bin/ld` | The symbol table lives in the heap (64 KB, `sbrk`): "Symbol table overflow" and "table of contents overflow" depend on the free memory; `symhash[]` entries behind a long name are 0 and `restore`/`load1` store 0 through them (address 0); `place_sec` reads `areas[4]` (the bytes behind the table) for a kind of 4; the name `/z/bin/lib/libX.a` is longer than `libpath[20]` and runs into the next variable. | host: `malloc` (no limit), the zero entries are skipped, `areas[5]` with a zero last entry, `libpath[26]` | `host/ld/nonseg` |
| `/bin/sld` | `copy_blocks` reads the block with the index -1 (`blktab[-1]`, behind the table) and takes its `ncode`; `load1` is declared with a parameter that the callers do not pass; `read_words` tests `isspace` with the table of the old ctype; `middle` adds `unsigned` words (16 bit) before the segment is added. | host: block -1 is all zero, the parameter is dropped, `isspace`, `(uint16_t)` sums | `host/ld/seg` |
| `/lib/cparse`, `/lib/scparse` | `clocal` reads `p->in.right` of a unary node (`NOT` is a unary node with the logical flag): the pointer is 0, the test `r->in.op == ICON` reads address 0 and is false. | kept (same result): the host tests `r` first | `host/cc/cparse/local1.c` |
| `/lib/cparse`, `/lib/scparse` | `putsym` of a structure tag without members (`struct sgtty *ap;`, `struct _iobuf *file;`: the structure is never defined) reads `dimtab[-1]`, the word in front of the table, which is `lregvar` (bss: `_lregvar` 0x6c64, `_dimtab` 0x6c66), takes it for a symbol and writes its `symno`, the word at data address `lregvar`+24 (`symno` is at 24 of the 26 bytes of `struct symtab`): a piece of the SCCS line of cgram1.y at the start of the data. Measured: stty.c `lregvar` 12, 0x3020 (`0 `); ex/printf.c `_strout` 10, 0x3a33 (`:3`). With `lregvar` 0 nothing is written. `instk` with such a structure reads `dimtab[-1]` too and stops with `insane structure member list`. | kept: the host computes it (`origword(lregvar + 24)` over the first bytes of the original data, `host/cc/cparse/sym1.c`); until 2026-11-17 the host wrote 0x3020 always, wrong for ex/printf.c; `instk` tests the index | `host/cc/cparse/sym1.c`, `vinit1.c`; `compare/cparse` stty.c, ex/printf.c |
| `/lib/cparse`, `/lib/scparse` | `clearst` frees the symbols of an inner scope (a structure declared in a function has its tag freed at the end), `dimtab` still points to the tag and `refid`/`putsym` read it later; the next new symbol has taken the freed block (the libc `malloc` is circular first-fit and searches from the freed block first), so the output (which symbols are referenced, the tag list) depends on the allocator. `putstrs` reads `strcur->s_next` after `free(strcur)`. | reproduced: `zalloc.c` runs the algorithm of `malloc.c` on a model of the heap (blocks of the Z8000, in words of 2 bytes) and gives the host object of the block again with its old contents; the sizes are `sizeof(struct symtab)` 26, for scparse too: it is a nonsegmented program (E711, `lookup` calls `malloc(26)`), only its output is segmented (until 2026-11-18 the host took the segmented libc for it, 24 bytes in words of 4 and 64 bytes taken before; that fitted the corpus by chance and failed on cpio.c), `struct strlist` 8/12, `struct fcon` 12/14. `putstrs` saves the next pointer | `host/cc/cparse/zalloc.c`, `compare/cparse/cases/localstruct*.c`, `cases/yacc/cpy.c`, `cpp/yylex.c` |
| `/lib/cparse`, `/lib/scparse` | The switch constants are cut to 16 bit (`bcon(int)` for the compare chain of a small switch, `icons` returns `int`): `case 0100000:` prints `-32768`. The test `val != lval` in `icons` ("constant too big for compiler") never fires. `printf` ignores the precision (`%0.2o` prints `4`, `%07.7ld` is `%07ld`). | kept (same output): `bcon(int16_t)`, `icons` without the test, formats without the precision | `host/cc/cparse/trees1.c`, `compare/cparse` match3.c |
| `/lib/cparse`, `/lib/scparse` | `getmem`, `resetmem` (break of the process) and the globals of the old yacc (`yyval`, `yyv`) are never used by pass 1; `lookup` with `mk` 0 returns without a value; `ftnarg`/`argdebug` and some functions have no result. | kept as dead code (`getmem` takes hunks from `malloc`); `lookup` returns 0 | `host/cc/cparse/comm1.c`, `sym1.c` |
| `/lib/scodgen` | The SEG bar test in `oregput` (the `|` around a stack-segment operand) compares low words: `lval` for the symbol `symtab0`, and `lval + maxoff` (not `frame0`) for `~L1`. | kept: host copy uses the same tests | `host/cc/codgen` (`out3.c`) |
| popt | `fixldm` looks up the last `#` of an operand with `strrchr` (the original calls 0x548c = strrchr), not the first with `strchr` | kept: `strrchr` (oldlibc 0_1); the difference matters only if `#` occurs twice in an operand | popt-02 in `compare/popt/findings.json`; popt corpus 813 of 816 |
| popt | `movedat` reads its head node `hd.forw` (`if (hd.forw)`) without setting it when the input has no data section; the original does not clear `hd` (0x2fc8) | kept: no clearing (the original's value comes from the frame); the corpus (272 cases) gives the same output | popt-24 in `compare/popt/findings.json` |
| popt (z22.c) | rmove stores the current node into a global (0x1846) at the top of its loop; nothing reads it | kept (`rmnode`, name guessed; bss.s) | `host/OLDCC_LOG.md` 2026-11-01 |
| popt (z23.c) | two more functions that nothing calls (dead code at 0x42f6 and 0x431a, behind ovlap): 1 for an operand that starts with `rh`; 2 for SLONG, else 1 | kept (`ishigh`, `nwords`, names guessed) | `compare/popt/findings.json` |
| popt (z23.c) | a function that nothing calls (dead code at 0x36a6, behind procopt): the register number of an operand with a leading `@` skipped; it saves r14 without using it | kept (`regof`, name guessed) | `compare/popt/findings.json` |
| popt (z21.c) | two functions that nothing calls (dead debug code at 0x08f8 and 0x092a, behind `output`): they flush stdout, give it the file number of stderr, print the node list (`dumpnodes`) or one node (`output`) and set stdout back | kept (`dumperr`, `outerr`; names guessed) | `compare/popt/findings.json` |
| `/lib/popt` (`natural`, z22.c) | the end of the operand is found with `while (*s++)` and then one `s--`: s stands on the NUL, so the test for a trailing `)` (and `fp)`) never matches and natural() returns 1 for every operand that does not start with `@` | kept in src/cmd/cc/popt and (since 2026-11-01) in host/cc/popt | `host/OLDCC_LOG.md` 2026-11-01 |
| `/lib/popt` (`oplook`, z21.c) | the probe loop takes `o = *h` and reads `o->name` without testing o: an empty first slot, or an empty slot reached while the name ends in `b`/`l` (`suffix`), reads the name pointer at address 0 | kept in src/cmd/cc/popt (popt corpus decides) | `host/OLDCC_LOG.md` 2026-11-01 |
| `/lib/popt` (`equop`, z22.c) | no test of the node pointers: backjmp calls `equop(p1, p2)` also when its `p1 = p1->back` loop ran off the list (p1 = 0), and equop then reads op and subop at address 0 | kept in src/cmd/cc/popt (the corpus decides); our earlier source tested both pointers | `host/OLDCC_LOG.md` 2026-11-01 |
| `/lib/popt` (`rename_regs`, z23.c) | scans `p->code` of every node between the two ldm without testing it: a node without operand text reads the string at address 0; the "preceded by alnum" test looks at `q[-1]` of the search string (the low byte of the entry length) instead of the operand (the same quirk as in the procopt row) | kept in src/cmd/cc/popt since 2026-11-01 | `host/OLDCC_LOG.md` 2026-11-01 |
| `/lib/popt` (`fixldm`, z23.c) | the removal of an `ldm` node (`n == 0`) unlinks it with `p->forw->back = p->back` without testing `p->forw`: an ldm as the last node would write at address 4 (does not occur: the list ends with the function's closing nodes) | kept in src/cmd/cc/popt | `host/OLDCC_LOG.md` 2026-11-01 |
| libc `symscan` | long names: the loop `while (*q++ && *p++ && *p)` compares no characters, so a name of the same length matches | kept: the member stays as `.s` (`src/lib/libc/oldcc/symscan`), the same loop in the C form tried | measured 2026-11-04 |
| /lib/libc.a, the archive | the padding byte behind the odd last member `Library.SC` is `i` (0x69), not 0; the member headers hold the dates and owners of the original build, which `ar` cannot reproduce | kept: `src/lib/libc/arhdr.s` holds the headers and that byte, `mkar.sh` joins them with the members (`dd`, `cat`, `expr`, also on WEGA) | `cmp` of the whole file in `checkall`, 2026-11-05 |
| doscopy `dosin` | when a directory cluster is full, the new cluster number `free` is used without being set; `fatfree` is not called there | kept in `src/cmd/doscopy/1.1/dosin.c` | measured 2026-11-05 |
| doscopy `dosin` | `j` is set to 0 only once per read (at the end of the read loop), and a failed write only counts down `io` | kept | measured 2026-11-05 |
| libc `_doprnt` 0_2 (strip) | `if (c < 'a') { ... }` takes width and precision for any character below 'a', and `break` when the format ends leaves the whole output loop | kept in `src/lib/oldlibc/doprnt/0_2.c` | measured 2026-11-04 |
| `/lib/popt` (`rmove`, z22.c) | when a conditional jump is decided at compile time (do_cjp, `r12 == 0`) the scan goes on with `p = p->back->back`; the push test behind push_end looks at `RT2 + 1` | kept in src/cmd/cc/popt; host/cc/popt had `p->back->forw` and `RT1 + 1` until 2026-11-01, now as the original (the popt corpus showed neither) | `host/OLDCC_LOG.md` 2026-11-01 |
| `/lib/popt` (`adrlen`, z22.c) | the loop over leading blanks tests the copy in a register but increments the parameter (`while (*p == ' ') s++;`): an operand that starts with a blank loops for ever | kept in src/cmd/cc/popt (cc writes no such operand) | `host/OLDCC_LOG.md` 2026-11-01 |
| popt (src/cmd/cc/popt) | a node without operand text: the original reads through the null pointer (`p->code` is 0) in dualop, ovlap and markregs | src/cmd/cc/popt: the same null pointer read (until 2026-11-01 a copy of the bytes, `nullcode`, still used by host/cc/popt); popt corpus 816 of 816 | `host/OLDCC_LOG.md` 2026-11-01 |
| `/lib/cparse` (`putsym`) | for a structure that is used but never defined (`struct sgtty *p` when only `sgttyb` exists) the member loop starts at `dimtab[-1]` (`lregvar`) and writes the `symno` of whatever that word points to into the member list of the .S file (details in the row of `/lib/cparse`, `/lib/scparse` above) | kept (the bss has the original layout; the host computes it) | `compare/cparse/findings.json` |
| src/lib/oldlibc `endopen/0_4.s` (our cut, not an original) | the errno address of /lib/codgen was written as a number (0x69C8); scodgen, popt and cparse have errno elsewhere | fixed 2026-10-31: `_errno` | `compare/cparse/findings.json` |
| `/lib/cparse` (`putsym`, `lookup`) | the register byte `sfldb` (+5 of a symbol in the .S file) is set only for register variables and fields: for every other symbol the .S file gets the old contents of the malloc block (heap contents, depend on `_end` and on earlier `free`s) | kept; identical only with the original data size; the corpus masks the byte (`compare/cparse/progcfg.py`, CORPUS_NORMALIZE) | cparse sources |
| `/lib/cparse` (`lookup`) | returns no value when the name is not found and no entry is to be made (`mk == 0`) | kept | `compare/cparse/findings.json` |
| `/lib/cparse` (`newsect`) | the section counter starts at 3, so every overflow of a section gives "too many sections"; `defid` prints "ntab_gl obals" | kept | `compare/cparse/findings.json` |
| `/lib/cparse` (`convert`) | for CVTL the operands of the node change places (harmless for PLUS, the only user) | kept | `compare/cparse/findings.json` |
| `/lib/cparse` (`lxrdope`, `lxres`) | the reserved word `fortran` has the action 6, for which `lxres` has no case: a program with the word `fortran` stops with "compiler error: bad AR_?? action" (measured) | kept | `compare/cparse/findings.json` |
| `/lib/cparse` (`clocal` ASSIGN, `chkstr`, `treeeq`) | `clocal` loads two types for an ASSIGN of an SCONV and does not use them; `chkstr` compares a symbol pointer with 500 (signed, so it never fires); `treeeq` returns no value for an operator that is not LTYPE, UTYPE or BITYPE | kept | `compare/cparse/findings.json` |
| `/lib/cparse`, `/lib/scparse` (`isitfloat`) | a floating constant goes through the libc's `atof` (atof.s, pow10.s: up to 19 digits, then times or by 10^n in the extended format of the EPU, rounded to double at the end): the double rounding does not always give the nearest double (4 of 3007 random constants; `0.1013863514358673989967045588e10` of libm/j1.c gives `41ce372a2d2de907`, the nearest is `...e908`) | reproduced in the host build: a port of atof.s and pow10.s in long double (x87, the same format), equal with the original atof on 3007 constants; where `long double` is not 80 bit (arm64 macOS) the same steps in a software extended format (`xf_*`, 64 bit mantissa, round to nearest even; the x87 branch is not built or tested on this host) | `host/cc/cparse/local1.c` (`wega_atof`) |
| `/lib/cparse` (every version of the tree, `conval`) | the difference of an unsigned constant and an int constant is folded in long arithmetic (CONSZ): `(((unsigned)(0x0025&0xff00))>>3) - 0x25` becomes -37, not 65499, and `% 300` of it -37 where the program computes 99 at run time; an outer `(unsigned)` adds no conversion. Measured 2026-12-07 with v0 .. vz and the shipped cc. The cc of /usr/bin/nroff (07/83) did not fold the shift of the unsigned constant (it is in the code): v1m `OLD_D82` | kept | nroff K1 (compare/nroff/findings.json), the quirk of the shipped build there |
| codgen | `regjam`, case 1: the call `roverlap(1, reg)` for a word node has no third argument, `roverlap` takes whatever is in r5 as the node (the call for a long node passes `n`) | Kept (byte identity) | `src/cmd/cc/codgen/regallo3.c`; found in the original at 0x79fa, no `ld r5,r10` there |
| codgen | `eread`: `op = dope[op] & 0xE; if (op == 0x73) erflag = 1;` the masked value can never be 0x73, the flag is written nowhere else and never read | Kept (byte identity) | `src/cmd/cc/codgen/rdr3.c`; original at 0x2592 |
| codgen | `efcode` calls `prolog(a, sz, tot)` with three of five arguments, the third in the place of `b`; `prolog` takes `w` and `tot` from the stack words the call of `epilog` just before left there | Kept (byte identity) | `src/cmd/cc/codgen/local3.c`; original at 0x297c |
| `/bin/chkout` | prints the year of `$D$` as `tm_year` (years since 1900, so `126` in 2026; the originals show `89`), and `$D$` is the time of the checkout: `ver.c` of the kernel (`make.wega`, rule `.c+.c`) differs with every build. The guest zone is EST | Not reproduced on the host: the original under `z8k-emu` with the clock of the machine at 605545021 (`time 605545021` of Z8K_MACHINE) (10.03.1989 09:57:01 guest time) makes `ver.c` identical to the shipped `wega` | `src/uts/conf/Makefile` |
| `wega` (`cpu2initram`) | the linked version calls `ramtest` with one argument where the `LIB2` version passes `flag`: the second argument is what `r6` holds from `loadsd`; the RAM loop ends on `flag`, not on the result of the test | kept (`src/uts/dev/wega/cpu2.c`) | `src/uts/dev/wega/Makefile` |
| `wega` (`conf/event.s`) | the shipped `usr/sys/conf/event.o` and the one linked into `wega` differ: the stub `SIOXINT` goes to `GO_INT1` in the shipped object and to `GO_INT` in `wega` | kept (`src/uts/dev/wega/event.s`) | `src/uts/dev/wega/Makefile` |
| kernel (`lock.c`, `lkdata`) | in the classification switch the cases 4, 5 and 12 fall through into the next case when `lockadd` fails; `lockfree(prev->ll_link)` frees the new first cell, after `prev->ll_link = lp->ll_link` | kept (`src/uts/sys/lock.c`) | object identical with `lock.c` |
| `usr/sys/conf/wpar.o` | older than the shipped `wpar.c` and than the `wega` it should belong to: version ` 3.0 (4)`, `NBUF1` 40, `MD10` and `MD11` 0, no `cpu2_flag` | kept (`src/uts/conf/wpar30/`, installed as `wpar.o`) | object identical |
| `usr/sys/conf/u.o` | `as` gives 96 of its 98 bytes from a plain `$ABS` source; the segment 62 of `_u` (2 bytes) cannot be given to `as`: patched after assembling (guess: also in the original) | kept (`src/uts/conf/u.s`, `mku.sh`) | `src/uts/conf/mku.sh` |
| `/bin/cas` (`genwop`) | dead branch: `if (segmode != 0 && flag != 0) v |= 0x80000000L;` (copied from genlop); genwop gets flag 1 only from genaddr when segmode is 0, and `v` is a word value | kept (src/cmd/cas/gen.c) | compare/cas/findings.json |
| `/bin/cas` (`jprange`) | no `return` behind the `switch (tok)`: for a tok other than 0x50 and 0x51 the function falls off its end and returns what r2 holds, the switch value tok (the dispatch stands in front of the exit) | kept in src/cmd/cas (jpr.c); host/cas returns tok | compare/cas/findings.json |
| `/bin/cas` (bss) | a word at 0xAC1E between yyv and listp that nothing references | src/cmd/cas: listp is the second member of `struct lwalk` (cas.h, pst.c), the word its first; a guess | host/OLDCC_LOG.md 2026-11-10 |
| `/bin/cas` (`sgetnode`) | no `return (np)` behind the switch: the node is returned because rr2 still holds the value of the last call (`mknode1`, `mknode7`, `sgetexpr`); after the error of the default case np is not loaded | kept in src/cmd/cas (getops.c) | compare/cas/findings.json |
| `/bin/cas` (`exprreloc`) | case 0x24 (`^O`) tests `v & 8` and does nothing with the result (`cpl rr2,#0` without a jump): an if/else that ors 0 in both branches, where 0x23 ors 2 or 0x20 and 0x25 ors 1 or 0x10 | kept in src/cmd/cas (expr.c): `if (v & 8) v |= 0; else v |= 0;` | compare/cas/findings.json |
| `/bin/cas` (`igetaddr`, `putrow`) | the row address goes through `switch (sizeof(pointer))` with a case for 4 (igetl, iputl) and one for 2; the compiler keeps the load of the constant (`ldk r2,#4`, never read) and drops the case for 2, whose body is not in the binary | kept in src/cmd/cas (ifile.c, instr.c); the body of case 2 (igetw, iputw) is a guess | compare/cas/findings.json |
| `/lib/libc.a`, `/lib/slibc.a` (`ulimit`) | the system call number of `ulimit` is 54 in libc (that is `ioctl` in `uts/sys/sysent.c`) and 65 in slibc (`nosys`); neither reaches a ulimit | kept (`src/lib/libc/nonseg/sys/ulimit.s`, `src/lib/libc/seg/sys/ulimit.s`) | `src/lib/libc/seg/sys/ulimit.s` |
| `/lib/slibc.a` (`symscan`) | a name of more than 8 characters is found by its length only: the loop `while (*s++ && *t++ && *t)` compares no characters | kept (`src/lib/libc/common/gen/symscan.c`; the member from `oldcc/symscan`) | `src/lib/libc/common/gen/symscan.c` |
| `/bin/dc` (`readin`) | a number with a second point loops for ever: `unreadc(c); break;` leaves the switch, not the loop, and the point is read again | kept (the source is the original); corpus case two-points | `compare/dc/tests.txt` |
| `/bin/dc` (`init`) | the free list of the symbol table links 257 entries of `symlst[256]`: the last `next = 0` is written behind the array; the 257th S (or s, :) takes memory of another variable, and after "symbol table overflow" the next one follows a null pointer | kept; not a corpus case (the result depends on the layout of the binary) | `compare/dc/corpus.py` |
| `/bin/dc` (`x`, `?`) | the check of the nesting depth counts `readptr` up before it fails: at the 100th level the string is stored behind `readstk` | kept; not a corpus case (layout) | `compare/dc/tests.txt` (deep-nesting) |
| `/bin/dc` (`S`, `L`, `s` of a register of 0241 and above) | such a register is taken for an array: S, L and a second s treat the bytes of a number as pointers to elements | kept; not a corpus case (layout) | `compare/dc/tests.txt` (high-registers) |
| `/bin/dc` (`Q`, `:`, `;`, `s`) | `error()` ends in `continue`: inside the loop of Q it continues that loop ("readstk?" once per level asked for); after a wrong index of `:`/`;` or an empty `s` the register letter is not read and runs as a command | kept; corpus cases errors, errors-2 | `compare/dc/tests.txt` |
| `/bin/dc` (`print`, `Z`, `x`) | a string is a number when none of its bytes is above 99 (p prints `[1 [2] 3]` as a number of scale 51); Z counts the bytes of a string as base-100 digits; x of a number runs its digit bytes | kept; corpus cases strings, stack-ops, execute-number | `compare/dc/tests.txt` |
| `/bin/dc` (`o`) | `0o` gives the output base 1 (o finds no digit in the zero) | kept; corpus case outbase-odd | `compare/dc/tests.txt` |
| `/bin/dc` (`readc`) | `readptr != &readptr[0]` compares readptr with itself (meant: `&readstk[0]`): the branch never runs | kept; at the end of the standard input dc ends (case eof-question) | `src/cmd/dc/dc2.c` |
| `/bin/dc` (`Y`) | the debug dump prints addresses in octal; on an empty stack it dumps the header at address 0 of the data | kept; the addresses are normalized in the corpus, Y on an empty stack is not a case | `compare/dc/corpus.py` |
| `/bin/sum` (`main`) | without arguments `argv[1][0]` reads through the null pointer `argv[1]` (address 0, the start of the code in I&D combined space), which is no `-`: it works by chance | kept (the source is System III's); corpus case on the standard input | `compare/sum/tests.txt` |
| `/bin/sum` (`main`) | `sum -r` without a file reads the standard input but prints the name `argv[2]`, a null pointer: printf writes `(null)` | kept; corpus case | `compare/sum/tests.txt` |
| `/bin/pr` (`pr`) | an empty standard input gives `pr:  -- empty file` with an empty name (the name of the standard input is the empty string) and exit status 1; the man page names neither this message nor `pr: bad option` | kept (System III source); corpus cases empty-stdin, badopt | `compare/pr/tests.txt` |
| `/usr/bin/cpio` (`chartobin`) | the `sscanf` format of an ASCII header has 12 conversions (the last `%s`) but 11 pointers: the name is written through whatever word follows on the stack | kept (WEGA's format, older than System III's) | `compare/cpio/findings.json` |
| `/usr/bin/cpio` (`bintochar`) | the ASCII header is written with `%6o` (System III: `%.6o`): fields with blanks instead of leading zeros, the magic is ` 70707` | kept; corpus cases -oc | `compare/cpio/tests.txt` |
| `/usr/bin/cpio` (`gethdr`) | `-s` swaps the bytes of the names too (as System III), not only the data the man page names: the entries are not found, the files get scrambled names | kept; corpus case in_s | `compare/cpio/tests.txt` |
| `/usr/bin/cpio` | `-i` needs a whole block of 512 bytes for a header: a shorter or empty archive gives `errno: 0, Can't read input`, exit 2 | kept; corpus cases | `compare/cpio/tests.txt` |
| `/usr/bin/cpio` (`main`) | without arguments `*argv[1]` reads through the null pointer `argv[1]` (address 0, the start of the code), which is no `-`: the usage message comes by chance | kept; corpus case noargs | `compare/cpio/tests.txt` |
| `/bin/rm` (`rmdir`) | rm -r adds the status of /bin/rmdir as wait() gives it (exit 2: 512) to its count of errors; exit keeps the low byte (513 gives 1, 512 alone gives 0) | kept; corpus case rmdir-status | `compare/rm/tests.txt` |
| `/bin/rm` (`interact`) | rm -i without a file asks for a directory with `printf("%s--directory: ")`, the argument missing | kept; not a corpus case (prints whatever lies on the stack) | `compare/rm/corpus.py` |
| `/bin/rm` (`main`) | without a terminal on the standard input rm sets -f itself: no message for a missing name, no question for a file without write permission | kept; the emulator has no terminal, so every corpus case runs this way | `compare/rm/tests.txt` |
| `/bin/rmdir` (`rmdir`) | the test for "." and ".." looks at `strrchr(name, '/')`, which points at the slash: `rmdir d/.` is not refused and unlinks d/./.., d/./. and d/. | kept; corpus case slash-dot | `compare/rmdir/tests.txt` |
| `/bin/nm` (`main`) | `swap_flg` (the `int` of `goodmagic`) is declared `char`: `testb` reads its high byte, always 0. Byte-swapped files are never swapped back (`swaphdr` and the `swab` of the symbols are dead) and the default file is always `a.out`, never `s.out` | kept | `compare/nm/findings.json` |
| `/bin/nm` (`main`) | a symbol type the switch does not name (5, 6, 0x1b..0x1d) prints the letter of the symbol before (`c` is not set); `arch_flg` and `sep_id` are never reset, so after an archive every later file is read as an archive; the line table warning counts one entry too many (`s_lines - i + 1`) | kept | `compare/nm/findings.json` |
| `/bin/nm` (`datasize`, `savename`) | `nm -s` on a separate I&D file adds the data sizes to a sum that is never set to 0; the "too many long names" message has one argument too many | kept | `compare/nm/findings.json` |
| `/bin/file` (`english`) | never prints "English text": `bp[j] < NASC` (128) becomes a byte compare with `#%80` (-128) by the WEGA byte compare rule of ccv0 (`OLD_D8L`, OLDCC.md), so no character is counted and `english` always returns 0 | kept | `compare/file/findings.json` |
| `/bin/file` (`plzcom`) | a PLZ comment `! ... !` is ended by `'!!'`, a char constant (0x2121) that no char equals | kept | `compare/file/findings.json` |
| `/bin/mv` (`mvdir`) | "source == target" is never reached (an existing target is reported first); "cannot rename" is reported with perror, whose text is the error of the last failed call (the stat of the target) | kept; corpus case mv-dir-dot | `compare/mv/tests.txt` |
| `/bin/tar` (`readarchiv`, `dorep`) | the first read of an archive asks for 20 blocks: a shorter archive is reported as "tar: blocksize = N"; c writes the last record a second time after the end | kept; corpus case small-archive | `compare/tar/tests.txt` |
| `/bin/tar` (`getwdir`, `dorep`) | the working directory is read from /bin/pwd into `wdir[60]` with a read of 50 bytes and searched for its newline without a bound; for u, `strcat` writes into the uninitialised `buf` before sprintf fills it | kept; the corpus keeps the directory short (/tmp/CASE) | `src/cmd/tar.c` |
| `/bin/getud` (`main`) | when the file cannot be made under WEGA, getud reads the rest of the first block, sends CAN, reads one byte, and after the file one more byte; the coupling software answers the CAN with one ACK only (K.ACT.S SNDREC, CLOSE): getud waits for ever (from the sources, the model, and measured in MAME with the real coupling software: "unable to open file", no return) | kept; corpus case unable-to-create | `compare/getud/tests.txt` |
| `/bin/getud` (`main`) | a block with a wrong checksum is answered with CAN, not NAK: the 8-bit part ends the file instead of sending the block again | kept; not a corpus case (the model sends no wrong checksums) | `src/cmd/getud.c` |
| `/bin/putud`, `/bin/getud` (`main`) | STX, the name and ETX are built in `bufw[20]`: a name longer than 18 characters is written behind it (UDOS allows 32) | kept; not a corpus case (layout) | `src/cmd/putud.c` |
| `/bin/putud` (`main`) | -f without -b turns every newline byte of the data into a return, also in a procedure file sent with its descriptor | kept; the corpus case descriptor uses -f -b | `compare/putud/tests.txt` |
| `/bin/pburn` (`modprog`: bytemode, modify) | the new value of a byte is read with `sscanf(buf, "%x", &zei)` into a `char`: `%x` stores an int; on the big-endian Z8000 the char gets its high byte (00), the value lands behind it: every byte entered becomes 00 | kept; corpus cases bytemode, modify | `compare/pburn/tests.txt` |
| `/bin/verify` (1.5, `main`) | for a device that is not a floppy, `fprintf("stderr,%s: %s is not a floppy device\n", progname, fdname)`: the text is taken for the FILE | kept; not a corpus case (what it writes depends on the layout) | `src/cmd/verify/1.5/verify.c` |
| libc `signal()` (`signal.s`, both models) | the stub keeps the functions in a table of its own and returns the old function from it unless the kernel says ignore: after a handler ran (the kernel set it back to the default) `signal()` still returns the function, not SIG_DFL; `sleep()` puts it back with that value | kept (libc is the original's); the emulator's test shows it (`host/z8k-emu/tests/signal.c`, "reset 0") | `src/lib/libc/nonseg/sys/signal.s` |
| `/bin/tar` (`main`) | catching TERM is commented out (`/* WOFUER ??? */`): c, r, u end cleanly on HUP, INT, QUIT (the archive closed), TERM kills tar and leaves the archive without its end | kept; corpus case signal-term | `src/cmd/tar.c` |
| `/bin/tar` (`doxtract`) | x as a user who is not root: the file is made, then `chown` to the owner of the archive (allowed: the owner may give a file away), then `utime` fails (not the owner any more): the file belongs to the other user and keeps the time of its extraction | kept; corpus case user-extract-gives-away | `src/cmd/tar.c` |
| `/bin/ar` (`ar.h`) | `ar_uid`, `ar_gid` of the member header are `char`: a uid or gid above 127 is kept modulo 256 and printed negative by tv (uid 200: `-56`) | kept (the format of the archive); corpus case user | `src/head/ar.h`, `src/cmd/ar.c` |
| `/etc/mkfs` (1.5, no source; measured under z8k-emu) | the block it takes for the root directory is not subtracted from s_tfree: the super block counts one free block too many (System III mkfs.c subtracts it in alloc) | kept in `host/tools/wegafs.py` format (byte-identical with mkfs for 100 ... 65000 blocks) | `host/tools/wegafs.py` |
| `/bin/pburn` (2.1, `pb.devud.c`) | `del_pro` sets `del`, which nothing reads; INT during a request only prints "not interruption, ... please wait", but the read of /dev/ud it interrupts ends with EINTR (at the start: `header` fails, pburn ends without its menu) | kept; corpus case signal-int-in-work | `src/cmd/pburn/2.1/pb.devud.c` |
| `/bin/format`, `verify`, `copydisk` (1.5) | `(st_mode & (S_IFCHR \| S_IFBLK)) == 0` takes a directory (S_IFDIR shares a bit with S_IFBLK) for a special file; only the major number then refuses it | kept | `src/cmd/format/1.5/format.c` |
| 8-bit coupling software (`K.BLK.S` BLKFO) | COPYDISK formats every destination track before it reads the source track: when the source cannot be read, the first destination track is formatted already | kept in the model; corpus case source-not-ready of copydisk | `compare/copydisk/tests.txt` |
| 8-bit coupling software (`K.ACT.S` ISNAME, ERROR) | NAMLEN is set only for a good name: the message of error 46H (invalid name) shows the new name cut to the length of the last good one | kept in the model (`host/z8k-emu/models/ud8.py`); corpus cases invalid-name of putud and getud | `UDOS/WEGA/K.ACT.S` |
| doscopy `dosplit` | the DCP path is cut to 49 characters and the byte 49 is set to a newline (`dpath[LMAX-1] = '\n'`), so the loop that converts to upper case does not find the end of a longer name; `*dpath++ = islower(*dpath) ? ...` has no defined order of evaluation | kept (`dosplit.c`; no case with a path of 50 or more characters: the memory behind it decides) | `compare/dosls`, `compare/dosformat` |
| doscopy `dosopn` (`ncmp`) | the name compare ends a component at a blank of the entry when the argument ends or has a `.`: the path `d/..` finds `.` of the directory `d`, so `dosls /dev/rfd1:d/..` lists `d` itself | kept | `compare/dosls` (dotdot) |
| doscopy `dosls`, `dosdir`, `dosformat` | `time` of a directory entry: `putdir` and `putde` (dosmkdir, dosin) store `hour*2045` instead of 2048 (the tm struct is converted to a DOS time wrongly): every time of a new file or directory is read back a little too small (18:59:58 as 18:58) | kept | `compare/dosls`, `compare/dosdir` |
| doscopy `dosmkdir` (`msubdir`) | `pkt.date.year = pkt.date.year` and `dpkt.date.year` stay uninitialized: the entries `.` and `..` of a new directory hold a stack leftover as the year (dosdir prints 128, a year of 2028) | kept (deterministic under the emulator) | `compare/dosdir` (subdir) |
| doscopy `dosmkdir` | a full directory above makes the extension cluster first and the cluster of the new directory second: with one free cluster only the extension stays chained (status 2, Schreibfehler) | kept | `compare/dosmkdir` (subdir-full-disk) |
| doscopy `dosdir` | the free bytes of a full FAT: `free < 0` prints `???`; bytefree counts FAT entries beyond the data area too | kept | `compare/dosdir` (free-negative) |
| doscopy `doscat`, `dosout` | control-Z ends the conversion of one chunk (a cluster, at most 1024 bytes) only, the next chunk goes on; a CR that is the last byte of a chunk becomes a blank (the LF in the next chunk stays) | kept | `compare/doscat` (ctrl-z-chunk, chunk-end-cr) |
| doscopy `doscat`, `dosls`, `dosdir`, `dosmkdir`, `dosrmdir` | a name without a colon (or the root of a disk, in doscat) is handed to `/bin/cat`, `ls`, `ls -l`, `mkdir`, `rmdir` by `system()`: the status is the shifted one, so the exit status of doscat/dosmkdir/dosrmdir is 0 when that program failed; `doscat /dev/rfd1:` is a `cat` of the whole device | kept | `compare/doscat`, `dosmkdir`, `dosrmdir` |
| doscopy `dosdel` (`fatdel`) | a file without a cluster (first cluster 0, size 0, from another system) frees FAT entry 0: the media byte of the FAT is overwritten | kept | `compare/dosrm` (first-cluster-zero) |
| doscopy `dosrmdir` (`deldir`) | in a directory that lies in the second cluster of the one above, `nxt` is 0 after the count of the clusters: the search reads the first cluster again, `dosrde` runs 32 entries past it and the delete mark E5 is written into the 32 bytes that follow on the disk (the first data byte of a file there); the directory stays listed, its cluster is freed, status 0 | kept | `compare/dosrmdir` (second-cluster) |
| doscopy `dosrmdir` (`deldir`) | the check "empty" reads entries until one with the first byte 0, not only through the cluster of the directory: a directory whose first cluster is full is searched on into the clusters behind it (data of files): "ist nicht leer" for an empty one | kept | `compare/dosrmdir` (directory-of-two-clusters) |
| doscopy `dosformat` | the format is chosen by `cmp(), a substring search`: on a device by the name of the device (an option is ignored: `-48ds9 /dev/rfd1` writes the 96ds9 boot sector), a name that holds `/dev/` and is no device is refused (`x/dev/img` too); the first FAT byte of 48ds9 is f9 although the media byte is fd; a device with `ss` or `ds` in the name and none of the formats gives "falsches DCP-Format" | kept | `compare/dosformat` |
| doscopy `dosformat` | `S_IFBLK \| S_IFCHR` takes any file with one of these bits (a directory too) for a floppy | kept | `compare/dosformat` |
| fse `fseinst` | the shipped /bin/fse is the output of fseinst: its block `parm` is filled from termcap and encrypted (XOR, mask 0xd5, incr 0xaa from `time()`); every string is copied with 9 bytes right after its `tgetstr`, so what stands behind it in `buff+1024` comes along: the rest of the directory /bin read into the same buffer (entries ps, pstat) | kept: `src/cmd/fse/fsepar.c` (fseinst without pgm1/pgm2) sets the block in the linked program, with that /bin and environment fixed | `/bin/fse` byte-identical |
| fse `fseinst` | `memcpy(par.TERM, getenv("TERM"), 9)` copies 9 bytes: "P8", its 0 and "TZ=MEZ" of the next environment string; inode and position of the /bin entry of fse (0x160, 0x6a0) are stored in the block; the termcap of the installation had `ic=\EQ`, which the P8 entry of WEGA 3.1 /etc/termcap lacks | kept (`fsepar.c`) | `/bin/fse` |
| fse `delwind` | `.fse` gets `kbd.fname` as `memcpy` of the whole `fcb.fname` (30 bytes): behind the NUL of the name stands what the buffer held before, the mtime of a file among it (the host's time of the write) | kept; the corpus sets those bytes to 0 (`normalize` of `compare/fse/corpus.py`) | `compare/fse/corpus.py` |
| fse (`error`, `reject`) | at the end of the input "Press <ET> to continue" and "Save before quit ?  (y/n/c)" wait for ever: `getkey` gives F10 (FILEQUIT) for a read of 0 bytes, `getletter` a blank, neither is the answer, the loop rings the bell (measured: corpus timeout) | kept | `compare/fse` (the cases answer there) |
| fse (`main`, fsetermcap.c) | `strcmp(getenv("TERM"), parm.TERM)` without TERM compares the data at address 0; without a file name `*ap == 0` is read through the null pointer `ap`; "error in termcap" is written with its terminating 0 byte (`sizeof`) | kept | `compare/fse` (no case without TERM) |
| fse (`options`) | an upper case option sets 2, the lower case one after it toggles bit 0 (2 -> 3, still on): the negation of the man page does not work after an upper case option | kept | source |
| fse (`save`) | `if (klau) return;` (copy protection: klau is 2 until the first `getkey`) returns without a value | kept | source |
| cmp (`main`) | the skips `cmp file1 file2 [skip1 [skip2]]` of the source are dead: `if(argc != 3) narg()` stands in front of `if (argc>3) skip1 = otoi(..)`, every skip prints the usage, exit 2; `otoi` would return its long as an int | kept | `compare/cmp` (skip1 .. skip-not-digit) |
| mkdir (`mkdir`) | the parent is the part of the name up to the last `/` plus `.`: `mkdir d/` checks `d/.` and fails with "cannot access d/." | kept | `compare/mkdir` (trailing-slash) |
| find (`main`) | a path that is not there: "find: bad status-- NAME" on the standard error, but the exit status stays 0 | kept | `compare/find` (missing-path) |
| echo (`main`) | `-n` is only the first argument and only its first two characters: `echo -nx y` prints `y` without a newline; `echo -n` prints nothing; `\0` takes up to three octal digits behind the 0 | kept | `compare/echo` (n-long, n-only, esc-octal-long) |
| uname (`main`) | main ends without exit or return: the exit status is what r2 holds, the value of the last putchar (`'\n'`: 10); sleep the same with the value of sleep(); env after printing the environment with the value of the last printf (0 from the libc of 07/82, the count from the shipped one: the shipped build, -DSHIPPED, ends with exit(0)) | kept | `compare/uname`, `compare/sleep` (the exit status) |
| `/bin/write` | with no `/etc/utmp` a terminal named on the command line does not help: the "not logged in" test looks at the terminal name before the loop over utmp (which would set it) ran; only the first 8 characters of the user name are compared (`bobbybobXY` is `bobbybob`); a line is a command (`!`) only when it is the start of a `read` of 128 bytes (a file as input is one block) | kept | `compare/write` |
| `/etc/dump` | `putitime` counts the entry it finds before the compare and writes at that index: an entry for the same file system and level is not replaced but a new one follows it (22 bytes each); the program ends without `exit(0)`: status 1 after a good dump; `printf("bad key '%c%'\n")` ends in a stray `%`; behind the name of the entry it writes (and in the pad byte) is what the stack or the entry read last holds ("Quirks fixed in the shipped build") | kept | `compare/dump` |
| `/etc/dumpdir` | on an empty medium (a file of size 0) `readhdr` does not end (the case ended by the timeout); leaves its temporary `rstNNNNNN` when it ends with "Tape is not volume 1 of the dump" | kept | `compare/dumpdir` |
| `/etc/setmnt` (`main`) | a line of more than 24 characters overruns `inbuf[25]` on the stack; "/etc/mnttab: cannot create" has no newline | kept | `compare/setmnt` |
| `/etc/labelit` (`main`) | `open(...) < 1` takes descriptor 0 as a failure (System III); IFTAPE (WEGA) tests `equal(s,"rmt",3)` twice, the second test is dead; with `-n` the device is never opened for reading, `close(fsi)` closes an unset local | kept | `compare/labelit` |
| `/etc/ncheck` (`main`) | `-i` as the last argument: `atol(argv[1])` of the null pointer behind argv (System III): reads what lies at address 0 of the data | kept | `compare/ncheck` |
| `/etc/mount` (`main`) | `open(...) < 1` takes descriptor 0 as a failure; the listing (no argument) ends with `return;` and a full table (40 entries) falls off the end of main: the exit status is what r2 holds (System III) | kept | `compare/mount` |
| `/etc/getty` (`rmut`) | `open(WTMP, O_WRONLY|O_CREAT|O_APPEND)` without a mode: a new /usr/adm/wtmp gets the mode that lies in r5 (Plexus) | kept | `compare/getty` |
| `/etc/mkfs` (`getstr`) | a prototype file that ends early: getc's EOF (-1) is no end for getstr (only '\0'): it writes past `string[50]` and does not return (V7) | kept; no corpus case (it does not end) | `compare/mkfs` |
| `/etc/fsdb` (`put`) | System III stores one byte for a 4-byte item (`*bptr = item`); WEGA's original has `*(long *)bptr` | WEGA's form | `compare/fsdb` |
| `/etc/fsck` (`ustat`) | WEGA has no ustat system call: fsck carries a stub that returns -1, so a mounted block device is never taken as the root (`hotroot`); only the device of `/` itself is | kept | `compare/fsck` |
| `/etc/fsck` (`check`) | the free inode count of the super block is not checked; the free block count is compared with an empty `if` body: a wrong `s_tinode` or `s_tfree` stays (only a salvaged free list sets them) | kept | `compare/fsck` |
| `/etc/fsck` (`check`, `sizechk`) | the global `nblks` is set to 0 for every inode and never read (the rest of the removed block count of sizechk) | kept | `compare/fsck` |
| `/etc/kdb` (`main`) | `strncmp(argv[1], "on")` and `"off"` without a length: the length is what r5 holds; a failed open, lseek, read or write calls `perror` with the device name after its message | kept | `compare/kdb` |
| `/etc/icheck` (`pass1`) | a FIFO is neither counted nor reported (V7: "bad mode") | kept | `compare/icheck` |
| `/etc/datem` (`main`, `date`) | the year of the argument of /bin/date is set only by a date line: after an empty date line (the time only) date gets `MMDDhhmm 0` (`%2d` of 0) and refuses it; at the end of the input the time loop asks for ever (gets returns NULL, clearerr, the alarm is off) | kept | `compare/datem` |
| `/etc/shut` (`broadcast`, `console`) | a terminal of /etc/utmp that cannot be opened ends shut (status 1): the users after it get no warning and the shutdown does not go on; without /etc/utmp or a console it ends after the first console message or before it | kept | `compare/shut` |
| `/etc/upkeep` (`main`) | the flags are bits and `while (flags) switch (flags)` dispatches on their sum: two flags in two arguments (`-l -d`) match no case and the loop never ends; in one argument only the first letter counts (`-ld` is `-l`) | kept | `compare/upkeep` |
| `/etc/upkeep` (`list`) | `close(fd)` of a register variable that is never set (closes what main left in r14); qsort gets (last - first) / sizeof(struct entry) entries, the pointer difference divided a second time: only the first 1/22 of the entries are sorted, the list is printed unsorted otherwise | kept | `compare/upkeep` |
| `/etc/upkeep` (`readc`) | the .contents file is opened and never closed; its size is taken as an int (from 32 KB on it is negative for sbrk and read) | kept | `compare/upkeep` |
| `/etc/upkeep` (`ask`) | at the end of the input the answer is freed (cfree) and then still compared (lookup on freed memory); clearerr lets the question come again for ever | kept | `compare/upkeep` |
| `/etc/upkeep` (`change`) | -m, `change`, field gid: when chown fails, `printf("%s: cannot chown\n")` has no argument: %s prints what chown left in r6 (the uid field does pass the name) | kept | `compare/upkeep` |
| `/etc/upkeep` (`do_input`) | the end of the line is tested with feof(stdin), not with feof of the file read | kept | `compare/upkeep` |
| `/etc/upkeep` (`modify`) | -m changes to the directory first and then opens DIR/.contents relative to it: only `.` (or an absolute path) works, `upkeep -m d` ends with "d/.contents: does not exist" | kept | `compare/upkeep` modify-relative |
| `/etc/dqueuer` (`scan`, misc.c) | the request directory is opened on every scan and never closed (one descriptor lost per scan); a request file that cannot be opened is moved away by movebad but then still read with fd -1 | kept | `compare/dqueuer` |
| `/etc/dqueuer` (`queue`, qparse.c) | `extra characters on line for queue %s on line %d` (codes 95, 96) is given prog and lineno only: the %s takes lineno as a pointer, the %d what follows on the stack; code 96 tests `errno != 2` with the same text; the first write error of the queue entry to the acf is only formatted (sprintf), neither printed nor logged, before `return -1` (the second one, code 100, is reported) | kept | `compare/dqueuer` |
| `/etc/dqueuer` (`queue`, qparse.c) | the priority is tested case-blind (`c \| 040`) but mapped with `c == 'r'`: `R` (rush) becomes 2 (deferred) | kept | `compare/dqueuer` |
| `/etc/dqueuer` (`device`, qparse.c) | a device with a bad status letter is reported "invalid status for queue NAME" with the name of the device | kept | `compare/dqueuer` |
| `/etc/dqueuer` (`queue`, `device`, qparse.c) | the two messages of a missing letter are swapped: nextc sets errno 2 at the end of the line and 1 for a word of more than one letter, the callers print "no status/priority/selection" for errno 1 and "invalid ..." for the end of the line | kept | `compare/dqueuer` cfg-queue-no-status, cfg-queue-long-status |
| `/etc/dqueuer` (`main`) | `-n` without the configuration file: "cannont open configuration file" | kept | `compare/dqueuer` |
| `/etc/dqueuer` (`qlog`, icom.c) | a severity other than 0, 1, 2 ends the program like FATAL (`default:` beside `case FATAL: exit(-1)`); every caller passes 0, 1 or 2 | kept | `compare/dqueuer` |
| `/bin/chkdiff` | with a directory in the name (`d/f`) the control file is `d/f+` but the source file compared is `f` in the current directory (`diff - $file` without `$dir`); without a control file the status is that of the last command of the pipe (0) | kept | `compare/chkdiff` |
| `/etc/down` | when `shut` ends with status 1 (no console) down exits at once and does not restore `/etc/motd`: the saved motd stays in `motd.save` and the message "THE SYSTEM IS GOING DOWN SOON" stays in the motd; only the interrupt part (`fixer`) restores it | kept | `compare/down` |
| `/etc/halt` | the end is `kill -1 1`: a signal to the process 1 (init), the emulator has none ("no such process"); `sleep 30` is 30 seconds of real time in every run | kept | `compare/halt` |
| `/bin/uuclear`, `/usr/lib/uucp/uuclean` | `uuclean -pTM ... -n12` removed none of the old files of the spool directory in any of the cases tried (any age, prefix, name, option): the program stats the files and does not call unlink; whether that is the program or a gap of the emulator is not known | kept (cases show the files stay) | `compare/uuclear` |
| `/etc/makewhatis` | `getNAME` of a section without a page gets only the script's own temporary file `$$.N` (matched by `*.*`): no message; the `/usr/lib/whatis` of the tree differs from the one the script makes from the pages of the tree (505 lines, begins with " .menu (5)"; the cause is not examined: another version of the pages or of the script is a guess) | kept | `compare/makewhatis` |
| `/bin/bcmp` | a file that is a real part of the other (equal up to the end of the shorter) gives no message, against the man page: the EOF message (`file 1 EOF`, `file 2 EOF`, `file 1 and 2 EOF`) stands under the flag of a difference; with one argument file1 is the standard input and file2 stays the null pointer (getc on it) | kept | `compare/bcmp` |
| `/bin/bd` | the last (incomplete) line tests a byte only for `>= ' '`: 0177 and the bytes above it are written raw into the character field, the full lines write a `.` for them; a file of a multiple of 16 bytes ends with an empty line (its address and `**`) | kept | `compare/bd` |
| `/bin/chkwhat` | the string behind `@[$]` ends only at NUL, newline, `"` or `'`: at the end of a file without one of them it takes EOF as a character and writes 0377 for ever; a character that breaks the pattern is not tested again as its first one (`@@[$]x` is not found); any argument starting with `-` in front is `-w`; with no argument at all it reads the first byte of the null pointer argv[1] | kept | `compare/chkwhat` |
| `/bin/chkout` | a chkfile whose first line is not an `&` line writes through the null pointer vp (readchk sets vp->start before any `&H`); when the lockfile cannot be created the chkfile stays open (the next file of the call goes on); `-v` takes `rel.lev` only with both numbers above 0 | kept (byte-identical) | `compare/chkout` |
| `/bin/make` | a command that ends with status 255 (`false` of WEGA) is reported as `*** Error code -1` (`status>>8` of an int, sign extended); a command without shell characters is not run by the shell (`exit 3` gives `Cannot load exit`) | kept (System III source) | `compare/make` |
| `/bin/chkin` | the copy of the chkfile goes to the current directory: tmpname gets the directory of the chkfile and is then overwritten by `sprintf(tmpname, "%.8s%d", ...)`; the loop that ends a last line without a newline runs over all 512 bytes of the line buffer behind the NUL; "cannot access file" leaves the exit status 0; `-v` takes only `rel.1` | kept | `compare/chkin` |
| `/bin/find` | at the end of every directory it walks it says `find: cannot read NAME` with the name of the last entry (also on the tree's own directories); the listing and the matches are complete | kept (the corpora's expectations ignore those lines) | `compare/mandbmgr` |
| `/etc/man.dbmgr` | with a directory inside the database the loop only ends when the files are gone and `ls` shows only that directory (the age goes down by one in each round; `find` removes files, not directories) | kept | `compare/mandbmgr` (subdirectory) |
| `/bin/df` | reads the kernel's `_Nmount` (the symbol of `/wega`, address 0x01000032 of `/dev/kmem`) to allocate its table, and counts the free blocks of the device itself; nothing else of kmem for `df -f DEVICE` | modelled: the memory of the machine (`machine: kernel`, `host/tools/mkmachine.py`: `_Nmount` 20 from the data of /wega) | `compare/mandbmgr` |
| `/etc/rmuser` | `echo $1 is not in the passwd file.;exit 1;` ends with the status 0: the trap on exit (`trap "rm -f ...;exit" 0 ...`) leaves with the status of its own `exit`; the list of the user's files is made with `find /` (the whole tree) | kept | `compare/rmuser` |
| `/etc/killall` | the header of the kill command is made of line 2 of the ps list (`2s/.*/kill -9 \\/`), and line 2 is init, which `/INIT/d` deletes first: the group of the first sed is not started when init is the first process; the second group looks for `/etc/cron` etc. in the list (needs the command line of ps -ef: the model has it when a process has ARGS, else ps -f shows `[ name ]` and nothing is found); with an argument (`killall 15`) and processes without command lines nothing is killed | kept | `compare/killall` |
| `/etc/adduser` | at the end of the input (EOF) every loop that asks (name, "Okay to add", the group) goes on for ever: the answers must be complete | kept | `compare/adduser` |
| `/etc/new.install` | the pages are unpacked in the mounted /usr (after /etc/mfs): with the model's mount (read only, and the image of the case) the unpacked page is not kept; unpack itself works (checked in MAME: `unpack /tmp/up/*` unpacks m1.z, names with dots too) | kept | `compare/newinstall` |
| `/bin/find` | reads a directory in blocks up to its st_size: with the size of the host (4096) the emulator made it say `find: cannot read NAME` after the last entry; with the WEGA size (16 bytes per entry) it is fgets, as in MAME | kept (emulator fixed) | `compare/mandbmgr`, `compare/rmuser` |
| `/usr/bin/basename` | the suffix of the second argument goes into the regular expression of expr as it is: the dot matches any character (`basename /a/b/c.o .c` prints `b`: ".c" matches "/c"); `basename /` prints an empty line, status 1 | kept | `compare/basename` |
| `/usr/bin/dirname` | the text of basename: the name of the call ($0) decides; `dirname /` calls expr with an empty expression: "syntax error", status 2; a name without slash: empty output, status 1 | kept | `compare/dirname` |
| `/usr/bin/diff3` | with two arguments the test `-f $3` has no argument: "test: argument expected", status 1; the usage is only printed when the test is well formed (three words that are not all files) | kept | `compare/diff3` |
| `/usr/bin/cxref` | the keywords it takes out of the list (line, switch, static, int, ...) are looked for as words anywhere on the line: a function called `line` or `switch` is not listed | kept | `compare/cxref` |
| `/usr/bin/sccsdiff` | the first line is `#!sh`: the kernel runs sh (with csh as the interpreter the script fails at `trap`); the emulator and the runner do that since increment 130 | kept | `compare/sccsdiff` |
| `/usr/bin/mm` | with the terminals 300, 300s, 450 (and the 12 pitch variants) the output goes through `greek`, which is not in the tree: "greek: not found" and no output, status 0 | kept | `compare/mm` |
| `/etc/restor` | `r` writes the super block as a whole block: the bytes behind the structure (from s_mach on) are leftover memory, here digits of its process number, so the restored image differs from run to run | kept (the cases scrub them: `wegafs.py scrub`) | `compare/restor` |
| `/etc/restor` | `direq` has a dangling else (`if (*s1++ == *s2) if (*s2++ == 0) return(1); else return(0);`): the search of `x` stops at the first entry of every directory, so no name is found ("not on the archiv") and nothing is extracted; the files of `x` would be named by their i-node numbers | kept | `compare/restor` |
| `/etc/mvdir` | `echo "mvdir: cannot move \`.'"` has an unbalanced backquote: the shell reports a failed command ".'" instead of the message (status 2) | kept | `compare/mvdir` |
| `/lib/gopt` (`tfree1`, `bsize`, `szty`, `tbytes`) | the message of `tfree1` starts with a blank (" freeing blank tree!"); `bsize` returns 16 for a pointer also in the segmented program; the pointer tests in `szty` and `tbytes` have no effect (both outcomes give the same value) | kept (comm2.c, status masked) | `compare/gopt/findings.json` |
| `/lib/gopt` (`constfold`, ebbo2.c) | the constant test of the second operand is `!x->a.b2 == 7` (always false, so a constant of type 7 is searched in the table again); the right shift (op 45) shifts `op2` by `op2` instead of `op1` by `op2`; the result of a float comparison is stored as a double; the default of the long switch leaves the result unset | kept (ebbo2.c) | `compare/gopt/findings.json` |
| `/lib/gopt` (`alloclpdef`, lpinv2.c) | the function has no return statement; the caller (`addlpdef`) uses rr2 as the new node and gets the address of its `next` field (node + 0x18), so `p->onedef = 0` writes behind the node and the flag stays set | kept (lpinv2.c, no return) | `compare/gopt/findings.json` |
| `/lib/gopt` (`setsymtable`, live2.c) | for a temporary of beta (`OABTEMP`) only `b2` and `w4` of the local `tq.a` are set; `almap` (alias2.c, through `insrtlive` and `checkalias`) reads `tq.a.w0` (`ISPTR`): what the frame holds. Under WEGA the same bytes on every run; on the host they change from run to run (ASLR): the host build printed an extra `T0` on one input of the gopt corpus once in about 1300 (MemorySanitizer, 2026-11-29) | kept in src/cmd/cc/gopt; the host build (host/cc/gopt) clears `tq` (`memset`, kind 0: what the original does on the corpus, the value itself not measured) | `compare/gopt/findings.json` |
| `/lib/gopt` (`readsyms`, `eread`, `mkhash`) | the debug print "index = %d" prints the pointer to the symbol with %d; `eread` tests `op == 0x73` after `optype()` (dead, `erflag` is never set; as codgen's rdr3.c); `mkhash` sets `sflags |= 4` on the first symbol only | kept (rdr2.c) | `compare/gopt/findings.json` |
| `/lib/gopt` (wrtil2.c, `writeil`) | the debug print of the case 0x3b has `printf("\0")`, a string of two zero bytes (our `printf("")` is one byte and shifts the data); `// quads before aliasm` (reader2.c) has no newline; the strings `"%d\t"` are not merged | kept (byte identity of the data) |
| `/lib/gopt` (comm2.c) | an unused table of the relational operators (0x50, 0x51, 0x54, 0x55, 0x52, 0x53, 0x58, 0x59, 0x56, 0x57) lies in the data between `tbytes` and `dexit` | rebuilt as `static int relops[]` (data order) |
| `/lib/gopt` (init2.c, quads2.c, reader2.c, live2.c) | the variables with an initialiser (ftitle[100], the option flags zflag..baseoff in the order qflag, aflag, dflag, tflag, eflag, ntl ..nest, tmpno = 25000, lvfirst = dffirst = 1) lie in the data of the module where they are defined, among the strings and the switch tables | rebuilt in the modules (gdata.h holds only the bss: commons in the order of the addresses, included by reader2.c) |
| `/lib/gopt` (calls with missing or extra arguments) | `tmpsearch(p, n)` without its end quad q (lpinv2.c: q is what the register holds; it only stops the search), `fwalk(p, f)` without `down` (the callbacks do not use it), `freelist(1)` without n (not used for flag 1), `initlive(1)`, `initreach(2)` with an argument the functions do not have; `insrtlpdef(q)` (chklpdefs, lpind2.c) without the block: the original passes r5 as `sameopnd()` left it, the low word of the address of the quad `dp->q`, and stores it as the block number of the new loop definition | kept (src/cmd/cc/gopt); host/cc/gopt: 0 where unused, the block modelled (`zblk()`: the offset of the quad in area 1 when the operands are equal; through `checkalias()` the constant it passed to `almap()`, which leaves r5 alone: 2/3 for a beta, 3, 0x18, 0x2F) |
| `/lib/gopt` (functions without return) | `moveindquad` (the caller uses rr2: the result of `qmove()`), `domloops`, `markall`, `betainit`, `betaset`, `betaprint` (nobody uses the value), `checkops`, `treeeq`, `talloc`, `bsize`, `srchdef`, `findnode`, `ebbtail`, `getheader`, `isdefined`, `invopnds` (the end is not reached or is a `cerror`) | kept (src/cmd/cc/gopt); host/cc/gopt returns the value of the register or a constant where it is not used |
| `/lib/gopt` (uninitialised locals and frame values) | `pos1` (wrtil2.c) is set for the first floating constant of the run only (`fflag` is static), later the frame still holds it; `p` of `checkuse`, `r` of `ceval` for another op, and others that gcc reports: on the gopt sources the host builds with zero and pattern initialisation give the same output | kept (src/cmd/cc/gopt); host/cc/gopt: `pos1` static, the others 0 |
| `/lib/gopt` (debug output, -p -d -l -r -a ...) | `prquad("p:\n")`, `printf(q)` of a quad, pointers printed with %X/%d/%o, the type of a jump quad that `jmpquad()` leaves unset (`s.w0`); a unary node prints its `rval`, which overlays the pointer `in.right` (the original: 0x8800, the segment word of the node; also in the normal output) | kept (src/cmd/cc/gopt); host/cc/gopt prints the strings with printf, the quad with prquad, the addresses of the host; the `rval` of a unary node that points to a node is printed as -30720; the gopt of `make shipped` too (`#ifdef SHIPPED`: its node[] lies elsewhere, it printed 2048) |
| `/lib/gopt` (the printf of slibc-isbeta) | `%ld` prints the most negative long (-2147483648) as `0` (measured on src/cmd/cas/gen.c: a constant 0x80000000L in the intermediate file) | host/cc/gopt: `zl()` at the long outputs of wrtil2.c |
| `/lib/gopt` (tables, memory) | each table area is a segment of 64 KiB: when it is full gopt stops with "C Optimizer: out of space" (area 1, the quads, moves to a new segment); `baseoff` is an int in init2.c and a long in reader2.c (the long covers the unused `unusedflag`) | kept (src/cmd/cc/gopt); host/cc/gopt counts the bytes of the original beside its own (`tabzalloc()`: mkseg/ssgbrk in units of 256 bytes up to 0x10000, as z8k-emu) and stops where the original does (measured: src/cmd/cc/codgen/order3.c); `baseoff` a long |
| `/bin/df` (getnmount) | after `*mp = calloc(...)` the test is `mp == 0`, the parameter, not the result: a failed calloc is not seen | kept (src/cmd/df.c, sic comment) | compare/df/findings.json |
| `/bin/date` | `date -u +FORMAT` (or `-u MMDDHHMM`): -u does not step over its argument, the format is taken from argv[0] ("date") and fails as a bad conversion | kept | compare/date/findings.json |
| `/bin/getfile` | `scanf("%c", answer)` passes the value of the char, not its address (after a refused file and when creat fails); at EOF on the line it waits for ETX forever | kept | compare/getfile/findings.json |
| `/bin/passwd` | after unlocking it calls `close(pf)` with the FILE pointer of /etc/passwd (not fclose, not its descriptor); "Unable to open password file" goes to stdout by printf | kept | compare/passwd/findings.json |
| `/bin/putfile` | the message "... transfer aborted\r\n" is printed with the format `%c%s ... transfer aborted\r\n%c`: ETX follows the newline | kept | compare/putfile/findings.json |
| `/bin/gpasswd` | the exit status is 1 also after a successful change (no exit(0)) | kept | compare/gpasswd/findings.json |
| `/usr/bin/cut` | the autos endflag, supflag, cflag, fflag, backflag and `sel[512]` of main are never initialised (zero only because the stack of a fresh process is); with -f every character of a field goes into `outbuf[512]` without a bound (a field longer than 512 characters runs over the frame: the line is lost, measured with 700); a last line without newline is dropped; `write(2, "Cannot open :", 14)` writes the NUL; main ends without exit (the corpus does not compare the status) | kept | compare/cut/findings.json |
| `/usr/bin/paste` | -s: outbuf, the count j and the glue are not reset between the files, so the line of a file is written again in front of the next one, which begins with a delimiter (`paste -s a b`: measured); with no file (not -s) the delimiter step writes `\n` before outbuf (`*--p`, l not initialised); the usage has no newline; main ends without exit (the corpus does not compare the status) | kept | compare/paste/findings.json |
| `/usr/bin/tty` | the arguments are not checked: anything but a lone `-s` (an unknown flag, `-s -s`, two names) prints the name of the terminal; no usage message | kept | compare/tty/findings.json |
| `/usr/bin/xargs` | lcall returns -1 after every command: `retcode<<EXITSHIFT` as a test is `ldb rh2,rl2; clrb rl2; jr ne` (ccv1), and neither ldb nor clrb sets the flags, so `jr ne` reads the compare `iwait == -1` before it (r14 != -1: always taken); so every run ends with "cmd not executed or returned -1" and exit 1, xargs stops after the first command; ermsg walks its arguments from `&messages` on the stack, but they come in registers: it prints the frame behind it up to a null word (garbage); the loop of the flags reads `(*argv)[0]` with argv[0] NULL when no argument is given (the byte at address 0) | kept | compare/xargs/findings.json |
| `/usr/bin/getopt` | outstr[256] of main is an auto without initialisation: strcat appends to whatever the stack holds (empty only on the fresh stack of a process) | kept | compare/getopt/findings.json |
| `/usr/bin/cal` | after "Bad argument" main ends without exit (the status is what r2 holds; the corpus does not compare it); a year or month with a non-digit is 0 and so "Bad argument" | kept | compare/cal/findings.json |
| `/usr/bin/code` | the loop test `c != '\261'` can never fail (c is masked to seven bits): only DEL ends the program; main ends without exit (after stty: 255 when the input is no terminal); gtty and stty are not checked (a file as input: the codes are printed all the same) | kept | compare/code/findings.json |
| `/usr/bin/wc` | V7's wc: a file that does not open is reported and skipped, but the status stays 0, fclose is called with NULL, and the total line counts it as a file (argc > 2); an unknown option letter is ignored | kept | compare/wc/findings.json |
| `/usr/bin/banner` | a character with the eighth bit set indexes `ctbl[c]` with a negative char (the bytes in front of the table); banner returns `s-p` after 10 characters, nothing otherwise (the value is not used) | kept | compare/banner/findings.json |
| `/usr/bin/split` | WEGA's option loop tests `*p == '\0'` inside `while(*p)` (dead): a lone `-` no longer selects the standard input, the next name is taken as the input file; the digits of several options are joined (`-1 -2` is 12); from the suffix zz on every piece is appended to the same file `...zz` | kept | compare/split/findings.json |
| `/usr/bin/hyphen` | a file that does not open ends the program ("cannot open input file", exit 0, the files behind it are not read); main ends without exit after the last file | kept | compare/hyphen/findings.json |
| `/usr/bin/tabs` | `getenv("TERM", "")` (a second argument); with TERM unset termadj gives the null pointer to strcmp: it compares the code at address 0 with the table and finds the default entry (measured: the same output as TERM empty) | kept | compare/tabs/findings.json |
| `/usr/bin/reset` | main ends without exit: the status is the return of the second ioctl (255 when fd 2 is no terminal) | kept | compare/reset/findings.json |
| `/usr/bin/xstr` | an unknown option letter prints the usage and goes on (no exit): the next letters and the names are worked as given | kept | compare/xstr/findings.json |
| `/usr/bin/checkcw` | without `-l` and `-r` main calls `strcmp(left, right)` with two null pointers: it reads from address 0 of the data (equal, so nothing is checked) | kept | compare/checkcw/findings.json |
| `/usr/bin/expr` | arithmetic takes no sign (V7 `[0-9]*$`): `expr -1 + 2` is "non-numeric argument"; the relations compare numerically only when the right operand has no sign (`3 > -5` compares strings); `rel` stores the long difference of atol in an int | kept | compare/expr/SYSIII.md, tests.txt |
| `/usr/bin/expr` | `expr a : '\(a'` (an open `\(`) is no RE error: compile does not check for an open group at the end, braelist[0] stays 0 and ematch calls strncpy with the count 0 - p | kept (no case: what it writes depends on the memory) | compare/expr/findings.json |
| `/usr/bin/csplit` | compile of `<regexp.h>` does not check for an open `\(` at the end: `/\(/` is no "Illegal Regular Expression", it matches nothing (as in expr) | kept | compare/csplit/tests.txt (open-group) |
| `/usr/bin/m4` | the built-in shift only prints "m4: shift not yet implemented" (V7); a macro whose text holds `$0` calls itself until "m4: pushback overflow"; `wega` is predefined as empty, so the word wega of a text vanishes | kept | compare/m4/tests.txt |
| `/usr/bin/cu` | msg[20] (`Only digits, '&', '%', ...`) goes to display as the format: the `%'` takes legal as its argument and prints nothing, so the message reads `''` in place of `'%'` | kept | compare/cu/tests.txt (bad-telno) |
| `/usr/bin/error` | WEGA's unquote takes the quotes off the first word of each line before the classes are tried, so the pcc form `"x.c", line 3: ...` is no longer found by ccom: such errors stay non specific | kept | compare/error/tests.txt (pcc-quoted) |
| `/usr/bin/acctcom` | the regex of a1.a (WEGA's libPW regex.c of 01/83) prints `start for --p1 = ...` and `val = ...` when the pattern has `( )$n`, and copies the match through the argument that cmatch does not pass (`regex(cname, comm)`); its __getrnge tests the first count byte for -1 (the stale k in r5) | kept (the debug output; the stale read only in the original) | compare/acctcom/tests.txt (pattern-debug), findings.json |
| `/usr/bin/users` | main ends without exit (4BSD): the status is a register left over, 0 or 1 by the state of the machine (seen to change under load in the full checkall) | kept (the corpus does not compare the status, RC_UNDEFINED) | compare/users/corpus.py |
| `/usr/bin/daytime` | the hour of the arguments is not checked below 0: a negative hour indexes in front of the table of names; the first letter is made upper case in the string of the table itself (`*hs = raise(*hs)`) | kept | compare/daytime/tests.txt |
| `/usr/bin/getNAME` | the first `.SH` behind `.TH` is taken as the section NAME, whatever its name; no -t (2.9BSD): `-t` is a file name | kept | compare/getNAME/tests.txt |
| `/usr/bin/talk` | V7 write under another name: the usage names write and comes behind "Please wait .... "; the terminal mode is put back (stty) only by eof, not on the exits of a timeout or a refused terminal; ESC sends a newline and `>` to the other side and writes ` \n<` here; ex (the `!` shell escape of write) is still in the program but never called | kept | compare/talk/tests.txt, findings.json |
| `/usr/bin/whoami` | a user id without a line in /etc/passwd gives "/etc/passwd file is corrupt" (status 1) | kept | compare/whoami/tests.txt |
| `/usr/bin/head` | a line longer than BUFSIZ is read in pieces, each counted as a line; `-` alone is the count 0; main ends without exit (the corpus does not compare the status) | kept | compare/head/tests.txt |
| `/usr/bin/lex` (`gch`, sub1.c) | a second input file is never read: at the end of a file `fopen(sargv[++fptr])` advances the index and `sargv++` the base too, so `lex a.l b.l` takes the NULL behind the last argument as a name. Address 0 holds an empty string, `open("")` is the working directory, and lex reads its directory entries as rules: with z8k-emu the inode numbers of the host decide (1500 new directories: mostly "syntax error", about 1 in 25 ends with status 0) | kept | `compare/lex`, case two-files (three files: with two the result was not the same each time) |
| `/usr/bin/look` | with a file the binary search folds the case (fold = 1, dict = 0 whatever the options), the last loop uses the options: a word in another case than the lines is found only with -f; a line that does not match ends the output only when its first letter (lower case) is greater than that of the word; main ends with return (status undefined) | kept | compare/look/tests.txt |
| `/usr/bin/strings` | a file with separate I&D (E711) is searched in the data size of segment 0, not of segment 1 (`? 0 : 0`); main ends without exit | kept | compare/strings/SYSIII.md, tests.txt (separate) |
| `/usr/bin/script` | tty is never set (the nested-script test is gone): fixtty and done call chmod with a null name and change no terminal; the shell is taken from /etc/passwd and found by execlp in PATH, with IGNOREEXIT=1 in its environment; -n, -s of 3BSD are bad flags | kept | compare/script/SYSIII.md, tests.txt |
| `/usr/bin/quot` | the message of a missing /etc/mnttab is "df: cannot open /etc/mnttab" (getnmount and the mnttab code taken over from df); getnmount tests mp, not the result of calloc | kept | compare/quot/SYSIII.md |
| `/usr/bin/at` | `at 1000 jan 40` is taken without a message (the memo file for day 39 of the year; the test of the day does not fire, the cause is not examined); the csh form quotes the value with ' but does not escape a ' inside it | kept | compare/at/tests.txt (illegal-day, csh-script) |
| `/usr/bin/dfilter` | not stripped, linked with an older /lib/crt0.o (no text behind a jump, another order of its externs) and an older libc.a (malloc.c "WEGA2 187"); prev is read before it is set (the first character; the last putchar of an empty input); -0, the default of dfilter.1, is a bad option, and the message prints the argument behind the -; the usage names "filter" and a -2 ("as desired") that dfilter.1 does not list; a byte 0377 in the input ends it (char c against EOF) | kept; the PID of the scratch object and the malloc stamp patched into the linked program (src/cmd/Makefile, not in make shipped) | `compare/dfilter` (option-zero, usage) |
| `/usr/bin/objdu` | a binary of Zilog (objdu.c 1.3 11/18/83); the header is read behind the magic but swapped from the magic on (a swapped file shows the fields shifted); the segment table is read to (end + 1) & ~1 with the contents of end, not its address (to address 0, over the start-up code); the relocation pass dumps every segment at off1, off2 of the last one; main ends without exit (the status is what r2 holds); exit(-1) on PREMATURE EOF | kept | `compare/objdu` (swapped, premature-eof) |
| `/usr/bin/objhdr` | a binary of Zilog (objhdr.c 1.5 11/18/83); the exit codes of the usage and of a missing file are 'a' and 'c' (97, 99); a file shorter than a header is read on with EOF bytes | kept | `compare/objhdr` (no-a-out, not-found) |
| `/usr/bin/objsu` | a binary of Zilog (objsu.c 1.3 03/25/83); the symbol buffer sym is a null pointer: every symbol is read to address 0 and written from there (over the start-up code); the file is copied back with fopen "w": a failure of the copy leaves it truncated; the messages of longsym and shortsym have no newline; the exit status is that of the last file (1 for an error, 2 stops the loop) | kept | `compare/objsu` |
| `/usr/bin/sprof` | a binary of Zilog (sprof.c 2.1 11/01/82), prof.c for segmon(3): the time of a tick goes only to the first symbol it overlaps (prof spreads it over all); lowpc and highpc are bounded as in prof (the -v plot is gone, the bounds are dead code) | kept | `compare/sprof` |
| `/usr/bin/mmchek` | System III chekl.l unchanged: the rule `^{C}.BE` wants one character more than .BE, so a plain `.BE` is never seen (`..BE` or `.xBE` end the .BS); chekmain.c: a failed stat leaves the buffer of the file before, so a missing file behind a directory is skipped without "Can't open"; main ends without exit (exit status what printf left, e.g. 19) | kept | `compare/mmchek` (cases bs, files, missing) |
| `/usr/bin/flow` | a binary of Zilog (flow.c 2.3 11/18/83): only the first argument is read as options (`-c -b` takes `-b` as a file, ignored with a warning); the messages of a failed open of the input or output in run have no file name for their `%s`; the trace names the file by the temporary name of cpp (/tmp/flow.PID), so the RESIDES table shows that name, not the source; the line "flow: creating trace files" is printed again by every child that flushes the copied stdout buffer (once per C file when stdout is no terminal); genresides and format compare the first name with an uninitialized buffer; tmprm reads p->next after free(p) when it removes "all" | kept | `compare/flow` (cases all, twoopts, notc) |
| `/usr/bin/zmenu` | no SCCS lines, the old curses of 4BSD/4.1BSD (libcurses-v1, src/lib/oldcurses); installed with a symbol table whose names are cut to 8 characters. At the end of the input it reads for ever (getchar gives EOF, never a newline: every round is an invalid option with its two seconds of sleep); the values of ZMINTIGN, ZMSHELL, ZMMHILITE, ZMBELL, ZMHHILITE, ZMOHILITE, ZMCOLUMNS, ZMTIME, ZMCENTER and HOME are copied by strcpy without a test for NULL (an unset one copies the empty string at data address 0); a working directory (@dir) that fails after the first menu gives "Invalid option, try again." (errinv); the message of a failed first one starts with a carriage return; whelp does not close the help file after x; in whelp the test row == 2 behind row >= 19 never holds; vheader reads ap[2] unset (strncpy of 2 characters) for the hour of ZMTIME=AMPM | kept (ap[2]: fixed under SHIPPED, below) | `compare/zmenu` |
| `/usr/bin/bcheck` | main ends without return: the exit status is what r2 holds (1); "Fix data record free list ? yes" clears the map of the index nodes (idxtmp), not that of the data records, before the map is merged; the copyright and the serial line are blanked with x (as /usr/lib/libcisam.a); with -i the data records are taken from the free list only | kept | `compare/bcheck` |
| `/usr/bin/str` | main ends without return: the exit status is what r2 holds (12 after a submitted report); runedit passes the char editor[5] to the %s of "Unknown editor %s" (a read at a low address); neweditor copies the new editor name over editor[5..] of the 8-byte array "/bin/vi" (no bound); putfield compares with strcmp(s, 0); a '?' as type lists the types and then says "? is an invalid response."; at the end of the input the loop of the type of problem asks for ever; isopen and copyline are never called; init sets maxfield and maxprompt by `sflag ? 8 : 8` and `sflag ? 7 : 7` | kept | `compare/str` |
| `/usr/bin/zmprint` | no SCCS lines, a sibling of zmenu (the same menopn, atou, getmen; pheader and mprint print the screen of zmenu as text). main ends without exit or return: the exit status is the value of phelp (0 without a help file, 1 with one); ZMSHELL=/bin/sh sets shflag to 1 and the test for /bin/csh behind it without else sets it back to 0 (shflag is not used); ZMINTIGN only sets intflag (no signal call, the flag is not used); the boxes of the help screens print the prompts of zmenu ('Depress RETURN for more') though zmprint reads nothing; the values of ZMINTIGN, ZMSHELL, ZMMHILITE, ... and HOME are copied without a test for NULL (as zmenu); pheader reads ap[2] unset for ZMTIME=AMPM | kept | `compare/zmprint` |
| `/usr/bin/vnews` | vnews.c 1.2 07/26/82, news.c of System III on the screen of libscreen: the items are sorted by name (strcmp), not by time; vnews -hx is vnews -h (only argv[1][0], argv[1][1] are looked at); at the end of the input it reads for ever (getkey: EOF is DEL, never <CR> or :q). Linked with a libscreen of 07/82 (the sources of 01/83 by ccv0: libscreen-v1) and the old curses with an overwrite that copies the rectangle common to both windows (libcurses-v1) | kept | `src/cmd/screen/vnews.c`, `compare/vnews` |
| `/usr/bin/vls` | vls.c 1.2 07/26/82 (its sccsid with a blank in front and behind), ls of 4BSD (ucbls.c: gstat, readdir, pem, column) and pwd of V7 (getwd, cat) on the screen of libscreen. Without an argument `argv[1][0]` is read through the null pointer behind the arguments; every way out ends with exit status 2 (quit), also the usage; only the commands RIGHT, LEFT, L, :, ? exist (command returns a value only for :, the others leave r2 as it is: the main loop ends on :n); pem frees the entries from `slp + line * ncols` on, line counts the rows of the page, not of the list; the two globals of 6 bytes (sgsave, ttystate; the names are guesses for the order of the bss) are not used | kept | `src/cmd/screen/vls.c`, `compare/vls` |
| `/usr/bin/nq` (`/usr/bin/lpr` the same file) | nq.c 2.6 11/18/83. main ends without return or exit: the exit status is what r2 holds; rq_next of a request is set to 0 only after its write (the next request is chained by the offset written at prev), so with one file argument the request keeps there what the stack had; the check for a special file tests st_mode & S_IFCHR twice; -r looks for the directory from rq_x32[64] backwards while the byte is not 0 (not from the end of the name); an option with a value (-d, -q, -t, -p, -T) as the last argument gets next = 0: -d copies from address 0 and the two arguments taken step past argv into the environment (its first string becomes a file name); `nq -` reads arg[1] behind the end of "-"; mkcopy: the child of the fork goes on after a failed execl of mkdir (chmod, chown, the copy) and the fork failure is logged with code 682; "cannont determine status", "file name to long"; "request accepted anyway" is given prog as an unused argument | kept | `src/cmd/queuer/nq.c`, `compare/nq` |
| `/usr/bin/xq` | xq.c 2.1 11/18/83. main ends without return or exit: the exit status is what r2 holds (measured: 0 after the summary, 188 after -d with "request not found", 255 after a device or queue action); "privileged" is uid 0 or gid 0 (the user doc of group 0 may use -b, -r, -D, -U, -o); the messages "unknow option" (-o) and "device cannot  be specified" (two blanks); "device not active" passes errno as a second, unused argument; -f prints its message and exits (the code of -o behind it is not reached); the summary of the modules of 11/18/83 begins "wega Printer Spooler" (dqueuer's "Wega") | kept | `src/cmd/queuer/xq.c`, `compare/xq` |
| `/usr/bin/LOAD` | a binary of Zilog (ZEUS 3.21: LOAD.c 1.3 11/18/83, "Zilog Inc"; WEGA blanked the SCCS lines of crt0, LOAD.c and malloc.c and made "not Z8000 pure object file" U8000); cksum has no return (the caller takes the sum left in r2); rdword is never called; a static word between bsize and entry is never used; the message of getblk says getrec; without an argument open gets the null pointer ("//can't open file (null)", as COMM lists it) | kept; the blank malloc stamp patched into the linked program (comm.d/Makefile, not in make shipped) | `compare/LOAD/findings.json`, tests.txt (no-file) |
| `/usr/bin/SEND` | a binary of Zilog (ZEUS 3.21: SEND.c 1.2 07/23/82, "Zilog Inc"; WEGA patched it to 87wega3.2); the third argument is not the end address of send.1 and of the SEND section of COMM (Dienstprogramme A, 5.2.1) but added to start, the n-1 that COMM gives for U8SEND (5.2.2; the image has argument + 1 bytes: SEND f 8000 2F gives 0x30); a record takes at most 30 bytes (COMM 4.1: 32), the check sums add the values of the hex digits (COMM: "the sum of the ASCII characters"); the 256-byte boundary is tested on start, not on the entry (COMM 5.2.1: the entry); a start off a 256-byte boundary, too long a record, a wrong record or the end of the input before the end record answer 9 and leave the file behind (empty, or the header and the records before); main ends without exit (the status is the value of chmod) | kept | compare/SEND/tests.txt (basic, unaligned, too-long, eof) |
| `/usr/bin/whois` | -m: "%s: not a valid field" and "%s: ambiguous field name" are printed without their argument (the %s prints what r6 holds; fixed in the shipped build); the message of an output error of the copy passes the FILE pointer for %s; a caller without a passwd line gets "The password file says you don't exist" without a newline and goes on; at the end of the standard input the OK? loop asks for ever; an empty data base gets the new entry twice; chown(file, 3) of the new /etc/whois and /etc/owhois without the group (r5 holds it); a field number behind the last field of an entry reads past its end; the function any is never called | kept | compare/whois/findings.json, tests.txt |
| `/usr/bin/ctags` | Fortran (ftags.lex): a keyword line without a name leaves the scanner waiting for the name: the newline is not matched and lex puts it out on the standard output, the name is taken from the next line and the pattern joins the two lines; a line longer than 140 characters: "Warning: string too long. truncated."; mixed case keywords are not found; pfnote copies the pattern twice (strcpy, then a loop to find its end) | kept | compare/ctags/tests.txt (fortran-odd) |
| `/usr/bin/nroffv7`, `/usr/bin/troffv7 -a` (`mesg`, n1.c; V7's code) | an end before init2 has run takes the mode from the current directory away: done3 calls `mesg(1)`, which is `chmod(ttyp, mode)` with ttyp still a null pointer and mode 0; the byte at address 0 of the data is 0, the empty path name is the current directory, so it gets the mode 0 (when the caller owns it). Reached by a `-o` list of more than 20 entries ("Too many page numbers"); measured with the original under z8k-emu, 2026-12-07 | kept | no corpus case (the case directory cannot be removed after it); increment 175 |
| `/usr/bin/troffv7` (`casefp`, t6.c) | `.fp n F` reads the width table of /usr/lib/font/ftF from offset 26 (V7: 16, the a.out header); the font files of the system are s.out files with the table at 40 (header 24, segment table 16), so a font mounted by `.fp` has its widths 14 bytes off (the first 14 are the end of the segment table and zeros). The fonts troffv7 starts with are compiled in (tab3.c) and are right | kept (the 26 is in the bytes) | compare/troffv7/findings.json casefp; not in the corpus as a difference (original and build alike) |
| `/usr/bin/troff` (`ptps`, t10.c; the build of 07/26/82) | the half point sizes: V7 has `if((!(mpts & DBL))^(!(j & 0200)))` for the escape of 55 units between a single and a double size; the code of /usr/bin/troff has the value of `(j & 0200) != 0` for the right operand (`bit r13,#7; ldk r3,#0; tcc ne,r3`), the reverse, so the 55 units are added where V7 leaves them out and left out where V7 adds them: the first escape of every page differs from troffv7 (`80 80 94 01 dc` for `80 80 80 dc 01 dc`). A slip of the compiler of 07/82: `!` of a bit test of a register variable as a value is not negated (OLDCC.md D84). casefp reads the fonts at 26 as troffv7 | kept: V7's source and v0 `OLD_D84`; `-DSHIPPED`: `((j & 0200) != 0)` (t10.c) | compare/troff/findings.json ptps; the corpus (every case with `-t`) |
| `/usr/bin/awk` (`error`, lib.c; V7's code) | `if (*NR > 0)` before syminit has set NR (the usage message): reads the double at address 0 and prints it as the record number | kept; fixed under `-DSHIPPED` ("Quirks fixed in the shipped build") | `compare/awk` usage |
| `/usr/bin/nroffv7`, `/usr/bin/troffv7` (`dilook`, n8.c) | `t[maplow(a)-'a'][(j = maplow(b)-'a')/2]` is compiled wrongly by their ccvm (the `/lib/codgen` row): the column `j/2` is stored but not added, the row address is doubled (`add r5,r5`), so the digram weights of the hyphenation come from other bytes than the tables of V7; /usr/bin/troff (07/82, ccv0) has it right | kept (the same compiler); the shipped build has the same fault, the corpora agree | `compare/nroffv7`, `compare/troffv7` dilook |
| `/usr/bin/news` | the pause of WEGA after 22 lines reads stdin into a `char` until a newline: at the end of stdin getchar gives EOF, as a char never a newline, and the loop does not end (news without a terminal, more than 22 lines); `setbuf(stdout, NULL)` leaves the array `stdbuf` unused | kept | compare/news/findings.json |
| `/usr/bin/cref` | the usage still names -a, -c, -e, which WEGA removed ("Unrecognized flag"); main ends with `exit()` without an argument: the status is what r7 holds: the address of tmp[4] of the last unlink, its low byte (10 after a list, measured; 210 in the shipped build, which links /lib/crt0.o without the stamp and moves the data), so the corpus has RC_UNDEFINED | kept | compare/cref/findings.json |
| `/usr/bin/checkeq` | "Can't open" goes to stdout; a line of 600 characters or more is read in pieces (fgets of 599), each counted as a line; main ends without exit (the corpus does not compare the status) | kept | compare/checkeq/findings.json |
| `/usr/bin/what` | "can't open" carries the number (26) of the SCCS message; main ends without exit (the corpus does not compare the status) | kept | compare/what/findings.json |
| `/usr/bin/prs` | the two-letter data keywords (`:Dt:`, `:DL:`, `:DT:`, `:FL:`, `:FD:`, `:UN:`, `:GB:` ...) come out as they are, the default data specification too (`:Dt:\t:DL:`); the one-letter ones (`:I:`, `:P:`, `:C:`) are expanded (cause not traced; a guess: a two-character key compared as an int, the byte order of the PDP-11) | kept | compare/prs (default, all, flags, body) |
| SCCS comobj `rdmod.c` (admin, comb, delta, get, prs, rmchg, unget) | chkix stops both its loops at `head->q_next`, the head node itself, so it returns 0 behind `apply` (no include/exclude messages); remq frees the head when `prev->q_next == pkt->p_q` | kept | src/cmd/sccs/lib/Makefile |
| SCCS comobj `pf_ab.c` (delta, get, rmchg, unget) | frees the copy of the p-file line at its end, while `pf_ilist` and `pf_elist` point into it (read after the free; the allocator of libPW does not reuse it at once) | kept | src/cmd/sccs/lib/Makefile |
| `/usr/bin/val` | its own addq, remq, setkeep start at `pkt->p_q`, not `&pkt->p_q`: with an empty queue they read and write through the null pointer, the head of the queue lives at address 0 of the combined I&D space | kept | compare/val/SYSIII.md |
| `/usr/bin/delta` | `perror("d_file")` on a write error of the d-file, but the delta goes on | kept | compare/delta/SYSIII.md |
| `/usr/bin/expand` | the tab stops of a list are compared with `tabstops[nstops]`, the slot not yet set (2BSD), so a list that does not ascend is taken; main ends without exit (the corpus does not compare the status) | kept | compare/expand/SYSIII.md |
| `/usr/bin/grpck` | a group without members (the last field empty) is reported as "Null login name"; the messages go to stderr, usage and "cannot open file" to stdout; main ends without exit (the corpus does not compare the status) | kept | compare/grpck/findings.json |
| `/usr/bin/uimage` | (a binary of Zilog) setsects calls putsym(7, "_stkseg", ..., 0, 0) with two ints where putsym takes a long and a char: the segment byte of the symbol _stkseg is the byte the stack holds there (the low byte of the return address in main, %C0); the segmented module name is read with len - 4 bytes and cut at len - 2; "no input file specified" is printed by printf without its %s argument; fatal adds a newline to messages that end with one; the segmented secref (opcode 36) counts the bytes left up, not down; warning() is never called | kept; `-DSHIPPED`: putsym(..., 0L, (char)0) | `compare/uimage` (sys-seg, sys-seg-data, noinput) |
| `/usr/bin/plz` | (a binary of Zilog) the error messages of doload ("too many object files"), rm and mv ("can't unlink", "can't link") go to fprintf without a FILE (the format taken as the FILE); salloc calls done() without the exit status; nz and nt (.z and .t files) are summed but never counted; cpp always gets -P (initargs runs before the options) | kept | `compare/plz` |
| `/usr/lib/libp.a` | (Zilog) TRUNC does nothing (returns %80); DELETE ignores its logical unit; OPEN with mode 3 opens the file (or creates it), then closes and opens it again; a temporary file (empty name) is named once per module (`T_` and the process number, then `A` plus the unit), CLOSE deletes it; bstream.s declares `_LuTable` as 20 words (`.comm 40`), LuTable.s defines 16 | kept | src/lib/libp (byte-identical) |
| `/bin/as` (PLZ/SYS part) | dead locals: two WORDs in pmain (zdriver.p), one WORD in same (symtab.p), one in line (instruct.p), 4 bytes in topisrel, topisnum, topisnumx and reduce (expr.p); 4 bytes in primary (recur.p); idalloc and procdef (declare.p) call isdef and ignore its result (`IF isdef(n) <> 0 THEN FI`); dead locals in arraytype, idalloc, labeldec and decls (declare.p); makemode (instruct.p) tests `BYTE slocation AND FALSE AND f <> 0` (never true); oper (instruct.p) wraps its select in a DO that never repeats (it shows as the selector read again); skip1 (parser.p) lists the token %C1 twice in one CASE (the table holds it twice); the scanner keeps a constant test `IF HILO <> 1` (the byte swap of a string constant, never done); a shift by 0 computed in pass 1 gives 0, not x (measured: `A := 5 SHL 0` assembles to 0, `5 SHL 1` to 10; `5 SHR 0` stops with error 62, not followed): lshr (longmath.p) does not write its result for a count of 0 and execop (expr.p) has cleared it before; a long shift runs bit by bit as often as its count (a long) says: `x SHR %12345678` takes about a minute under the emulator, `%FFFFFFFF` hours; `SHR` by 33 or more leaves x unchanged, `SHL` by 33 gives 0 (measured, corpus of as; "Quirks fixed in the shipped build"); checklabdef (declare.p) tests deflabfound, which no code of pass 1 writes; a relative operand out of its range is no error, its displacement is cut to the field (measured, corpus of as: `jr` +128 words gives E880, `djnz` forward F3FF, `calr` +2048 D800, `ldr` +16384 words 8000); pass 2 (read from the code, not measured): getsourcechar (listio.p) calls diskeror with two of its three arguments ("Quirks fixed in the shipped build"); p4ca2 (ofile.p) selects the case %3D/%34 %38 by kind where its neighbours select by bc ("Quirks fixed in the shipped build"); errors no input reaches (read from the code, the corpus of as gives every other number of pass 1): 33 (%21, ifstmt, ifdo.p) and 180, 181 (%B4 %B5, secstmt, direct.p) sit in branches of `ALIGN = 0`, a constant 1; 71 (%47, $CODE in direct.p) needs localdecl set outside a procedure, but localdecl is set only while the LOCAL part of a procedure is read; 229 (%E5, datastmt in xopcode.p) is the ELSE of a select over BVAL, WVAL and LVAL, the only names of their class; the expression stack of pass 1 (10 entries) gives 236 only in what pass 1 evaluates (CONSTANT, array sizes: 10 nested parentheses), in an operand pass 2 stops first with 110; 227 (ofilerr %E3 in oputexref, sout.p: an external numbered above %0FFF) is not reachable either: the symbol table is full first (error 231 after about 1700 names, measured); a wrong escape at the end of a line loops without end ("Quirks fixed in the shipped build"); code no input reaches (read from the code, the corpus of as and execcov.py): the operand tokens %D3 %D4 (operand, instruct.p; getoperand, getops.p of pass 2; guess: a high and a low half) have no name in pst.s; pass 1 writes no record %0C (oputmess, sout.p and zobj.p) and no tag %42 (gettag, getops.p; putc2(%42) in instruct.p is in a branch of `ALIGN = 0`); getinitag (pass2.p) gets only the fill byte %20 %FF at the top level, its branches for word and long tags (%34 %36) are never taken; SIZEOF of a label or procedure gives error 101 and the index of the symbol as its value ("Quirks fixed in the shipped build"); the overlay loader (sasov, dsasov.c) names the code file in its message also when the data file is the one missing or wrong (measured: /lib/as2d removed: `Overlay file: /lib/as2`, `File not found`, exit 1; "Quirks fixed in the shipped build") | kept | src/cmd/plz/asm (equal by module, step 3.1 of 170) |
| `/bin/as` (resident part) | plzcg compiles the LONG division (ldiv, lmod, lshr of longmath.p) for a divisor of 2^31 or more as a compare whose jump for a < b lands in the last word of `addl rr8,#1` (%0001, decoded as `addb rh1,#..`, which swallows `ldl rr10,rr8`): a / b is a there, not 0 (100/%FFFFFFFF = 100); DIVL by 0 leaves 0:a, so a / 0 = a and a MOD 0 = 0 (measured 2026-12-14 with CONSTANT expressions; the divisor of 2^31 or more: "Quirks fixed in the shipped build", a / 0 and a MOD 0 kept); getmem (sstpage.s) tests `cp r5,#%F000; jr c` the wrong way round and gives the whole rest from _end (0x7106) to %F000 at the first call (%7EFA bytes, nothing later; "Quirks fixed in the shipped build"); PUTSEQ (plzio.p) does not advance in its source ("Quirks fixed in the shipped build"); pmain cuts the command line at 100 characters with the program name counted; a word of more than 68 characters in a command line error is written with one byte more ("Quirks fixed in the shipped build") | kept (src/cmd/plz/asm); the C99 port in host/PLZ (z8000/plzasm: longmath.c, sstpage.c, plzio.c, cmdline.c; it counts its own name as `as`) fixes those of "Quirks fixed in the shipped build" as the shipped build | host/PLZ/z8000/plzasm/README.md |
| `/bin/as`, `/lib/as2`, `/lib/asz2` (found by the C99 port) | the stack has the 4 KB above %F000 (getmem takes the rest of the data space): IF .. CASE nested 20 deep or an expression in 60 parentheses ends in "Memory fault" (status 139, the intermediate file cut at a block; "Quirks fixed in the shipped build"); `'%` at the end of a line loops forever ("Quirks fixed in the shipped build"); error %EC of a full instruction buffer is never given ("Quirks fixed in the shipped build"); a byte of %80 or more in the source takes its class from the data behind cls ("Quirks fixed in the shipped build"); field and p5398 use unset values after an error ("Quirks fixed in the shipped build"); listdecword writes a fifth digit of a statement number outside its buffer ("Quirks fixed in the shipped build"); 10000 is listed "0000" (four digits); the comparisons of pass 2 give %00FF:%00FF for TRUE (pass 1: -1), a shift by 0 keeps the value in pass 2 (pass 1: 0; "Quirks fixed in the shipped build"); `$SECTION` with a number writes into the symbol NIL ("Quirks fixed in the shipped build"); plzcg compiles an INTEGER divided by 2 as `sra` (rounded down: the distance of a jump with an odd difference); a LOCAL name declared again in a later declaration of the same procedure (`LOCAL x BYTE  x WORD`, any types) never ends ("Quirks fixed in the shipped build"); a name declared again in one declaration (`x x BYTE`) or a field name of a LOCAL record that is declared already gives error 99 and one error 255 per such name at the END of the procedure (localdelete does not find the empty name of the symbol error 99 gives; kept, owner 2026-12-14); with the a.out output (s.out) a statement under $ABS is error 8 but its bytes are still written at that offset of the current section, over code already there (measured 2026-12-14: `$ABS %0000` with WVALs in a procedure overwrites the first words of the module's code; /bin/as and plzasmz8000 give the same object); `$CODE` at module level puts its code into the current section, with the default sections the data section | kept (src/cmd/plz/asm); the C99 port in host/PLZ fixes those of "Quirks fixed in the shipped build" as the shipped build, keeps the others | host/PLZ/z8000/plzasm/README.md |
| `/usr/bin/plzsys` (P.scan.p, P.SCANZ.p) | the line position nextlen is a WORD (P.inoutu.p), but the two scanner modules declare it EXTERNAL as a BYTE: they read its high byte, 0, so the position of a token (tokpos, prevpos) is always -1 = %FF and the caret of an error stands in column 255 of the listing instead of under the token (measured 2026-12-15: every error of `plzsys -l`); as the position is also the key of the list of errors, only the first error of a line is kept. Only listed (increment 170, step 4); right in the C99 port (host/PLZ/sys) |
| `/usr/bin/plzsys` (hashfind, P.HASHLOOK.p) | the hash table has 1024 places and no test for full: a module with more names at its level makes plzsys loop without end (1000 variables compile, 1200 do not end within 60 s) | unchanged; not in the corpus | measured 2026-12-15 |
| `/usr/bin/plzsys` (casestk, P.GENP1.p, P.GENP2.p) | the stack of the CASE values grows down into the code buffer: IF with about 150 values gives error 232 many times, with 200 the abort 199, with 250 and 400 it goes on with overwritten memory (a wrong file name, a trap) | unchanged; the corpus stops at 120 values | measured 2026-12-15 |
| `/usr/bin/plzcg` (error 26, Mimic.p) | `w := +v`: a unary plus before a variable or a call is accepted by plzsys, plzcg ends with "error abort 26 (internal error)"; `+5` works | unchanged; corpus case cg_plus | measured 2026-12-15 |
| `/usr/bin/plzcg` (error 28) | `IF a CASE 1 THEN ...` with an array a is accepted by plzsys, plzcg ends with "error abort 28 (internal error)" | unchanged; in the corpus | measured 2026-12-15 |
| `/usr/bin/plzcg` (files, CloseFiles.p) | the table of the file names has 9 elements, openall (ProcDatSec.p, option -d) uses element 10: that is codesize, the next variable but one; prochdr sets it later, after the file is open | unchanged (no effect seen) | src/cmd/plz/cg; only in our reading of the two declarations |
| `/usr/bin/plzsys`, `/usr/bin/plzcg` (TRUNC, PLZ.IO.N.p) | with errors closeall (plzsys) and fatal (plzcg) go to the start of the output file and call TRUNC to empty it; TRUNC does nothing, so a part of the Z code or object file stays | unchanged; emptied in the C99 port | measured 2026-12-15 |
| `/usr/lib/plzcg2` (DumpTree.p, option -t) | the table of the operator names ends with sra (80); sll (81) and srl (82) print what lies behind it (blanks, "NoSize") | unchanged; the names added in the C99 port | measured 2026-12-15 |
| `/usr/bin/plzsys` (PARP5.p, PARD6.p, GENP2.p and others) | after an error results of procedures that were never set and objects read through NIL (the bytes at address 0) are used on: the messages after the first error depend on what is in memory; some wrong modules do not end (a wrong list for `ARRAY [* ...]`) | unchanged; defined values in the C99 port | 4000 mutated modules, 2026-12-15 |
| `/usr/bin/plzcg` (gettn, IO.Level2.p) | the loop counts `n += 1` instead of `n -= 1` and would not end for n > 0; the procedure is called nowhere | unchanged | read from the code |
| `/usr/bin/plzcg` (option -s, ProcHeader.p) | for a segmented module `-s` leaves out the record of the section LOCAL_STACK, but the code still refers to it (`J % 2`, the save area of the registers): the object names a section 2 it does not declare | unchanged; uimage and plzld take it as the stack segment (`_stkseg`) | measured 2026-12-15 with plzcgz8000; the source is the same |
| `/usr/lib/plzcg2`, `plzcg3` (procno, curproc) | the number of a procedure is a BYTE, the table of the used registers has 256 elements; the test `curproc > %FF` of readproc (ReadSymCod.p) can never be true | unchanged | a module with more than 256 procedures: not tried |

## Quirks fixed in the shipped build

Quirks of the originals that the sources fix under `-DSHIPPED` (`make shipped` of src/lib and src/cmd, the build
that the corpora test, and the host builds): the byte-identical build keeps each. A corpus case that shows one compares
the candidates with the original's result as the fixed program gives it (`fixed:` of the case, `fixed()` of corpus.py:
host/recon/corpusrun.py). Most of them are reads of what the original leaves undefined (a null pointer, the frame, the
buffer): the shipped build has another layout there (since 2026-11-29 its crt0 and libraries are those of /lib and of
`make shipped` of src/lib), so it gave other bytes.

| Program | Bug or quirk | Rebuild (byte-identical; shipped build) | Details |
|---------|--------------|---------|---------|
| `/bin/as` (mchecksame, declare.p; localdelete, recur.p) | a name declared again in a later declaration of the same LOCAL block (`LOCAL x BYTE  x WORD`, any kinds: a variable, an array, a record, a field name, a LABEL): its symbol is the copy of the block (kind %6A %6C %70 %72, attr 0), which flagsof does not take as defined, so idalloc (labeldec, the record fields) makes it the head of lastlocal linked to itself and localdelete at the END of the procedure runs without end (measured 2026-12-14: /bin/as under the emulator and plzasmz8000 alike). | kept; `-DSHIPPED`: mchecksame gives error 99 and a symbol without name for a copy of the block too, as for a name defined before (with its error 255 at the END, which the owner keeps: "Bugs and quirks of the originals"); the endless form has no case (the original gives nothing to compare), checked by hand: the shipped build and plzasmz8000 give the same listing and object (the hand-written cases local_twice_* of host/PLZ) | host/increments/170-plz.md 3.5.17 |
| `/bin/as` (sasov, dsasov.c) | the errors 1 to 5 of the loader are those of the data file (/lib/as2d, /lib/asz2d: missing, short, another format), but the message names the code file (`Overlay file: /lib/as2`, `File not found`) | kept; `-DSHIPPED`: the data file for the errors 1 to 5, the code file for 6 (its execve); the ovl_ cases of the data file compare with the original's result fixed | host/increments/170-plz.md 3.5.16 |
| `/bin/as` (getmem, sstpage.s) | getmem tests `cp r5,#%F000; jr c,gm1` the wrong way round: while curtop + %2000 lies below %F000 it gives the whole rest up to %F000 at the first call, so the stack keeps only the 4 KB above %F000 and IF .. CASE nested 20 deep or the long tokens of err_longtok end in "Memory fault" (status 139, no listing, no object) | kept; `-DSHIPPED` (the .s files go through /lib/cpp -P into build/, which leaves them unchanged without it): `jr nc`, blocks of %2000 while they end below %F000 (achunk, cpu.p, asks again for each); nest.txt (mknest.py: the original itself with that one jump turned, in a layer) holds the 16 cases, with `fixed: file PATH '' 'NEW'` for the listing and the object the original never writes (host/recon/corpusrun.py) | host/increments/170-plz.md 3.5.15 |
| `/bin/as` (ifstmt, ifdo.p) | `IF reg` (a register or memory operand) whose first line is no CASE (`IF rr4`, then `ret`): lelse and lend are still 0, the jumps go to no label, and pass 2 takes the address from unset memory (err_select_02: 001F in the original, 0013 in the shipped build before the fix) and gives error 50 | kept; `-DSHIPPED`: the labels made as for a CASE (the jump goes to the end of the IF, no error 50); err_select_02 and _z compare with the original's result fixed | host/increments/170-plz.md 3.5.14 |
| `/bin/as` (ldiv, lmod, longmath.p) | plzcg compiles the LONG division for a divisor of 2^31 or more as a compare whose jump for a < b lands in the middle of `addl rr8,#1`: a / b is a there, not 0, and a MOD b is right only by chance | kept; `-DSHIPPED`: a compare of its own for a divisor with the high bit (the quotient 1 or 0, the rest a - b or a); a / 0 = a and a MOD 0 = 0 kept (DIVL by 0 leaves the registers: a defined value, no error) | host/increments/170-plz.md 3.5.13 |
| `/bin/as` (lshr, lshl, longmath.p; execop, expr.p) | a shift by 0 in pass 1 gives 0 (lshr does not write its result, execop has cleared it); a shift runs bit by bit as often as its count says (%FFFFFFFF: hours); a count of 31 meets the wrong division of 3.5.13; SHR by 32 or more leaves x unchanged, SHL gives 0 | kept; `-DSHIPPED`: logical over 32 bits, x for a count of 0, 0 for a count of 32 or more (and %80000000), at most 31 steps; shift.txt (mkshift.py: the fixed: lines from the original and a model) and expr_prec_* (a comparison as the count: TRUE is a count of 32 or more) compare with the original's result fixed | host/increments/170-plz.md 3.5.12 |
| `/bin/as` (error, cmdline.p) | the word of a command line error is copied by getword into cbuf (68 bytes); a longer word stops at 69 and all 69 are written: the 69th byte lies behind cbuf (the CR of the next message), so the message ends with an empty line more before "Assembler abort" | kept; `-DSHIPPED`: 68 bytes at most; the cases opt_longoption, opt_longsource, opt_option69 compare with the original's result fixed (opt_option68 the same in both). The cut of the command line at 100 characters (pmain) is a limit of its buffer: kept, the owner's decision | host/increments/170-plz.md 3.5.11 |
| `/bin/as`, `/lib/as2`, `/lib/asz2` (PUTSEQ, plzio.p) | PUTSEQ writes through a buffer of 256 bytes but does not advance in its source: a record of more than 256 bytes repeats its first 256 | kept; `-DSHIPPED`: a local pointer (type PBY) advanced by each block (plz takes neither a PBY for the ^BYTE parameter nor an assignment to it: error 160, 156); no case: nothing writes such a record (the listing cuts its lines at 133 characters, checked with -p and a line of 400; the other calls write short messages) | host/increments/170-plz.md 3.5.10 |
| `/bin/as` (secstmt, direct.p) | `$SECTION` with a number: curid is 0, symaddr(0) is NIL, and the new section is written there, at address 0 of the data, over ovfiles of dsasov.c: no error, the loader fails ("Overlay file: ", "I-space overlay error", status 99), with -z an object with other values | kept; `-DSHIPPED`: error 99 (as `$SECTION` with a name that is no section) and return: errors 99 and 91 (checked by hand); no case: the original's result depends on the layout and writes no files, nothing a fixed: line can describe (compare/as/corpus.py, "Not in the corpus") | host/increments/170-plz.md 3.5.9 |
| `/lib/as2`, `/lib/asz2` (getsourcechar, listio.p) | the read error of the source calls diskeror with two arguments where it takes three (the EXTERNAL of listio.p has two): the code of the fatal error is what rl6 holds (read from the code) | kept; `-DSHIPPED`: the code 2, as readfile (files.p) gives for a read; no case (no input makes a read of the source fail; the read and write errors are not in the corpus, owner 2026-12-14) | host/increments/170-plz.md 3.5.8 |
| `/lib/as2`, `/lib/asz2` (p4ca2, ofile.p) | for a short segmented address (%3D) of a word value (kind %34 %38) the select tests the kind where its neighbours test the part (bc): %4A %49 %FF never match, only ofilerr(%12) remains (read from the code) | kept; `-DSHIPPED`: the select by bc; no input of the corpus reaches the branch (SEG and OFFSET in the short form fail before it with error 92, `|5|` and `#|5|` take other branches; searched 2026-12-14), so no case changes | host/increments/170-plz.md 3.5.7 |
| `/lib/as2`, `/lib/asz2` (listdecword, listio.p) | the digits of a statement number go into a buffer of 4 bytes from index 3 down; i is a BYTE, so `i < 0` never ends the loop: from 10000 on a fifth digit is written outside the buffer (into padding: no effect seen; the listing shows the last four digits) | kept; `-DSHIPPED`: the loop ends at index 0 (the same four digits, nothing written outside); limit_bigmodule and limit_bigmodule_l (10020 lines) are identical in both builds, no fixed: line | host/increments/170-plz.md 3.5.6 |
| `/lib/as2`, `/lib/asz2` (getoperand, getops.p) | SIZEOF of a label or procedure (the postfix %CA of a symbol that has no size) gives error 101 and leaves the index of the symbol on the stack as the value (0836, 083B in err_sizeof_label) | kept; `-DSHIPPED`: the value 0 with the error; err_sizeof_label and _z compare with the original's result fixed | host/increments/170-plz.md 3.5.5 |
| `/bin/as` (field, recur.p; p5398, ofile.p) | field returns an unset frame word after its error %66 (102): the operand `rec.` or `rec.zz` gets it as its offset (under corpusrun FE90, with -z FE8A: it depends on the stack, so on the environment); p5398 lists the error word of a long operand after an error of p4ca2 or operror with an unset mark (nothing written) | kept; `-DSHIPPED`: field returns 0 there (the address of the record), p5398 sets the mark %36 (a blank) first; the cases err_paren, err_paren_07, _08 (FIELD_FIX, the -z variants ZFIXED of asgen.py) and expr_seg_ns, expr_seg_ss, expr_segshort_ss (P5398_FIX) compare with the original's result fixed | host/increments/170-plz.md 3.5.4 |
| `/bin/as` (gettok, scanner.p) | the scanner indexes cls (128 entries) by any byte of the source: a byte of %80 or more takes its class from the data behind it (ops1, ops2, symclass, CASE tables); measured behind `ld r5,#1`: 97 of the 128 bytes give error 15 as \x01, 18 three errors, 4 two, 8 five, %EE no end | kept; `-DSHIPPED`: cls has 256 entries, class 0 (an invalid character, error 15) for %80..%FF; comments and strings keep such bytes (they do not use cls); the cases high_82, high_a7, high_a8 (compare/as/high.txt, written by mkhigh.py from the original's result with \x01 in place of the byte); %EE is no case (the original does not end) | host/increments/170-plz.md 3.5.3 |
| `/bin/as` (putb, putc2, ifile.p) | error %EC (236) of a full instruction buffer (opbuffer, 128 bytes) is never given: ifile.p declares noerror a WORD (pass1.p a BYTE), so the compare reads nostars behind it (`cp _noerror,#%00FF`) and never holds | kept; `-DSHIPPED`: noerror BYTE in ifile.p; the shipped build lists ERROR 236 before the 110 of pass 2 (an operand of about 40 terms); the cases err_longtok_04, src_longline2 compare with the original's result fixed (asgen.py ec_fixed) | host/increments/170-plz.md 3.5.2 |
| `/bin/as` (gettok, scanner.p) | a string whose escape is wrong at the end of the line (`'%` or `'a%` and the line end) loops without end (measured: no end in 120 s): escape returns TRUE with the line end in nxt_ch, the string loop reads a new character only when n = 0 and resets n only in its ELSE, so it takes the line end again and again (error %E6 every 127 characters) | kept; `-DSHIPPED`: n := 0 at the line end too, the string runs on to its quote or the end of the file (checked by hand: errors 12, 199, 90, 5); no corpus case (the original gives nothing to compare: compare/as/corpus.py, "Not in the corpus") | host/increments/170-plz.md 3.5.1 |
| `/usr/bin/uimage` (setsects) | the segment byte of the symbol _stkseg comes from the stack (putsym gets two ints for a long and a char) | kept; `-DSHIPPED`: `putsym(7, "_stkseg", (char)'`', 0L, (char)0)`, the cases `fixed: file a.out zero` | compare/uimage/tests.txt (sys-seg, sys-seg-data) |
| acctmerg /usr/lib/acct/acctmerg (`prtacct`) | one printf with seven doubles: the printf of the shipped cc and libc prints the sixth and seventh double wrong (the fifth again; the words behind it shifted), measured with a test program | kept; `make shipped`: two printf calls (four doubles, three doubles; the `%u %lu` of fmtv written out as the original prints it) | `compare/acctmerg` |
| wtmpfix /usr/lib/acct/wtmpfix (`main`) | the long offset passed to `err()` of ints prints a register | kept; `make shipped`: the message made by sprintf | `compare/wtmpfix` (fixed:) |
| upkeep (`readc`, `list`, `modify`, `finish`, `setup`) | the entries of .contents are read behind the break (`sbrk(n)`), their end is `sbrk(0)`, modify reserves 20 entries behind it with `sbrk`: the memory of malloc; with the malloc of the shipped libc the calloc of getline clears entries (an entry with an empty name and mode 0: the correct of -m made the current directory mode 0) | kept; `-DSHIPPED`: the entries malloc'ed with the room for 20, readc keeps their end (`endc`) | `compare/upkeep` modify-correct |
| spellprog /usr/lib/spell (`dict`, `main`) | the hash table (bss, 52 KB) leaves the stack about 3 KB below 64 KB; with the larger shipped libc only 1.4 KB, printf of -x runs the stack into the bss (Memory fault) | kept; `make shipped`: linked with `ld -i` (SPLIT, separate I and D), the code unchanged | `compare/spellprog` x-flag |
| libc `_doprnt` of the shipped `libc.a` (`src/lib/libc/common/stdio/doprnt.c`, not in the original codgen/scodgen; `printf` only passes the arguments on) | the sign of a negative decimal is printed at `fin:`, which every conversion reaches: `if (base == -10 && val.l < 0) { base = 10; val.l *= -1; putc('-'); str++; len--; }`. `base` and `val` are locals without an initial value and are set only by the number conversions; for `%s`, `%c` and the float formats they hold what an earlier call left on the stack. With radix -10 and a negative number there (from an earlier `%d`) the conversion prints a stray `-` and drops the first character (`r2` becomes `-2`, `flg` becomes `-lg`). Whether it shows depends on the earlier calls. The old `doprnt` (oldlibc 0_6.c) has the sign in the number branch only | the byte-identical libc keeps it; fixed under `-DSHIPPED` (doprnt.c: `base = 0` at the start of every conversion) in `make shipped` of `src/lib` (every library by the shipped cc, scc and ar), the libraries that `make shipped` of src/cmd links (checkall: `make shipinstall` into a layer over the guest's root, Z8K_OVERLAY). Not reproduced in the passes: codgen, scodgen, popt and spopt link the older `printf`/`doprnt` (oldlibc 0_5, cut from the original); with the unfixed shipped libc (2026-11-29) the corpora of codgen (560 of 644), scodgen (551 of 643) and popt (1956 of 1986) differed; popt measured the same defect (`%s%d` prints `-2` for `r2`); since 2026-11-14 also stage 1 of `src/Makefile` (`OLDPRINTF`: `printf/0_5.c` by cc, `doprnt/0_5.s`, and `ffltioc.o` of /lib/libc.a in front of libc.a for the dummy `_fegcvt`): with the shipped `_doprnt` the v1 codgen of stage 1 wrote `cpb _yyextra(-2),#0` for libl `reject.c` | "codgen runs"; the corpora: dosdir (second-file, several: `fixed:`) |
| doscopy `dosdir` | from the second listing of a call on, the first letter of the first entry is printed as `-` (`-1` for `F1`): the sign of libc `_doprnt` (the row above; measured 2026-11-29: the shipped build, its own sources unchanged, prints `F1` with the fixed libc). `bytefree` also opens a stdio stream on the device (`fdopen`) and never closes it (no effect seen) | kept; the shipped build links the fixed libc | `compare/dosdir` (second-file, several: `fixed:`) |
| mount (`main`, System III) | the listing (no argument) ends with `return;` without a value: the exit status is what r2 holds (186 in the corpus; the shipped build 132) | kept; `-DSHIPPED`: `exit(0)` | `compare/mount` (list, mount-list, read-only, device-slashes) |
| su (`main`, WEGA) | `su -` without TERM in the environment: `strcat(term, getenv("TERM"))` copies from the null pointer, i.e. the text at address 0 of the program (`h\v......1981 87wega3.2.` of crt0), into TERM= | kept; `-DSHIPPED`: TERM= stays empty | `compare/su` (root-dash-noterm: `fixed:`) |
| `/bin/who` (`who -g`) | a group that is not in /etc/group: `getgrgid(id)->gr_name` reads through the null pointer (the word at address 0, the start of crt0; the original prints an empty name) | kept; `-DSHIPPED`: an empty name | `compare/who` (group) |
| `/bin/chkout`, `/bin/chkin` | a user that is not in /etc/passwd: `getpwuid(...)->pw_name` reads through the null pointer (chkout `-e` "checked out by", chkin `&H`; the original gives an empty name, the word at address 0 is the start of its crt0) | kept; `-DSHIPPED`: an empty name (chkin.c: `$(NOOPT)` of sccs/Makefile carries -DSHIPPED) | `compare/chkout` (man-e-locked), `compare/chkin` |
| `/etc/dcheck` (`main`, `check`) | `-i` with NB (10) numbers: `ilist[NB] = 0` writes behind the array, and the scan `for (k=0; ilist[k] != 0; k++)` reads on behind it: in the original the word behind is `nerror`, so an inode of the list is reported more than once (`-i 1 .. 10`: 2/. three times, exit status 6) | kept; `-DSHIPPED`: `ilist[NB+1]` | `compare/dcheck` (option-i-max: `fixed:`) |
| `/etc/dump` (`putitime`) | the entry written into /etc/ddate is the stack buffer `idbuf`, filled with the name up to its NUL, the level and the date: the bytes behind the name (of 16) and the pad byte before the date are what the stack holds, or the entry read last (measured 2026-11-30: the shipped build, 8 bytes more code, gave other bytes there) | kept; `-DSHIPPED`: the entry is zeroed before it is filled | `compare/dump` (`fixed()` of corpus.py: /etc/ddate) |
| `/etc/setmnt` (`main`) | a line beyond NMOUNT (40) finds no free entry but is counted: the write at the end takes `setcount` entries from mtab, so every line beyond 40 writes 70 bytes of the bss behind the table into /etc/mnttab | kept; `-DSHIPPED`: at most NMOUNT entries written | `compare/setmnt` (forty-one: `fixed()`) |
| `/bin/bc` | a file that does not open (`bc nofile`): yyinit calls yyerror before `ss = sargv[1]`, so the message says `cannot open input file on line 1, (null)`; then it reads from the null stream (`-c`: exit status 1, through dc: nothing more; the shipped build read the bytes at address 0 as a FILE: `syntax error`) | kept; `-DSHIPPED`: exit(1) behind the message (the `(null)` stays) | `compare/bc` |
| `/bin/tar` (`putfile`) | the last data block of a file is written from a stack buffer filled only as far as the file goes: the rest of the block is leftover memory (it holds e.g. a piece of the working directory; the shipped build has other bytes there) | kept; `-DSHIPPED`: the rest of the block is 0 | `compare/tar` (`fixed()` of corpus.py: the archives; disks-write-read: `fixed: file d2 zero`) |
| `/bin/cas` (`opoff`) | `^O` of a constant calls `mknode1(3, (unsigned char)value)`: a word in r6 where mknode1 takes a long in rr4, so the node gets what rr4 holds: in /bin/cas the long argument of the last `mknode1`, which is the value of the constant (trace of `#^o 47`: rr4 = 0:0x2f); a build with another layout (the shipped scc and slibc) has other contents there and warns "Value too large" (cas corpus, jpr.c and ssymtab.c) | kept in src/cmd/cas (expr.c); not with `-DSHIPPED` (the shipped build passes the value, since 2026-11-14), not in old/cas (`OLD_CAS`: the assembler of the old compilers gives the offset, /bin/cas itself has `ld r2,#%0030` for `#^o 48`) nor host/cas | compare/cas/findings.json |
| `/bin/cc` (codgen) | a string constant as a condition (`if (p && "abc" && ...)`, the macro `eq` of ex.h) is taken for 0: an unconditional jump to the false label (cbranch looks at the value and the name of the constant, the label of a string is in neither) | kept in /bin/cc (codgen exact); v0 has `OLD_D88`; the shipped build of exrecover.c has strcmp alone (-DSHIPPED) | host/OLDCC.md D88 |
| `/bin/cc` (codgen) | `sp + (a - b)` with `a`, `b` two global arrays: the difference is folded to 0, the code stores `sp`: the optim of codgen takes x-x for 0 and treeeq compares an ICON without its name ; the compilers of 1982 and v1 compute it (ex_re.c dosub: `ld r2,#a; sub r2,#b; add r2,sp`) | kept in /bin/cc (codgen exact); v0 and v1 compute it with `OLD_D65` (host/OLDCC.md, D65); the shipped build of ex (-DSHIPPED) writes `sp - genbuf + linebuf`, which is not folded (without it `s/x/y/g` ends with "Line overflow in substitute", corpus case substitute) ; the same rule folds `a[i] - b[i]` of two global arrays at one index to 0 (eqn, neqn: every height 0; more regex.c): the shipped builds of these three put one array one element behind its start (-DSHIPPED), so that the addresses differ | compare/ex/findings.json dosub, compare/neqn/SYSIII.md |
| `/lib/scodgen` (shipped) | `a[i] = a[i+1] == -1 ? -1 : a[i+1] - 1;` behind the same form for another array: the branch that stores `-1` does not load the pointer of `a`, but the code behind the `?:` takes it from the register the other branch loaded it into, which still holds the array of the statement before; the `-1` goes into the wrong array (measured with `scc -S`, also without -O; sccvc (v0p) gives the right code) | the gopt of `make shipped`: `#ifdef SHIPPED` if/else in `dominators()` (src/cmd/cc/gopt/dom2.c) | host/OLDCC_LOG.md, 2026-11-22 (gopt) |
| `/lib/gopt` (`flow_graph`, flow2.c) | the operands of the BBLOCK quads (`s1`, `s2`) get no kind (`b2`): it is what the frame holds; `a.w4` is the head of the edge list later, and `eqopnd` compares only kind and number, so a kind 4 (a name) meets a name whose number is the edge index (`usefirst`, reg2.c: an extra RESTORE). The original never shows that on the gopt sources; the gopt of `make shipped` had kind 4 there (measured) | kept; `#ifdef SHIPPED` sets kind 0 (that the original has no kind 4 there: measured on its output, the value itself not) | host/OLDCC_LOG.md, 2026-11-22 (gopt) |
| `/lib/gopt` (`addpreheader`, lpinv2.c) | the operands `qa1`, `qa2` of the BBLOCK quad of a new preheader get no kind (`b2`), as in flow_graph (the row above): what the frame holds | kept; `-DSHIPPED` (src/cmd/cc/gopt and host/cc/gopt) sets kind 0: the host build read a leftover kind in `eqopnd` (`usefirst`, reg2.c; MemorySanitizer) and printed `T0` for libscreen/mvcursor.c once in a checkall | `compare/gopt` |
| libPW `repl` (`src/lib/libPW/repl.c`, System III; val, permiss of the SCCS library, admin, delta, rmchg, help, prs) | `trnslat(str, &old, &new, str)` takes the two char arguments as strings: behind each of them trnslat reads the frame up to a NUL byte, so every character found there in `str` is replaced too (val `-`: the shipped build had a `.` behind `old` and a newline behind `new`, `s.a` became two names) | kept; `-DSHIPPED`: the two characters in strings of their own with a NUL | `compare/val` stdin |
| libc `malloc` (`src/lib/libc/common/gen/malloc.c` 3.3 09/12/83, nonsegmented) | after its first growth (`grown`) it takes every later `sbrk` as the continuation of its arena (the top block is extended from alloct); when another user moved the break in between (libPW `xalloc` of xcreat: the temporary files of bdiff), the extended block covers that memory, xfree writes its free list into it and the search loop of malloc no longer comes back to `allocp` (bdiff `- file` ran until the timeout). The original bdiff links an older libc and is not concerned | kept; `-DSHIPPED`: a break that is not `alloct + 1` is taken as on the first growth (the gap a busy block) | `compare/bdiff` stdin |
| `/usr/bin/whois` (`modify`) | "%s: not a valid field" and "%s: ambiguous field name" are printed without their argument: the %s prints what r6 holds (in the original `@\264ga`) | kept; `-DSHIPPED`: the word typed, printed before it is freed | `compare/whois` modify-fields (fixed:) |
| `/usr/bin/troff` (`dilook`, n8.c) | the build of 07/82 (ccv0) indexes `t[maplow(a)-'a'][(j = maplow(b)-'a')/2]` right; the shipped cc loses the column index there (the `/lib/codgen` row of "Bugs and quirks"), so the shipped build read other bytes of the hyphenation tables (a case of the corpus hyphenates differently) | kept (ccv0 is right); `-DSHIPPED`: j, i and the element in three statements | `compare/troff` env |
| `/usr/bin/nroff` (the v_* registers, strs.hd) | `vlist[abs(HASH(PAIR('%',0),NN))]` (v_pn) is folded by the cc in long arithmetic: -37, abs 37, where findr computes 99 in unsigned, so `\n%` reads another register (page 0); the compiler of the original computed the constant at run time (the `/lib/cparse` row of "Bugs and quirks"; v1m `OLD_D82`) | the byte-identical build (ccv1m) computes it at run time as the original; `-DSHIPPED`: HASH with `&0177777L` and a cast to unsigned (tdef.hd) | `compare/nroff` options |
| `/usr/bin/nroff` (ptout1, n10.c; the cparse of 07/83) | the codes `"\000\033"` (ESC), `"\000\007"` (BEL), `"\000\013"` (VT, the COLON of lem) are cut at their first null byte by the compiler (v1m `OLD_D83`): each is the string `""`, so ptout1 writes nothing for them | kept (the compiler) | compare/nroff/findings.json ptout1 |
| `/usr/bin/nroff` (main, n1.c), `/usr/bin/troff` (n1.c, n2.c) | sjbuf has three words in nroff (the jmp_buf of System III) and nine in troff (the ret_buf of 07/82); setret stores nine (r7 .. r15): in nroff it overwrites ipl and offl in front of their first use | kept: `int sjbuf[3]` (nroff), `int sjbuf[9]` (troff); `-DSHIPPED`: ret_buf (nroff) | compare/nroff/SYSIII.md |
| `/usr/bin/awk` (`error`, lib.c) | the usage message (awk without arguments) comes before syminit: `*NR` reads the double at address 0 through the null pointer NR and prints " record number 3.496018e-310" | kept; `-DSHIPPED`: NR tested first | `compare/awk` usage (fixed:) |
| `/usr/bin/zmenu`, `/usr/bin/zmprint` | vheader (zmprint: pheader): `strncpy(ap, tm, 2)` leaves ap[2] unset before atou (ZMTIME=AMPM: the hour, -1 in the shipped build) | kept; under SHIPPED ap[2] = 0 | `src/cmd/zmenu/zmenu.c`, `zmprint.c`, cases ampm, variables |
| `/usr/lib/libcurses.a`, `slibcurses.a` (`_sprintw`) | a2 to a10 declared `char`: every argument after the first of printw and wprintw cut to a byte (the table above) | kept; under SHIPPED `char *` | `src/lib/libcurses/printw.c`; zmenu (the head lines) |
| `/usr/bin/vnews` (libcurses-v1: the cursor motion) | the output is no terminal, the old curses moves the cursor without cm: on the list it types the line "news" again where the shipped build (the 4.2BSD /usr/lib/libcurses.a) types blanks (measured: the cases right, moves) | kept (the old library); the shipped build links the libraries of WEGA | `compare/vnews/tests.txt` (fixed: of right, moves) |

## ar (reconstructed, byte-identical)

`src/cmd/ar.c` + `src/lib/libc/nonseg/crt/crt0-ar.s` (made from `crt0.s.in`) rebuild `/bin/ar` byte for byte (`make -C WEGA/host checkall`).

- Source is the System III/V7 ar, version string `@[$]ar.c 2.2 11/18/83 - 87wega3.2`;
  WEGA additions: `-l` (local temp files `vXXXXX`), `av0 = trim(argv[0])` in all
  messages, sticky bit `t` in the mode tables, `qcmd`/`cleanup` use `stats()`.
- Link: `ld -s -e start crt0-ar.o ar.o /lib/libc.a`, cc flags `-O`. `crt0-ar.s` is a
  crt0 variant (`jr` over a 22-byte version string, then the usual start-up);
  assemble with `cas -u`.
- Binary layout: crt0 (0x00-0x42), ar.o, then the libc members in archive order.
- Compiler behaviour learned while matching:
  - `register` locals are saved with `ld`/`ldm` below the frame; a plain unused
    `int` local adds one 2-byte frame slot (rcmd, notfound, longt each declare an
    unused `int u;` to reproduce the original frame size).
  - `if((a[i] = *cp) != 0) cp++;` compiles to `testb rl2`; the form
    `a[i] = *cp; if(*cp) cp++;` gives `testb @r14`.
  - `f(g())` keeps g's result in a frame temp.
  - Strings, tables and jump tables are emitted in function order.

## ranlib (work in progress) and emulator findings

- `/usr/bin/ranlib` (E707, text 7124): `ranlib.c 1.1 07/24/82`, a 4.1BSD ranlib
  adapted to s.out (24-byte `s_exec` header, 14-byte `s_nlist`, long names via
  `readsym`, `goodmagic`/`swab`/`longswap` for byte-swapped objects,
  `__.SYMDEF` entries of 12 bytes `{long cloc; char cname[8]}`, max 700 symbols,
  `ar rlb`/`ar rl` via `system`, `fixdate` sets the archive date +5 s).
  Layout: crt0 variant (as in ar, but no data string), `ranlib.o` = 0x42-0x53a
  (trim, main, nextel, stash, fnew, fixdate), then libc members.
- The libc members inside this binary come from an OLDER libc than the shipped
  `/lib/libc.a` (e.g. fseek has a 14-byte frame, shipped fseek.o 20 bytes). They
  are now linked from the old modules in `src/lib/oldlibc` and the libc part is
  identical (see "Start-up files (crt0) and the libc part as building blocks");
  `ranlib.o` itself can only be compared instruction-wise.
- The original ranlib.o was compiled with different optimizer behaviour than
  `cc -O` of the shipped compiler: `register` variables of leaf functions sit in
  scratch registers (r1, r3), parameters are not spilled and the frame keeps the
  slots. Not reproduced yet (tried -O, -Ol, -Or and register/auto variants).
  The "unused local" slots seen in ar (rcmd, notfound, longt) are probably the same effect.
- Oracle: segmented binaries (`/lib/gopt`, `sld`, ...) put the stack in segment
  0x3F unless header flag SF_7FSTK (0x20) is set; z8k-emu used 0x7F always, so
  `gopt` silently produced no output. Fixed; `cc -Ol/-Or` now run. gopt reports
  "coloring failed" for one function of ranlib.c (line 188) and falls back.
- z8k-emu debugging aids: `Z8K_EXEC_TRACE=1` prints every exec,
  `Z8K_SC_TRACE=FILE` logs system calls to a host file (guest may close fd 2).
  `Z8K_TMPLOG=FILE` appends one line per event of every emulator process (start, exec, fork, exit with its status,
  getpid with the pid the guest sees, creat and unlink of every file, open/link below the guest /tmp); `host/tools/tmpclash.py FILE` finds two process trees
  using the same /tmp file or getting the same guest pid while both live. checkall sets it ($T/tmplog.log) and prints
  the result at the end.
- z8k-emu, the guest pid (found 2026-11-15, fixed): the guest sees a pid as a 16-bit int, and the emulator handed it the
  host pid, cut to 16 bits. A host pid that is a multiple of 65536 (pid_max 4194304) gave the parent of a fork the child
  pid 0: the libc `fork` returns the child's pid to the parent, so the parent took itself for the child. Seen in the
  tmplog of checkall (cchain corpus, case dosfat.c -O: `fork child 196608 guest 0`): the original cc ran popt itself in
  place of mv and cas, ended with popt's status 0 and no message, the object was not written. The same explains the
  occasional "cannot open" of an object in the parallel builds (2026-11-10, `make oldroot`, `ld: match3.o: cannot open`
  after a compile of match3.c without a message, no clash in /tmp). Also: a pid above 32767 was negative for the guest
  (`cc.-8.s`; `fork() < 0` would read as a failure), and kill passed the cut value to the host (another host process
  with that pid could get the signal). Now (`proc.c` gpid, hostpid): the guest pid is `(hostpid - 1) % 32767 + 1`
  (1 .. 32767, pids up to 32767 unchanged) for getpid, the result of fork, of wait and the parent pid of a child; kill
  maps it back to the host pid of the process itself, a child, the parent or another z8k-emu of the same session
  (`/proc`: candidates g + k*32767). Processes alive at the same time have near pids, so the mapping gives them
  different guest pids as before (tmpclash).
- `WEGA/src/lib/libc/nonseg/csu/crt0.s` (PLZ/ASM, Rev 3.2 09/12/83) matches the shipped
  `/lib/crt0.o` (42 bytes text, data `.word 0`). The ar/ranlib binaries use a
  later crt0 variant (version string in the text; ar also has the SCCS stamp in the data,
  ranlib not), made from `src/lib/libc/nonseg/crt/crt0.s.in` (see "Start-up files").

### sld: limits of the old compiler for the work file (2026-10-28)

- Only the first 8 characters of an identifier count; an external name is `_` + 7 characters in the object. Identifiers equal in
  the first 8 characters are one symbol. `compare/sld/check_names.py` lists such groups (renamed for that:
  `table16_index` -> `index16`, `report_limit` -> `limit_msg`; `saved_av`/`saved_argc` are locals and differ at the 8th character).
- The symbol table of scc is small: a file with more than about 560 global names stops with "Symbol table out of space".
  `sld.c` has about 310 file-scope names and 620 identifiers in total.
- Near the limit the compiler loses the name of a function now and then: the assembler text then has an empty label
  (`/*~~:*/`, `_::`), and with two such functions the assembler stops with "Symbol redefined". It depends on the exact names
  (`ld_innum` and `scan_options` triggered it together; `ld_inum` does not). `accept.py` now checks the whole file for empty
  labels (`scc -S`). A rename can trigger it again.
- Which function loses its name is chaotic, not a length budget (measured 2026-10-28: renaming one identifier to a shorter one
  can trigger it, renaming three together does not). The cure is the split: sld.c is cut into the C files of the program
  (`src/cmd/sld/{copyname,dump,ext,ld,ldm,printname,swap,symbols}.c` and `ld.h`) and every file is compiled alone; none of them loses a
  name (checked with the real libc names, 512 identifiers in all). The temporary alias of the libc names to `f<address>`
  (`fncheck.alias_text`, `LDALIAS=1`) is off since then.
- Split of 2026-10-28: `tools/split_sld.py` (one-off) cut the 90 blocks of sld.c into the files of `tools/module_ranges.txt` (functions in
  address order). `ld.h` holds the structs, the function declarations (types from the definitions) and the variables as extern;
  `ext.c` defines all variables (`DEFINE_VARS`). With the variables defined in `ext.c` and extern elsewhere the audit
  (`strict_audit.py`) of all functions stays the same except two single jumps (`load2` one `jr` fewer in the difference, `resv_seg` one
  `jp` instead of `jr` in the switch): the choice between `jr` and `jp` depends on whether a variable is defined in the same file.
  The real owner of each variable (bss band of its C file) can be found with this effect; open.

### sld: printf core 0x7c26 and the stream macro (2026-10-28)

- The printf core of sld (`0x7c26`, int result) and its callers: `0x79ca` (printf: stream `str194e`, four doubles), `0x7a5e` (fprintf:
  stream as first argument, two word arguments, four doubles) and `0x7ae2` (sprintf: builds a local stream `{ptr, cnt = 0x7fff,
  base, flag = 0x42}` at flag offset 10, calls the core, stores the end byte). All three keep the stream in `pE90E4` and the
  result in `bE90E2`. The core returns -1 if `pE90E4` is set and its flag byte (offset 10) has bit 0x20, else the count `nout`.
- The stream writes of the original are the stdio macro `putc`: `--p->cnt < 0 ? f880e(c, p) : (int)(*p->ptr++ = c)` with
  `struct sio { unsigned char *ptr; int cnt; char *base; char flag; }` (cnt at +4, flag at +10), written as an expression
  statement. With that form the compiler produces the original sequence (slow path first, `inc` of the low pointer word, the
  zero-extended result `subb rh2,rh2`). `if`/`else` forms do not (earlier drafts assumed a `ptr - 1` store quirk: not real).
  The string output of the core is `putc(*s++, p)` with the pointer in a frame slot.
- Argument pointers are `char *` (`ap`, `dp`, `sptr`, `wptr`): `wptr += 2` is `inc low word`; a long parameter cast to a
  pointer is read from its spill slot instead (D4).
- `fncheck.py` compared frame offsets as `ADDR` until 2026-10-28; a wrong frame field was invisible. It now keeps `(r15)`
  displacements and local addresses (`#%7Fxxxxxx`, stack segment mapped to 0); `STRICT=0` restores the old behaviour and
  `SCCFLAGS` sets the compiler flags (default `-O`; without `-O` the code is not that of the original).
- Layout rules measured with `scc -O -S` (scratch `tmp/layout`): if/else keeps the source order; loops are rotated (D7).

### sld: names of the libc functions called by the own code (2026-10-28)

`compare/sld/libc_names.txt` maps the 34 call targets above 0x8680 to the members of slibc.a: `exit` 0x8a50 (= cuexit.o:
`__cleanup`, then `sc #1`; `__callex` calls it), `atoi`, `_cnvt`, `_length`, `malloc`/`free`/`realloc`/`calloc`, `mktemp`,
`strchr`/`strrchr`/`rindex`, `swab`, `strcat`, `strncmp`, `strcpy`, `swap`, `tolower` and the system call stubs (`access`
`chmod` `close` `creat` `fstat` `link` `lseek` `open` `read` `signal` `unlink` `write`; the number after `sc` fits the call).
Evidence: the sizes of the slibc.a members fill the address gaps exactly (isatty 38, mktemp 134, stty 48, strchr 50, strrchr 54,
swab 72, rindex 54, strcat 60, strncmp 84, strcpy 50, swap 190, tolower 38), the offsets inside malloc.o (`free` +902,
`realloc` +958, `calloc` +1232) and flsbuf.o (`_fflush` +278, `__cleanup` +384) land on the called addresses, and the argument
lists fit (the printf core calls 0x8684 with the double: `__fegcvt`; `doscan` calls 0x8686: `__inflt`).
Findings (2026-10-28, `host/recon/libc.py cut -s`): (1) `strcmp` is not in sld (0x943c is `strcpy`), `rindex` is a second copy
of `strrchr` (0x9376). (2) The code of ALL 41 libc objects of sld (0x8682..0x9730) equals the member of `/lib/slibc.a` with the
relocated words masked: they are the shipped objects, not an older revision. (3) `ffltioc` (3 stubs of 2 bytes: `__fltuse`,
`__fegcvt`, `__inflt`) lies at 0x8682..0x8688, not at 0x8680: the `ret` at 0x8680 ends the own code (function 0x85f8), `sld_own.s`
is 0x56..0x8682; `__fegcvt` = 0x8684 (printf), `__inflt` = 0x8686 (scanf). `ungetc.o` starts at 0x8688. (4) The earlier module
split (filbuf, flsbuf, cnvt, decimal, stty, swab, swap, signal, stubs) had wrong boundaries and placeholder labels; the
directories `src/lib/oldslibc/<object>/0_1.s` followed the objects (now only printf and doprnt are kept: README.md there). The code of the link is right: `make link`
in `src/cmd/sld` gives a code segment that differs from /bin/sld in 78 bytes, all data addresses (the data of sld is not cut).

### sld: layout of data and bss (2026-10-28)

`make link` in `src/cmd/sld` now gives the data (7090) and bss (31054 + 63488) of `/bin/sld` and every variable at its original address. Facts
found on the way: (1) sld allocates the commons (`.comm`, undefined symbols with a size) in the order of its global symbol table, i.e. in the
order of the first mention in the objects in link order, and fills the segment of the commons from the LAST segment of the chain
on: the original has the variables of segment 2 first in its order, then those of segment 1 (p2tab ... libpath, then the `__sobuf`/`__sibuf`
of libc). Our definitions therefore stand in `copyname.c` (the first object) in this order; in `ext.c` the references of `dump.o` would come first.
`tools/order_vars.py` sorts the list (lowest referenced address of a variable from `var_addr.txt`; spare variables fill the gaps that no
function uses). (2) The old compiler does not share equal string literals, and the pool of a function follows the order of the
source: the original of getfile has one "" for three uses and "", "/usr", "/z/bin" before "/lib/slib"; the rebuild writes them as static
char arrays in front of the function (same code: the address constant of an array), see the comment in ld.c. (3) The data of the libc objects lies in
link order, `data.o` (`__iob`) behind the data of filbuf and `ctype_.o` behind malloc (measured: `&_iob[1]` = 0x194e is used by printf);
printf and doprnt of the older revision need their data (strings, the 22 conversion letters, 36 jump table longs) as `.data` with labels, the
absolute addresses of the cut tool are no use when the layout shifts. (4) `bE466`/`bE467` are the two bytes of one 2-byte variable, `pname` has a
second word at 0xe4d8; an array size of the original is the distance of the addresses (cmdargv 8000 bytes, cmdbuf 10000).

### sld: what fixed the findings functions (2026-10-28)

Rules found while bringing the "findings" functions of sld to the exact code (strict_audit.py, 57 of 90 equal, 33 left). Each came from
reading the original code with `tools/odis.py NAME`:

- **Argument registers.** The first argument is in rr6 (|4| in the spill), the second in rr4 (|0|), a word argument after them in r5/r3. A
  wrong parameter order or type (`long` for `int`) shows as spilled offsets that differ (cvt_fsym, lookloc, seg_pad, eq, mput).
  The callers show the order (mput(stream, data, n); warn_sym_redef(p, a) with p null-checked).
- **Register variables.** The old compiler gives register variables from r13 downwards in the order of declaration, the pair of a pointer
  takes two registers, a `register` parameter comes first (rr12). `ldm` saves exactly the used ones. A copy `ldl rr12,rr6` of a spilled
  parameter means a local `register char *p; p = a;`; no spill of an argument means the parameter itself is `register`
  (put_int_buf, next_entry). A register that is incremented (`inc r13,#1` on a pointer in rr12) is the pointer, not a counter
  (warn_sym_redef, trunc_name). Unused local arrays give the frame bytes that the original has more (load2, load2arg, lookloc: `spare`).
- **Loops.** The original loop of `while`/`for` tests at the bottom (`jr test; body; test: ...; jr cc,body`). Our compiler writes
  `while` with the test on top (`jr ncc,end; body; jr top`), which is also what some original loops have (next_entry:
  `p += 16; while (e > p) p += 16;`). Bottom tests are written with goto (`goto test; body: ...; test: if (c) goto body;`)
  (get_block, chk_ranlib, cp8c, unpack_run, load2arg).
- **Expressions.** `switch (ep[4])` with the case values 0x20.. instead of `switch (ep[4] - 0x20)` gives `ld r2,r3; sub r2,#0x20`
  (middle). `if ((p[4] & 0x80) != 0)` gives `and; test`, `if (p[4] & 0x80)` gives `bit` (chk_ranlib). `if ((ch = *s) & 0x80)` avoids a copy
  (unpack_run). `x = n; x >>= 1;` gives `ld r9,r5; sra r9,#1` (mget). `return *(*(int **)(q + 6))++;` keeps the old value in a local (get);
  `if (--*(int *)(q + 4) < 0)` is the pre-decrement test (get). `!c & 0x20` (precedence bug of the original) gives `ldk 1/0; bit` (warn_sym_redef).
  `flag ? "a" : "b"` as argument gives one call (tcreat). A function without a `return` at the end leaves r2 as it is (put_pad).
  `reslist[x].d` (8-byte rows) instead of `*(int *)(tabF338 + x * 8)` (alloc_resv, resv_seg). The offset of a field in a stack struct is
  `(char *)&h.f - (char *)&h` (patch_hdr); a 14-byte record built on the stack is a struct (put_sym).
- **Stack records.** A stack array accessed with constant offsets in the original (`|C|(r15)`) is a struct of words/bytes in the source,
  not `char tmp[16]` with casts (load2seg: `struct { int tw0 ... tw7; } tmp`; put_sym, read_entry_hdr: the 14-byte symbol record).
- **Stream pick-up (load2td).** The relocation loop is the inlined `get` of Plexus `load2td` (private reference): `if (--size <= 0) { if (size < 0)
  break; size++; w = get(s); } else if (--nibuf < 0) { nibuf++; size++; w = get(s); } else w = *ptr++;` for the text stream (text,
  size +10, nibuf +4, ptr +6) and the relocation stream (reloc; "Relocation error" when size < 0). `for (;;)` with the break at the top is
  turned around by our compiler (test moved to the bottom); a `top:` label with `goto end` keeps the original order. `(w13 & 8) ? w13 :
  (w13 >> 4)) & 7` is part of the external-symbol arithmetic as well; `cursym.sseg << 8` (no mask), `if ((w12 = ...) & 0xff00)` and
  `if (!(a & b & c))` give the `and` forms of the original.
- **Open layout (lay_out 0x4a16, ins_block 0x5a2c).** The original places the later arms of the section selection (`i = a / b / c`, `l1 = s2 / s3 / s4`)
  behind the then-arm of the delta statement that follows (the selection arms share one store, popt tail merge, and jump back with
  `jr 0x5002`), and the bodies of the cases 3 and 4 of the first `switch (kind)` of ins_block behind the dispatch of the second switch
  (all three bodies end in the shared `ld |4|,r2`, `jr 0x5a96`). Our compiler writes the arms and bodies in source order, so 66
  (lay_out) and 82 (ins_block) instructions stay different; case permutations in the source did not help (94 -> 82). Not solved.
- **Call with a register copy.** `r = p; ... getfile(r)` (the copy, not the parameter) gives the call without the extra `ldl rr4,rr6`
  (load1arg, load2arg). `for (n = 1; load_header(n); n = ((archdr.asize + 27) >> 1) + n) ;` per case reproduces the shared `n =` head of the
  loop (load1arg). The 24-byte header in readhdr is a struct (mixed int/long fields), its record buffer 8198 bytes; `secflg[g][k]`-style
  indexing with a variable row is `(tab42b4 + g * 5)[k]`.
- **Cold blocks and the library call (main, endload).** The original puts the call for a non-option argument (`load1arg(s)`,
  `load2arg(a)`) at the end of the loop body in front of the increment (`if (s[0] != '-') goto lib; ... lib: call; next: i++`), not in an
  `if` block at the top; with that the loop head and the dispatch lie right behind the entry jump. The case bodies of a switch with shared tails
  lie in the order of the code of the original (endload: f, b/t falling into the shared `k++; av++`, `default: j++; goto scan`, N, l, M, R);
  the jump table sends several characters to one body. `saved_av++; av = saved_av;` is the `inc |10|,#4` of the restore.
- **Moved error blocks (scan_m_opt).** popt moves an error block (call of error) into the gap behind an earlier `break` and shares the common
  tail with the other error calls (`ldl rr2,s; call error`); a goto stub in the source reproduces the code (49 -> 7 differences)
  but puts the string into the pool in the wrong place, so it is not used.
- **Case order.** The cases of a switch lie in the code in the order of the source (resv_seg: 'r', 's', 'M').
- Remaining differences are the old compiler's own: the optimizer moves non-register locals into scratch registers (split_seg: `e` stays in
  rr2 in the original; ours keeps it on the stack), `and r2,#0xFFFE` becomes `res r2,#0` in the original (load2), `jr cc,a; jr b` is
  merged by ours (cp8c).

### sld: corpus test of the rebuilt sld

`host/tools/corpus.sh sld` links the test objects of `compare/ld/test` with the rebuilt sld and with the original `/bin/sld`
under z8k-emu (the segmented command lines of `compare/sld/fixtures.py`: options, areas, `-r` chains, the objects big1..big8 with
many segments, the kernel link of `make.wega`, random lines) and compares the output file, stdout/stderr and the exit
status: 91 of 91 identical (2026-11-07). Errors of the reconstruction found on the way, which a comparison of instruction
forms with masked addresses does not show:
(1) `dseek`: `*(int **)(obj + 6) = cur->buf + (lo << 1)` scaled the offset (pointer arithmetic on `int *`): "Invalid segment attributes";
(2) `map_sym`: `i = fblk + 0x0470` is the VARIABLE `cursym.sseg` (`add r7,<<2>>%0470`, memory operand), not the constant: "Multiply defined" for every symbol;
(3) `dseek`: `lseek(fd, (v & 0xff00) << 1, 0)` cleared the high word of the long, the original masks only the low word (`v & 0xffffff00L`);
(4) `ldrsym`: the values of `_etext/_edata/_end` are `(unsigned)` sums (zero extension), an `int` sum gave 0xffff in the segment word
(2026-10-28); found at byte identity (2026-11-07), by jump targets and the order of the strings:
(5) `place_sec`: the settings of `areas[0..2].kind`, `areas[0].tsize` and `placekd` belong inside `if (secflg[k][0])`;
(6) `load2td`: the external case 1 has no `w11 = w13`;
(7) `read_words`: `p > libname` gives "Command file arguments too long", `idx > 2000` "Too many command file arguments" (they were swapped);
(8) `scan_m_opt`: after `strrchr(p, '/')` the original takes the leaf name without the slash (`q++; p = q`), the source had a spare `cnt++`.
Method for such errors: run both programs with `z8k-emu -t`, extract the calls (opcode `call`/`calr`, the next trace line is the
callee), map the addresses to function names and compare the sequences with their arguments; the first divergence names the
function. A memory operand `ADDR` against an immediate `#ADDR` is a real difference of the source, not a register choice.

### sld: the structs (2026-10-28)

The raw offsets of the sources are replaced by structs (`src/cmd/sld/ld.h`); the code is unchanged (`strict_audit.py` 58 of 90 exact, data equal, corpus
test identical). Names come from the debug strings of the original (`dump.c`: segno, s_coff, s_doff, s_boff, s_code, s_data, s_bss, atr, torig, dorig,
borig, ctrel, cdrel, cbrel, ncoff, ndoff, nboff, ncode, ndata, nbss, xtnext, datnext, bssnext, txtptr, datptr, bssptr, res) and from Plexus
`ld.z8000.c` (page, stream, buf, symbol, local, archdr, filhdr, fpage); the old cc keeps members of different structs with equal name, offset and type
(`s_code` is in p1seg, p2seg and fseg; `bno`, `nibuf` in page and stream).

| struct | size | what | variables |
|---|---|---|---|
| page | 518 | input buffer page (Plexus page) | `page[2]` (was b0004, b020a) |
| pghdr | 4 | dummy page (Plexus fpage) | `fpage` (was bE410, bE412) |
| stream | 16 | input stream (sres, bno, nibuf, ptr, size, pno) | `text` (was bE414, bE420), `reloc` (was bE424, bE430) |
| buf | 520 | output buffer (Plexus buf) | toutb, tmpoutb, doutb, troutb, droutb, routb, soutb |
| archdr | 26 | archive member header (the times and the size are longs) | `archdr` (was bE438, bE446, bE44A, bE44E) |
| filhdr | 24 | header of the object being read / of the output | `filhdr` (was bE452..bE468) |
| objhdr | 24 | the header as it is read from a file | tmp of readhdr, init_entry |
| symbol | 16 | symbol table entry; `cursym` is the current symbol (svalue, stype, sxtra, sseg, sname[8]) | `symtab` (was gE47E), `cursym` (was bE46A, bE46E, bE470, bE472) |
| fsym | 12 | symbol of a nonsegmented file (Plexus symbol) | `fsym` (was bE15CC, bE15D4, bE15D6) |
| ssym | 14 | symbol of a segmented file | locals of read_entry_hdr, put_sym |
| local | 6 | local symbol table (locindex, locsymbol) | local[4081] |
| rlent | 12 | entry of the ranlib table of contents (roff, rname[8]) | rltab |
| p1seg | 54 | pass one segment table entry | get_block, blktab |
| p2seg | 32 | pass two segment table entry (list nxt/prv) | p2tab[256], p2head, p2tail, dsplseg, bsplseg |
| fseg | 16 | segment table entry of an object file (first 16 bytes of a p1seg) | rec of readhdr |
| reslist | 8 | per segment number: txtptr, datptr, bssptr, res | reslist[128] |
| mlist | 12 | entry of the -M file list (mtext, mdata, mbss, mnext, mname) | mlist[50] |
| areas | 8 | areas of a section in place_sec (kind, tstart, tsize, tend) | areas[5] |

The special symbols p_etext (_etext), p_edata (_edata), p_end (_end), p_stkseg (_stkseg), entrypt (entry) and lastsym (last symbol entered) are `struct symbol *`.
The hash table hshtab holds 4092 `struct symbol *`, symhash the slots of the entries in use. The 6 bytes in front of `page` are the commons `_rc` (printf) and `__pfile` (doprnt) of the libc; the bytes
of the old `spare` variables are not explained.

### sld: names of the functions (2026-10-28)

All 27 functions that were named by their address got a name; Plexus `ld.z8000.c` names where the function is the same (load2td, copy, mput, readhdr,
ldrsym, mkfsym, slookup, enter, symreloc), otherwise own names. External names are significant for 7 characters (the symbol is `_name` in 8), so `check_names.py` must
show no two own functions with equal first 7 characters (put_sym / put_all, slookup / pslookup, symtab_alloc / resize_symtab).

| old | new | role |
|---|---|---|
| f0178 | trunc_name | name of a symbol longer than 8 characters: warning "symbol name truncated", then unpack_run |
| f1560 | ranlib_scan | one pass over the ranlib table of contents: load the members that define undefined symbols |
| f1f96 | split_seg | split a pass two segment (data or bss part into a new segment) |
| f2624 | load2seg | load2 of the segments of one object file: the loop over its segment table entries |
| f27d8 | load2td | text and data with relocation words of a segment (Plexus load2td) |
| f2d4c | patch_hdr | reopen the output, write the symbol count into the header |
| f2dde | copy | copy a temporary file into the output (Plexus copy) |
| f2f04 | mput | write a block of words to an output buffer (Plexus mput) |
| f3516 | readhdr | read the header and the segment table of an object file (Plexus readhdr) |
| f410c | mlist_add | enter a file into the -M list |
| f42f8 | resv_seg | mark a segment number as reserved (-Mx, -R, -z) |
| f4968 | alloc_resv | pass two segment for a reserved segment number |
| f60f0 | seg_pad | pad the output behind the blocks of a segment |
| f6134 | copy_segs | flush the temporary files and copy all blocks of all segments |
| f64d0 | put_pad | write n padding bytes |
| f6800 | cvt_fsym | file symbol (nonsegmented) -> cursym |
| f68a2 | ldrsym | define _etext/_edata/_end/_stkseg (Plexus ldrsym) |
| f6a08 | mkfsym | file name symbol (Plexus mkfsym) |
| f6b5a / f6b84 | slookup / pslookup | find a symbol by name (packed from a string / from a packed name) |
| f6bae | enter | enter a symbol into the table (Plexus enter) |
| f6c6a | map_sym | map cursym of a file to the output segment and offset |
| f6da8 | symreloc | add the relocation of the current file by type (Plexus symreloc) |
| f6e1a / f6efe | put_sym / put_all | write one symbol / all symbols to the output |
| f6f46 | chk_ranlib | warn about symbols of the ranlib table that are already defined |
| f702a | resize_symtab | realloc of the symbol table (-As) |

### sld: names of the global variables (2026-10-28)

The addresses of the original are in `tools/var_addr.txt`. Names follow Plexus/V7 `ld` where the variable is the same (symtab, hshtab, symhash, symindex, lastsym, local, libp, liblist, entrypt, p_etext, p_edata, p_end, tfname, premeof, delarg, infil, filname, flags xflag Xflag Sflag rflag arflag sflag dflag iflag Oflag wflag zflag); strings of the original give toutb/tmpoutb/doutb/troutb/droutb. Own names otherwise (WEGA additions: -M lists, segment tables, pass two segments, split segments).

| old | new |
|---|---|
| g0474 | stksegn |
| g0476 | cmpmode |
| bE478 | mlhead |
| g047a | mlcnt |
| bE47C | tcum |
| bE480 | dcum |
| g0486 | libp |
| bE048A | aoutnam |
| p0494 | ofilename |
| g049e | tfname |
| ptrs04ac | secnam |
| g04ce | symdef |
| g04d8 | premeof |
| g04e6 | nundef |
| g04e8 | delarg |
| g04ea | nlflag |
| bE4EC | maxblk |
| g04ee | nsym |
| bE4F0 | nwsym |
| bE0F8E | np2new |
| bE1532 | pnflag |
| bE15DA | rlsize |
| bE190DE | rlbuf |
| bE3B8 | nblks |
| g03ba | blktab |
| tab1c02 | p2tab |
| bE3C02 | fblk |
| bE3C04 | np2seg |
| pE3C0A | lastt |
| pE3C06 | lastd |
| pE3C0E | lastb |
| b3C12 | p2tail |
| bF32E | p2head |
| bE3C16 | tsize |
| bE3C1A | dsize |
| b3C1E | bsize |
| tab3c22 | mlist |
| bE3E7A | ncopied |
| bE3E7C | dseg |
| bE3E7E | tseg |
| bE3E80 | bseg |
| bE3E82 | maxseg |
| bE3E84 | rltab |
| bE3E88 | rlcnt |
| tab3e8a | liblist |
| bE42B2 | secspec |
| bE42B4 | secflg |
| tab4534 | secorg |
| tab428a | areas |
| f4a34 | placekd |
| bE434 | segtsz |
| bE436 | hdrsz |
| bE4A36 | curarg |
| bE4A3A | errlev |
| bE4A3C | cmdfile |
| g4a40 | cmdav |
| bE4A44 | cmdac |
| bE4A46 | incmd |
| tab4a48 | cmdargv |
| buf6988 | cmdbuf |
| buf9098 | libname |
| buf90b6 | libpath |
| bE49A | iflag |
| bE4A0 | Oflag |
| bE496 | arflag |
| bE498 | dflag |
| bE49C | mcnt |
| bE4A2 | rflag |
| bE4A4 | sflag |
| bE4A6 | Sflag |
| bE4A8 | tbflag |
| bE4AA | xflag |
| bE4AC | Xflag |
| bE4AE | zflag |
| bE4B0 | fsegflg |
| bE4B2 | segobj |
| bE4B4 | segmode |
| bE4B6 | swapflg |
| bE4BA | wflag |
| bE4BC | ofilfnd |
| bE4BE | infil |
| bE4C0 | filname |
| bE4C8 | comsize |
| bE4CE | symbytes |
| bE4D0 | ctrel |
| bE4D2 | cdrel |
| bE4D4 | cbrel |
| pE4D6 | pname |
| bE4FA | symindex |
| bE4FC | lastsym |
| gE47E | symtab |
| tab44E8 | hshtab |
| tblE500 | symhash |
| tab84d8 | local |
| bEF312 | nsymf |
| bEF32C | nblk |
| bF320 | dsplf |
| bF322 | bsplf |
| bF324 | dsplseg |
| bF328 | bsplseg |
| bE4DA | toutb |
| bE6E2 | tmpoutb |
| bE8EA | doutb |
| bEF02 | troutb |
| bEAF2 | droutb |
| bECFA | routb |
| bF10A | soutb |
| bE482 | p_etext |
| bE486 | p_edata |
| bE48A | p_end |
| bE48E | p_stkseg |
| bE492 | entrypt |
| tblF332 | reslist |

Spare variables that fill gaps of the original layout (not used by any function of sld): spare0, spare4b8, spare4c4, spare4d0 (the address in its name is E4CC), sparef314, unused15d8, unused484, unused3be.

### sld: C files of the program and the libc objects in the own range (2026-10-28)

`compare/sld/module_map.py` (output `module_map.txt`) assigns every function to a C file by the string literals it uses. The data
area starts with the SCCS strings of the files in link order: copyname.c 0x2c, dump.c 0x78, ext.c 0x38a, ld.c 0x448, ldm.c 0xf60,
printname.c 0x14fe, swap.c 0x156c, symbols.c 0x159a; the code of the files is in the same order and the assignment is monotonic
(no file after a later one). Code ranges (function boundaries; the cuts at the first function of the next file):
copyname 0x56..0x1d2, dump 0x1d2..0x6c6, ext 0x6c6..0x78c, ld 0x78c..0x3c16, ldm 0x3c16..0x6522, printname 0x6522..0x65c6,
swap 0x65c6..0x6684, symbols 0x6684..0x71ca. `unpack_run` and `cp8c` (0x56..0x178) use no string and lie before the first
copyname string function: copyname by order. References to variables are no witness (a file uses the variables of the others).

From 0x71ca on there is no own code: the objects are members of slibc.a, in the order the original linker took them:
`putchar` 0x71ca, `scanf` 0x7212, `doscan` 0x7300 (all three equal the shipped members, 0 differing words; the reconstructed
C functions `ld_scanf`, `ld_doscan`, `ld_inum` ... were the libc sources, now taken out of sld.c, audit data in
`tools/libc_archive.json`), `printf` 0x79ca (498 bytes against 314 of the member: four double arguments, EPU) and `doprnt`
0x7bbc..0x8682 (2758 bytes against 2792; `__align` 106 bytes equal to the member, `__doprnt` 0x7c26, `__atoip` 0x85f8), then
`ffltioc` 0x8682 and the objects of the libc part (oldslibc README). `printf` and `doprnt` are another revision than the
shipped member: they are the only objects that need their assembler source (`src/lib/oldslibc/printf`, `doprnt`; the C
sources of this revision are not reconstructed, by decision). The data of the libc objects (doscan 176 bytes, doprnt 198, ...)
lies in the data area behind the symbols.c data (0x17ba..0x1958 and the objects up to 0x1bb2).

### sld: the string literals and the data of the C files (2026-10-28)

`compare/sld/fill_strings.py` put the original texts into the C files (the placeholders "x" are gone; every file starts with
`static char sccsid[]`, the SCCS what-string of the binary). Method: the compiler emits the string literals of a file in source
order into the data and the original keeps that order. (1) The literals of one function are consecutive: the k-th literal of the
function is the k-th lowest string address among the string references (`#%0100XXXX`) of the original function. (2) A literal that
already had text is checked against the original (176 equal). Result: data sizes of the objects against the data range of
the file in the original: copyname 76 = 76, dump 786 = 786, swap 46 = 46 (equal); ext 182 of 190, ld 2764 of 2840, ldm 1436 of
1438, printname 108 of 110, symbols 564 against 544 (the duplicate literals of next_entry and index16). The differences are the
initialized variables of the files (not modelled yet: all variables are defined without value in ext.c).
Findings from the order of the strings (`fill_strings.py` prints them):
- Some strings are global initialized arrays, not literals: "/tmp/ldaXXXXX" (0x49e, tmpname), "Premature EOF" (0x4d8), "__.SYMDEF"
  (0x4ce), the empty string (0xe38, used three times), they lie at the start of the data of ld.c, before the strings of the
  functions. The functions refer to them by name.
- `next_entry` and `index16` have one error string in the original, two literals in our source (the original calls `error`
  from one place); the texts are equal for now.
- The literals of `scan_options`, `reg_sect_addr`, `scan_m_opt` are in another order in the original source than in ours (e.g. the symbol
  table size handler comes before the pass 1 segment table handler in the original): the order of the statements in our source differs;
  with the right order the block layout (D15) of these functions may come out right. In `read_words` the check of the `idx`
  and of the pointer follow the data order (Bad command file read, Command file arguments too long, Too many command file
  arguments, Command file arguments too long) with our statement order.

### sld: initialized variables and the data of the files (2026-10-28)

Tools (`compare/sld`): `var_addr.py` (address of each global variable of our sources: the instruction sequences of ours and the
original are aligned by mnemonic and the variable operands paired; votes in `var_addr.txt`, per function `var_fn_addr.txt`),
`data_map.py` (the data area per C file: SCCS string, strings, jump tables, words), `check_data.py` (data section of each compiled C file
against the original range; relocated words, jump tables and pointers into segment 1/2 are masked). Result: the data of copyname.c,
dump.c, ext.c, ldm.c, printname.c, swap.c and symbols.c equals the original byte for byte; ld.c to 0x0e38 (getfile).
What the data showed:
- The initialized variables of a file come first (after the SCCS string) in the order of their definition, then the strings of the
  functions, and variables can sit between functions (`char tmpname[] = "l.out"` at 0x66c, before delexit). A pointer
  initialized with a string is followed by the string (`char *aoutnam = "a.out"` 0x48a, `char *ofilename = "l.out"` 0x494), an array of
  pointers by its strings (`secnam` = "all", "text", "data", "bss"); a `long *` can be initialized with the address of a bss array
  (`long *libp = (long *)liblist`, a cursor: the code does `*libp++ = -1`). Variables initialized with 0 are data, not bss.
- Names that were one name in our sources for two variables (bE47A: an int counter at data 0x47a in ld.c/ldm.c, a buffer at bss2 0x47a in
  symbols.c; p_edata: the cursor in data 0x486, `_edata` at bss2 0xe486 in ldm.c; nrflag: the template string array at 0x49e and an int at
  bss2 0xe49e) are split (mlcnt/lnbuf, libp/p_edata, tfname/nrflag); aliases of one address are merged (e.g. bE474 and stksegn).
- Dead giveaways of the source order: the order of the string literals is the order of the statements of the original source. Reordering
  our statements to that order improved the code, too (differing lines of the strict audit): scan_m_opt 145 -> 49 (the `+` list case before
  the switch), load2td 61 -> 38 (the case bodies inside the two switches, the table behind the strings), scan_options 80 -> 33 (case 's' before
  'p'), get_block 30 -> 23 (the block table is the pointer `char **blktab` that calloc fills, not an array), next_entry 36 -> 32 and
  index16 20 -> 11 (one error call per function: the original has one string).
- Open in ld.c (getfile, 285 bytes after 0x0e38): the original has the empty string once for three uses and the directory strings
  ("", "/usr", "/z/bin") before "/lib/slib", "/lib/lib": either the old compiler shares equal literals of a function and
  orders them differently, or the source differs; not solved.
- bss: all variables without value are still defined in ext.c (one place); their files follow from the bss bands, open.

### sld: section allocator (0x4a16 lay_out, 0x18f2 place_sec, 0x5a2c ins_block) (2026-10-28)

- Records: the block record (`get_block`, size unknown: sizes f4/f6/f8 at +4/+6/+8, pointers to the three segment records s2/s3/s4
  at +0x16/+0x1a/+0x1e, section ids f22/f24/f26 at +0x22/+0x24/+0x26, next-in-chain n2/n3/n4 at +0x30/+0x32/+0x34) and the
  32-byte segment record (`table32_entry`: type byte, f4/f6/f8 sizes, flags at +10, list links +0x12/+0x16, start values
  f1a/f1c/f1e at +0x1a/+0x1c/+0x1e). `reslist[128]` (8 bytes: text, data, bss block id, state d) holds the chain heads;
  state d: values 50, 100, 500, 1000, 2000, 3000 are tested; the meanings (guess: 50/100 free, 500 moved, 1000/3000 fixed, 2000 skipped) are not verified. Section kinds 2/3/4 = text/data/bss, `t`/`d`/`b`/`s` in the
  segment allocator `alloc_segment`.
- `lay_out` (pass 1 end): inserts all blocks into the chains (`ins_block`), compacts `reslist`, walks the chains, aligns each
  section start to 0x100 (the "delta" with the `0x100 - (x & 0xff)` and the -2 correction near 0xff00), calls `place_sec` per
  chain head and finally sorts the segment record list by its type byte with `list_move_after` (bubble sort).
- Compiler facts (measured with the strict check): a call whose conditional argument is a `?:` expression is compiled with the
  call duplicated in both arms (tail merge restores one call); write it as `if`/`else` with two calls. A `switch` with
  three case constants is `cpir` + jump table, the tests run in ascending order, the bodies in source order. A case body that is
  identical to an earlier one is merged by popt, which keeps the later copy for `if` arms with a shared then-block (D11) and the
  earlier one for `goto` targets. Struct fields declared `unsigned` give `ule/ugt` branches; `(unsigned)x` in `long += x` gives
  `ldk r4,#0` (zero extension), a plain int `exts`.
- Not reproducible (D15, recorded in findings.json): the original places the else arms of the section selection and of the
  delta calculation (text section) after the next unconditional jump; with `goto` labels our compiler keeps the source order
  (see D15), so the layout of those blocks differs although the instruction multiset is the same.

## Plexis System III sources (s3plxsrc.tar.gz, not in git)

- Zilog Z8000 SysIII source tree from Plexis (cmd/, lib/, uts/, ...), 2440 files.
  No ranlib/`__.SYMDEF` anywhere (only a BUGS mention).
- Contains the PCC based Z8000 compiler: `cmd/cc/z8000/pcc` (ccom: order.c,
  local2.c, table.c, code.c), `c2` (peephole optimizer, c20-c23, ancestor of
  popt z20-z23), `cpp`, assembler `cmd/as/z8000`, `cmd/sld`, `lib/libc/z8000`
  (stdio, gen, sys, crt, csu/crt0.s), sources of ar, size, nm, strip.
- crt0 revision strings in WEGA binaries are an era fingerprint: 3.1 (10/82 -
  03/83) vs 3.2 (07/83 - 12/83), e.g. size = 3.1 01/14/83, strip = 3.1 01/24/83,
  ar/nm = 3.2 11/18/83, ld = 3.2 07/26/83, ranlib/cas/cc passes carry none.
- Check: Plexis `lib/libc/z8000/stdio/fseek.c` compiled with the shipped cc -O has
  exactly the instruction sequence of the OLD fseek embedded in ranlib; only the
  register/frame allocation differs (old: frame 14, temps in r1/rr0/rr6; shipped
  compiler: frame 20, temps in r4/r5). So the sources are right, the old
  compiler's code generator/optimizer is the missing piece.

## size and the Plexus a.out (findings from the Plexus sources)

- `size` (E707, text 5652): own code is only main() at 0x42-0x224 (s.out aware:
  `goodmagic`, `swab`, segment table of 16 byte entries, prints
  `%U + %U + %U = ` and `%U = 0x%lx`), then the old libc (fread at 0x224, fwrite
  at 0x2a0, ...). Reconstructed in `src/cmd/size.c`; the own code is identical,
  see "size and strip".

## libc check against the original library

`libc/check.sh WEGA_ROOT LIBC_SRC ORIG_MEMBERS [member ...]` rebuilds each
member of `WEGA/src/lib/libc` with the original tools and compares it byte for byte
with the original member: `.s` with `/bin/as` (PLZ/ASM; `-u`, `-f` tried), `.s` without a
`module` header with `cas`, `.c` with `/bin/cc` (-O, "", -Or, -Ol).

- `/bin/as` is the PLZ/ASM assembler (not `cas`). It execs the overlay `/lib/as2`
  (magic E705), so the emulator implements overlay exec (I-space replaced, data,
  stack and registers kept). `-f` allows the EPU (floating point) mnemonics
  (`fldctl`, `flds`, `fmul`, `fldd`, ...); without it they give ERROR 91.
  Module names matter: they appear as `<module>_p`/`<module>_d` symbols
  (abort.s is module `abort_s`).
- The archive as a whole is byte-identical too (2026-11-05, `arhdr.s`, `mkar.sh`). Result: 175 of the 179 members identical (`/lib/libc.a` holds 179 objects and `Library.SC`); the 4 others are kept as cas sources in
  the compiler vl (a little older than the shipped cc; `host/OLDCC.md`, "vl: the compiler of libc.a and slibc.a"); since
  2026-11-15 every C member of libc.a and slibc.a is built from C by vl.
- `daddr_t` of `sys/param.h`: `long` up to 04/83 (icheck 03/11/83 and df 04/23/83 compare and divide signed), `unsigned long` from 08/83 (the kernel, 08/27/83: badblock, bmap, namei, ulimit; fsck 11/18/83). `sys/types.h` has `long` to this day. Every other C source with `sys/param.h` compiles the same with both (2026-12-16). The old one: `src/head/oldv7/sys/param.h`.
- `printf` needs the stdio.h of `src/head/oldv7` with the shipped cc: `char *_ptr`, so `extsb` behind putc. check.sh tries it.
- Source forms that gave these members (2026-11-04):
  - Arguments come in registers: printf and scanf copy them into a local array `regs[5]` and hand it over beside the address of the first
    argument on the stack; `_doprnt(fmt, regs, &args, flag, file)`, `_doscan(iop, fmt, regs, &args)`. With doubles also the four
    floating registers into `double fregs[4]`, and `_doprnt(fmt, regs, fregs, &args, flag, file)`. A global `rc` (not `_rc`) takes the result.
  - The place of a `register` declaration in the list of locals moves the others: a `register` variable has a slot in the frame in the
    old compilers (doprnt 0_6: `int fpn; int *ap, *sap;` first, then `register c, fmtlen, len;`).
  - Spare locals that fit only the frame of the original, no other reason known: `long l` in `sprintf`, `int unused` in `_instr`, `long l` in
    `_getccl`. The original may have had a `register` there; odd forms until then. The segmented member of `_instr` (slibc) has no such
    slot (a guess: a `register` that gets a frame slot in nonsegmented code only); the spare locals of `ctime.c` are `char *`, which the
    segmented member shows (the nonsegmented one cannot tell). Further forms that only the segmented members show and that keep libc
    identical: `execvp` (`index()` not declared `char *`), `popen`/`system` (`execl(..., (char *)0)`), `fltioc` (`char c` before the
    register variables).
  - `fltioc` (`stdio/fltioc.c`): the digit copying of `_fegcvt` is written with `goto` into the `if` chain: the plain forms all gave another block order in popt; odd form.
  - `endopen` 0_3: `mode[0] = 'a'` for `rw` and `wr` (the shipped one has `'r'`).
  - `endopen` 0_6 (shut): 0_3.c by ccv1r (0_3 itself is ccv0); 0_5 (umask, chmod, `'r'`) appears only from 01/83 (write).
  - `doscan` 0_3 (shut): 0_1 with the hex digit test of `innum` as a goto form (`if (isdigit(c)) goto dig; if (base != 16) break;
    if (a..f || A..F) { dig: ...`): the tcc of v1l comes only at the root of a condition; odd form.
- Findings while fixing sources: getpass uses `struct termio` (`c_lflag`, ioctl 0x5401/0x5404/0x5403);
  execvp is the 4.3BSD one with `index`, a `/bin/csh` fallback (`whichshell`) and `-` as
  path separator in `execat`; malloc is a variant that extends the top free block when the
  break is contiguous (`maxbytes` 0xFFF8, `maxblocks` 64 as data); nlist/readsym use the
  s.out long-name encoding (`readby`, `(len+13)/14` entries).

### gopt (-Or) output with register pointer parameters: real behaviour, not an emulator bug

`cc -Or -S` on `f(str) register char *str; { register int i; i=0; while(*str++) i++; return(i); }`
emits `ld ~L1+12(fp),r7` / `ld r4,~L1+-1275(fp)` with `~L2 := 12`. Verified on real
WEGA hardware (photos of the terminal, same output, same constant -1275), so this is a
genuine gopt defect and the emulator reproduces it faithfully. `-Ol` on the hardware gives
exactly the emulator's output (`ld r1,r7`, `ldk r3,#0`, `ld @fp,r1` ... `~L2 := 10`).
Consequence: not a cause of the length, nlist, swap, malloc differences.

## size and strip (reconstructed, byte-identical with the old compiler v1)

- `src/cmd/size.c` + `crt0-size.s` and `src/cmd/strip.c` + `crt0-strip.s` (both made from
  `src/lib/libc/nonseg/crt/crt0.s.in`) are byte-identical with `/bin/size` and `/usr/bin/strip` when built with the old
  compiler v1 (`make CC=ccv1`, OLDCC.md; `checkall`).
- size: `size.c 2.1 01/14/83`; strip: `strip.c 1.2 11/19/82`, crt0 3.1 01/24/83.
- The libc parts inside these binaries are an OLDER libc revision (Jan 1983): `printf`,
  `doprnt`, `fprintf`, `malloc`, `length`, `swap` are not the members of the shipped
  libc.a (those are dated Sep/Nov 1983). The old members can be reconstructed from these
  binaries (printf family in size/strip, malloc in strip/ranlib) - they are the
  predecessors of the float stdio cluster; they are now kept as modules in `src/lib/oldlibc`.
- strip: `strip [-h] file ...`. `-h` removes header and segment table. For the 8-bit
  magics (E507/E511/E505) it rewrites image size/codesz and filters the image through the
  relocation bytes (`rcopy`). Signals 1-3 are ignored while copying. `hflag` is
  uninitialised when no option is given (as in the original). Temp file `/tmp/sXXXXXX`,
  opened `w+` and unlinked at once.
- size/strip/ranlib/objhdr/objdu call `goodmagic(magic)` (value, not pointer), `swab`,
  `longswap`, `swap_flg` from the libc.


## Old (Jan 1983) libc inside size/strip/ranlib

- Members found unchanged in size: fopen, decimal, isatty, stty, swab, brk and all syscall stubs.
  Everything else (fread/fwrite, printf family, _doprnt, _flsbuf, _filbuf, fflush, fclose, _cleanup,
  endopen, malloc, strlen, goodmagic ...) differs from the shipped libc.a only through the compiler
  revision, plus the printf family/_doprnt which use an older interface:
  `_doprnt(fmt, regargs, fpargs, stackargs, nreg, file)`; `printf` passes nreg=0, fprintf/sprintf 1.
- `_doprnt` walks the register argument block (r6,r5,r4,r3,r2 stored in that order), switches to the
  stack arguments after 5 words, uses fix() to align longs, supports `- * 0 .` flags, d o u x c s
  D O U X, l-prefix, and e/f/g via an empty stub (no float support in this revision).
- `src/lib/libc/common/stdio/doprnt.c` is the Nov-1983 `_doprnt` and now rebuilds byte-identical with the shipped cc -O
  (findings: `static char nullstr[]` declared after `fldone` explains the data order, `_pfile` must be
  declared between `_align` and `_doprnt` for the symbol order, `putc((int)*str++,f)` gives
  `extsb r6; ld r7,r6`, `if ((c = *str++) < '0' || c > '9')` keeps c in rl3, `_align` falls into the
  swap after the first branch, float tail jumps to the shared `len = r2` store).

## oldlibc: libc versions and assembler sources of objects made by the old cc

Objects that an older cc revision produced cannot be rebuilt from C with the shipped cc. For those
a directory `oldcc/<member>/<version>.s` (cas syntax) can hold the cut member, which the original `cas -u` turns into the
byte-identical original member (step 1 of `checkall`). libc.a and slibc.a have none since 2026-11-15 (all from C by vl). They are generated from the original objects with
`tools/sdis.py -a` (all symbols are pre-declared in symbol-table order, otherwise the symbol table
of the rebuilt object differs). Sources that the shipped cc reproduces byte for byte get NO `.s`
listing in git.

Formerly covered so (libc: malloc, nlist, swap, symscan; slibc: those and scanf, printf, segmon, doprnt), now from C. `ecvt` is
PLZ/ASM (`as -f`), built from `src/lib/libc/nonseg/gen/ecvt.s`.

### libl.a, slibl.a, ncform

From System III `usr/src/lib/libl/lib/*.c` unchanged (allprint, main, reject, yyless, yywrap), one source for both libraries
(the two `Library.SC` are byte-equal, all files `1.1 02/11/83`). Compiler v1 (`ccv1 -O`, `sccv1 -O`): main is identical with
every compiler, reject, yyless, yywrap only with v1; allprint needs the popt switch `OLD_D52` of v1 (`host/OLDCC.md`) and the
`stdio.h` of `src/head/oldcptr` (`char *_ptr`). `ncform` is the System III file plus `/* @[$]ncform 2.1 */` and a tab before a
comment; `nrform` is not in WEGA. Archives: `arhdr_libl.s`, `arhdr_slibl.s` (member headers of the originals; slibl names
its members `NAME.s.o`), `mkar.sh` without a padding byte.

### liby.a, sliby.a

From System III `usr/src/lib/liby` (`libmai.c` is `main.c`, `libzer.c` is `yyerror.c`; the names of WEGA's `Library.SC`, both
`1.1 02/10/83`, the two `Library.SC` byte-equal), one source for both libraries, compiler v1 (`ccv1 -O`, `sccv1 -O`; both
members are the same with v1, the former v1q, v1r and the shipped cc). `yyerror.c` unchanged; WEGA changed `main.c` to
`return(yyparse());` (the original reserves the 2-byte return slot, `dec r15,#2`; System III's `yyparse();` gives none). The
4.4BSD `main.c` (`exit(yyparse())` with a sccsid string) is not the base. Archives: `arhdr_liby.s`, `arhdr_sliby.s` with the
padding byte of the odd last member `Library.SC` (103 bytes; `%79` and `%28`, what was in ar's buffer), the `mkar.sh` of libc.

### libm.a, slibm.a

From System III `usr/src/lib/libm` (15 C members; the two `Library.SC` byte-equal, 01/18/83 and jn.c 2.1 of 01/19/83), one
source for both libraries, compiler v1 (`ccv1 -O`, `sccv1 -O`). `fputil.s` (frexp, ldexp, modf, initfp, floor, ceil, fabs,
sqrt) has no source in System III or BSD: written by `host/tools/s2as.py` from the original members (`fputil.s`,
`sfputil.s`, module `fputil`), byte-identical with `as -f`. WEGA changed `exp.c` (`maxf` 709), `jn.c` (`sign`: jn of a
negative x), `pow.c` (only the form `(l & 1) != 0`): `compare/libm/SYSIII.md`. The C members are not yet identical: v1 rounds
the left operand of a floating compare, and the original keeps EPU intermediates in frame temporaries
(`compare/libm/findings.json`, `OLDCC_LOG.md` 2026-11-17); both archives are in OPEN of `checkall.sh`.
EPU control instructions of `as -f` not in `epu_data.py` (measured): `fsetmode rn|rz|rp|rm` = `%8E04,%C640+2*mode`;
`fldctl CTL,rrN` = `%8F<c>8,%C<N>01`, `fldctl rrN,CTL` = `%8F<c>0,%C<N>01` (c: scon 0, fflags 4, user 5; memory form
`fldctl @r15,fflags` = `%0FFC,%C401`); `s2as.py` writes them.

### libc.a and slibc.a: one tree (since 2026-11-15)

`src/lib/libc` builds both: `common/` (the sources of both; C with `#ifdef SEG` where the segmented member differs, the
symbol given by the Makefile to the segmented build only), `nonseg/` (only libc.a), `seg/` (only slibc.a), each with the
subdirectories `crt csu gen stdio sys` of the System III layout; the objects are made in `build/nonseg` and `build/seg`.
No cpp symbol of scc tells it from cc except `NULL` (`0L` in scc). What differs:
- C, the segmented calling convention (pointer arguments in rr6, rr4, rr2, then the stack): `common/stdio/doscan.c`
  (`++nreg == 2`, no spare local `unused` in `_instr`), `scanf.c`, `printf.c` (2 or 4 register arguments, the arguments in a
  structure `regs` (printf 4 and 2 ints, scanf 5 pointers) handed over by its address, the flag of `_doprnt` 1 and 3),
  `doprnt.c` (revision 2.8 against 2.9 of libc, `%s` a 4 byte pointer, `_pfile != NULL`, the block `lng:` behind the cases
  `O X U D l`); `common/gen/malloc.c` (the arena a segment: `mkseg`/`ssgbrk`, BLOCK 2048, maxblocks 32, `INT long`, its own
  `sccsid`), `common/gen/symscan.c` (only the SCCS comment line). Only libc: `nonseg/gen/mon.c`; only slibc:
  `seg/gen/segmon.c` (names guessed).
- Assembler (no conditional assembly: two files): every segmented PLZ/ASM source has `$segmented` and segmented instructions;
  all `.s` in `crt`, `gen`, `sys` differ; only in slibc: `seg/sys/` chkseg, mkseg, sgbrk, sgstat, sprofil, ssgbrk,
  `seg/csu/scrt0.s`; `crt/mcount.s` another program (`_ctbase`, `_cntno`); `sys/ulimit.s` another system call number;
  `gen/stfl.s` (cas) segmented; `gen/atof.s`: the jump table `LONG := label`, the state table bytes doubled (offsets into
  4-byte entries); only in libc: `nonseg/sys/brk.s`, `nonseg/csu/crt0.s`. PLZ/ASM: `out` is a mnemonic, a segmented address
  constant is `LONG := label`, the stack segment `|_stkseg+n|(r15)` with `_stkseg` external. `host/tools/s2as.py -s` drafts a
  segmented member.
- The archive headers: `nonseg/arhdr.s`, `nonseg/Library.SC`, `seg/arhdr.s`, `seg/Library.SC`; `mkar.sh` for both.
- The headers of the sources are those of libc, except the files rewritten for slibc (SCCS line of `Library.SC` of slibc).
- Guess: libc's `int unused` in `_instr` (doscan) may be a `register` that gets a frame slot only in nonsegmented code.

### The libraries of the old programs (2026-11-04)

Programs were linked from real libraries: with `ar` archives of the members, `ld` gives the original bytes (`make` in `src/`, `checkall`). Programs whose module versions and order do not conflict share a library. `src/lib/oldlibc/Makefile` builds them:

Which program takes which library and which version of each member: `host/LIBC_MEMBERS.md` (generated by
`host/recon/libc.py table`). Why a library has its members and their order (the program that forced a member or a place,
the users measured unchanged, the conflicts, the owner's decisions with their dates): the comment at the head of
`src/lib/oldlibc/Makefile`, kept current there (2026-12-05; the table that stood here repeated both).

The numbers are ours. cparse differs from codgen and popt in the order (`ctype_`) and the `data` module; ld from mv and rm in `data` against `flsbuf`. `perror` and `errlst` are in codgen because `cerror` in `comm3.c` calls `perror`. `slibc.a`: see "libc.a and slibc.a: one tree".
A real library also answers a question of the order: `ld` takes members in archive order, so the original order of the members is a list the original library had.

`popt` (`z23.c`) uses the value of `sprintf`, the buffer: `strlen(sprintf(t[k].s1, "r%d", n))`. The `sprintf` of the shipped libc returns a count; popt then silently loses its register substitution (r1 becomes r14 without being saved) and the code it makes is wrong. So stage 1 links the old `printf` in front of the shipped libc.

The sources that need the libc of their time build with the shipped cc and the shipped libc when `-DSHIPPED` is set (`make shipped` in `src/cmd`; without it the bytes of the originals are rebuilt): `popt` (`z23.c`, macro `SPRINTFV`: the buffer instead of the value of `sprintf`), `ranlib` (the old `readsym` as a function of its own), `ld` (`swap_quad` in C, the shipped libc has none), `size` (`return(0)`: the original leaves argc 0 in the register, the shipped cc another value; exit status 0 in the original). `codgen`, `scodgen`, `popt`, `spopt` also link the old `doprnt` (the `%s` defect of the shipped one). Measured 2026-11-08: all corpora of these programs are identical on the `make shipped` build.

`recon/libc.py walk` masks every hex constant of an instruction (addresses and immediates alike): a member it fits can differ in a frame size or a constant (acct, 2026-12-02: freopen, atoi, getenv, mktemp, fseek fitted, but their frames differ from every version in the tree; ecvt and pow10 of acctcon2 are 2 bytes shorter than the shipped ones). `libc.py walk` extracts each library with `ar x`: of members with the same name only the last survives, so a trial archive with several versions of a member is measured with one of them. A member is exact only when the bytes outside the relocated words are equal: cut it (`libc.py cut`), assemble it and compare with the objects of the tree.

### libc versions (measured with `recon/libc.py members`)

A program carries the libc members it was linked with. `libc.py members` decodes the text of a program, normalises
addresses and relocated values (in the members of the archive every relocated word is masked, in the program
every address and every immediate from 0x100 up) and searches each member of `lib/libc.a` as a contiguous
instruction sequence. What is found is "identical to the shipped member"; the rest behind the own code is split at
the call targets and fingerprinted (md5 of the normalised instructions). `--catalog` writes `src/lib/oldlibc/CATALOG.md`.
Results (nonsegmented programs of `src/cmd`):

- Version **shipped**: ar, getud, putud, tar, dump, dumpdir, restor, copydisk, format, verify, sync. Every function
  behind the own code is a member of the shipped libc.a (this includes the 10 members of `libc/oldcc`, which are
  in the shipped library and were made by an older cc). SCCS ids in these programs: `malloc.c 3.3 09/12/83`.
- Version **cc**: cc and scc (same libc part, byte for byte). 9 functions differ from the shipped library
  (printf with EPU register saves, `_doprnt` 714 instructions, malloc, strcat, strcpy, ...); cnvt and length are
  the code that size and strip also contain. No `malloc.c` SCCS id.
- Versions **size**, **strip**, **ranlib**: each has its own libc part (13, 14, 10 functions differ). size and strip share
  4 functions (rew, ttyname, 2 swap) and the cnvt and length of cc; their `_doprnt` is the same function with another
  frame size and another post-increment code: the two programs were not compiled by the same compiler. ranlib
  shares only `ffltioc` with the others (see below) and tiny stubs.
- Counted as no difference: functions of up to 3 instructions (`__callex`, `fakcu`, the `sync` stub). SCCS ids of the
  own sources: ar.c 2.2 11/18/83, size.c 2.1 01/14/83, strip.c 1.2 11/19/82, ranlib.c 1.1 07/24/82; cc has none.
- The names of the nearest members are a hint only (members of another revision look different; below ratio 0.6 they
  are guesses). Not measured: the segmented programs (cas, sld, ...) with slibc.a.
- Still open: how many older compilers and how many libc source revisions are behind the versions cc, size, strip,
  ranlib (the evidence so far: `_doprnt` of size and strip differs by compiler only).

### Start-up files (crt0) and the libc part as building blocks

- `crt0` of the system programs is one piece of code. It differs only in the 21 characters behind the first jump (`COPR. 1981
  87wega3.2.`, `......1981 87wega3.2.`, ...), the revision (3.1, 3.2) and the SCCS stamp in the data (`@[$]crt0.s <tab><tab>Rev :
  x <tab> date time`), which is the build time of the program (about 60 different stamps). `src/lib/libc/nonseg/crt/crt0.s.in` is the
  template, `crt0.list` the table (made by `tools/crt0list.py` from the original tree: 240 programs have this form, 169 of them with a stamp and 71 without
  (empty stamp, the data starts with the program's own strings, ranlib is one); 16 have the stamp elsewhere, 60 have another start-up), `mkcrt0.sh NAME` writes `crt0-NAME.s`. The Makefiles of `src/cmd` (ar), `src/cmd/size`, `src/cmd/strip` and `src/cmd/ranlib` build the
  start-up files that way (same bytes as the files that were kept before).
- `recon/libc.py cut` cuts the libc part of a linked program into assembler modules (idea: a "Baukasten" of objects per libc
  module and version, `src/lib/oldlibc/<module>/0_<n>.s`, version numbers invented, `VERSIONS` lists the programs). Facts it
  relies on: the assembler cannot relocate `calr`/`jr`/`djnz` to another object (checked: `calr _g` to an external symbol is
  assembled as a call to itself), so a module is a stretch of text that no relative branch and no jump table crosses; `call` and
  `jp` between modules are normal relocations; the commons (`.comm`) are allocated in the order of the first mention in the
  symbol tables; the names and addresses of the symbols that the own objects use are found from their relocations. The module
  boundaries and names come from a spec written by hand (`src/cmd/size/size.spec`): entry points from the call graph, the
  sizes of the shipped members (text and data, `recon/libc.py members`, the symbol table of `libc.a`), the layout of the data in link
  order. For size (`src/cmd/size.c`): 13 old modules + 19 shipped members, no libc.a is linked; with the size.o of the older cc the file is
  byte-identical with `/bin/size` (6210 bytes), with the current cc it is 6212 bytes (checked: same output on several files). Findings on the way: size's libc is the shipped libc in older revisions
  (flsbuf.o holds `_flsbuf _fflush __cleanup _fclose`, rdwr.o `_fread _fwrite`, printf.o `_printf _fprintf _sprintf`, doprnt.o
  `__align __doprnt __atoip`, as in the shipped library); `__sobuf` is allocated before `__sibuf` in size, strip, ranlib and cc (cc: `_rc` before `__pfile`, the order of the `.comm` lines in the module matters); malloc's data is 12 bytes
  (62 in the shipped one). strip (`src/cmd/strip.c`): 16 old modules + 24 shipped members; the
  libc part is instruction-identical (`cmpins` 0 blocks), the file is 6 bytes longer than the original (data of strip.o, D12) and
  its own code has the 2 known blocks (D2). Six old modules (cnvt, ffltioc, findiop, flsbuf, goodmagic, length) are the same text
  in size and strip (cnvt, ffltioc and length also in cc and scc, ffltioc also in ranlib, strcpy in cc, scc and strip). In strip the data of the libc modules is: doprnt 124, filbuf 20, endopen 12, `data` 162, cnvt 12, malloc 12,
  mktemp 2, goodmagic 20, brk 2, cerror 4. ranlib (`src/cmd/ranlib.c`): 24 old modules + 19 shipped members; the libc part is instruction-identical
  (1999 instructions, 5786 bytes), the own code is not (ranlib.o: 6 bytes less text, 6 bytes more data, 4 bytes more bss), so the
  spec has the symbol addresses (`noown`). The old `readsym` is now an assembler module like the others; the start-up code has
  no stamp. The data of the libc modules is: system 30, doprnt 80, filbuf 20, `data` 162, malloc 12, goodmagic 20, brk 2, fork 2,
  cerror 4. ranlib's isatty, stty, swab, open, strncmp, strncpy are old modules (not the shipped ones). The built ranlib gives the
  same archives as the original (libc.a, slibc.a; only the time stamp differs). The own object size.o would have to be the one of the older cc (no `.even` behind string literals, D12); that is left for the
  work on the older cc.

## cas: analysis of the binary (`/bin/cas`)

Tool: `tools/casmap.py /bin/cas` (function entries, text blocks). Results of the first analysis, the base
for the decompilation (`src/cmd/cas/`, then `host/cas`); ranges are text offsets in segment 4.

**Origin.** The SCCS ids and strings show Zilog's U8000 assembler (`"U8000 assembler"`, source tree
`/as/as/*.c`, ids from 03/1983 to 07/1983, `Copr. 1981`). It is not the Plexus `as` (`tmp/plexus/cmd/as`:
two passes with an ifile as well, but hand written scanner/parser, other messages and tables); the module
names `ifile`, `ofile`, `expr`, `symbols`, `table1`, `table2` coincide, so a relation is possible.
Plexus is read only where a place in the binary is unclear.

**File.** E611 (segmented, separate I&D), `-e` entry `04000000`, flags STRIP|7FSTK. Segments: 4 code
(46848 bytes), 5 data (38360) + bss (12328), 7, 8, 9 each 1280 bytes data. Code from `scrt0` (0x0..0x41), the
modules of cas (`compare/cas/MODULES`), then the libc members (from 0x9694, about 8.3 KB: stdio, `_doprnt`, `sys_errlist`, syscall stubs).
Segment 5 holds the data of all modules in link order (each begins with its SCCS id); segments 7, 8, 9 are
the three symbol tables `stable.c`, `itable.c`, `ntable.c`: each starts with its SCCS id and has the table
area at offset 0x30. `ssymtab.c` allocates from them like a bump allocator and grows the segment by 1024
bytes with `ssgbrk` (syscall 45) when it is full (`0x457a`, `0x4618`, `0x46b6` for segment 7, 8, 9).
Pointers into the tables are 32 bit `seg:off` (`0x87000030` ...).

**Calls.** Inside one module `calr` is used, between modules `call <<4>>addr`; so blocks that no `calr`
crosses are module boundaries. Together with the SCCS order of the data (modules are linked in the order of
the SCCS ids in segment 5: ifile, instr, scanner, main, nodes, parser, pst, subr, symbols, ssymtab, table1,
table2, locntr, expr, p2loop, ofile, gen, assemble, getops, error, jpr, jpr2, optim, listing; the three
table segments last) and the strings each function loads:

| module | text | note |
|---|---|---|
| scrt0 | 0000-0041 | start, `exit` |
| ifile | 0042-04f5 | 20 small functions: put byte/word/long into the intermediate file (via `fwrite`), expression nodes (`Unknown expression type`) |
| instr | 04f6-0789 | 4 functions, `Illegal opcode`, `Invalid operand combination`, use of `table2` data |
| scanner | 078a-1277 | `yylex` (2600 bytes), 2 helpers; `::=`, `^FS`, `^FD`, `Invalid token`, `Unknown keyword` |
| main | 1278-1a87 | `main` (2064 bytes, option switch on `c - '^'`, jump table at data 0x350) |
| done | 1a88-1b01 | `sigdone` 1a88, `done` 1a90 (exit with the messages; no SCCS id, a module of its own) |
| nodes | 1b02-1ef7 | 8 functions, node allocation (`Out of nodes`) |
| parser | 1ef8-3b05 | `yyparse` 0x1ff6 (6910 bytes, with YYDEBUG strings), stub 0x3af4, helpers; actions print `Expecting ...` |
| pst | 3b06-3d1d | 5 functions: look up a name in the permanent symbol table (mnemonics, registers), case insensitive compare (`3b6a`); called by the scanner, the nodes and the jpr modules |
| subr | 3d1e-3d8f | one function, the name hash (`3d1e`); `3b06` calls it with `call`, not `calr`, so it is another module; also used by ssymtab (`479e`, `4996`, `4a30`) |
| symbols | 3d90-4579 | 10 functions; the last three (`43d4`, `4472`, `44ee`) write records of type `0x2a`/`0x2b` to the symbol file and are called by `yyparse` directly |
| ssymtab | 457a-4b3d | the three table allocators (`457a`, `4618`, `46b6`) and accessors (`4772`, `4788`, `479e` ...) |
| table1, table2 | data only | 0x5526-0x655e, 0x655e-0x6b82: instruction and operand tables (5.7 KB) |
| locntr | 4b3e-4ecb | location counters per section, 9 functions |
| expr | 4ecc-5f31 | expression evaluation, 18 functions (the operators `+ - * / ^< ^> ^& ^\| ^X ^S ^O` ...) |
| p2loop | 5f32-6393 | pass 2 main loop, 3 functions |
| ofile | 6394-6da5 | object file writer: header (24 bytes `fwrite`), segment table, relocation, the 14 byte symbol entries (`6b66`), appends the temporary files (`6b96`), `6cb2` adjusts the values of the symbols in segment 7 |
| gen | 6da6-7429 | code generation, 8 functions linked by `calr` (6da6, 6e9a, 6f66, 6fba, 70b0, 7192, 71c2, 7286; the last one runs to 7424) |
| assemble | 742a-7fed | instruction assembly (the block `729e` that had no `calr` partner is the second half of `seekout` in gen) |
| getops | 7fee-83ff | operand parsing helpers, 4 functions |
| error | 8400-84fb | one function (`error`, uses `listing`, `ifile`) |
| jpr, jpr2 | 84fc-89c1, 89c2-8af3 | JPR/CALLR pseudo instruction (jr/jp, calr/call) |
| optim | 8af4-92f5 | jump optimisation (`jump optimization`), 8 functions |
| listing | 92f6-9693 | listing (`LOC    OBJ CODE    STMT SOURCE STATEMENT`, `%04x `), the last function copies the rest of the source file with `getc` inline |
| libc | 9694-b6ff | stdio, `fprintf`, `ssgbrk` (b516), `exit` (abc8), `strerror` tables |

**Libc members inside cas** (matched with `slibc.a` by instruction sequence and by the `sc` numbers; it is an
older revision, so some match only partly): `freopen` 9694, `fseek` 96ce, `fread` 982e, `fwrite` 98b2,
`fopen` 9938, `printf` 995c, `fprintf` 99f0, `sprintf` 9a74, `_align` 9b4a, `_doprnt` 9bb0, `_atoip` a58a,
`ungetc` a61a, `_filbuf` a68c, `_flsbuf` a7a0, `fflush` a8b6, `_cleanup` a924, `fclose` a950, `_endopen`
a9dc (+ `ab1e` a creat/close/open/chmod helper of it), `_findiop` ab9e, `exit` abc8/abd0, `perror` abdc,
`_cnvt` aca6, `_deciml` adbe, `_length` ae5c, `calloc` ae8a, `malloc` aef6, `free` b168, `realloc` b198,
`isatty` b276, `mktemp` b29c, `strcmp` b356, `strcpy` b39a, `strncpy` b3cc, `strlen` b422, `tolower` b458,
the stubs `access` b446, `chmod` b47e, `close` b490, `creat` b4a0, `getpid` b4b0, `ioctl` b4b6, `lseek`
b4ce, `mkseg` b4e2, `open` b4f2, `read` b504, `ssgbrk` b516, `signal` b52c, `umask` b5e6, `unlink` b5ee,
`write` b5fe; `sys_errlist` data after the listing strings; the text ends with zero padding from 0xb624.

**Options of `main`** (`c - '^'` indexes a jump table of 25 words at data 0x350): `-o file` (output name,
default `a.out`, pointer at 0x316), `-d` (0x348, read by ofile: internal labels into the symbol table),
`-l` (0x34a, listing; used by main), `-u` (0x342, read by ofile: undefined symbols become external),
`-v` (0x344, main: the messages `Pass 1`, `Pass 2`), `-^` (0x346, scanner), and the register counters
`-i` `-r` `-t` `-m` (r11, r12, r10, r9): keep the intermediate, relocation, symbol and object-symbol
file under the fixed names `i.out`, `r.out`, `sym.out`, `osym.out` instead of a temporary; with `-d`
the name is built from a base name (0x32a) with the last character replaced (`i`, `t`, ...). Any other
letter: `invalid option -%c`. The documented options of cas(1) are `-d -l -o -u`; the others are debug aids.

**Temporary files** (from `main`, read in detail): `/tmp/as{i,r,s,o,t}XXXXXX` are templates (pointers at data
0x31a-0x32a); i = the intermediate file (FILE at 0x9630, name `i.out`), s = the symbol file (FILE 0x962c,
`sym.out`; option -t keeps it), r = relocation (FILE 0xa31e, `r.out`), o = the output symbols (FILE 0xa2ba,
`osym.out`), t = the temporary copy of a source read from stdin when a listing is wanted. The listing is
`list.out` (stdin) or the source name with the last character replaced by `l`; likewise `i`, `t`/s, `r`, `m`.
Each file is created `w+`, and removed at once with `unlink` unless its option asks to keep it. The
errors of pass 1 (`synerr`, `semerr`, data 0x34c, 0x34e) end the run with `Abort because of syntax errors`,
those of pass 2 with `Abort because of semantic errors`; `done(-1)` prints `Assembler Abort`, `done(0)`
`Assembly Complete` with -v.

**Plexus yacc.** `tmp/plexus/cmd/yacc` (y1-y4.c, `yaccpar`, `dextern`, `files`; private reference) builds on the host with
`gcc -std=gnu89 -w` after `PARSER` in `files` points to the local `yaccpar`; the tables it writes (`yyexca`,
`yyact`, `yypact`, `yypgo`, `yyr1`, `yyr2`, `yychk`, `yydef`, tokens from 257, `yychk[0] = -1000`) have the
layout and order of the cas parser, and its `yaccpar` has the debug strings of the binary (`state %d, char 0%o`,
`error recovery pops state %d, uncovers %d`, `reduce %d`, `yacc stack overflow`, `syntax error`). So the grammar
rebuilt from the tables can be checked by running this yacc on it and comparing the tables with the binary.
Only as a local tool: the sources are not copied into git.

**bss** (0x95d8-0xc5ff, 12328 bytes) by direct use (module = who uses it, the owner may be another one):
0x9628-0x9638 file pointers/state of ifile and main, 0xa234-0xa236 parser/instr, 0xa236-0xa2b6 scanner,
0xa2ba-0xa366 main (options, names, the files 0xa2ba/0xa31a/0xa31e), 0xa382 nodes, 0xa9c2 and
0xac20-0xac24 parser, 0xac26-0xac28 jpr/optim, 0xb826 and 0xb83a ssymtab (the allocator state),
0xc00a-0xc0b1 and 0xc138 ofile (header `0xc08e`, section tables `0xc0a6`), 0xc13c-0xc14a assemble,
0xc152-0xc162 optim. The data of the modules before 0x95d8 holds the initialised variables, tables
and strings.

**Raw structures in files.** Intermediate file: single bytes, words and longs (`fwrite` of 1, 2, 4 bytes
from `ifile` and `gen`). Object file (`ofile`): `fwrite(&header, 24, 1, f)` (the `s_exec` header, bss 0xc08e),
a buffer of `n` bytes (`6672`, `66a8`) and arrays of 14 byte `s_nlist` entries (`6b66`): the host
version has to write these big endian and without padding explicitly.

**System calls** in the binary: exit, read, write, open, creat, close, unlink, chmod, lseek, getpid, access,
signal (48), umask (60), ioctl (54), `mkseg` (55) and `ssgbrk` (45).
Temporary files `/tmp/as{i,r,s,o,t}XXXXXX` (the letters: see "Temporary files" above), debug
names `i.out`, `sym.out`, `list.out`, `r.out`, `osym.out`, default output `a.out`.

**yacc (parser.y 1.2).** System III yacc skeleton (`yaccpar`) with YYDEBUG strings (`state %d, char 0%o`,
`reduce %d`, `error recovery ...`), but no name tables. Data at 0x5c0 (SCCS id) then, by the base
addresses used in `yyparse`: scalars 0x5f6-0x604, `yyexca` 0x606-0x6f9 (122 words), `yyact` 0x6fa (1408
words), `yypact` 0x11fa (379 states), `yypgo` 0x14f0 (55), `yyr1` 0x155e (287 productions), `yyr2` 0x179c
(287), `yychk` 0x19da (379), `yydef` 0x1cd0 (379), the action switch table of `yyparse` from 0x1fce
(32 bit pointers into segment 4, about 318 entries), the `Expecting ...` strings in 0x24c6-0x388d (they are
the parser's `yyerror` texts, one per rule). The tables are the original ones; the grammar can be rebuilt
from them: the automaton gives for every production the accessing symbols (`yychk`) of the states a
reduction pops, so the right hand side of each rule follows. Token names are not in the binary (no
`yytoks`), they follow from `yylex` (return values) and from the action texts. The original `/usr/bin/yacc`
(with `/usr/lib/yaccpar`) runs under z8k-emu and turns the rebuilt grammar into the tables of the binary (see
"Done: parser"); a parser made by another yacc is not equivalent (see "cas on the host").

**To do for the decompilation** (the list of the first analysis; all of it is done now, see the sections
below): the border symbols/ssymtab, the bss layout per module (the module bss
variables are in link order; only 56 addresses are used directly), the intermediate file records
(ifile/p2loop), the grammar from the tables (Plexus has a SysIII `yacc` with `yaccpar` in
`tmp/plexus/cmd/yacc` that can be built locally to regenerate and compare the tables; not for git), and the places that depend on the Z8000 types (16 bit `int`, 32 bit
pointers `seg:off` in nodes and tables; the tables in segments 7-9 become heap arrays on the host; the
intermediate files: the small functions of `ifile` (0x42-0x1d0) write single bytes, words and longs with
`fwrite`, which is good for the host; whether other places write raw structures is not checked yet).

## cas: decompilation (src/cmd/cas)

Method and tools: `compare/cas/check.sh` (compile a module with the original `scc` under the oracle, compare
with the range of `/bin/cas` by `tools/cmpmod.py`), `MODULES` (ranges and state), `ADDRESSES` (names against
addresses), `DATA` (data ranges), `findings.json`/`FINDINGS.md` (the state per function, `host/recon/findings.py cas`), the corpus
(`host/tools/corpus.sh cas`: the `cc -S -O` and `scc -S -O` output of every C source, assembled by both). The work goes in link order; the
aim is the same code and then the same behaviour of the complete program (tested against the original, see "Test of the complete cas"
below: the code comparison alone is not enough); byte identity is not expected.

**The compiler that built cas.** The binary was built by an older scc with `scc -O -c` (the parser without `-O`);
its differences from the shipped scc are listed per module in OLDCC.md. `check.sh` compiles with the shipped `scc -O` (closest),
`parser.c` and `assemble.c` without `-O` (prologues behind the bodies, as in the binary; `cmpmod.py` converts the prologue behind the body back
to the front form and pairs the functions of assemble shifted by the prologue fragments). The names of functions and variables are ours (the
binary is stripped); `cas.h` declares the node layout. `parser.c` is made by the original `yacc -d parser.y` (`y.tab.c` renamed; `y.tab.h`
gives scanner.c its `YYSTYPE`); its data: the tables and strings are the same, but the shipped scc places the strings of a function in front
of the data that follow, the old one at the end of the module, so `cmpdata` reports differences.

`check.sh` does NOT prove the behaviour: it did not show a swapped pair of case labels, undeclared functions that return a long or a pointer
(the result cut to an int), a long argument passed as an int, or a forgotten assignment. These were found by running the program against the
original ("Test of the complete cas"); check.sh helps to find the place when a test fails.

**Done: ifile, nodes, instr, scanner, main, done (code).** Every function was compared with `cmpmod.py` and the remaining differences read by
eye: they are those of the old compiler (the tool cannot hide them all, so its counts of
"differing" functions are not a measure; `nodes` has 6 of 8 and `ifile` 4 of 19 functions identical, the rest
show only such differences). Data (`cmpdata.py`): the order of strings and jump tables differs (D12).

- Node (16 bytes, `cas.h`): `n_type` (unsigned char, 0), `n_next` (long pointer, 2), then a union at 6: a long;
  a word and a long (type 6); a word at 8 (types 7-9); two longs at 6 and 10; or two bytes at 6, 7 and two
  longs at 8 and 12 (type 25). Node types seen: 1 byte value, 2 word, 3 long, 6 word + node, 7-9 word,
  22 (0x16) string (chain of type 1 nodes, the last one in the long at 6), 23-25 operations (the operator
  byte at 7, the operands at 8 and 12); the others are `Unknown expression type`. The pool is `nodes[100]` in
  the bss (0xa382), `nalloc` and `nfreed` (unsigned, data 0x514, 0x512) count the nodes handed out and
  written to the intermediate file; at the end of a statement they must be equal (`Nodes allocated at end
  of statement`), else both are reset.
- Intermediate files (`ifile.c`): two sets of routines with the same shape for the intermediate file
  (`ifile`, bss 0x9630, name in the variable at data 0x32e) and the symbol file (`sfile`, 0x962c, name at
  0x336): put/get a byte, a word (high byte first) and a long (high word first); a failed `fwrite`/`fread` of
  one byte gives `perror(name); done(-1)`. Expressions are written in prefix order: the operator or type byte,
  then the value (1: byte, 2: word, 3: long, 6: word and the node list, 7-9: word, 23-25: both operands). The
  record codes seen: 10 (and four zero bytes, `075e`), 11 + word (the location counter of the current section:
  `lctab[cursec][cursub]`, 12 bytes per section), 15 + word (line number) or 16, 17, 18 for the next 1, 2, 3
  lines (the variables at data 0x38, 0x3a start with 1).

**Done: pst, subr and the tables table1, table2, pstab.**

- Permanent symbol table: 403 entries of 12 bytes `{int tok; char b2; unsigned char n; struct irow *rows; char *name}`
  at data 0x38c2, then the names; an instruction entry has its forms in `rows` (n of them, `itab1`), `tok` is
  the token the scanner returns (62..65 for the four instruction kinds that write a trailer record). The hash:
  `hash(503, name)` of `subr.c` (the characters, folded to one case, go alternately into the high and the
  low byte of a word and every step adds that word: `*p = c; h += k`; the result is `h % n`), the buckets are
  `pbuckets[503]` of `{next, entry}` (the module `pstab`, no code, no SCCS id, between error and jpr in the
  data), the chains run inside the array. `pstlook` compares the name case-insensitively with the stored
  lower case name (`pstcmp`: -1 = different, anything else = equal; the original returns a stale register
  for "equal", the caller tests only against -1).
- `itab1` (684 rows of 6 bytes, base opcode word, offset of the operand template, index into `instlen`, one
  more byte), `opcls` (operand templates, 522 bytes, each ends with 0x12 or 0x1c), `clstype` (30 bytes, the node
  type an operand class needs), `instlen` (162 records `{len; 5 bytes}`). `tools/casgen.py BINARY DIR`
  writes `pstdata.h`, `table1.c`, `table2.c`, `pstab.c` from the binary; scc compiles them to data that
  equals the binary byte for byte (`tools/cmpdata.py`: table1 4152, table2 1572, pst 6860, pstab 4024 bytes;
  only the relocated pointers are not compared).
- Scanner tokens seen (`yylex`): 2 float constant, 3 `.` (location counter), 4 `+`, 5 `-`, 6 `^FS`, 7 `^FD`,
  8 `^F`, 9 `/`, 10 `*`, 11 `^<`, 12 `^>`, 13 `^&`, 14 `^|`, 15 `^X`, 16 `<<`, 17 `>>`, 18 `|`, 19 `:`,
  20 `::`, 21 `#`, 22 `@`, 23 `^S`, 24 `^O`, 25 `{`, 26 `}`, 27 `(`, 28 `)`, 29 end of line, 30 `,`, 31 `=`,
  32 `::=`, 33 `:=`, 34 invalid token, 35 unknown keyword, 36 symbol index (yylval.i), 85 number (yylval.l),
  86 new name, 87 new local name, 88 string, -1 end of file; the others (37 ... 84) come from the permanent
  symbol table (directives such as `.comm` 37, `.extern` 38, `.even` 39, `.odd` 40, `.byte` 41, `.blkb` 44,
  `.bss` 77, `.code` 75, `.data` 76, `.seg` 78, `.nonseg` 79, `.psec` 82, `.addr` 83, `.line` 84, then the
  registers and mnemonics).
- `scanner.c` details: the name path is shared by `~name` (local names, mode 6) and plain names; a name goes
  first to `pstlook`, then to the user symbols (`stlook(name, mode)`); an alias entry (type 3) is followed
  through the itable and masked with `0x7F00FFFF`; `%1F` hex, `%(2)101` binary, `%(8)17` octal, decimal,
  `1.5` / `.5` floats (token 2; `1e5` without a dot is an invalid token); strings `"..."` and `'...'` end at
  the same quote (no check for end of line); operators are matched against a table of 35 `{string, token}`
  with `ungetc` for the characters read too far; `/* */` and `//` comments are skipped (the line counter
  `curline` is incremented there).

**Done: parser (`parser.y`).** The grammar was rebuilt from the tables and the yydebug traces and written as
`src/cmd/cas/parser.y`; the ORIGINAL `/usr/bin/yacc` (run under z8k-emu, `yacc -d`; `/usr/lib/yaccpar` is the
skeleton of the binary) turns it into tables that are identical to those of `/bin/cas` in all 8 arrays
(`yyexca yyact yypact yypgo yyr1 yyr2 yychk yydef`; `tools/cmpyacc.py`, run by `check.sh parser`). That fixes the
rules and their order, the token numbers (declared in increasing order) and the order of the nonterminals:
39 typed nonterminals come first (`%type`, in the order of `parser.y`), then the 15 untyped ones in order of
first appearance. yacc reports 3 shift/reduce conflicts (as for the original grammar: the tables are equal).
- `%union {long l; int i; char *p; struct pst *pp; NODE *np;}`: the scanner returns `yylval.i` (symbol index, token 36),
  `.l` (number, 85), `.p` (names 86/87, string 88) and `.pp` (the entries of the permanent symbol table, 37..84).
  `scanner.c` includes the generated `y.tab.h` for `YYSTYPE`; `yylval` is defined by the parser (yacc writes
  `YYSTYPE yylval, yyval;`; `yyval` is at bss 0xa9c2, `yylval` at 0xa2b6).
- The value stack element is 4 bytes; `yyparse` is the skeleton of `yaccpar` (`yydebug` data 0x1fc6, `yychar` 0x1fc8,
  `yynerrs` 0x1fca, `yyerrflag` 0x1fcc, `yyv[150]`). `yyerror(s)` (0x1ef8): `"yacc stack overflow"` -> `error(4, msg)`;
  `"syntax error"` -> the three lines `Syntax error(s) found / Syntax checking will continue / No object file will be
  created` once (`synerr`); any other text -> `error(3, msg)` and `synrecover()` (skip tokens up to the end of line
  token 29, `yyerrflag = 0`, `nfreed = nalloc`). The actions of the productions that only say `Expecting ...`
  call `yyerror` with that text (about 140 messages, all in `parser.y`).
- Variables of the parser (data): `plist` 0x5f6 (labels waiting for the next statement), `segmode` 0x5fa (`.seg` /
  `.nonseg`), `fpflag` 0x5fc, `fpmode` 0x5fe, counters of rounding / infinity modes 0x600, 0x602 (the second test of
  the infinity case uses the rounding counter: kept), `nameflag` 0x604 (a name was read: its index goes to the
  symbol file with record 0x15), `errmsg[80]` 0x606; bss: `listp` 0xac20, `symmode` 0xac24 (6 local name, 0 other;
  passed as `(unsigned char)`). Node kinds the grammar builds with `mknode2(type, a, b)`: 0x56 address operand, 0x60
  indirect `@r`, 0x61 `expr(r)`, 0x62 immediate `#expr`, 0x63 `r(#expr)`, 0x64 `r(r)`; register nodes
  `mknode2(tok, mknode1(1, regnumber), 0)`; the kind byte at offset 6 of a name node (0 extern/common, 2 `::=`, 3 `::`, 4 `:=`, 5 `:`)
  is set before `defsym` (0x3d90) or the label list.
- Functions of other modules that the actions call (first called by address, now named, see `compare/cas/ADDRESSES`):
  `even` / `odd` (4cda, 4dc4), `setsub` (4bb0), `blkopen` / `blkclose` (4a0e, 4a30: `{` / `}`), `jpr` (84fc, jpr / callr), `exprtype`
  (4ecc), the operators of `expr.c` (`opshort opseg opoff opadd opsub opshl opshr opand opor opxor opmul opdiv opneg opplus`), `dotval`
  (4df6, the value of `.`).
- Code check: `cmpmod.py` on `parser.o` (compiled WITHOUT `-O`, as `yyparse` has the prologue behind the body there):
  the sequence of the 283 calls of the module is identical to the binary (checked by a script, only the names of
  `yyerror`/`synrecover` differ), the remaining differences are those of the old compiler (D2, D3, D5, D6, D10). Data: the tables are equal, the strings are the same set; the layout
  differs (D12), so `cmpdata.py` shows differences for this module.

**Done: symbols (`symbols.c`, 3d90-4579).** Ten functions; names are ours. A name in the grammar is a node of
kind 7-9 whose word at offset 8 is the index of the symbol in the symbol table (`stabp(idx)`, `struct sym`:
`s_0` word, `s_2` long, `s_type` byte 6 (0 unknown, 1 defined, 3 alias of a reserved word), `s_7` flags byte 7
(bit 0, bits 1-2 = scope 0/2/4/6), `s_8` index of the itable entry, `s_12` block level of the definition); the
value is in the itable entry (`itabp(s_8)`: `s_0` = `section << 8 | subsection`, `s_2` the value).
- `defsym(np, val)` (3d90): `Unknown symbol`; an already defined symbol: a kind-0 name (extern) only counts `nfreed += 2`;
  scope 6 (local, `:=`) in the same block level -> `Symbol redefined`, in another level a new generation of the
  symbol (`stenter(s_2, 6)`); other scopes -> `Symbol redefined`. Records 0x14 + word go to the intermediate file, and to
  the symbol file for a new symbol. Then a switch on the expression type (`exprtype`): 3 constant (value into the itable
  entry, kept if not larger when redefined), 1 relative to another symbol (copy of its `s_0`, value `evalint(val)`),
  0 and 4-7 `Invalid assignment`. `s_0` is taken from the pair table `lcaux[cursec][cursub]` (bss 0xac26, stride 4).
- `defalias` (4084, `:=` with a reserved word): type 3, the itable entry holds the pointer to the permanent symbol.
- `symval(idx)` (40f4) (a relocatable symbol carries its section in bits 24-30), `isdef(idx)` (4184: type 1, scope
  bits set, bit 0 clear), `symreloc(idx)` (41d6: relocation word of a symbol in an expression: scope 0 gives
  `index << 4 | 8` (`| 9` in the high word with `.seg`), scopes 2/4/6 add 2/4/6 for the area 0/1/2 (`Unknown area`) and with
  `.seg` the section byte; `Unknown scope`; a statement `v != 0;` without effect is in the binary).
- `defcomm(size, list)` (4312, .comm: `Invalid constant` unless the size is constant, then `defsym` for every name),
  `deflabels()` (4368: gives the labels of `plist` the value of the location counter, `plist = 0`),
  `putstabn/putstabp/putstabr` (43d4, 4472, 44ee: records 0x2a, 0x2a, 0x2b with the quoted string and the node
  operands in the symbol file).
- Variables seen: `blklevel` (data 0x54e0, nesting level of `{ }`, max 10), `cursec` 0x6bb2, `cursub` 0x6bb4.
- Check: every function compared with `cmpmod.py`; the remaining differences are those of the old compiler; the
  strings are the same set, the data layout differs (D12).

**Done: ssymtab (`ssymtab.c`, 457a-4b3d).** The three tables of the user symbols in the segments 7 (symbols, `struct sym`),
8 (itable, the values) and 9 (names) grow by `ssgbrk(seg, 0x400)` (`perror("symtab" / "infotab" / "namtab")` and
`done(-1)` when that fails); the first 0x30 bytes of a segment are not used, an index is the offset less 0x30 (0 = none).
- `stalloc(n)`, `italloc(n)`, `namalloc(s)` (457a, 4618, 46b6): bump allocators with the variables `stoff stlim itoff itlim
  ntoff nmlim` (data 0x54e2 ... 0x54ec, start 2 and 0x400); `stabp(idx)`, `itabp(idx)` (4772, 4788): index to address, 0 gives 0.
- `stenter(name, mode)` (479e) makes a symbol: a new hash chain head (10 bytes) or a chained entry (16 bytes: `s_14` =
  next, `s_7 = 8`); mode bits 1-2 = 6 (local, `~name`) put it on the list of the block (`blkstack[level-1]`, `s_10`
  = next of the block, `s_12` = block level, `s_7 |= 6`); an empty name always gets a fresh entry. `hashtab[1000]`
  (bss 0xb83a) holds the index of the first symbol of each `hash(1000, name)`, `blkstack[10]` (0xb826) the first local
  symbol of each level; `blklevel` starts with 1.
- `setsym(idx, type, kind)` (4926): `s_type`, `s_7 |= kind`, and an itable entry of 6 bytes (types 1, 3, 4) or 12
  (type 2) whose index goes to `s_8`. `stlook(name, mode)` (4996: `mode` unused) follows the chain (`s_7 & 8`, `s_14`)
  and compares the names. `blkopen()` (4a0e: `Nesting too deep` at level 10), `blkclose()` (4a30: takes the local
  symbols of the block out of their hash chains again).
- Check: all functions compared with `cmpmod.py` (the remaining differences: D13, the order of code from tail merging
  in `stenter`, scratch registers); the strings are the same set (D12).

**Done: locntr (`locntr.c`, 4b3e-4ecb).** Nine functions. `lctab[cursec][cursub]` (bss 0x9634) is the location counter of
each section (up to 255, `setsec`: `Too many segments`) and subsection (0 code, 1 data, 2 bss); the variables `cursec`
(data 0x6bb2, starts 0), `cursub` (0x6bb4, starts 1), `nsect` (0x6bb6, starts 1).
- `locadv(n)` (4b3e): `Segment overflow` when the counter would pass 0x10000, else adds n. `setsub(n)` (4bb0), `setsec(n)` (4cb4).
- `secname(np)` (4bbc, `.psec name`): a known section name (symbol type 4) selects its section (record 0x29 + number),
  an unknown one (type 0) becomes section `nsect++` (symbol type 4, kind 2; the itable entry holds `nsect<<8|1` and the
  number), anything else is `Invalid section name`; `.psec` without a name is `setsec(0)` and records 0x29, 0.
- `even()` (4cda) and `odd()` (4dc4): `locadv(1); iputloc()` when the counter has the wrong parity.
- `endpass1()` (4d10): for every section the three subsections are made even (records 0x29, section, then 13/12/14 for
  data/code/bss), then the current section and subsection are selected again.
- `dotval()` (4df6, the value of `.`): a fresh unnamed symbol (`stenter("", 0)`, type 1, kind 5) whose value is the
  location counter, returned as a name node. `setdot(np)` (4e6a, `. = expression`): for a type 1 expression the
  counter is advanced by the difference (`locadv`), then `iputloc()` and `nfreed += 3`; other types are ignored.
- Check: every function compared with `cmpmod.py` (the remaining differences: D2, D3, D4 in `setsub`, D6 in `endpass1`); the strings
  are the same set.

**Done: expr (`expr.c`, 4ecc-5f31).** Eighteen functions. An expression is a tree of nodes: constant (type 3, value in the
long at 6), name (type 7, the symbol index at 8) or operation (type 25: `c1` type of the result, `c2` operator, `l1` and
`l2` the operands). Operators: 0x1A +, 0x1B -, 0x1C *, 0x1D /, 0x1E ^<, 0x1F ^>, 0x20 ^&, 0x21 ^|, 0x22 ^X,
0x23 `| |` (short segmented address), 0x24 ^O (offset), 0x25 ^S (segment). The parser calls the `op...` functions; they fold
constants and build a type 25 node for the rest, which `exprval`/`exprreloc` evaluate in pass 2.
- `exprtype(np)` (4ecc) gives the type: 3 constant; a name: 7 undefined, 6 not a plain symbol, 4 external, 1 defined;
  an operation: its `c1`. Types seen: 0 (operand not known yet), 1 relocatable, 3 constant, 4 external, 5 short address, 6
  invalid (`Invalid expression type ...`), 7 undefined. `evalint(np)` (4f52): a name, or name + constant, as an int
  (`Must be simple expression`).
- `opadd`/`opsub` (5ccc, 59fc; `opplus`, `opneg` call them with a zero constant): constant + constant is folded
  (and two nodes are given back: `nfreed += 2`); relocatable/external/undefined plus or minus a constant keeps the
  operation node and folds the constant into its right operand (`(x + a) - b` becomes `x + (a - b)` or `x - (b - a)`); two
  relocatable operands of type 1 are evaluated with `symval` and give a constant (`Invalid addition expression` /
  `Invalid subtraction expression` for the rest). The binary operators `opmul opdiv opshl opshr opand opor opxor`
  need two constants (`Both sides of ^X must be constants`), or an operand of type 0 (then a node is built); each checks
  the type of the right side first (`Invalid expression type for right side of ...`).
- `opshort`, `opseg`, `opoff` (`| |`, ^S, ^O): a constant gives `((v >> 16) & 0xFF00) | (unsigned char)v`, `(v >> 16) & 0xFF00`,
  `(unsigned char)v` (the last one is passed as an int to `mknode1`, whose second argument is a long: the high word of the argument
  is whatever rr4 holds); other types give an operation node (the result type: 1 and 4 become 5, 0 and 7 become 0).
- `exprval(np)` (50b6, pass 2): the value of a type 1 or 4 operation (`symval(idx)` plus or minus the constant), of
  type 5 (`| |`: `Value too large` warning when the offset does not fit in a byte, ^O the offset, ^S the segment);
  `Undefined symbol` for 0 and 7, `Erroneous expression type` for 6. `exprreloc(np)` (4fb2): the relocation word
  (`symreloc`) of type 1 and 4, and for type 5 the flags 0x20/0x02 (`| |`), 0x10/0x01 (^S) depending on bit 3 of the
  relocation of the operand; ^O only tests it (no effect). It counts the short operators in `shortop` (bss 0xc00a, tested and
  cleared in assemble.c).
- Check: all functions compared with `cmpmod.py`; `opneg` and `opplus` are identical, the others show the differences of
  the old compiler (D2, D3, D4, D6, D10); the strings are the same set; the four jump tables (data 0x6c22-0x6c9f) are there (D12).

**Done: p2loop (`p2loop.c`, 5f32-6393).** Three functions, the loop of pass 2. `pass2()` (5f32) calls four initialisations of the
object file and the code generator (`symadjust` 0x6cb2, `ohdrinit` 0x6394, `osymout` 0x676a, `ohdrput` 0x6634), sets `cursec = 0`, `cursub = 1`, `curline = 1`, reads the
tags of the intermediate file with `igetb()` until 0xF0 and calls `p2tag` and `chknodes()` for each; at the end it
writes the last listing line (`-l`) and, without semantic errors, the object file (`ofinish` 0x6b96). `p2tag(tag)` (5fc2) is a switch over
the tags: 15 line number (`curline = igetw()`, listing line 0x94d4 with `-l`), 16/17/18 the next 1/2/3 lines, 11 location
counter (`igetw() + lcaux[cursec][cursub].la_0`; in code and data the gap to the counter is generated by 0x6da6, with the
listing switched off meanwhile, in bss the counter is set), 1/2/3 a byte, word or long element (`genb`, `genw`, `genl`), 10 an
instruction (`asmins` 0x742a), 12/13/14 the subsection 0/1/2, 41 the section (`setsec(igetb())`, subsection 1), 6 a repeat
record (`p2rep(igetw())`), 7/8/9 an operand from a name (`mknode7(igetw())`) and 23/24/25 an operand read by
0x7fee, given to 0x6fba/0x70b0/0x71c2 (7 and 25, 8 and 24, 9 and 23 are pairs), 20 a word that is skipped, 38/39 jpr (0x89c2);
every other tag is `Unknown tag in intermediate file`. `p2rep(n)` (6262) reads the tag of the element that follows
and does the same n times (elements 1/2/3 with the count as the third argument, 7/8/9/23/24/25 in a loop), then `nfreed = nalloc`.
- Variables: `subsw` (data 0x72ec; set on every change of the subsection, tested and cleared in gen.c), `savelflag` (0x72ee).
- Check: all three compared with `cmpmod.py`; `pass2` is identical, the others differ in the old compiler's way (D2, D3, D6, D8); data
  and strings are equal in size (536 bytes) and content.

**Done: ofile (`ofile.c`, 6394-6da5).** Eight functions; the source includes `<s.out.h>`; the sccsid is `@[$]/as/as/ofile.c`.
- `symadjust()` (6cb2, the first call of pass 2): walks the symbol table (entries of 10 bytes, 16 for chained or local ones) and adds
  to the value of every defined relocatable symbol the sizes that precede it: data symbols the size of the code of their section (only
  with `.seg`), bss symbols the size of the data and (with `.seg`) of the code.
- `ohdrinit()` (6394): the header `hdr` (bss 0xc08e; magic 0xE607 with `.seg`, else 0xE711), the segment table `segtab` (16 bytes per
  section, `calloc`, error `segment table`) and a table of two longs per section `seektab` (`seek offset table`) are made from the
  location counters, which are cleared; `s_imsize` is code + data, `s_bss` the bss, `imoff` (0xc00c) = `s_segt + 24`. `ohdrput()` (6634)
  writes the header and the segment table at the start of the output file.
- `osymout()` (676a, reads the symbol file of pass 1): for the records 0x14 (a symbol) and 0x15 (a use; with `-u` an undefined one becomes
  external) it writes an s_nlist entry per symbol (not for local symbols, scope 6, and without `-d` not for scope 4);
  value = value | section << 24 for relocatable ones; `symtype()` (66cc) gives the type byte (1 abs, 2 code, 3 data, 4 bss, + 0x20 external, 0x20
  alone for an undefined symbol, whose value is cleared). The records 0x2a/0x2b (stabs, `stabout`, 6952) hold a string and constant
  expressions (value, section, type) and are written only with `-d` (`Stab field must be constant`). `nlwrite()` (6ad6) writes
  an entry: a name of more than 8 characters is stored with the length byte `(len+1)|0x80` and takes `(len-7)/14 + 2` entries of 14 bytes.
  `hdr.s_syms` = number of entries * 14.
- `ofinish()` (6b96, after the object code was written): appends the relocation file and the osym file, word by word, to the output file.
- Variables (bss): `imoff` 0xc00c, `stabname[128]` 0xc00e, `hdr` 0xc08e, `seektab` 0xc0a6, `nl` (the entry being written, with 128 bytes for the name) 0xc0aa, `segtab`
  0xc138; `shortop` (0xc00a) belongs to expr.c.
- Check: all functions compared with `cmpmod.py` (`ohdrput` and `ofinish` identical, the rest D2, D3, D6, D8); the strings are the same set.

**Done: gen (`gen.c`, 6da6-7429; the end was 729d before: `seekout` runs on to 7424 and `assemble` starts at 742a).** Eight functions that
write the object code; `fwrite` errors are `perror(outname)` (the relocation file: `perror(rfname)`) and `done(-1)`. In bss (`cursub == 2`)
`Bss cannot be initialized`; a changed subsection (`subsw`) first calls `seekout()`.
- `genb(c, a, n)` (6da6): n bytes c to the object file; if the location counter is odd the relocation word a goes to the relocation file; with `-l` the
  listing is told (0x941c); then `locadv(1)`. `genw(w, a, n)` (6e9a): n words and each time a relocation word, listing 0x93ec, `locadv(2)`;
  `genl(l, a, n)` (6f66): n times two words (high, low).
- `genlop(np, flag)` (6fba, a long operand): a number (with `.seg` and while `genaddr` runs the segment bit 0x80000000 is set), a name
  (`symval`, `symreloc`) or an expression (`exprval`, `exprreloc`; with `shortop` set only a word is written). `genwop(np, flag)`
  (70b0, a word operand, types 2 3 0x13, 7 8, 0x18 0x19; bit 0x8000 with `.seg` and flag; range check 0x7fae with the mask 0xFFFF0000), `genbop(np, flag)` (71c2, a byte:
  1 3 0x13, 7 9; mask 0xFFFFFF00). In `genbop` a `break` is missing before `default`: a name always gives `Must be number or relative address`
  (and, if its relocation word is not 0, `Bad relocation bits` before that); the binary has it so. `genaddr(np)` (7192): `addrflag++`, `genlop(np, 1)`
  with `.seg`, else `genwop(np, 1)`.
- `seekout()` (7286): positions the object file at `seektab[cursec].sk_off` (subsection 0) or `.sk_end` (subsection 1) + `imoff` + counter, and the relocation
  file at the same offset without `imoff` and with the counter rounded down to even.
- Variables: `addrflag` (data 0x75ee).
- Check: all compared with `cmpmod.py` (`genw` identical, the others D2, D3, D6, D8); the strings are the same set; the jump tables of the original are fewer
  (the old compiler uses compare chains for up to 3 cases, D6), so the data of this module is larger when rebuilt (D12).

**Done: assemble (`assemble.c`, 742a-7fed; compiled without `-O` like the parser: the prologues are behind the bodies).** Pass 2 assembles an instruction.
A record 10 of the intermediate file points to a row of `itab1`. `asmins(row)` (742a): `opcls + row->ir_cls` is the list of operand classes up to 0x12 or
0x1C; every class reads operands with `getop(n)` (829e, getops.c) into `ops[0..3]` (bss 0xc13e): 6/12/13 two operands; 8 the low 4 bits of the value;
17 the value `>> 4`; 9/10/11 a relative address (`asmrel(n, pc, class)`, pc = counter + length of the instruction); 0x1C one more operand. Then
`asmword(row)` (75ee) assembles the words: `instlen[kind].x[0..4]` are field codes: 1 ... 8 and 0xff take bits of the opcode word of the row (8 bits >> 8,
4 >> 12, 4 (>>4)&F, 4 &F, bit 7, bit 3, 2 bits >> 6, 7 bits >> 9; 0xff all 16), 9 goes on with the next descriptor; the other codes go to `asmfield(code)`
(774e): 14-18 and 21-23 (value less 1), 61-63 (value 0-7), 73/74 (value * 5 - 1) a 4 bit register field (`asmreg`, 7eb8, range check, `putbits(4, ...)`),
26-28 `genbop`, 29-31 `genwop`, 32-34 `genaddr`, 36/37 `genlop`, else `asmimm(code)` (7964): immediate fields of 1 to 16 bits made from the constants of
operands 0 and 1 (and 2, 3): masks, negation, `Operand too large`; then `asmfix` (7c2c, fixed fields 4 bits 0 15 14 2, 8 bits 0 0xff, 1 bit 0 1, 2 bits 0,
16 bits 1) and `asmfix2` (7ce6, 8 bits 0x8e 0x8f 0x0f 0x4f, 4 bits 4 8 0 12; else `Unexpected tag in intermediate file`).
`putbits(n, v)` (7f2c) collects the bits into `word` (bss 0xc13c; `nbits`, data 0x7716): more than 16 bits give `Too many bits assembled for word`, a full word is
written with `genw`; `rangechk(v, mask)` (7fae): `Value too large` (a warning) when neither v nor -v fits the mask. `asmrel` (7d84) turns a symbol or expression
operand into a node of type 0x13 holding the distance to the instruction (class 9 in words, 10 in bytes, 11 backwards in words; `Mixed relocatable and
absolute`, `Must be relative address`). The operand nodes are given back after the instruction (`nfreed++`, `ops[i] = 0`).
- Check: `cmpmod.py` pairs the functions of this module shifted by the prologue fragments (the labels in its list are those of the prologues), so its
  per-function counts are only a guide; the sequence of the 86 calls and the set of strings are identical to the binary.

**Done: getops (`getops.c`, 7fee-83ff).** Four functions that read operands. `igetexpr()` (7fee) and `sgetexpr()` (8146) read an expression in prefix
order from the intermediate file or the symbol file (tag 3 a long, 7 a name: `isdef` gives a constant node of its value, else a name node;
26 ... 34 two operands for `opadd opsub opmul opdiv opshl opshr opand opor opxor`, 35/36/37 one operand for `opshort opoff opseg`).
`getop(n)` (829e) reads operand n of an instruction from the intermediate file into `ops[n]`: tag 1 a byte, 2 a word (unsigned), 3 a long, 7/8/9 a name
(constant if defined), 23/24/25 an expression; else `Unexpected tag in intermediate file`. `sgetnode()` (8358) does the same for a node of the symbol file
(tag 2 gives a signed word; `Unexpected tag in symbol file`). Names: ours; the sccsid is `@[$]/as/as/getops.c`.
- Check: `cmpmod.py` differences are D3, D6 and D11 (the old popt shares the call of `mknode1` and the store into `ops[n]` between the cases, the functions
  are 20 instructions shorter); the strings are the same set.

**Done: error (`error.c`, 8400-84fb).** `error(n, msg)`: 1 a warning (`Warning: line %d: `, then the message as a format; returns 0), 2 an error of the
program (`Fatal error: line %d: `; only the first one of a line is printed, `lasterr` data 0x7d78 holds that line; `semerr++`; `nfreed = nalloc`
drops the nodes of the statement), 3 a syntax error (`Syntax error: line %d: `, `lasterr = curline`), 4 `Immediately fatal error: line %d: ` and `done(-1)`.
The messages go to `stderr` with `fprintf`. Check: one function, the differences are D3 and D6, the strings are the same set.

**Done: jpr (`jpr.c`, 84fc-89c1).** `jpr(tok, list)` (parser: `jpr`/`callr`, tok 0x50 jpr, 0x51 callr) looks at the operand list: nodes of type
0x36 are condition codes (counted in `ncc`; with callr `Invalid operand combination`), type 0x56 an expression, which must be a name or
name+/-constant (otherwise `jpput`, or `Expressions used in jpr must be constant`). With a known label (exprtype 1) `jprange` (8734) decides:
d1 = value of the label - location counter + offset, d2 = d1 less the growth of all jpr entries since the definition (`lcaux[][].la_0` minus
`sym->s_0`, times 2, 4 with `segmode`). jpr: -254 ... 256, callr: -4092 ... 4098. Both in range: 0 = `jrput` (jr/calr by `putins`), none: 1 = `jpput`
(jp/call), one: 2 = undecided. Undecided (or label not known): `jprnew` (8640) makes an itable entry `struct jent` (14 bytes: +0 `cursec<<8 & cursub`
(sic, `&`), +2 location counter, +4 symbol, +6 offset, +10 previous entry, +13 tok), counts `la_0++`, chains it in `la_1`; `jprput` (88ac) writes
tag 38 (jpr) or 39 (callr), the index, 2/1 (with/without condition) and both fields of every operand node to the intermediate file (read by `fn89C2`
in pass 2). Check: 6 functions; differences D3, D4, D6, D7, D8, D12 only; the strings are the same set (SCCS id 1.2 03/24/83).

**Done: jpr2 (`jpr2.c`, 89c2-8af3).** `jpr2(tag)` (pass 2, tags 38/39 of `p2tag`) reads the entry index and the condition flag, then looks at
`j_12` of the entry (set by the second pass logic when the jump became long): long = `jp`/`call` (`asmins` of row 4 of `jp` with a condition, else row 1;
`call` row 1) and `la_0` of the location counter grows by 4 (2 without `segmode`); short = `jr`/`calr` (row 1 with a condition, else row 0).
(`j_12` is set by `optim` at the end of pass 1, see below.) Check: one function, the differences are the address calculation of `lcaux[][]` (D3 class).

**Done: optim (`optim.c`, 8af4-92f5).** `optim(sub, sec)` (main calls it for every section with sub 1, 0, 2 at the end of pass 1) decides the length of the
undecided jpr/callr entries (`struct jent`, chained newest first through `j_10`, `jn = lcaux[sec][sub].la_0` of them). It gets a new segment
(`mkseg` b4e2, system call 55) of `(jn + jcap) * 6` bytes, `jcap = 2 * jn`: `jtab[jn]` of 6-byte records (`jr_0` distance, `jr_2` list) and behind it the room for list
entries (`newrec` 8c6e takes them, and grows by 0xC00 bytes with `ssgbrk` and `jcap += 0x200` when it is full; error `jump optimization`).
`jdist` (8e72): distance d1 of the entry to its symbol now, d2 with all entries between made long (2 bytes each, 4 with `segmode`);
a symbol that is not defined (or not relocatable) makes the entry long (`j_12 = 1`, distance 0x1004); both in range (jpr -254 ... 256, callr -4092 ... 4098)
gives 0, otherwise d1. `jdeps` (8cfa) puts, for each entry with a distance not 0, its index into the list of every entry in between (those that move the target).
`jiter` (8ffc) repeats until nothing changes: an entry out of range becomes long (`j_12 = 1`) and the distances in its list grow by 2 (4 with `segmode`) away from zero.
`jsum` (916a) makes `jadj[i]` the sum of the growth of the entries up to i (`jadj` overlays `jtab`), `jsymadj` (922e) adds `jadj[s_0 - 1]` to every label of the section and
subsection (symbol table walk, 10 or 16 bytes per symbol), at the end the location counter grows by `jadj[jn - 1]`. `la_0` and `la_1` are cleared.
`jpr2` (pass 2) then reads `j_12`. Check: 8 functions, the differences are D3, D4, D6, D7, D8, D11 and the `lcaux`/`lctab` address calculation; the strings are the same set.

**Done: listing (`listing.c`, 92f6-9693).** The listing (`-l`) is written in pass 2 to `listf`: a line is the location counter (`%04x `, only at the start of a line,
`lcol` is the column, 1 = start), the code (`lstb` a byte `%02x`, `lstw` a word `%04x`, then `lstflag`: `* ` relocatable (flag bit 3), `' ` symbolic (bits 1, 2), else two blanks)
and, behind column 19, the line number (`%5d `) and the source line (`lstline`, read from stdin, which was reopened, with `getc`/`putc`). A line of code that is
longer than 16 columns gets its source line at once (`lstend`, `lnl` counts the lines of code that wait); `lstsync(n)` (called when the line number changes) prints
the source lines up to n, `lstrest` the rest of the file at the end. `listhead` writes the head `LOC    OBJ CODE    STMT SOURCE STATEMENT`; `copyfile(dst, dname, src, sname)`
copies stdin to the temporary file with `fread`/`fwrite` (main). The variable at 0x95d4 that it clears and tests is `errno` (libc).
Check: 10 functions, `copyfile`, `listhead`, `lstw`, `lstend` identical, the rest differs by D3, D7, D8 and the inline `getc`/`putc` layout; the strings are the same set.

**Link of the complete cas.** `make` in `src/cmd/cas` links with `sld -i -e start -z -Mt4 -Md5 -Mb5 /lib/scrt0.o <modules in the order of MODULES> -Md7 stable.o
-Md8 itable.o -Md9 ntable.o -Md5 /lib/slibc.a -o cas` (the original was linked with `-s`; `make install` strips). Measured: the text is 46848 bytes like the original; `-z` gives the header flags 0x21 (STRIP, 7FSTK: stack in
segment 127, no stack segment in the table); without `-Mb5` the bss goes to segment 1, without the second `-Md5` the data of `slibc.a` go to segment 9. The three
table modules (`stable.c`, `itable.c`, `ntable.c`, sccsid ids from the binary) consist of the id and `char x[1024] = {0}`: id (48 bytes with padding) + 1024 =
1072 bytes, 1280 with the click, as in the original (`ssymtab.c` starts at 0x30 and grows the segment by 1024 bytes). The bss variables that no module defined
yet: `lctab[256][3]` (long, 9634) and `lcaux[256][3]` (struct of two ints, ac26) in `locntr.c`, `shortaddr` (a234) in `instr.c`; the variable at 0x95d4 is libc's `errno`.
data 38906 / bss 12294 against 38360 / 12328 of the original: the shipped scc lays out strings and alignment differently (D12), no difference in contents.

**Test of the complete cas.** Method: the original `/bin/cas` (z8k-emu) and the rebuilt one assemble the same source, messages (stderr, return code) and object must be equal;
scripts in `compare/cas/test/` (README there). Used: (1) every opcode that `tools/z8k.py` decodes (37308 nonsegmented, 30444 short segmented, 30388 long segmented), written as
source; lines that the original refuses are removed and both runs are compared; (2) about 346 000 operand patterns for the mnemonics that z8k.py does not decode (EPU,
block and flag instructions), nonsegmented and segmented; (3) jr, djnz, dbjnz, calr, ldr/ldar, jpr, callr at 23 distances (0 ... 3000 words) and chains of up to 80
jpr at the limit of the short form (jpr.c, jpr2.c, optim.c); (4) 228 assembler files made by `cc -S` and `scc -S` from src/cmd and src/lib/libc; (5) the options -l -d -r -t -i -m -v -^
on 38 of these files (380 runs; for -i only the length of the intermediate file is compared, it holds addresses of the tables; after a semantic error only the messages, the
listing then shows leftovers of memory in the original too). Result: no difference. The 16 usable files of the kernel and library sources (the others are PLZ/ASM, which the
original does not accept) are equal too.
The Z8000 disassembler of the owner (`/mnt/share/git/Z8000-Disassembler`, GPL, not copied) has lists of all valid opcodes with text (`VERIF/`); as a check of z8k.py: mnemonic and length
agree for all 36253 nonsegmented rows; in the segmented lists 184 rows of res/set/bit with `@rr` are wrong in the list (made before the owner's fix; z8k.py rejects them, the original
cas gives the other encoding).
Faults that the tests found and that `cmpmod.py` had not shown (it compares calls, constants and stack slots, not the meaning of a case label or the type of a result): `putins`
(trailer of the EPU instructions: token 62 -> 0, 63 -> 4, 64 -> 3, 65 -> 1; the jump table of the original, not the order of the cases, decides), `asmword` (the codes 9 = whole word and
0xFF = next row were swapped), `cas.h` (`symreloc`, `italloc`, `stalloc`, `namalloc`, `mkseg`, `ssgbrk` must be declared: an implicit int cuts a long or a pointer), `asmins` (`asmrel` takes
a long: `(long)(unsigned)`), `symtype` (an external symbol gets its number `n`), the file `listing.c` (`errno`). Lesson: a function that returns a long or a pointer needs a declaration, an argument
must have the type of the parameter (K&R), and the case labels of a switch with a jump table are read from the table (`tools/swcmp.py` compares the switches of two programs).
Not equal, because the original has undefined behaviour there: (a) more than one semantic error in one statement with an expression (`.word 1^>Lab,1^>ext`): `error()` returns a long
whose low word is whatever `r3` held (the original) or `curline` (the shipped scc), the parser uses it as a pointer; (b) `"\%4"` or `"\%"` (less than two hex digits): the scanner goes
past the end of the string, the original ends with `Out of nodes`, the memory behind `nodes[]` differs; (c) the original itself does not terminate on a syntax error in the last statement
of a file and on some tokens (`<<`, `^$`, `5|3`); the test `exp.py` therefore leaves out the statements that hang the original.

### /bin/cas byte-identical (2026-11-14)

`make` in `src/cmd/cas` (sccvc, `src/lib/slibc-v11.a`), stripped, is byte-identical with `/bin/cas`; checkall counts it (`OPEN` is
empty). What the last steps were: jpr by two switches of the vc spopt (`OLD_D50`, `OLD_D51`, `host/OLDCC.md`); the libc part
by the way its members were made: the cut members `src/lib/oldslibc/NAME/0_2.s` are assembled by the shipped `cas` (the libc of
/bin/cas has bit 31 of its address constants clear, the modules of cas itself have it set), `errlst` is compiled by sccvc (both
pointer tables in front of the strings), and the commons `_rc` (printf) and `__pfile` (doprnt) get their addresses in the order
of the symbols of printf.o (`.comm 2,_rc` first). The way to jpr: `host/OLDCC_LOG.md` ("cas jpr"), the scripts in `host/recon/poptveto/README.md`.

## cas on the host (`host/cas`)

`host/cas` is the cas assembler for Linux: the decompilation of `src/cmd/cas` moved to a 32/64 bit host and to ANSI C (see `host/cas/README` for what changed: 16 bit
types where the width shows, nodes and symbol tables without pointers in longs, big endian binary files, `mkstemp`). Same options, messages, return codes, objects and
listings as `/bin/cas`. Checks: the corpus `compare/cas` (`host/tools/corpus.sh cas`: the original, the build of `src/cmd/cas` and the host build on the same inputs; the inputs are the same
every time, see `compare/cas/test/README`): all opcodes of the three address modes (`casgen.py`), operand patterns, jumps at 23 distances, the 230 compiler outputs and the fixed
sources `compare/cas/test/jpr/*.s` for the decision of `jpr` and `callr`, each also with the options `-l -d -r -t -i -m -v -^`. 643 of 643 inputs identical for both candidates.
`compare/casold` runs `host/cas/casold` against the old cas of `src/cmd/cas/old` (installed as `/lib/old/cas` of OLDROOT; there is no original binary of the old cas) on the same inputs
and on `old_block.s`, `old_max.s`, `old_label.s` (the rules of D17): 649 of 649 identical. The fixed sources were chosen with gcov and mutants of the host source (the thresholds of
`jdist`, `jiter`, `jdeps`, the growth in `jprange`: found; three mutants of the `d2` limits in `jprange` were not found, probably because the entry is then decided in `optim` and the object is the same; line coverage `jpr2.c` 100 %, `jpr.c` and `optim.c` all lines except the failure paths of `malloc` and the error of a non-constant operand).
A source on which the original does not terminate, or whose result depends on leftover memory (`jpr eq` without a target), is no input.

Earlier results (the scripts `rel.py`, `exh.py`, `opts.py`, `exp.py` are replaced by the corpus): `rel.py` 48 files, no difference; `exh.py` ns/ss/sl (all opcodes of the three address modes) no difference; `fz`/`fzs` (about 346 000 operand patterns)
differ only in lines `jpr cc` without an address (undefined in the original); `opts.py` on the 228 compiler outputs, 10 option sets each, 2280 runs, no difference;
about 600 single statements (scanner, numbers, strings, comments, nesting depth, expressions, directives, stab records) and 570 random files compared with the original:
one difference (a statement with `\` after a name: another one of the `error` rules). ASAN/UBSAN over 4800 random files (earlier state) and 1100 files with the final code (`parser.c` built without the object-size and bounds checks: the yacc driver uses `yys - 1`): no report, no hang.

Findings of this work:
- **A yacc of the host is not enough.** bison does not use a default reduction in a state that can shift `error`; the yacc of WEGA does. So a syntax error at the start of
  a line is found before `lineinit` is reduced (bison: rule `line: error`, "Expecting beginning of line") or after (WEGA: `stmt: error`, "Expecting beginning of program").
  `host/cas/parser.c` is therefore made by the original yacc under z8k-emu (`mkparser.sh`) and kept in the repository. The stack of its driver has 150 entries: a list of
  75 elements gives "yacc stack overflow", the same limit in both programs (74 elements pass).
- **Value of a rule after a syntax error.** The original goes on with the stack leftovers; in practice a symbol that was assigned such a value stays undefined (e.g. `x:= ^o .data` and `x` in the next line is still a new name). `host/cas` gives these rules a node of the invalid type 6 (`synnode`); a constant 0 defined `x` and changed the next syntax error. Strings: a NUL inside a string is a character, the scanner passes the length (`toklen`).
- **Pool of nodes.** The original goes on counting `nalloc` behind `NNODES = 100`; after "Out of nodes" the pool stays full and the next statement fails too. A
  syntax error before the first token of a line (`line: error`) allocates no node, the pool is not emptied by it.
- **`opoff` of a constant** in `src/cmd/cas/expr.c` had a cast `(unsigned char)` that the binary does not have in effect : fixed there. In the binary the value of `^O n` is `n`
  (`.word ^O %12345` gives %12345 and `Value too large`): the original passes the argument `(unsigned char)` of a long as a word in `r6` and does not set
  `r4:r5`, from which `mknode1` takes its long `val` (K&R call without a prototype); `r4:r5` happen to hold the number just read, except under `-^`
  (`^O 5` gives %9028). `opoff` therefore calls `mknode1(3, np->n_u.l)`; the shipped scc compiled the cast to another garbage value.
- Shifts: the count is the low byte of the right operand as a signed number, a negative count shifts the other way, 32 or more gives 0 (or the sign for a left shift of a
  negative number); `x/0` is `x` (unsigned division by the library routine). Measured in the original.
- Not reproduced, undefined in the original: the values after an error message in the same statement, `jpr cc` without address, `^O n` with the option `-^`, a string
  or comment that is not closed at the end of the file (the original does not terminate; the host stops), `}` too many.

## ar on the host (`host/ar`)

`host/ar/ar.c` is the WEGA `ar` for Linux, derived from `src/cmd/ar.c`: same commands (`rdxtpmq`),
options (`cuvnbail`), messages, exit codes and archives. `make -C host/ar check` runs 79 commands
(`compare/ar/cases/scenario`: create, replace, update, delete, move, extract, print, list, quick append, position
options, error cases) with the original `/bin/ar` under z8k-emu and with `host/ar/ar`, in five time
zone settings, and compares output, exit codes, archives and extracted files; also `tv` of the
shipped `libc.a` and `slibc.a`. All identical.

- The 26 byte header (`name[14]`, big endian `date`, `uid`, `gid`, 16 bit `mode`, 32 bit `size`) and
  the magic `FF 65` are packed by hand; widths of the Z8000 are kept where visible (uid/gid are
  signed chars, dates 32 bit).
- `tv` prints with the WEGA `ctime`, not with the host's: `host/tools/lib/wctime.c` is a port of
  `src/lib/libc/common/gen/ctime.c`. Without `TZ` the time zone is EST5EDT with the US rule of that time
  (last Sunday in April to last Sunday in October, special days in 1974/75); `TZ` has the form
  `ESTn` or `ESTnEDT` (e.g. `MET-1MEST`), the same as on WEGA. Verified with `-e TZ=...` in the oracle.
- Temporary files: `mkstemp` instead of `mktemp`; the `l` option keeps them in the current directory.
- Differences that cannot be avoided: the text after `ar write error:` comes from the host's
  `strerror`.
- Test pitfall: files extracted by `x` get the current time; the scenarios reset it with `touch`,
  otherwise archives built later contain it. Member names are cut to 13 characters.

## ranlib, strip, size on the host (`host/binutils`)

`ranlib`, `strip` and `size` for Linux, derived from `src/cmd/{ranlib,strip,size}/*.c`. `make -C
host/binutils check` runs 40 cases with the originals under z8k-emu and with the host programs on
copies of a corpus (all members of `libc.a`/`slibc.a`, binaries, 30 libraries of the tree, byte swapped
copies, damaged and non-object files, archives with swapped, stripped, text and too many members) and
compares output, exit code and every file afterwards: all identical.

- Helpers in `host/tools/lib`: `sobj.c` (the file structures are byte arrays in the Z8000 layout; libc
  `goodmagic`, `swab`, `longswap` ported, so byte swapped objects behave as there) and `conf.c`.
- `size`: exit status always 0. `strip`: exit 2 for usage and errors that stop, 1 for a file that was
  skipped. 8-bit objects (E507, E511, E505) with relocation removal are not supported (the original
  result depends on uninitialised variables, no such file exists in the tree): the host strip refuses.
- `strip` closes the output file at once; the original leaves it open, but a second use of the same file
  in one call already sees the data.
- `ranlib` calls `ar` like the original (`ar rlb first archive __.SYMDEF` for a new table, `ar rl
  archive __.SYMDEF` to replace one) and then sets the date of the first member to now + 5 s. The
  host `ar` is `../ar/ar` next to the executable, `ranlib.conf` (`ar = path`) can name another.
- What the original ranlib really does (found with the oracle, and confirmed in the binary): the
  `ar` command line is `ar rl <archive> __.SYMDEF` (the new table `ar rlb first archive __.SYMDEF`);
  `goodmagic` gets the magic value; and the `readsym` linked into the binary is the one of an OLDER
  libc than the shipped `libc.a`: it reads the continuation pieces of a long name over the symbol
  itself (`fread(sym, 14, n)`, not `sym + 1`). So a symbol with a long name (more than 7
  characters after the length byte, e.g. `_getgrgid`) is tested and stashed with the first piece
  of the name text: most long names are missing in the table and some enter it with garbage
  (entries with an empty name). The table of `libc.a` has 238 entries, not the ~290 a correct
  ranlib would write. That is the behaviour of the WEGA binary, not a bug of ours; the host ranlib
  and `src/cmd/ranlib.c` keep it (identical `__.SYMDEF`). The tables are not cleared between two
  archives of one call.
- `src/cmd/ranlib.c` now follows the binary: the earlier version had the `ar rl` arguments swapped
  and passed `&exp` to `goodmagic`; the old readsym is linked as the module `src/lib/oldlibc/readsym/0_1.s`
  by `src/cmd/Makefile` (`src/cmd/ranlib/readsym.c` is its C form, not built). Built with the WEGA cc the program behaves exactly like the original (same
  `__.SYMDEF` for libc.a, slibc.a, libcurses.a); the code is not byte identical because the original
  was compiled by an older cc (own code and readsym differ in register use, frame and spills).

## tar (reconstructed, byte-identical)

`src/cmd/tar.c` rebuilds `/bin/tar` (Version 1.8.88, 22494 bytes) byte for byte with the shipped
`cc -O -s` under the oracle (`cmp` against the original, header and data included).

- Compare method: `tools/cmpins.py` on the own code (0x42 up to the first libc member at 0x1db8), then
  `cmp` of the whole file. Differences in the data section show up as shifted string addresses.
- String pool order is the order of the strings in the source, but `popt` moves code blocks
  (`codemove` in `src/cmd/cc/popt/z21.c`: a `jr` to a block that is preceded by an unconditional jump or
  `ret` is replaced by the block itself; loop inversion). So the code order of the original can differ
  from the source order. Use the string addresses to recover the lexical order: in `readarchiv` and
  `writearchiv` the "change error-disk" / "format error-disk" blocks stand before the read/write in
  the code, but behind it in the source (retry with `goto readblock` / `goto writeblock`).
- A `goto` or `done(n)` written in several places is not merged by `popt`; the shared `done(2)` of
  `writearchiv` comes from the source form `if (...) { ...; goto writeblock; } done(2);`.
- Initialised `int` globals go to the data section, uninitialised ones to bss: `disks` has no
  initialiser (a `= 1` adds a data word and moves the other bss variables).
- Operand order matters: `BLOCKS * disks` gives `ld r3,BLOCKS; mult rr2,disks`, `disks * BLOCKS` the reverse.
- The frame of a function is locals + 2 bytes (a spilled argument counts as a local): `writearchiv` has
  `char cmd[98]` for `sub r15,#0x66`.
- `dumpblock()` (debug dump of the header block, `dflag >= 2`) prints each byte as `%02x`, then
  `"%c"` for printable characters or three blanks, and at the end `Checksummme: gelesen = %o berechnet = %o`.

## popt (C optimizer, /lib/popt)

Source: `src/cmd/cc/popt/` (K&R, modules z20.c, z21.c, z22.c, z23.c, as in the original; z20 tables, z21 input/output and jump
optimizations, z22 rmove and the register tables, z23 isused, usesreg, procopt). Written from the binary, not from Plexus c2.
Status (2026-10-27): NOT byte-identical yet. Measured against the original in z8k-emu:
- Corpus (`cmp.sh`, 816 comparisons): 813 identical; the 3 differences are the `-d` K core line (program size), not the output.
- Function level: 68 of 75 functions are paired with the original; 3 are byte-identical (`dumpnodes`, `clearreg`, `comjump`).
  Remaining text is 608 bytes larger than the original (the 68 functions, sum of the instruction ranges).
- The differences are classified per function (D1, D2, D4, D5, D6, D7, D8, D16, D17; OLDCC.md), and as findings in
  `compare/popt/findings.json` (popt-01 .. popt-33; open: popt-29 text sum, popt-30 codemove, popt-31 regprefix,
  popt-32 ovlap, popt-33 call forms = D17). `FINDINGS.md` is generated from findings.json.
- Open items that need the old compiler: D2, D4, D5, D6, D16 per function. The call form D17 is the old cas (OLDCC.md): popt is byte-identical with it.
Reproduced quirks: singop reads address 0 when a node has no operand text; conloc is 20 bytes and overwritten into the
counters ndirect, nbrbr; movedat clears nothing; fixldm uses strrchr. See the table "Bugs and quirks of the originals".

## cc (compiler driver, /bin/cc)

`host/cc/cc.c` is a decompilation of the WEGA `/bin/cc` driver (14208 bytes, E707
combined I/D; own code 0x2a-0x15f0, libc from 0x15f2).  It is a portable K&R
C program; `make -C WEGA/host/cc` builds it for Linux with the host compiler.

- The driver only runs other programs: `/lib/cpp`, `/lib/cparse`,
  `/lib/gopt` (levels -O0-5, skipped for '0'), `/lib/codgen`, optionally
  `fpf` (-F) and `/lib/popt` (-O), then `/bin/cas` and `/bin/ld`.  Passes
  talk through `/tmp/cc.<pid>.{I,D,s,o,p,z,S}` (names `cc.<pid>.x` in the
  current directory with -:d).
- Command lines are built with sprintf and executed by `callsys`, a small
  tokenizer (`<in`, `>out`, `>>out`) + fork + `execv`; ENOEXEC goes to
  `/bin/sh`.  `-:z` echoes every command line, `-:n` executes nothing; this
  is what `cc/check.sh` uses to compare the original (under z8k-emu) with the
  portable build: 74 option combinations, command lines, messages, exit codes
  and created files identical (pid normalized).
- `scc` is the same program (`host/cc/cc.c` built with `-DSCC`, `make -C host/cc` builds `cc` and
  `scc`). Measured against the original `/bin/scc` (disassembly diff of both drivers, then
  `check.sh PROG=scc`, 74 command lines identical): only the strings differ. Defaults `/lib/scparse`,
  `/lib/scodgen`, `/lib/spopt`, `/bin/sld`, `/lib/scrt0.o`, `/lib/smcrt0.o`, `/lib/slibc.a`,
  `/z/bin/lib/sfpe.o`, `sfpent.o`, `slibcfpf.a`, `/z/bin/sbasic`, `/z/bin/sf77`; cpp is called with
  `-DNULL=0L`; gopt gets the flag `-Z` (initialised `gbuf`); the loader gets `-X -e start -z`.
  Config file `scc.conf` (template `scc.conf.example`). Verified end to end under the emulator:
  `scc -O -o h h.c` with the original passes gives the same executable as the original `/bin/scc`
  (only the process id inside the temporary names differs, as between two runs of the original).
- Configuration: `cc.conf` next to the executable (template `host/cc/cc.conf.example`, the file
  itself is local) sets the pass programs, `crt0`, `mcrt0`, `libc`, `mv`, `shell` and `tmpdir`. A pass
  may be a command with arguments, e.g. `cas = ${_emu} /bin/cas` to run the original under z8k-emu
  (then `access()` checks of `gopt`/`fpf` are skipped and `ld` is exec'ed with its arguments in front).
  Order: built-in default, `cc.conf`, then `-T<x>`. The parser is the library `host/tools/lib/conf.c`
  (`conf.h`, `make -C host/tools/lib check`), reused by later drivers (`scc`). `/bin/mv` and the
  temporary directory are no longer fixed. Under the emulator `tmpdir = .` is needed: a relative path
  means the same for the host driver and the guest.
- Pass paths can be changed with `-Tx<path>`, flags of a pass with `-:x<flags>`,
  all passes can be taken from a directory with `-B<dir>` (+ `-a<ids>`).
- Quirks kept: `-o file.c` prints "would overwrite" and exits 1; an unknown
  option letter is handed to ld one letter at a time (`-x`); `-Ns` adds `-Ns`
  for ld and `-L` for cparse and ends the argument; `-l...` is passed to ld
  with the preceding byte overwritten by '-'; `-o` as last argument leaves
  outfile NULL (the original reads a zero byte at address 0).
- `-Sl` runs the listing program `/lib/clist`; failures of gopt, popt and fpf
  only print a warning and the compile goes on without that pass.
- The WEGA source `src/cmd/cc/cc.c` (see below) is the rebuild with the WEGA cc; `host/cc/cc.c` is the
  separate Linux version.

### cc, scc rebuilt with the WEGA cc (`src/cmd/cc/cc.c`)

- `src/cmd/cc/cc.c` is one source for both drivers (`scc` = `-DSCC`); `make` in `src/cmd/cc` compiles it
  with the shipped `cc -O` and links `ld -s -e start /lib/crt0.o x.o` plus the libc part (see below). Both are non-segmented
  programs (E707), also scc. Built under z8k-emu: cc 14370 bytes (original 14208), scc 14408 (14246).
- **Own code, data and strings are identical** to `/bin/cc` and `/bin/scc`: all 37 functions compare equal
  instruction by instruction including stack offsets; the data of the program (pointers, strings, switch
  tables, buffers in the original order) is identical; `tools/cmpins.py cc /bin/cc 0x15f2 0x15f2 0x2a` gives
  0 differing blocks (scc: 0x15fe). The only differing words are addresses behind the own code that moved
  because the libc part is longer (+112 bytes of text, so +112 for data addresses and +162 for bss).
- **The libc part** of the originals is an older libc (printf and fprintf save the EPU registers, `_doprnt` has 714 instructions,
  malloc, strcat, strcpy, strlen are older versions). It is cut out of the originals as assembler modules and linked instead of
  `libc.a`, see `src/cmd/cc` and `src/lib/oldlibc`: with these `cc` and `scc` are **byte-identical** with `/bin/cc` and `/bin/scc`
  (`make` in `src/cmd/cc`; 9 old modules + 33 shipped members + the shipped /lib/crt0.o). A linked `cc` of the shipped libc is 14370
  bytes (162 longer).
- Behaviour check: the rebuilt cc and scc, started under z8k-emu with the original passes, give the same
  messages, exit codes and files as `/bin/cc`, `/bin/scc` for 40 option combinations (`-c -S -E -P -O -Ol -Or
  -O2 -p -F -D -I -o`, two files, missing file, bad `-T -a -N -:` options, `-:v -:z -:n`); the only difference
  is the process id inside names (`cc.<pid>.o`), also in the symbol table of a linked program.
- Layout of the original (needed to get the same bytes): `main` is the first function, then compile, gopass,
  asspass, load, callsys, doexec, dbg, dexit, setsigs, idexit, await, testfile, a dead `closeout`, cleanup,
  a dead `nonempty` (stat), mktmps, unl, nameit, getsuf, basename, lastchar, setsuf, a dead `cantopen`, alloc,
  savestr, cutsuf, cat, a dead `any`, nodup, error (+ 2 variants, one is a duplicate), fatal (+ 3 variants, one
  unused). Data: libs, diag (initialised with stderr), four signal flags, pass names with their strings behind
  the pointer, flag strings, `optlev`, then arrays and the pointers into them, then the int flags. bss
  (`.comm`) in this order: pid, cmd[200], curpass[200], fbuf[20], seven temp names of 26 bytes in the order
  I D s p o z S, cppbuf[512], obj1, av, clp.
- Odd constructs that the original has (all kept, see the header of `cc.c`): `-o` tests `argv[i + 1]` with an
  `i` that was never set (the register still holds 0), an error in a `-:` option falls into `-N`, `cutsuf`
  uses an unset pointer when there is no `.`, `gonce` and `dexited` are function-local statics, "gopt not on
  system" tests with `access()`.
- Compiler findings from this work (shipped cc -O): uninitialised globals become `.comm` and are allocated in
  the order of their first mention, so a forward `extern char buf[];` in front of a pointer initialiser keeps
  `buf` last; uninitialised `static` variables and all initialised ones go to the data section in declaration
  order; the string of a pointer initialiser follows the pointer; strings of a function are pooled in source
  order, the table of a `switch` follows the switch; a leaf function with `register` variables gets scratch
  registers (r1, r3, ...) instead of r14; `(char)f(x) == 'c'` compiles to `cpb`; `x >> 8` on an int is `ldb rl,rh;
  extsb`; the temporaries of nested calls (`f(g(x))`) get stack slots in a fixed order, which is why `cat` and
  `savestr` are single statements; a `switch` with 6 or more labels in a dense range gets a jump table, fewer or
  sparse ones a `cpir` search; popt moves blocks, so the order of the `case` bodies, the `default` and a `goto`
  target after the `switch` decides the final layout (see `compile`).

### codgen input files: byte order and sizes (for the host version)

- The symbol table file `base.S` begins with a 4-byte `long` (big endian) read by `main3.c` (`options`, `-E`).
  The file is written by the WEGA `cparse`; a little-endian host must read it byte by byte.
- The WEGA `int` is 16 bit and `long` 32 bit; on the Linux host `int` is 32 bit and `long` 64 bit. Any value that is read from a
  file or printed with a format must keep the WEGA width (see `host/cc/codgen` for the places already handled).

## Layout of src and the build

`cmd/chkdiff.sh`, `cmd/uuclear.sh` and `cmd/whodo.sh` are text scripts (installed without the `.sh`); they were
compared using `cmp` and are identical.

`getud` and `putud` are unstripped: the symbol table holds the name of a temporary file of cc with its PID. With that PID replaced in the binary (`dd`, the shipped value) both are byte-identical (owner).

- `popt` and the Linux versions of the tools (`host/cc` with `cc.conf`, `host/ar`, `host/binutils`, `host/cas`, `host/ld`) are Linux-side tools and live in `host/`; the WEGA source of `cc` and `scc` is `cmd/cc/cc.c`.

- The single-file commands are flat in `cmd/` (V7 layout): `ar`, `dump`,
  `dumpdir`, `getud`, `putud`, `restor`, `sync`, `tar`. `size`, `strip`,
  `ranlib` and `cc` have their own subdirectory, because they are linked from
  their own libc part (`lib/oldlibc`); `cas` has several files.
- For some commands several versions exist. For those, subdirectories were
  created, one per version (even if it is a single C source). The `Makefile`
  in the subdirectory builds the version shipped with WEGA 3.1; the others
  are not built. This applies to `pburn` (2.1; others 1.4/2.3/2.6),
  `copydisk`, `format` and `verify` (1.5; 1.6 alternative).
- `BOOT0`, `doscopy`, `standalone` have their own template Makefiles and are
  built by `make` in `cmd/` (`SUBDIRS`; `doscopy` by a separate line before
  them); `cas` too (it needs `SCC`, `SLD` and `YACC`).
  `standalone/sa.diags` is separate and built as well, but only the p8000
  version shipped with WEGA 3.1 (`p8000c` is for the P8000 compact, a newer
  hardware, not relevant here); its
  Makefile needs `ASFLAGS=-u` (the original `as` needs `-u` for external
  symbols like `_printf`).
- `cmd/doscopy/mk` is a one-line helper (`make doscat ...`) that duplicates
  the `all` target; not used.
- `lib/libc` has no Makefile of its own yet.

## The host tool chain: what is native

- Host tool chain (compile without z8k-emu): native on the host are the `cc`/`scc` drivers, `popt`, `cas`, `ar`, `ranlib`, `strip`, `size` and
  `ld` (`host/ld/nonseg`) and `sld` (`host/ld/seg`), both taken over from `src/cmd` (146 and 91 command lines identical to the originals). `gld` (`host/ld/gld.c`, same files and messages as `/bin/gld`; not reproduced: the original's undefined output when no object is loaded, its memory limit ("out of memory(load2td)" with sections of about 50000 bytes) and hangs with sections near 64K). Still only the
  original binaries under the emulator: `cpp`, `cparse`/`scparse`, `gopt`, `as`. `spopt` is done (`host/cc/popt`, `make spopt`). `host/ld/ld.c` is written from the binary and measurements, not transcribed function by function.

### codgen host version (`host/cc/codgen`, ANSI C)

Taken over anew from `src/cmd/cc/codgen` by the port rules in `HANDOFF_wega_disasm.md` (same files, same order; `scodgen` is the same source with `-DSEG`, which
makes `table3.c` include `table3.szcc.c`). Corpus (`compare/codgen`, `compare/scodgen`): 282 of 282 inputs identical for each, also built with `-fsanitize=address,undefined`; `-Wall -Wextra` fgets.
What differs from the original source besides the K&R to ANSI conversion (each is a rule of the port, the behaviour is the original's):
- The symbol file (`x.S`) is decoded field by field, big endian (`rd16`, `rd32`, `symdecode`; the host `struct sym` has another size); the nodes are separate fields, `bn.label` is `long`.
- `setbuf(dfile, malloc(0x200))`: glibc writes `BUFSIZ` bytes into it; `setvbuf(..., 0x200)`. A bump allocator on one arena replaces the break (`allocinit`, `alloc`, `inarena`: words of `sname` that hold numbers are not read as symbols).
- `opclass[]`, `dope[]`, `opptr[]` have 129 entries (`setrew` runs to `op 128`); `rweight[16]` (the original has 8 entries and reads past them for the registers 8..15; defined values here, the value is used only for the classes 2 and 3).
- Reads through a null `sname` (the original reads address 0, a zero word): `fixname` returns for a `NAME` without symbol (a label); `zzzcode` tests `op == NAME` before `sname->sclass`; `mkoreg` (SEG) and `oreg2` test the symbol of an `ICON` before `nameoff` and `sclass`; `mapnm(NULL)`.
- `prolog()` is called with three arguments by the original (`w`, `tot` are stack leftovers); the STREF/UAND rewrite in `mapregs` (`lcl3.c`) copies `left` and `right` as well (the original's `lval`/`rval` overlay them).
- `oregput` (SEG): the bar test is `(lval & 0xFFFF) <= 0xFF` for `symtab0`, `((lval + maxoff) & 0xFFFF) <= 0xFF` for `fpsym1` (`maxoff`, not `frame0`; found with a memory dump of the emulator).
- `clocal` returns `p` where the original has `return;` without value; `cerror` and `dexit` are `noreturn`; the format strings of `printf(cnames[i])` and the like go through `fputs`; the old `printf` ignores the precision of an integer (`%0.2x`), so the messages use `%x`.

### cparse host version (`host/cc/cparse`, ANSI C)

Taken over anew from `src/cmd/cc/cparse` (same files; `scparse` is the same source with `-DSEG`; `cgram1.y` for `bison -y`, K&R definitions converted by `host/tools/kr2ansi.py`, prototypes in `cpproto.h`). Corpus (`compare/cparse`, `compare/scparse`): 287 of 287 inputs identical for each (cpp output of every C source of the tree, the `.I`, `.D` and `.S` file compared), also built with `-fsanitize=address,undefined`; `-Wall -Wextra` fgets. The rules it needed are in `HANDOFF_wega_disasm.md` ("Front end of the compiler"); the places where the original reads outside its data are in the quirks table.


## sld: how far the reconstruction is

Byte-identical since 2026-11-07 (`compare/sld/FINDINGS.md`: the odd source forms). What holds for the program:

- `/bin/sld` is segmented (E611): code 38912 bytes in segment 0, data 7090, bss 31054 + 63488; stripped. Modules from the SCCS strings of the data, in link order: scrt0.s, copyname.c 3.1, dump.c 3.1, ext.c 3.3, ld.c 3.8, ldm.c 3.10, printname.c, swap.c, symbols.c, malloc.c. The sources are `src/cmd/sld/{copyname,dump,ext,ld,ldm,printname,swap,symbols}.c` and `ld.h`; `host/ld/sld.c` is a guide for names only.
- Own code to 0x71ca, then libc: putchar, scanf, doscan are shipped members of `/lib/slibc.a`; printf and doprnt (0x79ca..0x8682) are another revision and stay cas sources in `src/lib/oldslibc`. `libc.py cut -s` cuts segmented modules (`libc.py cut` handles nonsegmented ones only).
- The layout equals the original, every variable at its address: the commons are allocated in the order of the first mention in the objects in link order, so all are defined in copyname.c in the order of the original; cmdargv has 2000 pointers; unused gaps are spare variables; bE466, bE467 are the two bytes of one struct; the prefixes "", "/usr", "/z/bin" of getfile are static arrays in front of the function; data.o links behind filbuf.o, ctype_.o behind malloc.o.
- Tools: `fncheck.py` (strict, frame offsets), `accept.py`, `rename.py`, `strict_audit.py`, `check_names.py`, `tryname.py`, `odis.py`, `check_data.py`. The compiler keeps 8 characters of a function name.

## pack on the host (`host/pack`)

`host/pack/pack.c` is the WEGA `pack` (Huffman packer, `NAME` to `NAME.z`) for Linux and macOS (gcc, clang), derived from
`src/cmd/pack.c`. The corpus `compare/pack` runs the host candidate too (`corpus.sh --host pack`: 11 of 11 identical, also
cold); 114 of 150 manual pages packed with the original under z8k-emu and with the host `pack` give the same `.z` and the
same messages (the others: "no saving"). The floppy writer (`host/floppies`) packs the manuals with it, and the 385 `.z` of
the originals come out byte for byte.

- The output is host independent: the 4 byte mask is a `uint32_t`, its bytes are taken most significant first (the Z8000 is big
  endian); counts are `int32_t`.
- Deviations: `outfile` starts at -1 (the original closes file 0 when the first file fails before the output file exists);
  `utime` goes through `struct utimbuf`; the messages start with the base name of `argv[0]` (the corpus calls the host tool by its
  path). Everything else is kept: the `utime` on the `.z` name on an "already exists" path, a block device passes as a
  directory test (`st_mode & 040000`), the percentage `%.1f`.

## The PLZ files of the root (increment 170, step 0.1, measured 2026-12-12)

`host/recon/plzinv.py` gives every number of this section (`header`, `zeus`, `sccs`, `map`, `share A B`). PLZ (Programming
Language Zilog) is a family: PLZ/ASM (the assembler `as`) and PLZ/SYS (`plzsys`, the code generator `plzcg`, the driver
`plz`, `uimage` from zobj to a.out); WEGA Dienstprogramme Band A, parts 5 and 6.

| File | Size | Magic | code / data / bss | Entry | ZEUS 3.21 | SCCS |
|---|---|---|---|---|---|---|
| bin/as | 74536 | E711 | 46592 / 27904 / 1030 | 0 | 31 bytes | S8K.VERSION.S 1.6 05/10/82 |
| lib/as2 | 33320 | E705 | 33280 / 0 / 1030 | 0x36 | equal | - |
| lib/asz2 | 30248 | E705 | 30208 / 0 / 1030 | 0x36 | equal | - |
| lib/as2d | 26408 | E705 | 0 / 26368 / 0 | 0x36 | 18 bytes | S8K.VERSION.S 1.6 |
| lib/asz2d | 26920 | E705 | 0 / 26880 / 0 | 0x36 | 18 bytes | S8K.VERSION.S 1.6 |
| usr/bin/plz | 10970 | E707 | 8818 / 2112 / 1892 | 0 | not there | /z/joseph/u/nplz.c 1.2 12/10/81 |
| usr/bin/plzsys | 86038 | E711 | 51456 / 34542 / 2 | 0 | not there | 41 modules (below) |
| usr/bin/plzcg | 56360 | E711 | 13824 / 42496 / 1030 | 0 | not there | 25 modules (below) |
| usr/bin/uimage | 15302 | E707 | 11392 / 3870 / 7730 | 0 | 32 bytes | ztoc.1.c 1.5 11/09/81 |
| usr/lib/plzcg2 | 64808 | E705 | 64768 / 0 / 1030 | 0x104a | equal | - |
| usr/lib/plzcg2d | 42024 | E705 | 0 / 41984 / 0 | 0x104a | 502 bytes | 61 modules (below) |
| usr/lib/plzcg3 | 34088 | E705 | 34048 / 0 / 1030 | 0x104a | equal | - |
| usr/lib/plzcg3d | 30248 | E705 | 0 / 30208 / 0 | 0x104a | 306 bytes | 38 modules (below) |
| usr/lib/libp.a | 5328 | archive | 6 members | - | 48 bytes | below |

- **Binaries of Zilog.** Every patch against ZEUS 3.21 is in a string, of the same length: "ZILOG, INC." and "Zilog, Inc"
  to "87wega3.2" (the SCCS lines, the copyright), "unix" to "wega" (uimage messages, `moan.unix.p` to `moan.wega.p` in
  plzcg2d only: plzcg and plzcg3d keep `moan.unix.p`), "Z8000" to "U8000" (plzcg2d, plzcg3d). The code is Zilog's;
  ZEUS 3.21 has no plz, plzsys, plzcg (the tree of the owner).
- **All stripped**, no symbols; the members of libp.a keep theirs.
- **SCCS lines** (`@[$]NAME<tab>VERSION DATE`, in the order of the link):
  - plzsys: Main.asm.s, P.GEND1.p, P.GEND2.p, P.GENP0.p .. P.GENP6.p, P.ERRU.p, P.firstmod.p, P.FLAGS.8K.p,
    P.HASHLOOK.p, P.inoutu.p, P.INOUTZ.p, P.LASTMOD.p, P.mainu.p, P.OBJTAB.p, P.OBJTABZ.p, P.OTDUMP.p, P.PTR.WORD.p,
    P.scan.p, P.SCANZ.p, P.TRACEU.p, P.VERSIONU.p (1.3 04/22/82), PLZ.IO.N.p, Driver.p, io.asm.s, P.PARD1.p ..
    P.PARD7.p, P.PARP1.p .. P.PARP5.p (P.PARP4.p 1.2 04/21/82); all others 1.1 11/05/81.
  - plzcg, the resident part (the same in plzcg2d, plzcg3d): ovrlay1.s, /plz/cg/cg0/scgov.c (1.1 12/03/81),
    AddrMath.p, CloseFiles.p, DateCode.p (1.4 04/22/82), Driver.u.p, Flags.p, IO.Level1.p .. IO.Level3.p, ssmain.s,
    Main.s8k.p, MemManager.p, moan.unix.p, PLZ.IO.N.p, sysinter.p, io.asm.s, END.RES.p, Dummy.p; then the overlay of
    pass 1 (plzcg): OpenFiles.p, ProcDatSec.p, ProcHeader.p, ProcessPET.p, DataPad.p, END.OVL.p.
  - plzcg2d, the overlay of pass 2 (behind the resident part): Apply.p, Augment.p, Binop.p, Cases.p, ClearReg.p,
    /plz/cg/cg2/Coerce.p (1.2 02/07/82), SafeReg.p, Desc.Const.p, Desc.p, Displace.p, DumpTree.p, Eval.p, FormTab.p (1.3
    02/03/82), Jumps.p, /plz/cg/cg2/LoadStore.p (1.2), MemoryOps.p, Mimic.p, Multiple.p, Multiply.p, Conversion.p,
    Identify.p, Parse.p, InParm.p (1.3 04/22/82), /plz/cg/cg2/OutParm.p (1.2), Retype.p, Expand.p, OperandSor.p,
    Optim.p, Order.p, ProcessCod.p, /plz/cg/cg2/Procs.p (1.2), RegMap.p, RegNote.p, Shift.p, Size.p, Spec.Const.p,
    Spec.p, StackDepth.p, StmtMatch.p, ZcodeFilte.p, ZcodeStora.p, END.OVL.p.
  - plzcg3d, the overlay of pass 3: CaseTables.p, CreateInst.p, Fixups.p, Format.p, Inst.p, List.p, MachCode1.p ..
    MachCode3.p, ObjectCode.p, OpndCount.p, PeepOptim.p, PhaseTwo.p, Pred.p, ReadSymCod.p, StmtFixups.p, Update.p,
    END.OVL.p.
  - The names are cut to 10 characters before `.p` (OperandSor, ZcodeFilte, ProcessCod): a limit of the file names
    of Zilog's system (guess). The SCCS lines sit in the data, so the code files (plzcg2, plzcg3, as2, asz2) have none.
  - libp.a: PLZ.IO.N.o (PLZ.IO.N.p 1.1 02/03/82: `_OPEN _CLOSE _GETSEQ _PUTSEQ _SEEK _TRUNC _DELETE`), bgetseq.o,
    bputseq.o, bstream.o, LuTable.o, Exit.o (PLZ/ASM `.s`, 1.1 11/09/81; sections `Name_P`, `Name_D`).
- **One overlay scheme for as and plzcg.** A program is a resident part and an overlay; pass 2 (as2, asz2) and passes 2
  and 3 (plzcg2, plzcg3) are files with the same resident part and another overlay, exec'd by the resident part (the
  emulator: I-space replaced, data, stack, registers kept, KNOWLEDGE "libc check"). Code and data of an overlay are two
  files (code: E705 with bss 1030; d file: E705 with data only), both with the entry of the program.
  - as: resident 0x0000..0x2c6e (equal in as, as2, asz2: `share bin/as lib/as2`), overlay of pass 1 from 0x2c70. plzcg:
    resident 0x0000..0x29b4 (equal in plzcg, plzcg2, plzcg3), overlay from 0x29b6.
  - Resident of plzcg: crt0 (0x0000..0x002a), ovrlay1.s (0x002a), scgov.c (C, from 0x0044), PLZ 0x021a..0x1bd8 (81
    procedures, with ssmain.s at 0x104a, the entry of the overlays), C and asm 0x1bd8..0x24c4, libc 0x24c4..0x29b4.
  - Resident of as: crt0, an asm module (0x002a; the entry 0x0036 calls the PLZ main 0x0f6a), C from 0x0054 (an
    other version of the loader of plzcg: `share bin/as usr/bin/plzcg 15`), libc 0x0a78..0x0f6a (as far as known
    libc-v2), PLZ 0x0f6a..0x2c6e.
  - The C and libc part of as 0x01e2..0x0f6c equals plzcg 0x1c2e..0x29b8 (1181 instructions, addresses masked).
  - How the code and the d files were made is not known: `ld -O` writes E705 (src/cmd/ld/ld.c, oflag), but not a file
    of code only or of data only.
- **PLZ/SYS code** (`push @r15,r14; ld r14,r15`): as 252 procedures (0x0f6a..0xb55e, about 42 KB of 46.5 KB), as2 187,
  asz2 173, plzsys 301 (0x0030..0xc61c), plzcg 99, plzcg2 421, plzcg3 222; plz and uimage none (C). The original
  plzsys, plzcg, uimage give these prologues (`push @r15,r14; ld r14,r15; dec r15,#12; ldm %FFF4(r14),r8,#6; push
  @r15,r6; push @r15,r7; dec r15,#2`, the result through a frame word into r2; a procedure without body `dec r15,#12;
  push @r15,r7`, no ldm).
- **plzsys rebuilt** (2026-12-15, src/cmd/plz/sys, byte-identical). Zilog linked it in two steps: four groups joined with
  `ld -r` (GEND1..GENP6, ERRU..io.asm, PARD1..7, PARP1..5), the code of each rounded up to 256 bytes (the group ends
  lie at 0x30 + n * 0x100), then the start-up, Main.asm.s, the groups and libc. The ld of WEGA rounds only the last link
  (ld.c place_sec: not with -r), so src/cmd/plz/sys/pad.s gives those zeros. The same may hold for the zeros in
  /bin/as (endres.s; not checked).
- **plzcg rebuilt** (2026-12-15, src/cmd/plz/cg, byte-identical with its passes). Three programs with one resident part
  (cg0): pass 1 copies head and data section and reads the options, pass 2 reads the Z code into trees and writes
  instructions with their operands into the temporary file (unit 6), pass 3 reads them, shortens the jumps, makes the CASE
  searches and their tables and writes code, listing and sizes. Each pass ends in scgov.c, which loads the data of the next
  one at 0x60be and execs its code; the number of the pass lies in the resident data. In pass 2 an operand is a descriptor
  (Desc.p: where the value is), a specification (Spec.p) says where it is wanted, coerce (Coerce.p) looks up what to do in
  a table; the registers in use are bits by groups of four (RegMap.p), RegNote.p remembers which register holds which
  variable.
- **PLZ.IO.N.p** (the PLZ I/O package): libp.a's member is in plzsys (0x743a..0x79fe) and plzcg (0x156c..0x1b30) whole
  (437 instructions, addresses masked); as has another version (10 blocks equal, 0x103c..0x1622; the string "plzio
  810325").
- **as, earlier measurements** (2026-11-19, increment 150): the strings of as name the overlays ("Overlay file: %s",
  /lib/as2, /lib/asz2, /lib/as2d, /lib/asz2d) and "plzio 810325"; the libc part of as2 (walk): cuexit, cnvt, decimal,
  length, malloc, close, creat, ioctl, lseek, open, read, brk, write, cerror, best libc-v2 with gaps 0x0e4a..0x0e94,
  0x0eb0..0x0ec4; the C part looks like cc without -O (`ld r7,r7`). The data of as is 0x6d00 bytes (`_environ` at
  0x6d00, the overlays use its bss); as2d covers 0x0000..0x6700 of that space (read in before the exec of the overlay,
  presumably; not traced).
- **The C parts and the libc of the Zilog programs** (2026-12-13): the moves `ld r7,r7` come from the compiler of
  Zilog, rebuilt as ccv0z (v0 and OLD_D2Z, host/OLDCC.md). plz and uimage (1981) link libc-v19.a (length `i<=256`),
  /bin/as (05/82) libc-v20.a (length `i<=512`, execve). All three are byte-identical.
- **u8as of the cross package** (tmp/wega_cross: w30crs13, /z/bin/u8as and /z/u8asm/u8as2, u8as2d, u8asz2, u8asz2d):
  the U881 assembler, built from the sources of /bin/as (the same scheme: resident part, overlay of pass 1, pass 2 as
  code file and data file, E705); not stripped, so its symbols name the modules (s.plzio, dsasov, e.cmdlin, e.p2main,
  e.p2vars, e.getops, e.sout, e.listio, e.files, ...), the GLOBAL procedures and the variables. Its pass 2 has the
  procedure addresses of /lib/as2 from 0x341e to 0x49e2. u8as2 and u8as2d carry the same symbol table: one link,
  split. The names of src/cmd/plz/asm come from there where the code pairs (increment 170).
- **The tails**: as 0xb564.., plzsys 0xc8ba.., plzcg 0x352e.. share 18 to 40 instructions (a module at the end of the
  link, asm).
