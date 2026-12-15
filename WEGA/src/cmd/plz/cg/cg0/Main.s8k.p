! Main.s8k.p: /usr/bin/plzcg 0x1076..0x1176 (PLZ/SYS), its data 0x0de2..0x0e84: the three passes: each overlay does
  its own and calls the next one !

main_s8k MODULE

CONSTANT
  LUTTY := 2

TYPE
  PB ^BYTE

EXTERNAL
  overlay PROCEDURE
  closeall PROCEDURE
  initio PROCEDURE
  putdec PROCEDURE (BYTE WORD)
  putstr PROCEDURE (BYTE PB)
  initmem PROCEDURE
  endmem PROCEDURE
  markmem PROCEDURE
  pass2 PROCEDURE
  pass3 PROCEDURE RETURNS (WORD WORD)
  openall PROCEDURE (PB)
  procdata PROCEDURE
  prochdr PROCEDURE
  procpet PROCEDURE
  version ARRAY [36 BYTE]
  optverb BYTE

INTERNAL
  sccsid ARRAY [* BYTE] := '@[$]Main.s8k.p%T1.1 11/05/81 11:41:08 - 87wega3.2c.%00'

GLOBAL
  passno WORD := 1

INTERNAL
  tdata ARRAY [* BYTE] := 'Copying Data Section%R%00'
  tprog ARRAY [* BYTE] := 'Reading Program Section%R%00'
  tcode ARRAY [* BYTE] := ' code bytes produced%T%00'
  tdatab ARRAY [* BYTE] := ' data bytes produced%R%00%00'

GLOBAL

  cgmain PROCEDURE (line PB)
  LOCAL
    code WORD
    data WORD
  ENTRY
    IF passno
    CASE 1 THEN
      openall(line)
      IF optverb = 1 THEN putstr(LUTTY, #version[0]) FI
      initio
      initmem
      prochdr
      IF optverb = 1 THEN putstr(LUTTY, #tdata[0]) FI
      procdata
      procpet
      markmem
      passno := passno + 1
      overlay
    CASE 2 THEN
      IF optverb = 1 THEN putstr(LUTTY, #tprog[0]) FI
      pass2
      passno := passno + 1
      overlay
    CASE 3 THEN
      code, data := pass3
      IF optverb = 1 THEN
        putdec(LUTTY, code)
        putstr(LUTTY, #tcode[0])
        putdec(LUTTY, data)
        putstr(LUTTY, #tdatab[0])
      FI
      closeall
      endmem
    FI
  END cgmain

END main_s8k
