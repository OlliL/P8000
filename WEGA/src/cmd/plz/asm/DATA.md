# The data of /bin/as (PLZ/ASM, plzasm 1.6)

What the variables of the assembler hold: the base of the names in the sources (increment 170, step 3.1b) and of the
C99 version on the host. Facts come from the code; what is read from the use of a variable alone is marked "guess";
"?" is not known yet (a placeholder xADDR, its address). The tables are made from the declarations (the address by
declaration order, words even) and `grep -lw` over the modules (column Modules); the meanings are written by hand.

## The data space

| Range | Content |
|---|---|
| 0x0000..0x46e8 | the resident modules: crt0, asov.c, libc-v20, driver, asplzio, io, version, putnum, symtab (the permanent symbols), cmdline, stack, files, optab, longops |
| 0x46e8..0x59f4 | asmain.p: the global data of as, the same for pass 1 and pass 2 (below) |
| 0x59f4..0x6d00 | the data of the overlay: pass 1 (pass1.p .. ov1end.p) or, read in by the loader (ovdata), pass 2 (/lib/as2d) |
| 0x6d00.. | the bss (`_environ`) and the memory of getmem (the blocks of the symbol space) |

## The records

- **SYM** (8 bytes and the name; `symaddr(i)` is the address of symbol index i, a word index into the symbol space):
  `kind` (the token kind of the name: a keyword, an instruction, %79 undefined, %7F a jump label of the assembler,
  %80 and %81 its parts, ...), `attr` (bits: 4 defined, %40 hidden or not yet placed, %80 guess: moved by the jump
  optimisation, 1 absolute), `vhi`, `vlo` (the value as a long; a label: vhi the section, vlo the address; an alias:
  vlo the symbol it names), `grp` (the jump group of the section when it was defined), `len` (the length of the
  name, bit 7 a flag; the characters follow).
- **SECT** (14 bytes, `sects`): `a` the symbol of its name, `b` the location counter in absolute mode, `c` the one in
  relocatable mode, `d` the mode (absmode) when it was left, `e` the kind of the section, `f` its size (the highest
  relocatable counter), `g` the number of its jump labels (jump groups), `h` ?, `i` its first jump label (%FF none; the
  last one: x5bc0 of jumps.p).
- **BLK** (6 bytes, `blocks`): `lim` the first symbol index behind the block (%FFFF unused, %7FFF the last one in
  use), `tab` its address, `x` its length in bytes.
- **ENT** (5 bytes, stk of output.p): a long value (`a`, `b`) and its type `c`.

## The intermediate file of pass 1 (unit 7)

Records known so far (a code byte, then its operands): %10 / %11 the address of the code that follows (relocatable
/ absolute; %28 / %29 when the section has jump labels), %1C / %2A the current address, %15 a count of new lines
(word), %1B an error or warning (its code). In ibuf an expression is enclosed in %17 .. %18 when it needs a record.

## The tokens

The scanner (scan.p) keeps the next token (nsym, nkind, ncls, nattr, nvalhi:nval) and the parser reads the current
one (tsym, tkind, tcls, tattr, tvalhi:tval; advance moves the next into the current). The class is kcls[kind - %65]
for the kinds %66..%82, %50 for every other. Kinds: %67 number, %68 string (up to 4 characters as the value), %7D the
end of the source, %9D `//` (a comment to the end of the line); a register name carries its number as its kind.

## asmain.p: 0x46e8..0x59f4 (shared with pass 2)

| Addr | Name | Type | Init | Meaning | Modules |
|---|---|---|---|---|---|
| 46e8 | x46e8 | WORD |  | ? | asmain |
| 46ea | jflag | BYTE |  | option -j | asmain, cmdline, jumps |
| 46ec | x46ec | WORD |  | ? | asmain |
| 46ee | x46ee | WORD |  | ? | asmain |
| 46f0 | fflag | BYTE |  | option -f (pass1 init: the permanent symbols of kind ^ only with it) | asmain, cmdline, pass1 |
| 46f2 | hash | ARRAY [2039 WORD] |  | the hash of the symbol table: symbol indices, 0 free, 1 freed (symbols.p) | asmain, offs, pass1, symbols |
| 56e0 | lbuf | ARRAY [256 BYTE] |  | the block buffer of the intermediate file (unit 7, outb) | asmain, asplzio, output, pass1 |
| 57e0 | lbufn | WORD |  | bytes in lbuf | asmain, output, pass1 |
| 57e2 | lbufout | BYTE |  | TRUE when a block of lbuf was written | asmain, output |
| 57e3 | iorc | BYTE |  | the return code of the last put/get | asmain, files, output |
| 57e4 | curlu | BYTE |  | the logical unit of the last I/O (for the message of fatal) | asmain, files, output |
| 57e5 | lflag | BYTE |  | option -l (listing) | asmain, cmdline |
| 57e6 | x57e6 | ARRAY [4 BYTE] | [3 4 6 4] | the size of a long jump per jump group (guess: indexed by SYM.grp) | asmain, jumps |
| 57ea | symtop | WORD | 1 | the next free word of the symbol space (symbol index) | asmain, jumps, pass1, symbols |
| 57ec | nsects | BYTE | 2 | the number of sections (2: the predefined ones) | asmain, ctrl, jumps |
| 57ed | x57ed | BYTE | TRUE | ? | asmain |
| 57ee | zflag | WORD | 0 | option -z (zobj output, t.out) | asmain, cmdline |
| 57f0 | inovl | BYTE |  | TRUE in the overlay of pass 2 (ovmain) | asmain, ovmain |
| 57f1 | aflag | BYTE |  | option -@ | asmain, cmdline |
| 57f2 | pflag | BYTE |  | option -p | asmain, cmdline |
| 57f3 | rc | BYTE |  | a return code of PUTSEQ | asmain, asplzio, pass1, scan |
| 57f4 | cnt | WORD |  | a count of put | arrinit, asmain, instr, jumps, longops, pass1 |
| 57f6 | sects | ARRAY [15 SECT] | [[0 0 0 0 0 0 0 0 %FF] ...] | the sections (SECT), 15 at most | arrinit, asmain, body, ctrl, inits, instr, jumps, pass1, types |
| 58c8 | x58c8 | BYTE |  | ? | asmain |
| 58c9 | segmode | BYTE |  | TRUE after the directive %EA (segmented: addresses of 4 bytes, warnings %AA, %5C) | asmain, ctrl, expr, instr, jumps, prim |
| 58ca | x58ca | ARRAY [4 BYTE] | [2 2 2 2] | the size of a short jump per jump group (guess) | asmain, jumps |
| 58ce | count | WORD | %FFFF | the end of the symbol space in the data (blocks: the first block takes over from it) | asmain, asplzio, scan, symbols |
| 58d0 | blocks | ARRAY [6 BLK] | [[%FFFF NIL 0] ...] | the memory blocks of the symbol space (BLK; newblk, grow) | asmain, ctrl, files, symbols |
| 58f4 | symp | WORD |  | a symbol record (SYM), the one last looked at | arrinit, asmain, body, ctrl, decl, inits, offs, pass1, prim, scan, symbols, types |
| 58f6 | tflag | BYTE |  | option -^ (trace: the source and the errors on unit 2) | asmain, cmdline, jumps, output, scan |
| 58f7 | x58f7 | BYTE |  | ? | asmain |
| 58f8 | x58f8 | WORD |  | ? | asmain |
| 58fa | vflag | BYTE |  | option -v (the pass messages) | asmain, cmdline, pass1 |
| 58fb | uflag | BYTE |  | option -u (undefined names external) | asmain, cmdline |
| 58fc | abortmsg | ARRAY [* BYTE] | '%RAssembler abort%R' | a message text (internal) | asmain |
| 590d | x590d | BYTE | %10 | ? (internal) | asmain |
| 590e | errbuf | ARRAY [* BYTE] | '      error on ' | a message text (internal) | asmain |
| 591d | m_std | ARRAY [* BYTE] | 'standard output' | a message text (internal) | asmain |
| 592c | m_src | ARRAY [* BYTE] | 'source' | a message text (internal) | asmain |
| 5932 | m_lst | ARRAY [* BYTE] | 'listing' | a message text (internal) | asmain |
| 5939 | m_obj | ARRAY [* BYTE] | 'object' | a message text (internal) | asmain |
| 593f | m_int | ARRAY [* BYTE] | 'intermediate' | a message text (internal) | asmain |
| 594b | m_rel | ARRAY [* BYTE] | 'relocation' | a message text (internal) | asmain |
| 5955 | m_tmp | ARRAY [* BYTE] | 'temporary object' | a message text (internal) | asmain |
| 5965 | m_file | ARRAY [* BYTE] | ' file%R' | a message text (internal) | asmain |
| 596b | m_read | ARRAY [* BYTE] | '%RRead ' | a message text (internal) | asmain |
| 5971 | m_write | ARRAY [* BYTE] | '%RWrite' | a message text (internal) | asmain |
| 5977 | m_seek | ARRAY [* BYTE] | '%RSeek ' | a message text (internal) | asmain |
| 597d | m_open | ARRAY [* BYTE] | '%ROpen ' | a message text (internal) | asmain |
| 5984 | bp | ^BLK |  | (internal) | asmain |
| 5986 | base | WORD |  | (internal) | asmain, instr, jumps, putnum, scan |

## pass1.p: 0x59f4..0x5b9c (pass 1 only)

| Addr | Name | Type | Init | Meaning | Modules |
|---|---|---|---|---|---|
| 59f4 | ovbase | WORD | %8E38 | the address the loader of pass 2 reads its data to | pass1 |
| 59f6 | p1msg | ARRAY [* BYTE] | 'Pass 1 complete%R' | a message text | pass1 |
| 5a06 | x5a06 | BYTE |  | ? | pass1 |
| 5a07 | tcls | BYTE | TRUE | class of the current token | arrinit, body, ctrl, decl, inits, pass1, prim, scan, types |
| 5a08 | tkind | BYTE | TRUE | kind of the current token | arrinit, body, ctrl, decl, expr, inits, instr, jumps, offs, pass1, prim, scan, types |
| 5a09 | tattr | BYTE | TRUE | attr of the current token | ctrl, decl, instr, pass1, scan |
| 5a0a | nlflags | BYTE | 2 | bit 0: a new line before the current token; bit 1: before the next one | ctrl, pass1, scan |
| 5a0c | tvalhi | WORD | TRUE | value of the current token, high word | ctrl, decl, pass1, prim, scan |
| 5a0e | tval | WORD | TRUE | value of the current token, low word | arrinit, ctrl, decl, inits, instr, jumps, pass1, prim, scan |
| 5a10 | ncls | BYTE | TRUE | class of the next token | pass1, scan |
| 5a11 | nkind | BYTE | TRUE | kind of the next token | arrinit, inits, instr, pass1, prim, scan, types |
| 5a12 | nattr | BYTE | TRUE | attr of the next token | pass1, scan |
| 5a14 | nvalhi | WORD | TRUE | value of the next token, high word | pass1, scan |
| 5a16 | nval | WORD | TRUE | value of the next token, low word | pass1, scan |
| 5a18 | x5a18 | BYTE |  | ? | ctrl, instr, jumps, pass1 |
| 5a1a | x5a1a | WORD |  | ? | ctrl, pass1 |
| 5a1c | x5a1c | WORD |  | ? | ctrl, pass1 |
| 5a1e | x5a1e | WORD |  | ? | ctrl, pass1 |
| 5a20 | x5a20 | WORD |  | ? | ctrl, pass1 |
| 5a22 | tsym | WORD |  | symbol of the current token | arrinit, body, ctrl, decl, inits, instr, pass1, prim, scan, types |
| 5a24 | x5a24 | WORD |  | ? | ctrl, pass1, scan, types |
| 5a26 | symq | PSYM |  | the symbol record last entered (lookup, init) | pass1, symbols |
| 5a28 | x5a28 | WORD |  | ? | ctrl, pass1 |
| 5a2a | x5a2a | BYTE |  | ? | pass1, types |
| 5a2c | x5a2c | WORD |  | ? | ctrl, pass1 |
| 5a2e | x5a2e | BYTE |  | ? | arrinit, inits, pass1, types |
| 5a30 | x5a30 | WORD |  | ? | pass1 |
| 5a32 | nlpend | WORD |  | new lines not yet written as record %15 | output, pass1, scan |
| 5a34 | exprend | WORD |  | the end of the expression in ibuf (expr0) | arrinit, inits, output, pass1 |
| 5a36 | x5a36 | BYTE | 'R' | ? | pass1 |
| 5a38 | x5a38 | WORD |  | ? | pass1 |
| 5a3a | x5a3a | WORD |  | ? | pass1 |
| 5a3c | x5a3c | WORD |  | ? | pass1 |
| 5a3e | x5a3e | WORD |  | ? | pass1 |
| 5a40 | x5a40 | WORD |  | ? | pass1 |
| 5a42 | x5a42 | WORD |  | ? | ctrl, instr, pass1, types |
| 5a44 | x5a44 | WORD |  | ? | offs, pass1, types |
| 5a46 | exprbeg | WORD |  | the start of the expression in ibuf | expr, instr, output, pass1 |
| 5a48 | lastop | BYTE |  | the last byte put into buf2 | ctrl, output, pass1 |
| 5a4a | permend | WORD |  | the first symbol index behind the permanent symbols | pass1, symbols |
| 5a4c | curpc | WORD |  | the location counter of the current section | arrinit, body, ctrl, inits, instr, jumps, output, pass1, types |
| 5a4e | x5a4e | BYTE |  | ? | ctrl, pass1 |
| 5a4f | x5a4f | BYTE |  | ? | ctrl, decl, offs, pass1, scan, types |
| 5a50 | x5a50 | BYTE |  | ? | pass1 |
| 5a51 | pcsent | BYTE |  | TRUE when the record of curpc was written (advpc) | arrinit, ctrl, inits, output, pass1 |
| 5a52 | absmode | BYTE |  | 1: the section is absolute (ORG), 0: relocatable | arrinit, body, ctrl, inits, instr, jumps, output, pass1, types |
| 5a54 | x5a54 | WORD |  | ? | ctrl, pass1 |
| 5a56 | x5a56 | WORD |  | ? | pass1 |
| 5a58 | x5a58 | BYTE |  | ? | arrinit, inits, pass1, types |
| 5a5a | x5a5a | WORD |  | ? | body, ctrl, pass1 |
| 5a5c | nlseen | WORD |  | new lines read since the last token | pass1, scan |
| 5a5e | nsym | WORD | 2 | symbol of the next token | body, pass1, scan |
| 5a60 | lastpc | WORD | 999 | curpc behind the last code written (999 at the start) | output, pass1 |
| 5a62 | pnval | PW |  | #nvalhi: the long value of the next token | pass1, scan |
| 5a64 | bufchk | BYTE | TRUE | TRUE: report a full ibuf or buf2 (error %EC) | output, pass1 |
| 5a65 | x5a65 | BYTE |  | ? | arrinit, inits, pass1, types |
| 5a66 | ch | BYTE | TRUE | the current source character | pass1, scan |
| 5a68 | x5a68 | WORD |  | ? | pass1 |
| 5a6a | exprrec | BYTE |  | TRUE when the expression needs a record of its own (%18) | expr, instr, output, pass1, prim |
| 5a6c | x5a6c | WORD |  | ? | ctrl, pass1 |
| 5a6e | x5a6e | WORD |  | ? | pass1 |
| 5a70 | x5a70 | WORD |  | ? | ctrl, pass1 |
| 5a72 | hidskip | BYTE | TRUE | TRUE: hidden symbols (attr %40) are not found (same) | offs, pass1, symbols |
| 5a73 | x5a73 | BYTE | 1 | ? | arrinit, ctrl, inits, pass1 |
| 5a74 | cursect | BYTE | TRUE | the current section (index of sects, %FF none) | arrinit, body, ctrl, inits, instr, jumps, pass1, types |
| 5a75 | x5a75 | BYTE |  | ? | pass1 |
| 5a76 | x5a76 | PW |  | ? | pass1 |
| 5a78 | x5a78 | BYTE | TRUE | ? | arrinit, ctrl, inits, pass1 |
| 5a79 | x5a79 | BYTE |  | ? | ctrl, instr, pass1 |
| 5a7a | x5a7a | BYTE |  | ? | body, ctrl, pass1, types |
| 5a7b | x5a7b | BYTE |  | ? | arrinit, inits, pass1, types |
| 5a7c | x5a7c | WORD | 1 | ? | pass1 |
| 5a7e | symlim | WORD | %7FFF | the end of the symbol space (symbol index) | pass1, symbols |
| 5a80 | x5a80 | WORD | TRUE | ? | pass1 |
| 5a82 | x5a82 | WORD | 2 | ? | pass1 |
| 5a84 | x5a84 | PW |  | ? | pass1 |
| 5a86 | errmsg | ARRAY [* BYTE] | 'ERROR ' | the text of an error (-t) | files, pass1 |
| 5a8c | ibuf | ARRAY [128 BYTE] |  | the instruction buffer: the bytes of one statement before it goes to the intermediate file | arrinit, ctrl, expr, inits, instr, output, pass1 |
| 5b0c | buf2 | ARRAY [6 BYTE] |  | the opcode buffer (putc2) | ctrl, instr, output, pass1 |
| 5b12 | toklen | BYTE |  | the length of the token text (tokbuf points here) | arrinit, inits, pass1, types |
| 5b13 | toktext | ARRAY [127 BYTE] |  | the token text | arrinit, inits, pass1 |
| 5b92 | ibuflim | ^BYTE | #ibuf[127] | #ibuf[127] | output, pass1 |
| 5b94 | oplim | ^BYTE | #buf2[5] | #buf2[5] | instr, output, pass1 |
| 5b96 | ibufp | ^BYTE | #ibuf[0] | the fill pointer of ibuf | arrinit, ctrl, expr, inits, instr, output, pass1 |
| 5b98 | opp | ^BYTE | #buf2[0] | the fill pointer of buf2 | ctrl, instr, output, pass1 |
| 5b9a | tokbuf | ^BYTE | #toklen | #toklen: the token as a counted string | offs, pass1, scan |
| 5b9c | s8k2 | ARRAY [* BYTE] | 's8k2,%R' | a message text (internal) | pass1 |

The data of the other modules of pass 1 (jumps.p 0x5bae.., scan.p 0x5c8a.., output.p 0x5f28.., ...) stand in their
modules.
