# src/cmd/plz/sys: plzsys 4.2 (820422), the PLZ/SYS compiler of Zilog: source to Z code (increment 170, step 4.1)

Built by the Makefile, byte-identical. `plz -c` compiles the modules (PLZ/SYS, `.p`), `as -u` the two PLZ/ASM ones (`.s`).
The modules, their names, their order and their dates are those of the SCCS lines in the binary. The names of variables
and procedures are ours but for those in the trace texts of the original (STORE_OPC, BACKUP, PC, FILE, UFLPOS, PREV_JP,
PJQP, LIN, STMT0, STMT_NUM).

The sources were written by a decompiler, `host/recon/plzdec.py`, from the machine code and the symbol file
`host/recon/plzdec.d/plzsys.sym` (module bounds, types, names, comments). To change a name or a comment, change it there
and run `plzdec.py ../../../host/recon/plzdec.d/plzsys.sym -w src/cmd/plz/sys`, or edit the sources by hand and stop using the
symbol file. PLZ.IO.N.p, Main.asm.s, io.asm.s and pad.s are written by hand. Where a module ends is seen in the data (each
module begins with its SCCS line); for the code a procedure between two modules may belong to either (the calls allow
only a procedure defined before, so a bound is fixed by a call forward: GENP3, INOUTZ, SCANZ, PARD4, PARD6).

## The modules

| Group | Modules |
|---|---|
| code generation | P.GEND1 (data, head of the Z code), P.GEND2 (debugger records, emission), P.GENP0 (store_opc), P.GENP1 (buffers, backup), P.GENP2 (loads, stores, operators, calls), P.GENP3 (jumps, labels), P.GENP4 (changes of finished code), P.GENP5 (the code in records), P.GENP6 (constants, addresses, conversions, the list of errors) |
| tables, files, scanner | P.ERRU (errors), P.firstmod (object table), P.FLAGS.8K (target, options), P.HASHLOOK (search), P.inoutu (files, listing), P.INOUTZ (statement numbers), P.LASTMOD (code buffer), P.mainu (options, end), P.OBJTAB, P.OBJTABZ (types), P.OTDUMP (dump), P.PTR.WORD, P.scan, P.SCANZ (scanner), P.TRACEU (empty trace), P.VERSIONU, PLZ.IO.N, Driver (command line), io.asm |
| declarations | P.PARD1 (errors, operators, constant sums), P.PARD2 (module, constants), P.PARD3 (variables, types), P.PARD4 (structured types), P.PARD5, P.PARD6, P.PARD7 (initial values) |
| statements | P.PARP1 (procedures), P.PARP2 (statements), P.PARP3 (expressions), P.PARP4 (calls, assignments), P.PARP5 (variables, factors, relations) |

## The object table

`objtab` (P.firstmod.p, 24000 bytes) holds the objects from the start up and the characters of the names from the end down.
An object has 10 bytes: `kind` (O...: GLOBAL, INTERNAL, EXTERNAL, TYPE, parameter, field, local, result, constant, label,
dimension, type named before its declaration), `val` (the size of a type, the address or frame offset of a variable, the
number of an external or a procedure, the value of a constant, the offset of a field), `typ` (its type), `id` (length byte
and characters), `link` (the next parameter, field or dimension; the target of a pointer; for a type of the language its
code B...). `basetype` follows `typ` to the type of the language at the end: *B BYTE, *W WORD, *X LONG, *S
SHORT_INTEGER, *I INTEGER, *E LONG_INTEGER, *^ pointer, *A array, *R record, *P procedure, *C constant (fits every
number), *L label, "* " address of a variable (#v), *T address of a string, *N NIL (inittypes, P.OBJTABZ.p).

One-pass compiler: parser and code generation run together. An expression returns its type; constants and addresses are
first stored as codes of their own, and the next code takes them back (`backup`) and stores one code with the address or
the result (`load`, `store`, `unary`, `isincdec`, ...): store_opc remembers the last three codes for that. The code of a
procedure stays in `codebuf` and goes to the temporary file at its end (P.GENP5.p), the data go to the Z code file at
once; `finish` appends the one to the other and fills in the sizes. The left side of an assignment is kept in `lhsbuf`
while the right side is compiled. The Z codes (Q...): named after the templates
of the code generator (../cg/cg2/Parse.p).

## The link

Zilog joined the modules of each group with `ld -r`; its ld rounded the code of the result up to 256 bytes. The ld of WEGA
does so only in the last link, so pad.s gives the zero bytes (204, 46, 20, 54).
