! io2.p: /lib/as2 0x7dc2..0x8108 (PLZ/SYS), the seventh module of the overlay of pass 2 of as2, with its data
  0x660e..0x669a: the I/O of pass 2: the errors of a unit (p7dc2), open, get, put and seek with their checks, the
  intermediate file read by bytes and words (p7fc2, p800e), the listing buffer (unit 5), and small procedures the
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
  p2e10 PROCEDURE (BYTE)
  p48e8 PROCEDURE (WORD BYTE)
  p6182 PROCEDURE (BYTE BYTE WORD)
  p7ce0 PROCEDURE (BYTE WORD)
  curlu BYTE
  iorc BYTE
  lbuf ARRAY [256 BYTE]
  lbufn WORD
  lbufout BYTE
  x5ad9 BYTE
  x5add BYTE
  x5ae5 BYTE
  x5aef BYTE

GLOBAL
  x660e ARRAY [128 BYTE]
  x668e WORD

GLOBAL
  p7dc2 PROCEDURE (lu BYTE, rc BYTE, code BYTE)
  ENTRY
    curlu := lu
    iorc := rc
    fatal(code)
  END p7dc2

  p7dee PROCEDURE (lu BYTE, name ^BYTE, mode BYTE, x WORD)
  LOCAL
    rc BYTE
  ENTRY
    rc := OPEN(lu, name, mode, x)
    IF rc <> %80 THEN p7dc2(lu, rc, 1) FI
  END p7dee

  p7e30 PROCEDURE (lu BYTE, p ^BYTE, n WORD)
  LOCAL
    rc BYTE
    cnt WORD
  ENTRY
    x5add := 0
    cnt, rc := get(lu, p, n)
    IF rc = %C9 THEN
      x5add := TRUE
    ELSE
      IF rc <> %80 THEN p7dc2(lu, rc, 2) FI
    FI
  END p7e30

  p7e86 PROCEDURE (lu BYTE, p ^BYTE, n WORD)
  LOCAL
    rc BYTE
    cnt WORD
  ENTRY
    cnt, rc := put(lu, p, n)
    IF rc <> %80 THEN p7dc2(lu, rc, 3) FI
  END p7e86

  p7ec6 PROCEDURE (lu BYTE, w WORD)
  LOCAL
    rc BYTE
  ENTRY
    rc := SEEK(lu, 0, w, 0)
    IF rc
    CASE %80 %C9 THEN
    ELSE
      p7dc2(lu, rc, 4)
    FI
  END p7ec6

  p7f10 PROCEDURE (c BYTE)
  ENTRY
    lbuf[lbufn] := c
    lbufn += 1
    IF lbufn = %100 THEN
      p7e86(7, #lbuf[0], %100)
      lbufn := 0
      lbufout := TRUE
    FI
  END p7f10

  p7f5e PROCEDURE (c BYTE)
  ENTRY
    x660e[x668e] := c
    x668e += 1
    IF x668e = %80 THEN
      p7e86(5, #x660e[0], %80)
      x668e := 0
    FI
  END p7f5e

  p7fa6 PROCEDURE
  ENTRY
    p7e86(5, #x660e[0], x668e)
  END p7fa6

  p7fc2 PROCEDURE RETURNS (c BYTE)
  ENTRY
    IF lbufn = %100 THEN
      p7e30(7, #lbuf[0], %100)
      lbufn := 0
    FI
    c := lbuf[lbufn]
    lbufn += 1
  END p7fc2

  p800e PROCEDURE RETURNS (w WORD)
  ENTRY
    w := WORD p7fc2 * 256
    w := WORD p7fc2 + w
  END p800e

  p8044 PROCEDURE
  ENTRY
  END p8044

  p8050 PROCEDURE
  ENTRY
  END p8050

  p805c PROCEDURE (a BYTE, b BYTE)
  ENTRY
  END p805c

  p806e PROCEDURE (q WORD)
  ENTRY
    x5ad9 := TRUE
    p2e10(%5D)
    p48e8(0, 1)
  END p806e

  p8094 PROCEDURE (v WORD) RETURNS (r WORD)
  ENTRY
    r := v
    IF x5aef = TRUE THEN
      p6182(%34, 0, v)
      p7ce0(%34, v)
      x5aef := %0F
      r := 0
    FI
  END p8094

  p80ea PROCEDURE
  ENTRY
  END p80ea

  p80f6 PROCEDURE
  ENTRY
    x5ae5 := %0F
  END p80f6
END io2
