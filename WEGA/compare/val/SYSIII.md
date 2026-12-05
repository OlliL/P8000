# val against System III

`/usr/bin/val` of WEGA against `cmd/sccs/src/val.c` of System III. Measured 2026-12-05.

## WEGA's own

- The SCCS line `@[$]val.c\t2.1  01/26/83 17:13:39 - 87wega3.2` in place of `SCCSID(@(#)val\t5.1)`.
- The queue functions of val.c (addq, remq, setkeep) start at `pkt->p_q` (System III: `&pkt->p_q`): with an empty queue they follow the null pointer, and the head of the queue lives at address 0 (kept, KNOWLEDGE.md quirks).
- Linked with comobj (`src/cmd/sccs/lib`, WEGA's changes in the head of its Makefile), libPW-v1.a (xalloc of System III) and libc-v4.a.
