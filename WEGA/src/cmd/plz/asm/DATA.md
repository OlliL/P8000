# The data of /bin/as (PLZ/ASM, plzasm 1.6)

What the variables of the assembler hold: the base of the names in the sources (increment 170, step 3.1b) and of the
C99 version on the host. Facts come from the code; what is read from the use of a variable alone is marked "guess";
"?" is not known yet (a placeholder xADDR, its address). The tables are made from the declarations (the address by
declaration order, words even) and `grep -lw` over the modules (column Modules); the meanings are written by hand.

## The data space

| Range | Content |
|---|---|
| 0x0000..0x46e8 | the resident modules: crt0, extlib, smain, dsasov.c, libc-v20, zdriver, plzio, unixio, sstpage, soverlay, version, fio, pst (the permanent symbols), cmdline, symstore, cmdio, tables, longmath |
| 0x46e8..0x59f4 | cpu.p: the global data of as, the same for pass 1 and pass 2 (below) |
| 0x59f4..0x6d00 | the data of the overlay: pass 1 (p1main.p .. end.one.p) or, read in by the loader (saszov), pass 2 (/lib/as2d) |
| 0x6d00.. | the bss (`_environ`) and the memory of getmem (the blocks of the symbol space) |

## The records

- **SYM** (8 bytes and the name; `symaddr(i)` is the address of symbol index i, a word index into the symbol space):
  `kind` (the token kind of the name: a keyword, an instruction, %79 undefined, %7F a jump label of the assembler,
  %80 and %81 its parts, ...), `attr` (bits: 4 defined, %40 hidden or not yet placed, %80 guess: moved by the jump
  optimisation, 1 absolute), `vhi`, `vlo` (the value as a long; a label: vhi the section, vlo the address; an alias:
  vlo the symbol it names), `grp` (the jump group of the section when it was defined), `len` (the length of the
  name, bit 7 a flag; the characters follow).
- **SECT** (14 bytes, `sectab`): `a` the symbol of its name, `b` the location counter in absolute mode, `c` the one in
  relocatable mode, `d` the mode (locmode) when it was left, `e` the kind of the section, `f` its size (the highest
  relocatable counter), `g` the number of its jump labels (jump groups), `h` ?, `i` its first jump label (%FF none; the
  last one: x5bc0 of jpr.p).
- **BLK** (6 bytes, `symchunk`): `lim` the first symbol index behind the block (%FFFF unused, %7FFF the last one in
  use), `tab` its address, `x` its length in bytes.
- **ENT** (5 bytes, exprstack of expr.p): a long value (`a`, `b`) and its type `c`.

## The intermediate file of pass 1 (unit 7)

Records known so far (a code byte, then its operands): %10 / %11 the address of the code that follows (relocatable
/ absolute; %28 / %29 when the section has jump labels), %1C / %2A the current address, %15 a count of new lines
(word), %1B an error or warning (its code). In opbuffer an expression is enclosed in %17 .. %18 when it needs a record.

## The tokens

The scanner (scanner.p) keeps the next token (nextid, nexttok, nexttyp, nextsflags, nextsection:nextslocation) and the parser reads the current
one (curid, tok, typ, sflags, tvalhi:slocation; advance moves the next into the current). The class is symclass[kind - %65]
for the kinds %66..%82, %50 for every other. A keyword is a permanent symbol of kind %50 whose code (vlo) becomes the
token kind; a directive, a register, a condition code keep their kind and carry their code in the value.

Kinds of tokens and symbols (from the code; the permanent symbols in pst.s):

| Kind | What |
|---|---|
| %50 | a keyword (the token kind is its code, below) |
| %51 | an instruction (vlo its first optab entry, vhi the number of its forms, attr the number of operands) |
| %52 | a data line: BVAL %CC, WVAL %D6, LVAL %D7 |
| %53 | a directive (slocation its code): $ABS %E0, $ELSE %E1, $FI %E2, $IF %E3, $LISTON %E4, $NONSEGMENTED %E5, $PAGE %E6, $REL %E7, $SDEFAULT %E8, $SECTION %E9, $SEGMENTED %EA, $THEN %EB, $LISTOFF %EC, $TTY %ED, $BEX %EE, $DATA %F0, $CODE %F1, $EVEN %F2 |
| %54 %55 %56 | a register: word R0..R15, long RR0..RR14, quad RQ0..RQ12 (vlo its number) |
| %58 | a condition code (vlo the code): FLU %01, LT %01, FLEU %02, LE %02, FLE %03, ULE %03, FUN %04, OV %04, PE %04, MI %05, EQ %06, FEQ %06, FLT %07, ULT %07, NT %08, FGE %09, GE %09, FGT %0A, GT %0A, FGU %0B, UGT %0B, FORD %0C, NOV %0C, PO %0C, PL %0D, FNEU %0E, NE %0E, NZ %0E, FGEU %0F, NC %0F, UGE %0F, P %10, V %10, S %20, Z %46, C %87 |
| %59 %5B %5D | FLAGS; NVI, VI; the control registers FCW, REFRESH, PSAP, NSP and their halves |
| %5E | an instruction of the floating point unit (extra byte in grp) |
| %64 %65 | the flags and modes of the floating point unit |
| %66 | a constant (CONSTANT) |
| %67 %68 | a number, a string |
| %69 %6A | a field of a record (guess: field and SIZEOF take them) |
| %6B | a label, a variable, a procedure (attr: 4 defined, 1 absolute, 8 EXTERNAL, %10 GLOBAL, %80 INTERNAL, %20 used, %40 hidden) |
| %6C %6E %6F %70 %71 %72 | aliases (vlo the symbol they name): a local copy, a further label on the same place, an array or record variable and their local copies |
| %6D | a DO block (vlo its top, vhi its end label) |
| %73 %74 %75 | the types BYTE, WORD, LONG (as type numbers, not symbols) |
| %76 %7A | an array type, a dimension of it |
| %77 %7E | a record type (guess for %77), %78 a type name |
| %79 | undefined |
| %7D | the end of the source |
| %7F %80 %81 %82 | an open jump of JPR/CALLR (jpr.p): its label, its place, its target, an offset |

The keywords (code: name): IF %A0, FI %A1, DO %A2, OD %A3, LOR %A4, LAND %A5, END %A8, MOD %A9, LNOT %AA, LXOR %AB, BYTE %AC, SHORT_INTEGER %AC, CASE %AD, ELSE %AE, EXIT %AF, FROM %B0, THEN %B1, TYPE %B2, INTEGER %B3, WORD %B3, ARRAY %B4, ENTRY %B6, LOCAL %B7, GLOBAL %B8, MODULE %B9, RECORD %BA, REPEAT %BB, CONSTANT %C0, EXTERNAL %C1, INTERNAL %C2, PROCEDURE %C3, SIZEOF %CA, SHL %CE, SHR %CF, LABEL %D2, LONG %D5, LONG_INTEGER %D5, SEG %D8, OFFSET %D9, JPR %DA, CALLR %DB.

The operators (ops1, ops2 of scanner.p): %85 + %86 - %87 * %88 / %89 ( %8A ) %8B [ %8C ] %8D . %8E # %8F @ %90 = %91 :
%92 < %93 > %94 $ %95 | %96 ? %97 := %98 <> %99 <= %9A >= %9B << %9C >> %9D // (a comment to the end of the line).
In the postfix of an expression (opbuffer): %20 a byte, %21 a word, %22 a long constant, %23 a symbol, %45 an offset,
%25 <<segment>>, %CB negation, the operators by their codes; %17 .. %18 enclose an expression that needs a record.

## cpu.p: 0x46e8..0x59f4 (shared with pass 2)

| Addr | Name | Type | Init | Meaning | Modules |
|---|---|---|---|---|---|
| 46e8 | x46e8 | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 46ea | jflag | BYTE |  | option -j | cmdline, cpu, jpr |
| 46ec | ERRCNT | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 46ee | x46ee | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 46f0 | fflag | BYTE |  | option -f (pass1 init: the permanent symbols of kind ^ only with it) | cmdline, cpu, init |
| 46f2 | hashtab | ARRAY [2039 WORD] |  | the hash of the symbol table: symbol indices, 0 free, 1 freed (symtab.p) | cpu, init, recur, symtab |
| 56e0 | ifilebuf | ARRAY [256 BYTE] |  | the block buffer of the intermediate file (unit 7, iputbyte) | cpu, ifile, p1main, plzio |
| 57e0 | ifilecount | WORD |  | bytes in ifilebuf | cpu, ifile, p1main |
| 57e2 | ifileflg | BYTE |  | TRUE when a block of ifilebuf was written | cpu, ifile |
| 57e3 | ioerrn | BYTE |  | the return code of the last put/get | cmdio, cpu, ifile |
| 57e4 | iolun | BYTE |  | the logical unit of the last I/O (for the message of fatal) | cmdio, cpu, ifile |
| 57e5 | mlist | BYTE |  | option -l (listing) | cmdline, cpu |
| 57e6 | longtable | ARRAY [4 BYTE] | [3 4 6 4] | the size of a long JPR/CALLR per jump group (grp: 1 nonsegmented, 2 segmented) | cpu, jpr |
| 57ea | nextpos | WORD | 1 | the next free word of the symbol space (symbol index) | cpu, init, jpr, symtab |
| 57ec | nextsect | BYTE | 2 | the number of sections (2: the predefined ones) | cpu, direct, jpr |
| 57ed | obj | BYTE | TRUE | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 57ee | ovfflag | WORD | 0 | option -z (zobj output, t.out) | cmdline, cpu, soverlay |
| 57f0 | inovl | BYTE |  | TRUE in the overlay of pass 2 (ovmain) | cpu, main |
| 57f1 | pcprnt | BYTE |  | option -@ | cmdline, cpu |
| 57f2 | print | BYTE |  | option -p | cmdline, cpu |
| 57f3 | RCODE | BYTE |  | a return code of PUTSEQ | cpu, p1main, plzio, scanner |
| 57f4 | RET_BYTE | WORD |  | a count of put | cpu, initial, instruct, jpr, longmath, p1main |
| 57f6 | sectab | ARRAY [15 SECT] | [[0 0 0 0 0 0 0 0 %FF] ...] | the sections (SECT), 15 at most | cpu, declare, direct, ifdo, init, initial, instruct, jpr, parser |
| 58c8 | x58c8 | BYTE |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 58c9 | segmode | BYTE |  | TRUE after the directive %EA (segmented: addresses of 4 bytes, warnings %AA, %5C) | cpu, direct, expr, instruct, jpr, recur |
| 58ca | shorttable | ARRAY [4 BYTE] | [2 2 2 2] | the size of a short one per jump group | cpu, jpr |
| 58ce | stb0index | WORD | %FFFF | the end of the symbol space in the data (symchunk: the first block takes over from it) | cpu, plzio, symtab |
| 58d0 | symchunk | ARRAY [6 BLK] | [[%FFFF NIL 0] ...] | the memory blocks of the symbol space (BLK; newblk, grow) | cpu, symtab |
| 58f4 | symptr | WORD |  | a symbol record (SYM), the one last looked at | cpu, declare, direct, ifdo, init, parser, recur, scanner, symtab, types |
| 58f6 | trace | BYTE |  | option -^ (trace: the source and the errors on unit 2) | cmdline, cpu, ifile, jpr, scanner |
| 58f7 | x58f7 | BYTE |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 58f8 | x58f8 | WORD |  | ? (no code of the resident part or of pass 1 uses it: pass 2) | cpu |
| 58fa | verbose | BYTE |  | option -v (the pass messages) | cmdline, cpu, p1main |
| 58fb | uoption | BYTE |  | option -u (undefined names external) | cmdline, cpu |
| 58fc | abortmsg | ARRAY [* BYTE] | '%RAssembler abort%R' | a message text (internal) | cpu |
| 590d | x590d | BYTE | %10 | ? (no code of the resident part or of pass 1 uses it: pass 2) (internal) | cpu |
| 590e | errbuf | ARRAY [* BYTE] | '      error on ' | a message text (internal) | cpu |
| 591d | m_std | ARRAY [* BYTE] | 'standard output' | a message text (internal) | cpu |
| 592c | m_src | ARRAY [* BYTE] | 'source' | a message text (internal) | cpu |
| 5932 | m_lst | ARRAY [* BYTE] | 'listing' | a message text (internal) | cpu |
| 5939 | m_obj | ARRAY [* BYTE] | 'object' | a message text (internal) | cpu |
| 593f | m_int | ARRAY [* BYTE] | 'intermediate' | a message text (internal) | cpu |
| 594b | m_rel | ARRAY [* BYTE] | 'relocation' | a message text (internal) | cpu |
| 5955 | m_tmp | ARRAY [* BYTE] | 'temporary object' | a message text (internal) | cpu |
| 5965 | m_file | ARRAY [* BYTE] | ' file%R' | a message text (internal) | cpu |
| 596b | m_read | ARRAY [* BYTE] | '%RRead ' | a message text (internal) | cpu |
| 5971 | m_write | ARRAY [* BYTE] | '%RWrite' | a message text (internal) | cpu |
| 5977 | m_seek | ARRAY [* BYTE] | '%RSeek ' | a message text (internal) | cpu |
| 597d | m_open | ARRAY [* BYTE] | '%ROpen ' | a message text (internal) | cpu |
| 5984 | bp | ^BLK |  | (internal) | cpu |
| 5986 | base | WORD |  | (internal) | cpu, fio, instruct, jpr, scanner |

## p1main.p, pass1.p, noncom.p: 0x59f4..0x5b9c (pass 1 only)

| Addr | Name | Type | Init | Meaning | Modules |
|---|---|---|---|---|---|
| 59f4 | ovbase | WORD | %8E38 | the address the loader of pass 2 reads its data to | p1main, soverlay |
| 59f6 | p1msg | ARRAY [* BYTE] | 'Pass 1 complete%R' | a message text | p1main |
| 5a06 | x5a06 | BYTE |  | ? (no code of pass 1 uses it) | pass1 |
| 5a07 | typ | BYTE | TRUE | class of the current token | declare, direct, parser, pass1, recur, scanner, types |
| 5a08 | tok | BYTE | TRUE | kind of the current token | declare, direct, expr, ifdo, initial, instruct, jpr, parser, pass1, recur, scanner, types |
| 5a09 | sflags | BYTE | TRUE | attr of the current token | declare, direct, instruct, pass1, scanner |
| 5a0a | lflags | BYTE | 2 | bit 0: a new line before the current token; bit 1: before the next one | direct, pass1, scanner |
| 5a0c | tvalhi | WORD | TRUE | value of the current token, high word | declare, direct, init, pass1, recur, scanner |
| 5a0e | slocation | WORD | TRUE | value of the current token, low word | declare, direct, instruct, jpr, pass1, recur, scanner, xopcode |
| 5a10 | nexttyp | BYTE | TRUE | class of the next token | pass1, scanner |
| 5a11 | nexttok | BYTE | TRUE | kind of the next token | declare, initial, instruct, pass1, recur, scanner |
| 5a12 | nextsflags | BYTE | TRUE | attr of the next token | pass1, scanner |
| 5a14 | nextsection | WORD | TRUE | value of the next token, high word | init, pass1, scanner |
| 5a16 | nextslocation | WORD | TRUE | value of the next token, low word | pass1, scanner |
| 5a18 | condcode | BYTE |  | the condition code of the instruction (JPR, the jumps of IF: 6 EQ, %0E NE) | ifdo, instruct, jpr, pass1 |
| 5a1a | cndlevel | WORD |  | the depth of $IF | direct, pass1 |
| 5a1c | cpbid | WORD |  | the symbol of CPB (IF CASE on a byte) | ifdo, init, pass1 |
| 5a1e | cplid | WORD |  | the symbol of CPL (IF CASE on a long) | ifdo, init, pass1 |
| 5a20 | cpwid | WORD |  | the symbol of CP (IF CASE on a word) | ifdo, init, pass1 |
| 5a22 | curid | WORD |  | symbol of the current token | declare, direct, ifdo, init, instruct, parser, pass1, recur, scanner, types |
| 5a24 | curprocid | WORD |  | the procedure being assembled (0 outside) | declare, direct, pass1, scanner |
| 5a26 | cursym | PSYM |  | the symbol record last entered (addsymbol, init) | init, pass1, symtab |
| 5a28 | datasectid | WORD |  | the section header symbol 2 (not used under UNIX) | direct, init, pass1 |
| 5a2a | deflabfound | BYTE |  | ? (read by checklabdef, never written in pass 1) | declare, pass1 |
| 5a2c | dolabelid | WORD |  | the DO label of the innermost DO (EXIT, REPEAT) | ifdo, pass1 |
| 5a2e | emptybrks | BYTE |  | TRUE when ] came before all elements were initialised | declare, initial, pass1 |
| 5a30 | x5a30 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a32 | eols | WORD |  | new lines not yet written as record %15 | ifile, pass1, scanner |
| 5a34 | endopbufptr | WORD |  | the end of the expression in opbuffer (initexpr) | ifile, initial, pass1 |
| 5a36 | x5a36 | BYTE | 'R' | ? (no code of pass 1 uses it) | pass1 |
| 5a38 | x5a38 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a3a | x5a3a | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a3c | x5a3c | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a3e | x5a3e | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a40 | x5a40 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a42 | lastlabelid | WORD |  | the label of the line before (several labels on one place) | declare, ifdo, instruct, pass1 |
| 5a44 | lastlocal | WORD |  | the local names of the procedure (linked by vhi; localdelete) | declare, pass1, recur |
| 5a46 | lastopbufptr | WORD |  | the start of the expression in opbuffer | expr, ifile, instruct, pass1 |
| 5a48 | lastopr | BYTE |  | the last byte put into oprbuf | ifdo, ifile, pass1 |
| 5a4a | lastpsym | WORD |  | the first symbol index behind the permanent symbols | init, pass1, symtab |
| 5a4c | lc | WORD |  | the location counter of the current section | declare, direct, ifdo, ifile, initial, instruct, jpr, parser, pass1, xopcode |
| 5a4e | listoff | BYTE |  | the nesting of $LISTOFF | direct, pass1 |
| 5a4f | localdecl | BYTE |  | TRUE while LOCAL is read | declare, direct, pass1, recur, scanner |
| 5a50 | x5a50 | BYTE |  | ? (no code of pass 1 uses it) | pass1 |
| 5a51 | locflag | BYTE |  | TRUE when the record of lc was written (advpc) | direct, ifile, initial, pass1 |
| 5a52 | locmode | BYTE |  | 1: the section is absolute (ORG), 0: relocatable | declare, direct, ifdo, ifile, initial, instruct, jpr, parser, pass1 |
| 5a54 | longval | WORD |  | the value of $ABS/$REL | direct, pass1 |
| 5a56 | x5a56 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a58 | initmode | BYTE |  | the initialisation of a declaration: 1 none, 2 a list, 3 one expression, 4 a string | declare, initial, pass1 |
| 5a5a | modid | WORD |  | the symbol of the module name | direct, init, parser, pass1 |
| 5a5c | nexteols | WORD |  | new lines read since the last token | pass1, scanner |
| 5a5e | nextid | WORD | 2 | symbol of the next token | parser, pass1, scanner |
| 5a60 | nextloc | WORD | 999 | lc behind the last code written (999 at the start) | ifile, pass1 |
| 5a62 | pnval | PW |  | #nextsection: the long value of the next token | init, pass1, scanner |
| 5a64 | noerror | BYTE | TRUE | TRUE: report a full opbuffer or oprbuf (error %EC) | ifile, pass1 |
| 5a65 | nostars | BYTE |  | TRUE where an open dimension [* ..] is not allowed | declare, pass1, types |
| 5a66 | nxt_ch | BYTE | TRUE | the current source character | pass1, scanner |
| 5a68 | x5a68 | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a6a | oprexprflag | BYTE |  | TRUE when the expression needs a record of its own (%18) | expr, ifile, instruct, pass1, recur |
| 5a6c | progsectid | WORD |  | the section header symbol 0 (not used under UNIX) | direct, init, pass1 |
| 5a6e | x5a6e | WORD |  | ? (no code of pass 1 uses it) | pass1 |
| 5a70 | regsectid | WORD |  | the section header symbol 1 (not used under UNIX) | direct, init, pass1 |
| 5a72 | sameflag | BYTE | TRUE | TRUE: hidden symbols (attr %40) are not found (same) | pass1, recur, symtab |
| 5a73 | savesc | BYTE | 1 | the default section of declarations (1 data, 0 code) | direct, initial, pass1 |
| 5a74 | sc | BYTE | TRUE | the current section (index of sectab, %FF none) | declare, direct, ifdo, initial, instruct, jpr, parser, pass1 |
| 5a75 | x5a75 | BYTE |  | ? (no code of pass 1 uses it) | pass1 |
| 5a76 | ptval | PW |  | #tvalhi | init, pass1 |
| 5a78 | sectdefault | BYTE | TRUE | TRUE under $SDEFAULT | direct, initial, pass1 |
| 5a79 | seencode | BYTE |  | TRUE after the first line of code ($SEGMENTED is too late then) | direct, instruct, pass1 |
| 5a7a | sflag | BYTE |  | the scope of the declarations: %10 GLOBAL, 8 EXTERNAL, %80 INTERNAL or TYPE, 2 CONSTANT | declare, direct, parser, pass1 |
| 5a7b | stararray | BYTE |  | TRUE for an open dimension [* ..] | declare, initial, pass1 |
| 5a7c | x5a7c | WORD | 1 | ? (no code of pass 1 uses it) | pass1 |
| 5a7e | symtab_top | WORD | %7FFF | the end of the symbol space (symbol index) | init, pass1, symtab |
| 5a80 | x5a80 | WORD | TRUE | ? (no code of pass 1 uses it) | pass1 |
| 5a82 | x5a82 | WORD | 2 | ? (no code of pass 1 uses it) | pass1 |
| 5a84 | pwtab | PW |  | #wtab[0]: the first symbol behind the permanent ones | init, pass1 |
| 5a86 | errmsg | ARRAY [* BYTE] | 'ERROR ' | the text of an error (-t) | cmdio, pass1 |
| 5a8c | opbuffer | ARRAY [128 BYTE] |  | the instruction buffer: the bytes of one statement before it goes to the intermediate file | expr, ifdo, ifile, initial, instruct, pass1 |
| 5b0c | oprbuf | ARRAY [6 BYTE] |  | the opcode buffer (putc2) | ifdo, instruct, pass1 |
| 5b12 | tokbuf | BYTE |  | the length of the token text (tokstr points here) | declare, initial, pass1 |
| 5b13 | toktext | ARRAY [127 BYTE] |  | the token text | initial, pass1 |
| 5b92 | endopbuf | ^BYTE | #opbuffer[127] | #opbuffer[127] | ifile, pass1 |
| 5b94 | endopr | ^BYTE | #oprbuf[5] | #oprbuf[5] | ifile, instruct, pass1 |
| 5b96 | opbufptr | ^BYTE | #opbuffer[0] | the fill pointer of opbuffer | expr, ifdo, ifile, initial, instruct, pass1 |
| 5b98 | oprptr | ^BYTE | #oprbuf[0] | the fill pointer of oprbuf | ifdo, ifile, instruct, pass1 |
| 5b9a | tokstr | ^BYTE | #tokbuf | #tokbuf: the token as a counted string | pass1, recur, scanner |
| 5b9c | s8k2 | ARRAY [* BYTE] | 's8k2,%R' | a message text (internal) | noncom |

The data of the other modules of pass 1 (jpr.p 0x5bae.., scanner.p 0x5c8a.., ifile.p 0x5f28.., ...) stand in their
modules, each with a comment.
