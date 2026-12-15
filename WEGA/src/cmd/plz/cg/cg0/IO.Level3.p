! IO.Level3.p: /usr/bin/plzcg 0x0d94..0x104a (PLZ/SYS), its data 0x0d7c..0x0db0: numbers and texts !

io_level3 MODULE

TYPE
  PB ^BYTE

EXTERNAL
  putch PROCEDURE (BYTE BYTE)
  blanks PROCEDURE (BYTE BYTE)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]IO.Level3.p%T1.1 11/05/81 11:41:01 - 87wega3.2c.%00'

GLOBAL

  putdec PROCEDURE (lu BYTE, n WORD)
  ENTRY
    IF n > 9 THEN putdec(lu, n / %0A) FI
    putch(lu, BYTE (n MOD %0A) + %30)
  END putdec

  puthex PROCEDURE (lu BYTE, n WORD)
  ENTRY
    IF n > %0F THEN puthex(lu, n / %10) FI
    n := n AND %0F
    IF n < %0A THEN
      putch(lu, BYTE n + %30)
    ELSE
      putch(lu, BYTE (n - %0A) + %41)
    FI
  END puthex

  putdecw PROCEDURE (lu BYTE, n WORD, width BYTE)
  ENTRY
    IF width <> 0 THEN
      IF n > 9 THEN
        putdecw(lu, n / %0A, width - 1)
      ELSE
        blanks(lu, width - 1)
      FI
      putch(lu, BYTE (n MOD %0A) + %30)
    FI
  END putdecw

  puthexw PROCEDURE (lu BYTE, n WORD, width BYTE)
  ENTRY
    IF width <> 0 THEN
      IF n > %0F THEN
        puthexw(lu, n / %10, width - 1)
      ELSE
        blanks(lu, width - 1)
      FI
      n := n AND %0F
      IF n < %0A THEN
        putch(lu, BYTE n + %30)
      ELSE
        putch(lu, BYTE (n - %0A) + %41)
      FI
    FI
  END puthexw

  putstr PROCEDURE (lu BYTE, p PB)
  ENTRY
    DO
      IF p^ = 0 THEN EXIT FI
      putch(lu, p^)
      p := INC p
    OD
  END putstr

INTERNAL

  hexbytes PROCEDURE (lu BYTE, n WORD, k BYTE)
  ENTRY
    IF k > 1 THEN hexbytes(lu, n / %0100, k - 1) FI
    puthex(lu, WORD (BYTE n / %10))
    puthex(lu, WORD (BYTE n AND %0F))
  END hexbytes

GLOBAL

  puthex4 PROCEDURE (lu BYTE, n WORD)
  ENTRY
    hexbytes(lu, n, 2)
  END puthex4

END io_level3
