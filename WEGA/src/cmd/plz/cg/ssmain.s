! ssmain.s: /usr/bin/plzcg 0x104a..0x1076 (PLZ/ASM), its data 0x0db0..0x0de2: _main, called by the start-up (crt0 kind
  zilog). In pass 1 the arguments go to main in exchanged registers (argc in r7 and argv in r6 to r6 and r7); in the
  overlays (passno not 1) they are 0. !

ssmain MODULE

EXTERNAL
_exit PROCEDURE
_pmain PROCEDURE
_passno WORD

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]ssmain.s%T1.1 11/05/81 11:45:21 - 87wega3.2c.%00'

GLOBAL
_main PROCEDURE
ENTRY
	cp _passno,#1
	IF EQ THEN
		push @r15,r6
		push @r15,r7
		pop r6,@r15
		pop r7,@r15
	ELSE
		push @r15,#0
		push @r15,#0
		pop r6,@r15
		pop r7,@r15
	FI
	call _pmain
	ld r7,#0
	call _exit
	sc #1
END _main

END ssmain
