! start.s: /bin/as 0x002a..0x0052 (PLZ/ASM). libref is never called: its calls make ld take creat, getpid and unlink
  out of libc before the PLZ modules, which come behind libc in the link. _main is called by the start-up (crt0 kind
  zilog); in an overlay (_inovl set) the arguments are cleared. !

start MODULE

EXTERNAL
_creat PROCEDURE
_getpid PROCEDURE
_unlink PROCEDURE
_exit PROCEDURE
_pmain PROCEDURE
_inovl BYTE

GLOBAL
libref PROCEDURE
ENTRY
	call _creat
	call _getpid
	call _unlink
END libref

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

END start
