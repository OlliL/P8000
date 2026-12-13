! pass2b.p: /lib/as2 and /lib/asz2 0x341e..0x373c (PLZ/SYS), the first module of the overlay of pass 2, with the
  global data of pass 2 0x59f4..0x5f76: p2main (the order of pass 2, the summary of the errors), finishobj (the rest of
  the object buffer), the main loop over the records of the intermediate file, the error iputeols of the listing. !

pass2b MODULE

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
  inip2f PROCEDURE
  listinit PROCEDURE
  listerrors PROCEDURE
  oputlocnt PROCEDURE (BYTE WORD)
  listlocntr PROCEDURE
  translateinstr PROCEDURE (WORD)
  listcr PROCEDURE (WORD)
  nextline PROCEDURE
  getifilebyte PROCEDURE RETURNS (BYTE)
  getifileword PROCEDURE RETURNS (WORD)
  initop PROCEDURE (PREC)
  gettag PROCEDURE (BYTE PREC) RETURNS (BYTE)
  sectioncheck PROCEDURE
  putlistbyte PROCEDURE (BYTE BYTE)
  oputldbyte PROCEDURE (BYTE BYTE BYTE)
  putlistword PROCEDURE (BYTE WORD)
  oputldword PROCEDURE (BYTE WORD BYTE)
  putlistlong PROCEDURE (BYTE WORD WORD)
  oputldlong PROCEDURE (BYTE BYTE WORD WORD)
  listline PROCEDURE (WORD)
  oputendmod PROCEDURE
  dumpinit PROCEDURE
  findsymbol PROCEDURE (WORD) RETURNS (PREC)
  oputbegsec PROCEDURE (BYTE)
  oputmess PROCEDURE
  getoperand PROCEDURE (BYTE)
  p518c PROCEDURE (BYTE)
  getwordfield PROCEDURE (BYTE)
  p5398 PROCEDURE (BYTE)
  oputrep PROCEDURE (BYTE)
  listch PROCEDURE (BYTE)
  oputmod PROCEDURE
  oputsyms PROCEDURE
  flushlfile PROCEDURE
  listdecword PROCEDURE (WORD BYTE)
  listword PROCEDURE (WORD)
  plineb ARRAY [48 BYTE]
  ERRCNT WORD
  ifilecount WORD
  mlist BYTE
  longtable ARRAY [4 BYTE]
  ovfflag WORD
  pcprnt BYTE
  print BYTE
  RCODE BYTE
  RET_BYTE WORD
  sectab ARRAY [15 SECT]
  shorttable ARRAY [4 BYTE]
  verbose BYTE
  translate PROCEDURE
  saverror PROCEDURE (BYTE)
  objcount WORD
  locntr WORD
  listcol BYTE
  errflg BYTE
  instrerrflg BYTE
  listflag BYTE
  lastline BYTE
  readiline BYTE
  x5ec2 BYTE
  x5ec4 BYTE
  x5ec5 ARRAY [42 BYTE]
  addrmode BYTE
  savlocntr WORD
  x5ef7 ARRAY [24 BYTE]
  currentsection BYTE

GLOBAL
  pass2 PROCEDURE
  ENTRY
    ifilecount := 0
    objcount := 0
    IF mlist <> 0 ORIF print <> 0 THEN readiline := TRUE ELSE readiline := 0 FI
    listcr(2)
    x5ec4 := 0
    DO
      listch(plineb[x5ec4])
      IF plineb[x5ec4] = CR THEN EXIT FI
      x5ec4 += 1
    OD
    x5ec4 := 0
    DO
      listch(x5ec5[x5ec4])
      x5ec4 += 1
      IF x5ec4 = 42 THEN EXIT FI
    OD
    listcol := 0
    oputmod
    oputsyms
    locntr := 0
    savlocntr := 0
    addrmode := 'R'
    x5ec2 := TRUE
    translate
    flushlfile
  END pass2

  outputerrpc PROCEDURE (code BYTE, line WORD)
  LOCAL
    i BYTE
    f BYTE
  ENTRY
    IF listflag = 0 THEN
      listflag := TRUE
      f := TRUE
    ELSE
      f := 0
    FI
    ERRCNT += 1
    IF readiline = 0 THEN listline(%FFFF) FI
    IF print = 0 ORIF f = TRUE THEN
      i := 0
      DO
        IF i >= lastline THEN EXIT FI
        putch(2, plineb[i])
        IF f = TRUE THEN listch(plineb[i]) FI
        i += 1
      OD
    FI
    i := 0
    DO
      listch(x5ef7[i])
      IF print = 0 THEN putch(2, x5ef7[i]) FI
      i += 1
      IF i = 24 THEN EXIT FI
    OD
    listdecword(WORD code, TRUE)
    IF code = TRUE ORIF pcprnt <> 0 THEN
      listch('/')
      listword(line)
    FI
    IF print = 0 THEN
      putdec(2, INTEGER code)
      IF code = TRUE ORIF pcprnt <> 0 THEN
        putch(2, '/')
        puthex(2, line)
      FI
      putch(2, CR)
    FI
    listcr(1)
    IF f = TRUE THEN listflag := 0 FI
    errflg := 0
  END outputerrpc

  transjprinst PROCEDURE RETURNS (r WORD)
  LOCAL
    p PSYM
    c BYTE
  ENTRY
    r := getifileword
    c := getifilebyte
    p := symaddr(r)
    IF p^.attr AND %80 <> 0 THEN
      p := symaddr(p^.vhi)
      sectab[currentsection].i += WORD (longtable[p^.grp] - shorttable[p^.grp])
      IF p^.attr = %DA THEN
        IF c = 1 THEN r := %B8 ELSE r := %B5 FI
      ELSE
        r := %27
      FI
    ELSE
      p := symaddr(p^.vhi)
      IF p^.attr = %DA THEN
        IF c = 1 THEN r := %BB ELSE r := %BA FI
      ELSE
        r := %29
      FI
    FI
  END transjprinst

  expressionerror PROCEDURE
  ENTRY
    instrerrflg := TRUE
    saverror(%6E)
  END expressionerror
END pass2b
