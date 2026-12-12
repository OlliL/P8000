m MODULE
CONSTANT
  K := 5
TYPE
  T ARRAY [3 WORD]
EXTERNAL
  puts PROCEDURE (^BYTE)
  ew WORD
GLOBAL
  gw WORD := 7
  gb BYTE := 'x'
  gl LONG := 7
  gt T := [1 2 3]
  msg ARRAY [* BYTE] := 'hello%R'
  gp ^BYTE := #msg[0]
  u1 u2 WORD := [4 5]
INTERNAL
  iw WORD
  ib BYTE
  ia T
GLOBAL
  d PROCEDURE
  LOCAL a b T
  ENTRY
    puts(#'text')
    iw := ew + K
    ib := gb
    a := b
    a := gt
  END d
END m
