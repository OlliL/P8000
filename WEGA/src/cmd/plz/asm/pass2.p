! pass2.p: /lib/as2 and /lib/asz2 0x2c6a..0x373c (PLZ/SYS), the first module of the overlay of pass 2, with the
  global data of pass 2 0x59f4..0x5f76: pass2 (the order of pass 2, the summary of the errors), ovend2 (the rest of
  the object buffer), the main loop over the records of the intermediate file, the error lines of the listing. !

pass2 MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  REC RECORD [kind b1 BYTE f2 f4 WORD b6 b7 BYTE f8 fa WORD bc bd BYTE]
  PREC ^REC

EXTERNAL
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  putdec3 PROCEDURE (WORD ^BYTE)
  quit PROCEDURE (WORD)
  closeall PROCEDURE
  zero PROCEDURE RETURNS (WORD)
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE INTEGER)
  puthex PROCEDURE (BYTE WORD)
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  p7682 PROCEDURE
  p80f6 PROCEDURE
  p7932 PROCEDURE
  p684a PROCEDURE (BYTE WORD)
  p7b24 PROCEDURE
  p5c16 PROCEDURE (WORD)
  p7886 PROCEDURE (WORD)
  p7b7a PROCEDURE
  p7fc2 PROCEDURE RETURNS (BYTE)
  p800e PROCEDURE RETURNS (WORD)
  p3a78 PROCEDURE (PREC)
  p3b14 PROCEDURE (BYTE PREC) RETURNS (BYTE)
  p8044 PROCEDURE
  p7c8a PROCEDURE (BYTE BYTE)
  p6128 PROCEDURE (BYTE BYTE BYTE)
  p7ce0 PROCEDURE (BYTE WORD)
  p6182 PROCEDURE (BYTE BYTE WORD)
  p7d30 PROCEDURE (BYTE WORD WORD)
  p631a PROCEDURE (BYTE BYTE WORD WORD)
  p797c PROCEDURE (WORD)
  p764e PROCEDURE
  p7da4 PROCEDURE
  p373c PROCEDURE (WORD) RETURNS (PREC)
  p6834 PROCEDURE (BYTE)
  p68ce PROCEDURE
  p439e PROCEDURE (BYTE)
  p518c PROCEDURE (BYTE)
  p5258 PROCEDURE (BYTE)
  p5398 PROCEDURE (BYTE)
  p64ac PROCEDURE (BYTE)
  p7718 PROCEDURE (BYTE)
  p7572 PROCEDURE
  p6f6c PROCEDURE
  p7fa6 PROCEDURE
  p77e6 PROCEDURE (WORD BYTE)
  p77bc PROCEDURE (WORD)
  init2 PROCEDURE
  p362c PROCEDURE RETURNS (WORD)
  header ARRAY [48 BYTE]
  x46ec WORD
  lbufn WORD
  lflag BYTE
  jlongsz ARRAY [4 BYTE]
  zflag WORD
  aflag BYTE
  pflag BYTE
  rc BYTE
  cnt WORD
  sects ARRAY [15 SECT]
  jshortsz ARRAY [4 BYTE]
  vflag BYTE

GLOBAL
  ovbase2 WORD := %8E38
  x59f6 ARRAY [* BYTE] := 'Assembly complete%R'
  x5a08 ARRAY [* BYTE] := '%R'
  x5a09 ARRAY [* BYTE] := '   0 error'
  x5a13 ARRAY [* BYTE] := 's%R%00'
  x5a16 ARRAY [128 BYTE]
  x5a96 BYTE := 1
  x5a97 BYTE := 1
  x5a98 WORD
  x5a9a WORD
  x5a9c ARRAY [20 BYTE]
  x5ab0 ARRAY [20 WORD]
  x5ad8 BYTE
  x5ad9 BYTE
  x5ada BYTE
  x5adb BYTE
  x5adc BYTE
  x5add BYTE
  x5ade WORD
  x5ae0 ARRAY [4 BYTE] := [%FF 0 0 %4F]
  x5ae4 BYTE
  x5ae5 BYTE
  x5ae6 WORD
  x5ae8 BYTE
  x5ae9 BYTE
  x5aea BYTE := TRUE
  x5aeb BYTE
  x5aec WORD := 1
  x5aee BYTE := %13
  x5aef BYTE := %0F
  x5af0 BYTE := 1
  x5af1 BYTE
  x5af2 BYTE := TRUE
  x5af3 BYTE
  x5af4 BYTE
  x5af5 BYTE
  x5af6 BYTE
  x5af7 BYTE
  x5af8 BYTE
  x5af9 BYTE
  x5afa ARRAY [10 REC]
  x5b86 ARRAY [6 BYTE]
  x5b8c ARRAY [812 BYTE] := [0 0 0 0 0 1 %10 %0F 0 0 1 %0A %0F %24 0 1 %11 %0F %24 0 1 %0A %0F %21 0 1 %0A %0F %1E %1E 1 %0A %0F %27 0 1 %0F
    %10 0 0 1 %0A %10 %23 0 1 %10 %11 %23 0 1 %0F %40 0 0 1 %0A %40 %23 0 1 %10 %41 %23 0 1 %0F %16 0 0 1 %0A %16
    %23 0 1 %10 %17 %23 0 1 %0F 3 0 0 1 %3B 3 0 0 1 %3C 3 0 0 1 %3D 3 0 0 1 %0A 3 %23 0 1 %10 3 %23 0 1 %0F 3 %21 0
    1 %0F 3 %1E %1E 1 %0F 3 %27 0 1 %0A 3 %23 %21 1 %0A 3 %23 %FF %1E %1E 0 0 0 1 %0A 3 %23 %27 1 %10 3 %23 %22 1
    %10 3 %23 %FF %1F %1F 0 0 0 1 %10 3 %23 %28 2 %0F %1E 0 0 2 %29 0 0 0 2 %0F 5 %31 0 1 %1D 0 0 0 1 %10 3 %0A %FF
    %0F %0A %17 0 0 1 %0A 3 %0A %FF %0F %0A %17 %24 0 1 %11 3 %0A %FF %0F %0A %18 %24 0 1 %0F 3 %0A %FF %10 %0A %17
    0 0 1 %0A 3 %0A %FF %10 %0A %17 %23 0 1 %10 3 %0A %FF %11 %0A %18 %23 0 1 %0F 3 %0A %FF %10 %1B 0 0 0 1 %0F 3
    %3F 0 1 %0F 3 %2E 0 1 %0F 3 %2F 0 1 %0F 3 %30 0 1 %0F 3 %1C %1C 1 %0F 3 %35 0 1 %0F 3 %36 0 1 %0F 3 %37 0 1 %0A
    %10 %0A %FF %0F %1B 0 0 0 1 %0A %42 %0A %FF %0F %1B 0 0 0 1 %0A %0F %21 0 1 %10 %0F %22 0 1 %0A %10 %20 0 1 %0F
    %11 %21 0 1 %10 %0F %0A %FF %11 %1B 0 0 0 1 %0F %11 %0A %FF %10 %1B 0 0 0 1 %0A %0F 0 0 9 0 0 0 0 1 %0A %38 5
    %2A 1 %0A %38 5 %3E 1 %10 3 %0A %FF %11 %0F %12 0 0 1 %0F 3 %0A %FF %11 %10 %0A 0 0 1 %10 3 %0A %FF %11 %0F 4 0
    0 1 %0F 3 %21 0 1 %10 3 %20 0 1 %11 %10 %23 0 1 %0F %11 %24 0 1 %0F %0A %24 0 1 %0F 7 %33 %38 1 %0F 7 %38 %38 1
    %0F 5 %2D 0 1 %10 5 %2B 0 1 %10 3 0 0 1 %0A 3 0 0 1 %0F 3 %0A %FF %11 %10 %0C 0 0 %43 %10 %47 7 %FF %4B %11 2
    %0A 0 %43 %0F %47 7 %FF %3A %10 2 %0A 0 %44 %10 %48 7 %FF %4B %11 2 %12 0 %44 %0F %48 7 %FF %3A %10 2 %11 0 %44
    %0F %48 7 %FF %3A %10 2 %19 0 %45 %11 %47 7 %FF %4B %10 2 %12 0 %45 %10 %47 7 %FF %3A %0F 2 %11 0 %45 %10 %47 7
    %FF %3A %0F 2 %19 0 %46 %0A %47 7 %FF %4B %10 2 %12 %FF %25 0 0 0 0 %46 %0A %47 7 %FF %3A %0F 2 %11 %FF %24 0 0
    0 0 %46 %0A %47 7 %FF %3A %0F 2 %19 %FF %24 0 0 0 0 %46 %12 %47 7 %FF %4B %10 2 %13 %FF %25 0 0 0 0 %46 %11 %47
    7 %FF %3A %0F 2 %12 %FF %24 0 0 0 0 %46 %11 %47 7 %FF %3A %0F 2 %1A %FF %24 0 0 0 0 %44 %10 %49 7 %FF %3A %0F 2
    %11 0 %44 %10 %49 7 %FF %3A %0F 2 %19 0 %45 %0F %4A 7 %FF %3A %10 2 %11 0 %45 %0F %4A 7 %FF %3A %10 2 %19 0 %46
    %0A %4A 7 %FF %3A %10 2 %11 %FF %23 0 0 0 0 %46 %0A %4A 7 %FF %3A %10 2 %19 %FF %23 0 0 0 0 %46 %10 %4A 7 %FF
    %3A %11 2 %12 %FF %23 0 0 0 0 %46 %10 %4A 7 %FF %3A %11 2 %1A %FF %23 0 0 0 0 %43 %0F %47 7 %FF %3A %0A 2 %0A 0
    %43 %0F %49 7 %FF %3A %0A 2 %0A 0 %43 %0F %49 7 %FF %3A %10 2 %0A 0 %43 %10 %49 7 %FF %4B %11 2 %0A 0 %43 %0F
    %49 7 %FF %3A %10 2 %0A 0 %43 %0A %47 7 %FF %3A %15 2 %14 0 %43 %0D %47 7 %FF %3A %15 2 %14 0 0 0]
  x5eb8 PREC
  x5eba WORD
  x5ebc WORD
  x5ebe BYTE
  x5ebf BYTE
  x5ec0 PREC
  x5ec2 BYTE
  x5ec3 BYTE
  x5ec4 BYTE
  x5ec5 ARRAY [* BYTE] := 'LOC    OBJ CODE    STMT SOURCE STATEMENT%R%R'
  x5eef BYTE
  x5ef0 BYTE
  x5ef1 BYTE
  x5ef2 BYTE
  x5ef4 WORD
  x5ef6 BYTE
  x5ef7 ARRAY [* BYTE] := '             **** ERROR '

GLOBAL
  pass2 PROCEDURE
  ENTRY
    p7682
    p80f6
    init2
    p7932
    putdec3(x46ec, #x5a09[0])
    IF x46ec = 1 THEN x5a13[0] := ' ' FI
    IF vflag <> 0 ORIF x46ec <> 0 THEN cnt, rc := PUTSEQ(2, #x5a08[0], 13) FI
    IF vflag <> 0 THEN cnt, rc := PUTSEQ(2, #x59f6[0], 18) FI
    IF lflag <> 0 THEN
      cnt, rc := PUTSEQ(5, #x5a08[0], 13)
      cnt, rc := PUTSEQ(5, #x59f6[0], 18)
    FI
    closeall
    quit(x46ec)
  END pass2

  ovend2 PROCEDURE
  ENTRY
    IF UNIX <> 0 ORIF zflag <> 0 THEN cnt, rc := put(6, #x5a16[0], x5a9a) FI
  END ovend2

  p2d5e PROCEDURE (k BYTE, w WORD)
  ENTRY
    IF x5ec2 <> 0 ORIF k <> x5ef2 ORIF w <> x5ade THEN
      x5ec2 := 0
      x5ade := w
      x5ef2 := k
      IF x5ef6 = 0 THEN
        x5ef6 := TRUE
        x5ef4 := w
      FI
      IF x5ef2 = 'A' THEN p684a(%11, x5ade) ELSE p684a(%10, x5ade) FI
    FI
  END p2d5e

  p2de0 PROCEDURE
  LOCAL
    save BYTE
  ENTRY
    IF x5ef1 = TRUE THEN
      save := x5a97
      x5a97 := x5eef
      p7b24
      x5a97 := save
    FI
  END p2de0

  p2e10 PROCEDURE (c BYTE)
  LOCAL
    i BYTE
  ENTRY
    i := 0
    x5ada := TRUE
    IF c <> TRUE ANDIF aflag = 0 THEN
      DO
        IF x5a9c[i] = c ORIF i = x5ad8 THEN EXIT FI
        i += 1
      OD
    ELSE
      i := x5ad8
    FI
    IF x5ad8 < 20 ANDIF i = x5ad8 THEN
      x5a9c[x5ad8] := c
      x5ab0[x5ad8] := zero
      x5ad8 += 1
    FI
  END p2e10

  p2e96 PROCEDURE (w WORD)
  ENTRY
    p5c16(w)
    IF x5aea = 0 THEN
      IF x5af3 = 0 THEN p7886(1) FI
    ELSE
      p7b7a
      x5ebe := 0
    FI
  END p2e96

  p2ece PROCEDURE
  ENTRY
    p2e10(p7fc2)
  END p2ece

  p2ee4 PROCEDURE
  ENTRY
    x5ec0 := #x5afa[0]
    p3a78(x5ec0)
    IF p3b14(x5ec3, x5ec0) = 0 THEN FI
    IF x5ec0^.kind
    CASE %31 THEN p2d5e('R', x5ec0^.f4)
    CASE %30 THEN p2d5e('A', x5ec0^.f4)
    CASE %32 THEN
      x5ebe := TRUE
      x5ef1 := 0
      p8044
      p7c8a(%32, BYTE x5ec0^.f4)
      p6128(%32, x5ec0^.b6, BYTE x5ec0^.f4)
    CASE %34 THEN
      x5ebe := TRUE
      x5ef1 := 0
      p8044
      p7ce0(%34, x5ec0^.f4)
      p6182(%34, x5ec0^.b6, x5ec0^.f4)
    CASE %36 THEN
      x5ebe := TRUE
      x5ef1 := 0
      p8044
      p7d30(%36, x5ec0^.f2, x5ec0^.f4)
      p631a(%36, 0, x5ec0^.f2, x5ec0^.f4)
    ELSE
      p2de0
      p2e10(%FE)
    FI
  END p2ee4

  p3074 PROCEDURE
  LOCAL
    n BYTE
    w WORD
  ENTRY
    x5ad9 := 0
    DO
      x5ec3 := p7fc2
      IF x5ec3
      CASE %1B THEN p2ece
      CASE %15 %1A THEN
        p2de0
        IF x5ec3 = %15 THEN x5ebc := p800e FI
        IF x5aea = 0 THEN
          IF x5ebe = TRUE ANDIF x5af3 = 0 THEN p7886(1) FI
          x5ebc -= 1
          IF x5ada = TRUE THEN
            p7932
            x5ada := 0
          FI
        FI
        x5aea := TRUE
        x5ebe := 0
        IF x5ec3 = %15 ANDIF x5af4 = TRUE THEN
          IF WORD x5af5 > x5ebc THEN
            x5af5 -= BYTE x5ebc
          ELSE
            p797c(x5ebc - WORD x5af5)
            x5af4 := 0
            x5af5 := 0
          FI
        ELSE
          IF x5ec3 = %15 THEN
            p797c(x5ebc)
          ELSE
            p797c(1)
            x5af4 := TRUE
            x5af5 += 1
          FI
        FI
      CASE %1C %2A THEN
        x5ef1 := TRUE
        w := p800e
        IF x5ec3 = %2A THEN w += sects[x5a96].i FI
        x5eef := x5a97
        x5ef6 := TRUE
        x5ef4 := w
      CASE %16 THEN
        p8044
        p2de0
        w := p800e
        p2e96(w)
        IF x5adc = TRUE THEN
          x5adc := 0
          p764e
          EXIT
        FI
      CASE %27 THEN
        w := p362c
        p8044
        p2de0
        p2e96(w)
        IF x5adc = TRUE THEN
          x5adc := 0
          p764e
          EXIT
        FI
      CASE %2B THEN sects[p7fc2].i := 0
      CASE %03 THEN
        p2de0
        p7da4
        p764e
        EXIT
      CASE %0F THEN
        x5ec2 := TRUE
        x5a96 := p7fc2
        x5eb8 := p373c(sects[x5a96].a)
        x5a97 := BYTE x5eb8^.f4
        p6834(x5a96)
      CASE %19 THEN
        x5ec3 := p7fc2
        IF x5ec3
        CASE 0 THEN x5af2 := 0
        CASE %40 THEN x5af2 := TRUE
        CASE 1 THEN
          x5af1 := 0
          x5aee := %13
          IF UNIX = 0 THEN x5ae5 := %0D ELSE x5ae5 := %0F FI
        CASE %41 THEN
          x5af1 := TRUE
          x5aee := %0F
          IF UNIX = 0 THEN x5ae5 := 8 ELSE x5ae5 := %0A FI
        CASE 2 THEN x5af3 := 0
        CASE %42 THEN x5af3 := TRUE
        CASE %80 THEN x5af6 := TRUE
        FI
      CASE %0C THEN p68ce
      CASE %1D THEN
        x5ebe := TRUE
        p8044
        p439e(0)
        x5ef0 := TRUE
        p518c(0)
        x5ef0 := 0
      CASE %1E THEN
        x5ebe := TRUE
        p8044
        p439e(0)
        p5258(0)
      CASE %1F THEN
        x5ebe := TRUE
        p8044
        p439e(0)
        p5398(0)
      CASE %41 THEN
        x5ebe := TRUE
        p8044
        x5ec3 := p7fc2
        n := p7fc2
        DO
          n := p7fc2
          p6128(%32, 0, n)
          p7c8a(%32, n)
          x5ec3 -= 1
          IF x5ec3 = 0 THEN EXIT FI
        OD
      CASE %13 THEN
        x5ebf := x5af3
        x5af3 := TRUE
      CASE %12 THEN
        x5af3 := x5ebf
        x5ebe := 0
      CASE %40 THEN
        n := p7fc2
        p64ac(n)
        x5af7 := TRUE
      ELSE
        p2ee4
      FI
    OD
  END p3074
END pass2
