! pass2.p: /lib/as2 and /lib/asz2 0x2d5e..0x362c (PLZ/SYS), module pass2 of the overlay of pass 2 (u8as: e.pass2.),
  with its data 0x5eb8..0x5f76: the location counter, the errors of a line, the main loop over the records of the
  intermediate file (translate, pass2), the error lines of the listing (outputerrpc) !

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
  zero PROCEDURE RETURNS (WORD)
  putch PROCEDURE (BYTE BYTE)
  putdec PROCEDURE (BYTE INTEGER)
  puthex PROCEDURE (BYTE WORD)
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
  oputldword PROCEDURE (BYTE BYTE WORD)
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
  transjprinst PROCEDURE RETURNS (WORD)
  plineb ARRAY [48 BYTE]
  ERRCNT WORD
  ifilecount WORD
  mlist BYTE
  pcprnt BYTE
  print BYTE
  sectab ARRAY [15 SECT]
  objcount WORD
  locntr WORD
  listcol BYTE
  errflg BYTE
  instrerrflg BYTE
  listflag BYTE
  lastline BYTE
  readiline BYTE
  currentsection BYTE
  currentarea BYTE
  errorbuffer ARRAY [20 BYTE]
  errpcbuffer ARRAY [20 WORD]
  errcount BYTE
  endseg BYTE
  initlimit BYTE
  newline BYTE
  stmtcol BYTE
  ttyflag BYTE
  bexflag BYTE
  onelineflag BYTE
  onelncount BYTE
  pageflag BYTE
  repflag BYTE
  offsetpart ARRAY [10 REC]

GLOBAL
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
  bvalflg BYTE
  forceflg BYTE
  addrmode BYTE
  savlocntr WORD
  savflg BYTE
  x5ef7 ARRAY [* BYTE] := '             **** ERROR '

GLOBAL
  outputlocntr PROCEDURE (k BYTE, w WORD)
  ENTRY
    IF x5ec2 <> 0 ORIF k <> addrmode ORIF w <> locntr THEN
      x5ec2 := 0
      locntr := w
      addrmode := k
      IF savflg = 0 THEN
        savflg := TRUE
        savlocntr := w
      FI
      IF addrmode = 'A' THEN oputlocnt(%11, locntr) ELSE oputlocnt(%10, locntr) FI
    FI
  END outputlocntr

  forcelocntr PROCEDURE
  LOCAL
    save BYTE
  ENTRY
    IF forceflg = TRUE THEN
      save := currentarea
      currentarea := x5eef
      listlocntr
      currentarea := save
    FI
  END forcelocntr

  saverror PROCEDURE (c BYTE)
  LOCAL
    i BYTE
  ENTRY
    i := 0
    errflg := TRUE
    IF c <> TRUE ANDIF pcprnt = 0 THEN
      DO
        IF errorbuffer[i] = c ORIF i = errcount THEN EXIT FI
        i += 1
      OD
    ELSE
      i := errcount
    FI
    IF errcount < 20 ANDIF i = errcount THEN
      errorbuffer[errcount] := c
      errpcbuffer[errcount] := zero
      errcount += 1
    FI
  END saverror

  instructiontag PROCEDURE (w WORD)
  ENTRY
    translateinstr(w)
    IF newline = 0 THEN
      IF bexflag = 0 THEN listcr(1) FI
    ELSE
      nextline
      x5ebe := 0
    FI
  END instructiontag

  errortag PROCEDURE
  ENTRY
    saverror(getifilebyte)
  END errortag

  getinitag PROCEDURE
  ENTRY
    x5ec0 := #offsetpart[0]
    initop(x5ec0)
    IF gettag(x5ec3, x5ec0) = 0 THEN FI
    IF x5ec0^.kind
    CASE %31 THEN outputlocntr('R', x5ec0^.f4)
    CASE %30 THEN outputlocntr('A', x5ec0^.f4)
    CASE %32 THEN
      x5ebe := TRUE
      forceflg := 0
      sectioncheck
      putlistbyte(%32, BYTE x5ec0^.f4)
      oputldbyte(%32, x5ec0^.b6, BYTE x5ec0^.f4)
    CASE %34 THEN
      x5ebe := TRUE
      forceflg := 0
      sectioncheck
      putlistword(%34, x5ec0^.f4)
      oputldword(%34, x5ec0^.b6, x5ec0^.f4)
    CASE %36 THEN
      x5ebe := TRUE
      forceflg := 0
      sectioncheck
      putlistlong(%36, x5ec0^.f2, x5ec0^.f4)
      oputldlong(%36, 0, x5ec0^.f2, x5ec0^.f4)
    ELSE
      forcelocntr
      saverror(%FE)
    FI
  END getinitag

  translate PROCEDURE
  LOCAL
    n BYTE
    w WORD
  ENTRY
    instrerrflg := 0
    DO
      x5ec3 := getifilebyte
      IF x5ec3
      CASE %1B THEN errortag
      CASE %15 %1A THEN
        forcelocntr
        IF x5ec3 = %15 THEN x5ebc := getifileword FI
        IF newline = 0 THEN
          IF x5ebe = TRUE ANDIF bexflag = 0 THEN listcr(1) FI
          x5ebc -= 1
          IF errflg = TRUE THEN
            listerrors
            errflg := 0
          FI
        FI
        newline := TRUE
        x5ebe := 0
        IF x5ec3 = %15 ANDIF onelineflag = TRUE THEN
          IF WORD onelncount > x5ebc THEN
            onelncount -= BYTE x5ebc
          ELSE
            listline(x5ebc - WORD onelncount)
            onelineflag := 0
            onelncount := 0
          FI
        ELSE
          IF x5ec3 = %15 THEN
            listline(x5ebc)
          ELSE
            listline(1)
            onelineflag := TRUE
            onelncount += 1
          FI
        FI
      CASE %1C %2A THEN
        forceflg := TRUE
        w := getifileword
        IF x5ec3 = %2A THEN w += sectab[currentsection].i FI
        x5eef := currentarea
        savflg := TRUE
        savlocntr := w
      CASE %16 THEN
        sectioncheck
        forcelocntr
        w := getifileword
        instructiontag(w)
        IF endseg = TRUE THEN
          endseg := 0
          oputendmod
          EXIT
        FI
      CASE %27 THEN
        w := transjprinst
        sectioncheck
        forcelocntr
        instructiontag(w)
        IF endseg = TRUE THEN
          endseg := 0
          oputendmod
          EXIT
        FI
      CASE %2B THEN sectab[getifilebyte].i := 0
      CASE %03 THEN
        forcelocntr
        dumpinit
        oputendmod
        EXIT
      CASE %0F THEN
        x5ec2 := TRUE
        currentsection := getifilebyte
        x5eb8 := findsymbol(sectab[currentsection].a)
        currentarea := BYTE x5eb8^.f4
        oputbegsec(currentsection)
      CASE %19 THEN
        x5ec3 := getifilebyte
        IF x5ec3
        CASE 0 THEN listflag := 0
        CASE %40 THEN listflag := TRUE
        CASE 1 THEN
          ttyflag := 0
          stmtcol := %13
          IF UNIX = 0 THEN initlimit := %0D ELSE initlimit := %0F FI
        CASE %41 THEN
          ttyflag := TRUE
          stmtcol := %0F
          IF UNIX = 0 THEN initlimit := 8 ELSE initlimit := %0A FI
        CASE 2 THEN bexflag := 0
        CASE %42 THEN bexflag := TRUE
        CASE %80 THEN pageflag := TRUE
        FI
      CASE %0C THEN oputmess
      CASE %1D THEN
        x5ebe := TRUE
        sectioncheck
        getoperand(0)
        bvalflg := TRUE
        p518c(0)
        bvalflg := 0
      CASE %1E THEN
        x5ebe := TRUE
        sectioncheck
        getoperand(0)
        getwordfield(0)
      CASE %1F THEN
        x5ebe := TRUE
        sectioncheck
        getoperand(0)
        p5398(0)
      CASE %41 THEN
        x5ebe := TRUE
        sectioncheck
        x5ec3 := getifilebyte
        n := getifilebyte
        DO
          n := getifilebyte
          oputldbyte(%32, 0, n)
          putlistbyte(%32, n)
          x5ec3 -= 1
          IF x5ec3 = 0 THEN EXIT FI
        OD
      CASE %13 THEN
        x5ebf := bexflag
        bexflag := TRUE
      CASE %12 THEN
        bexflag := x5ebf
        x5ebe := 0
      CASE %40 THEN
        n := getifilebyte
        oputrep(n)
        repflag := TRUE
      ELSE
        getinitag
      FI
    OD
  END translate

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
END pass2
