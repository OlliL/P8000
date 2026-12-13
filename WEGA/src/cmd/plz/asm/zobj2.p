! zobj2.p: /lib/asz2 0x5efa..0x69f6 (PLZ/SYS), the fifth module of the overlay of pass 2 of asz2, with its data
  0x63de..0x67ba: the output in zobj (the object of the PLZ tools, -z): the object buffer (unit 6), runs of bytes
  and of words (records A, space, exclamation mark), the relocation items (B, E, F G H I J, #, $, %, quote), the section, origin
  and data records, the symbols and sections and the head of the module. The procedures the other modules call
  carry the names of their counterparts in aout2.p. !

zobj2 MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  NAME ARRAY [128 BYTE]
  NR RECORD [h ARRAY [8 BYTE] name NAME]
  PNR ^NR

EXTERNAL
  align PROCEDURE (WORD) RETURNS (WORD)
  p47f0 PROCEDURE (BYTE)
  p3794 PROCEDURE (WORD) RETURNS (PSYM)
  p7fc2 PROCEDURE RETURNS (BYTE)
  p7e86 PROCEDURE (BYTE ^BYTE WORD)
  wtab ARRAY [2 WORD]
  symtop WORD
  x57ed BYTE
  nsects BYTE
  sects ARRAY [15 SECT]
  segmode BYTE
  x5a16 ARRAY [128 BYTE]
  x5a9a WORD

GLOBAL
  x63de WORD
  x63e0 WORD
  x63e2 BYTE
  x63e4 PNR
  x63e6 ^NAME
  x63e8 PSYM
  x63ea BYTE
  x63eb BYTE
  x63ec WORD
  x63ee ^WORD
  x63f0 ARRAY [255 BYTE]
  x64f0 ARRAY [255 WORD]
  x66ee BYTE := 1
  x66ef BYTE
  x66f0 WORD

GLOBAL
  pz5efa PROCEDURE (c BYTE)
  ENTRY
    IF x57ed = TRUE THEN
      x5a16[x5a9a] := c
      x5a9a += 1
      IF x5a9a = %80 THEN
        p7e86(6, #x5a16[0], %80)
        x5a9a := 0
      FI
    FI
  END pz5efa

  pz5f4a PROCEDURE (w WORD)
  ENTRY
    pz5efa(BYTE (w / 256))
    pz5efa(BYTE w)
  END pz5f4a

  pz5f70 PROCEDURE
  ENTRY
    IF x66ee > 1 THEN
      pz5efa('A')
      pz5efa(x66ee)
    FI
    pz5efa(' ')
    x63eb := 0
    DO
      pz5efa(x63f0[x63eb])
      x63eb += 1
      IF x63eb = x66ee THEN EXIT FI
    OD
  END pz5f70

  pz5fbe PROCEDURE
  ENTRY
    IF x66ee > 1 THEN
      pz5efa('A')
      pz5efa(x66ee)
    FI
    pz5efa('!')
    x63eb := 0
    DO
      pz5f4a(x64f0[x63eb])
      x63eb += 1
      IF x63eb = x66ee THEN EXIT FI
    OD
  END pz5fbe

  pz6010 PROCEDURE (k BYTE)
  ENTRY
    IF x66ef
    CASE %32 THEN pz5f70
    CASE %34 THEN pz5fbe
    FI
    x66ef := k
  END pz6010

  p6128 PROCEDURE (op BYTE, s BYTE, c BYTE)
  ENTRY
    IF op
    CASE %32 THEN
      IF x66ef = %32 THEN
        x63f0[x66ee] := c
        x66ee += 1
        IF x66ee = %FF THEN
          pz6010(%32)
          x66ef := 0
        FI
      ELSE
        pz6010(%32)
        x63f0[0] := c
        x66ee := 1
      FI
    CASE %33 THEN
      pz6010(%33)
      pz5efa('B')
      pz5efa(s)
      pz5efa(' ')
      pz5efa(c)
    ELSE
      p47f0(1)
    FI
  END p6128

  p6182 PROCEDURE (op BYTE, s BYTE, w WORD)
  ENTRY
    IF op
    CASE %34 THEN
      IF x66ef = %34 THEN
        x64f0[x66ee] := w
        x66ee += 1
        IF x66ee = %FF THEN
          pz6010(%34)
          x66ef := 0
        FI
      ELSE
        pz6010(%34)
        x64f0[0] := w
        x66ee := 1
      FI
    CASE %35 %75 %B5 THEN
      IF op
      CASE %35 THEN pz6010(%35)
      CASE %75 THEN
        pz6010(%75)
        pz5efa('G')
      CASE %B5 THEN
        pz6010(%B5)
        pz5efa('F')
      FI
      pz5efa('B')
      pz5efa(s)
      pz5efa('!')
      pz5f4a(w)
    ELSE
      p47f0(3)
    FI
  END p6182

  p61e8 PROCEDURE (op BYTE, hi WORD, lo WORD)
  ENTRY
    pz6010(%23)
    IF op AND %80 <> 0 THEN pz5efa('H') FI
    IF op
    CASE %23 %A3 THEN
    CASE %63 %E3 THEN pz5efa('J')
    CASE %33 %B3 THEN pz5efa('I')
    CASE %2B THEN pz5efa('G')
    CASE %27 THEN pz5efa('F')
    ELSE
      p47f0(%0F)
    FI
    IF hi > 0 THEN
      pz5efa('E')
      pz5f4a(hi)
    FI
    pz5efa('#')
    pz5f4a(lo)
  END p61e8

  p631a PROCEDURE (op BYTE, s BYTE, a WORD, b WORD)
  ENTRY
    pz6010(op)
    IF op
    CASE %36 THEN
    CASE %37 THEN
      pz5efa('B')
      pz5efa(s)
    CASE %23 THEN
      p6182(%34, 0, 0)
      p61e8(%23, a, b)
      RETURN
    ELSE
      p47f0(2)
    FI
    pz5efa('"')
    pz5f4a(a)
    pz5f4a(b)
  END p631a

  p63aa PROCEDURE (k BYTE, s BYTE, v WORD)
  ENTRY
    pz6010(k)
    IF k
    CASE 0 THEN
      pz5efa('%%')
      pz5efa(s)
      pz5f4a(v)
    CASE 1 THEN
      pz5efa('$')
      pz5efa(s)
      p6182(%34, s, v)
    CASE 2 3 THEN
      pz5efa('$')
      pz5efa(s)
    CASE 4 THEN p6182(%35, s, v)
    CASE 5 THEN p6182(%34, s, v)
    CASE 6 THEN
      pz5efa('H')
      pz5efa('%%')
      pz5efa(s)
      pz5f4a(v)
    CASE 8 9 THEN
      pz5efa('H')
      pz5efa('$')
      pz5efa(s)
    CASE %0A THEN p6128(%33, s, BYTE v)
    CASE 7 THEN
      pz5efa('H')
      pz5efa('$')
      pz5efa(s)
      p6128(%32, s, BYTE v)
    CASE %0B THEN p6128(%32, s, BYTE v)
    ELSE
      p47f0(%0D)
    FI
  END p63aa

  p6834 PROCEDURE (s BYTE)
  ENTRY
    pz6010(%0F)
    pz5efa(%0F)
    pz5efa(s)
  END p6834

  p684a PROCEDURE (k BYTE, v WORD)
  ENTRY
    pz6010(k)
    pz5efa(k)
    pz5f4a(v)
  END p684a

  p68ce PROCEDURE
  ENTRY
    pz6010(%0C)
    x63eb := p7fc2
    pz5efa(%0C)
    pz5efa(x63eb)
    DO
      pz5efa(p7fc2)
      x63eb -= 1
      IF x63eb = 0 THEN EXIT FI
    OD
  END p68ce

  p64ac PROCEDURE (n BYTE)
  ENTRY
    pz6010(%40)
    pz5efa(%40)
    pz5efa(n)
  END p64ac

  pz6508 PROCEDURE
  ENTRY
    x63eb := 0
    DO
      pz5efa(x63e6^[x63eb])
      x63eb += 1
      IF x63eb = x63ea THEN EXIT FI
    OD
  END pz6508

  pz6546 PROCEDURE (n WORD)
  ENTRY
    x63e8 := p3794(n)
    x63ea := x63e8^.len AND %7F
    x63e4 := PNR x63e8
    x63e6 := #x63e4^.name
  END pz6546

  pz658a PROCEDURE (k BYTE, s BYTE, n WORD) RETURNS (r WORD)
  ENTRY
    pz6546(n)
    r := 0
    IF k
    CASE 4 THEN
      pz5efa(k)
      pz5efa(x63ea + 3)
      pz5efa(BYTE x63e8^.vlo)
      pz5f4a(sects[s].f)
    CASE 7 THEN
      pz5efa(k)
      pz5efa(x63ea + 2)
      pz5f4a(0)
      r := 1
    CASE 5 6 THEN
      pz5efa(k)
      pz5efa(x63ea + 7)
      IF x63e8^.kind
      CASE %71 %6F %6E THEN x63e8 := p3794(x63e8^.vlo)
      FI
      pz5f4a(x63e8^.vhi)
      pz5f4a(x63e8^.vlo)
      pz5efa(0)
      pz5f4a(0)
    ELSE
      p47f0(%10)
    FI
    pz6508
  END pz658a

  pz66a0 PROCEDURE (k BYTE)
  LOCAL
    n WORD
    i WORD
    t WORD
    wp ^WORD
    a BYTE
    len BYTE
  ENTRY
    n := 0
    wp := #wtab[0]
    i := wp^
    DO
      IF i >= symtop THEN EXIT FI
      x63e8 := p3794(i)
      len := x63e8^.len AND %7F
      IF x63e8^.kind
      CASE %6E %6B %6F %71 THEN
        IF len <> 0 THEN
          IF x63e8^.kind
          CASE %6F %71 THEN
            t := x63e8^.vlo
            x63e8 := p3794(x63e8^.vlo)
          CASE %6E THEN t := x63e8^.vlo
          ELSE
            t := i
          FI
          a := x63e8^.attr
          IF k
          CASE %0A THEN
          CASE %0E THEN
            IF a AND %80 <> 0 THEN x63de += pz658a(%0E, 0, i) FI
          CASE 5 THEN
            IF a AND 4 <> 0 ANDIF a AND %10 <> 0 THEN
              IF a AND 1 = 0 THEN
                x63de += pz658a(5, 0, i)
              ELSE
                x63de += pz658a(6, 0, i)
              FI
            FI
          CASE 7 THEN
            IF a AND 8 <> 0 ANDIF a AND %20 <> 0 THEN
              n := pz658a(7, 0, i)
              x63e8 := p3794(t)
              x63e8^.vlo := x63de
              x63de := x63de + n
            FI
          FI
        FI
      FI
      i := (WORD len + 8 + 1) / 2 + i
    OD
  END pz66a0

  p6f6c PROCEDURE
  ENTRY
    x63e2 := 0
    IF nsects > 0 THEN
      DO
        IF sects[x63e2].a <> %FFFF THEN x63de += pz658a(4, x63e2, sects[x63e2].a) FI
        x63e2 += 1
        IF x63e2 = nsects THEN EXIT FI
      OD
    FI
    pz66a0(7)
    pz66a0(5)
  END p6f6c

  pz68f0 PROCEDURE (n BYTE, s BYTE)
  ENTRY
    DO
      x63ec := align(sects[s].f)
      sects[s].f := x63ec
      x63e0 := x63e0 + x63ec
      s += 1
      IF s = n THEN EXIT FI
    OD
  END pz68f0

  p7572 PROCEDURE
  ENTRY
    pz68f0(nsects, 0)
    x63ee := #wtab[0]
    pz6546(x63ee^)
    IF segmode = TRUE THEN
      pz5efa(1)
      pz5efa(x63ea + 4)
      pz5f4a(0)
    ELSE
      pz5efa(2)
      pz5efa(x63ea + 2)
    FI
    pz5f4a(x63e0)
    pz6508
    pz5efa(%0C)
    pz5efa(1)
    pz5efa(0)
  END p7572

  p764e PROCEDURE
  ENTRY
    pz6010(3)
    pz5efa(3)
  END p764e
END zobj2
