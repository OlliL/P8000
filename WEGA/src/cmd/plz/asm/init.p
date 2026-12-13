! init.p: /bin/as 0x2cdc..0x30e8 (PLZ/SYS), module init of the overlay of pass 1 (u8as: e.init.o): the symbol table
  and the sections at the start (symidx, init: the permanent names into the hash; sections) !

init MODULE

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
  wtab ARRAY [2 WORD]
  symhead ARRAY [4 BYTE]
  permsym ARRAY [14 BYTE]
  sCP ARRAY [10 BYTE]
  sCPB ARRAY [12 BYTE]
  sCPL ARRAY [12 BYTE]
  symfree ARRAY [383 BYTE]
  stack ARRAY [6432 BYTE]
  tvalhi WORD
  nextsection WORD
  cpbid WORD
  cplid WORD
  cpwid WORD
  curid WORD
  cursym PSYM
  datasectid WORD
  lastpsym WORD
  modid WORD
  pnval PW
  progsectid WORD
  regsectid WORD
  ptval PW
  symtab_top WORD
  pwtab PW

GLOBAL
  ! The symbol index of an address (the inverse of symaddr). !
  symidx PROCEDURE (p ^BYTE) RETURNS (n WORD)
  ENTRY
    n := (WORD p - WORD #wtab[0] + 1) / 2
  END symidx

  ! Enters the permanent symbols (pst.s) into the hashtab and gives the predefined ones their values; lastpsym,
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
END init
