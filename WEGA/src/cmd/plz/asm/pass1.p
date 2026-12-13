! pass1.p: /bin/as 0x2c6a..0x3212 (PLZ/SYS), the first module of the overlay of pass 1, and the global data of pass 1
  (0x59f4..0x5bae; ovbase is the address the loader of pass 2 reads its data to): pass1 (the order of pass 1), the
  index of a symbol, init (the permanent names into the hashtab), the section symbols NAME_P and NAME_D, some tests of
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
  iputbyte PROCEDURE (BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  ifilebuf ARRAY [256 BYTE]
  ifilecount WORD
  RET_BYTE WORD
  RCODE BYTE
  verbose BYTE
  fflag BYTE
  nextpos WORD
  symptr PSYM
  hashtab ARRAY [2039 WORD]
  sectab ARRAY [15 SECT]
  symaddr PROCEDURE (WORD) RETURNS (PSYM)
  addsymbol PROCEDURE (^BYTE) RETURNS (WORD)
  find PROCEDURE (^BYTE) RETURNS (WORD WORD)
  error PROCEDURE (BYTE)
  nextch PROCEDURE
  gettok PROCEDURE
  advance PROCEDURE
  dummy1 PROCEDURE
  copy PROCEDURE (^BYTE ^BYTE WORD)
  findbasetype PROCEDURE (WORD) RETURNS (BYTE)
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
  typ BYTE := TRUE
  tok BYTE := TRUE
  sflags BYTE := TRUE
  lflags BYTE := 2
  tvalhi WORD := TRUE
  slocation WORD := TRUE
  nexttyp BYTE := TRUE
  nexttok BYTE := TRUE
  nextsflags BYTE := TRUE
  nextsection WORD := TRUE
  nextslocation WORD := TRUE
  condcode BYTE
  cndlevel WORD
  cpbid WORD
  cplid WORD
  cpwid WORD
  curid WORD
  curprocid WORD
  cursym PSYM
  datasectid WORD
  deflabfound BYTE
  dolabelid WORD
  emptybrks BYTE
  x5a30 WORD
  eols WORD
  endopbufptr WORD
  x5a36 BYTE := 'R'
  x5a38 WORD
  x5a3a WORD
  x5a3c WORD
  x5a3e WORD
  x5a40 WORD
  lastlabelid WORD
  lastlocal WORD
  lastopbufptr WORD
  lastopr BYTE
  lastpsym WORD
  lc WORD
  listoff BYTE
  localdecl BYTE
  x5a50 BYTE
  locflag BYTE
  locmode BYTE
  longval WORD
  x5a56 WORD
  initmode BYTE
  modid WORD
  nexteols WORD
  nextid WORD := 2
  nextloc WORD := 999
  pnval PW
  noerror BYTE := TRUE
  nostars BYTE
  nxt_ch BYTE := TRUE
  x5a68 WORD
  oprexprflag BYTE
  progsectid WORD
  x5a6e WORD
  regsectid WORD
  sameflag BYTE := TRUE
  savesc BYTE := 1
  sc BYTE := TRUE
  x5a75 BYTE
  ptval PW
  sectdefault BYTE := TRUE
  seencode BYTE
  sflag BYTE
  stararray BYTE
  x5a7c WORD := 1
  symtab_top WORD := %7FFF
  x5a80 WORD := TRUE
  x5a82 WORD := 2
  pwtab PW
  errmsg ARRAY [* BYTE] := 'ERROR '
  opbuffer ARRAY [128 BYTE]
  oprbuf ARRAY [6 BYTE]
  tokbuf BYTE
  toktext ARRAY [127 BYTE]
  endopbuf ^BYTE := #opbuffer[127]
  endopr ^BYTE := #oprbuf[5]
  opbufptr ^BYTE := #opbuffer[0]
  oprptr ^BYTE := #oprbuf[0]
  tokstr ^BYTE := #tokbuf

INTERNAL
  s8k2 ARRAY [* BYTE] := 's8k2,%R'

GLOBAL

  ! The order of pass 1: the command line, the memory, the body of the source (pbody), jumpall, record 3 (the end)
    and the rest of ifilebuf to the intermediate file, "Pass 1 complete" with -v. !
  pass1 PROCEDURE (cmd ^BYTE)
  ENTRY
    scan := cmd
    cmdline
    newmem
    pbody
    jumpall
    iputbyte(3)
    RET_BYTE, RCODE := put(7, #ifilebuf[0], ifilecount)
    IF verbose = TRUE THEN RET_BYTE, RCODE := PUTSEQ(2, #p1msg[0], 16) FI
  END pass1

  ! The symbol index of an address (the inverse of symaddr). !
  symidx PROCEDURE (p ^BYTE) RETURNS (n WORD)
  ENTRY
    n := (WORD p - WORD #wtab[0] + 1) / 2
  END symidx

  ! Enters the permanent symbols (symtab.s) into the hashtab and gives the predefined ones their values; lastpsym,
    nextpos. !
  init PROCEDURE
  LOCAL
    i WORD
    v WORD
    slot WORD
    h WORD
    a WORD
    b WORD
  ENTRY
    cpbid := symidx(#sCPB[0])
    cplid := symidx(#sCPL[0])
    cpwid := symidx(#sCP[0])
    progsectid := symidx(#symhead[0])
    regsectid := symidx(#symhead[1])
    datasectid := symidx(#symhead[2])
    symtab_top := symidx(#symfree[382]) - (8 + 1) / 2
    ptval := #tvalhi
    pnval := #nextsection
    i := 0
    DO
      IF i = 2039 THEN EXIT FI
      hashtab[i] := 0
      i += 1
    OD
    i := 0
    DO
      IF i >= 15 THEN EXIT FI
      sectab[i].a := %FFFF
      sectab[i].c := 0
      sectab[i].b := 0
      sectab[i].f := 0
      sectab[i].d := 0
      sectab[i].e := 0
      i += 1
    OD
    v := 1
    nextpos := symidx(#permsym[0])
    curid := nextpos
    DO
      dummy1
      cursym := symaddr(curid)
      IF cursym^.kind = '|' THEN EXIT FI
      h, slot := find(#cursym^.len)
      IF h = 1 THEN
        error(TRUE)
        EXIT
      FI
      IF cursym^.kind = %51 ORIF cursym^.kind = %83 ORIF cursym^.kind = '^' THEN
        IF cursym^.kind = '^' ANDIF fflag = 0 THEN EXIT FI
        IF cursym^.vhi = 0 THEN
          cursym^.vlo := a
          cursym^.vhi := b
        ELSE
          cursym^.vlo := v
          b := cursym^.vhi
          a := v
          v += cursym^.vhi
        FI
      FI
      hashtab[slot] := curid
      curid += (WORD cursym^.len AND %FF7F + 8 + 1) / 2
    OD
    lastpsym := curid
    nextpos := curid
    pwtab := #wtab[0]
    pwtab^ := curid
    IF UNIX = 0 THEN
      sectab[0].a := progsectid
      sectab[0].e := 0
      sectab[1].a := regsectid
      sectab[1].e := 2
      sectab[2].a := datasectid
      sectab[2].e := 1
    FI
    nextch
    gettok
    advance
  END init

  ! The two predefined sections, named after the module (the current token): name_P (code, section 0) and name_D
    (data, section 1); the end of the symbol space (symtab_top) in the stack area. !
  sections PROCEDURE
  LOCAL
    buf ARRAY [128 BYTE]
    p ^BYTE
    n c BYTE
  ENTRY
    IF UNIX = 1 THEN
      symptr := symaddr(curid)
      copy(#symptr^.len, #buf[0], WORD (symptr^.len + 1))
      IF buf[1] >= 'a' ANDIF buf[1] <= 'z' THEN c := %20 ELSE c := 0 FI
      p := #buf[0]
      buf[0] += 2
      n := buf[0]
      buf[n - 1] := '_'
      buf[n] := c + 'P'
      curid := addsymbol(p)
      symptr := symaddr(curid)
      symptr^.attr := 4
      symptr^.vhi := 0
      sectab[0].a := curid
      sectab[0].e := 0
      buf[n] := c + 'D'
      curid := addsymbol(p)
      symptr := symaddr(curid)
      symptr^.attr := 4
      symptr^.vhi := 1
      sectab[1].a := curid
      sectab[1].e := 1
      curid := modid
    FI
    symtab_top := symidx(#stack[6430]) - (8 + 1) / 2
  END sections

  ! Whether the type x (aliases followed) needs an even address: the kinds %74 %75 %77 (guess: WORD, LONG and a
    record or array of them). !
  needalign PROCEDURE (x WORD) RETURNS (r BYTE)
  LOCAL
    t BYTE
  ENTRY
    r := FALSE
    t := findbasetype(x)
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

  ! A dummy asminstruction of 4 bytes (record %16 0) after an error. !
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
