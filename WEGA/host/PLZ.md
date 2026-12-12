# PLZ: the language family and its tools (increment 170)

What is needed to write PLZ/SYS and PLZ/ASM sources that the original tools of WEGA compile to the bytes of the
originals. Sources: the Report on the Programming Language PLZ/SYS (Snook, Bass, Roberts, Nahapetian, Fay; Springer
1978; "Report" below, with its section numbers), the PLZ/SYS grammar (html), WEGA Dienstprogramme Band A part 5 (as),
part 6 (plzsys, plzcg, plz, uimage), part 7 (U8000 calling conventions), the Zilog Z8000 PLZ/ASM manual (z8000asm.pdf).
The inventory of the PLZ files of the root: `host/KNOWLEDGE.md`, "The PLZ files of the root".

## 1. The family

PLZ (Programming Language Zilog) is a family of languages that share a kernel grammar: the module, the declaration
classes, the data declarations and the control structures (IF/FI, DO/OD, EXIT, REPEAT). PLZ/ASM is the assembler of the
family (machine instructions inside that structure: procedures with ENTRY, IF/DO built from flags); PLZ/SYS is the
high level member (expressions, assignments, typed procedures). Modules of both link together, and with C (Band A
6-8: the U8000 calling conventions are common to C, PLZ/SYS, Pascal and PLZ/ASM).

## 2. PLZ/SYS, the language (Report)

- **Lexical** (Report 3, 12.1): identifiers `letter (letter|digit|_)*`, case matters; keywords all upper or all lower
  case (`GLOBAL`, `global`, not `Global`). Comments `! ... !`. Numbers decimal or `%hex`. Strings `'...'`, escapes `%R`
  (CR), `%L`, `%T`, `%P`, `%Q`, `%hh`. Comma, semicolon and colon are blanks: a list is separated by blanks, so `4,-2,1`
  is the two values `4-2` and `1` (Report 12.4; write `(-2)` or `0-2` in lists).
- **Module** (Report 11): `name MODULE declarations* END name`. Declaration classes, in any order and repeated:
  `CONSTANT` (`id := const_expr`), `TYPE` (`id type`), `GLOBAL` (defined here, exported), `INTERNAL` (defined here,
  module-local), `EXTERNAL` (imported; procedure headings only, parameter names optional). Everything is declared before
  use (one-pass compiler); a pointer type may name a type declared later. No nested procedures; mutual recursion only
  across modules.
- **Types** (Report 6): BYTE (8 bit unsigned), WORD (16 unsigned), SHORT_INTEGER (8 signed), INTEGER (16 signed),
  pointer `^type`; ARRAY `[n m ... type]` (indices 0..n-1, any arithmetic index type, row major), RECORD `[f1 f2 type
  g type ...]`. Type compatibility is by the declared (defined) type name, not the base type: BYTE and a type CHAR BYTE
  do not mix; each structured type written out is a new type. U8000 extensions (Band A 6-9): LONG and LONG_INTEGER (32
  bit), comparison and assignment of whole structures (not with `-t u80`).
- **Variables** (Report 7): `a b c type [:= init]`; initial values only for GLOBAL and INTERNAL (`[...]` lists,
  `...` repeats the last value, `?` leaves one unset, `[]` an unset structure); `ARRAY [* BYTE] := 'text'` sizes the
  array by its initializer. LOCAL only in procedures, not initialized.
- **Procedures** (Report 10): `name PROCEDURE (p1 p2 type q type) RETURNS (r type ...) LOCAL x type ... ENTRY
  statements END name`. Parameters by value; simple types only (pointers to structures). The values of the RETURNS
  variables at RETURN or END are the results; several results: `a, b := f(x)`. A procedure with one result may stand
  in an expression.
- **Statements** (Report 9): `v := e`, `v += e`, `v -= e` (v evaluated once); procedure call `[v v ... :=] p(args)`;
  `RETURN`; `IF cond THEN ... [ELSE ...] FI`; the select `IF e CASE c1 c2 THEN ... CASE ... [ELSE ...] FI`; the only loop
  `[label:] DO ... OD`, left by `EXIT [FROM label]`, restarted by `REPEAT [FROM label]`.
- **Expressions** (Report 8): precedence unary > `* / MOD AND` > `+ - OR XOR` > relations `= <> < > <= >=` > `ANDIF` >
  `ORIF`, left to right. Relations, ANDIF and ORIF (short circuit) only in the condition of an IF. Unary `+ - ABS NOT`,
  `INC p`/`DEC p` (pointer plus/minus the size of its target), `#v` (address; `#'text'` an unnamed byte array),
  `p^` (dereference), `SIZEOF`, type converters `BYTE e`, `WORD e`, `INTEGER e`, a type name (Report 8.1.3: zero
  extension r, sign extension s, truncation t/w). `/` truncates toward zero, MOD has the sign of the left operand.
  Signed or unsigned comparison by the type of the operands.
- **Constants** of PLZ/SYS on WEGA are 16 bit (Band A 6-11: `4/-2` is 0; a string constant at most 2 characters);
  for a LONG target the compile-time value is widened as WORD (zero) or INTEGER (sign) (table 3-1 of Band A). A constant
  before the variable in a relation (`0 < x`) makes the compiler plan a LONG constant and patch it: NOP in the Z code
  (Band A 6-13; write `x > 0`).
- **Not allowed** (Band A 6-13): field selection or indexing on a structured result (`f().a`, `f()[2]`); return a
  pointer instead (`f()^[i]`).

## 3. PLZ/ASM

- A module as in PLZ/SYS: `name MODULE`, `CONSTANT`, `TYPE`, `GLOBAL`/`INTERNAL`/`EXTERNAL` with data declarations,
  procedures `name PROCEDURE ENTRY instructions END name`, `END name` (Band A 5-9; the minimal module needs a class and
  one procedure). IF/DO of the kernel grammar on flags: `IF UGE THEN EXIT FI`, `DO ... OD`.
- as names the sections of a module `NAME_P` (code) and `NAME_D` (data) in the object (KNOWLEDGE.md, "libc check");
  a module name needs two characters or more (host/recon/asorder.d/README.md).
- Constants are 32 bit unsigned (Band A 5-10: `4/-2` = 0); names up to 127 characters; keywords all upper or all lower
  case.
- Options (Band A 5-5): `-d string` (listing head), `-f` (EPU instructions), `-i` (keep the intermediate file .i),
  `-l` (listing .l), `-o file`, `-p` (full listing on the console), `-r` (keep .r), `-u` (undefined names external),
  `-v` (version and pass messages), `-z` (zobj t.out instead of a.out), `-^` (pass 1 trace). The listing head is
  `plzasm    1.6`.
- Error messages: the numbers of the PLZ/SYS compiler (Band A 5-11, 6-14 ff.); 255 is the abort.

## 4. The tools (Band A part 6)

- The chain: `cpp` (optional, `#include`) -> `plzsys file.p` -> `file.z` (Z code) -> `plzcg file.z` -> `t.out` (zobj)
  -> `uimage t.out` -> `a.out` (an object of ld) -> `ld` with the other objects (libc, `/usr/lib/libp.a`). `plz` drives
  it like cc (`plz a.p b.p d.s -o prog`); Z code modules cannot be linked by ld (Band A 6-7).
- `plzsys [-l] [-o file] [-e] [-nd] [-nc] [-t u80|u8000s|u8000ns] file[.p]`: -l listing .l, -e errors to .e, -nd no
  debugger symbols, constants, statement numbers, -nc no CONSTANT symbols; -t u8000ns (default) nonsegmented,
  u8000s segmented (4-byte pointers, words on even addresses), u80 for the Z80.
- `plzcg [-o file] [-s] [-l] [-v] file[.z]`: -s shared code (segmented only: locals and parameters addressed through
  the stack, slower), -l a pseudo assembler listing (.l; no data, no symbols: P code, L local data, G global data),
  -v version and sizes. Errors 1..7 (tables full); greater numbers are errors of the code generator.
- `uimage [t.out [a.out]]`: zobj to a.out (defaults t.out, a.out; measured 2026-12-12).
- Run on the host (measured 2026-12-12; relative paths, the working directory below the scratch directory, never in
  the root): `z8k-emu -r ROOT /usr/bin/plzsys x.p; z8k-emu -r ROOT /usr/bin/plzcg x.z; z8k-emu -r ROOT /usr/bin/uimage`.
- A `main` of PLZ/SYS on WEGA: `main procedure (argc integer, argv ^^byte) returns (retcd integer)`; the system calls
  are in libp.a and libc (`Exit` for exit; no `signal`, no `execl`) (Band A 6-7).

## 5. The U8000 calling conventions (Band A part 7)

- r0..r7 scratch (parameters and results), r8..r13 safe (nonsegmented also r14), r14 the optional frame pointer
  (nonsegmented; rr12 segmented), r15 the stack pointer (rr14 segmented). Safe registers saved as by `ldm` (lowest
  register at the lowest address).
- Parameters left to right into r7, r6, ... r2 (a long into the highest free pair whose byte registers are all free,
  e.g. rr4 when r7 is taken; float into fr3..fr0); when one parameter does not fit, it and all after it go to the stack
  (above the return address). Results into r2, r3, ... r7 (a long into the lowest free pair), then the stack.
- Example (Band A 7-5): `called(int a, long b, long c, int d, int e)`: a r7, b rr4, c rr2, d and e on the stack.

## 6. What plzcg makes of a procedure (measured 2026-12-12)

Test modules compiled by the original plzsys, plzcg, uimage (`-t u8000ns`, no -s):

```
f PROCEDURE (a WORD, b WORD) RETURNS (r WORD) LOCAL x y WORD ENTRY ... END f
    push  @r15,r14              frame pointer
    ld    r14,r15
    dec   r15,#16               12 for the safe registers r8..r13, then the locals: y %FFF2, x %FFF0
    ldm   %FFF4(r14),r8,#6      saved (also when the body uses none of them)
    push  @r15,r6               the parameters below the locals: b %FFEE, a %FFEC
    push  @r15,r7
    dec   r15,#2                the result r %FFEA
    ...                         every variable through the frame; globals absolute
    ld    r2,%FFEA(r14)         the result from its frame word into r2
    ldm   r8,%FFF4(r14),#6
    ld    r15,r14
    pop   r14,@r15
    ret
h PROCEDURE (a WORD) ENTRY END h      (empty body)
    push @r15,r14; ld r14,r15; dec r15,#12; push @r15,r7; ld r15,r14; pop r14,@r15; ret   (no ldm)
```

A call loads the arguments into r7, r6, ... (`ld r7,%FFF0(r14); call g`) and stores the result from r2. The catalogue
of the constructs (step 0.3) continues here.
