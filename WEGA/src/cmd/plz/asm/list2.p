! list2.p: /lib/as2 0x7682..0x7dc2 (PLZ/SYS), the sixth module of the overlay of pass 2 of as2, with its data
  0x65ea..0x660e: the files of pass 2 opened (inip2f), the listing: a character (listch), hex bytes and words, the
  line number, new iputeols and pages, the source iputeols copied from unit 4 (listline), the columns of the address and of
  the object code (putlist and the callers putlistbyte, putlistword, putlistlong). !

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
  outputerrpc PROCEDURE (BYTE WORD)
  ofilerr PROCEDURE (BYTE)
  readfile PROCEDURE (BYTE ^BYTE WORD)
  putlfilebyte PROCEDURE (BYTE)
  diskeror PROCEDURE (BYTE BYTE)
  secwarntest PROCEDURE
  outputsec PROCEDURE
  plineb ARRAY [48 BYTE]
  lstfnb ARRAY [71 BYTE]
  objfnb ARRAY [73 BYTE]
  relfnb ARRAY [71 BYTE]
  ifilebuf ARRAY [256 BYTE]
  ifileflg BYTE
  mlist BYTE
  print BYTE
  obj BYTE
  errorbuffer ARRAY [20 BYTE]
  errpcbuffer ARRAY [20 WORD]
  errcount BYTE
  errflg BYTE
  locntr WORD
  initcount BYTE
  initlimit BYTE
  listcol BYTE
  newline BYTE
  stmtnum WORD
  stmtcol BYTE
  ttyflag BYTE
  listflag BYTE
  bexflag BYTE
  pageflag BYTE
  repflag BYTE
  lastline BYTE
  readiline BYTE
  forceflg BYTE
  savlocntr WORD
  savflg BYTE

GLOBAL
  x65ea ARRAY [4 BYTE] := [' ' ' ' ' ' ' ']
  x65ee WORD

GLOBAL
  inip2f PROCEDURE
  ENTRY
    IF mlist = TRUE THEN fopen(5, #lstfnb[0], 1) FI
    IF obj = TRUE THEN fopen(6, #objfnb[0], 1) FI
    fopen(8, #relfnb[0], 1)
    IF ifileflg = TRUE THEN
      IF SEEK(7, 0, 0, 0) <> %80 THEN ofilerr(%0E) FI
      readfile(7, #ifilebuf[0], %100)
    FI
    IF SEEK(4, 0, 0, 0) <> %80 THEN ofilerr(%0C) FI
  END inip2f

  listch PROCEDURE (c BYTE)
  ENTRY
    IF listflag = TRUE THEN
      IF mlist = TRUE THEN putlfilebyte(c) FI
      IF print = TRUE THEN putch(3, c) FI
    FI
    listcol += 1
  END listch

  listbyte PROCEDURE (b BYTE)
  LOCAL
    p ^BYTE
    n BYTE
  ENTRY
    p, n := convert(WORD (b / 16), 16)
    listch(p^)
    p, n := convert(WORD (b AND %0F), 16)
    listch(p^)
  END listbyte

  listword PROCEDURE (w WORD)
  ENTRY
    listbyte(BYTE (w / 256))
    listbyte(BYTE (w AND %FF))
  END listword

  listdecword PROCEDURE (v WORD, f BYTE)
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
      listch(x65ea[i])
      IF f = 0 THEN plineb[i] := x65ea[i] FI
      x65ea[i] := ' '
      i += 1
      IF i = 4 THEN EXIT FI
    OD
  END listdecword

  listcr PROCEDURE (n WORD)
  ENTRY
    IF n <> 0 ANDIF (n <> 1 ORIF listcol <> 0) THEN
      DO
        listch(CR)
        listcol := 0
        n -= 1
        IF n = 0 THEN EXIT FI
      OD
      initcount := 0
    FI
  END listcr

  outputerror PROCEDURE (c BYTE)
  ENTRY
    outputerrpc(c, zero)
  END outputerror

  getsourcechar PROCEDURE RETURNS (c BYTE)
  LOCAL
    n WORD
    RCODE BYTE
  ENTRY
    n, RCODE := get(4, #c, 1)
    IF RCODE = %C9 THEN
      c := CR
    ELSE
      IF RCODE <> %80 THEN diskeror(4, RCODE) FI
    FI
  END getsourcechar

  listerrors PROCEDURE
  LOCAL
    i BYTE
  ENTRY
    i := 0
    DO
      IF i >= errcount THEN EXIT FI
      outputerrpc(errorbuffer[i], errpcbuffer[i])
      i += 1
    OD
    errcount := 0
  END listerrors

  listline PROCEDURE (n WORD)
  LOCAL
    s BYTE
  ENTRY
    dummy2
    IF n <> 0 THEN
      IF readiline = 0 THEN
        IF n <> %FFFF THEN
          IF errflg = 0 THEN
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
            IF getsourcechar = CR THEN EXIT FI
          OD
          x65ee -= 1
          stmtnum += 1
        OD
        IF x65ee = 0 THEN RETURN FI
        x65ee := 0
      FI
      DO
        IF listcol > stmtcol THEN
          listch(CR)
          listcol := 0
        FI
        IF pageflag = TRUE ANDIF listflag = TRUE THEN
          listch(%0C)
          listcol -= 1
          listflag := 0
        ELSE
          pageflag := 0
        FI
        DO
          IF listcol = stmtcol THEN EXIT FI
          listch(' ')
        OD
        IF ttyflag = 0 THEN
          listdecword(stmtnum, 0)
          listch(' ')
        ELSE
          s := listflag
          listflag := 0
          listdecword(stmtnum, 0)
          listflag := s
          listch(' ')
        FI
        stmtnum += 1
        plineb[4] := ' '
        lastline := 5
        DO
          s := getsourcechar
          listch(s)
          IF lastline < %85 THEN
            plineb[lastline] := s
            lastline += 1
          FI
          IF s = CR THEN EXIT FI
        OD
        IF errflg = TRUE THEN
          errflg := 0
          listerrors
        FI
        listcol := 0
        secwarntest
        n -= 1
        IF n = 0 THEN EXIT FI
      OD
      IF pageflag = TRUE THEN
        pageflag := 0
        listflag := TRUE
      FI
      initcount := 0
    FI
  END listline

  listlocntr PROCEDURE
  ENTRY
    IF (newline = TRUE ORIF bexflag = 0) ANDIF listcol = 0 THEN
      outputsec
      IF savflg = TRUE THEN listword(savlocntr) ELSE listword(locntr) FI
      listch(' ')
    FI
    forceflg := 0
    savflg := 0
  END listlocntr

  nextline PROCEDURE
  ENTRY
    initcount := 0
    IF newline = TRUE THEN
      listline(1)
      newline := 0
    ELSE
      listcr(1)
    FI
  END nextline

  putlist PROCEDURE (op BYTE, hi WORD, lo WORD, n BYTE)
  ENTRY
    IF initlimit - n < initcount ORIF savflg = TRUE THEN
      nextline
      listlocntr
    FI
    IF newline <> 0 ORIF bexflag <> TRUE THEN
      IF op = %40 THEN
        listch('.')
        listch('.')
        listch('.')
        initcount := initlimit
      ELSE
        IF n = 4 THEN
          listbyte(BYTE lo)
        ELSE
          IF n = %0A THEN listword(hi) FI
          listword(lo)
        FI
      FI
      IF op
      CASE %32 %34 %36 %40 THEN listch(' ')
      CASE %33 %35 %37 %24 THEN listch(%27)
      CASE %23 THEN listch('*')
      FI
      listch(' ')
      initcount := initcount + n
    FI
  END putlist

  putlistbyte PROCEDURE (c BYTE, b BYTE)
  ENTRY
    IF initcount = 0 THEN listlocntr FI
    putlist(c, 0, WORD b, 4)
    locntr += 1
    IF repflag = TRUE THEN
      repflag := 0
      putlist(%40, 0, 0, 6)
    FI
  END putlistbyte

  putlistword PROCEDURE (c BYTE, w WORD)
  ENTRY
    IF initcount = 0 THEN listlocntr FI
    putlist(c, 0, w, 6)
    locntr += 2
    IF repflag = TRUE THEN
      repflag := 0
      putlist(%40, 0, 0, 6)
    FI
  END putlistword

  putlistlong PROCEDURE (c BYTE, hi WORD, lo WORD)
  ENTRY
    IF initcount = 0 THEN listlocntr FI
    putlist(%34, 0, hi, 6)
    locntr += 2
    IF initcount = 0 THEN listlocntr FI
    putlist(c, 0, lo, 6)
    locntr += 2
    IF repflag = TRUE THEN
      repflag := 0
      putlist(%40, 0, 0, 6)
    FI
  END putlistlong

  dumpinit PROCEDURE
  ENTRY
    IF initcount > 0 THEN nextline FI
    newline := TRUE
  END dumpinit
END list2
