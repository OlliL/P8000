! OutParm.p: /usr/lib/plzcg2 0xb604..0xbe68 (PLZ/SYS), its data 0x8ed4..0x96e0. !

outparm MODULE

TYPE
  PDESC ^DESC
  DESC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE w4 WORD w6 WORD w8 WORD b10 BYTE w12 WORD next WORD]
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  OPAR RECORD [w0 WORD w2 WORD w4 WORD]
  PREG RECORD [w0 WORD w2 WORD w4 WORD w6 WORD]

EXTERNAL
  p13F6 PROCEDURE (BYTE)
  p5ECE PROCEDURE (PDESC WORD)
  p6130 PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  p747A PROCEDURE (WORD WORD)
  pB1A8 PROCEDURE (WORD)
  pB236 PROCEDURE (WORD) RETURNS (WORD WORD)
  pB566 PROCEDURE (PNODE) RETURNS (WORD)
  pF1A8 PROCEDURE (INTEGER)
  pF1F2 PROCEDURE (WORD)
  pF240 PROCEDURE
  pF28C PROCEDURE
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7A4 PROCEDURE (PNODE) RETURNS (WORD)
  pF7D0 PROCEDURE (PNODE BYTE) RETURNS (PNODE)
  pF908 PROCEDURE (PNODE) RETURNS (BYTE)
  pF934 PROCEDURE (PNODE) RETURNS (PNODE)
  pFB8C PROCEDURE (PNODE BYTE)
  d66A2 DESC
  x9B1A WORD
  x9B1C BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]/plz/cg/cg2/OutParm.p%T1.2 02/07/82 11:12:14 - 87wega3.2c.%00'
  x8F12 WORD
  x8F14 ARRAY [22 PREG] := [[9 %10 %10 1] [%0A %30 %30 2] [%0B %30 %20 1] [%0C %F0 %F0 4] [%0D %70 %40 1] [%0E %F0
      %C0 2] [%0F %F0 %80 1] [%0101 %01F0 %0100 1] [%0102 %03F0 %0300 2] [%0103 %03F0 %0200 1] [%0104 %0FF0 %0F00 4]
      [%0105 %07F0 %0400 1] [%0106 %0FF0 %0C00 2] [%0107 %0FF0 %0800 1] [%0108 %FFF0 %FF00 8] [%0109 %1FF0 %1000 1]
      [%010A %3FF0 %3000 2] [%010B %3FF0 %2000 1] [%010C %FFF0 %F000 4] [%010D %4FF0 %4000 1] [%010E %FFF0 %C000 2]
      [%010F %FFF0 %8000 1]]
  x8FC4 ARRAY [22 PREG] := [[%010D %4000 %4000 1] [%010E %C000 %C000 2] [%010F %C000 %8000 1] [%010C %F000 %F000 4]
      [%0109 %D000 %1000 1] [%010A %F000 %3000 2] [%010B %F000 %2000 1] [%0105 %F400 %0400 1] [%0106 %FC00 %0C00 2]
      [%0107 %FC00 %0800 1] [%0104 %FF00 %0F00 4] [%0101 %FD00 %0100 1] [%0102 %FF00 %0300 2] [%0103 %FF00 %0200 1]
      [%0108 %FF00 %FF00 8] [%0D %FF40 %40 1] [%0E %FFC0 %C0 2] [%0F %FFC0 %80 1] [%0C %FFF0 %F0 4] [9 %FFD0 %10 1]
      [%0A %FFF0 %30 2] [%0B %FFF0 %20 1]]
  x9074 ARRAY [256 OPAR]
  x9674 WORD
  x9676 WORD
  x9678 WORD

GLOBAL

  pB604 PROCEDURE (a1 PNODE, a2 WORD) RETURNS (r INTEGER)
  LOCAL
    v1 PNODE
    v2 BYTE
    v3 PNODE
    v4 WORD
  ENTRY
    v1 := pF934(a1)
    v2 := pF672(v1)
    IF v2 = %12 ORIF v2 = %0F ORIF v2 = %1E ORIF v2 = %10 THEN pFB8C(a1, %10) FI
    IF x9B1C = 0 ANDIF x9B1A > 1 THEN p13F6(%FA) FI
    IF x9B1C = 1 ANDIF x9B1A > 1 THEN
      x9B1C := 0
      x9B1A := 1
      pFB8C(a1, 1)
      pB1A8(a2)
      IF INTEGER a2 > 0 THEN
        pF28C
        pF1A8(INTEGER a2)
        pF240
      FI
    ELSE
      v3 := pF7D0(a1, 0)
      IF pF6C8(v3) = %FF THEN
        v4, a2 := pB236(pF7A4(v3))
        IF INTEGER a2 > 0 THEN
          pB1A8(a2)
          pF28C
          pF1A8(INTEGER a2)
          pF240
        FI
        IF x9B1C = 1 THEN
          pFB8C(a1, 2)
          x9B1C := 0
          x9B1A := 1
        ELSE
          pFB8C(a1, 4)
        FI
      ELSE
        IF x9B1C = 1 THEN
          pFB8C(a1, 8)
          x9B1C := 0
          x9B1A := 1
        ELSE
          p13F6(%FA)
        FI
      FI
    FI
    r := INTEGER pB566(a1)
    pB1A8(WORD r)
    IF r > 0 THEN
      pF28C
      pF1A8(r)
      pF240
    FI
  END pB604

INTERNAL

  pB790 PROCEDURE (a1 PNODE)
  LOCAL
    v1 PNODE
    v2 WORD
  ENTRY
    IF pF672(a1)
    CASE 6 THEN
      x9674 += 1
      IF pF6C8(a1)
      CASE 1 THEN
        v2 := 1
      CASE 3 THEN
        v2 := 2
      CASE 7 THEN
        v2 := 4
      FI
      x9074[x9674].w0 := v2
    CASE %23 THEN
      x9674 += 1
      v2 := pF778(a1)
      x9074[x9674].w0 := v2
    ELSE
      RETURN
    FI
    v1 := pF7D0(a1, 0)
    pB790(v1)
    v1 := pF7D0(a1, 1)
    pB790(v1)
  END pB790

GLOBAL

  pB85E PROCEDURE
  ENTRY
    x9678 := 0
  END pB85E

  pB870 PROCEDURE
  ENTRY
    IF x9678 AND 1 = 1 THEN x9678 += 1 FI
  END pB870

INTERNAL

  pB89A PROCEDURE (a1 WORD) RETURNS (r WORD)
  ENTRY
    IF a1 > 1 ANDIF x9678 AND 1 = 1 THEN x9678 += 1 FI
    r := x9678
    x9678 += a1
  END pB89A

GLOBAL

  pB8E8 PROCEDURE (a1 WORD, a2 BYTE) RETURNS (r1 WORD, r2 WORD)
  LOCAL
    u1 WORD
    v2 BYTE
    v3 WORD
    v4 WORD
    v5 WORD
    u2 WORD
  ENTRY
    v2 := 0
    DO
      IF v2 >= %16 THEN
        x8F12 := %FFFF
        r1 := %FFFF
        r2 := pB89A(a1)
        EXIT
      FI
      IF a1
      CASE 1 THEN
      CASE 2 THEN
      CASE 4 THEN
      CASE 8 THEN
      ELSE
        x8F12 := %FFFF
        r1 := %FFFF
        r2 := pB89A(a1)
        EXIT
      FI
      IF a2 = 1 ANDIF x8F14[v2].w6 = a1 THEN
        v3 := x8F14[v2].w0
        v4 := x8F14[v2].w2
        v5 := x8F14[v2].w4
        IF v5 AND x8F12 = 0 THEN
          r1 := v3
          x8F12 := x8F12 OR v4
          r2 := %FFFF
          EXIT
        FI
      FI
      IF a2 = 0 ANDIF x8FC4[v2].w6 = a1 THEN
        v3 := x8FC4[v2].w0
        v4 := x8FC4[v2].w2
        v5 := x8FC4[v2].w4
        IF v5 AND x8F12 = 0 THEN
          r1 := v3
          x8F12 := x8F12 OR v4
          r2 := %FFFF
          EXIT
        FI
      FI
      v2 += 1
    OD
  END pB8E8

  pBA60 PROCEDURE
  ENTRY
    x8F12 := %0F
  END pBA60

INTERNAL

  pBA72 PROCEDURE RETURNS (r WORD)
  LOCAL
    v1 WORD
    v2 WORD
    v3 WORD
    v4 WORD
  ENTRY
    IF x9674 <> 0 THEN
      pBA60
      pB85E
      v1 := x9674
      r := 0
      DO
        IF INTEGER v1 < 1 THEN EXIT FI
        v2 := x9074[v1].w0
        v3, v4 := pB8E8(v2, 1)
        x9074[v1].w2 := v3
        x9074[v1].w4 := v4
        v1 -= 1
      OD
      IF v4 = %FFFF THEN
        r := 0
      ELSE
        r := v4 + v2
        r += r AND 1
      FI
    FI
  END pBA72

GLOBAL

  pBB26 PROCEDURE (a1 PNODE) RETURNS (r1 WORD, r2 WORD)
  ENTRY
    x9674 := 0
    pB790(a1)
    IF x9674 = 0 THEN
      r1 := 0
      r2 := 0
    ELSE
      r1 := pBA72
      r2 := x9674
      x9676 := r2
    FI
  END pBB26

INTERNAL

  pBB82 PROCEDURE (a1 WORD, a2 BYTE) RETURNS (r PDESC)
  ENTRY
    r := p6130(2, a2)
    IF a2 = 1 THEN
      p5ECE(r, a1)
    ELSE
      p5ECE(r, a1)
    FI
  END pBB82

GLOBAL

  pBBCA PROCEDURE (a1 PNODE, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    v1 PNODE
    v2 BYTE
    v2b BYTE
    v3 WORD
    v4 WORD
  ENTRY
    r := a2
    v1 := pF7D0(a1, 0)
    v3 := pF7A4(v1)
    IF v3
    CASE 1 THEN
      v2b := 1
      v4 := 9
    CASE 2 THEN
      v2b := 3
      v4 := %0A
    CASE 4 THEN
      v2b := 7
      v4 := %0C
    CASE 8 THEN
      v2b := %0F
      v4 := %0108
    ELSE
      RETURN
    FI
    v2 := pF908(a1)
    IF v2 AND 2 = 2 ORIF v2 AND 4 = 4 THEN
      IF v2 AND %10 = %10 ORIF v2b = %0F THEN
        p747A(v4, v3)
        IF v3
        CASE 1 2 THEN
          pF1F2(2)
        CASE 4 8 THEN
          pF1F2(v3)
        FI
      ELSE
        r := pBB82(v4, v2b)
      FI
    FI
  END pBBCA

  pBCE0 PROCEDURE (a1 PDESC) RETURNS (r1 PDESC, r2 WORD, r3 WORD)
  LOCAL
    v1 WORD
    v2 BYTE
  ENTRY
    IF INTEGER x9676 < 1 THEN p13F6(%F9) FI
    r2 := x9074[x9676].w0
    v1 := x9074[x9676].w2
    r3 := x9074[x9676].w4
    IF r2
    CASE 1 THEN
      v2 := 1
    CASE 2 THEN
      v2 := 3
    CASE 4 THEN
      v2 := 7
    CASE 8 THEN
      v2 := %0F
    FI
    IF v1 <> %FFFF THEN
      r1 := pBB82(v1, v2)
    ELSE
      r1 := #d66A2
    FI
    x9676 -= 1
  END pBCE0

  pBDA2 PROCEDURE RETURNS (r WORD)
  ENTRY
    IF INTEGER x9676 < 1 THEN
      r := 0
    ELSE
      r := x9074[x9676].w0
    FI
  END pBDA2

  pBDE0 PROCEDURE (a1 PNODE, a2 PDESC) RETURNS (r PDESC)
  LOCAL
    u1 ARRAY [12 BYTE]
    v7 BYTE
  ENTRY
    v7 := pF908(a1)
    IF v7 AND 1 = 1 THEN
      r := NIL
    ELSE
      IF v7 AND 2 = 2 ORIF v7 AND 4 = 4 THEN
        r := a2
      ELSE
        IF v7 AND 8 = 8 THEN
          r := a2
        ELSE
          p13F6(%F8)
        FI
      FI
    FI
  END pBDE0

END outparm
