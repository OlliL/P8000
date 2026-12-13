! pass1.p: /bin/as 0x2c6a..0x3212 (PLZ/SYS), the first module of the overlay of pass 1, and the global data of pass 1
  (0x59f4..0x5bae; ovbase is the address the loader of pass 2 reads its data to): pass1 (the order of pass 1), the
  index of a symbol, init (the permanent names into the hash), the section symbols NAME_P and NAME_D, some tests of
  operands. Names of variables not used here are placeholders (xADDR). !

pass1 MODULE

CONSTANT
  CR := %0D
  TRUE := %FF
  FALSE := 0
  UNIX := 1

TYPE
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  PW ^WORD
  SECT RECORD [a b c WORD d e BYTE f WORD g h BYTE i WORD]

EXTERNAL
  scan ^BYTE
  cmdline PROCEDURE
  newmem PROCEDURE
  pbody PROCEDURE
  jumpall PROCEDURE
  outb PROCEDURE (BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  lbuf ARRAY [256 BYTE]
  lbufn WORD
  cnt WORD
  rc BYTE
  vflag BYTE
  fflag BYTE
  symtop WORD
  symp PSYM
  hash ARRAY [2039 WORD]
  sects ARRAY [15 SECT]
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  lookup PROCEDURE (^BYTE) RETURNS (WORD)
  find PROCEDURE (^BYTE) RETURNS (WORD WORD)
  error PROCEDURE (BYTE)
  nextch PROCEDURE
  gettok PROCEDURE
  advance PROCEDURE
  dummy1 PROCEDURE
  copy PROCEDURE (^BYTE ^BYTE WORD)
  basetype2 PROCEDURE (WORD) RETURNS (BYTE)
  advpc PROCEDURE (WORD)
  outcw PROCEDURE (BYTE WORD)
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
  tcls BYTE := TRUE
  tkind BYTE := TRUE
  tattr BYTE := TRUE
  nlflags BYTE := 2
  tvalhi WORD := TRUE
  tval WORD := TRUE
  ncls BYTE := TRUE
  nkind BYTE := TRUE
  nattr BYTE := TRUE
  nvalhi WORD := TRUE
  nval WORD := TRUE
  x5a18 BYTE
  x5a1a WORD
  x5a1c WORD
  x5a1e WORD
  x5a20 WORD
  tsym WORD
  x5a24 WORD
  symq PSYM
  x5a28 WORD
  x5a2a BYTE
  x5a2c WORD
  x5a2e BYTE
  x5a30 WORD
  nlpend WORD
  exprend WORD
  x5a36 BYTE := 'R'
  x5a38 WORD
  x5a3a WORD
  x5a3c WORD
  x5a3e WORD
  x5a40 WORD
  x5a42 WORD
  x5a44 WORD
  exprbeg WORD
  lastop BYTE
  permend WORD
  curpc WORD
  x5a4e BYTE
  x5a4f BYTE
  x5a50 BYTE
  pcsent BYTE
  absmode BYTE
  x5a54 WORD
  x5a56 WORD
  x5a58 BYTE
  x5a5a WORD
  nlseen WORD
  nsym WORD := 2
  lastpc WORD := 999
  pnval PW
  bufchk BYTE := TRUE
  x5a65 BYTE
  ch BYTE := TRUE
  x5a68 WORD
  exprrec BYTE
  x5a6c WORD
  x5a6e WORD
  x5a70 WORD
  hidskip BYTE := TRUE
  x5a73 BYTE := 1
  cursect BYTE := TRUE
  x5a75 BYTE
  x5a76 PW
  x5a78 BYTE := TRUE
  x5a79 BYTE
  x5a7a BYTE
  x5a7b BYTE
  x5a7c WORD := 1
  symlim WORD := %7FFF
  x5a80 WORD := TRUE
  x5a82 WORD := 2
  x5a84 PW
  errmsg ARRAY [* BYTE] := 'ERROR '
  ibuf ARRAY [128 BYTE]
  buf2 ARRAY [6 BYTE]
  toklen BYTE
  toktext ARRAY [127 BYTE]
  ibuflim ^BYTE := #ibuf[127]
  oplim ^BYTE := #buf2[5]
  ibufp ^BYTE := #ibuf[0]
  opp ^BYTE := #buf2[0]
  tokbuf ^BYTE := #toklen

INTERNAL
  s8k2 ARRAY [* BYTE] := 's8k2,%R'

GLOBAL
  pass1 PROCEDURE (cmd ^BYTE)
  ENTRY
    scan := cmd
    cmdline
    newmem
    pbody
    jumpall
    outb(3)
    cnt, rc := put(7, #lbuf[0], lbufn)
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
    symlim := symidx(#symfree[382]) - (8 + 1) / 2
    x5a76 := #tvalhi
    pnval := #nvalhi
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
    symtop := symidx(#permsym[0])
    tsym := symtop
    DO
      dummy1
      symq := symaddr(tsym)
      IF symq^.kind = '|' THEN EXIT FI
      h, slot := find(#symq^.len)
      IF h = 1 THEN
        error(TRUE)
        EXIT
      FI
      IF symq^.kind = %51 ORIF symq^.kind = %83 ORIF symq^.kind = '^' THEN
        IF symq^.kind = '^' ANDIF fflag = 0 THEN EXIT FI
        IF symq^.vhi = 0 THEN
          symq^.vlo := a
          symq^.vhi := b
        ELSE
          symq^.vlo := v
          b := symq^.vhi
          a := v
          v += symq^.vhi
        FI
      FI
      hash[slot] := tsym
      tsym += (WORD symq^.len AND %FF7F + 8 + 1) / 2
    OD
    permend := tsym
    symtop := tsym
    x5a84 := #wtab[0]
    x5a84^ := tsym
    IF UNIX = 0 THEN
      sects[0].a := x5a6c
      sects[0].e := 0
      sects[1].a := x5a70
      sects[1].e := 2
      sects[2].a := x5a28
      sects[2].e := 1
    FI
    nextch
    gettok
    advance
  END init

  sections PROCEDURE
  LOCAL
    buf ARRAY [128 BYTE]
    p ^BYTE
    n c BYTE
  ENTRY
    IF UNIX = 1 THEN
      symp := symaddr(tsym)
      copy(#symp^.len, #buf[0], WORD (symp^.len + 1))
      IF buf[1] >= 'a' ANDIF buf[1] <= 'z' THEN c := %20 ELSE c := 0 FI
      p := #buf[0]
      buf[0] += 2
      n := buf[0]
      buf[n - 1] := '_'
      buf[n] := c + 'P'
      tsym := lookup(p)
      symp := symaddr(tsym)
      symp^.attr := 4
      symp^.vhi := 0
      sects[0].a := tsym
      sects[0].e := 0
      buf[n] := c + 'D'
      tsym := lookup(p)
      symp := symaddr(tsym)
      symp^.attr := 4
      symp^.vhi := 1
      sects[1].a := tsym
      sects[1].e := 1
      tsym := x5a5a
    FI
    symlim := symidx(#stack[6430]) - (8 + 1) / 2
  END sections

  isreg PROCEDURE (x WORD) RETURNS (r BYTE)
  LOCAL
    t BYTE
  ENTRY
    r := FALSE
    t := basetype2(x)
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
    advpc(4)
    outcw(%16, 0)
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
