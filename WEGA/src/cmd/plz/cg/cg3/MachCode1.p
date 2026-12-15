! MachCode1.p: /usr/lib/plzcg3 0x58fe..0x633a (PLZ/SYS), its data 0x6a5e..0x6d04: the words of an instruction by its
  form !

machcode1 MODULE

CONSTANT
  MIMM := 1
  SBYTE := 1
  MREG := 2
  MIR := 3
  MDA := 4
  MX := 5
  MBA := 6
  MBX := 7
  MSX := %0D
  ISLA := %1C
  ISLL := %1D
  ISTMT := %2D

TYPE
  PB ^BYTE
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE reg BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE tag BYTE off WORD atag BYTE val WORD]

EXTERNAL
  badform PROCEDURE (PB)
  opkind PROCEDURE (PADRO) RETURNS (BYTE)
  opreg PROCEDURE (PREGO) RETURNS (BYTE)
  oprelof PROCEDURE (PADRO) RETURNS (WORD)
  opabsval PROCEDURE (PADRO) RETURNS (WORD)
  checkmax PROCEDURE (WORD WORD PB)
  regbits PROCEDURE (PREGO) RETURNS (WORD)
  addrfin PROCEDURE (BYTE PREGO)
  getbin PROCEDURE (BYTE BYTE) RETURNS (BYTE WORD)
  modeof PROCEDURE (PREGO PB) RETURNS (WORD)
  putcw PROCEDURE (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MachCode1.p%T1.1 11/05/81 12:42:54 - 87wega3.2c.%00'
  tf1 ARRAY [* BYTE] := 'Fmt1:invalid mode%00'
  tf2 ARRAY [* BYTE] := 'Fmt2:invalid mode%00'
  tf3 ARRAY [* BYTE] := 'Fmt3:val>16%00'
  tf3b ARRAY [* BYTE] := 'Fmt3:invalid mode%00'
  tf5 ARRAY [* BYTE] := 'Fmt5: val>15%00'
  tf5b ARRAY [* BYTE] := 'Fmt5:invalid mode%00'
  tf6 ARRAY [* BYTE] := 'Fmt6:invalid mode%00'
  tf7 ARRAY [* BYTE] := 'Fmt7:invalid mode%00'
  tf8 ARRAY [* BYTE] := 'Fmt8:RA>256%00'
  tf10 ARRAY [* BYTE] := 'Fmt10:invalid mode%00'
  tf11 ARRAY [* BYTE] := 'Fmt11:invalid mode%00'
  tf12 ARRAY [* BYTE] := 'Fmt12:eek%00'
  tf12b ARRAY [* BYTE] := 'Fmt12:opr2 illegal mode%00'
  tform1 ARRAY [* BYTE] := 'FormCode:illegal instruction%00'
  tf13 ARRAY [* BYTE] := 'Fmt13:eek%00'
  tf13b ARRAY [* BYTE] := 'Fmt13:opr1 illegal mode%00'
  tf14 ARRAY [* BYTE] := 'Fmt14%00'
  tf14b ARRAY [* BYTE] := 'Fmt24:Val>255%00'
  tf17 ARRAY [* BYTE] := 'Fmt17:Val>15%00'
  tf18 ARRAY [* BYTE] := 'Fmt18:bad mode%00'
  tf19 ARRAY [* BYTE] := 'Fmt19:bad mode%00'
  tf19b ARRAY [* BYTE] := 'Fmt19:bad mode%00'
  tf20 ARRAY [* BYTE] := 'Fmt20:bad mode%00'
  tf24 ARRAY [* BYTE] := 'Fmt24:bad mode%00'
  tf24b ARRAY [* BYTE] := 'Fmt24:Val>255%00'
  tform2 ARRAY [* BYTE] := 'FormCode:illegal instruction%00'
  tform3 ARRAY [* BYTE] := 'FormCode:illegal instruction%00'

GLOBAL

  forms1 PROCEDURE (op BYTE, form BYTE, size BYTE, code WORD, o1 PREGO, o2 PADRO, o3 POPND, o4 POPND)
  LOCAL
    r BYTE
    u1 BYTE
    f2 BYTE
    n WORD
    bits WORD
  ENTRY
    IF form
    CASE 1 THEN
      bits := modeof(PREGO o2, #tf1[0])
      putcw(WORD opreg(o1) OR code OR regbits(PREGO o2) * %10 OR bits)
      addrfin(size, PREGO o2)
    CASE 2 THEN
      bits := modeof(o1, #tf2[0])
      putcw(regbits(o1) * %10 OR code OR bits)
      addrfin(size, o1)
    CASE 3 THEN
      n := opabsval(o2) + oprelof(o2)
      IF n > %10 THEN badform(#tf3[0]) FI
      bits := modeof(o1, #tf3b[0])
      putcw(regbits(o1) * %10 OR code OR bits OR (n - 1))
      addrfin(size, o1)
    CASE 4 THEN
      putcw(WORD (opreg(o1) * %10) OR code)
      IF op = ISLL ORIF op = ISLA THEN
        putcw(opabsval(o2))
      ELSE
        putcw(-opabsval(o2))
      FI
    CASE 5 THEN
      checkmax(opabsval(o2), %0F, #tf5[0])
      bits := modeof(o1, #tf5b[0])
      putcw(regbits(o1) * %10 OR code OR opabsval(o2) OR bits)
      addrfin(size, o1)
    CASE 6 THEN
      bits := modeof(o1, #tf6[0])
      putcw(regbits(o1) * %10 OR code OR bits)
      addrfin(size, o1)
    CASE 7 THEN
      bits := modeof(PREGO o2, #tf7[0])
      putcw(regbits(PREGO o2) * %10 OR code OR opabsval(PADRO o1) OR bits)
      addrfin(size, PREGO o2)
    CASE 8 THEN
      checkmax(opabsval(o2), %0100, #tf8[0])
      putcw(opabsval(PADRO o1) * %0100 OR code OR opabsval(o2))
    CASE 9 THEN
      putcw(opabsval(PADRO o1) OR code)
    CASE %0A THEN
      bits := modeof(PREGO o2, #tf10[0])
      r := opreg(o1)
      putcw(regbits(PREGO o2) OR (WORD r * %10 OR code) OR bits)
      addrfin(size, PREGO o2)
    CASE %0B THEN
      bits := modeof(o1, #tf11[0])
      r := opreg(PREGO o2)
      putcw(regbits(o1) OR (WORD r * %10 OR code) OR bits)
      addrfin(size, o1)
    CASE %0C %10 THEN
      r := opreg(o1)
      IF opkind(o2)
      CASE MIMM MIR MDA MX MSX MREG THEN
        code := modeof(PREGO o2, #tf12[0]) OR code
      CASE MBA THEN
        f2, code := getbin(size, ISTMT)
      CASE MBX THEN
        f2, code := getbin(size, %2E)
      ELSE
        badform(#tf12b[0])
      FI
      putcw(regbits(PREGO o2) * %10 OR (WORD r OR code))
      addrfin(size, PREGO o2)
    ELSE
      badform(#tform1[0])
    FI
  END forms1

  forms2 PROCEDURE (op BYTE, form BYTE, size BYTE, code WORD, o1 PADRO, o2 PREGO, o3 PADRO, o4 POPND)
  LOCAL
    r BYTE
    u1 BYTE
    f2 BYTE
    n WORD
    u2 WORD
  ENTRY
    IF form
    CASE %0D THEN
      r := opreg(o2)
      IF opkind(o1)
      CASE MIR MDA MX MSX THEN
        code := modeof(PREGO o1, #tf13[0]) OR code
      CASE MBA THEN
        f2, code := getbin(size, %2F)
      CASE MBX THEN
        f2, code := getbin(size, %30)
      ELSE
        badform(#tf13b[0])
      FI
      putcw(regbits(PREGO o1) * %10 OR (WORD r OR code))
      addrfin(size, PREGO o1)
    CASE %0E THEN
      code := modeof(PREGO o1, #tf14[0]) OR code
      putcw(regbits(PREGO o1) * %10 OR code)
      addrfin(size, PREGO o1)
      n := opabsval(PADRO o2) + oprelof(PADRO o2)
      IF size = SBYTE THEN
        checkmax(n, %FF, #tf14b[0])
        n += n * %0100
      FI
      putcw(n)
    CASE %0F THEN
      r := opreg(PREGO o1)
      n := opabsval(PADRO o2) + oprelof(PADRO o2)
      putcw(WORD (r * %0100) OR code OR n)
    CASE %11 THEN
      r := opreg(PREGO o1)
      n := opabsval(PADRO o2) + oprelof(PADRO o2)
      checkmax(n, %0F, #tf17[0])
      putcw(code OR n OR WORD (r * %10))
    CASE %12 THEN
      r := opreg(PREGO o1)
      IF opkind(PADRO o2)
      CASE MDA MX MSX THEN
      CASE MBA THEN
        f2, code := getbin(size, %31)
      CASE MBX THEN
        f2, code := getbin(size, %32)
      ELSE
        badform(#tf18[0])
      FI
      putcw(regbits(o2) * %10 OR (WORD r OR code))
      addrfin(size, o2)
    CASE %13 THEN
      r := opreg(PREGO o1)
      n := opabsval(o3)
      putcw(regbits(o2) * %10 OR code OR modeof(o2, #tf19[0]))
      putcw(WORD r * %0100 + n)
      addrfin(size, o2)
    CASE %1D THEN
      r := opreg(o2)
      n := opabsval(o3)
      putcw(regbits(PREGO o1) * %10 OR code OR modeof(PREGO o1, #tf19b[0]))
      putcw(WORD r * %0100 + n)
      addrfin(size, PREGO o1)
    CASE %14 THEN
      r := opreg(o2)
      n := opabsval(o3)
      putcw(regbits(PREGO o1) * %10 OR code OR modeof(PREGO o1, #tf20[0]))
      putcw(WORD r * %0100 + n)
      addrfin(size, PREGO o1)
    CASE %15 THEN
      putcw(code)
    CASE %16 THEN
      putcw(WORD opreg(PREGO o1) * %10 OR code)
      putcw(opabsval(PADRO o2) + oprelof(PADRO o2))
    CASE %17 THEN
      putcw(WORD opreg(PREGO o1) * %10 OR code)
    CASE %18 THEN
      putcw(regbits(PREGO o1) * %10 OR code OR modeof(PREGO o1, #tf24[0]))
      addrfin(size, PREGO o1)
      n := opabsval(PADRO o2) + oprelof(PADRO o2)
      IF size = SBYTE THEN
        checkmax(n, %FF, #tf24b[0])
        n += n * %0100
      FI
      putcw(n)
    ELSE
      badform(#tform2[0])
    FI
  END forms2

  forms3 PROCEDURE (op BYTE, form BYTE, size BYTE, code WORD, o1 PREGO, o2 PREGO, o3 PREGO, o4 POPND)
  LOCAL
    u1 ARRAY [8 BYTE]
  ENTRY
    IF form
    CASE %19 THEN
      putcw(WORD opreg(o2) * %10 OR code)
      putcw(WORD opreg(o3) * %0100 OR WORD opreg(o1) * %10 OR opabsval(PADRO o4))
    CASE %1A THEN
      putcw(WORD opreg(o1) * %0100 OR code OR opabsval(PADRO o2))
    CASE %1B THEN
      putcw(WORD opreg(o2) * %10 OR code)
      putcw(WORD opreg(o3) * %0100 OR WORD opreg(o1) * %10)
    CASE %1C THEN
      putcw(WORD opreg(o2) * %10 OR code)
      putcw(WORD opreg(o3) * %0100 OR WORD opreg(o1) * %10 OR opabsval(PADRO o4))
    ELSE
      badform(#tform3[0])
    FI
  END forms3

END machcode1
