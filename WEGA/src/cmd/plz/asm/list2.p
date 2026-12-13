! list2.p: /lib/as2 0x7682..0x7dc2 (PLZ/SYS), the sixth module of the overlay of pass 2 of as2, with its data
  0x65ea..0x660e: the files of pass 2 opened (p7682), the listing: a character (p7718), hex bytes and words, the
  line number, new lines and pages, the source lines copied from unit 4 (p797c), the columns of the address and of
  the object code (p7ba8 and the callers p7c8a, p7ce0, p7d30). !

list2 MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0

EXTERNAL
  fopen PROCEDURE (BYTE ^BYTE WORD)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  get PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  putch PROCEDURE (BYTE BYTE)
  convert PROCEDURE (WORD BYTE) RETURNS (^BYTE BYTE)
  zero PROCEDURE RETURNS (WORD)
  dummy2 PROCEDURE
  errline PROCEDURE (BYTE WORD)
  p47f0 PROCEDURE (BYTE)
  p7e30 PROCEDURE (BYTE ^BYTE WORD)
  p7f5e PROCEDURE (BYTE)
  p7dc2 PROCEDURE (BYTE BYTE)
  p8050 PROCEDURE
  p80ea PROCEDURE
  header ARRAY [48 BYTE]
  lstname ARRAY [71 BYTE]
  objname ARRAY [73 BYTE]
  relname ARRAY [71 BYTE]
  lbuf ARRAY [256 BYTE]
  lbufout BYTE
  lflag BYTE
  pflag BYTE
  x57ed BYTE
  x5a9c ARRAY [20 BYTE]
  x5ab0 ARRAY [20 WORD]
  x5ad8 BYTE
  x5ada BYTE
  x5ade WORD
  x5ae4 BYTE
  x5ae5 BYTE
  x5ae8 BYTE
  x5aea BYTE
  x5aec WORD
  x5aee BYTE
  x5af1 BYTE
  x5af2 BYTE
  x5af3 BYTE
  x5af6 BYTE
  x5af7 BYTE
  x5af8 BYTE
  x5af9 BYTE
  x5ef1 BYTE
  x5ef4 WORD
  x5ef6 BYTE

GLOBAL
  x65ea ARRAY [4 BYTE] := [' ' ' ' ' ' ' ']
  x65ee WORD

GLOBAL
  p7682 PROCEDURE
  ENTRY
    IF lflag = TRUE THEN fopen(5, #lstname[0], 1) FI
    IF x57ed = TRUE THEN fopen(6, #objname[0], 1) FI
    fopen(8, #relname[0], 1)
    IF lbufout = TRUE THEN
      IF SEEK(7, 0, 0, 0) <> %80 THEN p47f0(%0E) FI
      p7e30(7, #lbuf[0], %100)
    FI
    IF SEEK(4, 0, 0, 0) <> %80 THEN p47f0(%0C) FI
  END p7682

  p7718 PROCEDURE (c BYTE)
  ENTRY
    IF x5af2 = TRUE THEN
      IF lflag = TRUE THEN p7f5e(c) FI
      IF pflag = TRUE THEN putch(3, c) FI
    FI
    x5ae8 += 1
  END p7718

  p7756 PROCEDURE (b BYTE)
  LOCAL
    p ^BYTE
    n BYTE
  ENTRY
    p, n := convert(WORD (b / 16), 16)
    p7718(p^)
    p, n := convert(WORD (b AND %0F), 16)
    p7718(p^)
  END p7756

  p77bc PROCEDURE (w WORD)
  ENTRY
    p7756(BYTE (w / 256))
    p7756(BYTE (w AND %FF))
  END p77bc

  p77e6 PROCEDURE (v WORD, f BYTE)
  LOCAL
    i BYTE
  ENTRY
    i := 3
    DO
      x65ea[i] := BYTE (v MOD 10) + %30
      v := v / 10
      i -= 1
      IF v = 0 ORIF i < 0 THEN EXIT FI
    OD
    i := 0
    DO
      p7718(x65ea[i])
      IF f = 0 THEN header[i] := x65ea[i] FI
      x65ea[i] := ' '
      i += 1
      IF i = 4 THEN EXIT FI
    OD
  END p77e6

  p7886 PROCEDURE (n WORD)
  ENTRY
    IF n <> 0 ANDIF (n <> 1 ORIF x5ae8 <> 0) THEN
      DO
        p7718(CR)
        x5ae8 := 0
        n -= 1
        IF n = 0 THEN EXIT FI
      OD
      x5ae4 := 0
    FI
  END p7886

  p78cc PROCEDURE (c BYTE)
  ENTRY
    errline(c, zero)
  END p78cc

  p78e8 PROCEDURE RETURNS (c BYTE)
  LOCAL
    n WORD
    rc BYTE
  ENTRY
    n, rc := get(4, #c, 1)
    IF rc = %C9 THEN
      c := CR
    ELSE
      IF rc <> %80 THEN p7dc2(4, rc) FI
    FI
  END p78e8

  p7932 PROCEDURE
  LOCAL
    i BYTE
  ENTRY
    i := 0
    DO
      IF i >= x5ad8 THEN EXIT FI
      errline(x5a9c[i], x5ab0[i])
      i += 1
    OD
    x5ad8 := 0
  END p7932

  p797c PROCEDURE (n WORD)
  LOCAL
    s BYTE
  ENTRY
    dummy2
    IF n <> 0 THEN
      IF x5af9 = 0 THEN
        IF n <> %FFFF THEN
          IF x5ada = 0 THEN
            x65ee := x65ee + n
            RETURN
          FI
          x65ee += 1
        ELSE
          n := 1
        FI
        DO
          IF x65ee <= 1 THEN EXIT FI
          DO
            IF p78e8 = CR THEN EXIT FI
          OD
          x65ee -= 1
          x5aec += 1
        OD
        IF x65ee = 0 THEN RETURN FI
        x65ee := 0
      FI
      DO
        IF x5ae8 > x5aee THEN
          p7718(CR)
          x5ae8 := 0
        FI
        IF x5af6 = TRUE ANDIF x5af2 = TRUE THEN
          p7718(%0C)
          x5ae8 -= 1
          x5af2 := 0
        ELSE
          x5af6 := 0
        FI
        DO
          IF x5ae8 = x5aee THEN EXIT FI
          p7718(' ')
        OD
        IF x5af1 = 0 THEN
          p77e6(x5aec, 0)
          p7718(' ')
        ELSE
          s := x5af2
          x5af2 := 0
          p77e6(x5aec, 0)
          x5af2 := s
          p7718(' ')
        FI
        x5aec += 1
        header[4] := ' '
        x5af8 := 5
        DO
          s := p78e8
          p7718(s)
          IF x5af8 < %85 THEN
            header[x5af8] := s
            x5af8 += 1
          FI
          IF s = CR THEN EXIT FI
        OD
        IF x5ada = TRUE THEN
          x5ada := 0
          p7932
        FI
        x5ae8 := 0
        p8050
        n -= 1
        IF n = 0 THEN EXIT FI
      OD
      IF x5af6 = TRUE THEN
        x5af6 := 0
        x5af2 := TRUE
      FI
      x5ae4 := 0
    FI
  END p797c

  p7b24 PROCEDURE
  ENTRY
    IF (x5aea = TRUE ORIF x5af3 = 0) ANDIF x5ae8 = 0 THEN
      p80ea
      IF x5ef6 = TRUE THEN p77bc(x5ef4) ELSE p77bc(x5ade) FI
      p7718(' ')
    FI
    x5ef1 := 0
    x5ef6 := 0
  END p7b24

  p7b7a PROCEDURE
  ENTRY
    x5ae4 := 0
    IF x5aea = TRUE THEN
      p797c(1)
      x5aea := 0
    ELSE
      p7886(1)
    FI
  END p7b7a

  p7ba8 PROCEDURE (op BYTE, hi WORD, lo WORD, n BYTE)
  ENTRY
    IF x5ae5 - n < x5ae4 ORIF x5ef6 = TRUE THEN
      p7b7a
      p7b24
    FI
    IF x5aea <> 0 ORIF x5af3 <> TRUE THEN
      IF op = %40 THEN
        p7718('.')
        p7718('.')
        p7718('.')
        x5ae4 := x5ae5
      ELSE
        IF n = 4 THEN
          p7756(BYTE lo)
        ELSE
          IF n = %0A THEN p77bc(hi) FI
          p77bc(lo)
        FI
      FI
      IF op
      CASE %32 %34 %36 %40 THEN p7718(' ')
      CASE %33 %35 %37 %24 THEN p7718(%27)
      CASE %23 THEN p7718('*')
      FI
      p7718(' ')
      x5ae4 := x5ae4 + n
    FI
  END p7ba8

  p7c8a PROCEDURE (c BYTE, b BYTE)
  ENTRY
    IF x5ae4 = 0 THEN p7b24 FI
    p7ba8(c, 0, WORD b, 4)
    x5ade += 1
    IF x5af7 = TRUE THEN
      x5af7 := 0
      p7ba8(%40, 0, 0, 6)
    FI
  END p7c8a

  p7ce0 PROCEDURE (c BYTE, w WORD)
  ENTRY
    IF x5ae4 = 0 THEN p7b24 FI
    p7ba8(c, 0, w, 6)
    x5ade += 2
    IF x5af7 = TRUE THEN
      x5af7 := 0
      p7ba8(%40, 0, 0, 6)
    FI
  END p7ce0

  p7d30 PROCEDURE (c BYTE, hi WORD, lo WORD)
  ENTRY
    IF x5ae4 = 0 THEN p7b24 FI
    p7ba8(%34, 0, hi, 6)
    x5ade += 2
    IF x5ae4 = 0 THEN p7b24 FI
    p7ba8(c, 0, lo, 6)
    x5ade += 2
    IF x5af7 = TRUE THEN
      x5af7 := 0
      p7ba8(%40, 0, 0, 6)
    FI
  END p7d30

  p7da4 PROCEDURE
  ENTRY
    IF x5ae4 > 0 THEN p7b7a FI
    x5aea := TRUE
  END p7da4
END list2
