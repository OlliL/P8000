! Driver.u.p: /usr/bin/plzcg 0x038c..0x044a (PLZ/SYS), its data 0x02ea..0x0382. !

driver_u MODULE

TYPE
  PB ^BYTE
  WA ARRAY [128 WORD]
  PWA ^WA

EXTERNAL
  p1076 PROCEDURE (PB)

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Driver.u.p%T1.1 11/05/81 11:40:10 - 87wega3.2c.%00'
  x031D ARRAY [101 BYTE]

GLOBAL

  pmain PROCEDURE (a1 PWA, a2 WORD)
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
      IF v1 >= a2 THEN EXIT FI
      v2 := PB a1^[v1]
      IF v1 >= 1 THEN
        x031D[v3] := %20
        v3 += 1
      FI
      DO
        IF v2^ = 0 THEN EXIT FI
        IF v3 >= %64 THEN EXIT FROM lab1 FI
        x031D[v3] := v2^
        v3 += 1
        v2 := INC v2
      OD
      v1 += 1
    OD
    x031D[v3] := %0D
    p1076(#x031D[v3b])
  END pmain

END driver_u
