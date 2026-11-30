# 169 The programs of /usr/bin

## Status

planned (part of 160; after 168)

## Goal

Every file of `usr/bin` that COVERAGE shows as `source`, `sys3` or `todo` byte-identical from source, each program with a
corpus (120 pattern); PLZ excepted (increment 170).

## Done when

- Every entry of the list below ticked (exact, or its state in `findings.json`); COVERAGE shows `usr/bin` without
  `source`, `sys3`, `todo` except PLZ.
- checkall ALL OK on the last commit; `src/COVERAGE.md` regenerated.

## Read first

- `../../CLAUDE.md`, `host/HOWTO_reconstruct.md` (setup.py, phase A, source forms, "No source").
- `161-bin-phase-a.md`, "Rules of this run" (they apply here, unless the owner decides otherwise).
- `host/OLDCC.md` section 2 (which compiler a dating points to), `host/OLDCC_DATES.md`.

## Known

- The list from `src/COVERAGE.md` (2026-11-30, on 4b10d342), ordered by status (`source` and `sys3` first, then
  `todo`, as the owner set it 2026-11-30), within a status by the size of the original (bytes; kind E707/E711/...).
- Copies: the identical files of the root (md5), noted in the list.
- Not in the list (PLZ, 170): plz, plzsys, plzcg.

## Steps

The list, in this order. Ticked = worked on, no statement whether exact.

### source (5: a source is in src, nothing built from it yet)
- [ ] xstr (9794, E707)
- [ ] units (11258, E707)
- [ ] news (12074, E707)
- [ ] cref (12646, E707)
- [ ] yacc (37224, E611)

### sys3 (62: a file of the name in tmp/sys3)
- [ ] reset (364, E707)
- [ ] line (400, E707)
- [ ] tabs (3536, E707)
- [ ] cut (3596, E707)
- [ ] paste (4198, E707)
- [ ] tty (4316, E707)
- [ ] xargs (4368, E707)
- [ ] getopt (4900, E707)
- [ ] cal (4952, E707)
- [ ] pcat (5004, E707)
- [ ] code (5022, E707)
- [ ] wc (5110, E707)
- [ ] logname (5198, E707)
- [ ] banner (5242, E707)
- [ ] unpack (5302, E707)
- [ ] mesg (5368, E707)
- [ ] split (5372, E707)
- [ ] spellin (5404, E707)
- [ ] spellout (5536, E707)
- [ ] hyphen (5680, E707)
- [ ] pwck (6054, E707)
- [ ] crypt (6148, E707)
- [ ] checkeq (6314, E707)
- [ ] what (6462, E707)
- [ ] expand (6536, E707)
- [ ] col (6720, E707)
- [ ] whatis (7044, E707)
- [ ] grpck (7050, E707)
- [ ] join (7102, E707)
- [ ] comm (7110, E707)
- [ ] cb (7190, E707)
- [ ] checkcw (7472, E707)
- [ ] help (8076, E707)
- [ ] fgrep (8954, E707)
- [ ] id (9030, E707)
- [ ] tsort (9264, E707)
- [ ] uniq (9320, E707)
- [ ] ptx (9566, E707)
- [ ] pack (9888, E707)
- [ ] man (9894, E707)
- [ ] sdiff (10064, E707)
- [ ] val (10436, E707)
- [ ] prof (10744, E707)
- [ ] bdiff (10948, E707)
- [ ] expr (11342, E707)
- [ ] csplit (11834, E707)
- [ ] timex (13198, E707)
- [ ] cw (13272, E707)
- [ ] m4 (14070, E707)
- [ ] ct (15610, E707)
- [ ] cu (16606, E707)
- [ ] deroff (18760, E707)
- [ ] unget (19352, E707); a copy of sact (rule 3 of 161: ln/cp, no program of its own)
- [ ] comb (21326, E707)
- [ ] error (23850, E707)
- [ ] acctcom (24880, E707)
- [ ] rmchg (25488, E707); a copy of cdc (rule 3 of 161: ln/cp, no program of its own)
- [ ] prs (25864, E707)
- [ ] admin (26502, E707)
- [ ] lpr (28762, E711)
- [ ] get (30466, E707)
- [ ] delta (32524, E707)

### todo (44: no source)
- [ ] SEND (5194, E707)
- [ ] users (5844, E707)
- [ ] daytime (5940, E707)
- [ ] getNAME (6196, E707)
- [ ] talk (6766, E707)
- [ ] apropos (6808, E707)
- [ ] whoami (7412, E707)
- [ ] head (7750, E707)
- [ ] look (7798, E707)
- [ ] dfilter (8116, E707)
- [ ] LOAD (8130, E707)
- [ ] objhdr (8246, E707)
- [ ] script (9028, E707)
- [ ] strings (9476, E707)
- [ ] objsu (9710, E707)
- [ ] at (10094, E707)
- [ ] objdu (10212, E707)
- [ ] sprof (10774, E707)
- [ ] quot (14180, E707)
- [ ] whois (14384, E707)
- [ ] mmchek (14508, E711)
- [ ] uimage (15302, E707)
- [ ] flow (16192, E707)
- [ ] sed (16734, E707)
- [ ] zmprint (16796, E711)
- [ ] str (18082, E707)
- [ ] ctags (18462, E707)
- [ ] sact (19352, E707)
- [ ] vnews (22772, E707)
- [ ] cdc (25488, E707)
- [ ] rmdel (25488, E707); a copy of cdc (rule 3 of 161: ln/cp, no program of its own)
- [ ] vls (25886, E707)
- [ ] xq (27214, E711)
- [ ] neqn (27314, E711)
- [ ] nq (28762, E711); a copy of lpr (rule 3 of 161: ln/cp, no program of its own)
- [ ] zmenu (28998, E711)
- [ ] eqn (30016, E711)
- [ ] bcheck (33048, E707)
- [ ] tbl (36424, E711)
- [ ] nroffv7 (39066, E711)
- [ ] troffv7 (42446, E711)
- [ ] troff (42600, E711)
- [ ] awk (50302, E711)
- [ ] nroff (55202, E711)

## Decisions

## Not part of it

PLZ: increment 170.

## Log
