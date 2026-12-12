/*
 * plzperm.h - the permanent names of the symbol table of the PLZ assembler /bin/as, in the order of its data (from 0x413,
 * 441 names, the EPU names among them; two more at the end): the old cas (-DOLD_CAS) enters them first, so that the names of a module take
 * the slots they had in the assembler of the old compilers (host/OLDCC.md D17; host/recon/asorder.py).
 */
static char *plzperm[] = {
	"ARRAY", "BYTE", "CALLR", "CASE", "CONSTANT", "DO", "ELSE", "END", "ENTRY", "EXIT", "EXTERNAL", "FI",
	"FROM", "GLOBAL", "IF", "INTEGER", "INTERNAL", "JPR", "LABEL", "LAND", "LNOT", "LOCAL", "LONG",
	"LONG_INTEGER", "LOR", "LXOR", "MOD", "MODULE", "OD", "OFFSET", "PROCEDURE", "RECORD", "REPEAT", "SEG",
	"SHL", "SHORT_INTEGER", "SHR", "SIZEOF", "THEN", "TYPE", "WORD", "R0", "R1", "R2", "R3", "R4", "R5", "R6",
	"R7", "R8", "R9", "R10", "R11", "R12", "R13", "R14", "R15", "RR0", "RR2", "RR4", "RR6", "RR8", "RR10",
	"RR12", "RR14", "RQ0", "RQ4", "RQ8", "RQ12", "RH0", "RH1", "RH2", "RH3", "RH4", "RH5", "RH6", "RH7", "RL0",
	"RL1", "RL2", "RL3", "RL4", "RL5", "RL6", "RL7", "NT", "NZ", "Z", "NC", "C", "PL", "MI", "NE", "EQ", "PE",
	"PO", "NOV", "OV", "GE", "LT", "GT", "LE", "UGE", "ULT", "UGT", "ULE", "S", "P", "V", "FCW", "REFRESH",
	"PSAP", "PSAPSEG", "PSAPOFF", "NSP", "NSPSEG", "NSPOFF", "FLAGS", "NVI", "VI", "$ABS", "$BEX", "$CODE",
	"$DATA", "$ELSE", "$EVEN", "$FI", "$IF", "$LISTOFF", "$LISTON", "$NONSEGMENTED", "$PAGE", "$REL",
	"$SDEFAULT", "$SECTION", "$SEGMENTED", "$THEN", "$TTY", "BVAL", "WVAL", "LVAL", "ADC", "ADCB", "ADD",
	"ADDB", "ADDL", "AND", "ANDB", "BIT", "BITB", "CALL", "CALR", "CLR", "CLRB", "CLRL", "COM", "COMB",
	"COMFLG", "CP", "CPB", "CPD", "CPDB", "CPDR", "CPDRB", "CPI", "CPIB", "CPIR", "CPIRB", "CPL", "CPSD",
	"CPSDB", "CPSDR", "CPSDRB", "CPSI", "CPSIB", "CPSIR", "CPSIRB", "DAB", "DBJNZ", "DEC", "DECB", "DI", "DIV",
	"DIVL", "DJNZ", "DJNZB", "EI", "EX", "EXB", "EXTS", "EXTSB", "EXTSL", "HALT", "IN", "INB", "INC", "INCB",
	"IND", "INDB", "INDR", "INDRB", "INI", "INIB", "INIR", "INIRB", "IRET", "JP", "JR", "LD", "LDA", "LDAR",
	"LDB", "LDCTL", "LDCTLB", "LDD", "LDDB", "LDDR", "LDDRB", "LDI", "LDIB", "LDIR", "LDIRB", "LDK", "LDL",
	"LDM", "LDPS", "LDR", "LDRB", "LDRL", "MBIT", "MREQ", "MRES", "MSET", "MULT", "MULTL", "NEG", "NEGB", "NOP",
	"OR", "ORB", "OTDR", "OTDRB", "OTIR", "OTIRB", "OUT", "OUTB", "OUTD", "OUTDB", "OUTI", "OUTIB", "POP",
	"POPL", "PUSH", "PUSHL", "RES", "RESB", "RESFLG", "RET", "RL", "RLB", "RLC", "RLCB", "RLDB", "RR", "RRB",
	"RRC", "RRCB", "RRDB", "SBC", "SBCB", "SC", "SDA", "SDAB", "SDAL", "SDL", "SDLB", "SDLL", "SET", "SETB",
	"SETFLG", "SIN", "SINB", "SIND", "SINDB", "SINDR", "SINDRB", "SINI", "SINIB", "SINIR", "SINIRB", "SLA",
	"SLAB", "SLAL", "SLL", "SLLB", "SLLL", "SOTDR", "SOTDRB", "SOTIR", "SOTIRB", "SOUT", "SOUTB", "SOUTD",
	"SOUTDB", "SOUTI", "SOUTIB", "SRA", "SRAB", "SRAL", "SRL", "SRLB", "SRLL", "SUB", "SUBB", "SUBL", "TCC",
	"TCCB", "TEST", "TESTB", "TESTL", "TRDB", "TRDRB", "TRIB", "TRIRB", "TRTDB", "TRTDRB", "TRTIB", "TRTIRB",
	"TSET", "TSETB", "XOR", "XORB", "FABS", "FABSD", "FABSS", "FADD", "FADDD", "FADDS", "FCLR", "FCP", "FCPD",
	"FCPS", "FCPX", "FCPXD", "FCPXS", "FCPF", "FCPFX", "FCPZ", "FCPZX", "FDIV", "FDIVD", "FDIVS", "FEXM",
	"FINT", "FINTD", "FINTS", "FLD", "FLDD", "FLDS", "FLDBCD", "FLDCTL", "FLDCTLB", "FLDIL", "FLDIQ", "FLDM",
	"FLDTL", "FLDTQ", "FMUL", "FMULD", "FMULS", "FNEG", "FNEGD", "FNEGS", "FNORM", "FNORMD", "FNORMS",
	"FREMSTEP", "FRESFLG", "FRESTRAP", "FSETFLG", "FSETMODE", "FSETTRAP", "FSUB", "FSUBD", "FSUBS", "FSQR",
	"FSQRD", "FSQRS", "F0", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "FF0", "FF2", "FF4", "FF6", "FEQ", "FNEU",
	"FLT", "FLE", "FGT", "FGE", "FLU", "FLEU", "FGU", "FGEU", "FORD", "FUN", "DBL", "SGL", "SCON", "PC1", "PC2",
	"TRAPS", "FFLAGS", "USER", "FOP1", "FOP2", "OUFLG", "INVFLG", "INTFLG", "SYSFLG", "CMPFLG", "INV", "FOV",
	"UN", "DZ", "INX", "DE", "NAN", "IX", "RN", "RZ", "RP", "RM", "AFF", "PROJ",
	/* not in the /bin/as of WEGA 3.1: the PLZ assembler of 1982 had them too (sdiff, dc; 2026-12-09) */
	"EXT", "FOR",
	/* last, only with -HH (the table of 07/82): a name in slot 1861 (troff 07/26/82: _xeibuf behind _olinep; exrecover
	   10/29/82 has _ospeed there; which name is not known, TRACE has that slot; 2026-12-12) */
	"TRACE",
	0
};
