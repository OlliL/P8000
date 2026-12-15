! P.OBJTAB.p: /usr/bin/plzsys 0x6372..0x65ea (PLZ/SYS), its data 0x7818..0x786c. !

objtab MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p4CD2 PROCEDURE
  p4CDE PROCEDURE (PB PB WORD)
  p4E54 PROCEDURE
  p6C04 PROCEDURE (PB WORD) RETURNS (PB)
  p7404 PROCEDURE (BYTE)
  x6594 POBJ
  x6596 POBJ
  x6598 POBJ
  x78F0 PB
  x78F2 POBJ

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.OBJTAB.p%T1.1 11/05/81 10:38:46 - 87wega3.2c.%00'

GLOBAL
  x784C PB
  x784E POBJ
  x7850 POBJ
  x7852 POBJ
  x7854 POBJ
  x7856 POBJ
  x7858 POBJ
  x785A POBJ
  x785C POBJ
  x785E POBJ
  x7860 POBJ
  x7862 POBJ
  x7864 POBJ
  x7866 POBJ
  x7868 POBJ
  x786A POBJ

GLOBAL

  p6372 PROCEDURE (a1 PB) RETURNS (r PB)
  LOCAL
    v1 WORD
  ENTRY
    p4CD2
    IF a1 = NIL THEN
      r := NIL
    ELSE
      v1 := WORD a1^ + 1
      x784C := p6C04(x784C, (-v1))
      p4E54
      p4CDE(a1, x784C, v1)
      r := x784C
    FI
  END p6372

  p63E0 PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  ENTRY
    p7404(2)
    p4CD2
    IF a1 = NIL ORIF a1 = POBJ 1 THEN
      r := %FF
    ELSE
      DO
        IF a1^.typ = NIL THEN EXIT FI
        a1 := a1^.typ
      OD
      r := BYTE a1^.link
    FI
  END p63E0

  p644C PROCEDURE (a1 POBJ) RETURNS (r POBJ)
  ENTRY
    p7404(3)
    p4CD2
    r := a1
    IF r <> NIL ANDIF r^.typ <> NIL THEN
      DO
        a1 := r^.typ
        IF a1^.typ = NIL THEN EXIT FI
        r := a1
      OD
    FI
  END p644C

  p64B4 PROCEDURE (a1 POBJ) RETURNS (r BYTE)
  ENTRY
    a1 := p644C(a1)
    IF a1 = NIL THEN
      r := %FF
    ELSE
      IF a1^.typ = NIL THEN
        r := BYTE a1^.size
      ELSE
        r := BYTE a1^.typ^.size
      FI
    FI
  END p64B4

  p651A PROCEDURE
  ENTRY
    p4CD2
    x6598 := INC x6594
    x78F0 := x784C
  END p651A

  p6548 PROCEDURE
  ENTRY
    p4CD2
    x78F2 := x6594
  END p6548

  p656C PROCEDURE
  ENTRY
    p4CD2
    x6594 := x78F2
    x6598 := x6596
    x784C := x78F0
  END p656C

  p65A0 PROCEDURE (a1 POBJ)
  LOCAL
    v1 POBJ
  ENTRY
    p4CD2
    v1 := a1^.link
    DO
      IF v1 = NIL THEN EXIT FI
      v1^.id := NIL
      v1 := v1^.link
    OD
  END p65A0

END objtab
