! DumpTree.p: /usr/lib/plzcg2 0x6ba4..0x6ec8 (PLZ/SYS), its data 0x6a6a..0x6eb6. !

dumptree MODULE

TYPE
  PB ^BYTE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]

EXTERNAL
  p021A PROCEDURE (PB WORD) RETURNS (PB)
  p0D36 PROCEDURE (BYTE BYTE)
  p0D94 PROCEDURE (BYTE WORD)
  p0F78 PROCEDURE (BYTE PB)
  p102A PROCEDURE (BYTE PNODE)
  pF672 PROCEDURE (PNODE) RETURNS (BYTE)
  pF69C PROCEDURE (PNODE) RETURNS (BYTE)
  pF6C8 PROCEDURE (PNODE) RETURNS (BYTE)
  pF6F4 PROCEDURE (PNODE) RETURNS (BYTE)
  pF720 PROCEDURE (PNODE) RETURNS (BYTE)
  pF74C PROCEDURE (PNODE) RETURNS (BYTE)
  pF778 PROCEDURE (PNODE) RETURNS (WORD)
  pF7A4 PROCEDURE (PNODE) RETURNS (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]DumpTree.p%T1.1 11/05/81 12:10:17 - 87wega3.2c.%00'
  x6A9D ARRAY [810 BYTE] := [%7A %6C %64 %63 %20 %20 %20 %20 %20 0 %7A %6C %64 %20 %20 %20 %20 %20 %20 0 %7A %6C %64
      %69 %20 %20 %20 %20 %20 0 %7A %6C %64 %66 %6C %64 %20 %20 %20 0 %7A %6C %64 %78 %20 %20 %20 %20 %20 0 %7A %73
      %74 %20 %20 %20 %20 %20 %20 0 %7A %73 %74 %69 %20 %20 %20 %20 %20 0 %7A %73 %74 %66 %6C %64 %20 %20 %20 0 %7A
      %73 %74 %78 %20 %20 %20 %20 %20 0 %7A %6C %64 %61 %20 %20 %20 %20 %20 0 %7A %69 %78 %61 %20 %20 %20 %20 %20 0
      %7A %63 %6C %72 %6D %20 %20 %20 %20 0 %7A %69 %6E %63 %6D %20 %20 %20 %20 0 %7A %64 %65 %63 %6D %20 %20 %20 %20
      0 %7A %69 %61 %73 %20 %20 %20 %20 %20 0 %7A %62 %69 %6E %20 %20 %20 %20 %20 0 %7A %75 %6F %70 %20 %20 %20 %20
      %20 0 %7A %69 %6E %63 %20 %20 %20 %20 %20 0 %7A %63 %6E %76 %20 %20 %20 %20 %20 0 %7A %63 %6A %70 %20 %20 %20
      %20 %20 0 %7A %6A %6D %70 %20 %20 %20 %20 %20 0 %7A %73 %6A %70 %20 %20 %20 %20 %20 0 %7A %63 %61 %6C %6C %20
      %20 %20 %20 0 %7A %6D %73 %74 %20 %20 %20 %20 %20 0 %7A %65 %6E %74 %20 %20 %20 %20 %20 0 %7A %72 %65 %74 %20
      %20 %20 %20 %20 0 %7A %6E %6F %70 %20 %20 %20 %20 %20 0 %7A %73 %68 %69 %66 %74 %20 %20 %20 0 %7A %6C %61 %62
      %65 %6C %20 %20 %20 0 %7A %63 %61 %73 %65 %20 %20 %20 %20 0 %7A %72 %74 %6E %74 %79 %70 %20 %20 0 %7A %6A %6D
      %20 %20 %20 %20 %20 %20 0 %7A %6A %6D %76 %20 %20 %20 %20 %20 0 %7A %6D %6F %76 %20 %20 %20 %20 %20 0 %7A %6C
      %64 %6D %20 %20 %20 %20 %20 0 %7A %73 %74 %6D %20 %20 %20 %20 %20 0 %7A %65 %71 %20 %20 %20 %20 %20 %20 0 %7A
      %6C %65 %20 %20 %20 %20 %20 %20 0 %7A %67 %65 %20 %20 %20 %20 %20 %20 0 %7A %6C %74 %20 %20 %20 %20 %20 %20 0
      %7A %67 %74 %20 %20 %20 %20 %20 %20 0 %7A %6E %65 %20 %20 %20 %20 %20 %20 0 %7A %75 %6C %65 %20 %20 %20 %20 %20
      0 %7A %75 %67 %65 %20 %20 %20 %20 %20 0 %7A %75 %6C %74 %20 %20 %20 %20 %20 0 %7A %75 %67 %74 %20 %20 %20 %20
      %20 0 %64 %69 %73 %70 %20 %20 %20 %20 %20 0 %7A %69 %73 %73 %20 %20 %20 %20 %20 0 %7A %61 %64 %64 %20 %20 %20
      %20 %20 0 %7A %73 %75 %62 %20 %20 %20 %20 %20 0 %7A %6D %75 %6C %20 %20 %20 %20 %20 0 %7A %64 %69 %76 %20 %20
      %20 %20 %20 0 %7A %6D %6F %64 %20 %20 %20 %20 %20 0 %7A %61 %6E %64 %20 %20 %20 %20 %20 0 %7A %69 %6F %72 %20
      %20 %20 %20 %20 0 %7A %78 %6F %72 %20 %20 %20 %20 %20 0 %7A %61 %62 %73 %20 %20 %20 %20 %20 0 %7A %6E %65 %67
      %20 %20 %20 %20 %20 0 %7A %6E %6F %74 %20 %20 %20 %20 %20 0 %7A %64 %65 %63 %20 %20 %20 %20 %20 0 %7A %73 %32
      %69 %20 %20 %20 %20 %20 0 %7A %62 %32 %77 %20 %20 %20 %20 %20 0 %7A %77 %32 %62 %20 %20 %20 %20 %20 0 %7A %77
      %32 %6C %20 %20 %20 %20 %20 0 %7A %6C %32 %77 %20 %20 %20 %20 %20 0 %7A %62 %32 %6C %20 %20 %20 %20 %20 0 %7A
      %6C %32 %62 %20 %20 %20 %20 %20 0 %7A %69 %32 %6C %69 %20 %20 %20 %20 0 %7A %73 %32 %6C %69 %20 %20 %20 %20 0
      %7A %69 %32 %73 %20 %20 %20 %20 %20 0 %7A %6C %69 %32 %73 %20 %20 %20 %20 0 %7A %6C %69 %32 %69 %20 %20 %20 %20
      0 %7A %62 %32 %73 %20 %20 %20 %20 %20 0 %7A %73 %32 %62 %20 %20 %20 %20 %20 0 %20 %20 %20 %20 %20 %20 %20 %20
      %20 0 %20 %20 %20 %20 %20 %20 %20 %20 %20 0 %20 %20 %20 %20 %20 %20 %20 %20 %20 0 %20 %20 %20 %20 %20 %20 %20
      %20 %20 0 %7A %6B %63 %75 %66 %20 %20 %20 %20 0 %73 %6C %61 %20 %20 %20 %20 %20 %20 0 %73 %72 %61 %20 %20 %20
      %20 %20 %20 0]
  x6DC7 ARRAY [* BYTE] := '         %00'
  x6DD1 ARRAY [* BYTE] := 'NoSize    %00'
  x6DDC ARRAY [* BYTE] := 'Byte      %00'
  x6DE7 ARRAY [* BYTE] := 'Word      %00'
  x6DF2 ARRAY [* BYTE] := 'Long      %00'
  x6DFD ARRAY [* BYTE] := 'Multiple  %00'
  x6E08 ARRAY [* BYTE] := 'Constant  %00'
  x6E13 ARRAY [* BYTE] := 'Flexable  %00'
  x6E1E ARRAY [* BYTE] := 'Convert   %00'
  x6E29 ARRAY [* BYTE] := 'LongCall  %00'
  x6E34 ARRAY [* BYTE] := 'Void      %00'
  x6E3F ARRAY [* BYTE] := 'WierdSize %00'
  x6E4A ARRAY [* BYTE] := 'G %00'
  x6E4D ARRAY [* BYTE] := 'E %00'
  x6E50 ARRAY [* BYTE] := 'L %00'
  x6E53 ARRAY [* BYTE] := 'C %00'
  x6E56 ARRAY [* BYTE] := 'S %00'
  x6E59 ARRAY [* BYTE] := 'U %00'
  x6E5C ARRAY [* BYTE] := '2nd %00'
  x6E61 ARRAY [* BYTE] := '1st %00'
  x6E66 ARRAY [* BYTE] := '?   %00'
  x6E6B ARRAY [* BYTE] := ': %00'

INTERNAL

  p6BA4 PROCEDURE (a1 PNODE)
  LOCAL
    v1 PB
  ENTRY
    v1 := p021A(#x6A9D[0], WORD pF672(a1) * %0A)
    p0F78(8, v1)
  END p6BA4

  p6BDE PROCEDURE (a1 PNODE)
  LOCAL
    v1 PB
  ENTRY
    p0F78(8, #x6DC7[0])
    v1 := p021A(#x6A9D[0], WORD pF69C(a1) * %0A)
    p0F78(8, v1)
  END p6BDE

  p6C24 PROCEDURE (a1 PNODE)
  ENTRY
    IF pF6C8(a1)
    CASE 0 THEN
      p0F78(8, #x6DD1[0])
    CASE 1 THEN
      p0F78(8, #x6DDC[0])
    CASE 3 THEN
      p0F78(8, #x6DE7[0])
    CASE 7 THEN
      p0F78(8, #x6DF2[0])
    CASE %10 THEN
      p0F78(8, #x6DFD[0])
    CASE %30 THEN
      p0F78(8, #x6E08[0])
    CASE %31 THEN
      p0F78(8, #x6E13[0])
    CASE %32 THEN
      p0F78(8, #x6E1E[0])
    CASE %33 THEN
      p0F78(8, #x6E29[0])
    CASE %FF THEN
      p0F78(8, #x6E34[0])
    ELSE
      p0F78(8, #x6E3F[0])
    FI
  END p6C24

  p6CE6 PROCEDURE (a1 PNODE)
  ENTRY
    IF pF6F4(a1)
    CASE 2 THEN
      p0F78(8, #x6E4A[0])
    CASE 3 THEN
      p0F78(8, #x6E4D[0])
    CASE 4 THEN
      p0F78(8, #x6E50[0])
    CASE 1 THEN
      p0F78(8, #x6E53[0])
    FI
  END p6CE6

  p6D48 PROCEDURE (a1 PNODE)
  ENTRY
    IF pF720(a1)
    CASE 1 THEN
      p0F78(8, #x6E56[0])
    CASE 0 THEN
      p0F78(8, #x6E59[0])
    FI
  END p6D48

  p6D8E PROCEDURE (a1 PNODE)
  ENTRY
    IF pF74C(a1)
    CASE 0 THEN
      p0F78(8, #x6E5C[0])
    CASE 1 THEN
      p0F78(8, #x6E61[0])
    CASE %FF THEN
      p0F78(8, #x6E66[0])
    FI
  END p6D8E

  p6DE2 PROCEDURE (a1 PNODE)
  ENTRY
    p0D94(8, pF778(a1))
    p0D36(8, %20)
    p0D94(8, pF7A4(a1))
  END p6DE2

  p6E20 PROCEDURE (a1 BYTE)
  ENTRY
    DO
      IF a1 = 0 THEN EXIT FI
      p0D36(8, %20)
      p0D36(8, %20)
      a1 -= 1
    OD
  END p6E20

GLOBAL

  p6E54 PROCEDURE (a1 PNODE, a2 BYTE)
  ENTRY
    p102A(8, a1)
    p0F78(8, #x6E6B[0])
    p6E20(a2)
    p6BA4(a1)
    p6BDE(a1)
    p6C24(a1)
    p6CE6(a1)
    p6D48(a1)
    p6D8E(a1)
    p6DE2(a1)
    p0D36(8, %0D)
  END p6E54

END dumptree
