! aout2.p: /lib/as2 0x5efa..0x7682 (PLZ/SYS), the fifth module of the overlay of pass 2 of as2, with its data
  0x63de..0x65ea: the output in a.out: the object buffer (unit 6) and the relocation buffer (unit 8), the
  relocation records, the positions in the object file (SEEK), the symbol table (entries of 14 bytes), the
  segment table and the header (E607 segmented, E711 not), the relocation file copied behind the code. !

aout2 MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0
  UNIX := 1
  HILO := 1
  OUTKIND := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  LW ARRAY [2 WORD]
  PLW ^LW
  PB ^BYTE
  NREC RECORD [w0 w2 WORD b4 b5 BYTE]
  NR RECORD [h ARRAY [8 BYTE] name ARRAY [1 BYTE]]
  PNR ^NR
  PNREC ^NREC
  SEG RECORD [b0 b1 b2 b3 BYTE w4 w6 w8 wa wc we WORD]
  PSEG ^SEG
  HDR ARRAY [12 WORD]
  PHDR ^HDR

EXTERNAL
  ladd PROCEDURE (PLW PLW PLW)
  align PROCEDURE (WORD) RETURNS (WORD)
  fatal PROCEDURE (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  get PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  p47f0 PROCEDURE (BYTE)
  p3794 PROCEDURE (WORD) RETURNS (PSYM)
  p7fc2 PROCEDURE RETURNS (BYTE)
  p7e86 PROCEDURE (BYTE ^BYTE WORD)
  p7e30 PROCEDURE (BYTE ^BYTE WORD)
  hash ARRAY [2039 WORD]
  wtab ARRAY [2 WORD]
  curlu BYTE
  iorc BYTE
  x57ed BYTE
  nsects BYTE
  sects ARRAY [15 SECT]
  segmode BYTE
  uflag BYTE
  x5a16 ARRAY [128 BYTE]
  x5a96 BYTE
  x5a9a WORD

GLOBAL
  x63de PNR
  x63e0 WORD
  x63e2 LW
  x63e6 WORD
  x63e8 LW
  x63ec WORD
  x63ee LW
  x63f2 PHDR
  x63f4 WORD
  x63f6 LW
  x63fa WORD
  x63fc WORD
  x63fe WORD
  x6400 BYTE
  x6402 PSEG
  x6404 PB
  x6406 BYTE
  x6408 WORD
  x640a PNREC
  x640c BYTE
  x640d BYTE
  x640e BYTE := TRUE
  x640f ARRAY [128 BYTE]
  x6490 WORD
  x6492 LW
  x6496 WORD
  x6498 LW
  x649c WORD
  x649e PB
  x64a0 PSYM
  x64a2 BYTE
  x64a3 BYTE
  x64a4 LW
  x64a8 WORD

GLOBAL
  p5efa PROCEDURE (c BYTE)
  ENTRY
    IF x640e = TRUE THEN
      x640f[x6490] := c
      x6490 += 1
      IF x6490 = %80 THEN
        p7e86(8, #x640f[0], %80)
        x6490 := 0
      FI
    FI
  END p5efa

  p5f4a PROCEDURE (w WORD)
  ENTRY
    p5efa(BYTE (w / 256))
    p5efa(BYTE w)
  END p5f4a

  p5f70 PROCEDURE (n BYTE) RETURNS (r WORD)
  ENTRY
    IF WORD n + x5a9a > %80 THEN
      p7e86(6, #x5a16[0], x5a9a)
      x5a9a := 0
    FI
    r := x5a9a
    x5a9a += WORD n
  END p5f70

  p5fcc PROCEDURE (c BYTE)
  ENTRY
    IF x57ed = TRUE THEN
      IF sects[x5a96].e <> 2 THEN
        x5a16[p5f70(1)] := c
        IF sects[x5a96].c AND 1 = 0 THEN p5f4a(x6496) FI
        sects[x5a96].c += 1
      ELSE
        p47f0(%54)
      FI
    FI
  END p5fcc

  p604c PROCEDURE (w WORD)
  ENTRY
    p5fcc(BYTE (w / 256))
    p5fcc(BYTE w)
  END p604c

  p6072 PROCEDURE
  ENTRY
    x6496 := 0
  END p6072

  p6084 PROCEDURE (s BYTE) RETURNS (r WORD)
  ENTRY
    IF segmode = TRUE THEN
      x6496 := WORD s * 256 AND %FF00 OR 1
    ELSE
      x6496 := 0
    FI
    IF sects[s].e
    CASE 0 THEN x6496 := x6496 OR 2
    CASE 1 THEN x6496 := x6496 OR 4
    CASE 2 THEN x6496 := x6496 OR 6
    FI
    r := sects[s].b
  END p6084

  p6128 PROCEDURE (op BYTE, s BYTE, c BYTE)
  ENTRY
    IF op
    CASE %32 THEN p6072
    CASE %33 THEN p47f0(%0A)
    ELSE
      p47f0(1)
    FI
    DO
      p5fcc(c)
      IF x6400 = 0 THEN EXIT FI
      x6400 -= 1
    OD
  END p6128

  p6182 PROCEDURE (op BYTE, s BYTE, w WORD)
  ENTRY
    IF op
    CASE %34 THEN p6072
    CASE %35 THEN
      x63fe := p6084(s)
      w += x63fe
    ELSE
      p47f0(3)
    FI
    DO
      p604c(w)
      IF x6400 = 0 THEN EXIT FI
      x6400 -= 1
    OD
  END p6182

  p61e8 PROCEDURE (op BYTE, hi WORD, lo WORD)
  ENTRY
    IF lo > %0FFF THEN
      p47f0(%E3)
      lo := lo AND %0FFF
    FI
    lo := lo * 16
    DO
      IF segmode = TRUE THEN
        IF op
        CASE %23 THEN
          x6496 := lo OR 9
          p604c(%8000)
          x6496 := lo OR 8
          p604c(hi)
        CASE %A3 %E3 %B3 THEN
          x6496 := lo OR %0A
          IF hi > %FF THEN
            p47f0(%E2)
            hi := hi AND %FF
          FI
          p604c(hi OR 0)
        CASE %63 THEN
          x6496 := lo OR 9
          p604c(%8000)
        CASE %33 THEN
          x6496 := lo OR 8
          p604c(hi)
        ELSE
          p47f0(%0F)
        FI
      ELSE
        IF op = %23 THEN
          x6496 := lo OR 8
          p604c(hi)
        ELSE
          p47f0(5)
        FI
      FI
      IF x6400 = 0 THEN EXIT FI
      x6400 -= 1
    OD
  END p61e8

  p631a PROCEDURE (op BYTE, s BYTE, a WORD, b WORD)
  ENTRY
    DO
      p6072
      IF op
      CASE %36 THEN
        p604c(a)
        p6072
        p604c(b)
      CASE %37 THEN
        p604c(a)
        p6182(%35, s, b)
      CASE %23 THEN
        p604c(0)
        p61e8(%23, a, b)
      ELSE
        p47f0(2)
      FI
      IF x6400 = 0 THEN EXIT FI
      x6400 -= 1
    OD
  END p631a

  p63aa PROCEDURE (k BYTE, s BYTE, v WORD)
  ENTRY
    IF k AND 1 <> 0 THEN p6072 ELSE x64a8 := p6084(s) FI
    x649c := WORD s * 256 OR %8000
    DO
      IF k
      CASE 0 1 THEN
        x6496 := x6496 OR %11
        p604c(x649c)
        x6496 := x6496 AND %FFEF OR 1
        p604c(v)
      CASE 2 3 THEN
        x6496 := x6496 OR %11
        p604c(x649c)
      CASE 4 5 THEN
        x6496 := x6496 OR 1
        p604c(v)
      CASE 6 8 %0A 7 9 %0B THEN
        x6496 := x6496 OR %21
        p604c(WORD s * 256 OR v AND %FF)
      ELSE
        p47f0(%0D)
      FI
      IF x6400 = 0 THEN EXIT FI
      x6400 -= 1
    OD
  END p63aa

  p64ac PROCEDURE (n BYTE)
  ENTRY
    x6400 := n - 1
  END p64ac

  p64c4 PROCEDURE (v WORD)
  ENTRY
    x64a4[0] := 0
    x6498[0] := 0
    x6498[1] := 0
    IF segmode = TRUE THEN
      x64a3 := 0
      DO
        IF x64a3 = x5a96 THEN EXIT FI
        IF sects[x64a3].e <> 2 THEN
          x64a4[1] := sects[x64a3].f
          ladd(#x64a4, #x6498, #x6498)
        FI
        x64a3 += 1
      OD
    ELSE
      IF sects[x5a96].e = 1 THEN
        x6498[0] := x63e8[0]
        x6498[1] := x63e8[1]
      FI
      x64a4[1] := sects[x5a96].b
      ladd(#x64a4, #x6498, #x6498)
    FI
    x64a4[1] := v
    ladd(#x64a4, #x6498, #x6498)
  END p64c4

  p659a PROCEDURE (rc BYTE)
  ENTRY
    IF rc <> %80 THEN
      curlu := 6
      iorc := x64a3
      fatal(4)
    FI
  END p659a

  p65c6 PROCEDURE (k BYTE, v WORD)
  ENTRY
    p7e86(6, #x5a16[0], x5a9a)
    x6498[0] := 0
    IF k
    CASE 0 THEN x6498[1] := 0
    CASE 1 THEN x6498[1] := %18
    CASE 2 4 3 THEN
      x6498[0] := x63f6[0]
      x6498[1] := x63f6[1]
      IF k
      CASE 2 THEN p64c4(v)
      CASE 3 THEN ladd(#x6498, #x6498, #x6498)
      FI
      IF segmode = TRUE THEN
        x64a4[1] := WORD (BYTE (WORD nsects * WORD (BYTE SIZEOF SEG)) + %18)
      ELSE
        x64a4[1] := %18 + SIZEOF SEG
      FI
      ladd(#x64a4, #x6498, #x6498)
    ELSE
      p47f0(7)
    FI
    x64a3 := SEEK(6, x6498[0], x6498[1], 0)
    p659a(x64a3)
    p7e30(6, #x5a16[0], %80)
    x5a9a := 0
    x64a3 := SEEK(6, x6498[0], x6498[1], 0)
    p659a(x64a3)
  END p65c6

  p66fc PROCEDURE (rc BYTE)
  ENTRY
    IF rc <> %80 THEN
      curlu := 8
      iorc := x64a3
      fatal(4)
    FI
  END p66fc

  p6728 PROCEDURE (k BYTE, v WORD)
  ENTRY
    p7e86(8, #x640f[0], x6490)
    IF k
    CASE 5 THEN
      x6498[0] := 0
      x6498[1] := 0
    CASE 2 THEN
      p64c4(v)
      IF x6498[1] AND 1 <> 0 THEN
        x64a4[1] := 1
        x64a4[0] := 0
        ladd(#x64a4, #x6498, #x6498)
      FI
    CASE 6 THEN
      x6498[0] := x63f6[0]
      x6498[1] := x63f6[1]
    ELSE
      p47f0(%0C)
    FI
    x64a3 := SEEK(8, x6498[0], x6498[1], 0)
    p66fc(x64a3)
    IF k
    CASE 5 2 THEN
      p7e30(8, #x640f[0], %80)
      x64a3 := SEEK(8, x6498[0], x6498[1], 0)
      p66fc(x64a3)
    FI
    x6490 := 0
  END p6728

  p6834 PROCEDURE (s BYTE)
  ENTRY
    x5a96 := s
  END p6834

  p684a PROCEDURE (k BYTE, v WORD)
  ENTRY
    IF k
    CASE %11 THEN p47f0(8)
    CASE %10 THEN
    ELSE
      p47f0(4)
    FI
    IF sects[x5a96].e <> 2 THEN
      p6728(2, v)
      p65c6(2, v)
    FI
    sects[x5a96].c := v
  END p684a

  p68ce PROCEDURE
  ENTRY
    x64a3 := p7fc2
    DO
      x64a8 := WORD p7fc2
      x64a3 -= 1
      IF x64a3 = 0 THEN EXIT FI
    OD
  END p68ce

  p68fc PROCEDURE (k BYTE) RETURNS (r BYTE)
  ENTRY
    r := 0
    IF segmode = TRUE ANDIF k <> 4 THEN r := r OR %40 FI
    IF k
    CASE 4 THEN r := r OR %1E
    CASE 7 THEN r := r OR %20
    CASE 6 THEN r := r OR 1 OR %20
    CASE 5 %0E THEN
      IF k = 5 THEN r := r OR %20 FI
      IF sects[x64a0^.vhi].e
      CASE 0 THEN r := r OR 2
      CASE 1 THEN r := r OR 3
      CASE 2 THEN r := r OR 4
      FI
    ELSE
      p47f0(8)
    FI
  END p68fc

  p69f0 PROCEDURE (w WORD) RETURNS (r WORD)
  ENTRY
    IF HILO = 1 THEN
      r := w
    ELSE
      r := w / 256 + w * 256
    FI
  END p69f0

  p6a3a PROCEDURE (k BYTE, s BYTE, n WORD) RETURNS (cnt WORD)
  ENTRY
    x640a := PNREC (#x5a16[p5f70(14)])
    x64a0 := p3794(n)
    x64a2 := x64a0^.len AND %7F
    x63de := PNR x64a0
    x649e := #x63de^.name[0]
    x63f4 := 0
    x640a^.b5 := 0
    IF segmode = TRUE THEN
      IF k
      CASE 4 THEN
        x640a^.b5 := s
        x63f4 := WORD s * 256
        x63fc := sects[s].b
      CASE 5 6 7 %0E THEN
        IF x64a0^.kind
        CASE %71 %6F %6E THEN x64a0 := p3794(x64a0^.vlo)
        FI
        IF k <> 7 THEN
          x640a^.b5 := BYTE x64a0^.vhi
          x63f4 := x64a0^.vhi * 256
        FI
        x63fc := x64a0^.vlo
      ELSE
        p47f0(9)
      FI
    ELSE
      IF k
      CASE 4 THEN x63fc := sects[s].b
      CASE 5 6 7 %0E THEN
        IF x64a0^.kind
        CASE %71 %6F %6E THEN x64a0 := p3794(x64a0^.vlo)
        FI
        x63fc := x64a0^.vlo
        IF k = 5 ORIF k = %0E THEN x63fc += sects[x64a0^.vhi].b FI
      ELSE
        p47f0(9)
      FI
    FI
    x640a^.w0 := p69f0(x63f4)
    x640a^.w2 := p69f0(x63fc)
    x640a^.b4 := p68fc(k)
    x6406 := 6
    x6404 := PB (WORD x640a + 6)
    IF x64a2 > 8 THEN
      x64a2 += 1
      x6406 += 1
      x6404^ := x64a2 OR %80
      x6404 := INC x6404
    FI
    x640c := x64a2 + 6
    DO
      IF x6406 MOD 14 = 0 THEN x6404 := PB (#x5a16[p5f70(14)]) FI
      x6404^ := x649e^
      x6404 := INC x6404
      x649e := INC x649e
      x6406 += 1
      IF x6406 = x640c THEN EXIT FI
    OD
    DO
      IF x6406 MOD 14 = 0 THEN EXIT FI
      x6404^ := 0
      x6404 := INC x6404
      x6406 += 1
    OD
    cnt := WORD x6406 / 14
  END p6a3a

  p6cf6 PROCEDURE
  ENTRY
    p65c6(0, %FF)
    x63f2 := PHDR (#x5a16[p5f70(%18)])
    x63f2^[6] := p69f0(x6408 * 14)
  END p6cf6

  p6d46 PROCEDURE
  LOCAL
    i WORD
    n WORD
    t WORD
    wp ^WORD
    a BYTE
  ENTRY
    i := 0
    wp := #wtab[0]
    DO
      IF i = %07F7 THEN EXIT FI
      IF hash[i] >= wp^ THEN
        x64a0 := p3794(hash[i])
        IF x64a0^.kind
        CASE %6E %6B %6F %71 THEN
          IF x64a0^.len AND %7F <> 0 THEN
            IF x64a0^.kind
            CASE %6F %71 THEN
              t := x64a0^.vlo
              x64a0 := p3794(x64a0^.vlo)
            CASE %6E THEN t := x64a0^.vlo
            ELSE
              t := hash[i]
            FI
            a := x64a0^.attr
            IF (8 OR %10 OR %80) AND a = 0 THEN
              IF uflag <> 0 ANDIF a AND %20 <> 0 THEN
                x64a0^.attr := a OR 8
                n := p6a3a(7, 0, hash[i])
                x64a0 := p3794(t)
                x64a0^.vlo := x6408
                x6408 := x6408 + n
              FI
            ELSE
              IF a AND %80 = 0 THEN
                IF a AND %10 <> 0 THEN
                  IF a AND 1 = 0 THEN
                    x6408 += p6a3a(5, 0, hash[i])
                  ELSE
                    x6408 += p6a3a(6, 0, hash[i])
                  FI
                ELSE
                  IF a AND 8 <> 0 THEN
                    n := p6a3a(7, 0, hash[i])
                    x64a0 := p3794(t)
                    x64a0^.vlo := x6408
                    x6408 := x6408 + n
                  FI
                FI
              FI
            FI
          FI
        FI
      FI
      i += 1
    OD
  END p6d46

  p6f6c PROCEDURE
  ENTRY
    p65c6(3, %FF)
    x64a3 := 0
    IF nsects > 0 THEN
      DO
        IF sects[x64a3].a <> %FFFF THEN x6408 += p6a3a(4, x64a3, sects[x64a3].a) FI
        x64a3 += 1
        IF x64a3 = nsects THEN EXIT FI
      OD
    FI
    p6d46
    p6cf6
  END p6f6c

  p6fdc PROCEDURE
  ENTRY
    x64a3 := 0
    DO
      IF x64a3 = nsects THEN EXIT FI
      x6402 := PSEG (#x5a16[p5f70(%10)])
      x6402^.b0 := 0
      x6402^.b1 := 0
      x6402^.b2 := 0
      x6402^.b3 := 0
      x6402^.w4 := 0
      x6402^.w6 := 0
      x6402^.w8 := 0
      x6402^.wa := 0
      x6402^.wc := 0
      x6402^.we := 0
      IF segmode = TRUE THEN
        x6402^.b0 := x64a3
        IF sects[x64a3].e
        CASE 0 THEN
          x6402^.w4 := p69f0(sects[x64a3].f)
          x6402^.wa := p69f0(1)
        CASE 1 THEN
          x6402^.w6 := p69f0(sects[x64a3].f)
          x6402^.wa := p69f0(2)
        CASE 2 THEN
          x6402^.w8 := p69f0(sects[x64a3].f)
          x6402^.wa := p69f0(4)
        FI
      ELSE
        x6402^.b0 := 0
        x6402^.w4 := p69f0(x63e8[1])
        x6402^.w6 := p69f0(x63ee[1])
        x6402^.w8 := p69f0(x63e2[1])
        x6402^.wa := p69f0(2 OR 4 OR 1)
        EXIT
      FI
      x64a3 += 1
    OD
  END p6fdc

  p71b2 PROCEDURE (n BYTE, s BYTE)
  ENTRY
    x64a4[0] := 0
    DO
      x64a4[1] := align(sects[s].f)
      sects[s].f := x64a4[1]
      IF sects[s].e
      CASE 0 THEN ladd(#x64a4, #x63e8, #x63e8)
      CASE 1 THEN ladd(#x64a4, #x63ee, #x63ee)
      CASE 2 THEN ladd(#x64a4, #x63e2, #x63e2)
      FI
      s += 1
      IF s = n THEN EXIT FI
    OD
    ladd(#x63e8, #x63ee, #x63f6)
  END p71b2

  p7264 PROCEDURE
  ENTRY
    x64a3 := 0
    DO
      IF segmode = TRUE THEN
        sects[x64a3].b := 0
      ELSE
        IF sects[x64a3].e
        CASE 0 THEN
          sects[x64a3].b := x63e6
          x63e6 += sects[x64a3].f
        CASE 1 THEN
          sects[x64a3].b := x63ec
          x63ec += sects[x64a3].f
        CASE 2 THEN
          sects[x64a3].b := x63ee[1] + x63e0
          x63e0 += sects[x64a3].f
        FI
      FI
      sects[x64a3].c := 0
      x64a3 += 1
      IF x64a3 = nsects THEN EXIT FI
    OD
  END p7264

  p735e PROCEDURE
  ENTRY
    x63f2 := PHDR (#x5a16[p5f70(%18)])
    IF segmode = TRUE THEN
      x63f2^[0] := p69f0(%E607)
      x63f2^[5] := p69f0(WORD nsects * 16)
    ELSE
      x63f2^[0] := p69f0(%E711)
      x63f2^[5] := p69f0(%10)
    FI
    x63f2^[1] := p69f0(x63f6[0])
    x63f2^[2] := p69f0(x63f6[1])
    x63f2^[3] := p69f0(x63e2[0])
    x63f2^[4] := p69f0(x63e2[1])
    x63f2^[7] := 0
    x63f2^[8] := 0
    x63f2^[9] := 0
    x63f2^[10] := 0
    x63f2^[11] := 0
  END p735e

  p7462 PROCEDURE
  ENTRY
    IF x57ed = TRUE THEN x5a16[p5f70(1)] := 0 FI
    p5efa(0)
  END p7462

  p749a PROCEDURE
  ENTRY
    IF segmode = TRUE THEN
      x64a8 := WORD (nsects * 16 + %18)
    ELSE
      x64a8 := 2 * 16 + %18
    FI
    x640e := 0
    DO
      IF x64a8 = 0 THEN EXIT FI
      p7462
      x64a8 -= 1
    OD
    x64a3 := 0
    x64a8 := 1
    x6498[0] := 0
    x6498[1] := 1
    DO
      IF x64a3 = 2 THEN EXIT FI
      x64a4[0] := 0
      x64a4[1] := 0
      DO
        IF x64a4[0] = x63f6[0] ANDIF x64a4[1] = x63f6[1] THEN EXIT FI
        p7462
        ladd(#x6498, #x64a4, #x64a4)
      OD
      x640e := TRUE
      x64a3 += 1
    OD
    x6498[1] := 0
    p6728(5, %FFFF)
    p65c6(0, %FFFF)
  END p749a

  p7572 PROCEDURE
  ENTRY
    p71b2(nsects, 0)
    IF OUTKIND <> 1 ANDIF OUTKIND <> 2 THEN p749a FI
    p735e
    p6fdc
    p7264
  END p7572

  p75ac PROCEDURE
  ENTRY
    x64a4[0] := 0
    DO
      x64a4[1], x640d := get(8, #x640f[0], %80)
      IF x640d = %80 ORIF x640d = %C9 THEN
        IF x64a4[1] > 0 THEN
          ladd(#x64a4, #x6492, #x6492)
          p7e86(6, #x640f[0], x64a4[1])
        FI
        IF x640d = %C9 THEN EXIT FI
      ELSE
        p47f0(6)
        EXIT
      FI
    OD
    IF UNIX = 0 ANDIF (x6492[0] <> x63f6[0] ORIF x6492[1] <> x63f6[1]) THEN p47f0(%0B) FI
  END p75ac

  p764e PROCEDURE
  ENTRY
    p6728(6, %FF)
    p65c6(4, %FF)
    p6728(5, %FF)
    p75ac
  END p764e
END aout2
