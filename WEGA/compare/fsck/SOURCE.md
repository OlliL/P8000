# fsck: the source

`/etc/fsck` of WEGA (SCCS `@[$]fsck.c	1.6  11/18/83 15:10:48 - 87wega3.2`) is the fsck.c of Plexus (`tmp/plexus/cmd/fsck.c`:
System III with `MAXDATA` for the z8000), changed by WEGA. Built with ccvm (the shipped cc lacks the frame word of pass1,
pass1b, pass2, descend, ginode) and the shipped libc.a. Byte-identical, measured 2026-11-30.

## WEGA's own

- The SCCS line; `char dumpfile[] = "/tmp/fsck.err"` before `lfname`.
- The option `-f`/`-F` (`fflag`): `dumpfile` is opened for appending ("Can't open %s for dumping output") and every
  message goes to stdout with `printf` and, with `-f`, to the dump file with `fprintf(dfp, ...)` too; `error` the same
  (Plexus: `fprintf(stderr, ...)` only). The prompt "ENTER FILENAME:  " is not copied to the dump file.
- `sbrk(0)` for the end of the data (Plexus: `sbrk(sizeof(int))`); only SIGINT is caught, and only when it is not ignored
  (Plexus: every signal).
- `MPC`, `MPB` (IFMPC, IFMPB) are special files too (`SPECIAL`, `ftypeok`), as in the V7 addenda fsck.
- `CYLSIZE` 72, `MAXCYL` 224; the super block's spacing is `s_m`, `s_n` (WEGA's filsys.h has no `s_dinfo`);
  "Default free list spacing assumed: 9 72". `stype` has no shortcuts `-s3`, `-s4` (Plexus: RP03, RP04).
- setup: `imax` and the size check in `daddr_t` (Plexus: `ino_t`); a character device is raw without the minor number
  test for the root (System III form); a plain file is asked for: "file is not a block or character device; OK";
  `ustat` is a stub in fsck.c that returns -1 (WEGA has no such system call).
- The free i-node count of the super block is not checked; the free block count compare has an empty body; the global
  `nblks` (guessed name) is set to 0 for every i-node and never read; `sizechk` keeps only "DIRECTORY MISALIGNED".
- "***** BOOT WEGA (NO SYNC!) *****".

The quirks: `host/KNOWLEDGE.md` (`/etc/fsck`). The corpus: `tests.txt` (13 cases).
