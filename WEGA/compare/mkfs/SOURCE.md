# mkfs: the source

`/etc/mkfs` of WEGA (SCCS `@[$]mkfs.c	1.5  12/12/83 11:19:50 - 87wega3.2`) is the mkfs.c of V7
(unix-history-archive, `V7/usr/src/cmd/mkfs.c`), not the one of System III (`%D`, n/25, no `s_dinfo`). Measured
2026-11-30.

## WEGA's own

- The boot program has the s.out header (`<s.out.h>`, `struct s_exec`): `s_magic` must be `N_MAGIC1`, `s_imsize` bytes are
  written to block 0.
- The i-list: after the size `n += 2`, after the prototype numbers `n += 3`, both bounded to `65535/NIPB`
  (V7: 65500/NIPB before the +2, none after +3).
- `f_n = 72`, `f_m = 1`, `MAXFN 1000` (V7: 500, 3, 500).
- `gmode` written out for four mode characters (the parameters are in registers).
- `filsys.s_mach = 0` before the super block is written; `i_addr`, `i_rdev` of WEGA's inode.h (no `i_un`).

The shipped cc and libc.a give the bytes of the original.
