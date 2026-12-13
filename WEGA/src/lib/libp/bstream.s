! bstream.s: member bstream.o of /usr/lib/libp.a (PLZ/ASM, Zilog 11/09/81), written from the member;
  the SCCS line as in WEGA (Zilog, Inc. patched to 87wega3.2c.) !

Bstream MODULE

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]bstream.s%T1.1 11/09/81 12:06:04 - 87wega3.2c.%00'

EXTERNAL
_LuTable ARRAY [20 WORD]

GLOBAL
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

END Bstream
