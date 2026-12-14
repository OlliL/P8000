! ifile.p: /bin/as 0x6468..0x6914 (PLZ/SYS), module ifile of the overlay of pass 1 (u8as: e.ifile.): the intermediate
  file: bytes, words and longs, the location counter, the instruction buffer, the pending new lines, the errors and
  warnings, the operator buffer !

ifile MODULE

CONSTANT
  TRUE := %FF
  FALSE := 0

TYPE
  PB ^BYTE
  LW ARRAY [2 WORD]
  PLW ^LW
  PW ^WORD
  SYM RECORD [kind attr BYTE vhi vlo WORD grp len BYTE]
  PSYM ^SYM
  ENT RECORD [a WORD b WORD c BYTE]

EXTERNAL
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)
  fatal PROCEDURE (BYTE)
  zero PROCEDURE RETURNS (WORD)
  putch PROCEDURE (BYTE BYTE)
  putstr PROCEDURE (BYTE ^BYTE WORD)
  putdec PROCEDURE (BYTE INTEGER)
  puthex PROCEDURE (BYTE WORD)
  oprexpr PROCEDURE RETURNS (BYTE)
  ifilebuf ARRAY [256 BYTE]
  ifilecount WORD
  ifileflg BYTE
  ioerrn BYTE
  iolun BYTE
  trace BYTE
  eols WORD
  endopbufptr WORD
  lastopbufptr WORD
  lastopr BYTE
  lc WORD
  locflag BYTE
  locmode BYTE
  nextloc WORD
#ifdef SHIPPED
  noerror BYTE
#else
  ! a WORD here, a BYTE in pass1.p: the compare reads nostars behind it and never holds !
  noerror WORD
#endif
  oprexprflag BYTE
  opbuffer ARRAY [128 BYTE]
  endopbuf PB
  endopr PB
  opbufptr PB
  oprptr PB
  jprflag BYTE

INTERNAL
  errtxt ARRAY [* BYTE] := 'ERROR '

GLOBAL
  ! Writes a byte to the intermediate file (unit 7) through ifilebuf: a full block of 256 bytes is written (fatal
    error 3 when that fails) and ifileflg set. !
  iputbyte PROCEDURE (c BYTE)
  LOCAL
    n WORD
  ENTRY
    iolun := 7
    ifilebuf[ifilecount] := c
    ifilecount := ifilecount + 1
    IF ifilecount = 256 THEN
      n, ioerrn := put(7, #ifilebuf[0], 256)
      IF ioerrn <> %80 THEN fatal(3) FI
      ifilecount := 0
      ifileflg := TRUE
    FI
  END iputbyte

  ! Writes two bytes to the intermediate file. !
  iputbyteval PROCEDURE (a BYTE, b BYTE)
  ENTRY
    iputbyte(a)
    iputbyte(b)
  END iputbyteval

  ! Writes a word to the intermediate file, high byte first. !
  outw PROCEDURE (w WORD)
  ENTRY
    iputbyte(BYTE (w / 256))
    iputbyte(BYTE w)
  END outw

  ! Writes a record code and a word. !
  outcw PROCEDURE (c BYTE, w WORD)
  ENTRY
    iputbyte(c)
    outw(w)
  END outcw

  ! Writes a long (two words, high word first). !
  iputlong PROCEDURE (p PLW)
  ENTRY
    outw(p^[0])
    outw(p^[1])
  END iputlong

  ! Writes a record code and a long. !
  outcl PROCEDURE (c BYTE, p PLW)
  ENTRY
    iputbyte(c)
    iputlong(p)
  END outcl

  ! Moves the location counter lc on by n bytes. When lc changed since the last code (nextloc) or no record
    was written yet (locflag), first the record of the address: %10 (relocatable) or %11 (absolute), %28 or %29
    when the section has jump labels (jprflag). !
  advpc PROCEDURE (n WORD)
  ENTRY
    IF nextloc <> lc THEN locflag := 0 FI
    IF locflag = 0 THEN
      IF locmode <> 1 THEN
        IF jprflag = 0 THEN outcw(%10, lc) ELSE outcw(%28, lc) FI
      ELSE
        IF jprflag = 0 THEN outcw(%11, lc) ELSE outcw(%29, lc) FI
      FI
    FI
    lc := lc + n
    nextloc := lc
    locflag := TRUE
  END advpc

  ! Writes the current address: record %1C, %2A when the section has jump labels. !
  outpc PROCEDURE
  ENTRY
    IF jprflag = 0 THEN outcw(%1C, lc) ELSE outcw(%2A, lc) FI
  END outpc

  ! Writes the instruction buffer opbuffer (up to opbufptr) to the intermediate file. !
  flushb PROCEDURE
  LOCAL
    p PB
  ENTRY
    p := #opbuffer[0]
    DO
      IF p >= opbufptr THEN EXIT FI
      iputbyte(p^)
      p := INC p
    OD
  END flushb

  ! flushb and empties opbuffer. !
  iputopr PROCEDURE
  ENTRY
    flushb
    opbufptr := #opbuffer[0]
  END iputopr

  ! Writes the pending new lines (eols) as record %15 and a word. !
  iputeols PROCEDURE
  ENTRY
    IF eols > 0 THEN
      iputbyte(%15)
      outw(eols)
      eols := 0
    FI
  END iputeols

  ! Writes an error record (%1B, the code) to the intermediate file; with -t also "ERROR code/line" on unit 2. !
  errout PROCEDURE (code BYTE, line WORD)
  ENTRY
    iputbyte(%1B)
    iputbyte(code)
    IF trace <> 0 THEN
      putstr(2, #errtxt[0], 6)
      putdec(2, INTEGER code)
      putch(2, %2F)
      puthex(2, line)
      putch(2, %0D)
    FI
  END errout

  ! An error with the code (line 0: pass 2 knows the line from the %15 records). !
  error PROCEDURE (code BYTE)
  LOCAL
    n WORD
  ENTRY
    n := zero
    errout(code, n)
  END error

  ! A warning: the pending lines first (iputeols), then the record as error does. !
  eolerror PROCEDURE (code BYTE)
  LOCAL
    n WORD
  ENTRY
    iputeols
    n := zero
    errout(code, n)
  END eolerror

  ! Appends a byte to the instruction buffer opbuffer; error %EC when it is full (once: noerror). !
  putb PROCEDURE (c BYTE)
  ENTRY
    IF opbufptr > endopbuf THEN
      IF noerror = %FF THEN error(%EC) FI
    ELSE
      opbufptr^ := c
      opbufptr := INC opbufptr
    FI
  END putb

  ! Appends a word to opbuffer, high byte first. !
  putw PROCEDURE (w WORD)
  ENTRY
    putb(BYTE (w / 256))
    putb(BYTE w)
  END putw

  ! Drops the last opcode byte (oprptr) and the expression from opbuffer (back to lastopbufptr). !
  removeop PROCEDURE
  ENTRY
    oprptr := DEC oprptr
    opbufptr := PB (lastopbufptr)
  END removeop

  ! Deletes the byte at lastopbufptr from opbuffer (the %17 of an expression that needs no record). !
  deloprbyte PROCEDURE
  LOCAL
    p PB
    q PB
  ENTRY
    p := PB (lastopbufptr)
    DO
      q := INC p
      IF q = opbufptr THEN EXIT FI
      p^ := q^
      p := q
    OD
    opbufptr := DEC opbufptr
  END deloprbyte

  ! Appends a byte to the opcode buffer oprbuf and keeps it in lastopr; error %EC when it is full. !
  putc2 PROCEDURE (c BYTE)
  ENTRY
    lastopr := c
    IF oprptr > endopr THEN
      IF noerror = %FF THEN error(%EC) FI
    ELSE
      oprptr^ := c
      oprptr := INC oprptr
    FI
  END putc2

  ! An expression from the start of opbuffer: %17, oprexpr, then %18 when it needs a record (oprexprflag), else the %17
    deleted; endopbufptr is the end. Returns the result of oprexpr. !
  initexpr PROCEDURE RETURNS (r BYTE)
  ENTRY
    opbufptr := #opbuffer[0]
    lastopbufptr := WORD opbufptr
    putb(%17)
    oprexprflag := 0
    r := oprexpr
    IF oprexprflag = %FF THEN
      putb(%18)
      oprexprflag := 0
    ELSE
      deloprbyte
    FI
    endopbufptr := WORD opbufptr
  END initexpr
END ifile
