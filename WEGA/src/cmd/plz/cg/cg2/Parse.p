! Parse.p: /usr/lib/plzcg2 0xace2..0xb182 (PLZ/SYS), its data 0x8966..0x8e7c. !

parse MODULE

TYPE
  PNODE ^NODE
  NODE RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE b5 BYTE w6 WORD w8 WORD w10 WORD w12 WORD b14 BYTE w16 WORD b18 BYTE nsons BYTE parent PNODE sons ARRAY [10 PNODE]]
  TMPL ARRAY [7 BYTE]

EXTERNAL
  p095C PROCEDURE RETURNS (BYTE)
  p09AE PROCEDURE RETURNS (WORD)
  p13F6 PROCEDURE (BYTE)
  p71D8 PROCEDURE
  p71FC PROCEDURE (BYTE WORD WORD)
  p726C PROCEDURE (BYTE WORD WORD)
  p72DC PROCEDURE
  pF356 PROCEDURE RETURNS (BYTE)
  pF4EA PROCEDURE RETURNS (WORD)
  pF510 PROCEDURE (BYTE WORD WORD) RETURNS (PNODE)
  pF9AE PROCEDURE (PNODE BYTE)
  pFA76 PROCEDURE (PNODE WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Parse.p%T1.1 11/05/81 12:16:52 - 87wega3.2c.%00'

GLOBAL
  x8996 ARRAY [80 TMPL] := [[%7F 2 %30 1 %FF 0 %1A] [%7E 2 %30 1 %FF 0 %1A] [%3D 8 7 1 %FF 0 %1A] [%7A 2 3 2 %FF 1
      %1A] [%7B 2 1 2 %FF 1 %1A] [%48 2 7 2 %FF 1 %1A] [%78 2 3 3 %FF 1 %1A] [%79 2 1 3 %FF 1 %1A] [%47 2 7 3 %FF 1
      %1A] [%7C 2 3 4 %FF 1 %1A] [%7D 2 1 4 %FF 1 %1A] [%49 2 7 4 %FF 1 %1A] [%29 1 3 %FF %FF 2 %1A] [%2A 1 1 %FF %FF
      2 %1A] [%3F 1 7 %FF %FF 2 %1A] [%6C 2 3 %FF %FF 3 %1A] [%6D 2 1 %FF %FF 3 %1A] [%2D 1 3 %FF %FF 4 %1A] [%2E 1 1
      %FF %FF 4 %1A] [%74 2 3 2 %FF 5 %1A] [%75 2 1 2 %FF 5 %1A] [%45 2 7 2 %FF 5 %1A] [%72 2 3 3 %FF 5 %1A] [%73 2 1
      3 %FF 5 %1A] [%44 2 7 3 %FF 5 %1A] [%76 2 3 4 %FF 5 %1A] [%77 2 1 4 %FF 5 %1A] [%46 2 7 4 %FF 5 %1A] [%2B 1 3
      %FF %FF 6 %1A] [%2C 1 1 %FF %FF 6 %1A] [%40 1 7 %FF %FF 6 %1A] [%6A 2 3 %FF %FF 7 %1A] [%6B 2 1 %FF %FF 7 %1A]
      [%2F 1 3 %FF %FF 8 %1A] [%30 1 1 %FF %FF 8 %1A] [%70 2 3 2 %FF 9 %1A] [%6F 2 3 3 %FF 9 %1A] [%71 2 3 4 %FF 9
      %1A] [%6E 2 %FF %FF %FF %0A %1A] [%58 2 3 2 %FF %0B %1A] [%59 2 1 2 %FF %0B %1A] [%56 2 3 3 %FF %0B %1A] [%57 2
      1 3 %FF %0B %1A] [%5A 2 3 4 %FF %0B %1A] [%5B 2 1 4 %FF %0B %1A] [%64 2 3 2 %FF %0C %1A] [%65 2 1 2 %FF %0C
      %1A] [%62 2 3 3 %FF %0C %1A] [%63 2 1 3 %FF %0C %1A] [%66 2 3 4 %FF %0C %1A] [%67 2 1 4 %FF %0C %1A] [%5E 2 3 2
      %FF %0D %1A] [%5F 2 1 2 %FF %0D %1A] [%5C 2 3 3 %FF %0D %1A] [%5D 2 1 3 %FF %0D %1A] [%60 2 3 4 %FF %0D %1A]
      [%61 2 1 4 %FF %0D %1A] [%94 1 3 %FF %FF %0E ...] [%95 1 1 %FF %FF %0E ...] [%96 1 3 %FF %FF %0E %2F] [%97 1 1
      %FF %FF %0E %2F] [%31 1 %31 %FF 1 %0F %30] [%41 1 7 %FF 1 %0F %30] [%32 1 %31 %FF 1 %0F %31] [%42 1 7 %FF 1 %0F
      %31] [%69 2 %31 %FF %FF %11 ...] [%68 2 %31 %FF %FF %11 %3B] [%35 1 %32 %FF %FF %12 %3C] [%36 1 %32 %FF %FF %12
      %3D] [%A8 3 %31 %FF %FF %13 %24] [%B0 3 %31 %FF %FF %13 %25] [%B8 3 %31 %FF %FF %13 %26] [%C0 3 %31 %FF %FF %13
      %27] [%C8 3 %31 %FF %FF %13 %28] [%D0 3 %31 %FF %FF %13 %29] [%D8 3 %31 %FF %FF %13 %2A] [%E0 3 %31 %FF %FF %13
      %2B] [%E8 3 %31 %FF %FF %13 %2C] [%F0 3 %31 %FF %FF %13 %2D] [%F8 3 %FF %FF %FF %14 ...]]

INTERNAL
  x8BC6 ARRAY [80 TMPL] := [[%F9 3 %FF %FF %FF %14 ...] [2 5 3 %FF %FF %15 ...] [3 5 1 %FF %FF %15 ...] [%0E 5 7 %FF
      %FF %15 ...] [%4F 2 3 2 %FF %16 %1A] [%50 2 1 2 %FF %16 %1A] [%51 2 3 3 %FF %16 %1A] [%52 2 1 3 %FF %16 %1A]
      [%4E 2 %FF %FF %FF %17 %1A] [%53 2 %FF %FF %FF %18 %1A] [%54 2 %FF %FF %FF %19 %1A] [%39 1 %FF %FF %FF %1A ...]
      [%55 2 %10 %FF %FF %21 %1A] [%4B 2 %10 %FF %FF %22 %1A] [%4C 2 %10 %FF %FF %23 %1A] [%FF %FF %FF %FF %FF %1A
      ...] [0 4 %31 %FF 1 %0F %32] [%16 4 7 %FF 1 %0F %32] [1 4 %31 %FF 0 %0F %32] [%17 4 7 %FF 0 %0F %32] [2 4 %31
      %FF 1 %0F %33] [%18 4 7 %FF 1 %0F %33] [3 4 %31 %FF 0 %0F %33] [%19 4 7 %FF 0 %0F %33] [4 4 %31 %FF 1 %0F %34]
      [%1A 4 7 %FF 1 %0F %34] [5 4 %31 %FF 0 %0F %34] [%1B 4 7 %FF 0 %0F %34] [6 4 %31 %FF 1 %0F %35] [%1C 4 7 %FF 1
      %0F %35] [7 4 %31 %FF 1 %0F %36] [%1D 4 7 %FF 1 %0F %36] [8 4 %31 %FF 1 %0F %37] [%1E 4 7 %FF 1 %0F %37] [9 4
      %31 %FF %FF %10 %38] [%1F 4 7 %FF %FF %10 %38] [%0A 4 %31 %FF %FF %10 %39] [%20 4 7 %FF %FF %10 %39] [%0B 4 %31
      %FF %FF %10 %3A] [%21 4 7 %FF %FF %10 %3A] [%24 4 7 %FF %FF %10 %4E] [%0C 4 %32 %FF %FF %12 %3E] [%0D 4 %32 %FF
      %FF %12 %3F] [%0E 4 %32 %FF %FF %12 %40] [%0F 4 %32 %FF %FF %12 %41] [%10 4 %32 %FF %FF %12 %42] [%11 4 %32 %FF
      %FF %12 %43] [%15 4 %32 %FF %FF %12 %47] [%22 4 %32 %FF %FF %12 %48] [%23 4 %32 %FF %FF %12 %49] [%12 4 %32 %FF
      %FF %12 %44] [%13 4 %32 %FF %FF %12 %45] [%14 4 %32 %FF %FF %12 %46] [%FF %FF %FF %FF %FF %1A ...] [%3D 8 7 1
      %FF 0 %1A] [%A8 3 7 %FF %FF %13 %24] [%B0 3 7 %FF %FF %13 %25] [%B8 3 7 %FF %FF %13 %26] [%C0 3 7 %FF %FF %13
      %27] [%C8 3 7 %FF %FF %13 %28] [%D0 3 7 %FF %FF %13 %29] [%D8 3 7 %FF %FF %13 %2A] [%E0 3 7 %FF %FF %13 %2B]
      [%E8 3 7 %FF %FF %13 %2C] [%F0 3 7 %FF %FF %13 %2D] [%70 9 %10 %FF %FF %20 %24] [%78 9 %10 %FF %FF %20 %29]
      [%98 9 %10 %FF %FF %1F %24] [%A0 9 %10 %FF %FF %1F %29] [%94 1 7 %FF %FF %0E ...] [%96 1 7 %FF %FF %0E %2F]
      [%FF %FF %FF %FF %FF %1A ...] [%FF %FF 3 %FF 0 %0F %2E] [%FF %FF 3 %FF %FF %1B %4F] [%FF %FF 3 %FF %FF %1B %50]
      [%FF %FF %31 %FF %FF %1B %51] [%FF %FF %31 %FF %FF %1B %52] [%FF %FF 1 %FF %FF %13 %24] [%FF %FF 3 %FF %FF %13
      %24] [%FF %FF 7 %FF %FF %13 %24]]
  x8DF6 ARRAY [9 TMPL] := [[%FF %FF 1 %FF %FF %13 %29] [%FF %FF 3 %FF %FF %13 %29] [%FF %FF 7 %FF %FF %13 %29] [0 %0A
      %FF %FF %FF %1C ...] [0 2 3 %FF %FF %1D ...] [0 2 1 %FF %FF %1D ...] [0 2 7 %FF %FF %1D ...] [0 1 %33 %FF %FF
      %1E ...] [%FF %FF %31 %FF 0 %0F %2E]]

INTERNAL

  pACE2 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r BYTE)
  ENTRY
    IF a1
    CASE %3A THEN
      r := 0
    CASE %3B THEN
      r := %60
    CASE %3E THEN
      r := %86
    ELSE
      r := 0
    FI
    DO
      IF x8996[r][0] = a2 THEN EXIT FI
      IF x8996[r][0] = %FF THEN p13F6(%0A) FI
      r += 1
    OD
  END pACE2

  pAD64 PROCEDURE (a1 BYTE) RETURNS (r1 WORD, r2 WORD)
  ENTRY
    IF a1
    CASE 1 4 THEN
      r1 := 0
      r2 := 0
    CASE 2 5 THEN
      r1 := WORD pF356
      IF r1 > %7F THEN r1 := WORD pF356 + r1 AND %7F * %0100 FI
      r2 := 0
    CASE 3 6 THEN
      r1 := WORD pF356
      r2 := 0
    CASE 8 THEN
      r1 := WORD pF356
      r1 := WORD pF356
      r1 := WORD pF356 * %0100
      r1 += WORD pF356
      r2 := 0
    CASE 9 THEN
      r1 := WORD pF356
      r2 := WORD pF356
      IF r2 > %7F THEN r2 := WORD pF356 + r2 AND %7F * %0100 FI
    CASE %0A THEN
      r1 := pF4EA
      r2 := 0
    ELSE
      p13F6(%0B)
    FI
  END pAD64

  pAE9C PROCEDURE (a1 BYTE, a2 WORD) RETURNS (r WORD)
  ENTRY
    IF a1
    CASE %7E %F9 THEN
      r := %FFFF - a2
    ELSE
      r := a2
    FI
  END pAE9C

GLOBAL

  pAEEC PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD, a5 WORD) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    v2 WORD
    v3 WORD
  ENTRY
    v1 := pACE2(a2, a3)
    IF a1 = 0 THEN a1 := x8996[v1][1] FI
    v2, v3 := pAD64(a1)
    v2 := pAE9C(a3, v2)
    IF x8996[v1][5]
    CASE %14 %13 %1F %20 THEN
      v2 += pF4EA + a4 * %0100
    CASE %15 THEN
      v2 += pF4EA
    ELSE
      v2 += a4 + a5
    FI
    r := pF510(v1, v2, v3)
  END pAEEC

  pAFD0 PROCEDURE (a1 BYTE, a2 PNODE) RETURNS (r PNODE)
  LOCAL
    v1 WORD
    v2 WORD
    v3 BYTE
    v4 WORD
  ENTRY
    IF a1 = 8 THEN
      pF9AE(a2, 1)
    ELSE
      IF a1 = %10 THEN
        v4 := p09AE
        pFA76(a2, v4)
      ELSE
        v3 := a1 + %A3
        v1, v2 := pAD64(x8996[v3][1])
        r := pF510(v3, v1, v2)
      FI
    FI
  END pAFD0

  pB054 PROCEDURE (a1 BYTE, a2 BYTE) RETURNS (r PNODE)
  LOCAL
    v1 BYTE
    v1b BYTE
    v2 BYTE
    v2b BYTE
    v3 WORD
    v4 WORD
  ENTRY
    p71D8
    v1b := 0
    DO
      IF v1b >= a2 THEN EXIT FI
      v2 := p095C
      IF v2 <> %0C THEN
        p13F6(%F0)
      ELSE
        v2 := p095C
        IF v2 <> 6 THEN
          p13F6(%F1)
        ELSE
          v2 := p095C
          IF v2 <> 7 THEN
            p13F6(%F2)
          ELSE
            v2b := p095C
            v3 := p09AE
            v4 := p09AE
            p726C(v2b, v3, v4)
          FI
        FI
      FI
      v1b += 1
    OD
    v1 := 0
    DO
      IF v1 >= a1 THEN EXIT FI
      v2 := p095C
      IF v2 <> %0C THEN
        p13F6(%F0)
      ELSE
        v2 := p095C
        IF v2 <> 6 THEN
          p13F6(%F1)
        ELSE
          v2 := p095C
          IF v2 <> 4 THEN
            p13F6(%F2)
          ELSE
            v2b := p095C
            v3 := p09AE
            v4 := p09AE
            p71FC(v2b, v3, v4)
          FI
        FI
      FI
      v1 += 1
    OD
    p72DC
  END pB054

END parse
