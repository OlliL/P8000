! P.LASTMOD.p: /usr/bin/plzsys 0x59a2..0x59a2 (PLZ/SYS), its data 0x7184..0x760c: the buffers for the code (data only)
  !

lastmod MODULE

TYPE
  PB ^BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]P.LASTMOD.p%T1.1 11/05/81 10:37:56 - 87wega3.2c.%00'
  y71B8 ARRAY [2 BYTE]

GLOBAL
  codeptr PB  ! the next place in codebuf; afterwards (P.PARD5.p, P.PARD6.p) in the list of initial values !
  casestk PB  ! the stack of the CASE values, from the end of codebuf down !
  lhsbuf ARRAY [99 BYTE]  ! the code of the left side of an assignment !

INTERNAL
  lhslast BYTE

GLOBAL
  codebuf ARRAY [1000 BYTE]  ! the code of a procedure from 1 !
  codeend BYTE

END lastmod
