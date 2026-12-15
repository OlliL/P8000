! Format.p: /usr/lib/plzcg3 0x40c8..0x4302 (PLZ/SYS), its data 0x6548..0x6586: from the instructions to the machine
  code !

format MODULE

CONSTANT
  ICASE := %28
  ILABEL := %29
  ISTMT := %2D

TYPE
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]
  INST RECORD [op BYTE size BYTE len BYTE next PINST none WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  alloc PROCEDURE (WORD BYTE) RETURNS (PREGO)
  instop PROCEDURE (PINST) RETURNS (BYTE)
  instsize PROCEDURE (PINST) RETURNS (BYTE)
  nextinst PROCEDURE (PINST) RETURNS (PINST)
  operand PROCEDURE (PINST BYTE) RETURNS (POPND)
  forms1 PROCEDURE (BYTE BYTE BYTE WORD PREGO PADRO POPND POPND)
  forms2 PROCEDURE (BYTE BYTE BYTE WORD PADRO PREGO PADRO POPND)
  forms3 PROCEDURE (BYTE BYTE BYTE WORD PREGO PREGO PREGO POPND)
  getbin PROCEDURE (BYTE BYTE) RETURNS (BYTE WORD)
  flushwords PROCEDURE
  initwords PROCEDURE
  opnds PROCEDURE (BYTE) RETURNS (BYTE)
  memmask BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Format.p%T1.1 11/05/81 12:41:44 - 87wega3.2c.%00'

GLOBAL

  putcode PROCEDURE (i PINST)
  LOCAL
    op BYTE
    size BYTE
    n BYTE
    form BYTE
    o1 POPND
    o2 POPND
    o3 POPND
    o4 POPND
    code WORD
  ENTRY
    initwords
    DO
      IF i = NIL THEN EXIT FI
      op := instop(i)
      IF op
      CASE ILABEL ICASE ISTMT THEN
        i := nextinst(i)
      ELSE
        size := instsize(i)
        form, code := getbin(size, op)
        n := opnds(op)
        IF n > 0 THEN o1 := operand(i, 1) FI
        IF n > 1 THEN o2 := operand(i, 2) FI
        IF n > 2 THEN o3 := operand(i, 3) FI
        IF n > 3 THEN o4 := operand(i, 4) FI
        IF form <= %0C THEN
          forms1(op, form, size, code, PREGO o1, PADRO o2, o3, o4)
        ELSE
          IF form <= %18 ORIF form = %1D THEN
            forms2(op, form, size, code, PADRO o1, PREGO o2, PADRO o3, o4)
          ELSE
            forms3(op, form, size, code, PREGO o1, PREGO o2, PREGO o3, o4)
          FI
        FI
        i := nextinst(i)
      FI
    OD
    flushwords
  END putcode

  newinst PROCEDURE (op BYTE, size BYTE) RETURNS (r PINST)
  LOCAL
    len WORD
    k BYTE
  ENTRY
    len := WORD opnds(op) * 2 + %0A
    r := PINST alloc(len, memmask)
    r^.op := op
    r^.size := size
    r^.len := 0
    r^.next := NIL
    r^.prev := NIL
    k := 0
    DO
      IF opnds(op) = k THEN EXIT FI
      r^.opnds[k] := NIL
      k += 1
    OD
  END newinst

END format
