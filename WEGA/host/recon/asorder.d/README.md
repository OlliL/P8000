# asorder.d: the measurements of host/recon/asorder.py (2026-11-29)

- `random200.names`: 200 random names given to /bin/as (without -f) as externals in this order (module `r`, procedure
  `q`); `random200.as`: the order of the symbols in its object (`nm -p`). The model gives it exactly.
- `dcheck_v7_ccv0.s`: src/cmd/dcheck.c with the declarations in the V7 order, `ccv0 -O -S`. The model gives the bss order
  of /etc/dcheck (sblock itab nfiles fi ilist nerror ino headpr iaddr ecount).
- `cpp_sys3_ccv0p.s`: src/cmd/cc/cpp/cpp.c with the common data in the order of the System III source, `ccv0p -O -S`;
  `cpp.bss`: the order of the 57 commons of /lib/cpp. The model: all 57 with the EPU names and the names cut to 8
  characters (`_bufstack` as `_bufstac`; whole: 47 in place, the ten from it on behind it); 42 without the EPU names.
- `probe.sh NAME...`: the order /bin/as writes the given names in (WEGA_ROOT, emulator paths inside).
