! P.VERSIONU.p: /usr/bin/plzsys 0x7422..0x743a (PLZ/SYS), its data 0x7de2..0x7e4c. !

versionu MODULE

TYPE
  PB ^BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.VERSIONU.p%T1.3 04/22/82 11:42:16 - 87wega3.2c.%00'
  y7E17 ARRAY [7 BYTE] := [%70 %6C %7A %73 %79 %73 %20]
  x7E1E ARRAY [* BYTE] := '4.2  820422 (U) COPYRIGHT by 87wega3.2. 1982'

GLOBAL
  x7E4A PB := #x7E1E[0]

GLOBAL

  p7422 PROCEDURE (a1 PB, a2 WORD, a3 WORD, a4 WORD, a5 PB, a6 WORD)
  ENTRY
  END p7422

END versionu
