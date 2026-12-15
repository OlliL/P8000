! Driver.p: /usr/bin/plzsys 0x7a00..0x7abe (PLZ/SYS), its data 0x7f7e..0x8014. !

driver MODULE

TYPE
  PB ^BYTE
  WA ARRAY [128 WORD]
  PWA ^WA

EXTERNAL
  p4C70 PROCEDURE (PB)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Driver.p%T1.1 11/05/81 10:36:15 - 87wega3.2c.%00'
  x7FAF ARRAY [101 BYTE]

GLOBAL

  pmain PROCEDURE (a1 WORD, a2 PWA)
  LOCAL
    v1 WORD
    v2 PB
    v3 BYTE
    v3b BYTE
    u1 ARRAY [4 BYTE]
  ENTRY
    v1 := 0
    v3 := 0
    v3b := 0
    lab1: DO
      IF v1 = 1 THEN v3b := v3 FI
      IF v1 >= a1 THEN EXIT FI
      v2 := PB a2^[v1]
      IF v1 >= 1 THEN
        x7FAF[v3] := %20
        v3 += 1
      FI
      DO
        IF v2^ = 0 THEN EXIT FI
        IF v3 >= %64 THEN EXIT FROM lab1 FI
        x7FAF[v3] := v2^
        v3 += 1
        v2 := INC v2
      OD
      v1 += 1
    OD
    x7FAF[v3] := %0D
    p4C70(#x7FAF[v3b])
  END pmain

END driver
