! smain.s: /bin/as 0x0036..0x0052 (PLZ/ASM; u8as: smain.o). _main is called by the start-up (crt0 kind zilog); in an
  overlay (_inovl set) the arguments are cleared. !

smain MODULE

EXTERNAL
_exit PROCEDURE
_pmain PROCEDURE
_inovl BYTE

GLOBAL
_main PROCEDURE
ENTRY
	cpb _inovl,#0
	IF NE THEN
		ld r7,#0
		ld r6,#0
	FI
	call _pmain
	ld r7,r2
	call _exit
	sc #1
END _main

END smain
