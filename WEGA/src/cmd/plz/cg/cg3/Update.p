! Update.p: /usr/lib/plzcg3 0x7e44..0x80bc (PLZ/SYS), its data 0x7400..0x743c: what the object file gets at its end:
  addresses of procedures, statement tables, sizes !

update MODULE

CONSTANT
  LUOBJ := 5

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
  putbuf PROCEDURE (BYTE PB WORD)
  getbuf PROCEDURE (BYTE PB WORD)
  seek PROCEDURE (BYTE WORD WORD SHORT_INTEGER)
  fatal PROCEDURE (BYTE)
  segment BYTE
  datapos WORD
  codepos WORD
  linetabs PLTAB
  globprocs PLNK
  procs PPTAB
  nprocs BYTE
  curtab PLTAB
  curline BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Update.p%T1.1 11/05/81 12:44:55 - 87wega3.2c.%00'
  rec6 ARRAY [4 BYTE]
  rec6hi BYTE
  rec6lo BYTE
  rec5 ARRAY [3 BYTE]
  rec5hi BYTE
  rec5lo BYTE

GLOBAL

  initstmts PROCEDURE
  ENTRY
    curtab := linetabs
    curline := 0
  END initstmts

  putglobs PROCEDURE
  LOCAL
    p PLNK
    k WORD
    adr WORD
  ENTRY
    p := globprocs
    DO
      IF p = NIL THEN EXIT FI
      seek(LUOBJ, 0, p^.pos, 0)
      getbuf(LUOBJ, #rec6[0], 6)
      k := WORD rec6hi * %0100 + WORD rec6lo
      IF WORD nprocs < k ORIF k = 0 THEN fatal(190) FI
      adr := procs^[k - 1].adr
      rec6lo := BYTE adr
      rec6hi := BYTE (adr / %0100)
      seek(LUOBJ, 0, p^.pos, 0)
      putbuf(LUOBJ, #rec6[0], 6)
      p := p^.next
    OD
  END putglobs

  putlines PROCEDURE
  LOCAL
    p PLTAB
  ENTRY
    p := linetabs
    DO
      IF p = NIL THEN EXIT FI
      seek(LUOBJ, 0, p^.pos, 0)
      putbuf(LUOBJ, PB #p^.tab[0], 4 * WORD p^.n)
      p := p^.next
    OD
  END putlines

  putsizes PROCEDURE (code WORD, data WORD) RETURNS (r WORD)
  LOCAL
    hi BYTE
    lo BYTE
  ENTRY
    seek(LUOBJ, 0, datapos, 0)
    getbuf(LUOBJ, #rec5[0], 5)
    rec5lo := BYTE data
    rec5hi := BYTE (data / %0100)
    seek(LUOBJ, 0, datapos, 0)
    putbuf(LUOBJ, #rec5[0], 5)
    r := data
    seek(LUOBJ, 0, codepos, 0)
    getbuf(LUOBJ, #rec5[0], 5)
    rec5lo := BYTE code
    rec5hi := BYTE (code / %0100)
    seek(LUOBJ, 0, codepos, 0)
    putbuf(LUOBJ, #rec5[0], 5)
    IF segment = 1 THEN
      seek(LUOBJ, 0, 4, 0)
    ELSE
      seek(LUOBJ, 0, 2, 0)
    FI
    lo := BYTE (data + code)
    hi := BYTE ((data + code) / %0100)
    putbuf(LUOBJ, #hi, 2)
  END putsizes

END update
