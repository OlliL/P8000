# P8000 in MAME: final to-do list

Working list for the MAME contribution (driver `src/mame/ddr/p8k.cpp`), in the order in which it is to be done.
Background: [LOG.md](LOG.md). What a reviewer should look at: [REVIEW_BRIEF.md](REVIEW_BRIEF.md).
Status as of 2027-01-02, step 2 done but for the full build, review of step 3 done and fixed.

Branches in the fork `OlliL/mame` (never push to `mamedev/mame`):

- `p8k-clean`: the working branch, on mamedev `master` of 2027-01-01 (`a0748c32`). Source for the pull requests.
- `p8k-firmware-selftest`: the old working branch, kept as a backup.

Planned pull requests: **A** driver, **B** z8000 PC wrap, **C** z80pio priority, **D** z8010, **E** z8000 cycles of the block instructions
(new since 2026-12-29). Not part of the P8000 work: **F**, the lost zero hunk of a CHD with a `.dif` (`MAME_BUGS.md` in ZEUS-WEGA).

## 0. Decisions (author, 2027-01-02)

- The entry page for the PR is `mame.php` on the homepage: how to start the P8000 in MAME, hints, where things are. PR A links to it. So the page has to
  be online before PR A is opened. The EPROMs and disks are on GitHub; see "Side by side" for how the page refers to them.
- The MON16 ROMs lose the `_udos` in the driver.
- PR A (driver) goes first. The order of the others is free.
- System 8000 and P8000 are tested by the author: both operating systems completely compiled on themselves, 24 hours and more.
  For the Z8000 changes one more system with another architecture is wanted: the Olivetti M20, step 5.

## 1. Move the PR drafts here

- [x] The five `PULL_REQUEST_*.md` are in [pull-requests/](pull-requests/), removed from `p8k-clean`, links in `REVIEW_BRIEF.md` corrected (2027-01-02).
- [x] Branch plan in `REVIEW_BRIEF.md` up to date: rows for the 10 commits since 2026-12-19, PR E added.

## 2. Bring `p8k-clean` to the current mamedev `master`

Before the review, so that the review sees the code that is sent.

- [x] Backup tag `backup-p8k-clean-2027-01-02` (also in the fork), `master` of the fork synced, `p8k-clean` rebased on `a0748c32` without conflicts (2027-01-02).
- [x] `z80dma` changes of upstream (`b12c66e1b`, `484b99357`): no effect on the P8000, see LOG.md.
- [x] MON16 ROMs renamed in the driver.
- [x] Build of the three drivers P8000, M20, System 8000, `-validate`, `-verifyroms`, hardware tests, WEGA, UDOS, M20 boot: as before the rebase (LOG.md).
- [x] Force-push the rebased `p8k-clean` to the fork (2027-01-02).
- [ ] After step 3: full build from scratch (an own build directory or `make clean`): the objects of before the rebase must not be used again, see LOG.md.

## 3. Run the `mame-review` skill

- [x] Skill installed, updated from 1.1 to 1.3 (2027-01-02).
- [x] Whole series reviewed, findings fixed, result in LOG.md (2027-01-02).
- [x] Build of the three drivers, `-validate`, self tests, WEGA boot, UDOS, M20 after the fixes.
- [x] Fixes committed by pull request: driver (A, `04b8b4be`), `z80ctc`/`z80dma` (A, `4fc36edd`), indentation in `z8000ops.hxx` (B, `64ca6f60`).

## 4. Make one branch for each PR

- [x] (2027-01-02) From the current mamedev `master`, by the branch plan. A, B and D are independent of each other.
  - E changes the same lines as B (restart of the block instructions): it goes on top of B.
  - C and A both change `z80pio.cpp`: whichever is merged second is rebased.
- [x] Rewrite the messages of the commits that are squashed into (DAB, PC wrap, driver).
- [x] No `PULL_REQUEST_*.md` in any branch.

## 5. Test the shared devices with other drivers

Method: two builds of the same `master`, without and with the change; same machine, same input, compare screen and output.

Booting and comparing a picture is not enough (author, 2027-01-02). So in addition:

- A test build that computes the old and the new logic side by side and counts where they differ (not for the PR). It shows whether a system reaches the
  changed places at all, and each difference can be looked at.
- Own test programs for what normal software does not reach (PC at the end of a segment; PIO port A interrupting the service routine of port B).
- Load for hours of emulated time, not the boot: M20 with OliTest (all tests, in a loop), copying and comparing floppies, sorting and decimal arithmetic in
  BASIC, MS-DOS on the 8086 card. Results compared by content (files, sums), not by picture only: with E the timing changes, the results must not.
- The same for the PIO drivers, each with a program that uses the PIO interrupts.

Done 2027-01-02, with all changes together (results in `LOG.md`): full build and system tests, Z8000 against the captures of a real Z8001, M20 (OliTest, BASIC, floppy,
MS-DOS), PIO on the VCS 80. Open: repeat for each branch alone.

- [x] System 8000 and P8000 (author): native build of ZEUS and WEGA.
  - These runs were with the current state of the source, E included (author, 2027-01-02).
- [ ] Olivetti M20 (`m20`), for B, E and DAB: Z8001, no MMU in the driver, 8086 card, other operating system (PCOS, BASIC); "working" in MAME.
  - ROMs: `m20.bin`, `m20-20d.bin`, `m20-20f.bin`, `apb-1086-2.0.bin` are in `roms/` since 2027-01-02, CRCs right. From the public archive of Christian
    Groessler, the author of the MAME driver (`ftp.groessler.org/pub/chris/olivetti_m20/`).
  - Disks: `pcos30ea` and `pcos102` of the software list `m20` (CRCs right) in `roms/m20/`; OliTest and PCOS 1.3 as `.img` in `roms/m20/disks/`
    (from the same archive, not the files of the list).
  - Runs: self test of the ROM, PCOS boot, OliTest, BASIC program with decimal arithmetic, `msdos20` on the 8086 card. Without and with each change.
- [ ] Count in both systems how often the changed places are reached (debug counters, not for the PR): a run that never wraps the PC proves nothing for B.
- [ ] `polepos` (2 x Z8002, timing) for E: ROMs only if the author owns them, else ask for testers. `c900`, `onyx`, `wicat`, `m40`, `m44` are "not working" in MAME: build only.
- [ ] D (Z8010): no other driver emulates it (`m20.cpp` and `c900.cpp` only name it in comments). System 8000 and P8000 are the whole test.
- [ ] Z80 PIO (104 source files): list the drivers that use mode 3 or both ports with interrupts, these are the ones C can change. Test those
      for which the author owns ROMs.
- [ ] Z80 CTC and Z80 DMA: opt-in or a hook only. Show by reading the diff that nothing changes for others; build and `-validate` are enough.
- [ ] State in each PR what was run and what was only built.

## 6. Build and CI for each branch

- [ ] Full build, `DEBUG=1`, `-validate`, `srcclean`, include guards, `xmllint`.
- [ ] CI in the fork green for each branch. The last runs (2026-10-16, `6ee0c0b6`) failed with clang, order of `m_dram8`/`m_adp_view`; the order is right
      now, but CI has not run since. Windows takes more than 3 hours.

## 7. Write the PR texts (author)

Rule S-1 of the review skill 1.3 is **Blocking**: the description and the replies to reviewers are the author's own words, in English; text generated by
an LLM is not accepted, a machine translation of the author's own words is. The five drafts are written by an LLM: use them as a source of facts only.

- [ ] Read all five drafts completely and check each statement. "I, @OlliL, reviewed it myself" has to be true when they are sent.
- [ ] Write each text new in own, short words (German first and then a machine translation is fine).
- [ ] AI disclosure: all models that took part in the commits of that PR. So far Opus 5.6 is
      only in E; the models that do steps 2 to 4 have to be added where they change code. Compare with the `Co-Authored-By` lines.
- [ ] Finish draft E (review by the author, remove the draft paragraph).
- [ ] Heading "Systems promoted to working" in the commit message of the driver.

## 8. Open the pull requests

- [ ] Check mamedev `master` once more for changes in the shared devices.
- [x] `mame.php` is online (2027-01-02); the driver and the draft of PR A link to it.
- [x] A is open: https://github.com/mamedev/mame/pull/17292 (2027-01-02).
- [ ] Then B, C, D, E in any order, but E after B, and C rebased on A.
- [ ] F separately, when somebody has time: test the fix, look whether it is known.

## Side by side: page `mame.php` on the homepage

Can start at once, has to be online before step 8. `~/htdocs/P8000/mame.php`, link in the "Projects" cards of `index.php`.

- [ ] What is emulated, screenshots, how to start `p8000` and `p8000_16`, keys (Ctrl+Pause = RESET, Pause = NMI), `-natural`.
- [ ] Say which MAME is needed: until PR A is in a MAME release, only a build of the fork works.
- [ ] Proposal: `mame.php` only names the sets and links to the directory and the releases on GitHub, no direct links to single files. No written MAME rule against
      such links was found (the note in LOG.md 10 has no source), but it is a sensitive topic there.
- [ ] EPROMs from `OlliL/P8000/firmware/eproms`: table set, name in MAME, file, link. All 11 files are there and have the right CRC; names have to be
      changed to lower case.
  - `p8000`: `MON8_1_3.1_NUR8BIT`, `MON8_2_3.1_NUR8BIT`
  - `p8000_16`: `MON8_1_3.1`, `MON8_2_3.1`, `MON16_1H_3.1`, `MON16_1L_3.1`, `MON16_2H_3.1`, `MON16_2L_3.1`
  - `p8k_terminal` (both machines): `P8T_1_5.0`, `P8TEZS`, `P8TDZS`
- [ ] Disk images from the ZEUS-WEGA releases, as a table (for MAME: the `.chd` of disk 1 and disk 2):

  | Release | WEGA (`p8000_16`) | ZEUS (`s8000`) | WEGA floppies |
  |---|---|---|---|
  | `v3.1-wega` | disk 1, 2 | - | start, 14 installation |
  | `v3.21` | disk 1, 2 | disk 1, 2, tape | start, 14 installation, 3 packages |
  | `v3.21-update` | disk 1, 2 | disk 1, 2, tape, upgrade tape | start, 14 installation, 3 packages |
  | `v3.3` | disk 1, 2 | disk 1, 2, tape | start, 14 installation, 3 packages |
  | 4.0 (planned) | with TCP/IP | with TCP/IP? | |

- [x] The card "Floppy archive" in `index.php` links to `arch/` now (was `arc/`, a 404).
- [x] `mame.php` written with two screenshots, card in `index.php` (2027-01-02). Uploaded 2027-01-02. Left: numbers and status of the pull requests when they are open; change the sentence about the branch when PR A is in a release.
- [ ] Optional: page in the MAME wiki "how to install WEGA on the P8000".

## Optional, blocks nothing

- [ ] Terminal: Ctrl+Pause / Pause on a real keyboard, colour setting, bell, VT100 mode.
- [ ] Ask the Z8001 specialist: non-segmented `IRET`/`LDPS` clear the PC segment number of a Z8001 (`m_pc = POPW(SP)`); is that right?
- [ ] Test 07 run 9, a delay loop before the page change, to see whether the held value decays.
- [ ] Run the two `w31doc` disks once (mount in WEGA, copy a packed manual).
- [ ] The checksums printed on the labels ("Pruefsumme", COPY.DISK / COPY.TAR under UDOS) could prove that the images equal the originals; algorithm not known.
- [ ] Real machine: Z8010 SWW (needs a translation and a deliberate violation), Z80 PIO port priority (hard to provoke; would be the missing evidence for C).
- [ ] Terminal: `char_to_key()` still asks the host for the keypad Enter key (`code_pressed`), to drop its character in the `-natural` mode. A reviewer may ask about it.

## Notes

- Keep `LOG.md` current when something is found or decided.
- Every new commit on `p8k-clean` gets its row in the branch plan of `REVIEW_BRIEF.md`.
- Test programs and scripts are in [tools/](tools/), generated by `gen.py` and
  `gen_z8010.py`, entered through MON16 `D <addr>` in upper case hex, started with `G <addr>`.

## Done

- CI of the fork PR #2 green (Linux, macOS, Windows, include guards, XML/JSON).
- Local tests: reduced series without the optional commits boots WEGA (1 MiB, 8 MiB) and UDOS;
  `DEBUG=1` build, clang 18, `-validate`, `srcclean`; other drivers that use the changed
  devices build and validate (not booted, no ROMs).
- Real-machine tests 01 to 05 (4 MiB board) equal the emulator: saved PC bit 15, Z8010
  `%15/%16`, SAR wrap, `%10`, PC wrap at FFFF. See [tests/](tests/README.md).
- [x] Reviewed with the `mame-review` rules, findings fixed (`2c89a5a0`), ROM CRC/SHA1 checked against the
      owner's files, PR draft A, review brief and LOG updated (2026-10-23).
- [x] Decided 2026-10-23: the terminal is part of the driver commit (squashed into it; branch history rewritten).
- [x] Repeating block instructions and the PC wrap: reproduced 2026-10-16 (`ldir` at
      `<<1>>%FFFC`: old core jumps to segment 0 after one round, R1=2) and fixed with
      `addr_sub(m_pc, 4)` (32 places, commits `9e2fd9eb` and `8f363c71`; first as `restart_insn()`,
      changed after a review comment). New core copies all 3 words and
      continues at `<<1>>%0000`. Test: `tools/run_blk.sh` + `tools/blk2.lua` (emulator only).
      Split: see the branch plan in [REVIEW_BRIEF.md](REVIEW_BRIEF.md#branch-plan).
- [x] Real-machine test 06 (`tests/06-z8000-block-instruction-restart`): measured 2026-10-16, `7F21 D050 8200 0002`, `A001 A002 A003`, as the emulator.
- [x] Manual references for the PC wrap and the block restart added to the PR draft and the brief (LOG.md).
- [x] Audit of the other PC updates (calls, jumps, `RET`, traps, `IRET`, non-segmented mode): all
      keep the segment, nothing more to change (LOG.md, audit section; emulator check of `jr` at `<<1>>%FFFE`).
- [x] DAB after a subtraction (@tpaxia, test cases captured on a real Z8001): commit `3f190b3d`,
      `highfix = C || orig > 0x99` for both directions; the 764 table cases unchanged, all reported
      silicon cases match (LOG.md 4.1).
- [x] `p8k_dma_device` is private now (`DEFINE_DEVICE_TYPE_PRIVATE`, exposed as `ua858d_device`).
- [x] RS232 ports: the callbacks use the port references instead of tag strings (slot names unchanged).
- [x] `m_dram8` is a `memory_share_creator<uint8_t>` now.
- [x] `board16_reset()` no longer resets child devices; `soft_reset_w()` (the only place that needs it) does.
- [x] Save states: members registered, tested in WEGA, `MACHINE_SUPPORTS_SAVE` set (LOG.md).
- [x] Address bus with MMU ON and no MMU driving it: bus-hold model (commit `11b2ab18`, replaces
      `ad94c641`), test 07 runs 1-8 on the real machine, emulator equal, sa.diags passes (LOG.md 5.5).
      Split: see the branch plan in [REVIEW_BRIEF.md](REVIEW_BRIEF.md#branch-plan).
- [x] `hash/p8000_flop.xml` against the software list rules: mechanical checks pass, all sets verify,
      OS/M tested, titles/part numbers/versions/dates now from the disk labels and the READMEs the
      owner supplied (commit `caaf82fb` on `p8k-clean`, to be squashed into the software list commit).
- [x] Heading "Systems promoted to working": the skeleton had both systems as not working,
      names match the driver.
- [x] Check mamedev `master` for changes in `z80pio`, `z80ctc`, `z80dma`, `z8000`, `z8010`
      since `f26abf2b`: none (state 2026-10-16, `a9d405aa`); test rebase clean, build/validate/test 06 ok
      (LOG.md, last section). Repeat right before submission.
- [x] EPROM labels of the 8 bit only machine: only pencil labels (`mon16...` and a CRC), no component
      identifiers on the boards; nothing to rename, the file names stay.
- [x] Real `MAXSEG` display: the original machine shows `3F` with 4 MiB and `0F` with 1 MiB, as the emulator.
