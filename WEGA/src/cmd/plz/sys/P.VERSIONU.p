! P.VERSIONU.p: /usr/bin/plzsys 0x7422..0x743a (PLZ/SYS), its data 0x7de2..0x7e4c: the version !

versionu MODULE

TYPE
  PB ^BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.VERSIONU.p%T1.3 04/22/82 11:42:16 - 87wega3.2c.%00'
  y7E17 ARRAY [7 BYTE] := [%70 %6C %7A %73 %79 %73 %20]
  version ARRAY [* BYTE] := '4.2  820422 (U) COPYRIGHT by 87wega3.2. 1982'

GLOBAL
  versionp PB := #version[0]

GLOBAL

  ! Empty. !
  trace6 PROCEDURE (p PB, a WORD, b WORD, c WORD, q PB, d WORD)
  ENTRY
  END trace6

END versionu
