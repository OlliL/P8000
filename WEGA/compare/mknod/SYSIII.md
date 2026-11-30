# mknod against System III

`/etc/mknod` of WEGA against `cmd/mknod.c` of System III (no SCCS line). Measured 2026-11-30.

## WEGA's own

- The SCCS line `@[$]mknod.c	2.2  02/24/83 14:26:50 - 87wega3.2` (the first data of the binary).
- The check for special files: `getuid() && getgid()` (System III `getuid()`): a user of group 0 may make them too; the
  message "mknod: must be super-user or in system group".
- The usage has a second line: `" or    mknod name p\n"`.

Everything else is the System III source unchanged: ccv1 and libc-v9.a (with the stub mknod.o, owner 2026-11-30) give
the bytes of the original.
