! P.PARP3.p: /usr/bin/plzsys 0xb434..0xb848 (PLZ/SYS), its data 0x856a..0x85b8. !

parp3 MODULE

TYPE
  PB ^BYTE
  POBJ ^OBJ
  OBJ RECORD [kind BYTE size WORD typ POBJ id PB link POBJ]

EXTERNAL
  p0CCE PROCEDURE (WORD)
  p24BA PROCEDURE (BYTE POBJ POBJ POBJ) RETURNS (POBJ)
  p2CB0 PROCEDURE (WORD WORD) RETURNS (WORD)
  p2FD8 PROCEDURE (WORD)
  p313C PROCEDURE (WORD)
  p4ABA PROCEDURE (BYTE)
  p4AE0 PROCEDURE (BYTE)
  p4CD2 PROCEDURE
  p6C9A PROCEDURE (PB PB BYTE) RETURNS (BYTE)
  p6ED6 PROCEDURE
  p7404 PROCEDURE (BYTE)
  p7BB8 PROCEDURE
  p7C56 PROCEDURE RETURNS (BYTE)
  p7CBE PROCEDURE RETURNS (BYTE)
  pAD3A PROCEDURE
  pADBE PROCEDURE
  pADE8 PROCEDURE
  pAE6C PROCEDURE
  pAF92 PROCEDURE
  pB268 PROCEDURE
  pC2C6 PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  pC61C PROCEDURE (POBJ) RETURNS (POBJ WORD WORD WORD)
  x0674 WORD
  x7862 POBJ
  x7B10 BYTE
  x7B14 PB
  x8510 WORD

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.PARP3.p%T1.1 11/05/81 11:31:33 - 87wega3.2c.%00'

GLOBAL

  pB434 PROCEDURE
  ENTRY
    p7404(%47)
    p4CD2
    p0CCE(0)
    IF x7B10
    CASE 1 THEN
      pAF92
    CASE %28 THEN
      p6ED6
      pB268
    CASE %2A THEN
      p6ED6
      pAE6C
    CASE %72 THEN
      p6ED6
      pADBE
    CASE %4E THEN
      p6ED6
      IF x8510 = %FFFF THEN
        p4AE0(%17)
      ELSE
        pAD3A
      FI
    CASE %71 THEN
      p6ED6
      IF x8510 = %FFFF THEN
        p4AE0(%16)
      ELSE
        pADE8
      FI
    CASE %29 THEN
      p4ABA(%1E)
      p6ED6
    CASE %2B THEN
      p4ABA(%14)
      p6ED6
    ELSE
      p4ABA(%5A)
      p7BB8
    FI
  END pB434

  pB4EE PROCEDURE (a1 POBJ) RETURNS (r POBJ)
  ENTRY
    p7404(%48)
    p4CD2
    DO
      IF a1 = NIL ORIF p6C9A(x7B14, a1^.id, 0) = 1 THEN EXIT FI
      a1 := a1^.link
    OD
    r := a1
  END pB4EE

INTERNAL

  pB550 PROCEDURE (a1 POBJ) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 WORD)
  LOCAL
    v1 BYTE
    v2 POBJ
    v3 WORD
  ENTRY
    p7404(%49)
    p4CD2
    r1, r2, r3, r4 := pC2C6(a1)
    IF r1 <> NIL THEN
      DO
        v1 := p7CBE
        IF v1 = %FF THEN EXIT FI
        v3 := x0674
        IF r1 <> x7862 THEN a1 := r1 FI
        v2, r2, r3, r4 := pC2C6(a1)
        IF v3 = x0674 THEN
          IF v2 = NIL THEN
            p4AE0(%6E)
          ELSE
            r1 := p24BA(v1, r1, v2, a1)
          FI
        FI
      OD
    FI
  END pB550

GLOBAL

  pB618 PROCEDURE (a1 POBJ) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 WORD)
  LOCAL
    v1 BYTE
    v2 POBJ
    v3 WORD
  ENTRY
    p7404(%4A)
    p4CD2
    r1, r2, r3, r4 := pB550(a1)
    IF r1 <> NIL THEN
      DO
        v1 := p7C56
        IF v1 = %FF THEN EXIT FI
        v3 := x0674
        IF r1 <> x7862 THEN a1 := r1 FI
        v2, r2, r3, r4 := pB550(a1)
        IF v3 = x0674 THEN
          IF v2 = NIL THEN
            p4AE0(%6E)
          ELSE
            r1 := p24BA(v1, r1, v2, a1)
          FI
        FI
      OD
    FI
  END pB618

INTERNAL

  pB6E0 PROCEDURE (a1 POBJ) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 WORD)
  LOCAL
    v1 WORD
  ENTRY
    p7404(%4B)
    p4CD2
    r3 := 0
    r1, r2, v1, r4 := pC61C(a1)
    IF r1 = POBJ 1 THEN
      DO
        r3 := p2CB0(r3, v1)
        IF x7B10 <> %62 THEN EXIT FI
        r3 := p2CB0(r3, r4)
        p6ED6
        p313C(r2)
        r1, r2, v1, r4 := pC61C(a1)
        IF r1 <> POBJ 1 THEN p4AE0(%6F) FI
      OD
      p2FD8(r4)
    FI
  END pB6E0

GLOBAL

  pB794 PROCEDURE (a1 POBJ) RETURNS (r1 POBJ, r2 WORD, r3 WORD, r4 WORD)
  LOCAL
    v1 WORD
  ENTRY
    p7404(%4C)
    p4CD2
    r2 := 0
    r1, v1, r3, r4 := pB6E0(a1)
    IF r1 = POBJ 1 THEN
      DO
        r2 := p2CB0(r2, v1)
        IF x7B10 <> %53 THEN EXIT FI
        r2 := p2CB0(r2, r4)
        p6ED6
        p313C(r3)
        r1, v1, r3, r4 := pB6E0(a1)
        IF r1 <> POBJ 1 THEN p4AE0(%6F) FI
      OD
      p2FD8(r4)
    FI
  END pB794

END parp3
