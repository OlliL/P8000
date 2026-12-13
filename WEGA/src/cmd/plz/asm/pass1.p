! pass1.p: /bin/as 0x2c6a..0x3212 (PLZ/SYS), the first module of the overlay of pass 1, and the global data of pass 1
  (0x59f4..0x5bae; ovbase is the address the loader of pass 2 reads its data to): pass1 (the order of pass 1), the
  index of a symbol, init (the permanent names into the hash), the section symbols NAME_P and NAME_D, some tests of
  operands. Names are ours (3.1b), the data: DATA.md; xADDR: not known yet. !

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
  condcode BYTE
  iflevel WORD
  symcpb WORD
  symcpl WORD
  symcp WORD
  tsym WORD
  curproc WORD
  symq PSYM
  sechead2 WORD
  x5a2a BYTE
  curdo WORD
  initend BYTE
  x5a30 WORD
  nlpend WORD
  exprend WORD
  x5a36 BYTE := 'R'
  x5a38 WORD
  x5a3a WORD
  x5a3c WORD
  x5a3e WORD
  x5a40 WORD
  prevlab WORD
  loclist WORD
  exprbeg WORD
  lastop BYTE
  permend WORD
  curpc WORD
  listoff BYTE
  inlocal BYTE
  x5a50 BYTE
  pcsent BYTE
  absmode BYTE
  orgval WORD
  x5a56 WORD
  initmode BYTE
  modsym WORD
  nlseen WORD
  nsym WORD := 2
  lastpc WORD := 999
  pnval PW
  bufchk BYTE := TRUE
  nostar BYTE
  ch BYTE := TRUE
  x5a68 WORD
  exprrec BYTE
  sechead0 WORD
  x5a6e WORD
  sechead1 WORD
  hidskip BYTE := TRUE
  sdefsect BYTE := 1
  cursect BYTE := TRUE
  x5a75 BYTE
  ptval PW
  insdef BYTE := TRUE
  seenline BYTE
  scope BYTE
  openarr BYTE
  x5a7c WORD := 1
  symlim WORD := %7FFF
  x5a80 WORD := TRUE
  x5a82 WORD := 2
  pwtab PW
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

  ! The order of pass 1: the command line, the memory, the body of the source (pbody), jumpall, record 3 (the end)
    and the rest of lbuf to the intermediate file, "Pass 1 complete" with -v. !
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

  ! The symbol index of an address (the inverse of symaddr). !
  symidx PROCEDURE (p ^BYTE) RETURNS (n WORD)
  ENTRY
    n := (WORD p - WORD #wtab[0] + 1) / 2
  END symidx

  ! Enters the permanent symbols (symtab.s) into the hash and gives the predefined ones their values; permend,
    symtop. !
  init PROCEDURE
  LOCAL
    i WORD
    v WORD
    slot WORD
    h WORD
    a WORD
    b WORD
  ENTRY
    symcpb := symidx(#sCPB[0])
    symcpl := symidx(#sCPL[0])
    symcp := symidx(#sCP[0])
    sechead0 := symidx(#symhead[0])
    sechead1 := symidx(#symhead[1])
    sechead2 := symidx(#symhead[2])
    symlim := symidx(#symfree[382]) - (8 + 1) / 2
    ptval := #tvalhi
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
    pwtab := #wtab[0]
    pwtab^ := tsym
    IF UNIX = 0 THEN
      sects[0].a := sechead0
      sects[0].e := 0
      sects[1].a := sechead1
      sects[1].e := 2
      sects[2].a := sechead2
      sects[2].e := 1
    FI
    nextch
    gettok
    advance
  END init

  ! The two predefined sections, named after the module (the current token): name_P (code, section 0) and name_D
    (data, section 1); the end of the symbol space (symlim) in the stack area. !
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
      tsym := modsym
    FI
    symlim := symidx(#stack[6430]) - (8 + 1) / 2
  END sections

  ! Whether the type x (aliases followed) needs an even address: the kinds %74 %75 %77 (guess: WORD, LONG and a
    record or array of them). !
  needalign PROCEDURE (x WORD) RETURNS (r BYTE)
  LOCAL
    t BYTE
  ENTRY
    r := FALSE
    t := basetype2(x)
    IF t
      CASE %74 %75 %77 THEN r := TRUE
    FI
  END needalign

  ! The address a made even when the type b needs it (needalign). !
  alignpc PROCEDURE (a WORD, b WORD) RETURNS (r WORD)
  ENTRY
    r := a
    IF a AND 1 <> 0 ANDIF needalign(b) <> 0 THEN r += 1 FI
  END alignpc

  ! Writes the signature of the intermediate file (s8k2). !
  putsig PROCEDURE (lu BYTE)
  LOCAL
    c WORD
    r BYTE
  ENTRY
    c, r := put(lu, #s8k2[0], SIZEOF s8k2 - 2)
  END putsig

  ! A dummy instruction of 4 bytes (record %16 0) after an error. !
  dummyins PROCEDURE
  ENTRY
    advpc(4)
    outcw(%16, 0)
  END dummyins

  ! Whether the distance d fits the short form: -254..256 for JPR (%DA, JR), -4092..4098 for CALLR (CALR). !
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
