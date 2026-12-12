m MODULE
EXTERNAL
  e0 PROCEDURE
  e1 PROCEDURE (BYTE)
  e7 PROCEDURE (WORD WORD WORD WORD WORD WORD WORD)
  el PROCEDURE (WORD LONG WORD)
  er2 PROCEDURE RETURNS (WORD BYTE)
GLOBAL
  gw WORD
  gb BYTE
  p0 PROCEDURE
  ENTRY
    e0
  END p0
  p1 PROCEDURE (a BYTE)
  ENTRY
    e1(a)
  END p1
  p7 PROCEDURE (a b c d e f g WORD)
  ENTRY
    e7(a b c d e f g)
  END p7
  pl PROCEDURE (a WORD, l LONG, b WORD)
  ENTRY
    el(a l b)
  END pl
  pr2 PROCEDURE RETURNS (x WORD, y BYTE)
  ENTRY
    x := 1
    y := 2
  END pr2
  cr2 PROCEDURE
  ENTRY
    gw, gb := er2
  END cr2
  pb PROCEDURE (a BYTE, b WORD) RETURNS (r BYTE)
  LOCAL c BYTE
  ENTRY
    c := a
    r := c
  END pb
END m
