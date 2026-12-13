! p2main.p: /lib/as2 and /lib/asz2 0x2c6a..0x373c (PLZ/SYS), the first module of the overlay of pass 2, with the
  global data of pass 2 0x59f4..0x5f76: p2main (the order of pass 2, the summary of the errors), finishobj (the rest of
  the object buffer), the main loop over the records of the intermediate file, the error iputeols of the listing. !

p2main MODULE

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
  pass2 PROCEDURE
  transjprinst PROCEDURE RETURNS (WORD)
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

GLOBAL
  ovbase WORD := %8E38
  x59f6 ARRAY [* BYTE] := 'Assembly complete%R'
  x5a08 ARRAY [* BYTE] := '%R'
  x5a09 ARRAY [* BYTE] := '   0 error'
  x5a13 ARRAY [* BYTE] := 's%R%00'
  objbuffer ARRAY [128 BYTE]
  currentsection BYTE := 1
  currentarea BYTE := 1
  secwarn WORD
  objcount WORD
  errorbuffer ARRAY [20 BYTE]
  errpcbuffer ARRAY [20 WORD]
  errcount BYTE
  instrerrflg BYTE
  errflg BYTE
  experr BYTE
  endseg BYTE
  endofile BYTE
  locntr WORD
  list ARRAY [4 BYTE] := [%FF 0 0 %4F]
  initcount BYTE
  initlimit BYTE
  x5ae6 WORD
  listcol BYTE
  x5ae9 BYTE
  newline BYTE := TRUE
  x5aeb BYTE
  stmtnum WORD := 1
  stmtcol BYTE := %13
  bitcount BYTE := %0F
  sequencecount BYTE := 1
  ttyflag BYTE
  listflag BYTE := TRUE
  bexflag BYTE
  onelineflag BYTE
  onelncount BYTE
  pageflag BYTE
  repflag BYTE
  lastline BYTE
  readiline BYTE
  offsetpart ARRAY [10 REC]
  operandtype ARRAY [6 BYTE]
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
  bvalflg BYTE
  forceflg BYTE
  addrmode BYTE
  savlocntr WORD
  savflg BYTE
  x5ef7 ARRAY [* BYTE] := '             **** ERROR '

GLOBAL
  p2main PROCEDURE
  ENTRY
    inip2f
    listinit
    pass2
    listerrors
    putdec3(ERRCNT, #x5a09[0])
    IF ERRCNT = 1 THEN x5a13[0] := ' ' FI
    IF verbose <> 0 ORIF ERRCNT <> 0 THEN RET_BYTE, RCODE := PUTSEQ(2, #x5a08[0], 13) FI
    IF verbose <> 0 THEN RET_BYTE, RCODE := PUTSEQ(2, #x59f6[0], 18) FI
    IF mlist <> 0 THEN
      RET_BYTE, RCODE := PUTSEQ(5, #x5a08[0], 13)
      RET_BYTE, RCODE := PUTSEQ(5, #x59f6[0], 18)
    FI
    closeall
    quit(ERRCNT)
  END p2main

  finishobj PROCEDURE
  ENTRY
    IF UNIX <> 0 ORIF ovfflag <> 0 THEN RET_BYTE, RCODE := put(6, #objbuffer[0], objcount) FI
  END finishobj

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
END p2main
