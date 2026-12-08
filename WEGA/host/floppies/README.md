# Installation floppies (increment 190)

Builds the WEGA 3.1 installation floppies **root1..root5** and **usr1..usr9** as RAW images (720 KB = 1440 blocks of
512 bytes, 80 cylinders, 2 heads, 9 sectors) from the install tree, without the emulator. doc1 and doc2 (manuals) are not
part of it.

## Quick start

```sh
# 1. the install tree (PREFIX) comes from "make install" / host/tools/checkall.sh -b
# 2. boot block of root1 (boot0.fd) and the host pack
make -C WEGA/src floppies FLOPPIES=/path/to/floppies
make -C WEGA/host/pack

# 3a. generic writer (after the first release)
python3 mkfloppies.py --tree PREFIX --floppies /path/to/floppies --pack ../pack/pack --out OUT --times times.csv

# 3b. first release: byte for byte the original images
python3 legacy/followup.py --tree PREFIX --floppies /path/to/floppies --pack ../pack/pack --out OUT \
        [--compare IMAGES_DIR]
```

On macOS the file system is case-insensitive by default (`etc/INIT` and `etc/init` both exist in the tree): the tree and the
output must be on a case-sensitive volume (`sh host/tools/macvol.sh`). The writer checks the exact case of every name.

## Files

| File | Purpose |
|---|---|
| `manifest.csv` | What lies on which floppy. **Maintained by hand.** Columns: `floppy,dir,mode,uid,gid,major,minor,name,diskname`. |
| `mkfloppies.py` | The generic writer (stays). |
| `check_manifest.py PREFIX` | Lists the manifest files an install tree lacks (exit 1 if any). Also provides `source()` for the writer. |
| `extract_originals.py` | One-time reader of the original images (`tmp/wega31_disks`). Wrote `manifest.csv` and `legacy/`. Never used at build time. |
| `legacy/` | Everything needed for byte identity with the original release. **Deleted together with `followup.py` after the first new release.** |

### manifest.csv

One line per entry. `dir` is the directory below the prefix (root floppies: below `PREFIX`, usr floppies: below
`PREFIX/usr`). `mode` is the CONTENTS notation: type (`-` file, `n` empty file, `d`, `b`, `c`, `l` link to the previous
entry), flag characters `u`, `g`, `t`, then three octal digits. `name` is the name **on the floppy**, `diskname` (optional)
the name on the target disk; the source in the tree is `dir/(diskname or name)`. A name `X.z` on the floppy without such a
file in the tree is made by packing `X` with the host `pack` (the man pages). CONTENTS of every floppy is generated from
this file. A file of the manifest that is missing in the tree, or does not fit, is left out of the image and its CONTENTS;
it is listed at the end and the exit status is 1 (the images are written anyway).

### Image layout (as the originals, `mkfs`-style)

Block 0 boot block (root1: `boot0.fd`, else 0xE5), block 1 super block, blocks 2..58 i-list, root directory from block 59,
then CONTENTS and the files in manifest order. An indirect block follows the first ten data blocks of a file, a double
indirect block the next 128. The free list is built the way `mkfs` does it (highest block first, chain blocks of 50
entries); free blocks are 0xE5.

### Times

`--times CSV` (`floppy,name,atime,mtime,ctime`, name `/` is the root directory; the follow-up uses `legacy/times.csv`).
A name without an entry gets `$SOURCE_DATE_EPOCH` (else the time now) and is a **warning** at the end (exit status stays 0).

## Options of mkfloppies.py

| Option | |
|---|---|
| `--tree PREFIX` | the install tree |
| `--floppies DIR` | directory of `make -C src floppies` (`boot0.fd`) |
| `--pack PACK` | host `pack` (`host/pack/pack`) |
| `--out DIR` | images are written to `DIR/<floppy>.raw` |
| `--times CSV` | see above |
| `--only a,b` | only these floppies |
| `--convert cqm,td0` | also write CopyQM (`.cqm`) and/or TeleDisk (`.td0`) beside the RAW images |
| `--dskconv PATH` | the `dskconv` of libdsk; **1.5.22 or newer** is required (checked, else an error). Homebrew has only 1.4.2 without `dskconv`: build libdsk from seasip.info. |

The conversion is `dskconv -format ibm720 X.raw X.cqm -otype copyqm` (`tele` for TeleDisk). The geometry must be given,
otherwise `dskconv` guesses 180 KB and truncates. CopyQM files differ from the originals only in 8 header bytes (creation
time, two geometry bytes, one checksum byte); they are not byte-identical, only the RAW images are the aim. TeleDisk
output is reproducible.

Exit status 1 and a message at the end for: missing files, a file that does not fit (`does not fit: NAME`), a missing
`boot0.fd`, differing sources for one floppy file, a failed pack or conversion.

## legacy/ (first release only)

`followup.py` runs `mkfloppies.py` with a *plan*: the layout of the original images, so that the result is byte for byte the
originals. `--compare IMAGES_DIR` compares with the originals and names the differing blocks (files that are not yet
byte-identical in the tree, or have another size, have no place in the plan; the blocks then come from the pool).

| Table | Content |
|---|---|
| `inodes.csv` | i-node number, name, data and indirect blocks (runs), mode (octal), uid, gid; deleted i-nodes as hex |
| `dirents.csv` | root directory entries in order (deleted ones: i-node 0) |
| `freelist.csv` | free list: the super block list and the chain blocks, in order |
| `super.csv` | super block values and the stale tails of its two lists |
| `times.csv` | atime, mtime, ctime of every entry |
| `blocks/IMAGE.NNNN` | content of free blocks that are not 0xE5 (left-overs, zero blocks) and chain blocks with a non-zero tail |
| `extra/IMAGE.NAME` | files on a floppy that its CONTENTS does not name (usr6 `nrd`, usr9 `term`, `text`) |

## The start disk (increment 191)

`w31start` is a UDOS disk (80 cylinders x 2 sides x 16 sectors of 256 bytes), built by `mkstart.py` (`--out DIR [--convert cqm,td0]
[--dskconv PATH]`; CopyQM/TeleDisk with the libdsk format `p8000udos` of `libdskrc`). `start.csv` is the manifest (the files in the
order of the directory, descriptor attributes, dates); `start/files/` holds the data of every file 1:1 (the file `WEGA` as
`WEGA.koppel`), `start/system.bin` with `system.csv` the 38 sectors of the UDOS system that belong to no file. A missing file is
listed at the end (exit 1). `legacy/followup_start.py [--compare w31start.cqm]` makes the first release byte-identical with the
original (`legacy/start/`: `layout.csv` the places of the sectors, `sectors/` left-overs, `pad/` bytes behind the data of two
files); `extract_start.py` is the one-time reader of the original. The file system is `host/tools/udosfs.py`. What is to be replaced
by built files, and with which tools: `../increments/191-release-startdisk.md`.

## Known / open

- 16 files are still missing or not yet byte-identical in the tree (as, as2, plz, yacc, ...); the images are complete
  only apart from those.
- The boot of root1 and `sa.install` were not checked here (no MAME on macOS).
