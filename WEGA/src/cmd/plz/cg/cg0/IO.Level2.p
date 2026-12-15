! IO.Level2.p: /usr/bin/plzcg 0x08d0..0x0d94 (PLZ/SYS), its data 0x052e..0x0d7c: the buffers of the Z code, the
  object, the temporary and the listing file !

io_level2 MODULE

CONSTANT
  LUZ := 4
  LUOBJ := 5
  LUTMP := 6
  LULST := 8

TYPE
  PB ^BYTE

EXTERNAL
  putbuf PROCEDURE (BYTE PB WORD)
  getblock PROCEDURE (BYTE PB WORD) RETURNS (WORD)
  putblock PROCEDURE (BYTE PB WORD)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]IO.Level2.p%T1.1 11/05/81 11:40:47 - 87wega3.2c.%00'
  objpos WORD  ! the bytes put into the object file !
  zbuf ARRAY [512 BYTE]
  zpos WORD
  zlen WORD
  objbuf ARRAY [512 BYTE]
  objfill WORD
  tmpbuf ARRAY [512 BYTE]  ! the temporary file: pass 2 writes the instructions, pass 3 reads them !
  tmppos WORD
  tmplen WORD
  lstbuf ARRAY [512 BYTE]
  lstfill WORD

GLOBAL

  flush PROCEDURE (lu BYTE)
  ENTRY
    IF lu
    CASE LUTMP THEN
      IF tmppos <> 0 THEN
        putblock(LUTMP, #tmpbuf[0], tmppos)
        tmppos := 0
      FI
      tmplen := 0
    CASE LUOBJ THEN
      IF objfill <> 0 THEN
        putblock(LUOBJ, #objbuf[0], objfill)
        objfill := 0
      FI
    CASE LULST THEN
      IF lstfill <> 0 THEN
        putblock(LULST, #lstbuf[0], lstfill)
        lstfill := 0
      FI
    FI
  END flush

  ! A byte of the Z code. !
  getzb PROCEDURE RETURNS (b BYTE)
  ENTRY
    IF zpos = zlen THEN
      zlen := getblock(LUZ, #zbuf[0], %0200)
      zpos := 0
    FI
    b := zbuf[zpos]
    zpos += 1
  END getzb

  getzw PROCEDURE RETURNS (w WORD)
  LOCAL
    lo BYTE
    hi BYTE
  ENTRY
    hi := getzb
    lo := getzb
    w := WORD lo + WORD hi * %0100
  END getzw

  ! A byte of the temporary file. !
  gettb PROCEDURE RETURNS (b BYTE)
  ENTRY
    IF tmppos = tmplen THEN
      tmplen := getblock(LUTMP, #tmpbuf[0], %0200)
      tmppos := 0
    FI
    b := tmpbuf[tmppos]
    tmppos += 1
  END gettb

  gettw PROCEDURE RETURNS (w WORD)
  LOCAL
    lo BYTE
    hi BYTE
  ENTRY
    hi := gettb
    lo := gettb
    w := WORD lo + WORD hi * %0100
  END gettw

  puttb PROCEDURE (b BYTE)
  ENTRY
    IF tmppos = %0200 THEN
      putblock(LUTMP, #tmpbuf[0], %0200)
      tmppos := 0
    FI
    tmpbuf[tmppos] := b
    tmppos += 1
  END puttb

  puttw PROCEDURE (w WORD)
  ENTRY
    puttb(BYTE (w / %0100))
    puttb(BYTE w)
  END puttw

INTERNAL

  puttn PROCEDURE (p PB, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      puttb(p^)
      n -= 1
      p := INC p
    OD
  END puttn

  ! Not used (and n += 1 where n -= 1 is meant). !
  gettn PROCEDURE (p PB, n WORD)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      p^ := gettb
      n += 1
      p := INC p
    OD
  END gettn

GLOBAL

  ! A byte of the object file. !
  putob PROCEDURE (b BYTE)
  ENTRY
    IF objfill = %0200 THEN
      putblock(LUOBJ, #objbuf[0], %0200)
      objfill := 0
    FI
    objbuf[objfill] := b
    objfill += 1
    objpos += 1
  END putob

  putow PROCEDURE (w WORD)
  ENTRY
    putob(BYTE (w / %0100))
    putob(BYTE w)
  END putow

INTERNAL

  putlb PROCEDURE (b BYTE)
  ENTRY
    IF lstfill = %0200 THEN
      putblock(LULST, #lstbuf[0], %0200)
      lstfill := 0
    FI
    lstbuf[lstfill] := b
    lstfill += 1
  END putlb

GLOBAL

  ! From the Z code to the object file. !
  copyb PROCEDURE RETURNS (b BYTE)
  ENTRY
    b := getzb
    putob(b)
  END copyb

  copyw PROCEDURE RETURNS (w WORD)
  ENTRY
    w := getzw
    putow(w)
  END copyw

  copyn PROCEDURE (n BYTE)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      putob(getzb)
      n -= 1
    OD
  END copyn

  getzn PROCEDURE (p PB, n BYTE)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      p^ := getzb
      p := INC p
      n -= 1
    OD
  END getzn

  puton PROCEDURE (p PB, n BYTE)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      putob(p^)
      p := INC p
      n -= 1
    OD
  END puton

  where PROCEDURE RETURNS (pos WORD)
  ENTRY
    pos := objpos
  END where

  initio PROCEDURE
  ENTRY
    objpos := 0
    zpos := 0
    zlen := 0
    tmppos := 0
    tmplen := 0
    objfill := 0
    lstfill := 0
  END initio

  putch PROCEDURE (lu BYTE, c BYTE)
  ENTRY
    IF lu = LULST THEN
      putlb(c)
    ELSE
      putbuf(lu, #c, 1)
    FI
  END putch

  blanks PROCEDURE (lu BYTE, n BYTE)
  ENTRY
    DO
      IF n = 0 THEN EXIT FI
      putch(lu, ' ')
      n -= 1
    OD
  END blanks

END io_level2
