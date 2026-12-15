! List.p: /usr/lib/plzcg3 0x4dc6..0x58fe (PLZ/SYS), its data 0x6710..0x6a5e. !

list MODULE

TYPE
  PB ^BYTE
  PL ^LONG
  PINST ^INST
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]
  PRXO ^RXO
  RXO RECORD [kind BYTE b1 BYTE b2 BYTE]
  INST RECORD [op BYTE b1 BYTE b2 BYTE next PINST w6 WORD prev PINST opnds ARRAY [4 POPND]]

EXTERNAL
  p0D36 PROCEDURE (BYTE BYTE)
  p0D68 PROCEDURE (BYTE BYTE)
  p0D94 PROCEDURE (BYTE WORD)
  p0DE4 PROCEDURE (BYTE WORD)
  p0E52 PROCEDURE (BYTE WORD BYTE)
  p0ED6 PROCEDURE (BYTE WORD BYTE)
  p0F78 PROCEDURE (BYTE PB)
  p408E PROCEDURE (PB)
  p4302 PROCEDURE (PINST) RETURNS (BYTE)
  p432C PROCEDURE (PINST) RETURNS (BYTE)
  p4358 PROCEDURE (PINST) RETURNS (BYTE)
  p4384 PROCEDURE (PINST) RETURNS (PINST)
  p43DC PROCEDURE (PINST BYTE) RETURNS (POPND)
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  p4688 PROCEDURE (PREGO) RETURNS (BYTE)
  p470C PROCEDURE (PRXO) RETURNS (BYTE)
  p4778 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p48C4 PROCEDURE (PADRO) RETURNS (BYTE WORD)
  p6A18 PROCEDURE (BYTE) RETURNS (BYTE)
  ctime PROCEDURE (PL) RETURNS (PB)
  time PROCEDURE (PL) RETURNS (LONG)
  x01FC ARRAY [9 PB]
  x0295 ARRAY [36 BYTE]
  x03B3 BYTE
  x03B4 BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]List.p%T1.1 11/05/81 12:42:25 - 87wega3.2c.%00'
  x673F ARRAY [* BYTE] := 'ADD     AND     BIT     CALL    CLR     COM     CP      CP      '
  y677F ARRAY [* BYTE] := 'DEC     DIV     EXTS    INC     JP      JR      LD      LDA     '
  y67BF ARRAY [* BYTE] := 'LD      LD      LDK     LDM     MULT    NEG     NOP     OR      '
  y67FF ARRAY [* BYTE] := 'POP     PUSH    PUSH    RET     SLA     SLL     SRA     SRL     '
  y683F ARRAY [* BYTE] := 'ST      ST      STM     SUB     TEST    XOR     CPIR    SJP     '
  y687F ARRAY [* BYTE] := 'CASE    LABEL   DJNZ    LDIR    CPSIR                           '
  y68BF ARRAY [* BYTE] := '                        LDM     LDM     '
  x68E7 ARRAY [* BYTE] := 'LABEL %00'
  x68EE ARRAY [* BYTE] :=
      'FALSE%00LT%00   LE%00   ULE%00  OV%00   MI%00   EQ%00   ULT%00  TRUE%00 GE%00   GT%00   UGT%00  NOV%00  PL%00   NE%00   UGE%00  '
  x694E LONG
  x6952 PB
  x6954 ARRAY [* BYTE] := 'Symbolic Listing of file %00'
  x696E ARRAY [* BYTE] := '%RGenerated on %00'
  x697D ARRAY [* BYTE] := '%RProcedure %00'
  x6989 ARRAY [3 BYTE] := [%0D %0D 0]
  x698C ARRAY [* BYTE] := '%REnd of Listing%R%00%00'

INTERNAL

  p4DC6 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE 1 THEN
      r := 3
    CASE 3 THEN
      r := 7
    CASE 7 THEN
      r := %0F
    FI
  END p4DC6

  p4E0A PROCEDURE (a1 PINST, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    r := p432C(a1)
    IF p4302(a1)
    CASE 9 %0A %14 THEN
      IF a2 = 1 THEN r := p4DC6(r) FI
    CASE %26 %27 %2B %2C THEN
      IF a2 = 3 THEN r := 3 FI
    CASE %0F THEN
      IF a2 = 1 THEN r := x03B3 FI
    FI
  END p4E0A

  p4E80 PROCEDURE (a1 PINST)
  LOCAL
    v1 BYTE
    v2 PB
  ENTRY
    v1 := 0
    v2 := #x673F[WORD p4302(a1) * 8]
    DO
      IF v2^ = %20 THEN EXIT FI
      p0D36(8, v2^)
      v2 := INC v2
      v1 += 1
    OD
    IF p432C(a1)
    CASE 1 THEN
      p0D36(8, %42)
      v1 += 1
    CASE 7 THEN
      p0D36(8, %4C)
      v1 += 1
    FI
    p0D68(8, 7 - v1)
  END p4E80

  p4F2E PROCEDURE (a1 BYTE, a2 BYTE)
  ENTRY
    p0D36(8, %52)
    IF a2
    CASE 1 THEN
      IF a1 < 8 THEN
        p0D36(8, %48)
      ELSE
        p0D36(8, %4C)
        a1 := a1 - 8
      FI
    CASE 7 THEN
      p0D36(8, %52)
    CASE %0F THEN
      p0D36(8, %51)
    FI
    p0D94(8, WORD a1)
  END p4F2E

  p4FBE PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
  ENTRY
    p0D36(8, %23)
    v1, v2 := p4778(a1)
    IF v1
    CASE 3 THEN
      p0D36(8, %45)
    CASE 2 THEN
      p0D36(8, %47)
    CASE 4 THEN
      p0D36(8, %4C)
    CASE 6 THEN
      p0D36(8, %50)
    FI
    IF v1 <> 0 THEN
      p0D36(8, %3A)
      p0D94(8, v2)
    FI
    v3, v4 := p48C4(a1)
    IF v3 <> 0 THEN
      IF v1 <> 0 THEN p0D36(8, %2B) FI
      p0D94(8, v4)
    FI
  END p4FBE

  p508C PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    v1, v2 := p48C4(a1)
    IF v1 <> 0 THEN
      IF SHORT_INTEGER v2 >= 0 THEN
        p0D36(8, %2B)
        p0D36(8, %25)
        p0DE4(8, WORD (INTEGER (SHORT_INTEGER v2)))
      ELSE
        p0D36(8, %2D)
        p0D36(8, %25)
        p0DE4(8, WORD (-(INTEGER (SHORT_INTEGER v2))))
      FI
    FI
  END p508C

  p510A PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    v1, v2 := p48C4(a1)
    IF v1 <> 0 THEN
      p0F78(8, #x68E7[0])
      p0D94(8, v2)
    FI
  END p510A

  p5146 PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    v1, v2 := p48C4(a1)
    IF v1 <> 0 ANDIF v2 < %10 THEN p0F78(8, #x68EE[v2 * 6]) FI
  END p5146

  p5180 PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
  ENTRY
    v1, v2 := p4778(a1)
    IF v1
    CASE 3 THEN
      p0D36(8, %45)
    CASE 2 THEN
      p0D36(8, %47)
    CASE 4 THEN
      p0D36(8, %4C)
    CASE 6 THEN
      p0D36(8, %50)
    FI
    IF v1 <> 0 THEN
      p0D36(8, %3A)
      p0D94(8, v2)
    FI
    v3, v4 := p48C4(a1)
    IF v3 <> 0 THEN
      IF v1 <> 0 THEN p0D36(8, %2B) FI
      p0D94(8, v4)
    FI
  END p5180

  p5242 PROCEDURE (a1 PREGO, a2 BYTE)
  ENTRY
    p4F2E(p4688(a1), a2)
  END p5242

  p5264 PROCEDURE (a1 PREGO)
  ENTRY
    p0D36(8, %40)
    p4F2E(p4688(a1), x03B3)
  END p5264

  p5290 PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
  ENTRY
    v1, v2 := p4778(a1)
    IF v1
    CASE 3 THEN
      p0D36(8, %45)
    CASE 2 THEN
      p0D36(8, %47)
    CASE 4 THEN
      p0D36(8, %4C)
    CASE 6 THEN
      p0D36(8, %50)
    FI
    IF v1 <> 0 THEN
      p0D36(8, %3A)
      p0D94(8, v2)
    FI
    v3, v4 := p48C4(a1)
    IF v3 <> 0 THEN
      IF v1 <> 0 THEN p0D36(8, %2B) FI
      p0D94(8, v4)
    FI
    p0D36(8, %28)
    p4F2E(p4688(PREGO a1), x03B4)
    p0D36(8, %29)
  END p5290

  p537C PROCEDURE (a1 PADRO)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
  ENTRY
    v1, v2 := p4778(a1)
    p0D36(8, %7C)
    IF v1
    CASE 3 THEN
      p0D36(8, %45)
    CASE 2 THEN
      p0D36(8, %47)
    CASE 4 THEN
      p0D36(8, %4C)
    CASE 6 THEN
      p0D36(8, %50)
    FI
    IF v1 <> 0 THEN
      p0D36(8, %3A)
      p0D94(8, v2)
    FI
    v3, v4 := p48C4(a1)
    IF v3 <> 0 THEN
      IF v1 <> 0 THEN p0D36(8, %2B) FI
      p0D94(8, v4)
    FI
    p0D36(8, %7C)
    p0D36(8, %28)
    p4F2E(p4688(PREGO a1), x03B4)
    p0D36(8, %29)
  END p537C

  p5484 PROCEDURE (a1 PRXO)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 BYTE
    v4 WORD
  ENTRY
    p4F2E(p470C(a1), x03B3)
    p0D36(8, %28)
    v1, v2 := p4778(PADRO a1)
    IF v1
    CASE 3 THEN
      p0D36(8, %45)
    CASE 2 THEN
      p0D36(8, %47)
    CASE 4 THEN
      p0D36(8, %4C)
    CASE 6 THEN
      p0D36(8, %50)
    FI
    IF v1 <> 0 THEN
      p0D36(8, %3A)
      p0D94(8, v2)
    FI
    v3, v4 := p48C4(PADRO a1)
    IF v3 <> 0 THEN
      IF v1 <> 0 THEN p0D36(8, %2B) FI
      p0D94(8, v4)
    FI
    p0D36(8, %29)
  END p5484

  p5570 PROCEDURE (a1 PRXO)
  ENTRY
    p4F2E(p470C(a1), x03B3)
    p0D36(8, %28)
    p4F2E(p4688(PREGO a1), x03B4)
    p0D36(8, %29)
  END p5570

  p55BA PROCEDURE (a1 PREGO, a2 BYTE)
  ENTRY
    IF p465E(PADRO a1)
    CASE 2 THEN
      p5242(a1, a2)
    CASE 1 THEN
      p4FBE(PADRO a1)
    CASE %0B THEN
      p4FBE(PADRO a1)
    CASE %0C THEN
      p5146(PADRO a1)
    CASE 4 THEN
      p5180(PADRO a1)
    CASE 5 THEN
      p5290(PADRO a1)
    CASE %0D THEN
      p537C(PADRO a1)
    CASE 3 THEN
      p5264(a1)
    CASE 6 THEN
      p5484(PRXO a1)
    CASE 7 THEN
      p5570(PRXO a1)
    CASE %0A THEN
      p508C(PADRO a1)
    CASE 9 THEN
      p510A(PADRO a1)
    FI
  END p55BA

GLOBAL

  p5662 PROCEDURE (a1 PINST, a2 WORD)
  LOCAL
    u1 WORD
    v2 BYTE
    v3 POPND
    v4 WORD
    v5 BYTE
  ENTRY
    v4 := 0
    v5 := 0
    DO
      IF a1 = NIL THEN EXIT FI
      IF p4302(a1)
      CASE %2D THEN
        v4 += 1
        v5 := 1
      CASE %28 THEN
      ELSE
        p0D68(8, 3)
        p0ED6(8, a2, 5)
        p0D68(8, 1)
        IF p4358(a1) = 0 THEN
          p0D68(8, 2)
        ELSE
          p0ED6(8, WORD p4358(a1), 2)
        FI
        IF v5 = 1 THEN
          p0E52(8, v4, 4)
          v5 := 0
        ELSE
          p0D68(8, 4)
        FI
        p0D68(8, 3)
        p4E80(a1)
        v2 := 1
        DO
          IF p6A18(p4302(a1)) < v2 THEN EXIT FI
          IF v2 > 1 THEN p0D36(8, %2C) FI
          v3 := p43DC(a1, v2)
          p55BA(PREGO v3, p4E0A(a1, v2))
          v2 += 1
        OD
        p0D36(8, %0D)
      FI
      a2 += WORD p4358(a1)
      a1 := p4384(a1)
    OD
  END p5662

  p57E4 PROCEDURE
  LOCAL
    v1 PB
  ENTRY
    p0F78(8, #x0295[0])
    p0F78(8, #x6954[0])
    v1 := x01FC[5]
    DO
      IF v1^ = 0 ORIF v1^ = %20 THEN EXIT FI
      p0D36(8, v1^)
      v1 := INC v1
    OD
    p0F78(8, #x696E[0])
    x694E := time(NIL)
    x6952 := ctime(#x694E)
    p0F78(8, x6952)
    p0D36(8, %0D)
  END p57E4

  p5880 PROCEDURE (a1 BYTE)
  ENTRY
    p0F78(8, #x697D[0])
    p0D94(8, WORD a1)
    p0F78(8, #x6989[0])
  END p5880

  p58B6 PROCEDURE
  ENTRY
    p0F78(8, #x698C[0])
  END p58B6

  p58CE PROCEDURE (a1 WORD, a2 WORD, a3 PB)
  ENTRY
    IF a1 > a2 THEN p408E(a3) FI
  END p58CE

END list
