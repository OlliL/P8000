m MODULE
EXTERNAL
  g PROCEDURE
  h PROCEDURE (WORD)
GLOBAL
  a b WORD
  i j INTEGER
  x BYTE
  p ^WORD
  c PROCEDURE
  ENTRY
    IF a = b THEN g FI
    IF a < b THEN g ELSE h(a) FI
    IF i < j THEN g FI
    IF a > 0 ANDIF b <> 1 THEN g FI
    IF a = 0 ORIF b = 0 THEN g FI
    IF p = NIL THEN g FI
    IF x = 'A' THEN g FI
  END c
  l PROCEDURE
  ENTRY
    DO
      IF a = 0 THEN EXIT FI
      a -= 1
    OD
    o: DO
      DO
        IF a = 1 THEN EXIT FROM o FI
        IF b = 1 THEN REPEAT FROM o FI
        IF b = 2 THEN RETURN FI
        g
      OD
    OD
  END l
  s PROCEDURE
  ENTRY
    IF a
      CASE 1 THEN g
      CASE 2 3 THEN h(1)
      CASE 10 THEN h(2)
    ELSE h(3)
    FI
    IF x
      CASE 'a' THEN g
      CASE 'b' THEN h(1)
    FI
  END s
END m
