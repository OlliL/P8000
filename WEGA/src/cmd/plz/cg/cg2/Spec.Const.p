! Spec.Const.p: /usr/lib/plzcg2 0xedce..0xedce (PLZ/SYS), its data 0x9edc..0x9f82. !

spec_const MODULE

TYPE
  SPEC RECORD [b0 BYTE b1 BYTE b2 BYTE b3 BYTE b4 BYTE w6 WORD w8 WORD w10 WORD w12 WORD next WORD]

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Spec.Const.p%T1.1 11/05/81 12:19:29 - 87wega3.2c.%00'

GLOBAL
  s9F12 SPEC := [0 3 3 0 1 %FFFF %FFFF %FFFF %FFFF 0]
  s9F22 SPEC := [6 0 3 0 0 %FFFF %FFFF %FFFF %FFFF 0]
  s9F32 SPEC := [0 7 0 0 0 %FFFF %FFFF %FFFF %FFFF 0]
  s9F42 SPEC := [0 3 0 0 0 %FFFF %FFFF %FFFF %FFFF 0]
  s9F52 SPEC := [0 1 3 1 0 %FFFF %FFFF %FFFF %FFFF 0]
  s9F62 SPEC := [8 0 0 1 0 %FFFF %FFFF %FFFF %FFFF 0]
  s9F72 SPEC := [9 0 0 0 0 %FFFF %FFFF %FFFF %FFFF 0]

END spec_const
