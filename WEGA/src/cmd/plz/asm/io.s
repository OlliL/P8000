! io.s: /bin/as 0x1624..0x16f4 (PLZ/ASM): GETSEQ and PUTSEQ of the bytes (bstream), Exit, the memory of as by brk
  (_getmem, _newmem: see the code for the limit %F000), the call of the overlay loader (_ovload); the logical units LuTable. !

io MODULE

EXTERNAL
_read PROCEDURE
_write PROCEDURE
_exit PROCEDURE
_brk PROCEDURE
_overlay PROCEDURE
_end LABEL
_ovbase WORD
_ovfflag WORD

GLOBAL
_LuTable ARRAY [16 WORD] := [%FFFF 0 1 1 %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF %FFFF]
_memlen WORD := 0
_membase WORD := 0
_newlen WORD := 0
_newbase WORD := 0
curbrk WORD := _end
ovres WORD := 0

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

_getmem PROCEDURE
ENTRY
	push @r15,r5
	push @r15,r7
	ld r5,curbrk
	cp r5,#0
	jr eq,gm3
	ld _newbase,r5
	add r5,#%2000
	jr c,gm1
	cp r5,#%F000
	jr c,gm1
	ld curbrk,r5
	ld r7,r5
	ld _newlen,#%2000
	jr gm2
gm1:
	ld r5,#%F000
	sub r5,curbrk
	ld _newlen,r5
	ld r7,#%F000
	ld curbrk,#0
gm2:
	call _brk
gm3:
	pop r7,@r15
	pop r5,@r15
	ret
END _getmem

_newmem PROCEDURE
ENTRY
	push @r15,r5
	call _getmem
	ld r5,_newbase
	ld _membase,r5
	ld _newbase,#0
	ld r5,_newlen
	ld _memlen,r5
	ld _newlen,#0
	pop r5,@r15
	ret
END _newmem

_ovload PROCEDURE
ENTRY
	push @r15,r7
	push @r15,r6
	ld r7,#_ovbase
	ld r6,_ovfflag
	call _overlay
	ld ovres,r2
	pop r6,@r15
	pop r7,@r15
	ret
END _ovload

END io
