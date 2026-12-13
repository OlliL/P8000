! soverlay.s: /bin/as 0x16da..0x16f4 (PLZ/ASM; u8as: s.sovrla, the end of the name guessed), with its data
  0x02ce..0x02d0: the call of the overlay loader (_overlay); its result in overror. !

soverlay MODULE

EXTERNAL
_sasov PROCEDURE
_ovbase WORD
_ovfflag WORD

GLOBAL
overror WORD := 0

GLOBAL
_overlay PROCEDURE
ENTRY
	push @r15,r7
	push @r15,r6
	ld r7,#_ovbase
	ld r6,_ovfflag
	call _sasov
	ld overror,r2
	pop r6,@r15
	pop r7,@r15
	ret
END _overlay

END soverlay
