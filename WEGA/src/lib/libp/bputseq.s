! bputseq.s: member bputseq.o of /usr/lib/libp.a (PLZ/ASM, Zilog 11/09/81), written from the member;
  the SCCS line as in WEGA (Zilog, Inc. patched to 87wega3.2c.) !

Bputseq MODULE

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]bputseq.s%T1.1 11/09/81 12:06:00 - 87wega3.2c.%00'

EXTERNAL
bstream PROCEDURE
_write PROCEDURE

GLOBAL
_BPUTSEQ LABEL
_bputseq PROCEDURE
ENTRY
_BPUTSEQ:
	ld r3,#_write
	call bstream
END _bputseq

END Bputseq
