! opnd2.p: /lib/as2 and /lib/asz2 0x373c..0x47f0 (PLZ/SYS), the third module of the overlay of pass 2, with its data
  0x5f76..0x6176: the operands of an instruction read from the intermediate file (p3b14, p439e) and the expressions
  pass 1 left open, computed on a stack of longs (p3f5a, p3dc8, p4056, p419e). !

opnd2 MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC
  LW ARRAY [2 WORD]
  PLW ^LW

EXTERNAL
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  tsize PROCEDURE (WORD BYTE) RETURNS (WORD)
  shiftr PROCEDURE (WORD INTEGER) RETURNS (WORD)
  ladd PROCEDURE (PLW PLW PLW)
  lsub PROCEDURE (PLW PLW PLW)
  lmul PROCEDURE (PLW PLW PLW)
  ldiv PROCEDURE (PLW PLW PLW)
  lmod PROCEDURE (PLW PLW PLW)
  land PROCEDURE (PLW PLW PLW)
  lor PROCEDURE (PLW PLW PLW)
  lxor PROCEDURE (PLW PLW PLW)
  lshr PROCEDURE (PLW PLW PLW)
  lshl PROCEDURE (PLW PLW PLW)
  lneg PROCEDURE (PLW PLW)
  lnot PROCEDURE (PLW PLW)
  leq PROCEDURE (PLW PLW) RETURNS (BYTE)
  lne PROCEDURE (PLW PLW) RETURNS (BYTE)
  lgt PROCEDURE (PLW PLW) RETURNS (BYTE)
  llt PROCEDURE (PLW PLW) RETURNS (BYTE)
  lge PROCEDURE (PLW PLW) RETURNS (BYTE)
  lle PROCEDURE (PLW PLW) RETURNS (BYTE)
  p2e10 PROCEDURE (BYTE)
  p3722 PROCEDURE
  p7fc2 PROCEDURE RETURNS (BYTE)
  p800e PROCEDURE RETURNS (WORD)
  symp PSYM
  segmode BYTE
  sects ARRAY [15 SECT]
  x5a96 BYTE
  x5ad9 BYTE
  x5adc BYTE
  x5af0 BYTE
  x5afa ARRAY [10 REC]
  x5b86 ARRAY [10 BYTE]

GLOBAL
  x5f76 LW
  x5f7a BYTE
  x5f7c WORD
  x5f7e REC
  x5f8c PREC
  x5f8e PLW
  x5f90 PLW
  x5f92 BYTE
  x5f93 ARRAY [11 BYTE]
  x5f9e ARRAY [10 LW]
  x5fc6 BYTE
  x5fc7 ARRAY [11 BYTE]
  x5fd2 WORD

GLOBAL
  p373c PROCEDURE (n WORD) RETURNS (p PSYM)
  ENTRY
    p := symaddr(n)
    IF p^.kind
    CASE %6E %6D %6F %71 THEN p := p373c(p^.vlo)
    FI
  END p373c

  p3794 PROCEDURE (n WORD) RETURNS (p PSYM)
  ENTRY
    p := symaddr(n)
    IF p^.kind
    CASE %6D THEN p := p373c(p^.vlo)
    FI
  END p3794

  p37ec PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF symp^.attr AND 8 <> 0 THEN r := TRUE FI
  END p37ec

  p3828 PROCEDURE (q PREC) RETURNS (k BYTE, s BYTE, m BYTE)
  ENTRY
    s := TRUE
    k := %36
    m := %3B
    q^.f4 := symp^.vlo
    q^.f2 := 0
    IF symp^.kind = %66 THEN
      q^.f2 := symp^.vhi
    ELSE
      IF symp^.kind = %69 THEN
        symp := p373c(symp^.vhi)
        q^.f4 := symp^.vlo
      ELSE
        IF symp^.attr AND 4 <> 0 THEN
          IF symp^.attr AND 1 <> 0 THEN
            IF segmode = TRUE THEN k := %38 ELSE k := %34 FI
          ELSE
            k := %35
          FI
          s := BYTE symp^.vhi
          IF segmode = TRUE THEN m := %3C FI
        ELSE
          x5ad9 := TRUE
          p2e10(%32)
          k := %34
          symp^.vlo := 0
        FI
      FI
    FI
  END p3828

  p3940 PROCEDURE (stop BYTE)
  LOCAL
    unused WORD
  ENTRY
    x5af0 := 0
    x5f92 := p7fc2
    DO
      IF x5f92 = stop THEN EXIT FI
      IF x5f92
      CASE %30 %10 %21 %28 %29 %45 %23 THEN x5f7c := p800e
      CASE %20 %40 %42 THEN x5f7a := p7fc2
      CASE %41 THEN
        x5af0 := p7fc2
        x5f92 := p7fc2
      CASE %22 THEN
        x5f7c := p800e
        x5f7c := p800e
      CASE %03 THEN
        x5adc := TRUE
        EXIT
      CASE %0F THEN x5f7a := p7fc2
      CASE %25 THEN
        x5f7a := p7fc2
        x5f7c := p800e
      FI
      IF x5af0 > 0 THEN
        x5af0 -= 1
      ELSE
        x5f92 := p7fc2
      FI
    OD
  END p3940

  p39f0 PROCEDURE (q PREC) RETURNS (r BYTE)
  LOCAL
    n WORD
  ENTRY
    n := p800e
    symp := p373c(n)
    IF p37ec = TRUE THEN
      q^.kind := %23
      q^.f4 := symp^.vlo
      IF segmode = TRUE THEN r := %3C ELSE r := %3B FI
    ELSE
      q^.kind, q^.b6, r := p3828(q)
    FI
  END p39f0

  p3a78 PROCEDURE (q PREC)
  ENTRY
    q^.f8 := 0
    q^.fa := 0
    q^.b6 := %FF
    q^.bc := %FF
    q^.f2 := 0
    q^.f4 := 0
  END p3a78

  p3ad2 PROCEDURE (q PREC)
  ENTRY
    q^.kind := %36
    q^.f2 := p800e
    q^.f4 := p800e
  END p3ad2

  p3b14 PROCEDURE (code BYTE, q PREC) RETURNS (r BYTE)
  LOCAL
    b BYTE
    unused WORD
  ENTRY
    r := %3B
    q^.bc := %FF
    IF code
    CASE %20 THEN
      q^.kind := %32
      q^.f4 := WORD p7fc2
    CASE %21 THEN
      q^.kind := %34
      q^.f4 := p800e
    CASE %22 THEN p3ad2(q)
    CASE %25 THEN
      q^.b6 := p7fc2
      q^.f4 := p800e
      q^.kind := %36
      r := %3C
    CASE %23 THEN r := p39f0(q)
    CASE %11 THEN
      q^.kind := %30
      q^.f4 := p800e
    CASE %10 THEN
      q^.kind := %31
      q^.f4 := p800e
    CASE %29 THEN
      q^.kind := %30
      q^.f4 := p800e + sects[x5a96].i
    CASE %28 THEN
      q^.kind := %31
      q^.f4 := p800e + sects[x5a96].i
    CASE %42 THEN
      b := p7fc2
      code := p7fc2
      r := p3b14(code, q)
      q^.kind += 1
      q^.b6 := b
    CASE %45 THEN
      x5f76[1] := p800e
      x5f76[0] := 0
      x5f8e := #x5f76
      code := p7fc2
      r := p3b14(code, q)
      IF q^.kind
      CASE %32 %34 %33 %35 %36 %38 THEN
        ladd(PLW (#q^.f2), x5f8e, x5f8e)
        q^.f2 := x5f76[0]
        q^.f4 := x5f76[1]
      CASE %23 THEN q^.f8 := x5f76[1]
      ELSE
        ladd(PLW (#q^.f2), x5f8e, x5f8e)
        q^.f8 := x5f76[1]
      FI
    CASE %48 THEN
      code := p7fc2
      r := p3b14(code, q)
      r := %3D
    FI
  END p3b14

  p3d6e PROCEDURE (q PLW)
  ENTRY
    q^[0] := 0
    q^[1] := 0
  END p3d6e

  p3d9a PROCEDURE (q PLW)
  ENTRY
    q^[0] := %FF
    q^[1] := %FF
  END p3d9a

  p3dc8 PROCEDURE (i BYTE)
  LOCAL
    a PLW
    b PLW
  ENTRY
    a := #x5f9e[i]
    b := #x5f9e[x5fc6]
    IF x5f92
    CASE %A5 THEN land(a, b, a)
    CASE %A4 THEN lor(a, b, a)
    CASE %AB THEN lxor(a, b, a)
    CASE %CF THEN lshr(a, b, a)
    CASE %CE THEN lshl(a, b, a)
    CASE %90 THEN IF leq(a, b) = 0 THEN p3d6e(a) ELSE p3d9a(a) FI
    CASE %98 THEN IF lne(a, b) = 0 THEN p3d6e(a) ELSE p3d9a(a) FI
    CASE %93 THEN IF lgt(a, b) = 0 THEN p3d6e(a) ELSE p3d9a(a) FI
    CASE %92 THEN IF llt(a, b) = 0 THEN p3d6e(a) ELSE p3d9a(a) FI
    CASE %9A THEN IF lge(a, b) = 0 THEN p3d6e(a) ELSE p3d9a(a) FI
    CASE %99 THEN IF lle(a, b) = 0 THEN p3d6e(a) ELSE p3d9a(a) FI
    FI
  END p3dc8

  p3f5a PROCEDURE (i BYTE)
  LOCAL
    a PLW
    b PLW
  ENTRY
    a := #x5f9e[i]
    b := #x5f9e[x5fc6]
    IF x5f92
    CASE %85 THEN ladd(a, b, a)
    CASE %86 THEN lsub(a, b, a)
    CASE %87 THEN lmul(a, b, a)
    CASE %88 THEN ldiv(a, b, a)
    CASE %A9 THEN lmod(a, b, a)
    ELSE
      p3dc8(i)
    FI
    x5fc7[i] := %36
    IF x5f93[i] = TRUE THEN
      IF x5f93[x5fc6] <> TRUE THEN x5f93[i] := x5f93[x5fc6] FI
    ELSE
      IF x5f93[x5fc6] <> TRUE THEN x5f93[i] := TRUE FI
    FI
  END p3f5a

  p4056 PROCEDURE (i BYTE)
  ENTRY
    IF x5fc7[x5fc6]
    CASE %32 %34 %36 THEN p3f5a(i)
    CASE %33 %35 %37 THEN
      IF x5f92 = %85 THEN
        x5f8e := #x5f9e[i]
        ladd(x5f8e, #x5f9e[x5fc6], x5f8e)
        x5fc7[i] := %35
        x5f93[i] := x5f93[x5fc6]
      ELSE
        p3722
      FI
    CASE %23 THEN
      IF x5f92 = %85 THEN
        x5f76[0] := 0
        x5f76[1] := x5fd2
        x5f8e := #x5f76
        x5f90 := #x5f9e[i]
        ladd(x5f8e, x5f90, x5f8e)
        x5fd2 := x5f76[1]
        x5fc7[i] := %23
        x5f93[i] := x5f93[x5fc6]
        x5f9e[i][0] := x5f9e[x5fc6][0]
        x5f9e[i][1] := x5f9e[x5fc6][1]
      ELSE
        p3722
      FI
    FI
  END p4056

  p419e PROCEDURE (i BYTE, j BYTE)
  ENTRY
    IF x5fc6 < 1 THEN
      p3722
      RETURN
    FI
    IF x5fc7[i]
    CASE %32 %34 %36 THEN p4056(i)
    CASE %33 %35 %37 %38 THEN
      x5f8e := #x5f9e[i]
      x5f90 := #x5f9e[x5fc6]
      IF x5fc7[x5fc6]
      CASE %32 %34 %36 THEN
        IF x5f92
        CASE %85 THEN ladd(x5f8e, x5f90, x5f8e)
        CASE %86 THEN lsub(x5f8e, x5f90, x5f8e)
        ELSE
          p3722
        FI
      ELSE
        IF x5f92 = %86 THEN
          IF x5fc7[x5fc6]
          CASE %33 %35 %37 %38 THEN
            lsub(x5f8e, x5f90, x5f8e)
            x5b86[j] := %3B
            x5fc7[i] := %36
            x5f93[i] := TRUE
          FI
        ELSE
          p3722
        FI
      FI
    CASE %23 THEN
      x5f76[0] := 0
      x5f76[1] := x5fd2
      x5f8e := #x5f76
      x5f90 := #x5f9e[x5fc6]
      IF x5fc7[x5fc6]
      CASE %32 %34 %36 THEN
        IF x5f92
        CASE %85 THEN
          ladd(x5f8e, x5f90, x5f8e)
          x5fd2 := x5f76[1]
          x5fc7[i] := %23
        CASE %86 THEN
          lsub(x5f8e, x5f90, x5f8e)
          x5fd2 := x5f76[1]
          x5fc7[i] := %23
        ELSE
          p3722
        FI
      ELSE
        p3722
      FI
    FI
    x5fc6 -= 1
  END p419e

  p439e PROCEDURE (k BYTE)
  LOCAL
    j BYTE
    op BYTE
    r BYTE
    p PSYM
  ENTRY
    x5b86[k] := %3B
    p3a78(#x5afa[k])
    x5f92 := p7fc2
    IF x5f92
    CASE %17 THEN
      x5fc6 := %FF
      x5fd2 := 0
      DO
        x5f92 := p7fc2
        j := x5fc6 - 1
        x5f8c := #x5afa[k]
        IF x5f92
        CASE %18 THEN
          IF x5fc6 > 0 THEN
            p3722
            x5f8c^.f4 := 0
            x5f8c^.f2 := 0
            x5f8c^.kind := %34
          ELSE
            x5f8c^.f2 := x5f9e[0][0]
            x5f8c^.f4 := x5f9e[0][1]
            x5f8c^.kind := x5fc7[0]
            IF x5fc7[0] = %23 THEN x5f8c^.f8 := x5fd2 FI
            x5f8c^.b6 := x5f93[0]
          FI
          RETURN
        CASE %85 %86 %87 %88 %A9 %A5 %A4 %AB %CE %CF %90 %98 %93 %92 %9A %99 THEN
          p419e(j, k)
          IF x5ad9 = TRUE THEN EXIT FI
        CASE %CB THEN
          IF x5fc7[x5fc6]
          CASE %32 %34 %36 THEN
            x5f8e := #x5f9e[x5fc6]
            lneg(x5f8e, x5f8e)
            x5fc7[x5fc6] := %36
          ELSE
            p3722
            EXIT
          FI
        CASE %AA THEN
          x5f8e := #x5f9e[x5fc6]
          IF x5fc7[x5fc6]
          CASE %32 %34 %36 THEN
            lnot(x5f8e, x5f8e)
            x5fc7[x5fc6] := %36
          ELSE
            p3722
            EXIT
          FI
        CASE %CA THEN
          p := symaddr(x5f9e[x5fc6][1])
          IF p^.kind
          CASE %6F %71 THEN x5f9e[x5fc6][1] := tsize(p^.vhi, 0)
          CASE %78 THEN x5f9e[x5fc6][1] := tsize(p^.vlo, 0)
          ELSE
            x5ad9 := TRUE
            p2e10(%65)
          FI
        ELSE
          x5fc6 += 1
          IF x5fc6 < 10 THEN
            p3a78(#x5f7e)
            r := p3b14(x5f92, #x5f7e)
            x5f9e[x5fc6][0] := x5f7e.f2
            x5f9e[x5fc6][1] := x5f7e.f4
            x5fc7[x5fc6] := x5f7e.kind
            IF x5f7e.kind = %23 THEN x5fd2 := x5f7e.f8 FI
            x5f93[x5fc6] := x5f7e.b6
            IF x5b86[k] < r THEN x5b86[k] := r FI
          ELSE
            p3722
            EXIT
          FI
        FI
      OD
      p3940(%18)
      x5f8c^.f2 := 0
      x5f8c^.f4 := 0
      x5f8c^.kind := %36
      x5f8c^.b6 := %FF
    CASE %D8 %D9 THEN
      op := x5f92
      p439e(k)
      IF op = %D8 THEN x5afa[k].bc := %4A ELSE x5afa[k].bc := %49 FI
    CASE %D3 %D4 THEN
      op := x5f92
      p439e(k)
      IF x5afa[k].kind = %34 ORIF x5afa[k].kind = %36 THEN
        IF op = %D3 THEN x5afa[k].f4 := shiftr(x5afa[k].f4, 8) FI
        x5afa[k].f4 := x5afa[k].f4 AND %FF
        x5afa[k].kind := %32
        x5afa[k].b6 := 1
      ELSE
        IF op = %D3 THEN x5afa[k].bc := %47 ELSE x5afa[k].bc := %46 FI
      FI
    ELSE
      x5b86[k] := p3b14(x5f92, #x5afa[k])
    FI
  END p439e
END opnd2
