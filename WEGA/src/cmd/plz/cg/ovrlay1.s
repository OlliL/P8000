! ovrlay1.s: /usr/bin/plzcg 0x002a..0x0044 (PLZ/ASM), its data 0x0000..0x0036: the call of the overlay loader (scgov.c)
  with the start of the overlay data and the number of the pass; its result in ovresult. !

ovrlay1 MODULE

EXTERNAL
_scgov PROCEDURE
_ovbase WORD
_passno WORD

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]ovrlay1.s%T1.1 11/05/81 11:44:36 - 87wega3.2c.%00'

GLOBAL
ovresult WORD := 0

GLOBAL
_overlay PROCEDURE
ENTRY
	push @r15,r7
	push @r15,r6
	ld r7,#_ovbase
	ld r6,_passno
	call _scgov
	ld ovresult,r2
	pop r6,@r15
	pop r7,@r15
	ret
END _overlay

END ovrlay1
