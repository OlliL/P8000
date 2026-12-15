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
- `uimage infile [-o outfile]`: zobj to a.out (outfile a.out by default; without infile the usage message, measured
  2026-12-13).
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

## 7. The catalogue of plzcg (step 0.3, measured 2026-12-12)

`host/recon/plzcat.py [NAME ...]` compiles the test modules `host/recon/plzcat.d/NAME.p` (frame1, params, arith,
access, control, data) with the original plzsys, plzcg -l, uimage and prints the symbolic listing of plzcg next to the
source (`L:n(R14)` frame, `G:n` global data of the module, `E:n` external, `P` code; the listing shows the count of
`ldm` one less: `#5` for six registers). What follows is read off those listings; a rule marked "guess" is not yet
confirmed by a second case.

### 7.1 Frame and procedure

- Prologue `push @r15,r14; ld r14,r15`, then one `dec r15,#n` (`sub r15,#n` above 16) for 12 bytes of safe register
  room plus the locals; the locals lie from %FFF2 down in the order of their declaration (x %FFF0, y %FFF2 for `LOCAL x y
  WORD`: the first declared lowest, guess), a BYTE local takes a word.
- `ldm %FFF4(r14),r8,#6` only when the body uses one of r8..r13; then all six are saved and restored.
- The register parameters are pushed below the locals, the last register first (`push @r15,r6; push @r15,r7` for two
  words: a %FFEC, b %FFEE); a BYTE parameter is pushed as its word (`push @r15,r7`, the byte at the odd address
  %FFF3); a LONG as `pushl @r15,rr4`. Parameters on the stack are read above the return address (`L:4(R14)`).
- The results (RETURNS) get frame words below the parameters (`dec r15,#2` per word, `dec r15,#4` for word and byte),
  are loaded into r2, rl3, ... before the epilogue (`ld r2,..; ldb rl3,..`).
- Epilogue `[ldm r8,%FFF4(r14),#6;] ld r15,r14; pop r14,@r15; ret`. One copy at the end; RETURN jumps there.
- Arguments: r7, r6, ... r2 (a LONG into the highest free pair: `el(WORD LONG WORD)` gives r7, rr4, r3); the seventh
  word goes to the stack (`ld r0,..; ld 0(r15),r0` into a word reserved before, `inc r15,#2` after the call). Several
  results: `gw, gb := er2` stores r2 and rl3.

### 7.2 Registers and values

- Word operations take the safe registers from r13 down (r13, r12, r11, ...), a product or quotient a pair or quad
  (`mult rr10`, `div rr12`, `multl rq8`); byte operations take rh7, rl7, rl6, ... (the scratch registers); a byte
  widened to a word uses its scratch word register (`ldb rl7,..; xorb rh7,rh7`).
- plzcg remembers what a register holds across statements: after `a := WORD x` (r7 = x widened), `x := BYTE a` is
  `stb x,rl7` and `i := INTEGER a` is `st i,r7`; after `w := lr.f2` in r8, `aw[ix] := w` stores r8. The next statement
  takes another register (r13, then r12, r11, then r13 again in arith: least recently used, guess).
- Constants: `ldk` for 0..15, `ld #n` else; `x := 0` is `st x,#0` (`stb`); `a += 1` is `inc a,#1` in memory;
  `b + 1` `inc r,#1`; `* 4` `sll r,#2`; `/ 2` (WORD) `srl r,#1`.

### 7.3 Arithmetic

- WORD `/` and MOD are unsigned in a sequence: `xor rH,rH; ld d,c; test d; jr mi,+2; div rr,d; jr t,+4; cp lo,d;
  jr ult,+1; inc hi,#1` (`sub lo,d` for MOD): the high bit of the divisor handled by hand. INTEGER `/` and MOD: `exts
  rr; div rr,..`. ABS: `bit r,#15; jr eq; neg r`. NOT `com`, unary minus `neg`.
- BYTE arithmetic in byte registers (`addb`); BYTE `*` and `/` widened to words (`xorb rh,rh`), SHORT_INTEGER with
  `extsb`. LONG with `addl`, `multl rq`, the unsigned `divl` sequence as for WORD; `LONG a` is `ld r11,a; xor r10,r10`.

### 7.4 Data access

- Globals and INTERNAL data absolute (`G:n`), in the order of their declaration, words on even addresses, a BYTE
  followed by a pad byte when a word follows; RECORD fields aligned the same way (`R RECORD [f1 BYTE f2 WORD f3 ^R]`:
  0, 2, 4, size 6).
- Index: WORD element `sla r,#1; ld r,G:a(r)`; BYTE element `ldb rh7,G:a(r)`; a BYTE index widened first
  (`ldb rl7; xorb rh7,rh7; sla r7,#1`); a record element `mult rr8,#size` then `G:a+field(r9)`; two indices: the
  first times the row size by `mult`, the second by `sla`, added. A local array: `add r,r14; ld r,L:a(r)`.
- Pointer: `ld r,p; ld r,r(field)` (`ld r9,r10(2)` for `p^.f2`), `@r` for offset 0; chains load link by link.
  `#v` is `lda`; `INC p` is `inc p,#size` in memory.
- Whole structures (`a := b`, arrays and records): `lda` both, `ldk n`, `ldirb @dst,@src,n` (bytes, also for words).

### 7.5 Control

- IF: the condition jumps over the THEN part on the negated relation (`cp; jr ne` for `=`); unsigned relations
  `ult/ule/ugt/uge` for WORD, BYTE, pointers, signed `lt/le/gt/ge` for INTEGER; a comparison with a constant `cp
  G:a,#n` in memory (`cpb` for bytes), else `ld r; cp r,G:b`. ELSE: `jr t` over the ELSE part. ANDIF and ORIF jump
  in the chain.
- DO/OD: the test at the top as written, `jr t,-n` back; EXIT, REPEAT, RETURN direct jumps (labels: the listing shows
  `LABEL n` where a jump goes; an empty jump `jr t,+0` is kept).
- Select (`IF e CASE ...`): `ld r,e; lda r,table; ldk n,#cases+1; cpir r,@t,n,eq; sla n,#1; ld r,G:adr(n); jp
  @r`: a table of the case values and one of the addresses in the data of the module (cpirb for a BYTE selector).

### 7.6 Data of the object (uimage)

- Every variable of the module is in the data section, initialized or not (no bss); text constants (`#'text'`)
  behind the variables. GLOBAL names get `_` (`_gw`, `_d`); INTERNAL ones no symbol; no section symbols.
- Initial values in the data: BYTE `78 00` (pad), LONG `00 00 00 07`, `ARRAY [* BYTE] := 'hello%R'` the bytes, a
  pointer `#msg[0]` an address (relocated).
- Constants above 65535 are error 240 (also for LONG: `gl LONG := 70000`).
### 7.7 Read off libp.a (step 2.1, 2026-12-13)

PLZ.IO.N.p of libp.a, written from the member, compiles to the whole member (src/lib/libp); what it showed beyond 7.1-7.6:
- Byte parameters: the first into rl7, the second into rh7 (`(c1 BYTE, c2 BYTE, p ^BYTE, n WORD)`: rl7, rh7, r6, r5; rh7
  pushed through rl1: `ldb rl1,rh7; push @r15,r1`); a single BYTE result in rl2, a second result in rl3.
- `IF ... THEN EXIT FI` as the last statement of a DO is one jump back on the opposite relation (`cpb i,#0; jr ne,top`).
- `p := INC p`, `p := DEC p`: `inc p,#1`, `dec p,#1` in memory (`p += 1` on a pointer is error 44). `#a[0]` for the
  address of an array as `^BYTE` (`#a` is error 160 or 156); `NIL` for the null pointer (`= 0` is error 162).
- WORD `MOD 10`, `/ 10` (a constant divisor below %8000): `xor hi,hi; ldk r,#10; div rr,r`, no sign test.
- A constant expression is not folded: `i := 7 - 1` is `ldb rh7,#7; decb rh7,#1`.
- `rc := BYTE f()` (a WORD result into a BYTE): `push @r15,r2; pop r7,@r15; ldb rc,rl7`.
- Arguments that need the stack order (`lseek(LuTable[lu], pos, WORD mode)` with pos LONG) are pushed and popped into
  r7, rr4, r3; `-1 = pos` (the constant first, LONG): `ldl rr12,#1; xor r10,r10; xor r11,r11; subl rr10,rr12; cpl
  rr10,pos`.
- `LONG hi * 256 * 256` is `slll rr,#8` twice.
- The select `IF mode CASE 0 ... CASE 3 ... ELSE ... FI` (BYTE): the values in reverse order and one byte more (`03 02 01
  00 00`), `ldk n,#5; cpirb`; the address table behind, ELSE first.
- `ARRAY [* BYTE] := '...'` of odd length: the next byte array follows without a pad.

### 7.8 Read off the resident part of /bin/as (step 3.1, 2026-12-13)

PLZ/SYS:
- A string of two characters is a WORD constant: `ARRAY [2 BYTE] := '.i'` is error 43; write `['.' 'i']`. A list repeats
  its last value with `...`: `NAME ARRAY [71 BYTE] := [%0D ...]`, records too: `[[%FFFF NIL 0] ...]`.
- `p := INC INC INC p` is one `inc p,#3` (`p += 3` on a pointer is error 44, `p := p + 3` error 150). A pointer is
  converted by the name of a pointer type (`PTYP #wtab[n]`); a WORD is not converted into a pointer (error 160).
- `v += e` evaluates e first and adds the variable from memory: `p^ += 'A' - '0' - 10` is `ldb rh7,#'A'; subb rh7,#'0';
  decb rh7,#10; addb rh7,@p`; `r += r` is `ld r13,r; add r13,r` (`r := r + r` adds the register to itself).
- `0 - n` is `xor r13,r13; sub r13,n`; `-n` of a parameter in an argument list is a warning and other code.
- `n^ > LONG_INTEGER 0` puts the constant into a register pair (`xor r3,r3; xor r2,r2; cpl rr0,rr2`); `n^ > 0` compares
  with an immediate.
- `IF n = 0 THEN RETURN FI` as the last statement of a DO keeps `jr eq,end; jr top` (EXIT there becomes one `jr ne,top`).
- `IF (a ORIF b) ANDIF c` takes parentheses. A CASE may be empty (`CASE %80 THEN` and the next CASE: `jr end`).
- A procedure called before its definition cannot be in the same module (no forward declaration): the order of the code
  shows the module bounds (cpu.p, main.p of src/cmd/plz/asm).
- The EXTERNAL heading of the caller decides the code of the call, not the definition: a BYTE parameter declared WORD
  by the caller is loaded by `ldk r7,#2`, by `ldb rl7,#%02` where the caller says BYTE.
- `BYTE code` of a WORD parameter: `ld r7,code; ldb rl7,rl7` (a move of a register to itself).
- `IF ALIGN <> 0` of a CONSTANT is not folded: `ldb rh7,#1; cpb rh7,#0`.

PLZ/ASM:
- An EXTERNAL variable is a common of its size (`.comm`): `_end` must be declared as LABEL, not WORD.
- `$SECTION name_p` puts the following declarations into the code section (zero bytes in the code: endres.s).
- A string longer than about 80 characters is error 230; a string in a list of bytes is error 120: one character a
  constant (`[%50 %00 'A' 'R']`).
- A second entry name: `GLOBAL _BGETSEQ LABEL` and `_BGETSEQ:` in the body; IF/FI on flags and `jr` to labels both
  work in a procedure.
- PLZ/SYS writes `_` before GLOBAL and EXTERNAL names; a PLZ/ASM module writes it itself where it meets them.

- Not yet in the catalogue: the options -nd, -nc (what they change in the object), -s, SHORT_INTEGER relations,
  structure comparison, the code of the select for a dense range, procedures with more than one RETURN, nested
  calls in arguments. They are added when a procedure of the originals needs them.

### 7.9 Read off the overlay of pass 1 of /bin/as (step 3.1, 2026-12-13)

PLZ/SYS:
- The table of a select holds every value of the source in reverse order, the values of one CASE too (`CASE 4 / CASE
  7 6 / CASE 5` gives `05 06 07 04 00`); the bodies are in source order. The order of the values is thus read off the
  data, not the code.
- The end of a CASE or IF that is the last statement of a DO jumps to the top of the DO directly; `ELSE EXIT` puts the
  exit into the address table and keeps a dead `jr`. No jump follows EXIT, REPEAT or RETURN: `EXIT` as the last
  statement of a DO gives no `jr top`, an IF whose branches end so gives no jump over its ELSE.
- Constants are not folded: `128 - 1` is `ldb rh7,#%80; decb rh7,#1`, `+ 8 + 1` two `inc`.
- `x := x + y` loads x first, `x += y` loads y first.
- `INC p` as a statement is error 90 (`p := INC p`). `word` is a key word (error 62).
- `a, b := f(...)` then `IF b = 0` compares the result register (`cp r3,#0`); a DO between them (a label) makes it
  read the variable again.
- `WORD b * 2` is `sll`, `INTEGER b * 4` `sla`; `w / 256` is `srl #8`, `w * 256` `sll #8`. A record of 3 bytes takes 4
  in an array (`#qt^[i]`: `sla #2`).
- A variable read again right after it was stored (`x := v` then `IF v CASE`) shows a label between them: a DO
  (oper in instruct.p: `DO IF v CASE ... FI EXIT OD`, the EXIT gives no code). An unused local shows only in the size
  of the frame (`dec r15,#14` for `#12`).
- `256 * WORD b` is `mult rr6,#%0100`, `WORD b * 256` `sll r7,#8`. After `v := ...` the register of v stays taken in
  the next statement for a WORD variable, not for an element `a[1]`: two WORDs, not an array, where the code shows it.
  (The example of 2026-12 in expr.p of as, two WORDs at 0x5f86, is a long `templong1 LW` in u8as and compiles the
  same.)
- Two neighbouring procedures that call the same procedure with a constant once as WORD (`ld r7,#%003C`) and once
  as BYTE (`ldb rl7,#%42`) are in two modules (two EXTERNAL headings): a module bound without data (0x9f5a).
- plzcmp masks the addresses of calls and jumps: a wrong callee or a wrong jump target inside a module passes; only
  the link of the whole program shows them (the link of /bin/as found four).
- Parameters: the first in r7, the next in r6, r5; BYTE parameters share a register (`rl6`, `rh6`); the callee saves
  them in reverse (`push r6; push r7`), so the frame offsets show the order.

### 7.10 Read off plzsys and plzcg (step 4, 2026-12-15)

- `INC p` as an argument or left operand: `lda r7,r13(#n)`; as a statement `p := INC p`: `inc mem,#n`. `INC INC p` is
  folded.
- `v += 1`: `inc v,#1`; `v := v + 1`: `ld r,v; inc r,#1; ld v,r`. `v += c` loads v again, `v := v + c` takes a register that
  holds it; `p^ += c` computes the address once.
- `INTEGER x / 2` is `sra`, WORD `srl`; `WORD * 2` is `sll`, the scale of an array index and `INTEGER * 2` `sla`; other
  factors `mult`. `a[i][j]` loads i * row first, with calls in the indices the last one first.
- A result stored into a variable of its own module, or into an external one at offset 0: directly (`ld mem,r2`); into an
  external record or array behind offset 0: over the stack (`push @r15,r2; pop mem,@r15`). So the module a variable belongs
  to can be seen (Desc.Const.p, CloseFiles.p).
- Arguments: those with code of their own first (calls, conversions of a SHORT_INTEGER variable, elements of an array or
  record of another module behind offset 0), then the simple ones in their order.
- `BYTE %FF` as an argument: `ld r7,#%00FF; ldb rl7,rl7`. `WORD (-%0C)`: `ldk r13,#12; neg r13`; without the conversion the
  constant is negative. `f + 0`: `push @r15,r2; pop r13,@r15; ld r6,r13`, the addition itself is dropped.
- `f(x) > g(x)`: the left side first, then `cp` of the right one with it.
- Initial values: the list of one variable holds 1000 bytes (error 234), so a long table is cut into several variables.
  `ARRAY [n BYTE] := 'text'` of the exact length is error 121 (`[* BYTE]`), a text in a nested array too.
- A parameter on the stack that the procedure does not use is seen only at its calls.
