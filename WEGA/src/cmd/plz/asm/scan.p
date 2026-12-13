! scan.p: /bin/as 0x47b0..0x51a8 (PLZ/SYS), the third module of the overlay of pass 1, with its data 0x5c8a..0x5e28:
  the scanner. nextch reads a character (and echoes it with -t), cls is the class of a character, gettok reads a
  token (names, numbers in the radix 10 or %, %(r)..., strings with the escapes of %, the operators of ops1 and ops2,
  comments); advance moves the token into the variables of the parser. Names are guesses; names of variables of
  other modules are placeholders (xADDR), so are the procedures (pADDR). !

scan MODULE

CONSTANT
  TRUE := %FF
  HILO := 1
  FALSE := 0

TYPE
  PW ^WORD
  LW ARRAY [2 WORD]
  PB ^BYTE
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM

EXTERNAL
  getc PROCEDURE RETURNS (BYTE)
  putch PROCEDURE (BYTE BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  ladd PROCEDURE (PW PW PW)
  lmul PROCEDURE (PW PW PW)
  p6744 PROCEDURE (BYTE)
  p6766 PROCEDURE (BYTE)
  dummy1 PROCEDURE
  p9610 PROCEDURE (WORD)
  p5726 PROCEDURE (PB) RETURNS (WORD)
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  x58f4 PSYM
  x5a07 BYTE
  x5a08 BYTE
  x5a09 BYTE
  x5a0a BYTE
  x5a0c WORD
  x5a0e WORD
  x5a10 BYTE
  x5a11 BYTE
  x5a12 BYTE
  x5a22 WORD
  x5a24 WORD
  x5a32 WORD
  x5a4f BYTE
  x5a5e WORD
  x58f6 BYTE
  x5a14 WORD
  x5a16 WORD
  x5a5c WORD
  x5a62 PW
  x5a66 BYTE
  x5b9a PB

GLOBAL
  x5c8a PB
  x5c8c BYTE

INTERNAL
  msgovf ARRAY [* BYTE] := 'Symbol Table Overflow%R'

GLOBAL
  x5ca3 BYTE
  cls ARRAY [128 BYTE] := [0 0 0 0 0 0 0 0 0 4 4 0 4 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
    4 4 0 5 5 3 0 2 5 5 5 5 4 5 5 5 8 8 8 8 8 8 8 8 8 8 5 4 5 5 5 5
    5 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 5 0 5 5 7
    0 6 6 6 6 6 6 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 7 4 5 4 0 1]
  ops1 ARRAY [38 BYTE] := [%85 18 1 %2B 1 %2D 1 %2A 1 %2F 1 %28 1 %29 1 %5B 1 %5D 1 %2E 1 %23 1 %40 1 %3D 1 %3A
    1 %3C 1 %3E 1 %24 1 %7C 1 %3F]
  ops2 ARRAY [24 BYTE] := [%97 7 2 %3A %3D 2 %3C %3E 2 %3C %3D 2 %3E %3D 2 %3C %3C 2 %3E %3E 2 %2F %2F 0]
  x5d62 WORD
  x5d64 PB := #ops1[0]
  x5d66 PB := #ops2[0]
  kcls ARRAY [30 BYTE] := [%50 %51 %51 %51 %51 %51 %52 %52 %52 %52 %52 %52 %52 %52 %53 %53 %53 %53 %53 %53 %54 %55
    %55 %55 %56 %53 %55 %55 %55 %55]

GLOBAL
  nextch PROCEDURE
  ENTRY
    x5a66 := getc
    IF x58f6 = TRUE THEN putch(2, x5a66) FI
  END nextch

  symovf PROCEDURE
  LOCAL
    rc BYTE
    n WORD
  ENTRY
    IF x5ca3 = 0 THEN
      n, rc := PUTSEQ(2, #msgovf[0], 22)
      DO
        nextch
        IF x5a66
        CASE %0D THEN x5a5c += 1
        CASE %7F THEN EXIT
        FI
      OD
      IF x58f6 = TRUE THEN n, rc := PUTSEQ(2, #msgovf[0], 22) FI
      x5ca3 := TRUE
    FI
  END symovf

  badch PROCEDURE
  ENTRY
    IF cls[x5a66]
    CASE 6 7 8 3 2 THEN p6744(1)
    FI
  END badch

  digit PROCEDURE (radix BYTE) RETURNS (v BYTE)
  ENTRY
    IF cls[x5a66] = 8 THEN
      v := x5a66 - %30
    ELSE
      IF cls[x5a66] = 6 THEN
        v := (x5a66 AND %4F) - %37
      ELSE
        v := %FF
        RETURN
      FI
    FI
    IF radix <= v THEN v := %FF FI
  END digit

  number PROCEDURE (radix BYTE)
  LOCAL
    base LW
    d LW
    t LW
  ENTRY
    d[0] := 0
    base[0] := 0
    base[1] := WORD radix
    x5a14 := 0
    x5a16 := WORD digit(radix)
    IF BYTE x5a16 = %FF THEN
      p6744(%0D)
    ELSE
      DO
        nextch
        lmul(x5a62, #base[0], #t[0])
        d[1] := WORD digit(radix)
        IF BYTE d[1] = %FF THEN EXIT FI
        ladd(#t[0], #d[0], x5a62)
      OD
    FI
  END number
  match PROCEDURE (s PB, x BYTE) RETURNS (r BYTE)
  LOCAL
    q PB
    n BYTE
  ENTRY
    n := s^
    q := x5b9a
    IF s^ <> q^ THEN
      r := 0
      RETURN
    FI
    DO
      IF n = 0 THEN
        r := TRUE
        RETURN
      FI
      s := INC s
      q := INC q
      IF s^ XOR x <> q^ THEN
        r := 0
        RETURN
      FI
      n -= 1
    OD
  END match

  escape PROCEDURE RETURNS (err BYTE)
  LOCAL
    hi BYTE
    lo BYTE
  ENTRY
    err := 0
    nextch
    IF x5a66
    CASE %52 %72 THEN x5a66 := %0D
    CASE %4C %6C THEN x5a66 := %0A
    CASE %50 %70 THEN x5a66 := %0C
    CASE %54 %74 THEN x5a66 := %09
    CASE %51 %71 THEN x5a66 := %27
    CASE %25 THEN x5a66 := %25
    CASE %27 THEN
      p6744(%0C)
      err := TRUE
    ELSE
      hi := digit(16)
      IF hi <> %FF THEN
        nextch
        lo := digit(16)
        IF lo <> %FF THEN
          x5a66 := hi * 16 + lo
          RETURN
        FI
      FI
      p6744(%0C)
      err := TRUE
    FI
  END escape

  addch PROCEDURE
  ENTRY
    IF x5b9a^ = 128 - 1 THEN
      p6744(%E6)
      x5b9a^ := 0
      x5c8a := PB (WORD x5b9a + 1)
    ELSE
      x5c8a^ := x5a66
      x5b9a^ += 1
      x5c8a := INC x5c8a
    FI
  END addch
  lookup PROCEDURE (t PB, x BYTE) RETURNS (k BYTE)
  LOCAL
    step WORD
    n BYTE
  ENTRY
    k := t^
    t := INC t
    n := t^
    t := INC t
    step := WORD t^ + 1
    DO
      IF n = 0 THEN
        k := TRUE
        RETURN
      FI
      IF match(t, x) <> 0 THEN RETURN FI
      k += 1
      t := PB (WORD t + step)
      n -= 1
    OD
  END lookup

  isxx PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := 0
    IF x5a24 <> 0 ANDIF (x5a4f = 0 ORIF x5a08 = %B6) THEN r := TRUE FI
  END isxx

  getsym PROCEDURE
  ENTRY
    x58f4 := symaddr(x5a5e)
    x5a11 := x58f4^.kind
    IF x5a11 > %65 ANDIF x5a11 <= %82 THEN
      x5a10 := kcls[x5a11 - %65]
    ELSE
      x5a10 := %50
    FI
    x5a12 := x58f4^.f1
    x5a14 := x58f4^.f2
    x5a16 := x58f4^.f4
  END getsym

  ident PROCEDURE
  ENTRY
    badch
    x5a5e := p5726(x5b9a)
    getsym
    IF x5a11
    CASE %50 THEN x5a11 := BYTE x5a16
    CASE %6C %70 %72 %6A THEN
      x58f4 := symaddr(x5a5e)
      x5a5e := x58f4^.f4
      x58f4 := symaddr(x5a5e)
    FI
  END ident

  alnum PROCEDURE RETURNS (n BYTE)
  ENTRY
    n := 0
    DO
      IF cls[x5a66]
      CASE 6 THEN n += 1
      CASE 7 9 8 THEN
      ELSE EXIT
      FI
      addch
      nextch
    OD
  END alnum

  skipto PROCEDURE (c BYTE)
  ENTRY
    DO
      nextch
      IF x5a66 = %0D THEN x5a5c += 1 FI
      IF x5a66 = %7F THEN
        p6766(%C7)
        EXIT
      FI
      IF x5a66 = c THEN EXIT FI
    OD
  END skipto
  gettok PROCEDURE
  LOCAL
    c BYTE
    n BYTE
    p PB
    q PB
    len WORD
  ENTRY
    dummy1
    x5b9a^ := 0
    x5c8a := PB (WORD x5b9a + 1)
    DO
      IF cls[x5a66]
      CASE 4 THEN
        IF x5a66 = %21 THEN
          skipto(%21)
        ELSE
          IF x5a66 = %0D THEN x5a5c += 1 FI
        FI
        nextch
      CASE 7 6 THEN
        n := alnum
        ident
        EXIT
      CASE 5 THEN
        c := x5a66
        addch
        nextch
        IF c = %24 ANDIF cls[x5a66] >= 6 THEN
          c := x5a66
          n := alnum
          IF cls[c]
          CASE 6 7 9 THEN
            ident
            IF x5a10 <> %50 ORIF x5a11 <> %53 THEN x5c8c := %64 FI
            EXIT
          CASE 8 THEN
            IF n <> 0 ORIF isxx = 0 THEN x5c8c := %64 FI
            ident
            IF x5a10 <> %54 THEN EXIT FI
            x58f4 := symaddr(x5a5e)
            x58f4^.f4 := 0
            x5a4f := TRUE
            p9610(x5a5e)
            x5a4f := 0
            x58f4 := symaddr(x5a5e)
            x5a5e := x58f4^.f4
            getsym
            EXIT
          FI
        FI
        IF cls[x5a66] = 5 THEN
          addch
          x5a11 := lookup(x5d66, 0)
          IF x5a11 <> %FF THEN
            IF x5a11 = %9D THEN
              x5b9a^ := 0
              x5c8a := PB (WORD x5b9a + 1)
              skipto(%0D)
              nextch
              REPEAT
            ELSE
              nextch
              EXIT
            FI
          ELSE
            x5c8a := DEC x5c8a
            x5b9a^ -= 1
          FI
        FI
        x5a11 := lookup(x5d64, 0)
        x5a16 := WORD x5a11
        IF x5a11 <> %FF THEN EXIT FI
        p6744(%0B)
        nextch
      CASE 8 THEN
        x5a11 := %67
        number(10)
        EXIT
      CASE 3 THEN
        x5a11 := %67
        nextch
        IF x5a66 <> %28 THEN
          number(16)
          EXIT
        FI
        nextch
        number(16)
        IF x5a66 <> %29 THEN p6744(%28) FI
        IF x5a16 > 16 THEN p6744(%0A) FI
        nextch
        number(BYTE x5a16)
        EXIT
      CASE 2 THEN
        n := 0
        DO
          IF n = 0 THEN nextch FI
          IF x5a66
          CASE %27 THEN EXIT
          CASE %25 THEN n := escape
          CASE %0D THEN x5a5c += 1
          CASE %7F THEN
            p6766(%C7)
            EXIT
          ELSE
            n := 0
          FI
          addch
        OD
        x5a11 := %68
        nextch
        badch
        x5a14 := 0
        x5a16 := 0
        len := WORD x5b9a^
        IF len = 0 THEN
          p6744(%0E)
          EXIT
        FI
        IF len > 4 THEN len := 4 FI
        p := PB (4 - len + WORD #x5a14)
        q := x5b9a
        DO
          q := INC q
          p^ := q^
          len -= 1
          IF len = 0 THEN EXIT FI
          p := INC p
        OD
        IF HILO <> 1 THEN
          x5a14 := x5a14 / 256 + x5a14 * 256
          x5a16 := x5a16 / 256 + x5a16 * 256
        FI
        EXIT
      CASE 1 THEN
        x5a11 := %7D
        EXIT
      ELSE
        p6766(%0F)
        nextch
      FI
    OD
    IF x5a11 > %65 ANDIF x5a11 <= %82 THEN
      x5a10 := kcls[x5a11 - %65]
    ELSE
      x5a10 := %50
    FI
  END gettok
  advance PROCEDURE
  ENTRY
    x5a22 := x5a5e
    x5a07 := x5a10
    x5a08 := x5a11
    x5a09 := x5a12
    IF x5a0a AND 2 <> 0 THEN x5a0a := 1 ELSE x5a0a := 0 FI
    x5a0c := x5a14
    x5a0e := x5a16
    x5a32 := x5a32 + x5a5c
    x5a5c := 0
    x5a5e := 0
    IF x5c8c <> 0 THEN
      p6766(x5c8c)
      x5c8c := 0
    FI
    gettok
    IF x5a5c <> 0 THEN x5a0a := x5a0a OR 2 FI
  END advance

  advance2 PROCEDURE
  LOCAL
    f BYTE
  ENTRY
    f := x5a0a AND 1
    advance
    advance
    x5a0a := x5a0a OR f
  END advance2
END scan
