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
| 0x6d00.. | the bss (`_environ`) and the memory of getmem (the symchunk of the symbol space) |

## The records

- **SYM** (8 bytes and the name; `symaddr(i)` is the address of symbol index i, a word index into the symbol space):
  `kind` (the token kind of the name: a keyword, an asminstruction, %79 undefined, %7F a jump label of the assembler,
  %80 and %81 its parts, ...), `attr` (bits: 4 defined, %40 addlocal or not yet placed, %80 guess: moved by the jump
  optimisation, 1 absolute), `vhi`, `vlo` (the value as a long; a label: vhi the section, vlo the address; an alias:
  vlo the symbol it names), `grp` (the jump group of the section when it was defined), `len` (the length of the
  name, bit 7 a flag; the characters follow).
- **SECT** (14 bytes, `sectab`): `a` the symbol of its name, `b` the location counter in absolute mode, `c` the one in
  relocatable mode, `d` the mode (locmode) when it was left, `e` the kind of the section, `f` its size (the highest
  relocatable counter), `g` the number of its jump labels (jump groups), `h` ?, `i` its first jump label (%FF none; the
  last one: x5bc0 of jumps.p).
- **BLK** (6 bytes, `symchunk`): `lim` the first symbol index behind the block (%FFFF unused, %7FFF the last one in
  use), `tab` its address, `x` its length in bytes.
- **ENT** (5 bytes, exprstack of output.p): a long value (`a`, `b`) and its type `c`.

## The intermediate file of pass 1 (unit 7)

Records known so far (a code byte, then its operands): %10 / %11 the address of the code that follows (relocatable
/ absolute; %28 / %29 when the section has jump labels), %1C / %2A the current address, %15 a stb0index of new iputeols
(word), %1B an error or warning (its code). In opbuffer an expression is enclosed in %17 .. %18 when it needs a record.

## The tokens

The scanner (scan.p) keeps the next token (nextid, nexttok, nexttyp, nextsflags, nextsection:nextslocation) and the parser reads the current
one (curid, tok, typ, sflags, tvalhi:slocation; advance moves the next into the current). The class is symclass[kind - %65]
for the kinds %66..%82, %50 for every other. A keyword is a permanent symbol of kind %50 whose code (vlo) becomes the
token kind; a directive, a register, a condition code keep their kind and carry their code in the value.

Kinds of tokens and symbols (from the code; the permanent symbols in symtab.s):

| Kind | What |
|---|---|
| %50 | a keyword (the token kind is its code, below) |
| %51 | an asminstruction (vlo its first optab entry, vhi the number of its forms, attr the number of operands) |
| %52 | a data line: BVAL %CC, WVAL %D6, LVAL %D7 |
| %53 | a directive (slocation its code): $ABS %E0, $ELSE %E1, $FI %E2, $IF %E3, $LISTON %E4, $NONSEGMENTED %E5, $PAGE %E6, $REL %E7, $SDEFAULT %E8, $SECTION %E9, $SEGMENTED %EA, $THEN %EB, $LISTOFF %EC, $TTY %ED, $BEX %EE, $DATA %F0, $CODE %F1, $EVEN %F2 |
| %54 %55 %56 | a register: word R0..R15, long RR0..RR14, quad RQ0..RQ12 (vlo its number) |
| %58 | a condition code (vlo the code): FLU %01, LT %01, FLEU %02, LE %02, FLE %03, ULE %03, FUN %04, OV %04, PE %04, MI %05, EQ %06, FEQ %06, FLT %07, ULT %07, NT %08, FGE %09, GE %09, FGT %0A, GT %0A, FGU %0B, UGT %0B, FORD %0C, NOV %0C, PO %0C, PL %0D, FNEU %0E, NE %0E, NZ %0E, FGEU %0F, NC %0F, UGE %0F, P %10, V %10, S %20, Z %46, C %87 |
| %59 %5B %5D | FLAGS; NVI, VI; the control registers FCW, REFRESH, PSAP, NSP and their halves |
| %5E | an asminstruction of the floating point unit (extra byte in grp) |
| %64 %65 | the makemode and modes of the floating point unit |
| %66 | a constant (CONSTANT) |
| %67 %68 | a number, a string |
| %69 %6A | a field of a record (guess: field and SIZEOF take them) |
| %6B | a label, a variable, a procedure (attr: 4 defined, 1 absolute, 8 EXTERNAL, %10 GLOBAL, %80 INTERNAL, %20 used, %40 addlocal) |
| %6C %6E %6F %70 %71 %72 | aliases (vlo the symbol they name): a local copy, a further label on the same place, an array or record variable and their local copies |
| %6D | a DO block (vlo its top, vhi its end label) |
| %73 %74 %75 | the types BYTE, WORD, LONG (as type numbers, not symbols) |
| %76 %7A | an array type, a dimension of it |
| %77 %7E | a record type (guess for %77), %78 a type name |
| %79 | undefined |
| %7D | the end of the source |
| %7F %80 %81 %82 | an open jump of JPR/CALLR (jumps.p): its label, its place, its target, an offset |

The keywords (code: name): IF %A0, FI %A1, DO %A2, OD %A3, LOR %A4, LAND %A5, END %A8, MOD %A9, LNOT %AA, LXOR %AB, BYTE %AC, SHORT_INTEGER %AC, CASE %AD, ELSE %AE, EXIT %AF, FROM %B0, THEN %B1, TYPE %B2, INTEGER %B3, WORD %B3, ARRAY %B4, ENTRY %B6, LOCAL %B7, GLOBAL %B8, MODULE %B9, RECORD %BA, REPEAT %BB, CONSTANT %C0, EXTERNAL %C1, INTERNAL %C2, PROCEDURE %C3, SIZEOF %CA, SHL %CE, SHR %CF, LABEL %D2, LONG %D5, LONG_INTEGER %D5, SEG %D8, OFFSET %D9, JPR %DA, CALLR %DB.

The operators (ops1, ops2 of scan.p): %85 + %86 - %87 * %88 / %89 ( %8A ) %8B [ %8C ] %8D . %8E # %8F @ %90 = %91 :
%92 < %93 > %94 $ %95 | %96 ? %97 := %98 <> %99 <= %9A >= %9B << %9C >> %9D // (a comment to the end of the line).
In the postfix of an expression (opbuffer): %20 a byte, %21 a word, %22 a long constant, %23 a symbol, %45 an offset,
%25 <<segment>>, %CB negation, the operators by their codes; %17 .. %18 enclose an expression that needs a record.

## asmain.p: 0x46e8..0x59f4 (shared with pass 2)

| Addr | Name | Type | Init | Meaning | Modules |
|---|---|---|---|---|---|
| 46e8 | x46e8 | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 46ea | jflag | BYTE |  | option -j | asmain, cmdline, jumps |
| 46ec | ERRCNT | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 46ee | x46ee | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 46f0 | fflag | BYTE |  | option -f (pass1 init: the permanent symbols of kind ^ only with it) | asmain, cmdline, pass1 |
| 46f2 | hashtab | ARRAY [2039 WORD] |  | the hashtab of the symbol table: symbol indices, 0 free, 1 freed (symbols.p) | asmain, offs, pass1, symbols |
| 56e0 | ifilebuf | ARRAY [256 BYTE] |  | the block buffer of the intermediate file (unit 7, iputbyte) | asmain, asplzio, output, pass1 |
| 57e0 | ifilecount | WORD |  | bytes in ifilebuf | asmain, output, pass1 |
| 57e2 | ifileflg | BYTE |  | TRUE when a block of ifilebuf was written | asmain, output |
| 57e3 | ioerrn | BYTE |  | the return code of the last put/get | asmain, files, output |
| 57e4 | iolun | BYTE |  | the logical unit of the last I/O (for the message of fatal) | asmain, files, output |
| 57e5 | mlist | BYTE |  | option -l (listing) | asmain, cmdline |
| 57e6 | longtable | ARRAY [4 BYTE] | [3 4 6 4] | the size of a long JPR/CALLR per jump group (grp: 1 nonsegmented, 2 segmented) | asmain, jumps |
| 57ea | nextpos | WORD | 1 | the next free word of the symbol space (symbol index) | asmain, jumps, pass1, symbols |
| 57ec | nextsect | BYTE | 2 | the number of sections (2: the predefined ones) | asmain, ctrl, jumps |
| 57ed | obj | BYTE | TRUE | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 57ee | ovfflag | WORD | 0 | option -z (zobj output, t.out) | asmain, cmdline |
| 57f0 | inovl | BYTE |  | TRUE in the overlay of pass 2 (ovmain) | asmain, ovmain |
| 57f1 | pcprnt | BYTE |  | option -@ | asmain, cmdline |
| 57f2 | print | BYTE |  | option -p | asmain, cmdline |
| 57f3 | RCODE | BYTE |  | a return code of PUTSEQ | asmain, asplzio, pass1, scan |
| 57f4 | RET_BYTE | WORD |  | a stb0index of put | arrinit, asmain, instr, jumps, longops, pass1 |
| 57f6 | sectab | ARRAY [15 SECT] | [[0 0 0 0 0 0 0 0 %FF] ...] | the sections (SECT), 15 at most | arrinit, asmain, body, ctrl, inits, instr, jumps, pass1, types |
| 58c8 | x58c8 | BYTE |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 58c9 | segmode | BYTE |  | TRUE after the directive %EA (segmented: addresses of 4 bytes, warnings %AA, %5C) | asmain, ctrl, expr, instr, jumps, prim |
| 58ca | shorttable | ARRAY [4 BYTE] | [2 2 2 2] | the size of a short one per jump group | asmain, jumps |
| 58ce | stb0index | WORD | %FFFF | the end of the symbol space in the data (symchunk: the first block takes over from it) | arrinit, asmain, asplzio, instr, scan, symbols |
| 58d0 | symchunk | ARRAY [6 BLK] | [[%FFFF NIL 0] ...] | the memory symchunk of the symbol space (BLK; newblk, grow) | asmain, ctrl, files, symbols |
| 58f4 | symptr | WORD |  | a symbol record (SYM), the one last looked at | arrinit, asmain, body, ctrl, decl, inits, offs, pass1, prim, scan, symbols, types |
| 58f6 | trace | BYTE |  | option -^ (trace: the source and the errors on unit 2) | asmain, cmdline, jumps, output, scan |
| 58f7 | x58f7 | BYTE |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 58f8 | x58f8 | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | asmain |
| 58fa | verbose | BYTE |  | option -v (the pass messages) | asmain, cmdline, pass1 |
| 58fb | uoption | BYTE |  | option -u (undefined names external) | asmain, cmdline |
| 58fc | abortmsg | ARRAY [* BYTE] | '%RAssembler abort%R' | a message text (internal) | asmain |
| 590d | x590d | BYTE | %10 | ? (no code of the resident part or of pass 1 uses it: pass 2) (internal) | asmain |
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
| 5a06 | x5a06 | BYTE |  | ? (no code of pass 1 uses it) | pass1 |
| 5a07 | typ | BYTE | TRUE | class of the current token | arrinit, body, ctrl, decl, inits, pass1, prim, scan, types |
| 5a08 | tok | BYTE | TRUE | kind of the current token | arrinit, body, ctrl, decl, expr, inits, instr, jumps, offs, pass1, prim, scan, types |
| 5a09 | sflags | BYTE | TRUE | attr of the current token | ctrl, decl, instr, pass1, scan |
| 5a0a | lflags | BYTE | 2 | bit 0: a new line before the current token; bit 1: before the next one | ctrl, pass1, scan |
| 5a0c | tvalhi | WORD | TRUE | value of the current token, high word | ctrl, decl, pass1, prim, scan |
| 5a0e | slocation | WORD | TRUE | value of the current token, low word | arrinit, ctrl, decl, inits, instr, jumps, pass1, prim, scan |
| 5a10 | nexttyp | BYTE | TRUE | class of the next token | pass1, scan |
| 5a11 | nexttok | BYTE | TRUE | kind of the next token | arrinit, inits, instr, pass1, prim, scan, types |
| 5a12 | nextsflags | BYTE | TRUE | attr of the next token | pass1, scan |
| 5a14 | nextsection | WORD | TRUE | value of the next token, high word | pass1, scan |
| 5a16 | nextslocation | WORD | TRUE | value of the next token, low word | pass1, scan |
| 5a18 | condcode | BYTE |  | the condition code of the asminstruction (JPR, the jumps of IF: 6 EQ, %0E NE) | ctrl, instr, jumps, pass1 |
| 5a1a | cndlevel | WORD |  | the depth of $IF | ctrl, pass1 |
| 5a1c | cpbid | WORD |  | the symbol of CPB (IF CASE on a byte) | ctrl, pass1 |
| 5a1e | cplid | WORD |  | the symbol of CPL (IF CASE on a long) | ctrl, pass1 |
| 5a20 | cpwid | WORD |  | the symbol of CP (IF CASE on a word) | ctrl, pass1 |
| 5a22 | curid | WORD |  | symbol of the current token | arrinit, body, ctrl, decl, inits, instr, pass1, prim, scan, types |
| 5a24 | curprocid | WORD |  | the procedure being assembled (0 outside) | ctrl, pass1, scan, types |
| 5a26 | cursym | PSYM |  | the symbol record last entered (addsymbol, init) | pass1, symbols |
| 5a28 | datasectid | WORD |  | the section plineb symbol 2 (not used under UNIX) | ctrl, pass1 |
| 5a2a | deflabfound | BYTE |  | ? (read by checklabdef, never written in pass 1) | pass1, types |
| 5a2c | dolabelid | WORD |  | the DO label of the innermost DO (EXIT, REPEAT) | ctrl, pass1 |
| 5a2e | emptybrks | BYTE |  | TRUE when ] came before all elements were initialised | arrinit, inits, pass1, types |
| 5a30 | x5a30 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a32 | eols | WORD |  | new iputeols not yet written as record %15 | output, pass1, scan |
| 5a34 | endopbufptr | WORD |  | the end of the expression in opbuffer (initexpr) | arrinit, inits, output, pass1 |
| 5a36 | x5a36 | BYTE | 'R' | ? (no code of pass 1 uses it) | pass1 |
| 5a38 | x5a38 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a3a | x5a3a | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a3c | x5a3c | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a3e | x5a3e | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a40 | x5a40 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a42 | lastlabelid | WORD |  | the label of the line before (several labels on one place) | ctrl, instr, pass1, types |
| 5a44 | lastlocal | WORD |  | the local names of the procedure (linked by vhi; localdelete) | offs, pass1, types |
| 5a46 | lastopbufptr | WORD |  | the start of the expression in opbuffer | expr, instr, output, pass1 |
| 5a48 | lastopr | BYTE |  | the last byte put into oprbuf | ctrl, output, pass1 |
| 5a4a | lastpsym | WORD |  | the first symbol index behind the permanent symbols | pass1, symbols |
| 5a4c | lc | WORD |  | the location counter of the current section | arrinit, body, ctrl, inits, instr, jumps, output, pass1, types |
| 5a4e | listoff | BYTE |  | the nesting of $LISTOFF | ctrl, pass1 |
| 5a4f | localdecl | BYTE |  | TRUE while LOCAL is read | ctrl, decl, offs, pass1, scan, types |
| 5a50 | x5a50 | BYTE |  | ? (no code of pass 1 uses it) | pass1 |
| 5a51 | locflag | BYTE |  | TRUE when the record of lc was written (advpc) | arrinit, ctrl, inits, output, pass1 |
| 5a52 | locmode | BYTE |  | 1: the section is absolute (ORG), 0: relocatable | arrinit, body, ctrl, inits, instr, jumps, output, pass1, types |
| 5a54 | longval | WORD |  | the value of $ABS/$REL | ctrl, pass1 |
| 5a56 | x5a56 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a58 | initmode | BYTE |  | the initialisation of a declaration: 1 none, 2 a list, 3 one expression, 4 a string | arrinit, inits, pass1, types |
| 5a5a | modid | WORD |  | the symbol of the module name | body, ctrl, pass1 |
| 5a5c | nexteols | WORD |  | new iputeols read since the last token | pass1, scan |
| 5a5e | nextid | WORD | 2 | symbol of the next token | body, pass1, scan |
| 5a60 | nextloc | WORD | 999 | lc behind the last code written (999 at the start) | output, pass1 |
| 5a62 | pnval | PW |  | #nextsection: the long value of the next token | pass1, scan |
| 5a64 | noerror | BYTE | TRUE | TRUE: report a full opbuffer or oprbuf (error %EC) | output, pass1 |
| 5a65 | nostars | BYTE |  | TRUE where an open dimension [* ..] is not allowed | arrinit, inits, pass1, types |
| 5a66 | nxt_ch | BYTE | TRUE | the current source character | pass1, scan |
| 5a68 | x5a68 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a6a | oprexprflag | BYTE |  | TRUE when the expression needs a record of its own (%18) | expr, instr, output, pass1, prim |
| 5a6c | progsectid | WORD |  | the section plineb symbol 0 (not used under UNIX) | ctrl, pass1 |
| 5a6e | x5a6e | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a70 | regsectid | WORD |  | the section plineb symbol 1 (not used under UNIX) | ctrl, pass1 |
| 5a72 | sameflag | BYTE | TRUE | TRUE: addlocal symbols (attr %40) are not found (same) | offs, pass1, symbols |
| 5a73 | savesc | BYTE | 1 | the default section of declarations (1 data, 0 code) | arrinit, ctrl, inits, pass1 |
| 5a74 | sc | BYTE | TRUE | the current section (index of sectab, %FF none) | arrinit, body, ctrl, inits, instr, jumps, pass1, types |
| 5a75 | x5a75 | BYTE |  | ? (no code of pass 1 uses it) | pass1 |
| 5a76 | ptval | PW |  | #tvalhi | pass1 |
| 5a78 | sectdefault | BYTE | TRUE | TRUE under $SDEFAULT | arrinit, ctrl, inits, pass1 |
| 5a79 | seencode | BYTE |  | TRUE after the first line of code ($SEGMENTED is too late then) | ctrl, instr, pass1 |
| 5a7a | sflag | BYTE |  | the sflag of the declarations: %10 GLOBAL, 8 EXTERNAL, %80 INTERNAL or TYPE, 2 CONSTANT | body, ctrl, decl, pass1, types |
| 5a7b | stararray | BYTE |  | TRUE for an open dimension [* ..] | arrinit, inits, pass1, types |
| 5a7c | x5a7c | WORD | 1 | ? (no code of pass 1 uses it) | pass1 |
| 5a7e | symtab_top | WORD | %7FFF | the end of the symbol space (symbol index) | pass1, symbols |
| 5a80 | x5a80 | WORD | TRUE | ? (no code of pass 1 uses it) | pass1 |
| 5a82 | x5a82 | WORD | 2 | ? (no code of pass 1 uses it) | pass1 |
| 5a84 | pwtab | PW |  | #wtab[0]: the first symbol behind the permanent ones | pass1 |
| 5a86 | errmsg | ARRAY [* BYTE] | 'ERROR ' | the text of an error (-t) | files, pass1 |
| 5a8c | opbuffer | ARRAY [128 BYTE] |  | the asminstruction buffer: the bytes of one statement before it goes to the intermediate file | arrinit, body, ctrl, expr, inits, instr, output, pass1, prim |
| 5b0c | oprbuf | ARRAY [6 BYTE] |  | the opcode buffer (putc2) | ctrl, instr, output, pass1 |
| 5b12 | tokbuf | BYTE |  | the length of the token text (tokstr points here) | arrinit, inits, pass1, types |
| 5b13 | toktext | ARRAY [127 BYTE] |  | the token text | arrinit, inits, pass1 |
| 5b92 | endopbuf | ^BYTE | #opbuffer[127] | #opbuffer[127] | output, pass1 |
| 5b94 | endopr | ^BYTE | #oprbuf[5] | #oprbuf[5] | instr, output, pass1 |
| 5b96 | opbufptr | ^BYTE | #opbuffer[0] | the fill pointer of opbuffer | arrinit, ctrl, expr, inits, instr, output, pass1 |
| 5b98 | oprptr | ^BYTE | #oprbuf[0] | the fill pointer of oprbuf | ctrl, instr, output, pass1 |
| 5b9a | tokstr | ^BYTE | #tokbuf | #tokbuf: the token as a counted string | offs, pass1, scan |
| 5b9c | s8k2 | ARRAY [* BYTE] | 's8k2,%R' | a message text (internal) | pass1 |

The data of the other modules of pass 1 (jumps.p 0x5bae.., scan.p 0x5c8a.., output.p 0x5f28.., ...) stand in their
modules, each with a comment.
