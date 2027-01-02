# ddr/p8k.cpp, machine/z80pio, z80ctc, z80dma, cpu/z8000: Emulated the P8000 16 bit board, WEGA boots

This PR brings the EAW P8000 16 bit board and its subsystems. While I know C OKish and the hardware pretty well (check out my own hardware I produced for the system for example a harddisk emulator at https://www.pofo.de/P8000/wdcemu.php), I used Claude Code to assist me with the coding because my C++ skills are definitly lacking. See the AI disclosure at the end of this PR.

## What changed

The P8000 driver moves from `skeleton/` to `ddr/` and now emulates the 16 bit board (Z8001 with three Z8010 MMUs) next to the 8 bit board (Z80). The two boards talk through their PIOs, as on the real machine. I added a Winchester
disk controller as a software model of the protocol on PIO2. I also added the U130 clock module.

The driver needs small changes in four shared devices, which are part of this PR:

1. Z8000 DAB gave wrong results (WEGA printed `13000 + 3000` as 0, the same happens with ZEUS on the System 8000)
2. Z80-PIO answered an interrupt acknowledge for a port that had not enabled its interrupt and lost a mode 3 match while the port was in service (one lost edge hangs the WEGA kernel in the coupling loop)
3. Z80-CTC gets an opt-in `set_reload_on_reset()` (the monitor self test needs it)
4. Z80-DMA gets a virtual `byte_counter()` because the UA858D (east german Z80 DMA clone) reads back one count less than the Z80 DMA.

The last two do not change other systems.

Other corrections I found on the way (Z8000 PC wrap, PIO port priority and mode 3 after RETI, several Z8010 commands) are not needed to boot WEGA. I'll create seperate PRs for them.

Most changes are based on the chips datasheets, documentation or public available books. Sources are referenced in each commit message. I tried to reference only documents which are available online. Sometimes I needed to add references to printed books. I can provide scans of the relevant chapters if wanted.
The DAB fix was checked by @tpaxia on 2026-10-30 against test cases captured on a real Z8001. He also delivered a fix for the substraction which is included (I only fixed the addition at first). 

The serial clocks are *not* emulated edge by edge. WEGA opens seven lines at 9600 baud. With the CTC division for the SIO clocks this would end up generating 4.3 million timer events per second. This seems not wise especially because most of the WEGA terminals will be idle all the time. The driver therfor uses the time constant written to the CTC, cloks the SIO channel itself and stopts the clock while the terminal just idles (nothing sent nor received). The downside: on these CTC channels the count and the interrupt of the counter mode are missing. I found nothing in the firmware, the WEGA kernel or the standalone diagnostics that uses them. The 60 Hz clock of WEGA uses the clock input of the CTC device for the same reason. Together this made the idle machine nearly *three times* as fast.

## Using it

The ROMs needed to start the 8Bit-Only P8000 are dumps from real hardware as they where never on any release floppy as far as I know. The other ROMs are officially released ROMs (people used to programm their EPROMs on their own back then).

The console itself I emulated the P8000 Terminal which is a small Z8 (UB8840) system with a i8275 CRTC clone. It starts in ADM-31 mode which is the default mode of a terminal assumed by WEGA. It uses an own set of ROMs in p8k_terminal.

The natural keyboard mode is the recommended one (`-natural`). The original keyboard and therfor the firmware as well has brackets, pipe and backslash on the keys of the German umlauts. The terminal turns the typed characters on the host into the scancodes the firmware needs. They follow the layout of the host keyboard. `PORT_CHAR` is not used because it is not enough for this. The displayed characters on the screen change with the character set selected by F1 (english keyboard layout, german keyboard layout). This functionality comes from the Terminals own firmware so there is not much we can do about that. F3 is also used by the terminal software for switching video attributes (blinking text, inverse colors and so on).

The real hardware has two important Buttons "RESET" and "NMI" which are used to either reset or start the system. Reset can be entered by pressing "Ctrl+Pause" and NMI can be entered by pressing just "Pause"

I also added a list of floppies working with this system
- UDOS (Z80 RIO clone) system disk
- OS/M (CP/M clone) system disk
- WEGA Start- and Installationdisks (can be used to start and/or install WEGA on an empty harddisk, described on my homepage pofo.de how)

Online ressources about the System can all be found here: https://www.pofo.de/P8000/ There is also a mame subpage which describes how to use the system in mame and where to get the ROMs, disk images and so on.

## Tested

- a full build, `mame -validate`
- the terminal on both machines (banner of the firmware, keys reach the monitor, save and load)
- the monitor self tests of both boards,
- a complete WEGA installation from the floppies and a boot to multi-user with 1 MiB of memory
- the standalone diagnostics (`sa.diags`)
- a complete build of the WEGA operating system (check out https://github.com/OlliL/ZEUS-WEGA) which took around 24 hours with -notrothle
- the Z8000 core against 2946 test cases captured on a real Z8001 (https://github.com/tpaxia/z8000_test, run in MAME with its test machine): 5 DAB cases failed before and pass now, all other results are the same as before
- other systems to test for sideffects of the shared device changes
  - S8000 complete build of the ZEUS operating system (took 2 days non stop compiling)
  - Olivetti M20: 99 passes of the motherboard test of OliTest, a BASIC program with sorting and double precision sums, formatting and copying a floppy, MS-DOS 2.0 on the 8086 card, same results with the old and with the new Z8000 core
  - VCS 80 (Z80 PIO): data entry, running a program and all pairs of its special keys, same behaviour with the old and with the new PIO
- on real hardware: how the 16 bit board behaves with its MMUs switched off: https://github.com/OlliL/P8000/tree/master/mame/tests/07-p8000-16-fetch-with-mmu-off

AI disclosure: assisted by Claude Haiku 5.5, Claude Sonnet 5.5, Claude Opus 5.5 and Claude Opus 5.6.
