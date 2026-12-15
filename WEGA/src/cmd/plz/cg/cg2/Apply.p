! Apply.p: /usr/lib/plzcg2 0x29f2..0x2f46 (PLZ/SYS), its data 0x60f0..0x61ea. !

apply MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]

EXTERNAL
  p0A68 PROCEDURE (BYTE)
  p0AB0 PROCEDURE (WORD)
  p5AEE PROCEDURE (PDESC) RETURNS (BYTE)
  p5B88 PROCEDURE (PDESC) RETURNS (BYTE)
  p5BBC PROCEDURE (PDESC) RETURNS (WORD)
  p5C06 PROCEDURE (PDESC) RETURNS (WORD)
  p5C5E PROCEDURE (PDESC) RETURNS (WORD)
  p5CB6 PROCEDURE (PDESC) RETURNS (WORD)
  p5D0E PROCEDURE (PDESC) RETURNS (BYTE)
  p5D42 PROCEDURE (PDESC) RETURNS (WORD)
  p6A1A PROCEDURE (PDESC)
  pE416 PROCEDURE (WORD)
  pE592 PROCEDURE (WORD) RETURNS (BYTE)
  pE9DA PROCEDURE
  pE9EA PROCEDURE (WORD PDESC)
  pEA72 PROCEDURE (WORD)
  pEAEA PROCEDURE (PDESC)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Apply.p%T1.1 11/05/81 12:04:27 - 87wega3.2c.%00'

INTERNAL

  p29F2 PROCEDURE (a1 BYTE, a2 PDESC, a3 PDESC, a4 PDESC, a5 PDESC)
  ENTRY
    IF a1
    CASE 0 1 9 %14 %17 %23 %25 %0A %1C %1D %1E %1F THEN
      pEA72(p5C5E(a2))
    CASE 4 5 8 %0B %15 %24 THEN
      IF p5AEE(a2) = 2 THEN
        pEA72(p5C5E(a2))
      ELSE
        pEAEA(a2)
      FI
    CASE %29 3 %1B THEN
      pE9DA
    CASE 2 6 7 %0C %0D %16 %28 %2D THEN
    CASE %0E THEN
      pEA72(p5C5E(a2))
      pE9EA(p5C5E(a2), a3)
    CASE %0F %10 %11 %12 THEN
      pEA72(p5C5E(a2))
    CASE %21 THEN
      pEAEA(a2)
    CASE %13 THEN
      pE9DA
    CASE %22 THEN
      pE9DA
    CASE %18 THEN
      pEA72(p5C5E(a2))
    CASE %19 %1A THEN
    CASE %20 THEN
      pEAEA(a2)
      pE9EA(p5C5E(a3), a2)
    CASE %26 THEN
      pEA72(p5C06(a3))
      pEA72(p5C5E(a4))
    CASE %27 THEN
      pEA72(p5C5E(a2))
      pEA72(p5C06(a3))
      pEA72(p5C5E(a4))
    CASE %2A THEN
      pEA72(p5C5E(a2))
    CASE %2B %2C THEN
      pEA72(p5C06(a2))
      pEA72(p5C06(a3))
      pEA72(p5C5E(a4))
    ELSE
      pE9DA
    FI
  END p29F2

  p2B6C PROCEDURE (a1 PDESC)
  LOCAL
    v1 BYTE
    v2 WORD
  ENTRY
    v1 := p5B88(a1)
    p0A68(v1)
    IF v1 <> 0 THEN p0AB0(p5BBC(a1)) FI
    v2 := 0
    IF p5D0E(a1)
    CASE 1 THEN
      p0A68(1)
      p0AB0(p5D42(a1) + v2)
    CASE 5 THEN
      p0A68(5)
      p0AB0(p5D42(a1))
    ELSE
      IF v2 <> 0 THEN
        p0A68(1)
        p0AB0(v2)
      ELSE
        p0A68(0)
      FI
    FI
  END p2B6C

  p2C2A PROCEDURE (a1 PDESC)
  LOCAL
    v1 BYTE
  ENTRY
    IF a1 <> NIL THEN
      v1 := p5AEE(a1)
      IF v1 = 8 THEN v1 := 3 FI
      p0A68(v1)
      IF v1
      CASE 3 6 7 THEN
        p0A68(pE592(p5C06(a1)))
      FI
      IF v1
      CASE 2 THEN
        p0A68(pE592(p5C5E(a1)))
      FI
      IF v1
      CASE 5 7 THEN
        p0A68(pE592(p5CB6(a1)))
      FI
      IF v1
      CASE 1 4 5 6 9 %0C THEN
        p2B6C(a1)
      FI
    FI
  END p2C2A

  p2D0C PROCEDURE (a1 BYTE, a2 PDESC, a3 BYTE)
  ENTRY
    IF a1 <> %33 ANDIF a1 <> %34 ANDIF p5AEE(a2) = 2 ANDIF a3 <> 1 THEN pE416(p5C5E(a2)) FI
  END p2D0C

GLOBAL

  p2D52 PROCEDURE (a1 BYTE, a2 BYTE, a3 PDESC, a4 PDESC)
  ENTRY
    p6A1A(a3)
    p2D0C(a1, a3, a2)
    p6A1A(a4)
    p0A68(BYTE %FF)
    p0A68(a1)
    p0A68(a2)
    p2C2A(a3)
    p2C2A(a4)
    p29F2(a1, a3, a4, NIL, NIL)
  END p2D52

  p2DC6 PROCEDURE (a1 BYTE, a2 BYTE, a3 PDESC, a4 PDESC, a5 PDESC, a6 PDESC)
  ENTRY
    p6A1A(a3)
    p2D0C(a1, a3, a2)
    p6A1A(a4)
    p6A1A(a5)
    p6A1A(a6)
    p0A68(BYTE %FF)
    p0A68(a1)
    p0A68(a2)
    p2C2A(a3)
    p2C2A(a4)
    p2C2A(a5)
    p2C2A(a6)
    p29F2(a1, a3, a4, a5, a6)
  END p2DC6

  p2E62 PROCEDURE (a1 BYTE, a2 BYTE, a3 PDESC, a4 PDESC)
  ENTRY
    p6A1A(a3)
    p2D0C(a1, a3, a2)
    p6A1A(a4)
    p0A68(BYTE %FF)
    p0A68(a1)
    p0A68(a2)
    p2C2A(a3)
    p2C2A(a4)
  END p2E62

  p2EC2 PROCEDURE (a1 BYTE, a2 BYTE, a3 PDESC, a4 PDESC, a5 PDESC, a6 PDESC)
  ENTRY
    p6A1A(a3)
    p2D0C(a1, a3, a2)
    p6A1A(a4)
    p6A1A(a5)
    p6A1A(a6)
    p0A68(BYTE %FF)
    p0A68(a1)
    p0A68(a2)
    p2C2A(a3)
    p2C2A(a4)
    p2C2A(a5)
    p2C2A(a6)
  END p2EC2

END apply
