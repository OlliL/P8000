# z8k-emu

A user-mode Z8001/Z8002 emulator that runs the **original WEGA executables**
(cc, scc, cas, ld, sld, ar, ...) unmodified on Linux. WEGA system calls are
mapped onto Linux system calls. It is the reference ("oracle") for the tool
chain reconstruction: run the original tool, run the rebuilt tool, compare the
output byte for byte.

Only user mode is emulated: no MMU, no interrupts, no privileged or I/O
instructions.

## Build

    make            # builds ./z8k-emu (plain C, needs only cc and make)
    make clean

`make all` in the parent directory (`WEGA/host`) builds it as well.

## Prerequisites (not in git)

The emulator needs the original WEGA file tree (bin/, lib/, usr/include/, ...),
e.g. the extracted disk image. Original binaries are copyrighted and are not
part of this repository; see `../KNOWLEDGE.md`, section "Inputs".

## Usage

    z8k-emu [-r ROOT] [-t|-T] [-v] [-e NAME=VALUE] [-0 ARGV0] PROGRAM [ARG...]

| option | meaning |
|---|---|
| `-r ROOT` | WEGA tree. Absolute guest paths (`/bin/ar`, `/lib/cpp`, `/usr/include/...`) are looked up below `ROOT`. `/dev/*` is passed to the host. `ROOT/tmp` is created and serves as guest `/tmp`. |
| `-t` | trace every instruction (address, opcode word, r0-r7, SP, flags) on stderr |
| `-T` | like `-t`, and also every instruction of the floating point emulator (`fpe.s` line, r0-r15, flags) |
| `-v` | report lazily allocated memory segments |
| `Z8K_TMPDIR=DIR` (host environment) | the guest `/tmp` is DIR instead of `ROOT/tmp` (checkall gives each run its own, so that parallel runs do not share it) |
| `Z8K_ROOTLOG=FILE` (host environment) | every guest path looked up below ROOT (not `/tmp`, `/dev`) is appended to FILE, one per line (a relative FILE is taken from the starting directory; opened per line, so the guest never sees its descriptor): the files of the tree a run depends on, measured by the corpus runner |
| `Z8K_MACHINE=DIR` (host environment) | the machine of the run (increment 162, `run.c`): the directory that every process of a run shares. `DIR/machine` describes it, one line each: `user UID GID` (the user model, see "Users"), `time SECONDS` (the system call `time` returns it: reproducible `$D$` of `chkout`; the guest zone is EST), `console` (the minimal terminal), `console keep` (its settings in `DIR/console`), `pids` (the process numbers in `DIR/pids`), `mount DEV DIR` (a file system mounted when the machine starts: the device of the files below DIR; without one WEGA's md2 /, md0 /usr, md3 /tmp), `memory FILE` (the memory of the machine: /dev/mem, /dev/kmem), `device NAME BACKEND [excl] [console]` (the backend of a device of /dev, see "Devices"). The /dev of every machine is WEGA's. The other files are the state of the run: `devfs` the guest /dev, `mounts` the mounted file systems, `owners` the owners of the files, `kill.log` the signals to the model's processes, `alive` the processes of the run (each holds a shared lock on it and has written its host pid there; a fork inherits the lock: the runner takes the exclusive lock and so waits for what a program left running in the background). Without it: the host's clock and /dev, no user model, no console. |
| `device` lines of the machine | the backends of the guest's devices (increment 162, see "Devices"): `device NAME BACKEND [excl] [console]`, BACKEND `image:FILE` (relative to the run directory), `host:PATH`, `proc:CMD`, `console`. The /dev itself is the table `devtab.wega` (WEGA's /dev from the installation: names, types, modes, owners, majors, minors), built in (`devtab_gen.c`, `make devtab`). Without a machine the guest sees the host's /dev (outside the corpora: builds, the emulator's tests). |
| `console` of the machine | the minimal terminal: fds 0, 1, 2 are `/dev/console`, and /dev/console and /dev/tty are the console: `isatty`, `ttyname` and the tty ioctls (TIOCGETP/SETP/SETN, TIOCGETC/SETC, TCGETA/TCSETA...) work and keep their settings; the bytes are still the step's stdin and output. A descriptor 0, 1, 2 that the guest closes or replaces is no console any more (csh does that); a dup of it is the console. Default settings are the model's (B9600, erase #, kill @, ECHO |
| `console keep` of the machine | the settings of the console (sgtty, tchars, termio) are kept in the file console of the machine, read before every get ioctl and written after every set: every process of the run (a fork is a host fork) and every later run with the same FILE sees them (corpusrun.py: `machine: console keep`). Without it the settings belong to one process. |
| `-e NAME=VALUE` | add a variable to the guest environment (default: `PATH=/bin:/usr/bin`, `HOME=/`) |
| `-0 ARGV0` | the guest gets ARGV0 as `argv[0]` instead of the path of the program (as a shell gives the name typed; mv, cp, ln choose their work by it) |

`PROGRAM` is a guest path (looked up below `ROOT`) or, without `-r`, a host
path. Relative paths in the guest refer to the current host directory. The
exit status of the guest is the exit status of `z8k-emu`; 126 means the
program could not be loaded, 255 an emulation error (illegal or unimplemented
instruction, with a register dump).

Supported formats: non-segmented `E707` (combined I&D) and `E711` (separate
I&D), segmented `E607` and `E611`. Child processes started by the guest
(`fork`/`exec`, as `cc` does for its passes) run inside the emulator as well.

## Examples

Set the tree once:

    R=/path/to/wega-root
    EMU=./z8k-emu

List and inspect:

    $EMU -r $R /bin/ar t /lib/libc.a
    $EMU -r $R /bin/size /bin/ar

Compile with the original compiler (the C file is in the current directory,
the output lands there too):

    $EMU -r $R /bin/cc  -O -c foo.c        # Z8002, non-segmented
    $EMU -r $R /bin/scc -O -c foo.c        # Z8001, segmented
    $EMU -r $R /bin/cc  -S foo.c           # assembler output foo.s
    $EMU -r $R /bin/cc  -O -o foo foo.c    # compile and link
    $EMU -r $R ./foo                       # run the result

Trace a program:

    $EMU -t -r $R ./foo 2>trace.txt

Disassemble the objects and executables with `../tools/sdis.py` (objects) or
`../tools/z8k.py` (decoder library).

## Self test

`selftest.sh` rebuilds original objects with the original compilers and
compares them byte for byte with the objects shipped on the disk image:

    ./selftest.sh WEGA_ROOT UTS_DIR KERNEL_OBJ_DIR
    # or from WEGA/host:
    make check-oracle WEGA=... UTS=... KOBJ=...

`UTS_DIR` is the extracted kernel source tree (`dev/`, `conf/`, `h/`),
`KERNEL_OBJ_DIR` the directory with the kernel LIB2 members.

## Floating point (EPU)

The P8000 has no EPU (Z8070): an EPU instruction (opcodes 0E, 0F, 4E, 4F, 8E,
8F) traps, and the kernel runs its floating point emulator
`src/uts/conf/fpe.s` (`_fpepu`, called from `uniminstr` in `trap.c`). The
emulator does the same with a C port of that file:

- `fpe2c.py` translates `fpe.s` one instruction per C statement into
  `fpe_gen.c` (checked in; `make fpe` regenerates it, needs python3).
- `epu.c` runs it on a second CPU context (the kernel: own registers, one
  64K data segment with `struct state`, `u.u_fpstate` and the kernel stack),
  with the same instruction semantics as the CPU core (`z8k_int.h`). Calls
  push a return number, so the stack tricks of `fpe.s` work unchanged.
  `gettext`, `getmem` and `putmem` (in `mch.s`, not in `fpe.s`) are
  implemented in C; counts are in words, as in `mch.s`.
- The EPU state (`u.u_fpstate`: 8 registers of 80 bits, control registers)
  lives in `Z8K.fps`; exec sets all registers to 1.0 like `setregs()`.
- A trap enabled exception (SIGFPE) goes to the program's handler when it has
  one (the PC then is the next instruction: a guess); otherwise it, and a bad
  operand address (SIGSEG), stop the emulator with a message, like the default
  action of the signal.

Results are those of `fpe.s`, not of IEEE hardware. Checked with random
operands against exact arithmetic: add, sub, div and sqrt are correctly
rounded to 64 bits. `fmul` is not always: when the product of the mantissas
is below 2, `mulno` shifts bit 55 instead of bit 63 into the result and keeps
the unshifted guard byte, so the last bit of the 64 bit result can be off
(about 1 in 5 products; after rounding to double about 1 in 20000).
Defaults (control registers 0): round to nearest, projective infinity (so
inf+inf and sqrt(inf) are invalid and give NaN), no traps.

## System calls

`sc #n` uses the numbers of `sys/sysent.c`. Arguments are read from r0, r1, ...
(16-bit value: one register, 32-bit value: two, pointer: one or two in
segmented mode); results are returned in r4 (r5), carry set and errno in r4 on
error. Implemented: exit, fork, read, write, open (with the kernel's FCREAT 0400, FTRUNC 01000, FEXCL 02000 and the mode as third argument, `sys2.c copen`: dosformat opens its image so; test `tests/openflags.c`), close, wait, creat, link,
unlink, exec, exece, chdir, time, mknod (directories via host `mkdir`),
chmod, chown (no-op), break, ssgbrk, stat,
fstat, fcntl, lseek, getpid, getuid/getgid, alarm, pause, utime, access, nice
(no-op), sync, kill, dup/dup2, pipe, times, signal (handlers run: see Signals),
ioctl (always ENOTTY), umask, utssys (uname only: the utsname of the WEGA kernel, P8000 WEGA 3.2 " 3.1 4/5"; ustat
EINVAL). Process ids: the guest sees `(hostpid - 1) % 29999 + 1` (the range of the WEGA kernel, newproc: 1..29999; /bin/kill takes none above 32000)
(never 0 or negative: a cut host pid of 0 made the parent of a fork take itself for the child) in getpid, fork, wait;
kill maps such a pid back to the host process (itself, a child, the parent, another z8k-emu of the session). Anything else prints
`unimplemented system call N` and fails with EINVAL.
Directory reads are translated to WEGA's fixed-size `struct direct` records,
and directory `lseek` positions are logical byte offsets in those records;
unlinking a directory uses the host `rmdir` (the unlink of DIR/. and DIR/.. is taken as done; the log file of
`Z8K_ROOTLOG` is left out of a directory read); a link to a directory (mv dir1 dir2, as root on WEGA) renames it and
takes the unlink of the old name that follows as done. The guest /tmp of `Z8K_TMPDIR` is a mount: `..` of it (and
of /) is ROOT, and ROOT lists `tmp` with its inode, so that pwd (and tar, which runs it) finds /tmp/NAME for a working
directory below it (without `Z8K_TMPDIR` pwd walks the host tree and prints a wrong path). Details: `../KNOWLEDGE.md`,
section "Oracle: z8k-emu".

## The layer over ROOT

With `Z8K_OVERLAY=DIR` an absolute guest path that exists in DIR is taken from there, and a new name whose directory
exists in DIR is made there (not in ROOT). The corpus runner gives every case such a layer: a program at its place in
the tree (a candidate of `INSTALLED`), what a case writes there (`/etc/mnttab` of mount). A directory of the guest that is in both lists the names of both (the layer's first). A `/tmp` in the layer is the whole guest /tmp (also with Z8K_TMPDIR): the tree's /tmp does not show through.

## Mounted file systems

With the file `mounts` of the machine (the table, shared by the processes of a run) mount and umount (sc 21, 22) follow the kernel
(`src/uts/sys/sys3.c` smount, sumount, getmdev: ENOTBLK for a device that is not a block device, ENXIO without a
model, EBUSY for a device or directory mounted already, EINVAL for umount of a device not mounted; no check for the
super-user in this kernel: /etc/mount is set-user-id root). The block device must have an `image:` backend with a WEGA
file system: mount unpacks it (`host/tools/wegafs.py extract`, `Z8K_WEGAFS` its path) into mounts.ENTRY of the machine, and the guest
paths below the directory are those below it; with a user model the owners come from the file system. Read only: what is
written there is lost at umount, the image does not change. Not modelled: ".." above the mounted directory.

## Devices (increment 162)

The kernel's structure (`src/uts/conf/conf.c`, `src/uts/dev`), in the files of the emulator (`dev.h`):

- A special file is a host file of exactly 32 bytes, one record `#z8k-emu special file c 006 001` and a newline (type
  `b` or `c`, major and minor in three digits). Any other file is a plain file. stat gives the guest S_IFBLK or
  S_IFCHR, st_rdev from the record, size 0, the mode bits of the host file, the owner of the owners of the machine;
  open goes through the switch, never to the record. So mknod makes one in any directory (the super-user only with
  the user model), and link, rename, unlink, chmod, chown and the directory read are those of every file (`dev.c`).
- The machine's /dev is the directory `devfs` of the run directory: the first process of a run makes it from the
  table of WEGA's /dev (`devtab.wega`, built in; one special file per name, a link per further name, the modes and owners of the table, the times 0),
  under a lock on the description; the guest path `/dev` is mapped to it, listed in the order of the table (ttyname
  finds `console` before its link `tty1`); `/` lists `dev` with its inode, and its `..` is `/`.
- st_dev of every file is the device of the file system it lies on (`mount.c` mnt_dev): the mounts of the machine
  (WEGA's: md2 on /, md0 on /usr, md3 on /tmp; `mount DEV DIR` lines of the description), then what the guest has
  mounted; the longest mounted directory that holds the file wins. /dev and the files outside ROOT (the case's
  directory) are on the root device. The tree of a mounted directory is the host's, not the bytes of its device.
- The switch (`devsw.c`): bdevsw and cdevsw by major as conf.c. Drivers: md (0), fd (1, SHOWFD), ud (2), mm (6), sy
  (7), sio (8: the console, its tty ioctls), lp (9) (`drv_*.c`); the majors of conf.c the emulator has no driver for
  (mt, cpu2, rd, usr1..6) give ENXIO, as a nodev major. A special file whose numbers are no device of the table (mknod)
  goes to the driver of its major as well, a device without a backend.
- The drivers open the backend of their device (`backend.c`: the `device` lines of the machine); a device without
  one gives ENXIO, except null, the console and /dev/tty with `console`, and the disks (below); reads and writes go to the host fd the open gave, or to
  the driver's `rw`.
- md (`drv_md.c`): the partition by the minor, its size from md_sizes (`src/uts/conf/wpar.c`: md0 13000, md1 3000, md2
  7000, md3 4000, md4 60732 blocks, md5..md9 0); block and raw name of a partition are one (the backend of either); a
  partition without a backend is the sparse file `disk.mdN` of the run directory; an image smaller than its partition
  reads zeros behind its end; a request with a block behind the end of the partition fails as a whole with EIO (mdstrat).
- mm (`drv_mm.c`): with the memory of the machine (`memory FILE` of the description, `machine: memory FILE` of a case) /dev/mem
  and /dev/kmem read and write FILE, in the format of a crash dump (the kernel's MMU table in the first 1024 bytes, the
  descriptors at 256; the physical memory from 1024; `host/tools/mkmachine.py` writes it). mem: a physical address; kmem: a
  kernel address `segment << 24 | offset` through the descriptor of its segment (the rules of the MMU: U8010 data
  sheet; CPUI, EXC, RD, DIRW, the limit). Byte by byte as mem.c: the first byte that cannot be reached (a segment not mapped or behind its limit, an
  address behind the image) ends the call with ENXIO. The same file is the `-k` dump of ps and pstat. Without it mem
  and kmem are their backends (an image as it is); null is always there (EOF, writes taken: the host's /dev/null).

## Floppies

A floppy device of the guest /dev (major 1: fd, rfd) is the image file of its drive (a `device` line with `image:`; the
corpus runner makes it a symbolic link to the disk in the drive, which the operator changes). ioctl SHOWFD
(('f'<<8)|0) gives the blocks of 512 bytes of the format in the minor (src/uts/dev/fd.c fdblocks: 500, 640, 320, 800,
1280, 1440, 1600, 720, 360, 720 for the formats 1 ... 10), another ioctl or format 0 EINVAL (tar: the size of a disk).

## Signals

The model of the kernel (`src/uts/sys/sig.c` psig, `sys4.c` ssig, `machdep.c` sendsig and sysiret), in `sig.c`:

- `signal(sig, f)` (sc 48; segmented: `f` is a long, segment word and offset) stores the handler; 0 is the default, an
  odd value ignore; what was pending of that signal is dropped. The host disposition follows: default and ignore are
  the host's own (the emulator dies by the signal), a handler is a host handler that only marks the signal pending.
- Between two instructions the lowest pending signal is delivered: the PC segment word, the PC and the FCW go on the
  guest stack (stack - 6), the PC is the handler; the handler goes back to the default first (not for ILL, TRAP). The
  libc stub (`signal.s`) saves the registers, calls the function and returns by sc 0 (sysiret: PC and the flags back).
  A system call interrupted by a caught signal (read of a pipe or terminal, pause, wait) ends with EINTR, then the
  handler runs (`trap.c`). The high byte of the FCW on the stack is a guess (no program reads it).
- The numbers of WEGA (System III) are not the host's: kill, the wait status and the host dispositions map them
  (EMT, which the host lacks, is a real-time signal). fork: nothing pending in the child; exec: caught signals go back to
  the default, ignored ones stay (also what the emulator inherits as ignored is ignored for the guest).
- At the start the emulator clears the host signal mask (WEGA has none) and sets the core limit to 1: no host core
  dump (also not by a piped `core_pattern`). The kernel's `core()` (a file `core`, status | 0200) is not modelled.
- Device models (`proc:`) run in a session of their own: a signal to the process group of a step does not reach them.
- Test: `tests/signal.c` (built with cc and scc, compared with `tests/signal.out`; `tests/run.sh`, run by checkall).

## Users

With `user UID GID` in the machine (`Z8K_MACHINE`) the guest runs as that WEGA user (0: root) whatever the host user
is; without it the guest sees the host's ids and the host decides (as before). The model (`user.c` um_*), from the
kernel (`src/uts/sys/fio.c` access, owner, suser; `sys4.c` getuid, setuid, getgid, setgid, chmod, chown, utime,
saccess; a new name needs write permission on its directory; mknod and the unlink or link of a directory only for the
super-user):

- The owners: a table host (device, inode) -> uid, gid in the file `owners` of the machine (appended to by every process of the run);
  creat and mknod enter the effective ids, chown the new ones. A file without an entry belongs to root (0, 0) below
  ROOT outside the guest /tmp, to the user of the machine elsewhere (a model choice: the owners of the original tree are
  not known to the emulator). stat and fstat show these owners.
- The permissions: open, creat, access (with the real ids), unlink, link, mknod, chmod, chown, chdir, utime are decided
  by the kernel's rules on the owners of the model and the host mode. The host operation runs as the host user, who
  owns the files; where the host mode is in the way of what the guest may (root writes a file of mode 444), the right
  is given to the host user for the moment and taken back.
- exec: a set-user-id or set-group-id program makes its owner the effective user or group (mkdir: root, then it gives
  the new directory to the real user with chown, as on WEGA).
- Not modelled: the search permission of the directories along a path; exec permission (the host decides).

## Limitations

- No core file when the guest dies by a signal (see Signals).
- Some flags that nothing in the tool chain evaluates are approximate (V after
  shifts/rotates, C/V after `div`, DA/H except after byte add/sub).
- Whether `fpe.s` in the tree is the code of the shipped kernel is not
  checked.
- Files: sources (`z8k.c` CPU core, `epu.c` EPU trap, `fpe_gen.c` generated from `fpe.s` by `fpe2c.py`,
  `z8k.h`, `z8k_int.h` helpers shared by the CPU core and `epu.c`; the WEGA side one file per subject:
  `main.c` the start, `sys.c` the system call entry and table, `sout.c` loader and exec, `fs.c` paths,
  directories, stat, `mount.c` mounts, `sig.c` signals, `proc.c` process numbers, `dev.c` the guest /dev and
  its models, `user.c` the user model, `host.c` and `host.h` the differences of Linux and macOS, `wega.h` what
  they share).

The i-node numbers of the guest are 16 bits: a hash of the host's number (not its low bits: ext4 puts the directories of a tree into
groups of 8192 i-nodes, and two of them often agreed in the low 16 bits; rmdir then took the directory for the current one).

## Process numbers, the process table, locks (increment 120)

- `pids` in the machine, the directory `pids` of the machine (the runner makes it new for every step of a case with `machine: pids`): the guest's process numbers are the same in every run. The first
  process is 100, the number of a child is made of its parent's number and the count of the parent's forks (not of a counter that all
  processes share: which process forks first is a matter of timing), a number in use is passed over. `pids/hPID` holds the number of a
  host process, `pids/gNUM` the host pid of a number (kill); `pids/log` lists forks and execs (to see why numbers differ). Without `pids`
  the numbers are the host pids as before. passwd makes its salt of the process number: adduser needs this. getpid also gives
  the parent's number in r5 (getppid of the libc); test `tests/pidfork.c`.
- the file `kill.log` of the machine: a kill to a number that no guest process has (a process of the model of the process table) is appended to it as
  "PID SIGNAL" and granted (signal 0 only asks); without it ESRCH as before.
- The process table: `/bin/ps` reads `_Nproc`, `_proc`, `_swplo` of `/wega` (0x01000034, 0x0300df58, 0x010005c0) in /dev/kmem, and for a
  process in core the user structure (1394 bytes) in /dev/mem at p_addr * 256. The machine's memory with them is made by
  `host/tools/mkmachine.py` from the `proc` lines of the description (the layouts measured with the compiler of the kernel, sccvk:
  `host/tools/mklayout.py`, `kernel_layout.json`); the command line of a process (ps -f, `args=`) where ps looks for it (the last block
  of the process image); without it ps -f shows `[ name ]`.
- The live process table (`ktab.c`, increment 162 step 6): every guest process of the run has an entry in that table and a user block
  (the builder's file `kernel` of the run directory: the symbols, the offsets of the members, the clicks of the live user blocks):
  taken at the start and in the child of a fork (the first free entry, under a lock on the image; the fork child opens the image anew),
  written at exec (u_comm, the arguments), freed at exit. SRUN, SSLEEP with p_wchan its entry while it waits; nice 20; pid and ppid as
  the guest sees them (the first process of a step: ppid 1), the process group of the first process of a step; u_utime the
  instructions done (60 ticks of 500000 instructions a second: a fixed speed, a guess; brought up to date at fork, exec, wait and before
  the process reads /dev/kmem or /dev/mem); u_start the clock; the console as the terminal with `console`. A reader of the table sees
  the entries of the description, its own and those of its ancestors; the other live processes (the stages of a pipe beside it) read
  as zeros (`DIR/ktab`: which entries are live): whether they are there when it looks depends on the host's timing. Not modelled:
  zombies of live processes, the entry of a process killed by a signal stays (hidden from the others).
- `lkdata` and `unlk` (record locks, sys/lock.c) are granted (passwd locks /etc/passwd); test `tests/lkdata.c`.
- The layer: a removed name that the tree has too is hidden (an empty `.wh.NAME` in the layer: passwd removes /etc/passwd and links a new
  one); a relative name after an absolute chdir is resolved as that directory's name (gcwd: so that find, which changes into the
  directories, finds the entries the listing shows from both); after chdir("/dev") a relative name is a device (ps stats the names of the
  listing).

## Scripts with #! (increment 130)

A text file that starts with `#!NAME` is run by the program NAME with the file as its first argument (do_exec): the kernel of WEGA does it
(seen in MAME: /usr/bin/sccsdiff starts with `#!sh` and works, with csh it does not). NAME without a path: /bin, then /usr/bin. The corpus
runner does the same (script_shell); test `tests/shebang.c`.

