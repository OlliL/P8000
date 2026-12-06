# strings against System III

`/usr/bin/strings` of WEGA: System III has no strings. Measured 2026-12-06.

## The source

- `usr/src/cmd/strings.c` of 3BSD (the usage with `[ - ]`; 4BSD has `[ -a ]`) with the SCCS line of WEGA
  `@[$]strings.c\t1.3 11/18/83 14:19:40 - 87wega3.2c` in front, for the s.out of WEGA (`<s.out.h>`):
  - the header read is the s_exec and two entries of the segment table (56 bytes);
  - ismagic knows N_MAGIC1, N_MAGIC3 and N_MAGIC4;
  - the code of segment 0 (sg_code) is skipped, the data searched: `header.seg[sep].sg_data` with
    `sep = header.hdr.s_magic == N_MAGIC3 ? 0 : 0`: the compare is made, the index is always 0 (a separate I&D file is
    searched in the data of segment 0). The struct and the name sep are guessed; `== N_MAGIC3` alone or `? 1 : 0` give a
    tcc or jumps, the original has `cp; sub r2,r2; ld temp,r2`.
- Built by ccvm with the libc of the system (-lc), byte-identical.
