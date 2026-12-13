! io2.p: /lib/as2 0x7dc2..0x8108 (PLZ/SYS), the seventh module of the overlay of pass 2 of as2, with its data
  0x660e..0x669a: the I/O of pass 2: the errors of a unit (diskeror), open, get, put and seek with their checks, the
  intermediate file read by bytes and words (getifilebyte, getifileword), the listing buffer (unit 5), and small procedures the
  other modules call (some empty here, used by the variant of asz2). !

io2 MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

EXTERNAL
  fatal PROCEDURE (BYTE)
  OPEN PROCEDURE (BYTE ^BYTE BYTE WORD) RETURNS (BYTE)
  get PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  saverror PROCEDURE (BYTE)
  collectopcode PROCEDURE (WORD BYTE)
  oputldword PROCEDURE (BYTE BYTE WORD)
  putlistword PROCEDURE (BYTE WORD)
  iolun BYTE
  ioerrn BYTE
  ifilebuf ARRAY [256 BYTE]
  ifilecount WORD
  ifileflg BYTE
  instrerrflg BYTE
  endofile BYTE
  initlimit BYTE
  bitcount BYTE

GLOBAL
  lfilebuf ARRAY [128 BYTE]
  lfilecount WORD

GLOBAL
  diskeror PROCEDURE (lu BYTE, RCODE BYTE, code BYTE)
  ENTRY
    iolun := lu
    ioerrn := RCODE
    fatal(code)
  END diskeror

  openfile PROCEDURE (lu BYTE, name ^BYTE, mode BYTE, x WORD)
  LOCAL
    RCODE BYTE
  ENTRY
    RCODE := OPEN(lu, name, mode, x)
    IF RCODE <> %80 THEN diskeror(lu, RCODE, 1) FI
  END openfile

  readfile PROCEDURE (lu BYTE, p ^BYTE, n WORD)
  LOCAL
    RCODE BYTE
    RET_BYTE WORD
  ENTRY
    endofile := 0
    RET_BYTE, RCODE := get(lu, p, n)
    IF RCODE = %C9 THEN
      endofile := TRUE
    ELSE
      IF RCODE <> %80 THEN diskeror(lu, RCODE, 2) FI
    FI
  END readfile

  writefile PROCEDURE (lu BYTE, p ^BYTE, n WORD)
  LOCAL
    RCODE BYTE
    RET_BYTE WORD
  ENTRY
    RET_BYTE, RCODE := put(lu, p, n)
    IF RCODE <> %80 THEN diskeror(lu, RCODE, 3) FI
  END writefile

  seekfile PROCEDURE (lu BYTE, w WORD)
  LOCAL
    RCODE BYTE
  ENTRY
    RCODE := SEEK(lu, 0, w, 0)
    IF RCODE
    CASE %80 %C9 THEN
    ELSE
      diskeror(lu, RCODE, 4)
    FI
  END seekfile

  putifilebyte PROCEDURE (c BYTE)
  ENTRY
    ifilebuf[ifilecount] := c
    ifilecount += 1
    IF ifilecount = %100 THEN
      writefile(7, #ifilebuf[0], %100)
      ifilecount := 0
      ifileflg := TRUE
    FI
  END putifilebyte

  putlfilebyte PROCEDURE (c BYTE)
  ENTRY
    lfilebuf[lfilecount] := c
    lfilecount += 1
    IF lfilecount = %80 THEN
      writefile(5, #lfilebuf[0], %80)
      lfilecount := 0
    FI
  END putlfilebyte

  flushlfile PROCEDURE
  ENTRY
    writefile(5, #lfilebuf[0], lfilecount)
  END flushlfile

  getifilebyte PROCEDURE RETURNS (c BYTE)
  ENTRY
    IF ifilecount = %100 THEN
      readfile(7, #ifilebuf[0], %100)
      ifilecount := 0
    FI
    c := ifilebuf[ifilecount]
    ifilecount += 1
  END getifilebyte

  getifileword PROCEDURE RETURNS (w WORD)
  ENTRY
    w := WORD getifilebyte * 256
    w := WORD getifilebyte + w
  END getifileword

  sectioncheck PROCEDURE
  ENTRY
  END sectioncheck

  secwarntest PROCEDURE
  ENTRY
  END secwarntest

  p805c PROCEDURE (a BYTE, b BYTE)
  ENTRY
  END p805c

  getnonabsolutebyte PROCEDURE (q WORD)
  ENTRY
    instrerrflg := TRUE
    saverror(%5D)
    collectopcode(0, 1)
  END getnonabsolutebyte

  outputcheck PROCEDURE (v WORD) RETURNS (r WORD)
  ENTRY
    r := v
    IF bitcount = TRUE THEN
      oputldword(%34, 0, v)
      putlistword(%34, v)
      bitcount := %0F
      r := 0
    FI
  END outputcheck

  outputsec PROCEDURE
  ENTRY
  END outputsec

  listinit PROCEDURE
  ENTRY
    initlimit := %0F
  END listinit
END io2
