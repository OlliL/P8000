! Desc.p: /usr/lib/plzcg2 0x5ab0..0x620e (PLZ/SYS), its data 0x67c2..0x69f6. !

desc MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]

EXTERNAL
  p13F6 PROCEDURE (BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Desc.p%T1.1 11/05/81 12:09:22 - 87wega3.2c.%00'
  x67F2 ARRAY [25 DESC]

INTERNAL

  p5AB0 PROCEDURE (a1 PDESC)
  ENTRY
    IF a1^.next <> %FFFF ANDIF a1^.next <> 0 THEN p13F6(%47) FI
  END p5AB0

GLOBAL

  p5AEE PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  ENTRY
    p5AB0(a1)
    r := a1^.b1
  END p5AEE

  p5B22 PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  ENTRY
    p5AB0(a1)
    r := a1^.b2
  END p5B22

  p5B56 PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  ENTRY
    p5AB0(a1)
    r := a1^.b0
  END p5B56

  p5B88 PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  ENTRY
    p5AB0(a1)
    r := a1^.b3
  END p5B88

  p5BBC PROCEDURE (a1 PDESC) RETURNS (r WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b3 <> 0 THEN
      r := a1^.w4
    ELSE
      r := 0
    FI
  END p5BBC

  p5C06 PROCEDURE (a1 PDESC) RETURNS (r WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b1
    CASE 3 6 7 8 THEN
      r := a1^.w6
    ELSE
      r := 0
    FI
  END p5C06

  p5C5E PROCEDURE (a1 PDESC) RETURNS (r WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b1
    CASE 2 THEN
      r := a1^.w8
    ELSE
      r := 0
    FI
  END p5C5E

  p5CB6 PROCEDURE (a1 PDESC) RETURNS (r WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b1
    CASE 5 7 THEN
      r := a1^.w8
    ELSE
      r := 0
    FI
  END p5CB6

  p5D0E PROCEDURE (a1 PDESC) RETURNS (r BYTE)
  ENTRY
    p5AB0(a1)
    r := a1^.b10
  END p5D0E

  p5D42 PROCEDURE (a1 PDESC) RETURNS (r WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b10
    CASE 1 5 THEN
      r := a1^.w12
    ELSE
      r := 0
    FI
  END p5D42

  p5D9A PROCEDURE (a1 PDESC, a2 BYTE)
  ENTRY
    p5AB0(a1)
    IF a2
    CASE 1 4 %0C THEN
      a1^.w8 := 0
      a1^.w6 := 0
    CASE 3 THEN
      a1^.w8 := 0
      a1^.b3 := 0
      a1^.b10 := 0
    CASE 5 THEN
      a1^.w6 := 0
    CASE 6 THEN
      a1^.w8 := 0
    CASE 7 THEN
    FI
    a1^.b1 := a2
  END p5D9A

  p5E32 PROCEDURE (a1 PDESC, a2 BYTE)
  ENTRY
    p5AB0(a1)
    a1^.b2 := a2
  END p5E32

  p5E62 PROCEDURE (a1 PDESC, a2 BYTE)
  ENTRY
    p5AB0(a1)
    a1^.b0 := a2
  END p5E62

  p5E90 PROCEDURE (a1 PDESC, a2 BYTE, a3 WORD)
  ENTRY
    p5AB0(a1)
    a1^.b3 := a2
    a1^.w4 := a3
  END p5E90

  p5ECE PROCEDURE (a1 PDESC, a2 WORD)
  ENTRY
    p5AB0(a1)
    a1^.w8 := a2
  END p5ECE

  p5EFE PROCEDURE (a1 PDESC, a2 WORD)
  ENTRY
    p5AB0(a1)
    a1^.w6 := a2
  END p5EFE

  p5F2E PROCEDURE (a1 PDESC, a2 WORD)
  ENTRY
    p5AB0(a1)
    a1^.w8 := a2
  END p5F2E

  p5F5E PROCEDURE (a1 PDESC, a2 BYTE)
  ENTRY
    p5AB0(a1)
    a1^.b10 := a2
  END p5F5E

  p5F8E PROCEDURE (a1 PDESC, a2 WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b1
    CASE 1 6 4 5 %0C 7 THEN
      a1^.b10 := 1
      a1^.w12 := a2
    CASE 3 THEN
      a1^.b1 := 6
      a1^.b3 := 0
      a1^.b10 := 1
      a1^.w12 := a2
    CASE 9 THEN
      a1^.b10 := 5
      a1^.w12 := a2
    ELSE
      p13F6(%48)
    FI
  END p5F8E

  p603A PROCEDURE (a1 PDESC, a2 WORD)
  ENTRY
    p5AB0(a1)
    IF a1^.b1
    CASE 1 6 4 5 7 THEN
    CASE 3 THEN
      a1^.b1 := 6
      a1^.b10 := 0
      a1^.b3 := 0
    ELSE
      p13F6(%49)
    FI
    IF a1^.b10 <> 0 THEN
      a1^.w12 += a2
    ELSE
      IF a2 <> 0 THEN
        a1^.b10 := 1
        a1^.w12 := a2
      FI
    FI
  END p603A

  p60E4 PROCEDURE
  LOCAL
    v1 PDESC
  ENTRY
    v1 := #x67F2[0]
    DO
      IF v1 = #x67F2[%18] THEN
        v1^.next := 0
        EXIT
      FI
      v1^.next := WORD INC v1
      v1 := INC v1
    OD
  END p60E4

  p6130 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r PDESC)
  ENTRY
    r := PDESC x67F2[0].next
    IF r = NIL THEN p13F6(%46) FI
    x67F2[0].next := r^.next
    r^.b0 := 0
    r^.b1 := a1
    r^.b2 := a2
    r^.w6 := 0
    r^.w8 := 0
    r^.b3 := 0
    r^.b10 := 0
    r^.next := %FFFF
  END p6130

  p61CA PROCEDURE (a1 PDESC)
  ENTRY
    IF a1 <> NIL ANDIF a1^.next = %FFFF THEN
      a1^.next := x67F2[0].next
      x67F2[0].next := WORD a1
    FI
  END p61CA

END desc
