! enc2.p: /lib/as2 and /lib/asz2 0x47f0..0x5efa (PLZ/SYS), the fourth module of the overlay of pass 2, with its data
  0x6176..0x63de: the encoding of an instruction: its word built from bit fields (p487c, p48e8), the operands by
  their kind (p4ca2, p518c, p5258, p5398), the forms of optab (p5664), the code of a line (p5c16). !

enc2 MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC
  OPE RECORD [a WORD form cl BYTE]
  POPE ^OPE
  PAIR ARRAY [2 BYTE]
  F5 ARRAY [5 BYTE]

EXTERNAL
  shift PROCEDURE (WORD INTEGER) RETURNS (WORD)
  shiftr PROCEDURE (WORD INTEGER) RETURNS (WORD)
  p2e10 PROCEDURE (BYTE)
  p6128 PROCEDURE (BYTE BYTE BYTE)
  p7c8a PROCEDURE (BYTE BYTE)
  p7ce0 PROCEDURE (BYTE WORD)
  p6182 PROCEDURE (BYTE BYTE WORD)
  p7d30 PROCEDURE (BYTE WORD WORD)
  p631a PROCEDURE (BYTE BYTE WORD WORD)
  p63aa PROCEDURE (BYTE BYTE WORD)
  p61e8 PROCEDURE (BYTE WORD WORD)
  p8094 PROCEDURE (WORD) RETURNS (WORD)
  p806e PROCEDURE (PREC)
  segmode BYTE
  x5ad9 BYTE
  x5aef BYTE
  x5ef0 BYTE
  x5afa ARRAY [10 REC]
  x5b86 ARRAY [10 BYTE]
  x5b8c ARRAY [162 F5]
  x5ade WORD
  x5ef2 BYTE
  x5a96 BYTE
  optab ARRAY [1 OPE]
  opcls ARRAY [1 PAIR]
  clslen ARRAY [1 BYTE]
  p439e PROCEDURE (BYTE)

GLOBAL
  x6176 BYTE
  x6178 WORD
  x617a BYTE
  x617c PREC
  x617e BYTE
  x6180 POPE

GLOBAL
  p47f0 PROCEDURE (c BYTE)
  ENTRY
    IF c
    CASE 8 %54 %E2 %E3 %E4 THEN p2e10(c)
    ELSE
      p2e10(%FD)
    FI
  END p47f0

  p4828 PROCEDURE
  ENTRY
    x5ad9 := TRUE
    p2e10(%FF)
    x5aef := %0F
  END p4828

  p4848 PROCEDURE
  ENTRY
    x5ad9 := TRUE
    p2e10(%FE)
  END p4848

  p4862 PROCEDURE
  ENTRY
    x5ad9 := TRUE
    p2e10(%5C)
  END p4862

  p487c PROCEDURE (v WORD, n BYTE)
  ENTRY
    IF n - 1 > x5aef THEN
      p4828
    ELSE
      v := shift(v, INTEGER (x5aef - (n - 1)))
      x6178 := x6178 OR v
      x5aef := x5aef - n
    FI
    x6178 := p8094(x6178)
  END p487c

  p48e8 PROCEDURE (v WORD, k BYTE)
  ENTRY
    IF k
    CASE 1 THEN
      IF x5ef0 = TRUE THEN
        p6128(%32, 0, BYTE v)
        p7c8a(%32, BYTE v)
        RETURN
      FI
      v := v AND %FF
      IF x5aef = %0F THEN
        v := shift(v, 8)
      ELSE
        IF x5aef <> 7 THEN p4828 FI
      FI
      x6178 := x6178 OR v
      x5aef -= 8
    CASE 2 THEN
      v := shift(v AND %F, INTEGER (WORD x5aef - 3))
      IF x5aef
      CASE %0F %0B 7 3 THEN
      ELSE
        p4828
      FI
      x6178 := x6178 OR v
      x5aef -= 4
    FI
    x6178 := p8094(x6178)
  END p48e8

  p49e2 PROCEDURE (k BYTE)
  LOCAL
    v WORD
  ENTRY
    IF x5afa[k].kind
    CASE %32 %34 %36 THEN
    ELSE
      p4862
    FI
    v := x5afa[k].f4
    IF v AND %FFF0 <> 0 THEN
      x5ad9 := TRUE
      p2e10(%78)
      v := 0
    FI
    p48e8(v, 2)
  END p49e2

  p4a60 PROCEDURE (a WORD, m WORD)
  ENTRY
    IF a <> 0 ANDIF a XOR m <> 0 THEN
      x5ad9 := TRUE
      p2e10(%78)
    FI
  END p4a60

  p4aa0 PROCEDURE (q PREC)
  ENTRY
    p4a60(shiftr(q^.f4, 8), %FF)
  END p4aa0

  p4ad2 PROCEDURE (a BYTE, b BYTE, c BYTE, d BYTE) RETURNS (ok BYTE)
  ENTRY
    ok := TRUE
    IF d
    CASE %20 THEN
      IF (a <> %3D ORIF c = TRUE) ANDIF b <> %3A THEN
        p2e10(%5D)
        x5ad9 := TRUE
        p6128(%32, %FF, %FF)
        p7c8a(%32, %FF)
        ok := 0
      FI
    CASE %21 THEN
      IF a = %3C ANDIF c = TRUE ANDIF b <> %3A THEN
        p2e10(%5D)
        x5ad9 := TRUE
        p7ce0(%34, %FFFF)
        p6182(%34, %FF, %FFFF)
        ok := 0
      FI
    CASE %22 THEN
      IF (a <> %3C ANDIF a <> %38) ORIF c <> TRUE THEN
        p4862
        p7d30(%36, %FFFF, %FFFF)
        p631a(%36, 0, %FFFF, %FFFF)
        ok := 0
      FI
    CASE %25 THEN
      IF c <> TRUE THEN
        p4862
        p7d30(%36, %FFFF, %FFFF)
        p63aa(1, %FF, %FFFF)
      FI
    FI
  END p4ad2

  p4c1a PROCEDURE (q PREC, m BYTE)
  ENTRY
    x6176 := m OR %23
    IF q^.bc
    CASE %4A THEN x6176 := x6176 OR %40
    CASE %49 THEN x6176 := x6176 OR %10
    FI
    p61e8(x6176, q^.f8, q^.f4)
  END p4c1a

  p4ca2 PROCEDURE (k BYTE, cl BYTE)
  LOCAL
    a WORD
    v WORD
    s BYTE
  ENTRY
    x617c := #x5afa[k]
    IF p4ad2(x5b86[k], x617c^.kind, x617c^.bc, cl) <> 0 THEN
      v := x617c^.f4
      s := x617c^.b6
      IF x5b86[k]
      CASE %3B THEN
        IF x617c^.kind = %36 THEN
          p631a(%36, 0, x617c^.f2, v)
          p7d30(%36, x617c^.f2, v)
        ELSE
          p4862
        FI
      CASE %3C THEN
        a := WORD s * 256 OR %8000
        IF x617c^.kind
        CASE %23 THEN
          p4c1a(x617c, 0)
          IF cl
          CASE %20 THEN p7c8a(%23, BYTE x617c^.f8)
          CASE %21 THEN p7ce0(%23, x617c^.f8)
          CASE %22 %25 THEN
            p7ce0(%34, 0)
            p7ce0(%23, x617c^.f8)
          FI
        CASE %35 THEN
          IF x617c^.bc
          CASE %4A THEN
            p63aa(2, s, 0)
            p7ce0(%24, a)
          CASE %49 THEN
            p63aa(4, s, v)
            p7ce0(%35, v)
          ELSE
            p63aa(0, s, v)
            p7ce0(%24, a)
            p7ce0(%35, v)
          FI
        CASE %34 %38 THEN
          IF x617c^.bc
          CASE %4A THEN
            p63aa(3, s, 0)
            p7ce0(%24, a)
          CASE %49 THEN
            p63aa(5, 0, v)
            p7ce0(%34, v)
          CASE %FF THEN
            p63aa(1, s, v)
            p7ce0(%24, a)
            p7ce0(%34, v)
          ELSE
            p47f0(%11)
          FI
        CASE %36 THEN
          IF x617c^.bc <> TRUE THEN
            p4862
          ELSE
            p631a(%36, 0, a, v)
            p7ce0(%34, a)
            p7ce0(%34, v)
          FI
        CASE %3A THEN
          IF cl
          CASE %20 THEN
            p4a60(shiftr(v, 7), %1FF)
            IF x5ad9 <> 0 THEN p2e10(%5E) FI
            p48e8(v, 1)
          CASE %21 THEN
            p6182(%34, 0, v)
            p7ce0(%34, v)
          ELSE
            p4862
          FI
        FI
      CASE %3D THEN
        IF x617c^.kind
        CASE %23 THEN
          p4c1a(x617c, %80)
          p7ce0(%23, x617c^.f8)
        CASE %35 THEN
          IF x617c^.bc
          CASE %4A THEN
            p63aa(8, s, 0)
            p7c8a(%24, s)
          CASE %49 THEN
            p63aa(%0A, 0, v)
            p7c8a(%33, BYTE v)
          ELSE
            p63aa(6, s, v)
            p7c8a(%24, s)
            p7c8a(%33, BYTE v)
          FI
        CASE %34 %38 THEN
          IF x617c^.kind
          CASE %4A THEN
            p63aa(9, s, 0)
            p7c8a(%24, s)
          CASE %49 THEN
            p63aa(%0B, 0, v)
            p7c8a(%32, BYTE v)
          CASE %FF THEN
            p63aa(7, s, v)
            p7c8a(%24, s)
            p7c8a(%32, BYTE v)
          ELSE
            p47f0(%12)
          FI
        CASE %36 %66 THEN
          IF x617c^.bc <> TRUE THEN
            p4862
          ELSE
            p63aa(7, s, v)
            p7c8a(%32, s)
            p7c8a(%32, BYTE v)
          FI
        CASE %3A THEN p4862
        FI
      FI
    FI
  END p4ca2

  p518c PROCEDURE (k BYTE)
  ENTRY
    IF x5b86[k] <> %3B THEN
      IF segmode = TRUE THEN p4ca2(k, %20) ELSE p4862 FI
    ELSE
      x617c := #x5afa[k]
      IF x617c^.kind
      CASE %32 %34 %36 THEN
        p4aa0(x617c)
        p48e8(x617c^.f4, 1)
      CASE %3A THEN
        p4a60(shiftr(x617c^.f4, 7), %1FF)
        IF x5ad9 = TRUE THEN p2e10(%5E) FI
        p48e8(x617c^.f4, 1)
      ELSE
        p806e(x617c)
      FI
    FI
  END p518c

  p5258 PROCEDURE (k BYTE)
  ENTRY
    IF x5b86[k] <> %3B THEN
      IF segmode = TRUE THEN p4ca2(k, %21) ELSE p4862 FI
    ELSE
      x617c := #x5afa[k]
      IF x617c^.bc <> TRUE THEN
        p4862
      ELSE
        IF x617c^.kind
        CASE %3A %32 %36 THEN x617c^.kind := %34
        CASE %33 THEN x617c^.kind := %35
        FI
        IF x617c^.kind
        CASE %34 %35 THEN
          p6182(x617c^.kind, x617c^.b6, x617c^.f4)
          p7ce0(x617c^.kind, x617c^.f4)
        CASE %23 THEN
          p61e8(%23, x617c^.f8, x617c^.f4)
          p7ce0(%23, x617c^.f8)
        ELSE
          p4862
        FI
      FI
    FI
  END p5258

  p5398 PROCEDURE (k BYTE)
  LOCAL
    hi WORD
    lo WORD
    m BYTE
  ENTRY
    x617c := #x5afa[k]
    IF x5b86[k] <> %3B THEN
      IF segmode = TRUE THEN p4ca2(k, %22) ELSE p4862 FI
    ELSE
      IF x617c^.bc <> TRUE THEN
        p4862
      ELSE
        hi := 0
        lo := x617c^.f4
        m := %36
        IF x617c^.kind
        CASE %35 %33 THEN
          m := %37
          x617c^.kind := %37
        CASE %34 %32 THEN x617c^.kind := %36
        CASE %36 THEN hi := x617c^.f2
        CASE %23 THEN hi := x617c^.f8
        ELSE
          p4862
          x617c^.kind := %36
          hi := %FFFF
          lo := %FFFF
          x5ad9 := 0
        FI
        p631a(x617c^.kind, x617c^.b6, hi, lo)
        p7d30(m, hi, lo)
      FI
    FI
    IF x5ad9 = TRUE THEN
      x5ad9 := 0
      p631a(%36, 0, %FFFF, %FFFF)
      p7d30(m, %FFFF, %FFFF)
    FI
  END p5398

  p54f8 PROCEDURE
  LOCAL
    n BYTE
  ENTRY
    n := x617a - %23
    IF segmode = 0 THEN p5258(n) ELSE p4ca2(n, %25) FI
  END p54f8

  p552e PROCEDURE
  LOCAL
    v WORD
    nb BYTE
  ENTRY
    IF x617a = %3A THEN
      p487c(0, 2)
    ELSE
      IF x617a = %4B THEN
        p487c(x5afa[0].f4 AND 3, 2)
      ELSE
        IF x617a
        CASE %0D THEN
          v := 2
          nb := 2
        CASE %0E THEN
          v := 4
          nb := 2
        CASE %14 %15 THEN
          IF x617a = %15 THEN v := shiftr(x5afa[0].f4, 4) AND %F ELSE v := x5afa[0].f4 AND %F FI
          nb := 2
        CASE %43 THEN
          v := %8E
          nb := 1
        CASE %44 THEN
          v := %8F
          nb := 1
        CASE %45 THEN
          v := %0F
          nb := 1
        CASE %46 THEN
          v := %4F
          nb := 1
        CASE %47 THEN
          v := 4
          nb := 2
        CASE %48 THEN
          v := 8
          nb := 2
        CASE %49 THEN
          v := 0
          nb := 2
        CASE %4A THEN
          v := %0C
          nb := 2
        ELSE
          p4828
          RETURN
        FI
        p48e8(v, nb)
      FI
    FI
  END p552e

  p5664 PROCEDURE
  LOCAL
    lim WORD
    a WORD
    b WORD
  ENTRY
    IF x617a
    CASE %0F %10 %11 %12 %13 THEN p49e2(x617a - 15)
    CASE %42 THEN
      x617a := x617a - %42 + 1
      IF x5afa[x617a].f4 AND %FF > 7 THEN
        x5ad9 := TRUE
        p2e10(%5D)
      FI
      p49e2(x617a)
    CASE %40 %41 THEN
      x617a := x617a - %40 + 1
      IF x5afa[x617a].f4 > 7 THEN
        x5ad9 := TRUE
        p2e10(%5D)
      FI
      p49e2(x617a)
    CASE %16 %17 %18 THEN
      x617a := x617a - (%16 - 1)
      x5afa[x617a].f4 -= 1
      p49e2(x617a)
    CASE %19 %1A THEN
      x617a := x617a - (%19 - 2)
      x5afa[x617a].f4 := x5afa[x617a].f4 * 5
      x5afa[x617a].f4 -= 1
      p49e2(x617a)
    CASE %0A THEN p48e8(0, 2)
    CASE %0B THEN p48e8(15, 2)
    CASE %0C THEN p48e8(14, 2)
    CASE %1B THEN p48e8(0, 1)
    CASE %1C THEN p48e8(%FF, 1)
    CASE %1D %1E %1F THEN
      x617a := x617a - %1D
      p518c(x617a)
    CASE %20 %21 %22 THEN
      IF x5aef <> %0F THEN p4828 FI
      x617a := x617a - %20
      p5258(x617a)
    CASE %23 %24 %25 THEN p54f8
    CASE %27 %28 THEN
      x617a := x617a - %26
      p5398(x617a)
    CASE %38 THEN p487c(0, 1)
    CASE %39 THEN p487c(1, 1)
    CASE %3F THEN
      p6182(%34, 0, 1)
      p7ce0(%34, 1)
    ELSE
      a := x5afa[0].f4
      b := x5afa[1].f4
      IF x617a
      CASE %29 THEN
        p4a60(shiftr(a, 11), %1F)
        IF x5ad9 = TRUE THEN p2e10(%5E) FI
        p48e8(shiftr(a, 8), 2)
        p48e8(a, 1)
      CASE %2A THEN p487c(NOT a AND 3, 2)
      CASE %2B THEN p487c(a AND 7, 3)
      CASE %2C THEN p487c(a AND %1FF, 9)
      CASE %2D THEN p487c(b AND 7, 3)
      CASE %2E %2F %30 %35 %36 %37 THEN
        IF x617a
        CASE %2E %35 THEN lim := 8
        CASE %2F %36 THEN lim := %10
        CASE %30 %37 THEN lim := %20
        FI
        IF b < 0 ORIF b > lim THEN
          x5ad9 := TRUE
          p2e10(%5D)
        FI
        IF x617a >= %35 THEN b := - b FI
        p6182(%34, 0, b)
        p7ce0(%34, b)
      CASE %34 THEN p487c(- b AND 7, 3)
      CASE %31 THEN
        IF b AND %FF80 <> 0 THEN
          x5ad9 := TRUE
          p2e10(%5E)
        FI
        p487c(b AND %7F, 7)
      CASE %32 THEN p487c(b AND %7FFF, %0F)
      CASE %33 THEN
        b -= 1
        IF b AND %FFFE <> 0 THEN
          x5ad9 := TRUE
          p2e10(%5D)
        FI
        p487c(b, 1)
      CASE %3B THEN p487c(a OR b, 4)
      CASE %3C THEN p487c(a OR b OR x5afa[2].f4, 4)
      CASE %3D THEN p487c(a OR b OR x5afa[2].f4 OR x5afa[3].f4, 4)
      CASE %3E THEN p487c(NOT (a OR b) AND 3, 2)
      ELSE
        p552e
      FI
    FI
  END p5664

  p5a9e PROCEDURE
  LOCAL
    opw WORD
    sh INTEGER
    f BYTE
  ENTRY
    x617e := 0
    x6178 := 0
    opw := x6180^.a
    f := x6180^.cl
    DO
      x617a := x5b8c[f][x617e]
      IF x617a
      CASE 0 THEN EXIT
      CASE %FF THEN
        f += 1
        x617e := %FF
      CASE 9 THEN
        IF x5aef <> %0F THEN p4828 FI
        x5aef := %FF
        x6178 := p8094(opw)
      CASE 1 THEN p48e8(shiftr(opw, 8), 1)
      CASE 2 3 THEN
        IF x617a = 2 THEN sh := %0C ELSE sh := 4 FI
        p48e8(shiftr(opw, sh), 2)
      CASE 4 THEN p48e8(opw, 2)
      CASE 5 THEN p487c(shiftr(opw, 7) AND 1, 1)
      CASE 6 THEN p487c(shiftr(opw, 3) AND 1, 1)
      CASE 7 THEN p487c(shiftr(opw, 6) AND 3, 2)
      CASE 8 THEN p487c(shiftr(opw, 9) AND %7F, 7)
      ELSE
        p5664
      FI
      x617e += 1
      IF x617e = 5 THEN EXIT FI
    OD
  END p5a9e

  p5c16 PROCEDURE (ix WORD)
  LOCAL
    v INTEGER
    base INTEGER
    j BYTE
    fm BYTE
  ENTRY
    IF ix = 0 THEN
      p631a(%36, 0, %FFFF, %FFFF)
      p7ce0(%34, %FFFF)
      p7ce0(%34, %FFFF)
      RETURN
    FI
    x6180 := #optab[ix]
    x617e := 0
    j := 0
    x5ad9 := 0
    fm := x6180^.form
    DO
      IF opcls[fm][j]
      CASE %12 THEN EXIT
      CASE %1C THEN
        p439e(x617e)
        EXIT
      CASE %FF THEN
        fm += 1
        j := %FF
        x617e -= 1
      CASE 6 %0C %0D THEN
        p439e(x617e)
        x617e += 1
        p439e(x617e)
      CASE 9 %0A %0B THEN
        p439e(x617e)
        IF x5afa[x617e].kind
        CASE %32 %34 %36 THEN
          IF x5ef2 = 'R' THEN
            x5ad9 := TRUE
            p2e10(%5E)
          FI
        CASE %33 %35 THEN
          IF x5ef2 = 'A' THEN
            x5ad9 := TRUE
            p2e10(%5E)
          FI
        CASE %23 THEN
          x5ad9 := TRUE
          p2e10(%5E)
        FI
        IF x5afa[x617e].b6 <> x5a96 ANDIF x5afa[x617e].b6 <> TRUE THEN
          x5ad9 := TRUE
          p2e10(%5E)
        FI
        v := INTEGER x5afa[x617e].f4
        base := INTEGER (WORD clslen[x6180^.cl] + x5ade)
        IF opcls[fm][j]
        CASE 9 THEN v := (v - base) / 2
        CASE %0B THEN v := (base - v) / 2
        CASE %0A THEN v := v - base
        FI
        x5afa[x617e].f4 := WORD v
        x5afa[x617e].kind := %3A
      CASE %11 THEN
        p439e(x617e)
        x5afa[x617e].f4 := shiftr(x5afa[x617e].f4, 4)
        IF x5afa[x617e].f4 = 0 THEN p4862 FI
      CASE 8 THEN
        p439e(x617e)
        x5afa[x617e].f4 := x5afa[x617e].f4 AND %F
        IF x5afa[x617e].f4 = 0 THEN p4862 FI
      ELSE
        p439e(x617e)
      FI
      x617e += 1
      j += 1
      IF j = 2 THEN EXIT FI
      IF x617e >= 5 THEN
        x5ad9 := TRUE
        p2e10(%FF)
        EXIT
      FI
    OD
    p5a9e
  END p5c16
END enc2
