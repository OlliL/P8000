! MachCode1.p: /usr/lib/plzcg3 0x58fe..0x633a (PLZ/SYS), its data 0x6a5e..0x6d04. !

machcode1 MODULE

TYPE
  PB ^BYTE
  POPND ^OPND
  OPND RECORD [kind BYTE]
  PREGO ^REGO
  REGO RECORD [kind BYTE b1 BYTE]
  PADRO ^ADRO
  ADRO RECORD [kind BYTE b1 BYTE w2 WORD b4 BYTE w6 WORD]

EXTERNAL
  p408E PROCEDURE (PB)
  p465E PROCEDURE (PADRO) RETURNS (BYTE)
  p4688 PROCEDURE (PREGO) RETURNS (BYTE)
  p4822 PROCEDURE (PADRO) RETURNS (WORD)
  p496E PROCEDURE (PADRO) RETURNS (WORD)
  p58CE PROCEDURE (WORD WORD PB)
  p633A PROCEDURE (PREGO) RETURNS (WORD)
  p63CA PROCEDURE (BYTE PREGO)
  p6692 PROCEDURE (BYTE BYTE) RETURNS (BYTE WORD)
  p6738 PROCEDURE (PREGO PB) RETURNS (WORD)
  p67FE PROCEDURE (WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]MachCode1.p%T1.1 11/05/81 12:42:54 - 87wega3.2c.%00'
  x6A92 ARRAY [* BYTE] := 'Fmt1:invalid mode%00'
  x6AA4 ARRAY [* BYTE] := 'Fmt2:invalid mode%00'
  x6AB6 ARRAY [* BYTE] := 'Fmt3:val>16%00'
  x6AC2 ARRAY [* BYTE] := 'Fmt3:invalid mode%00'
  x6AD4 ARRAY [* BYTE] := 'Fmt5: val>15%00'
  x6AE1 ARRAY [* BYTE] := 'Fmt5:invalid mode%00'
  x6AF3 ARRAY [* BYTE] := 'Fmt6:invalid mode%00'
  x6B05 ARRAY [* BYTE] := 'Fmt7:invalid mode%00'
  x6B17 ARRAY [* BYTE] := 'Fmt8:RA>256%00'
  x6B23 ARRAY [* BYTE] := 'Fmt10:invalid mode%00'
  x6B36 ARRAY [* BYTE] := 'Fmt11:invalid mode%00'
  x6B49 ARRAY [* BYTE] := 'Fmt12:eek%00'
  x6B53 ARRAY [* BYTE] := 'Fmt12:opr2 illegal mode%00'
  x6B6B ARRAY [* BYTE] := 'FormCode:illegal instruction%00'
  x6B88 ARRAY [* BYTE] := 'Fmt13:eek%00'
  x6B92 ARRAY [* BYTE] := 'Fmt13:opr1 illegal mode%00'
  x6BAA ARRAY [* BYTE] := 'Fmt14%00'
  x6BB0 ARRAY [* BYTE] := 'Fmt24:Val>255%00'
  x6BBE ARRAY [* BYTE] := 'Fmt17:Val>15%00'
  x6BCB ARRAY [* BYTE] := 'Fmt18:bad mode%00'
  x6BDA ARRAY [* BYTE] := 'Fmt19:bad mode%00'
  x6BE9 ARRAY [* BYTE] := 'Fmt19:bad mode%00'
  x6BF8 ARRAY [* BYTE] := 'Fmt20:bad mode%00'
  x6C07 ARRAY [* BYTE] := 'Fmt24:bad mode%00'
  x6C16 ARRAY [* BYTE] := 'Fmt24:Val>255%00'
  x6C24 ARRAY [* BYTE] := 'FormCode:illegal instruction%00'
  x6C41 ARRAY [* BYTE] := 'FormCode:illegal instruction%00'

GLOBAL

  p58FE PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD, a5 PREGO, a6 PADRO, a7 POPND, a8 POPND)
  LOCAL
    v1 BYTE
    u1 BYTE
    v2 BYTE
    v3 WORD
    v4 WORD
  ENTRY
    IF a2
    CASE 1 THEN
      v4 := p6738(PREGO a6, #x6A92[0])
      p67FE(WORD p4688(a5) OR a4 OR p633A(PREGO a6) * %10 OR v4)
      p63CA(a3, PREGO a6)
    CASE 2 THEN
      v4 := p6738(a5, #x6AA4[0])
      p67FE(p633A(a5) * %10 OR a4 OR v4)
      p63CA(a3, a5)
    CASE 3 THEN
      v3 := p496E(a6) + p4822(a6)
      IF v3 > %10 THEN p408E(#x6AB6[0]) FI
      v4 := p6738(a5, #x6AC2[0])
      p67FE(p633A(a5) * %10 OR a4 OR v4 OR (v3 - 1))
      p63CA(a3, a5)
    CASE 4 THEN
      p67FE(WORD (p4688(a5) * %10) OR a4)
      IF a1 = %1D ORIF a1 = %1C THEN
        p67FE(p496E(a6))
      ELSE
        p67FE(-p496E(a6))
      FI
    CASE 5 THEN
      p58CE(p496E(a6), %0F, #x6AD4[0])
      v4 := p6738(a5, #x6AE1[0])
      p67FE(p633A(a5) * %10 OR a4 OR p496E(a6) OR v4)
      p63CA(a3, a5)
    CASE 6 THEN
      v4 := p6738(a5, #x6AF3[0])
      p67FE(p633A(a5) * %10 OR a4 OR v4)
      p63CA(a3, a5)
    CASE 7 THEN
      v4 := p6738(PREGO a6, #x6B05[0])
      p67FE(p633A(PREGO a6) * %10 OR a4 OR p496E(PADRO a5) OR v4)
      p63CA(a3, PREGO a6)
    CASE 8 THEN
      p58CE(p496E(a6), %0100, #x6B17[0])
      p67FE(p496E(PADRO a5) * %0100 OR a4 OR p496E(a6))
    CASE 9 THEN
      p67FE(p496E(PADRO a5) OR a4)
    CASE %0A THEN
      v4 := p6738(PREGO a6, #x6B23[0])
      v1 := p4688(a5)
      p67FE(p633A(PREGO a6) OR (WORD v1 * %10 OR a4) OR v4)
      p63CA(a3, PREGO a6)
    CASE %0B THEN
      v4 := p6738(a5, #x6B36[0])
      v1 := p4688(PREGO a6)
      p67FE(p633A(a5) OR (WORD v1 * %10 OR a4) OR v4)
      p63CA(a3, a5)
    CASE %0C %10 THEN
      v1 := p4688(a5)
      IF p465E(a6)
      CASE 1 3 4 5 %0D 2 THEN
        a4 := p6738(PREGO a6, #x6B49[0]) OR a4
      CASE 6 THEN
        v2, a4 := p6692(a3, %2D)
      CASE 7 THEN
        v2, a4 := p6692(a3, %2E)
      ELSE
        p408E(#x6B53[0])
      FI
      p67FE(p633A(PREGO a6) * %10 OR (WORD v1 OR a4))
      p63CA(a3, PREGO a6)
    ELSE
      p408E(#x6B6B[0])
    FI
  END p58FE

  p5D0A PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD, a5 PADRO, a6 PREGO, a7 PADRO, a8 POPND)
  LOCAL
    v1 BYTE
    u1 BYTE
    v2 BYTE
    v3 WORD
    u2 WORD
  ENTRY
    IF a2
    CASE %0D THEN
      v1 := p4688(a6)
      IF p465E(a5)
      CASE 3 4 5 %0D THEN
        a4 := p6738(PREGO a5, #x6B88[0]) OR a4
      CASE 6 THEN
        v2, a4 := p6692(a3, %2F)
      CASE 7 THEN
        v2, a4 := p6692(a3, %30)
      ELSE
        p408E(#x6B92[0])
      FI
      p67FE(p633A(PREGO a5) * %10 OR (WORD v1 OR a4))
      p63CA(a3, PREGO a5)
    CASE %0E THEN
      a4 := p6738(PREGO a5, #x6BAA[0]) OR a4
      p67FE(p633A(PREGO a5) * %10 OR a4)
      p63CA(a3, PREGO a5)
      v3 := p496E(PADRO a6) + p4822(PADRO a6)
      IF a3 = 1 THEN
        p58CE(v3, %FF, #x6BB0[0])
        v3 += v3 * %0100
      FI
      p67FE(v3)
    CASE %0F THEN
      v1 := p4688(PREGO a5)
      v3 := p496E(PADRO a6) + p4822(PADRO a6)
      p67FE(WORD (v1 * %0100) OR a4 OR v3)
    CASE %11 THEN
      v1 := p4688(PREGO a5)
      v3 := p496E(PADRO a6) + p4822(PADRO a6)
      p58CE(v3, %0F, #x6BBE[0])
      p67FE(a4 OR v3 OR WORD (v1 * %10))
    CASE %12 THEN
      v1 := p4688(PREGO a5)
      IF p465E(PADRO a6)
      CASE 4 5 %0D THEN
      CASE 6 THEN
        v2, a4 := p6692(a3, %31)
      CASE 7 THEN
        v2, a4 := p6692(a3, %32)
      ELSE
        p408E(#x6BCB[0])
      FI
      p67FE(p633A(a6) * %10 OR (WORD v1 OR a4))
      p63CA(a3, a6)
    CASE %13 THEN
      v1 := p4688(PREGO a5)
      v3 := p496E(a7)
      p67FE(p633A(a6) * %10 OR a4 OR p6738(a6, #x6BDA[0]))
      p67FE(WORD v1 * %0100 + v3)
      p63CA(a3, a6)
    CASE %1D THEN
      v1 := p4688(a6)
      v3 := p496E(a7)
      p67FE(p633A(PREGO a5) * %10 OR a4 OR p6738(PREGO a5, #x6BE9[0]))
      p67FE(WORD v1 * %0100 + v3)
      p63CA(a3, PREGO a5)
    CASE %14 THEN
      v1 := p4688(a6)
      v3 := p496E(a7)
      p67FE(p633A(PREGO a5) * %10 OR a4 OR p6738(PREGO a5, #x6BF8[0]))
      p67FE(WORD v1 * %0100 + v3)
      p63CA(a3, PREGO a5)
    CASE %15 THEN
      p67FE(a4)
    CASE %16 THEN
      p67FE(WORD p4688(PREGO a5) * %10 OR a4)
      p67FE(p496E(PADRO a6) + p4822(PADRO a6))
    CASE %17 THEN
      p67FE(WORD p4688(PREGO a5) * %10 OR a4)
    CASE %18 THEN
      p67FE(p633A(PREGO a5) * %10 OR a4 OR p6738(PREGO a5, #x6C07[0]))
      p63CA(a3, PREGO a5)
      v3 := p496E(PADRO a6) + p4822(PADRO a6)
      IF a3 = 1 THEN
        p58CE(v3, %FF, #x6C16[0])
        v3 += v3 * %0100
      FI
      p67FE(v3)
    ELSE
      p408E(#x6C24[0])
    FI
  END p5D0A

  p61BE PROCEDURE (a1 BYTE, a2 BYTE, a3 BYTE, a4 WORD, a5 PREGO, a6 PREGO, a7 PREGO, a8 POPND)
  LOCAL
    u1 ARRAY [8 BYTE]
  ENTRY
    IF a2
    CASE %19 THEN
      p67FE(WORD p4688(a6) * %10 OR a4)
      p67FE(WORD p4688(a7) * %0100 OR WORD p4688(a5) * %10 OR p496E(PADRO a8))
    CASE %1A THEN
      p67FE(WORD p4688(a5) * %0100 OR a4 OR p496E(PADRO a6))
    CASE %1B THEN
      p67FE(WORD p4688(a6) * %10 OR a4)
      p67FE(WORD p4688(a7) * %0100 OR WORD p4688(a5) * %10)
    CASE %1C THEN
      p67FE(WORD p4688(a6) * %10 OR a4)
      p67FE(WORD p4688(a7) * %0100 OR WORD p4688(a5) * %10 OR p496E(PADRO a8))
    ELSE
      p408E(#x6C41[0])
    FI
  END p61BE

END machcode1
