! SafeReg.p: /usr/lib/plzcg2 0x5922..0x59d2 (PLZ/SYS), its data 0x65da..0x660c: the registers R8 to R13 in the frame !

safereg MODULE

CONSTANT
  SNONE := 0
  TFRAME := 4
  MX := 5
  ILDM := %13
  ISTMS := %33

TYPE
  PDESC ^DESC
  DESC RECORD [mem BYTE mode BYTE size BYTE tag BYTE off WORD base WORD reg WORD atag BYTE val WORD next WORD]

EXTERNAL
  gen4raw PROCEDURE (BYTE BYTE PDESC PDESC PDESC PDESC)
  settag PROCEDURE (PDESC BYTE WORD)
  setreg PROCEDURE (PDESC WORD)
  setindex PROCEDURE (PDESC WORD)
  setval PROCEDURE (PDESC WORD)
  newdesc PROCEDURE (BYTE BYTE) RETURNS (PDESC)
  freedesc PROCEDURE (PDESC)
  regfpo WORD
  dsaved DESC
  dconst DESC

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]SafeReg.p%T1.1 11/05/81 12:19:08 - 87wega3.2c.%00'

GLOBAL

  ! load 0: back. !
  saveframe PROCEDURE (load BYTE)
  LOCAL
    o1 PDESC
    o2 PDESC
    o3 PDESC
  ENTRY
    o1 := #dsaved
    setreg(o1, %0202)
    o2 := newdesc(MX, SNONE)
    settag(o2, TFRAME, WORD (-%0C))
    setindex(o2, regfpo)
    o3 := #dconst
    setval(o3, 5)
    IF load = 0 THEN
      gen4raw(ILDM, SNONE, o1, o2, o3, NIL)
    ELSE
      gen4raw(ISTMS, SNONE, o2, o1, o3, NIL)
    FI
    freedesc(o2)
  END saveframe

END safereg
