! sstpage.s: /bin/as 0x1668..0x16da (PLZ/ASM; u8as: s.sstpag, the end of the name guessed), with its data
  0x02c4..0x02ce: the memory of as by brk (_getmem: blocks of %2000 up to %F000; _stpage: the block getmem gave
  becomes the current one); the names of the data are those of u8as. !

sstpage MODULE

EXTERNAL
_brk PROCEDURE
_end LABEL

GLOBAL
_chlen0 WORD := 0
_chunk0 WORD := 0
_chlen1 WORD := 0
_chunk1 WORD := 0
curtop WORD := _end

GLOBAL
_getmem PROCEDURE
ENTRY
	push @r15,r5
	push @r15,r7
	ld r5,curtop
	cp r5,#0
	jr eq,gm3
	ld _chunk1,r5
	add r5,#%2000
	jr c,gm1
	cp r5,#%F000
#ifdef SHIPPED
! a block of %2000 while it ends below %F000, the rest at the end; the original jumps the wrong way round and gives
  the whole rest at the first call, so the stack keeps only what lies above %F000 (host/increments/170-plz.md 3.5.15) !
	jr nc,gm1
#else
	jr c,gm1
#endif
	ld curtop,r5
	ld r7,r5
	ld _chlen1,#%2000
	jr gm2
gm1:
	ld r5,#%F000
	sub r5,curtop
	ld _chlen1,r5
	ld r7,#%F000
	ld curtop,#0
gm2:
	call _brk
gm3:
	pop r7,@r15
	pop r5,@r15
	ret
END _getmem

_stpage PROCEDURE
ENTRY
	push @r15,r5
	call _getmem
	ld r5,_chunk1
	ld _chunk0,r5
	ld _chunk1,#0
	ld r5,_chlen1
	ld _chlen0,r5
	ld _chlen1,#0
	pop r5,@r15
	ret
END _stpage

END sstpage
