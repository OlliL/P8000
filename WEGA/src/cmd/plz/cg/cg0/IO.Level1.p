! IO.Level1.p: /usr/bin/plzcg 0x053c..0x08d0 (PLZ/SYS), its data 0x04ea..0x052e: the calls of PLZ.IO with their errors
  !

io_level1 MODULE

CONSTANT
  LUZ := 4
  LUOBJ := 5
  LUTMP := 6
  RCOK := %80
  RCNEW := %82
  RCEOF := %C9

TYPE
  PB ^BYTE

EXTERNAL
  ioabort PROCEDURE (WORD PB)
  GETSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  PUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  OPEN PROCEDURE (BYTE PB BYTE) RETURNS (BYTE)
  SEEK PROCEDURE (BYTE WORD WORD BYTE) RETURNS (BYTE)
  CLOSE PROCEDURE (BYTE) RETURNS (BYTE)
  TRUNC PROCEDURE (BYTE) RETURNS (BYTE)
  BGETSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  BPUTSEQ PROCEDURE (BYTE PB WORD) RETURNS (WORD BYTE)
  files ARRAY [9 PB]
  closing BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]IO.Level1.p%T1.1 11/05/81 11:40:35 - 87wega3.2c.%00'
  iorc BYTE
  iocount WORD

INTERNAL

  ! The files read and written in blocks. !
  isblock PROCEDURE (lu BYTE) RETURNS (yes BYTE)
  ENTRY
    IF lu
    CASE LUZ LUTMP LUOBJ THEN
      yes := 1
    ELSE
      yes := 0
    FI
  END isblock

  ioerr PROCEDURE (lu BYTE, rc BYTE)
  ENTRY
    IF rc <> RCOK ANDIF closing <> 1 THEN ioabort(WORD rc, files[lu]) FI
  END ioerr

GLOBAL

  tryopen PROCEDURE (lu BYTE, name PB) RETURNS (rc BYTE)
  ENTRY
    rc := OPEN(lu, name, 0)
  END tryopen

  openin PROCEDURE (lu BYTE, name PB)
  LOCAL
    rc BYTE
  ENTRY
    rc := OPEN(lu, name, 0)
    IF rc <> RCOK THEN ioabort(WORD rc, name) FI
  END openin

  ! Reading and writing; RCNEW: made. !
  openupd PROCEDURE (lu BYTE, name PB)
  LOCAL
    rc BYTE
  ENTRY
    rc := OPEN(lu, name, 3)
    IF rc <> RCOK ANDIF rc <> RCNEW THEN ioabort(WORD rc, name) FI
  END openupd

  openout PROCEDURE (lu BYTE, name PB)
  LOCAL
    rc BYTE
  ENTRY
    rc := OPEN(lu, name, 1)
    IF rc <> RCOK THEN ioabort(WORD rc, name) FI
  END openout

  closelu PROCEDURE (lu BYTE)
  LOCAL
    rc BYTE
  ENTRY
    rc := CLOSE(lu)
  END closelu

  putbuf PROCEDURE (lu BYTE, p PB, n WORD)
  ENTRY
    IF isblock(lu) = 1 THEN
      iocount, iorc := BPUTSEQ(lu, p, n)
    ELSE
      iocount, iorc := PUTSEQ(lu, p, n)
    FI
    IF iorc <> RCOK THEN ioerr(lu, iorc) FI
  END putbuf

  getbuf PROCEDURE (lu BYTE, p PB, n WORD)
  ENTRY
    IF isblock(lu) = 1 THEN
      iocount, iorc := BGETSEQ(lu, p, n)
    ELSE
      iocount, iorc := GETSEQ(lu, p, n)
    FI
    IF iorc <> RCOK THEN ioerr(lu, iorc) FI
  END getbuf

  ! The end of the file is no error when something was read. !
  getsome PROCEDURE (lu BYTE, p PB, n WORD) RETURNS (count WORD)
  ENTRY
    IF isblock(lu) = 1 THEN
      count, iorc := BGETSEQ(lu, p, n)
    ELSE
      count, iorc := GETSEQ(lu, p, n)
    FI
    IF iorc <> RCOK ANDIF (iorc <> RCEOF ORIF count <= 0) THEN ioerr(lu, iorc) FI
  END getsome

  rewind PROCEDURE (lu BYTE)
  ENTRY
    iorc := SEEK(lu, 0, 0, 0)
    IF iorc <> RCOK THEN ioerr(lu, iorc) FI
  END rewind

  seek PROCEDURE (lu BYTE, hi WORD, lo WORD, mode SHORT_INTEGER)
  ENTRY
    iorc := SEEK(lu, hi, lo, BYTE mode)
    IF iorc <> RCOK THEN ioerr(lu, iorc) FI
  END seek

  truncate PROCEDURE (lu BYTE)
  ENTRY
    iorc := TRUNC(lu)
    IF iorc <> RCOK THEN ioerr(lu, iorc) FI
  END truncate

  getblock PROCEDURE (lu BYTE, p PB, n WORD) RETURNS (count WORD)
  ENTRY
    count := getsome(lu, p, n)
  END getblock

  putblock PROCEDURE (lu BYTE, p PB, n WORD)
  ENTRY
    putbuf(lu, p, n)
  END putblock

END io_level1
