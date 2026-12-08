# 190 Release: installation floppy images

## Status

open (after 180)

## Goal

The WEGA 3.1 installation floppies (root1..5, usr1..9; doc1..2 are out of scope) made from the install tree of `src/`, as RAW images and, where
the tools allow, as CopyQM (`.cqm`) and TeleDisk (`.td0`); byte-identical with the original images in
`tmp/wega31_disks` for the initial release (owner 2026-12-08); later releases are not meant to be byte-identical.

## Done when

- The initial release: the 14 RAW images are byte-identical with the originals. CopyQM (`.cqm`) next to them is wanted, but
  not required to be byte-identical (owner); TeleDisk only if a writer exists.
- A script (`host/tools/`) builds every floppy from the manifest and the install tree: file system, generated CONTENTS, boot
  block of root1. It always builds all images. A file of the manifest missing in the install tree is left out of the image and
  of its CONTENTS, listed at the end, exit status not 0.
- The images install with `../mame/tools/wega_install.py` into a tree equal to the install tree, and the root1 floppy boots
  sa.install in MAME (`180`).
- At run time nothing reads `tmp/wega31_disks`.

## Read first

- `../mame/tools/wega_install.py` (head comment: CONTENTS format, how sa.install installs), `../mame/tools/wegafs.py` (the file
  system as read; it has no writer), `../mame/tools/wegafs.md`.
- `src/cmd/standalone/sa.install.c` (what the installer expects of a floppy).

## Known

- The originals: 16 RAW images of 737280 bytes (720K) in `tmp/wega31_disks` (`w31root1..5`, `w31usr1..9`, `w31doc1..2`).
- Each floppy holds a WEGA file system with the file `CONTENTS` in its root directory; CONTENTS names the target directory,
  mode, owner and the name on the floppy and on the disk (`FILE [NAME]`); files lie flat in the root of the floppy.
- root1 starts with a boot block: its first 512 bytes differ from `/pb.image` of the tree from byte 36 on (to be explained).
- The time stamps on the floppies are those of the build of the distribution (1988, 1989).

- Layout of the originals (measured 2026-12-08 with scratch scripts on all 16 images; to be made a proper script in step 1):
  - Superblock (big endian): s_isize = 59 and s_fsize = 1440, but the i-list really is blocks 2..58 (57 blocks, 456 i-nodes: the
    free i-node count fits 456); the root directory lies in block 59, so s_isize 59 does not mean the i-list size. s_m = 1,
    s_n = 72, s_fname = "root1" etc., s_fpack = "1", s_time per floppy (1988..1989), tfree and tinode fit the contents.
  - Block 0 is filled with 0xE5 (the formatter) on every floppy except root1 (boot block there). Unused i-nodes are zero;
    i-node 1 has 0x80 in its first byte; a few floppies keep stale i-nodes (usr1: 3, root1: 2).
  - Free blocks: 3841 of 3843 are not zero. Most are 0xE5 (formatter fill), the others are the free list chain blocks
    (nfree = 0x32) and, mainly on root1 (about 370 blocks) and usr1 (about 180), left-overs of deleted files; usr7 has
    5 blocks both in a file and in the free list.
  - Files are not laid out freshly: i-node numbers run downwards (CONTENTS = 102, adb = 101, ...) with gaps and a few late
    ones (80..82), data blocks ascend in directory order, the indirect block follows its first ten data blocks, but some
    files (sa.format, sa.verify, .cshrc, sa.diags, sa.timer on root1) lie far behind (blocks 1038..1296), so the floppies
    were edited after the first copy. The layout is history, not a function of the file list.
  - Consequence: a clean writer cannot give byte identity. The follow-up script needs a layout table per floppy (i-node
    number, block runs, free list order, left-over blocks) beside the time stamps.

- doc1, doc2 have no CONTENTS: they hold a plain directory tree of compressed manuals (`wsh/`, `wdpband_A..D/`, `*.dr.z`,
  time stamps 1989). Nothing of it is in the install tree or in `src/` (measured 2026-12-08). root and usr floppies: the
  CONTENTS has no end marker; its length is the file size (root1: exactly 2048 bytes, usr6: 5148); sa.install allows 15 blocks.
- The boot block of root1: `boot0.fd` built from `src/cmd/BOOT0/boot0.fd.s` (466 bytes, as, ld -s, strip -h) is exactly the
  first 466 bytes of block 0 of w31root1; the rest of the block is zero (measured 2026-12-08). `pb.image` (464 bytes, from
  boot0.md.s) is a different file.
- Extra files on the originals that their CONTENTS does not name: usr6 `nrd` (126 bytes, a csh script, not in the tree), usr9
  `term` and `text` (identical with `src/cmd/text/shells.d/term` and `text`, which usr4 installs to /usr/lib/help).
- `host/floppies/` (2026-12-08): `extract_originals.py` (one time), `manifest.csv`, `legacy/` (times, super block, free lists,
  i-nodes, directory entries, 630 left-over block files, the three extra files). The CONTENTS of all 14 floppies is regenerated
  from the manifest byte for byte.

## Steps

1. Read the originals completely (once, with a script of its own): per floppy the file system layout (block order, inode
   order, free list, free blocks, rest of CONTENTS, superblock, atime/ctime), what the files determine and what the tool that
   made the floppy.
2. The manifest (CSV, one row per entry: floppy, directory, mode, owner, group, name on floppy, name on disk, source in the
   install tree, hard link, device), made once from the CONTENTS of the 14 originals; then kept by hand. It is also the list of
   expected files.
3. The writer (file system, generated CONTENTS, boot block from `src/cmd/BOOT0/boot0.fd.s`, check of the capacity of a floppy).
4. The follow-up script ("Nachlaufscript") with its tables, made once from the originals: time stamps per file (own CSV), and
   whatever else the layout needs (hard-coded or a parameter file beside it, whichever works better). It is deleted with the
   first new release. A manifest file missing in the time stamp table is a warning at the end only.
5. Compare with the originals (cmp); explain every difference left.
6. CopyQM, TeleDisk: measure what `dskconv` writes; otherwise a writer of our own.

## Decisions

- 2026-12-08 (owner): the initial release is byte-identical; the follow-up script does that and dies with the first new release.
- 2026-12-08 (owner): manifest as CSV (diff-able), kept by hand, made once from the CONTENTS of the originals; its files are the
  expected files. Time stamps in an extra CSV in the repo, read once from the originals, deleted with the follow-up script.
- 2026-12-08 (owner): everything (sa.*, boot, pb.image) comes from the build and `make install`; the floppy boot block very
  probably from `src/cmd/BOOT0/boot0.fd.s` (to be measured).
- 2026-12-08 (owner): not part of checkall for now. Byte identity of RAW first; `.cqm` may lie beside it.
- 2026-12-08 (owner): left-overs of the originals that cannot be rebuilt from a repeating pattern (free blocks that are not
  0xE5 or zero and not free list chain blocks: 635 blocks, 317 KiB) go to a sub directory as one file per block, named
  `IMAGE.BLOCK` (e.g. `w31root1.0123`, block number with four digits). The layout (i-node numbers, block runs, free list,
  super block values, stale i-nodes) and the time stamps go to readable tables beside the follow-up script; all of it is
  deleted with the follow-up script.
- 2026-12-08 (owner): doc1 and doc2 (manuals, `.dr.z`, not in the build; the files should be in `tmp/wega31_books`) are out of
  scope: the increment covers root1..5 and usr1..9 (14 floppies).
- 2026-12-08 (owner): `make floppies` in `src/Makefile` (FLOPPIES=dir; builds boot0.fd and puts it there); the Python writer
  reads the install tree (PREFIX) and that directory. macOS: the install tree lies on the case-sensitive volume.
- 2026-12-08 (owner): files still missing or not yet byte-identical in the tree are expected; the writer lists them.

## Not part of it

- The floppies doc1 and doc2.

## Log
- 2026-12-08: step 1 started: superblock, free list, i-list, block accounting of all 16 images read; findings in Known.
- 2026-12-08: host/floppies/extract_originals.py, manifest.csv and legacy/ made from the 14 originals; `make floppies` (src/Makefile, cmd/BOOT0/Makefile) added.
- 2026-12-08: `host/pack` (host port of pack, corpus with the host candidate) done; the writer `host/floppies/mkfloppies.py`
  (generic: manifest, install tree, `make floppies`, host pack; always builds the 14 images, lists missing files and exits 1,
  warns for files without a time) and the follow-up script `host/floppies/legacy/followup.py` (the layout of the originals from
  the tables) written. With the original files in the tree all 14 images are byte for byte the originals (cmp), the 385
  manuals packed by the host `pack` included. With the install tree of checkall (16 files missing, a few not yet identical:
  acctcom, prs, zmenu, zmprint, vls, vnews, whois, ...) root2, root3, root5, usr5, usr6, usr7 are identical and the others
  differ only in the blocks of those files, the CONTENTS and what follows from them (directory, free list, chain blocks).
- 2026-12-08: the extractor also keeps the stale entries of the two lists of the super block, the zero blocks, the tail of the
  chain blocks and mode and owner of every i-node (the owner on the floppy is not always the owner of the CONTENTS).
- 2026-12-08: CopyQM/TeleDisk: libdsk >= 1.5.22 `dskconv -format ibm720 ... -otype copyqm|tele` writes both (Homebrew has only 1.4.2 without
  dskconv; build from seasip.info). The 14 owner-supplied `.cqm` convert back to the original RAW; the libdsk `.cqm` has the same size and
  differs only in 8 header bytes (creation time, 2 geometry bytes, 1 checksum byte). The owner keeps the `.cqm` as they are; the RAW is what
  must be byte-identical. TeleDisk output is reproducible, no originals. `mkfloppies.py --convert cqm,td0 [--dskconv PATH]` writes them
  beside the RAW images and refuses a dskconv older than 1.5.22.
