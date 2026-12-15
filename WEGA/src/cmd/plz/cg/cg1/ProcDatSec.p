! ProcDatSec.p: /usr/bin/plzcg 0x2d04..0x323c (PLZ/SYS), its data 0x618c..0x6206: the files; the data section of the Z
  code copied into the object file !

procdatsec MODULE

CONSTANT
  LUZ := 4
  RSECT := 4
  LUOBJ := 5
  RGLOB := 5
  LUTMP := 6
  RMISC := 7
  LULST := 8
  LUDBG := %0A
  RLINE := %0A
  RCASE := %0B
  RSW := %0F
  RBYTE := %20
  RWORD := %21
  RLONG := %22
  REXT := %23
  RREL := %25
  RNREP := %41
  ROFFS := %45

TYPE
  PB ^BYTE
  PLNK ^LNK
  LNK RECORD [pos WORD next PLNK]
  PAIR RECORD [val WORD adr WORD]
  PTAB ARRAY [64 PAIR]
  PLTAB ^LTAB
  LTAB RECORD [pos WORD next PLTAB n BYTE tab PTAB]
  PPTAB ^PTAB

EXTERNAL
  openin PROCEDURE (BYTE PB)
  openupd PROCEDURE (BYTE PB)
  openout PROCEDURE (BYTE PB)
  getzw PROCEDURE RETURNS (WORD)
  putow PROCEDURE (WORD)
  copyb PROCEDURE RETURNS (BYTE)
  copyw PROCEDURE RETURNS (WORD)
  copyn PROCEDURE (BYTE)
  where PROCEDURE RETURNS (WORD)
  alloc PROCEDURE (WORD BYTE) RETURNS (PPTAB)
  fatal PROCEDURE (BYTE)
  checkesc PROCEDURE
  copyname PROCEDURE (PB PB) RETURNS (PB PB)
  skipblanks PROCEDURE
  hasz PROCEDURE (PB) RETURNS (BYTE)
  setext PROCEDURE (PB PB)
  options PROCEDURE
  files ARRAY [11 PB]
  codesize WORD
  namebuf ARRAY [80 BYTE]
  adrsize BYTE
  optlist BYTE
  opttree BYTE
  optshare BYTE
  optverb BYTE
  optdebug BYTE
  newz BYTE
  linetabs PLTAB
  globprocs PLNK
  cmdptr PB
  nameptr PB
  extz ARRAY [3 BYTE]
  nameout ARRAY [6 BYTE]
  noext BYTE
  extl ARRAY [3 BYTE]
  extd ARRAY [3 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ProcDatSec.p%T1.1 11/05/81 11:57:24 - 87wega3.2c.%00'
  lastglob PLNK
  lasttab PLTAB

GLOBAL

  openall PROCEDURE (line PB)
  LOCAL
    last PB
  ENTRY
    optlist := 0
    opttree := 0
    optshare := 0
    optverb := 0
    optdebug := 0
    cmdptr := line
    nameptr := #namebuf[0]
    skipblanks
    options
    IF files[4] = NIL THEN fatal(1) FI
    IF hasz(files[4]) = 0 THEN setext(files[4], #extz[0]) FI
    openin(LUZ, files[4])
    openupd(LUTMP, NIL)
    IF files[5] = NIL THEN
      files[5] := nameptr
      last, nameptr := copyname(#nameout[0], nameptr)
    ELSE
      setext(files[5], #noext)
    FI
    openupd(LUOBJ, files[5])
    IF optlist = 1 ORIF opttree = 1 THEN
      IF files[8] = NIL THEN
        files[8] := nameptr
        last, nameptr := copyname(files[4], nameptr)
        setext(files[8], #extl[0])
      FI
      openout(LULST, files[8])
    FI
    IF optdebug = 1 THEN
      IF files[%0A] = NIL THEN
        files[%0A] := nameptr
        last, nameptr := copyname(files[4], nameptr)
        setext(files[%0A], #extd[0])
      FI
      openout(LUDBG, files[%0A])
    FI
  END openall

INTERNAL

  addglob PROCEDURE
  LOCAL
    p PLNK
  ENTRY
    p := PLNK alloc(RSECT, adrsize)
    p^.pos := where - 4
    p^.next := NIL
    IF globprocs = NIL THEN
      globprocs := p
    ELSE
      lastglob^.next := p
    FI
    lastglob := p
  END addglob

  ! A table of statement numbers: the addresses come in pass 3. !
  addlines PROCEDURE (n BYTE)
  LOCAL
    p PLTAB
    k BYTE
  ENTRY
    p := PLTAB alloc(WORD n * 4 + 6, adrsize)
    p^.pos := where
    p^.next := NIL
    p^.n := n
    k := 0
    DO
      IF k = n THEN EXIT FI
      p^.tab[k].val := getzw
      p^.tab[k].adr := getzw
      putow(0)
      putow(0)
      k += 1
    OD
    IF linetabs = NIL THEN
      linetabs := p
    ELSE
      lasttab^.next := p
    FI
    lasttab := p
  END addlines

GLOBAL

  procdata PROCEDURE
  LOCAL
    b BYTE
    n BYTE
    w WORD
    len BYTE
    kind WORD
    u1 WORD
    x WORD
  ENTRY
    globprocs := NIL
    linetabs := NIL
    DO
      checkesc
      IF copyb
      CASE RSW THEN
        b := copyb
        EXIT
      CASE RNREP THEN
        n := copyb
        IF copyb
        CASE RBYTE THEN
        CASE RWORD THEN
          n += n
        CASE RLONG THEN
          n := n * 4
        ELSE
          fatal(120)
        FI
        DO
          IF n = 0 THEN EXIT FI
          b := copyb
          n -= 1
        OD
      CASE RBYTE %40 THEN
        b := copyb
      CASE RWORD %10 ROFFS REXT THEN
        w := copyw
      CASE RLONG THEN
        w := copyw
        w := copyw
      CASE %43 %44 THEN
      CASE RREL THEN
        b := copyb
        w := copyw
      CASE RMISC THEN
        len := copyb
        copyn(len)
      CASE RCASE THEN
        len := copyb
        w := copyw
        w := copyw
        b := copyb
        IF b = %52 ORIF b = %62 THEN
          addlines((len - 5) / 4)
        ELSE
          copyn(len - 5)
        FI
      CASE RLINE THEN
        len := copyb
        w := copyw
        w := copyw
        b := copyb
        IF b = 0 THEN
          x := getzw
          IF x = %2F THEN x := %2E FI
          putow(x)
          copyn(len - 7)
        ELSE
          IF b = 1 THEN
            x := getzw
            IF newz = 1 THEN
              IF x AND %8000 <> 0 THEN x := x AND %BFFF FI
            ELSE
              IF x = %2C THEN x := %2B FI
              IF x > %37 THEN x := 0 FI
            FI
            putow(x)
            copyn(len - 7)
          ELSE
            copyn(len - 5)
          FI
        FI
      CASE RGLOB THEN
        len := copyb
        kind := copyw
        IF kind = 1 THEN addglob FI
        w := copyw
        b := copyb
        x := getzw
        IF newz = 1 THEN
          IF x AND %8000 <> 0 THEN x := x AND %BFFF FI
        ELSE
          IF x = %2C THEN x := %2B FI
          IF x > %37 THEN x := 0 FI
        FI
        putow(x)
        copyn(len - 7)
      ELSE
        fatal(121)
      FI
    OD
  END procdata

END procdatsec
