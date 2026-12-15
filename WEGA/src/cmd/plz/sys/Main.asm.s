! Main.asm.s: /usr/bin/plzsys 0x002a..0x0030 (PLZ/ASM), its data 0x0002..0x0036: _main, called by the start-up, calls the
  PLZ main of Driver.p. !

Main_asm MODULE

EXTERNAL
_pmain PROCEDURE

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]Main.asm.s%T1.1 11/05/81 11:35:12 - 87wega3.2c.%00'

GLOBAL
_main PROCEDURE
ENTRY
	call _pmain
	ret
END _main

END Main_asm
