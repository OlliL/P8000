# kdb: the source

`/etc/kdb` of WEGA (SCCS `@[$]kdb.c	1.1  08/31/83 11:10:37 -          `) has no known source; `src/cmd/kdb.c` is written
from the binary: it reads the kernel's debug flag `_kdebug` (nlist of `/wega`) from `/dev/kmem`, and with an argument
(y..., n..., on, off) writes 1 or 0 there and reads it back. Built by ccvm (as fsdb, 09/01/83) with libc-v8 (perror 0_2,
errlst 0_2, nlist 0_1, strncmp added for it, owner 2026-11-30). Byte-identical, measured 2026-11-30.

Forms the bytes decide: `strncmp(argv[1], "on")` without a length (a quirk: the length is what r5 holds); `perror(kmem)`
behind each message of a failed open, lseek, read or write; the check of the flag before the write as `else switch` of
`if (argc == 1)`. The corpus: `tests.txt` (6 cases, on the /dev/kmem of the machine of the emulator).
