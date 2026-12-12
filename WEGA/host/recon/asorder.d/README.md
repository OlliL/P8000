# asorder.d: the measurements of host/recon/asorder.py (2026-11-29)

- `random200.names`: 200 random names given to /bin/as (without -f) as externals in this order (probe.sh: module `pr`,
  procedure `q`); `random200.as`: the order of the symbols in its object (`nm -p`). The model gives it exactly with the
  sections `pr_p`, `pr_d` entered behind the permanent names (`_vdw` lies behind them: `pr_d` has its home 197). Measured
  again 2026-12-12: the first measurement had a module of one letter, which as refuses (error 61) and then enters no
  module and no sections; it differed in `_vdw` only.
- Measured with valid modules (2026-12-12): an `external` name with a type becomes a common (`C`, its size) in the object;
  `internal` names, constants (`:=`) and labels of a procedure take a slot but are not in the object (a label keeps its
  slot after its procedure); a name already there as a label or a constant swallows a later `external` of the same name
  (the name is then not in the object at all); a name in other case is another entry with the same home; a name used
  twice, or in two procedures, is one entry.
- `dcheck_v7_ccv0.s`: src/cmd/dcheck.c with the declarations in the V7 order, `ccv0 -O -S`. The model gives the bss order
  of /etc/dcheck (sblock itab nfiles fi ilist nerror ino headpr iaddr ecount).
- `cpp_sys3_ccv0p.s`: src/cmd/cc/cpp/cpp.c with the common data in the order of the System III source, `ccv0p -O -S`;
  `cpp.bss`: the order of the 57 commons of /lib/cpp. The model: all 57 with the EPU names and the names cut to 8
  characters (`_bufstack` as `_bufstac`; whole: 47 in place, the ten from it on behind it); 42 without the EPU names.
- `probe.sh NAME...`: the order /bin/as writes the given names in (WEGA_ROOT, emulator paths inside).
