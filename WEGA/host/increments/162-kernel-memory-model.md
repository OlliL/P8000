# 162 Devices in the emulator: one architecture for /dev (kernel memory, swap, disks, terminals, ...)

## Status

active (owner's go 2026-11-28). Done: step 0a (cd4a059a: wega.c split; e9af2fec: the Plexus a.out support removed,
dead for WEGA), step 0 (the measurements below), step 1 (e23715bb: the run directory `Z8K_MACHINE`, run.c),
step 2 (the special files, devfs, the switch bdevsw/cdevsw, the drivers drv_*.c, backend.c; new cases of ls, chmod,
chown; devnm without `device:` lines; the machine's /dev lists in the order of the table, as ttyname finds the console
before its link tty1). Step 3 (2925b67c, 2026-11-29): st_dev from the mounts of the machine (`mount`
lines, WEGA's md2 /, md0 /usr, md3 /tmp, the guest's mounts; ROOT/tmp stats as the guest /tmp: pwd of tar), md with
the partitions of md_sizes (one backend for block and raw name, an empty partition a sparse file of the run, EIO
behind the end), a device of mknod's numbers outside the table goes to its major's driver; new cases of devnm
(below-mounts, mounted; the real output), dcheck (block-and-raw, empty-partition, no-partition), clri (block-device,
no-partition). Step 4 (cd8299e4; checkall of steps 3 and 4 ALL OK 2026-11-29): the memory of the machine (`memory FILE`, `device: memory
FILE`: the crash dump format, host/tools/machimg.py) is the backend of /dev/mem and /dev/kmem (drv_mm.c: the MMU
table, ENXIO byte by byte as mem.c); mkproc.py and mkkmem.py write one machine image (killall, whodo, mandbmgr),
mkdump.py also the swap partition (--swap) and a short segment 3 (--limit3); new cases: ps live-e, live-efl (live
and -k on one machine), live-noswap, live-limit; pstat live-proc, live-limit; df live-plain, live-f, live-t,
live-arg. The MMU rules of /dev/kmem from the U8010 data sheet (tmp/cpu_docs/U8010-MMU.txt, OCR 2026-11-29); kva.c of ps differs at a limit (quirk; 471c6b75, in the next checkall). Step 5 (2026-11-29; checkall pending): every
corpus on `machine:` lines and templates (the fields user:, time:, device:, terminal: and PIDS, CONSOLE_KEEP gone; each
case's machine compared before and after: identical), WEGA's /dev built into the emulator and the backends as device
lines of the machine, the builder host/tools/mkmachine.py with the layouts of mklayout.py (sccvk); ps, pstat, killall,
whodo, df, mandbmgr on descriptions with the outputs of before; new: df free-good, free-count, free-low, free-end,
read-error; pstat inodes, texts, files, ttys, user, all (live and on the dump). Step 6 (2026-11-29): the live process
table in the machine's memory (z8k-emu ktab.c; every machine has its memory now): each guest process an entry and a
user block, the times from the instructions done; a reader sees the description, itself and its ancestors (the
other live processes hidden: their presence depends on the host's timing; to confirm); new: ps live-own,
live-shell, live-beside, the case nomem by a removed /dev/kmem; killall live-run. Step 7 (2026-11-29): adb -k on
the machine (the builder's kind regs: the 40 bytes of registers of a dump); new: adb k-live (the kernel's data and
the proc table through /dev/kmem, $r, $m), k-dump (the registers, kvseek, $c), k-write (-w: a word into the live
machine, read by the next step; into the dump core). Next: the final checkall, then step 8. Planned 2026-11-24 as
"kernel memory for the corpora"; widened 2026-11-28 by the owner to the whole of /dev: one architecture, not a model
per program. How the emulator does devices today does not bind the design: what does not fit is rebuilt.

## Goal

The guest sees one consistent WEGA machine: its /dev as the installation makes it, its devices with the semantics of
the WEGA drivers (`src/uts/dev`, the switch tables of `src/uts/conf/conf.c`), and one kernel state from which
/dev/kmem, /dev/mem, /dev/swap, the crash dumps and the device numbers of the files are all derived. A corpus describes
the machine of a case in readable form (processes, mounts, disks, terminals), not in hand-made binary files. Then the
corpora of the programs that read the kernel or drive a device can be complete.

## Witnesses: the programs waiting for it

Scan of the WEGA root (strings `/dev/kmem`, `/dev/mem`, `/dev/swap`, `/wega`; 2026-11-28) and of the corpora (remarks on
the emulator; 2026-11-28). The notes of increment 161 name only ps; the list below is complete for the strings above.

| Program | Reconstructed | Reads | Corpus today | What is missing |
|---|---|---|---|---|
| bin/df | exact | `_Nmount` in /dev/kmem; `/etc/mnttab`; the block device of each mounted file system (super block, free list) | 7 cases: options and start only | the free counts on real file systems, `bad free count`, `bad free block` (both halves of the test), `read error`, `cannot open`/`cannot stat` of a device, a device that is not a block device |
| bin/ps | exact | `_proc`, `_swplo`, `_Nproc` (kmem); user blocks (mem at p_addr<<8, swap at (p_addr+swplo)<<9); the terminals (a scan of /dev: character devices, st_rdev) | 18 cases: live only "ps: no mem"; the listings through `-k` (a crash dump of `compare/ps/mkdump.py`) | live listings on /dev/kmem, /dev/mem, /dev/swap (a swapped process with its user block); live and `-k` on the same machine |
| bin/pstat | exact | `_inode _Ninode _text _Ntext _proc _Nproc _sio _nsiochan _file _Nfile` (kmem, or a core file through kva.c); `-u ADDR`: a user block in /dev/mem | 5 cases (usage, errors, `-p`, `-ap` on the dump of ps) | `-i`, `-x`, `-t`, `-f`, `-u`, the live kernel |
| bin/adb | exact | `-k`: the kernel through /wega and /dev/kmem, /dev/mem above 64K, or a crash dump with its registers; writes with `-w` | 15 cases, no `-k` | `-k` live and on a dump, `$` commands on kernel data, writes (`-w`); running a process (ptrace) is increment 175 |
| etc/killall | exact (script) | through `/bin/ps -ef` | 9 cases on the images of `host/tools/mkproc.py` | nothing new; it must stay identical when the models change |
| usr/bin/quot | todo | /dev/kmem, /wega | none | its cases when it is reconstructed |
| usr/bin/timex | sys3 | /dev/kmem, /wega | none | its cases when it is reconstructed |
| etc/kdb | todo | /dev/kmem, /wega (reads and writes) | none | its cases when it is reconstructed |

Witnesses for the other parts of the architecture (from the corpora and increment 175):

| Part | Witness | Today |
|---|---|---|
| file systems on devices (st_dev) | devnm (`md2 /` of its man page), df (st_dev of an argument) | the files lie on the host's devices: no st_dev ever names a device of /dev |
| /dev without the host | devnm, every program that scans /dev | without Z8K_DEVTAB the guest sees the host's /dev |
| terminals besides the console (after 175, see Scope) | write (`no-permission`: a terminal without model gives ENXIO), remote (`/dev/tty0`), wall, login, getty | only the console has a model |
| the console as a terminal on stdin | rm ("the emulator has no terminal", written before the console model) | the console model exists; the corpus was not revisited (175) |
| floppies, the 8-bit part | tar, cpio, fsc, fc, copydisk, the ud programs | models exist (image, proc); stay as they are, moved into the architecture |

## Architecture

### Principles

1. **The kernel is the specification.** Every device behaves as its WEGA driver does: the switch tables of
   `conf.c` (majors), the drivers of `src/uts/dev` (minors, errors, ioctls), `src/uts/sys` (open, read, write, lseek,
   stat on special files). Where the emulator cannot measure the real machine, the kernel source decides; a difference
   is a recorded limit, not a silent simplification.
2. **A device is its number, not its name.** A special file is a name for (type, major, minor). Every open of a
   special file, wherever it lies (/dev, a directory of a case after mknod, a mounted file system), goes through the
   switch table by its number. Names, modes and owners belong to the file system, not to the device.
3. **One machine per run.** All processes of a run see the same machine: the same devices, the same kernel state, the
   same terminal settings, the same mounts. State that one process changes (a terminal mode, a write to /dev/kmem, a
   mount) is seen by the next.
4. **One source of truth for the kernel state.** /dev/kmem, /dev/mem, /dev/swap, a crash dump and the device number of a
   file are views of one kernel state; they cannot contradict each other.
5. **Readable descriptions, generated bytes.** A case describes its machine in text; a host tool makes the bytes from
   the kernel's own layouts (measured with the kernel's compiler) and the name list of the kernel the program reads.
6. **Never the host.** No guest path reaches a host device; /dev is always WEGA's.

### Layers

```
 guest system call (open, read, write, lseek, ioctl, stat, mknod, close)
        |
 [1] namespace     special files in the guest file system: /dev of the machine, mknod elsewhere -> (type, major, minor)
        |
 [2] device switch bdevsw / cdevsw as conf.c: major -> driver; nodev majors: ENXIO
        |
 [3] drivers       md, fd, ud, mt, cpu2, rd, mm, sy, sio, lp, usr1..6: open/close/read/write/ioctl, strategy for blocks
        |
 [4] backends      storage, stream, terminal, sink, machine memory
        |
 [5] machine       the kernel state: physical memory, kernel MMU table, kernel tables, mount table, swap area
        |
 [6] run state     shared by all processes of a run: per object a file of the run directory, with locks
```

**[1] Namespace.** A special file is a host file of exactly 32 bytes that carries its device itself (owner 2026-11-28),
one record of fixed width, no padding: `#z8k-emu special file c 006 001` and a newline (the type `b` or `c`, major
and minor in three decimal digits, 0..255). Only a file of exactly 32 bytes with exactly this form is a special file;
any other is a plain file. stat reads a file only when its size is 32 (the size comes with every stat, so plain files
cost nothing), and gives the guest S_IFBLK or S_IFCHR, st_rdev from the record, st_size 0; the mode bits are the host
file's, the owner that of the user model (`owners`), as for every file. open of such a file goes through the switch by
its type and major, never reads the record as data. So link, rename, unlink, chmod, chown, the directory read and
mknod work on special files as on any file, in every directory, without a table beside them that could disagree (a
host i-node used again inherits nothing). The machine's /dev is the directory `devfs` of the run directory, made by
the first process of a run (under a lock on DIR/machine) from the table of the description (devtab.wega and the
model lines): one such file per name, a link per further name (md2 and root); the guest path /dev is mapped to it.

The machine's /dev is a directory of the guest file system made from the installation's table
(`devtab.wega`, the /dev section of the installation floppy): name, type, mode, owner, group, major, minor, links. It is
an ordinary directory for the guest: ls, stat, find, chmod, chown, link, unlink, mknod work on it as on WEGA (mknod for
root only). A special file made by mknod anywhere else is the same device. stat of a special file gives its st_rdev;
st_dev of every file is the device of the file system it lies on (layer 5, mount table).

**[2] Device switch.** Two tables indexed by major, copied from `conf.c`: block md 0, fd 1, mt 3, cpu2 4, rd 5,
usr1..6 10..15; character md 0, fd 1, ud 2, mt 3, cpu2 4, rd 5, mm 6, sy 7, sio 8, lp 9, u1..u6 10..15. A major without
a driver answers ENXIO as nodev. The raw (character) and the block device of a disk are two entries over the same
driver instance and backend.

**[3] Drivers.** One emulator driver per WEGA driver, written from its source:

| Driver | Majors | Minors | Semantics to carry over |
|---|---|---|---|
| md | b0, c0 | partition (devtab: md0 usr, swap 1, md2 root, md3 tmp, md4 z) | partitions of one disk backend: offset and size per minor, EOF and errors at the partition end, block and raw access |
| fd | b1, c1 | drive (minor & 3) and format (the other bits) | geometry per format, `SHOWFD` (the blocks of the format), the drive's disk changing during a case (operator) |
| ud | c2 | 0 | the 8-bit part as a stream to its model program, exclusive open |
| mt | b3, c3 | (from mt.c, step 0) | records and file marks as mt.c has them (not in the installation's /dev: reachable by mknod only) |
| cpu2, usr1..6, u1..u6 | 4, 10..15 | | ENXIO (no hardware) unless a case configures a model |
| rd | b5, c5 | | the RAM disk of the kernel: storage in the machine's physical memory |
| mm | c6 | 0 mem, 1 kmem, 2 null | see "Kernel memory" below |
| sy | c7 | 0 | /dev/tty: the controlling terminal of the process (the error without one from sys.c, step 0) |
| sio | c8 | tty0, console (1), tty2..tty7 | terminals with the line discipline and the termio/sgtty state of `tty.c`; each one a terminal backend (in this increment: the console's state and ioctls; the line discipline in 175, see Scope) |
| lp | c9 | 3, 67 (raw) | output only: a sink the case reads afterwards |

**[4] Backends.** What a driver instance talks to, chosen by the machine description of a case:

- *storage*: a byte array with a size: an image file of the case (read-write or write-protected), sparse, or a part of
  the machine's memory (rd);
- *stream*: an external model program (the 8-bit part today, `models/ud8.py`);
- *terminal*: a scripted terminal (the step's input and output, an operator that types at a text, signals from the
  keyboard: INT, QUIT); several terminals per run, each with its own state;
- *sink*: output collected into a file of the case (lp, a terminal nobody reads);
- *machine memory*: the physical memory of layer 5.

**[5] Machine.** The kernel state as programs can observe it:

- the physical memory (size of the installed RAM; contents sparse) and the kernel's MMU table (segment -> base,
  limit, attributes);
- the kernel's tables at the addresses of the symbols of its name list (`/wega` of the root, or the kernel a case
  names): proc, user blocks, inode, text, file, mount, sio, the counts (`_Nproc`, `_Nmount`, ...), `_swplo`, the clock;
- the mount table of the run: which device each file system of the guest lies on. The default machine mounts as
  WEGA does (the names of its /dev: root md2 on /, usr md0 on /usr, tmp md3 on /tmp); a case may mount more or other
  devices. st_dev of every stat comes from it; mount and umount change it, and the kernel's mount table in memory
  with it. The bytes of a device and the tree of its directory are independent (owner 2026-11-28: probably not
  needed): the tree of /, /usr, /tmp is the host directory as today, a read of /dev/md2 reads the device's backend (a
  case gives an image, else the device is empty); only a mount of an image takes the tree from its bytes (as today);
- the swap area: the partition md1, where a swapped process's image lies at (p_addr + swplo) << 9;
- the processes of the model: entries of the process table that are no guest processes; a signal to one of them is
  recorded (today `Z8K_KILLLOG`).

**The process table shows what WEGA would show** (owner 2026-11-28): the guest processes of the run (the shell of a
step, the program it started, its children: `/bin/cc` and its passes while they run) and the processes of the
description (system processes, other users). For this the emulator keeps the table itself (layer 6): an entry per
guest process at fork and exec (pid, ppid, uid, gid, process group, terminal, state, the command and its arguments,
start time, times), removed at exit or left as a zombie until wait. So that the output is the same on every run and
on both sides of a corpus, the numbers and times must not depend on the host:

- pids: as today (increment 120, `host/z8k-emu/README.md` "Process numbers"): the host pid cut to the range of the
  WEGA kernel, `(hostpid - 1) % 29999 + 1`; for a case whose output shows pids (a live `ps`) the numbers of
  `Z8K_PIDDIR` (the same in every run: the first process 100, a child's number from its parent's number and the
  count of its forks), which the runner gives every step of a corpus with `PIDS = True`. Nothing new; the process
  table takes the number the guest sees;
- times: the clock of the case (`Z8K_TIME`) for the start; user and system time counted by the emulator
  (instructions, system calls), not the host's clock;
- the user block of a guest process (its u_comm, u_ttyd, the arguments at the top of its stack) is made from the
  emulator's state when a reader of /dev/mem asks for it (a view, not a copy kept in step).

**[6] Run state.** Everything that layers 1 to 5 change and that the next process of the run must see is kept in the
run directory (one per corpus step sequence): the machine memory (a file, mapped), the mount table, terminal
settings, open counts of exclusive devices, the owners of files, the recorded signals. Access under file locks.
This replaces the separate variables of today (`Z8K_DEVTAB`, `Z8K_MOUNTS`, `Z8K_CONSOLE_STATE`, `Z8K_OWNERS`,
`Z8K_KILLLOG`) by one: `Z8K_MACHINE=DIR` (the run directory with its machine description).

### Kernel memory: /dev/mem, /dev/kmem, /dev/swap

From `src/uts/dev/mem.c` and `conf/mch.s` (fpbyte, fkbyte, spbyte, skbyte):

| Device | Offset | Read | Write | Error |
|---|---|---|---|---|
| /dev/mem (6/0) | a physical address (24 bits) | the byte of the physical memory | the byte is written | ENXIO behind the installed memory (the bus error caught by `_nofault`) |
| /dev/kmem (6/1) | a kernel address, segmented as the name list gives it (segment << 24 \| offset, e.g. `_proc` 0x0300df58) | the byte at the physical address the kernel's MMU table gives | the same | ENXIO for a segment that is not mapped or an offset behind its limit |
| /dev/null (6/2) | | EOF | taken, nothing kept | |
| /dev/swap (b0/1) | a byte offset in the swap partition | md driver on the disk backend | md driver | md driver (end of the partition) |

- The kernel reads byte by byte (`passc`) and stops at the first fault with ENXIO: a read that crosses into an
  unmapped area fails as a whole (rdwr returns -1 when u_error is set; to be measured on the source of rdwr).
- kmem and mem show the same bytes: a user block in core is at p_addr << 8 in /dev/mem and, where the kernel maps it,
  in /dev/kmem.
- **The machine image** is one file: the format of a WEGA crash dump as kva.c and kpa.c read it (the MMU table in the
  first 1024 bytes, the descriptors at 256; the physical memory from 1024). The same file is the backend of /dev/mem and
  /dev/kmem and the `kcore` argument of `ps -k`, `pstat`, `adb -k`: live and post-mortem views of one machine.
- Writes (adb -w, kdb) change the machine image of the run; the case compares it afterwards like every other file.

### The machine description of a case and its builder

In the case file of `tests.txt` (owner 2026-11-28: everything of a case in one place), lines `machine: KIND ARGS`
(`host/recon/corpusrun.py`, MACHINE: the words and the key of each kind; built in step 5). For example:

```
machine: user 0 0                             # the WEGA user of the steps (user.c)
machine: time 425000000                       # the clock
machine: console keep                         # the minimal terminal; keep: its settings for the whole case
machine: pids                                 # the process numbers the same in every run
machine: mount md3 /tmp                       # a file system mounted at the start (default md2 /, md0 /usr, md3 /tmp)
machine: device z image:z.img                 # a backend for a device of /dev (image:, host:, proc:, console)
machine: drive 0 d0.img                       # a floppy drive (every fd/rfd name of it); ud, eprom: the 8-bit part
machine: kernel /wega                         # the memory of the machine: the kernel's data (the builder, below)
machine: segment 3 base=0x200 limit=0x10      # a descriptor of the kernel's MMU table
machine: set _Nproc 7                         # a value at a symbol (SIZE 1, 2, 4)
machine: proc 30 ppid=1 uid=100 tty=console cmd=-sh state=S start=599990000 args=-sh
machine: proc 50 ppid=1 uid=2 cmd=uucico swapped
machine: inode md2 2 count=3 i_mode=040755 i_nlink=12
machine: file inode=md2:2 flag=1 count=1
machine: text inode=md2:417 x_count=2
machine: tty 1 t_pgrp=30 rawq=3
machine: raw proc:1+0x1fe0 ffff2f6574632f696e697400   # escape hatch: bytes at a symbol, a physical address, a process
machine: dump core                            # the memory also as the crash dump core of the case directory
```

The builder (`host/tools/mkmachine.py`, one tool for all corpora; the runner calls it) makes of the lines of the
memory kinds (kernel, segment, ram, set, raw, proc, inode, file, text, tty, dump) the machine image (crash dump format:
the MMU table, kernel segment 1 at click 0 and 3 at 0x100 by default, the initialized data of /wega's segment 1 at its
place: _Nproc 70, _Ninode 200, _Nmount 20, _swplo 1 as the kernel has them; the tables at the symbol addresses of the
name list, pointers resolved: a file entry to its inode entry, a text to its inode, a user block to its proc entry),
`DIR/mem.img` with the line `memory` of the run directory, the user blocks of swapped processes in the swap partition
(`DIR/disk.md1` at (p_addr + _swplo) << 9) and the dumps. The layouts of the structures come from
`host/tools/kernel_layout.json`, generated by `host/tools/mklayout.py` from the headers of `src/head/sys` with the
kernel's compiler (sccvk under z8k-emu), never written by hand. Values a case leaves out get the defaults written in the
tool. Without a line of the memory kinds the machine has no memory (/dev/kmem, /dev/mem: ENXIO; to confirm by the
owner: step 6 gives every machine a live process table). It replaced `host/tools/mkproc.py`, `mkkmem.py`, `machimg.py`
and `compare/ps/mkdump.py`.

#### Templates (decision 1, built in step 5)

A corpus whose cases share their machine writes it once in `tests.txt` as a block of its own and names it; a case
takes it with the kind `use` and may add lines (an added line of the same kind and key replaces the template's):

```
== machine dump default
-- case
machine: set _Nproc 7
machine: proc 0 flag=3 cmd=swapper
machine: dump core

== swapped
-- case
machine: proc 50 ppid=1 uid=2 cmd=uucico swapped
step: ps -l

== bare
-- case
machine: use none
step: ps -e
```

- `== machine NAME` is no case (`host/recon/casefile.py` keeps its lines and does not run it); with `default` it is the
  template of every case of the file that has no `use` line; `use none`: no template. One `use` per case, no chains.
- The order: the prefix of corpus.py, the template, the case's lines; a later line of the same kind and key replaces an
  earlier one, `drop KIND KEY` removes one. The keys: one per machine for user, time, console, pids, ud, eprom, kernel,
  ram; the device name (device), the drive (drive), the directory (mount), the segment, the symbol (set), the address
  (raw), the pid (proc), DEV NUMBER (inode), the line (tty), the file (dump); file and text: none, always added (their
  slots in the order of the lines).

### What it changes in the corpus runner

The case fields `user:`, `time:`, `device:`, `terminal:`, the corpus attributes `PIDS`, `CONSOLE_KEEP` and the host
lines of mkproc became the machine lines (step 5, no compatibility logic: every corpus converted); corpusrun.py writes
the file machine of the run directory (the emulator's lines; drive, ud, eprom become device lines), calls the builder,
sets `Z8K_MACHINE`. Every case runs on a machine: WEGA's /dev (built into the emulator: `devtab_gen.c` of
`devtab.wega`), the root on md2, the console only with `console`; no case sees the host's /dev.

### Where it lives in the emulator: the source files

Today `host/z8k-emu/wega.c` holds the whole WEGA side in one file (2495 lines, 93 KB on 2026-11-28: loader, path
mapping, mounts, signals, system calls, devices, users, main); the devices alone are about 700 lines of it. The
architecture is not added to it: the emulator is split first, along the layers above and the structure of the
kernel (`src/uts/sys`, `src/uts/dev`, `src/uts/conf/conf.c`), one file per subject:

| File | Content | Kernel counterpart |
|---|---|---|
| `z8k.c`, `epu.c`, `fpe_gen.c` | the CPU, the EPU, the floating point (unchanged) | |
| `main.c` | arguments, environment, the start of a guest program | |
| `sout.c` | loading s.out (the formats E7xx, E6xx), exec | sys1.c exec |
| `sys.c` | the system call entry: the table of calls (number -> function), argument fetch, sc_ok/sc_err | trap.c, sysent.c |
| `proc.c` | fork, exit, wait, the process numbers (cut host pid, Z8K_PIDDIR), the live process table (step 6) | sys1.c, slp.c |
| `sig.c` | signals, alarm, pause, kill (also to the processes of the description) | sig.c |
| `fs.c` | path mapping (ROOT, the layer, the guest /tmp), directories as WEGA images, stat (st_dev from the mount table) | fio.c, nami.c, sys2.c, sys3.c |
| `mount.c` | mount, umount, the mount table of the run | sys3.c smount |
| `user.c` | uid and gid, permissions, owners | fio.c access, sys4.c |
| `dev.c` | layer 1 and 2: the namespace of special files, the switch tables, open/close/read/write/ioctl of a special file by (type, major, minor) | conf.c, bio.c, chardev.c, blockdev.c |
| `devsw.c` | the switch tables themselves, as conf.c (one line per major) | conf.c |
| `drv_md.c`, `drv_fd.c`, `drv_ud.c`, `drv_mm.c`, `drv_sio.c` | one driver each (layer 3); later ones after 175 (`drv_lp.c`, `drv_mt.c`, ...) | md.c, fd.c, ud.c, mem.c, siok.c and tty.c |
| `backend.c` | layer 4: storage (image files, sparse), stream (model programs), terminal, sink | |
| `machine.c` | layer 5: the kernel state, the machine image (crash dump format), the kernel MMU table and the translation of kernel addresses | (the kernel's memory) |
| `run.c` | layer 6: the run directory (`Z8K_MACHINE`), its files, locks, mapping | |
| `wega.h` | what the files share: the guest state, argument access, the error numbers | param.h, user.h |
| `host.c`, `host.h` | the differences of the hosts (Linux, macOS) in one place | |
| `dev.h` | the driver interface | conf.h |

The driver interface (`dev.h`), as the kernel's: per driver `open(dev, flag)`, `close(dev, flag)`, `read(dev, uio)`,
`write(dev, uio)`, `ioctl(dev, cmd, arg, flag)` for a character device and `strategy(dev, blkno, buf, count, rw)` for a
block device; `uio` carries the offset, the count and the guest buffer as u.u_offset, u.u_count, u.u_base do. A driver
reaches its backend and the machine only through `backend.c` and `machine.c`; it never sees host paths.

**Linux and macOS** (owner 2026-11-28): every file compiles on both; only macOS cannot be run here, so it is kept
by rules, not by tests: POSIX and C99 only, no Linux-only interface without an `#ifdef __APPLE__` branch beside it
(what wega.c does today: the stat time names, SIGEMT and no real-time signals, F_GETPATH instead of /proc/self/fd,
the shutdown wakeup of the stream models); the host differences stay in one file (`host.c`, `host.h`: stat, paths
of open files, signals, mapping, locks) so that no other file needs an `#ifdef`; mmap with MAP_SHARED and fcntl locks
(both on macOS) for the run state, no Linux-only flag (MAP_POPULATE, O_TMPFILE, memfd_create, /proc); `-Wall` with no
warning on gcc and clang (clang is the macOS compiler; clang 18 is installed on the Linux machine since 2026-11-28: `make CC=clang
CFLAGS="-O2 -Wall"`, 0 warnings on the emulator of that day; it checks clang's warnings, not the macOS headers:
those by the rules above and the owner's macOS build).

The host tools (`host/tools/mkmachine.py`, the layout table) and the runner (`host/recon/corpusrun.py`,
`casefile.py`: the `machine:` lines and templates) stay Python, outside the emulator.

## Measurements of step 0 (2026-11-28)

The originals under today's emulator with the image models of today (`device: kmem image:km.img`, mem, swap, md2,
the images of `host/tools/mkproc.py` and `wegafs.py format`), the system calls traced (`Z8K_SC_TRACE`):

| Program | What it does (in order) | Runs today |
|---|---|---|
| df | nlist of /wega (open, the header 0x18, the symbols in reads of 0x578); open /dev/kmem, lseek 0x01000032 (`_Nmount`), read 2; open /etc/mnttab, read `_Nmount` * 70 bytes (struct mnttab: mt_dev[32], mt_filsys[32], mt_ro_flg, mt_time); per entry open /dev/NAME, stat (a block device?), sync, lseek 512, read 442 (struct filsys), then the free list: lseek block * 512, read 202 (struct fblk) per block | yes: `(/dev/md2): 381 blocks 126 i-nodes` on a formatted image |
| ps -ef | nlist; open /dev/kmem, /dev/mem; lseek 0x01000034 read 2 (`_Nproc`), 0x010005c0 read 4 (`_swplo`), 0x0300df58 (`_proc`); a scan of /dev (getdev: each entry stat, the character devices); per proc entry read 36; for a process in core lseek p_addr << 8 in /dev/mem, read 0x572 (struct user), the arguments from the last 512-byte block of its image | yes (as killall uses it) |
| pstat -p | nlist (10 symbols); /dev/kmem: `_Nproc`, `_proc` | yes: the two processes of the image |
| pstat -i, -x, -f, -t | the same, then `_Ninode`/`_Ntext`/`_Nfile`/`_nsiochan` | stops: "cannot determine size of inode table" (and text, file): the counts are 0 in the image; only data missing |
| adb -k /wega | nlist; opens /dev/kmem and /dev/mem for reading and writing (mode 2); `_Nproc/d`, `_proc/8x` read through kmem | yes: values of the image |
| adb -k /wega FILE | the second argument is a crash dump: reads 40 bytes of registers first, the kernel addresses through the dump's MMU table | not measured further |

The symbols of /wega (nm of the shipped kernel): segment 1: `_Nfile` 0x0100002e, `_Ninode` 0x01000030, `_Nmount`
0x01000032, `_Nproc` 0x01000034, `_Ntext` 0x01000036, `_swplo` 0x010005c0, `_nsiochan` 0x01001e60, `_inode`
0x01002326, `_mount` 0x01006336, `_coremap` 0x01006470, `_swapmap` 0x01006538, `_callout` 0x0100662a, `_sio`
0x0100688a; segment 3: `_file` 0x0300d882, `_proc` 0x0300df58, `_text` 0x0300e930, `_time` 0x0300fe2e, `_lbolt`
0x0300fe28, `_maxmem` 0x0300fe40, `_sysinfo` 0x0300fece; segment 0x3e: `_u` 0x3e00f600 (absolute). The counts (`_N...`)
are initialized data of /wega: the builder can take their values (and all initialized data of the kernel) from the
data segment of the name list's file, a quiet system's defaults without inventing them.

What this means for the plan: the readers run today on images; what they lack is data (the builder, step 5) and
cases. What the architecture adds beyond that: one consistent machine (kmem, mem, swap, a dump, st_dev from one
state), the kernel's errors (ENXIO), writes, /dev never the host's, the live process table, the templates.

## Steps

Each step ends with checkall ALL OK (owner 2026-11-28: after every step) and a build without warnings (gcc and clang).
Exception: steps 3 and 4 share one checkall at the end of step 4 (owner 2026-11-28; a cold checkall takes long, the two
steps touch different drivers and backends, a failing corpus names its step); while working on them, the corpora of
their witnesses alone (`host/tools/corpus.sh PROG`) and the emulator tests (`host/z8k-emu/tests/run.sh`) after each
part. Steps 3 and 4 are still committed separately.
A step that changes the emulator keeps every existing corpus identical (the regression). The new cases of the corpora
are written in the step that makes them possible, not before and not collected at the end: steps 0, 0a and 1 change
no corpus (regression only), from step 2 on each step adds its cases (listed with the step), so the corpora grow
with the steps.

0a. **Split the emulator (no new behaviour).** wega.c into the files of the table above (done 2026-11-28; the driver
   interface comes with step 2; the `__APPLE__` branches still in dev.c, fs.c and sys.c move to host.c when those
   parts are rebuilt in steps 1 to 3; proc.c reads /proc for the other emulators of a session, without it on macOS
   it finds none). Test: `host/z8k-emu/selftest.sh` and checkall identical (every corpus).
0. **Measure (no code).** For every witness of the first table: the system calls on the original (`Z8K_SC_TRACE`, with
   today's image models): which symbols, offsets, sizes, in which order; what each one does on ENXIO or a short
   read. The struct layouts (proc, user, inode, text, file, mount, sio/tty) with sccvk from the headers. The partition
   table of md (offsets and sizes of md0..md4) from md.c. Result: tables in this file. Test: none.
1. **Run state and machine description.** The run directory, `Z8K_MACHINE`, the description with only what exists
   today (devices with models, console, mounts, owners); corpusrun.py writes it; the old variables go. Test: all
   corpora identical (regression only).
2. **Namespace and device switch.** /dev as a directory of the machine (stat, ls, chmod, chown, link, unlink, mknod),
   dispatch by (type, major, minor) for every special file, nodev majors ENXIO, the default machine for every case.
   The existing models become drivers or backends without change of behaviour. Test: regression; new cases: mknod of a
   device in a case directory and its use (mknod corpus), chmod/chown of a /dev entry; devnm cases with `device:`
   lines dropped.
3. **Storage drivers and the mount table.** md with partitions (and swap), fd on storage backends; st_dev from the
   mount table (root md2), mount and umount updating it. Test: devnm with its real output (`md2 /`, a mounted image),
   clri and dcheck on md partitions; fsck, icheck, ncheck, mount, umount where they wait. (df does not use st_dev: it
   compares its arguments with the names of /etc/mnttab, src/cmd/df.c; its cases need /dev/kmem, step 4.)
4. **Machine memory and mm.** The machine image (crash dump format) as backend of mem and kmem with the ENXIO rules,
   null, writes. ps and killall moved from the three images to one machine image. Test: ps and killall identical;
   new: ps live listings on the same machine as its `-k` cases, a kernel address behind a limit (the message of ps
   and pstat), df on its `_Nmount` from the machine.
5. **The builder.** mkmachine.py with the generated layout table; mkproc.py and mkdump.py replaced by descriptions.
   Test: ps and killall identical with descriptions; new: df on mounted file systems with free lists (good, `bad free
   count`, `bad free block` below `s_isize` and at `s_fsize`, `read error`), pstat `-i -x -p -ap -t -f -u` live and on
   a dump.
6. **The live process table.** The table kept by the emulator (fork, exec, exit, wait) with the pids the guest sees
   today, the times of the emulator, the user blocks as views; the processes of the description beside them. Test:
   every corpus identical; new: ps without a description lists the step's
   own processes (`ps -ef` in a shell step: sh and ps), killall on a machine with guest processes.
7. **adb -k.** Live kernel and crash dump with registers, `$` commands on kernel data, `-w` writes into the machine
   image. Test: the adb corpus gets its `-k` part.
8. **Done.** Two documents of the emulator, both of the current state only (the history stays in the increments, as
   OLDCC.md and OLDCC_LOG.md; owner 2026-11-29):
   - `host/z8k-emu/README.md`: the user's guide (the call, the options, the machine description, examples);
   - `host/z8k-emu/ARCHITECTURE.md`: the architecture in a lean arc42 frame: goals, constraints and strategy on one
     page (an oracle: byte identity with WEGA, deterministic, POSIX/C99, macOS); context (corpusrun, checkall, the WEGA
     tree, the model programs, the host); building blocks (the layers and their files, each with its kernel source);
     runtime (the open of a special file through the switch, a fork with the lock alive, a corpus case from tests.txt
     to the comparison); crosscutting concepts (determinism: pids, clock, the order of /dev, no host device; the path
     mapping: ROOT, the layer, the guest /tmp; the user model; signals; portability); decisions (one record each:
     reason, alternatives, consequences: special files of one 32-byte record, the run directory, no compatibility
     logic for old syntax, the line discipline in 175, ...); risks and debt (what is missing, with 175); a glossary
     (machine, run directory, model, backend, devfs, layer, template). Deployment and quality scenarios short or left
     out; pictures as text (ASCII).
   175 updated; every witness corpus complete or with a recorded reason.

## Scope: which devices belong here (owner 2026-11-28)

This increment builds the architecture (layers 1 to 6) and in it the devices the emulator supports today (md through
image models, fd, ud, the console, null) and the kernel memory (mem, kmem, swap). Devices that are new to the
emulator come after increment 175, built in this architecture: further terminals (sio tty0, tty2..tty7 with their
own backends, sy /dev/tty), lp, mt, rd, cpu2 and usr1..6 as models. Their witnesses (write, wall, remote, login,
getty, rm on a terminal; tar, cpio, dump, restor on a tape) wait there.
The line discipline of tty.c (echo, erase and kill, canonical input, RAW and CBREAK, the output modes) and the terminal
backend with a typist belong to increment 175 (owner 2026-11-29), built there in this architecture (the sio driver,
the terminal backend): in this increment the console keeps its settings and answers the tty ioctls, the bytes are the
step's input and output (175, "The line discipline of the console": the witnesses).

## Decisions and open points

Owner 2026-11-29 (steps 5 to 7 in one go):
- Every corpus moves to the `machine:` lines and templates; the old fields (user:, time:, device:, terminal:) and
  their parsing go, no compatibility logic. A clean, less complex solution; refactoring is welcome.
- Steps 5, 6, 7 committed one by one without checkall between; a checkall after step 5 (every corpus changed), the
  final one after step 7, then step 8. Each checkall watched (the time of every corpus against the last run; a hang
  found by ps and wchan; stopped only by its task or a pid, never pkill -f).
- Step 6: the live process table shows the guest processes of the run (the pids as today) and the processes of the
  model; the times from the emulator (counted instructions, not the host clock).
- Step 7: adb -k live and on a dump, the $ commands on kernel data, writes with -w into the machine image; running a
  process (ptrace) stays in 175.
- A decision that is the owner's: the conservative choice, noted here as "to confirm".
- To confirm (steps 5, 6): the kinds of the description as built (`console [keep]`, `device NAME BACKEND`, `drive N`,
  `segment`, `ram`, `dump`, `tty`; `inode DEV NUMBER`, file and text entries in the order of their lines); every
  machine has its memory (the kernel's data of /wega: _Nproc 70, _Nmount 20 ...) and the live process table; a reader
  of the table does not see the live processes that run beside it (only itself and its ancestors), so that a corpus
  does not depend on the host's timing; the first process of a step has ppid 1; the speed of the time is 500000
  instructions a second.

1. Machine description: in `tests.txt`, lines `machine:` of the case (owner 2026-11-28). Templates only if the lines
   repeat too much: measured 2026-11-28, the corpora with devices repeat one to three lines in nearly every case
   (pburn: `device: ud` in 32 of 32 cases, `device: eprom ...` in 21; putud: `ud` 21 of 21, `drive0` 19; getud: 17,
   16; copydisk: 10; ps: the dump in 12 of 18). Proposal, open: a named block in `tests.txt` (see "Templates" under the machine description)
   and a case line `machine: use NAME` (owner 2026-11-28: a keyword, not a bare name).
2. The process table: what WEGA would show, the guest processes and those of the description (owner 2026-11-28);
   the pids as today (the cut host pid, `Z8K_PIDDIR` where the output shows them).
3. /tmp, /usr and / are mounted file systems of the default machine like any other; the bytes of their devices need
   not show their trees (owner 2026-11-28).
4. New devices after 175, see Scope (owner 2026-11-28).

## Done when

- The architecture of this file is built; `host/z8k-emu/README.md` describes it.
- The corpora of df, ps, pstat, adb, devnm have the cases listed above and pass against the originals in checkall; ps
  and killall run on machine descriptions.
- quot, timex, kdb: their cases follow with their reconstruction (noted in 160).
