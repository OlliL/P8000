! pass1.p: /bin/as 0x2c6a..0x3212 (PLZ/SYS), the first module of the overlay of pass 1, and the global data of pass 1
  (0x59f4..0x5bae; ovbase is the address the loader of pass 2 reads its data to): pass1 (the order of pass 1), the
  index of a symbol, init (the permanent names into the hash), the section symbols NAME_P and NAME_D, some tests of
  operands. Names of variables not used here are placeholders (xADDR), so are the procedures of later modules (pADDR). !

pass1 MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind f1 BYTE f2 f4 WORD f6 len BYTE]
  PSYM ^SYM
  PW ^WORD
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]
  PAIR RECORD [x y BYTE]

EXTERNAL
  scan ^BYTE
  cmdline PROCEDURE
  newmem PROCEDURE
  p5982 PROCEDURE
  p442e PROCEDURE
  p6468 PROCEDURE (BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  lbuf ARRAY [256 BYTE]
  x57e0 WORD
  cnt WORD
  rc BYTE
  vflag BYTE
  fflag BYTE
  x57ea WORD
  x58f4 PSYM
  hash ARRAY [2039 WORD]
  sects ARRAY [15 SECT]
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  enter PROCEDURE (^BYTE) RETURNS (WORD)
  lookup PROCEDURE (^BYTE) RETURNS (WORD WORD)
  p6744 PROCEDURE (BYTE)
  p47b0 PROCEDURE
  p4d2c PROCEDURE
  p50d2 PROCEDURE
  dummy1 PROCEDURE
  copy PROCEDURE (^BYTE ^BYTE WORD)
  p9928 PROCEDURE (WORD) RETURNS (BYTE)
  p658e PROCEDURE (WORD)
  p651e PROCEDURE (BYTE WORD)
  wtab ARRAY [2 WORD]
  symhead ARRAY [4 BYTE]
  permsym ARRAY [14 BYTE]
  sCP ARRAY [10 BYTE]
  sCPB ARRAY [12 BYTE]
  sCPL ARRAY [12 BYTE]
  symfree ARRAY [383 BYTE]
  stack ARRAY [6432 BYTE]

GLOBAL
  ovbase WORD := %8E38
  p1msg ARRAY [* BYTE] := 'Pass 1 complete%R'
  x5a06 BYTE
  x5a07 BYTE := TRUE
  x5a08 BYTE := TRUE
  x5a09 BYTE := TRUE
  x5a0a BYTE := 2
  x5a0c WORD := TRUE
  x5a0e WORD := TRUE
  x5a10 BYTE := TRUE
  x5a11 BYTE := TRUE
  x5a12 BYTE := TRUE
  x5a14 WORD := TRUE
  x5a16 WORD := TRUE
  x5a18 BYTE
  x5a1a WORD
  x5a1c WORD
  x5a1e WORD
  x5a20 WORD
  x5a22 WORD
  x5a24 WORD
  x5a26 PSYM
  x5a28 WORD
  x5a2a BYTE
  x5a2c WORD
  x5a2e BYTE
  x5a30 WORD
  x5a32 WORD
  x5a34 WORD
  x5a36 BYTE := 'R'
  x5a38 WORD
  x5a3a WORD
  x5a3c WORD
  x5a3e WORD
  x5a40 WORD
  x5a42 WORD
  x5a44 WORD
  x5a46 WORD
  x5a48 BYTE
  x5a4a WORD
  x5a4c WORD
  x5a4e BYTE
  x5a4f BYTE
  x5a50 BYTE
  x5a51 BYTE
  x5a52 BYTE
  x5a54 WORD
  x5a56 WORD
  x5a58 BYTE
  x5a5a WORD
  x5a5c WORD
  x5a5e WORD := 2
  x5a60 WORD := 999
  x5a62 PW
  x5a64 PAIR := [TRUE 0]
  x5a66 BYTE := TRUE
  x5a68 WORD
  x5a6a BYTE
  x5a6c WORD
  x5a6e WORD
  x5a70 WORD
  x5a72 BYTE := TRUE
  x5a73 BYTE := 1
  x5a74 BYTE := TRUE
  x5a75 BYTE
  x5a76 PW
  x5a78 BYTE := TRUE
  x5a79 BYTE
  x5a7a BYTE
  x5a7b BYTE
  x5a7c WORD := 1
  x5a7e WORD := %7FFF
  x5a80 WORD := TRUE
  x5a82 WORD := 2
  x5a84 PW
  errmsg ARRAY [* BYTE] := 'ERROR '
  buf1 ARRAY [128 BYTE]
  buf2 ARRAY [6 BYTE]
  x5b12 BYTE
  buf3 ARRAY [127 BYTE]
  x5b92 ^BYTE := #buf1[127]
  x5b94 ^BYTE := #buf2[5]
  x5b96 ^BYTE := #buf1[0]
  x5b98 ^BYTE := #buf2[0]
  x5b9a ^BYTE := #x5b12

INTERNAL
  s8k2 ARRAY [* BYTE] := 's8k2,%R'

GLOBAL
  pass1 PROCEDURE (cmd ^BYTE)
  ENTRY
    scan := cmd
    cmdline
    newmem
    p5982
    p442e
    p6468(3)
    cnt, rc := put(7, #lbuf[0], x57e0)
    IF vflag = TRUE THEN cnt, rc := PUTSEQ(2, #p1msg[0], 16) FI
  END pass1

  symidx PROCEDURE (p ^BYTE) RETURNS (n WORD)
  ENTRY
    n := (WORD p - WORD #wtab[0] + 1) / 2
  END symidx

  init PROCEDURE
  LOCAL
    i WORD
    v WORD
    slot WORD
    h WORD
    a WORD
    b WORD
  ENTRY
    x5a1c := symidx(#sCPB[0])
    x5a1e := symidx(#sCPL[0])
    x5a20 := symidx(#sCP[0])
    x5a6c := symidx(#symhead[0])
    x5a70 := symidx(#symhead[1])
    x5a28 := symidx(#symhead[2])
    x5a7e := symidx(#symfree[382]) - (8 + 1) / 2
    x5a76 := #x5a0c
    x5a62 := #x5a14
    i := 0
    DO
      IF i = 2039 THEN EXIT FI
      hash[i] := 0
      i += 1
    OD
    i := 0
    DO
      IF i >= 15 THEN EXIT FI
      sects[i].a := %FFFF
      sects[i].c := 0
      sects[i].b := 0
      sects[i].f := 0
      sects[i].d := 0
      sects[i].e := 0
      i += 1
    OD
    v := 1
    x57ea := symidx(#permsym[0])
    x5a22 := x57ea
    DO
      dummy1
      x5a26 := symaddr(x5a22)
      IF x5a26^.kind = '|' THEN EXIT FI
      h, slot := lookup(#x5a26^.len)
      IF h = 1 THEN
        p6744(TRUE)
        EXIT
      FI
      IF x5a26^.kind = %51 ORIF x5a26^.kind = %83 ORIF x5a26^.kind = '^' THEN
        IF x5a26^.kind = '^' ANDIF fflag = 0 THEN EXIT FI
        IF x5a26^.f2 = 0 THEN
          x5a26^.f4 := a
          x5a26^.f2 := b
        ELSE
          x5a26^.f4 := v
          b := x5a26^.f2
          a := v
          v += x5a26^.f2
        FI
      FI
      hash[slot] := x5a22
      x5a22 += (WORD x5a26^.len AND %FF7F + 8 + 1) / 2
    OD
    x5a4a := x5a22
    x57ea := x5a22
    x5a84 := #wtab[0]
    x5a84^ := x5a22
    IF UNIX = 0 THEN
      sects[0].a := x5a6c
      sects[0].e := 0
      sects[1].a := x5a70
      sects[1].e := 2
      sects[2].a := x5a28
      sects[2].e := 1
    FI
    p47b0
    p4d2c
    p50d2
  END init

  sections PROCEDURE
  LOCAL
    buf ARRAY [128 BYTE]
    p ^BYTE
    n c BYTE
  ENTRY
    IF UNIX = 1 THEN
      x58f4 := symaddr(x5a22)
      copy(#x58f4^.len, #buf[0], WORD (x58f4^.len + 1))
      IF buf[1] >= 'a' ANDIF buf[1] <= 'z' THEN c := %20 ELSE c := 0 FI
      p := #buf[0]
      buf[0] += 2
      n := buf[0]
      buf[n - 1] := '_'
      buf[n] := c + 'P'
      x5a22 := enter(p)
      x58f4 := symaddr(x5a22)
      x58f4^.f1 := 4
      x58f4^.f2 := 0
      sects[0].a := x5a22
      sects[0].e := 0
      buf[n] := c + 'D'
      x5a22 := enter(p)
      x58f4 := symaddr(x5a22)
      x58f4^.f1 := 4
      x58f4^.f2 := 1
      sects[1].a := x5a22
      sects[1].e := 1
    FI
    x5a22 := x5a5a
    x5a7e := symidx(#stack[6430]) - (8 + 1) / 2
  END sections

  isreg PROCEDURE (x WORD) RETURNS (r BYTE)
  LOCAL
    t BYTE
  ENTRY
    r := FALSE
    t := p9928(x)
    IF t
      CASE %74 %75 %77 THEN r := TRUE
    FI
  END isreg

  p312a PROCEDURE (a WORD, b WORD) RETURNS (r WORD)
  ENTRY
    r := a
    IF a AND 1 <> 0 ANDIF isreg(b) <> 0 THEN r += 1 FI
  END p312a

  putsig PROCEDURE (lu BYTE)
  LOCAL
    c WORD
    r BYTE
  ENTRY
    c, r := put(lu, #s8k2[0], SIZEOF s8k2 - 2)
  END putsig

  p31a4 PROCEDURE
  ENTRY
    p658e(4)
    p651e(%16, 0)
  END p31a4

  inrange PROCEDURE (d INTEGER, op BYTE) RETURNS (r BYTE)
  ENTRY
    r := FALSE
    IF op = %DA THEN
      IF d >= -254 ANDIF d <= 256 THEN r := TRUE FI
    ELSE
      IF d >= -4092 ANDIF d <= 4098 THEN r := TRUE FI
    FI
  END inrange
END pass1
