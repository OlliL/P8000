# upkeep: the source

`/etc/upkeep` of WEGA (SCCS `@[$]upkeep.c	1.6  11/22/83 09:38:12 - 87wega3.2`; the same binary is in ZEUS 3.21 with
"Zilog Inc" in the SCCS line) has no known source; `src/cmd/upkeep.c` is written from the binary and `upkeep(M)`: the
file .contents of a directory holds mode, uid, gid and name of its files (22 bytes each); -i writes it, -l lists it, -d
shows the differences, -f and -s set the directory back (-s asks first), -m adds, deletes, changes and corrects
entries on questions from stdin. Built by ccv0p with the shipped headers (stdio.h of System III, the getc and putc
of the original) and libc-v7 (its members of upkeep added, owner 2026-12-01).

Not byte-identical yet (findings.json): change (block order) and finish (a register of the multiplication) are open,
and doscan 0_4 of libc-v7 (innum: the parameters read from the frame) is left for phase B. The names of the functions
and of the globals are guessed (the global of the end of the entries is not `end`: the linker has `_end`).
The corpus: `tests.txt` (15 cases).
