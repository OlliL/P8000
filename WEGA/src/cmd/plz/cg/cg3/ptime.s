! ptime.s: /usr/lib/plzcg3 0x80bc..0x80ec (PLZ/ASM): time and ctime of the C library for a caller that gives the argument
  and takes the result on the stack. Not used (List.p calls _time and _ctime itself); it has no SCCS line, its name and
  the names of the procedures are ours. !

ptime_s MODULE

EXTERNAL
_time PROCEDURE
_ctime PROCEDURE

GLOBAL
ptime PROCEDURE
ENTRY
	push @r15,r14
	ld r14,r15
	ld r7,4(r14)
	call _time
	ldl 6(r14),rr2
	pop r14,@r15
	pop r9,@r15
	inc r15,#2
	jp @r9
END ptime

pctime PROCEDURE
ENTRY
	push @r15,r14
	ld r14,r15
	ld r7,4(r14)
	call _ctime
	ld 6(r14),r2
	pop r14,@r15
	pop r9,@r15
	inc r15,#2
	jp @r9
END pctime

END ptime_s
