! extlib.s: /bin/as 0x002a..0x0036 (PLZ/ASM; u8as: extlib.o). libref is never called: its calls make ld take creat,
  getpid and unlink out of libc before the PLZ modules, which come behind libc in the link. !

extlib MODULE

EXTERNAL
_creat PROCEDURE
_getpid PROCEDURE
_unlink PROCEDURE

GLOBAL
libref PROCEDURE
ENTRY
	call _creat
	call _getpid
	call _unlink
END libref

END extlib
