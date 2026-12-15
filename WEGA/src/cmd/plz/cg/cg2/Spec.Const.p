! Spec.Const.p: /usr/lib/plzcg2 0xedce..0xedce (PLZ/SYS), its data 0x9edc..0x9f82: specifications used everywhere !

spec_const MODULE

TYPE
  SPEC RECORD [want BYTE size BYTE min BYTE byter BYTE not0 BYTE reg WORD off WORD len WORD base WORD next WORD]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Spec.Const.p%T1.1 11/05/81 12:19:29 - 87wega3.2c.%00'

GLOBAL
  sindex SPEC := [0 3 3 0 1 %FFFF %FFFF %FFFF %FFFF 0]  ! an index: a word register, not R0 !
  spush SPEC := [6 0 3 0 0 %FFFF %FFFF %FFFF %FFFF 0]
  slong SPEC := [0 7 0 0 0 %FFFF %FFFF %FFFF %FFFF 0]
  sword SPEC := [0 3 0 0 0 %FFFF %FFFF %FFFF %FFFF 0]
  sbyte SPEC := [0 1 3 1 0 %FFFF %FFFF %FFFF %FFFF 0]
  sregparm SPEC := [8 0 0 1 0 %FFFF %FFFF %FFFF %FFFF 0]
  sstkparm SPEC := [9 0 0 0 0 %FFFF %FFFF %FFFF %FFFF 0]

END spec_const
