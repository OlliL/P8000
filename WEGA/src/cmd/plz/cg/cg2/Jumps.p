! Jumps.p: /usr/lib/plzcg2 0x7b70..0x7b9c (PLZ/SYS), its data 0x846a..0x84a4: the conditions of the comparisons !

jumps MODULE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Jumps.p%T1.1 11/05/81 12:13:07 - 87wega3.2c.%00'
  cctab ARRAY [10 BYTE] := [6 2 9 1 %0A %0E 3 %0F 7 %0B]  ! the condition codes of ZEQ .. ZUGT !

GLOBAL

  ccof PROCEDURE (op BYTE) RETURNS (cc BYTE)
  ENTRY
    op -= %24
    cc := cctab[op]
  END ccof

END jumps
