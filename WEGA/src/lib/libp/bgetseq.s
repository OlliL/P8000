! bgetseq.s: member bgetseq.o of /usr/lib/libp.a (PLZ/ASM, Zilog 11/09/81), written from the member;
  the SCCS line as in WEGA (Zilog, Inc. patched to 87wega3.2c.) !

Bgetseq MODULE

INTERNAL
sccsid ARRAY [* BYTE] := '@[$]bgetseq.s%T1.1 11/09/81 12:05:57 - 87wega3.2c.%00'

EXTERNAL
bstream PROCEDURE
_read PROCEDURE

GLOBAL
_BGETSEQ LABEL
_bgetseq PROCEDURE
ENTRY
_BGETSEQ:
	ld r3,#_read
	call bstream
END _bgetseq

END Bgetseq
