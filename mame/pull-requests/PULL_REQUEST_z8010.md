# machine/z8010: fixes for the "set all inhibit" commands, SAR wrap, command %10 and SWW

I found these with the P8000 driver (separate PR). WEGA boots with and without
them; its `_invsdrs` writes %15 with whatever is left in a register, which the old
behaviour turned into random flag changes.

## What changed

Four corrections, each from the Z8010 documents (U8010 technical description,
Zilog System 8000 Hardware Reference Manual, Moore's "Z8000 Handbook").

- Commands %15 and %16 (set all CPU-inhibit / DMA-inhibit flags) cleared the
  flags in all descriptors when the data byte was zero. The data byte is not part
  of the command (U8010 6.2.21/6.2.22; System 8000 manual table 3-2; Moore ch. 5),
  so they now always set the flags. I checked this on a real P8000 16 bit board:
  %15 and %16 with data byte 00 set the flags in descriptors 5 and 63.
- The auto-incremented SAR wraps from 63 to 0 ("Dem Deskriptor 63 folgt dabei der
  Deskriptor 0", U8010 6.2.13, 6.2.14, 6.2.16). `INC_SAR()` and `INC_DSC_SAR()`
  stayed at 63. I checked this on the real P8000 as well: with SAR at 63, both
  auto-increment reads left it at 0.
- Command %10 resets MR, VTR and DSCR (all bits zero, SAR untouched; U8010 6.2.17,
  table 6.2). The device did not know it. On the real P8000, MR and DSCR read
  zero after the command and SAR was unchanged.
- The secondary write warning (SWW) is only set for a write to the system stack
  (status %9, system mode) while a flag is already set; any other write warning in
  that state is FATL (U8010 5.2, p. 34). The device checked the mode only, so a
  system mode write from a data access set SWW.

## Side effects

In MAME only the P8000 and the System 8000 use the Z8010.

## Tested

- %15 and %16 on a real P8000: https://github.com/OlliL/P8000/tree/master/mame/tests/02-z8010-set-all-inhibit-flags
- SAR wrap on a real P8000: https://github.com/OlliL/P8000/tree/master/mame/tests/03-z8010-sar-wrap
- command %10 on a real P8000: https://github.com/OlliL/P8000/tree/master/mame/tests/04-z8010-reset-command-10
- the SWW change only in the emulator, not on real hardware
- P8000: a complete native build of the WEGA operating system, more than 24 hours of compiling
- System 8000: a complete native build of the ZEUS operating system, 2 days of compiling

AI disclosure: this change was made with the help of Claude Sonnet 5.5 and Claude Opus 5.6.
