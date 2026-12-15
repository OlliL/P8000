! Jumps.p: /usr/lib/plzcg2 0x7b70..0x7b9c (PLZ/SYS), its data 0x846a..0x84a4. !

jumps MODULE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Jumps.p%T1.1 11/05/81 12:13:07 - 87wega3.2c.%00'
  x849A ARRAY [10 BYTE] := [6 2 9 1 %0A %0E 3 %0F 7 %0B]

GLOBAL

  p7B70 PROCEDURE (a1 BYTE) RETURNS (r BYTE)
  ENTRY
    a1 -= %24
    r := x849A[a1]
  END p7B70

END jumps
