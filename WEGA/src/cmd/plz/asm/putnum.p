! putnum.p: /bin/as 0x16f4..0x1960 (PLZ/SYS): put a byte, a string, a field of width characters (stars when it
  does not fit), a number in decimal or hex; the result code of the last output. !

putnum MODULE

EXTERNAL
  put PROCEDURE (BYTE ^BYTE WORD) RETURNS (WORD BYTE)

GLOBAL
  prc BYTE := %80
  pcnt WORD := 0
  width BYTE := 7
  stars ARRAY [* BYTE] := '******************'
  blank BYTE := ' '
  numbuf ARRAY [19 BYTE]

  ! The return code of the last output of this module. !
  getrc PROCEDURE RETURNS (r BYTE)
  ENTRY
    r := prc
  END getrc

  ! Writes the character c to the unit lu. !
  putch PROCEDURE (lu BYTE, c BYTE)
  ENTRY
    pcnt, prc := put(lu, #c, 1)
  END putch

  ! Writes n bytes to the unit lu. !
  putstr PROCEDURE (lu BYTE, p ^BYTE, n WORD)
  ENTRY
    pcnt, prc := put(lu, p, n)
  END putstr

  ! Writes the n characters at p right-aligned in width (stars when they do not fit; no padding for width 0). !
  putf PROCEDURE (lu BYTE, p ^BYTE, n BYTE)
  LOCAL
    i BYTE
  ENTRY
    IF width = 0 THEN
      pcnt, prc := put(lu, p, WORD n)
    ELSE
      IF n > width THEN
        pcnt, prc := put(lu, #stars[0], WORD width)
      ELSE
        i := width
        DO
          IF i <= n THEN EXIT FI
          pcnt, prc := put(lu, #blank, 1)
          i -= 1
        OD
        pcnt, prc := put(lu, p, WORD n)
      FI
    FI
  END putf

  ! The digits of n in the radix base (unsigned): returns their start in numbuf and their number. !
  convert PROCEDURE (n WORD, base BYTE) RETURNS (p ^BYTE, len BYTE)
  LOCAL
    d BYTE
    b WORD
  ENTRY
    len := 0
    p := #numbuf[18]
    b := WORD base
    IF b > 1 THEN
      DO
        d := BYTE (n MOD b)
        IF d >= 10 THEN d += %37 ELSE d += %30 FI
        p^ := d
        len += 1
        n := n / b
        IF n = 0 THEN EXIT FI
        p := DEC p
      OD
    FI
  END convert

  ! Writes v in decimal, with - when negative. !
  putdec PROCEDURE (lu BYTE, v INTEGER)
  LOCAL
    p ^BYTE
    a WORD
    len BYTE
  ENTRY
    a := WORD ABS v
    p, len := convert(a, 10)
    IF v < 0 THEN
      p := DEC p
      p^ := '-'
      len += 1
    FI
    putf(lu, p, len)
  END putdec

  ! Writes v in hexadecimal. !
  puthex PROCEDURE (lu BYTE, v WORD)
  LOCAL
    p ^BYTE
    len BYTE
  ENTRY
    p, len := convert(v, 16)
    putf(lu, p, len)
  END puthex
END putnum
