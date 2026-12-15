! io.asm.s: /usr/bin/plzsys 0x7abe..0x7b02 (PLZ/ASM), its data 0x8014..0x8066: BGETSEQ and BPUTSEQ (blocks of bytes
  from and to a logical unit, bstream), Exit, the logical units LuTable; the code of the members bgetseq, bputseq,
  bstream, Exit and LuTable of libp.a in one module (bstream reached by jr). !

io_asm MODULE

EXTERNAL
_read PROCEDURE
_write PROCEDURE
_exit PROCEDURE

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]io.asm.s%T1.1 11/05/81 10:46:40 - 87wega3.2c.%00'

GLOBAL
_LuTable ARRAY [16 WORD] := [0 1 1 %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF]

GLOBAL
_BGETSEQ PROCEDURE
ENTRY
	ld r3,#_read
	jr bstream
END _BGETSEQ

_BPUTSEQ PROCEDURE
ENTRY
	ld r3,#_write
	jr bstream
END _BPUTSEQ

bstream PROCEDURE
ENTRY
	ld r1,r7
	xorb rh1,rh1
	sla r1,#1
	ld r7,_LuTable(r1)
	push @r15,r5
	call @r3
	pop r5,@r15
	ld r0,r2
	ld r1,#%80
	cp r0,r5
	IF NE THEN
		cp r0,#%FFFF
		IF EQ THEN
			xor r0,r0
			ld r1,#%C6
		ELSE
			ld r1,#%C9
		FI
	FI
	ld r2,r0
	ld r3,r1
	ret
END bstream

_Exit PROCEDURE
ENTRY
	call _exit
END _Exit

END io_asm
