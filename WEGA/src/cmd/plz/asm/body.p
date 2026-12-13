! body.p: /bin/as 0x5834..0x5af2 (PLZ/SYS), the fifth module of the overlay of pass 1 (no data of its own but the
  selects, 0x5e34..0x5ea2): the frame of a source (pbody: MODULE, the declarations, the procedures, END), a statement
  of it (stmt) and the skips after an error (skip1, skip2). Its bounds are a guess (the selects have no variables
  before them). Names are guesses; names of variables of other modules are placeholders (xADDR), so are the procedures
  (pADDR). !

body MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  HILO := 1

TYPE
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  advance PROCEDURE
  p6744 PROCEDURE (BYTE)
  p6766 PROCEDURE (BYTE)
  p678c PROCEDURE (BYTE)
  p9cc0 PROCEDURE (BYTE)
  p9764 PROCEDURE
  p887e PROCEDURE
  p9a9a PROCEDURE
  p63d0 PROCEDURE
  pa38c PROCEDURE
  pab86 PROCEDURE
  p2d10 PROCEDURE
  p2f8e PROCEDURE
  p66b0 PROCEDURE
  sects ARRAY [15 SECT]
  x58f4 PSYM
  x5a07 BYTE
  x5a08 BYTE
  x5a22 WORD
  x5a4c WORD
  x5a52 BYTE
  x5a5a WORD
  x5a5e WORD
  x5a74 BYTE
  x5a7a BYTE

GLOBAL
  skip1 PROCEDURE
  ENTRY
    DO
      IF x5a08
      CASE %B8 %C1 %C0 %C1 %C2 %B2 %A8 %7D THEN EXIT
      CASE %51 %52 %53 THEN
        p9cc0(0)
        EXIT
      ELSE
        advance
      FI
    OD
  END skip1

  skip2 PROCEDURE
  ENTRY
    DO
      IF x5a08
      CASE %A0 %A1 %A2 %A3 %BB %AF %AE %A8 %7D %51 %52 %53 THEN EXIT
      ELSE
        advance
      FI
    OD
  END skip2

  stmt PROCEDURE
  ENTRY
    IF x5a08
    CASE %B8 THEN
      advance
      x5a7a := %10
      p9764
    CASE %C1 THEN
      advance
      x5a7a := 8
      p9764
    CASE %C2 THEN
      advance
      x5a7a := %80
      p9764
    CASE %C0 THEN
      advance
      x5a7a := 2
      p887e
    CASE %B2 THEN
      advance
      x5a7a := %80
      p9a9a
    CASE %A8 %7D THEN
      p6744(%C7)
      x5a08 := %A8
    CASE %51 THEN
      p6766(%3E)
      p9cc0(0)
      DO
        p63d0
        IF x5a08 = %A8 ORIF x5a08 = %7D THEN EXIT FI
      OD
      IF x5a08 = %A8 ANDIF x5a5e <> x5a5a THEN
        advance
        advance
        p9cc0(1)
      FI
    CASE %52 THEN pa38c
    CASE %53 THEN pab86
    ELSE
      p6766(%3E)
      skip1
    FI
  END stmt

  pbody PROCEDURE
  ENTRY
    p2d10
    DO
      IF x5a08 <> %53 THEN EXIT FI
      pab86
    OD
    x5a5a := x5a22
    p2f8e
    IF x5a07 <> %54 THEN
      p6766(%3D)
      skip1
    ELSE
      x58f4 := symaddr(x5a22)
      x58f4^.kind := %6B
      advance
      IF x5a08 = %B9 THEN
        advance
      ELSE
        p6766(%3D)
        skip1
      FI
    FI
    DO
      IF x5a08 = %A8 ORIF x5a08 = %7D THEN EXIT FI
      p9cc0(1)
      stmt
    OD
    advance
    IF x5a22 <> x5a5a THEN p6744(5) FI
    advance
    IF x5a08 <> %7D THEN
      p6744(%C6)
      DO
        advance
        IF x5a08 = %7D THEN EXIT FI
      OD
    FI
    p66b0
    IF x5a52 = 0 ANDIF x5a74 <> %FF ANDIF sects[x5a74].f < x5a4c THEN sects[x5a74].f := x5a4c FI
  END pbody

  pname PROCEDURE (f BYTE)
  LOCAL
    p PSYM
  ENTRY
    p := symaddr(x5a22)
    p678c(%20)
    p678c(BYTE p^.f4)
    IF HILO = 1 ANDIF f = %FF ANDIF p^.f4 = 0 THEN p6766(%5C) FI
  END pname
END body
