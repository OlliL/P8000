! ObjectCode.p: /usr/lib/plzcg3 0x67ec..0x6a52 (PLZ/SYS), its data 0x70c6..0x7128: words and addresses into the object
  file !

objectcode MODULE

CONSTANT
  RBYTE := %20
  RWORD := %21
  REXT := %23
  RREL := %25
  ISTMS := %33
  ILDMS := %34
  RADDR := %42
  ROFFS := %45
  RSHORT := %48
  RSEGOF := %4A

EXTERNAL
  putob PROCEDURE (BYTE)
  putow PROCEDURE (WORD)
  flushwords PROCEDURE
  segment BYTE
  opcount ARRAY [46 BYTE]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]ObjectCode.p%T1.1 11/05/81 12:43:39 - 87wega3.2c.%00'

GLOBAL
  words ARRAY [21 WORD]  ! the words of code not written yet !
  nwords WORD

GLOBAL

  initwords PROCEDURE
  ENTRY
    nwords := 0
  END initwords

  putcw PROCEDURE (w WORD)
  ENTRY
    IF %14 + 1 = nwords THEN flushwords FI
    words[nwords] := w
    nwords += 1
  END putcw

INTERNAL

  putcb PROCEDURE (b BYTE)
  ENTRY
    flushwords
    putob(RBYTE)
    putob(b)
  END putcb

  putseg PROCEDURE (val WORD, off WORD, sect BYTE, short BYTE)
  ENTRY
    IF segment = 1 THEN
      IF short = 1 THEN putob(RSHORT) FI
      putob(RSEGOF)
      putob(RREL)
      putob(sect)
      putow(0)
      IF short = 1 THEN
        putob(RBYTE)
        putob(BYTE (val + off))
      ELSE
        putob(RWORD)
        putow(val + off)
      FI
    ELSE
      putob(RWORD)
      putow(val + off)
    FI
  END putseg

GLOBAL

  ! An address in a section: 0 code, 1 data, 2 the frame of the procedure (a constant). !
  putadr PROCEDURE (val WORD, off WORD, sect BYTE)
  ENTRY
    flushwords
    IF sect = 2 THEN
      putseg(val, off, sect, 0)
    ELSE
      IF val <> 0 THEN
        putob(ROFFS)
        putow(val)
      FI
      IF segment = 1 THEN
        putob(RREL)
        putob(sect)
      ELSE
        putob(RADDR)
        putob(sect)
        putob(RWORD)
      FI
      putow(off)
    FI
  END putadr

  ! A short segmented address. !
  putsadr PROCEDURE (val WORD, off WORD, sect BYTE)
  ENTRY
    flushwords
    IF sect = 2 THEN
      putseg(val, off, sect, 1)
    ELSE
      IF segment = 1 THEN putob(RSHORT) FI
      putadr(val, off, sect)
    FI
  END putsadr

  putext PROCEDURE (val WORD, num WORD)
  ENTRY
    flushwords
    IF val <> 0 THEN
      putob(ROFFS)
      putow(val)
    FI
    putob(REXT)
    putow(num)
  END putext

  opnds PROCEDURE (op BYTE) RETURNS (n BYTE)
  ENTRY
    IF op = ISTMS ORIF op = ILDMS THEN
      n := 3
    ELSE
      n := opcount[op]
    FI
  END opnds

END objectcode
