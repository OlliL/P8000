# z8k-emu

A user-mode Z8001/Z8002 emulator that runs the **original WEGA executables** (cc, scc, cas, ld, ar, ps, ...)
unmodified on Linux and macOS. The WEGA system calls are carried out on the host. It is the reference ("oracle") of
the reconstruction: run the original, run the rebuilt program, compare the output byte for byte.

Only user mode is emulated: no interrupts, no privileged or I/O instructions. Around the program the emulator keeps a
**machine**: WEGA's /dev with its devices, the mounted file systems, the users, the console and the memory of the
kernel with its process table, so that programs that look at the system (ps, pstat, df, adb -k, devnm, ...) see a
WEGA system. How it is built: `ARCHITECTURE.md`.

## Build

    make                 # ./z8k-emu: C99 and POSIX, needs only cc and make
    make CC=clang        # the same with clang (the macOS compiler): no warning with gcc and clang (-Wall)
    make clean
    make devtab          # devtab_gen.c anew from devtab.wega (checked in)
    make fpe             # fpe_gen.c anew from src/uts/conf/fpe.s (checked in; needs python3)

`make all` in `WEGA/host` builds it as well.

## Prerequisites (not in git)

The original WEGA file tree (bin/, lib/, usr/include/, /wega, ...), e.g. the extracted disk images. The originals are
copyrighted and not part of this repository; see `../KNOWLEDGE.md`, section "Inputs".

## Usage

    z8k-emu [-r ROOT] [-t|-T] [-v] [-e NAME=VALUE] [-0 ARGV0] PROGRAM [ARG...]

| Option | Meaning |
|---|---|
| `-r ROOT` | the WEGA tree: absolute guest paths (`/bin/ar`, `/lib/cpp`, `/usr/include/...`) are looked up below ROOT; `ROOT/tmp` is made and is the guest's /tmp (see `Z8K_TMPDIR`) |
| `-e NAME=VALUE` | a variable of the guest's environment (default `PATH=/bin:/usr/bin`, `HOME=/`; the same name replaces the default) |
| `-0 ARGV0` | the guest's `argv[0]` instead of the path (as a shell gives the name typed: mv, cp, ln choose their work by it) |
| `-t` | trace every instruction (address, opcode word, r0-r7, SP, flags) on stderr |
| `-T` | as `-t`, and every instruction of the floating point emulator (the line of `fpe.s`, r0-r15, flags) |
| `-v` | report the memory segments as they are allocated |

`PROGRAM` is a guest path (below ROOT) or, without `-r`, a host path. Relative guest paths are those of the current
host directory. A file outside ROOT and the working directory is invisible to the guest.

The exit status is the guest's; a guest killed by a signal kills the emulator by the same signal. 126: the program
cannot be loaded; 255: an emulation error (an illegal or unimplemented instruction, with a register dump).

Formats: non-segmented `E707` (combined I and D) and `E711` (separate I and D), segmented `E607` and `E611`; overlays
(`E705`). A child of the guest (fork, exec: cc runs its passes) runs in the emulator as well; a text file that starts
with `#!NAME` is run by NAME with the file as its first argument (NAME without a path: /bin, then /usr/bin), as WEGA's
kernel does.

### Environment of the host

| Variable | Meaning |
|---|---|
| `Z8K_MACHINE=DIR` | the machine of the run, a directory shared by all processes of the run (below). Without it: the host's /dev and clock, no user model, no console, no kernel memory |
| `Z8K_OVERLAY=DIR` | a layer over ROOT: a guest path that exists in DIR is taken from there, a new name whose directory exists in DIR is made there; a directory in both lists the names of both (the layer's first); an empty `.wh.NAME` hides NAME of the tree; a `/tmp` in the layer is the whole guest /tmp. ROOT never changes under a layer (copy on write): a call that changes a name of the tree (open for writing, creat, link, mknod, chmod, chown, utime) makes the directories above it in DIR (those the tree has: a name below a directory missing in both fails with ENOENT as without a layer) and copies the file there first; unlink and rmdir leave a whiteout; the rename of a directory of the tree (link of a directory) is refused (EPERM) |
| `Z8K_WRITELOG=FILE` | every guest path a call changes in the tree or in the layer (not /tmp, not /dev), one line each, appended, also when the call then fails: the corpus runner keeps the paths that are changed at the end and holds them against what a case declares (ROOT_WRITES) |
| `Z8K_TMPDIR=DIR` | the guest's /tmp is DIR instead of `ROOT/tmp` (a mount: `..` of it is ROOT, so that pwd finds /tmp/NAME) |
| `Z8K_NOCASEWARN=1` | macOS: no warning when the guest /tmp or the working directory is on a case-insensitive volume (the default one: `cc.N.s` and `cc.N.S` of the cc driver are one file there, codgen then stops with "local ascii table overflow"; use `Z8K_TMPDIR` on a case-sensitive volume, `host/tools/macvol.sh`) |
| `Z8K_ROOTLOG=FILE` | every guest path looked up below ROOT (not /tmp, /dev) is appended to FILE: the files of the tree a run depends on |
| `Z8K_WEGAFS=PATH` | the path of `host/tools/wegafs.py` (mount unpacks a file system image with it) |
| `Z8K_SC_TRACE=FILE` | every system call (host pid, number, r0-r3, result) and the host path of each open appended to FILE (the processes of a run share it; corpora: `CORPUS_SC_TRACE=NAME,...`, the file `CASE.sctrace` beside the case directory) |
| `Z8K_EXEC_TRACE=1` | every exec (path and arguments) on stderr |
| `Z8K_COVER=FILE` | the addresses of the instructions each program image executed, a line per image (at the exec of the next one and at the end of the process) appended to FILE: the guest path, then the addresses in hex (segment << 16 \| offset); `host/tools/execcov.py` merges them per procedure (the coverage of a corpus) |
| `Z8K_TMPLOG=FILE` | the process numbers, programs and what they do below /tmp, one line each (clashes of temporary names) |

## The machine

`Z8K_MACHINE=DIR`: the file `DIR/machine` describes the machine, one line each (`#` starts a comment). The corpus
runner writes it from the `machine:` lines of a case (`compare/README.md`).

| Line | Meaning |
|---|---|
| `user UID GID` | the guest runs as that WEGA user (0 is root): the kernel's permission rules (see Users) |
| `time SECONDS` | the clock stands at SECONDS since 1970 (the guest's zone is EST) |
| `console` | the minimal terminal: fds 0, 1, 2 are /dev/console, and /dev/console and /dev/tty are it (see Console) |
| `console keep` | the same, its settings kept for the run in `DIR/console` (every process and later step sees them) |
| `pids` | the process numbers are the same in every run, kept in the directory `DIR/pids` (made by the caller; see Processes) |
| `mount DEV DIR` | a file system mounted at the start: DEV a name of /dev, DIR a guest directory; without one WEGA's md2 /, md0 /usr, md3 /tmp |
| `memory FILE` | the memory of the machine: FILE in the format of a WEGA crash dump (see Memory) |
| `device NAME BACKEND [excl] [console]` | the device of NAME gets the backend: `image:FILE` (relative to DIR), `host:PATH`, `proc:CMD` (a model program: a byte stream on its stdin and stdout), `console`; `excl`: one open at a time, `console`: only with the console |

The other files of DIR are the state of the run, made by the emulator: `devfs/` the guest's /dev, `mounts` (and
`mounts.N`) what the guest mounted, `owners` the owners of the files, `console` the console's settings, `kill.log` the
signals to processes of the description, `pids/` the process numbers, `disk.mdN` the partitions without a backend,
`kernel` and `ktab` the live process table, `alive` the processes of the run (each holds a shared lock on it and has
written its host pid there: the runner waits for the exclusive lock before it reads the result).

The memory image, the swap partition and the file `kernel` are made by `host/tools/mkmachine.py` from a description
of the kernel's tables (processes, inodes, files, texts, terminals, registers: its text).

## What the guest sees

### Files and directories

- Directory reads give WEGA's `struct direct` records (16 bytes); a directory's lseek positions count in them. The
  i-node numbers are 16 bits (a hash of the host's).
- unlink of a directory: the host's rmdir (the unlink of DIR/. and DIR/.. is taken as done); link of a directory (mv
  dir1 dir2 as root) renames it and takes the unlink of the old name that follows as done.
- st_dev is the device of the file system the file lies on (the mounts of the machine, then the guest's; the longest
  mounted directory wins); /dev and the files outside ROOT are on the root device.
- mount and umount follow the kernel (ENOTBLK, ENXIO, EBUSY, EINVAL); the block device needs an `image:` backend with
  a WEGA file system, which is unpacked; read only: what is written there is lost at umount.

### System calls

The numbers of WEGA's `sysent.c`; the arguments in r0, r1, ... (a long or a segmented pointer in two registers), the
results in r4 (r5), on an error the carry set and the error number in r4. Carried out: exit, fork, read, write, open
(with the kernel's FCREAT, FTRUNC, FEXCL and the mode as third argument), close, wait, creat, link, unlink, exec,
exece, chdir, time, ftime, mknod, chmod, chown, break, ssgbrk, stat, fstat, fcntl, lseek, getpid (r5 the parent's number),
getuid, getgid, setuid, setgid, alarm, pause, utime, access, nice, sync, kill, dup, dup2, pipe, times, signal,
ioctl (the terminal's and the floppy's), umask, utssys (uname: P8000 WEGA 3.2 " 3.1 4/5"), mount, umount, lkdata,
unlk (granted). Another call prints `unimplemented system call N` and fails with EINVAL.

### Users

With `user UID GID` the guest is that user whatever the host user is; without it the guest has the host's ids and the
host decides. The model follows the kernel (`fio.c` access, owner, suser; `sys4.c`): a new name needs write permission
on its directory; mknod and the unlink or link of a directory only for the super-user; a set-user-id program makes its
owner the effective user. The owners: a file made by the guest belongs to its effective ids, chown changes them; a
file without an entry belongs to root below ROOT (outside the guest /tmp), to the user of the machine elsewhere. Not
modelled: the search permission of the directories along a path; exec permission (the host decides).

### Signals

The kernel's model (`sig.c`, `sys4.c`, `machdep.c`): a handler runs on the guest's stack between two instructions and
returns by sc 0 (sysiret); it goes back to the default first (not for ILL, TRAP); a system call interrupted by a caught
signal ends with EINTR; WEGA's numbers are mapped to the host's (EMT: a real-time signal). fork: nothing pending in
the child; exec: caught signals back to the default, ignored ones stay. No core file (the kernel's `core()` is not
modelled); the host core limit is 1.

### Processes

- The process numbers: without `pids` the host's pid cut to WEGA's range (1 .. 29999); with `pids` the first process
  of a step is 100 and a child's number is made of its parent's number and the count of its forks (the same in every
  run, whatever the host's timing). `pids/log` lists the forks and execs.
- kill of a number that no guest process has (a process of the description) is written to `kill.log` as "PID SIGNAL"
  and granted.
- The process table: the kernel's `_proc` in the memory of the machine holds the processes of the description and
  every guest process of the run (SRUN; SSLEEP while it waits; its command, arguments, ids, the console as its
  terminal, the clock as its start; its time the instructions done, 500000 a second). A process sees in the table the
  description, itself and its ancestors: the processes that run beside it (the other stages of a pipe) read as empty
  entries, since whether they are there when it looks depends on the host's timing.

### Devices

- /dev is WEGA's (`devtab.wega`: the names, modes, owners and numbers of the installation): the directory `devfs` of
  the run, listed in the order of the table. A special file is a host file of 32 bytes (`#z8k-emu special file c 006
  001`); mknod makes one anywhere, and every open of one goes through the kernel's switch by (type, major, minor).
- md (0): the partitions of WEGA's table (md0 13000, md1 3000 (swap), md2 7000, md3 4000, md4 60732 blocks; md5 ..
  md9 none); block and raw name are one partition; without a backend a sparse file of the run; zeros behind the end
  of an image; EIO for a block behind the end of the partition.
- fd (1): the image of the drive; ioctl SHOWFD gives the blocks of the format in the minor.
- ud (2): the 8-bit part of the P8000, a model program (`models/ud8.py`).
- mm (6): mem (physical addresses) and kmem (kernel addresses, segment << 24 | offset, through the kernel's MMU table
  by the rules of the U8010) read and write the memory of the machine byte by byte, ENXIO at the first byte that
  cannot be reached; null is always there.
- sy (7), sio (8): /dev/tty and the console (below); the other terminals give ENXIO.
- lp (9): its backend, if the machine gives one; the majors without a driver (mt, cpu2, rd, usr1..6) give ENXIO.

### Console

With `console` fds 0, 1, 2 are /dev/console: `isatty`, `ttyname` and the terminal ioctls (TIOCGETP, SETP, SETN,
TIOCGETC, SETC, TCGETA, TCSETA, TCSETAW, ...) work and keep their settings (default B9600, erase #, kill @, ECHO,
CRMOD); the bytes are the step's stdin and output: the settings do not act on them yet (increment 175). A descriptor
0, 1, 2 that the guest closes or replaces is no console any more; a dup of it is.

### Memory

The memory of the machine (`memory FILE`) is a WEGA crash dump: the kernel's MMU table in the first 1024 bytes (the
segment descriptors at 256; the first 40 bytes the registers of a dump), the physical memory from byte 1024. /dev/mem
and /dev/kmem read and write it; a copy of it is the crash dump that `ps -k`, `pstat` and `adb -k` read.

### Floating point

The P8000 has no EPU (Z8070): an EPU instruction traps, and the kernel's floating point emulator `src/uts/conf/fpe.s`
runs, here as a C port (`fpe_gen.c`, made by `fpe2c.py`). Results are those of `fpe.s`, not of IEEE hardware: add,
sub, div and sqrt are correctly rounded to 64 bits; fmul's last bit can be off (when the product of the mantissas is
below 2, about 1 in 5 products; after rounding to double about 1 in 20000). Defaults: round to nearest, projective
infinity, no traps. A trap enabled exception goes to the program's SIGFPE handler, else it stops the emulator.

## Examples

    R=/path/to/wega-root
    EMU=./z8k-emu
    $EMU -r $R /bin/ar t /lib/libc.a           # list an archive
    $EMU -r $R /bin/cc -O -c foo.c             # compile (Z8002, non-segmented); the output lands here
    $EMU -r $R /bin/scc -O -c foo.c            # Z8001, segmented
    $EMU -r $R /bin/cc -O -o foo foo.c         # compile and link
    $EMU -r $R ./foo                           # run the result
    $EMU -t -r $R ./foo 2>trace.txt            # trace it

A machine of one's own:

    mkdir -p m/pids                                 # pids: the directory of the numbers
    printf 'user 0 0\ntime 600000000\nconsole\npids\n' > m/machine
    python3 ../tools/mkmachine.py /dev/null m $R    # its memory: the kernel's data of /wega
    echo "memory $PWD/m/mem.img" >> m/machine
    Z8K_MACHINE=$PWD/m $EMU -r $R /bin/ps -ef      # ps sees itself

## Tests

    tests/run.sh EMU ROOT        # the emulator's own tests (tests/*.c with cc and scc, against tests/*.out); in checkall
    selftest.sh WEGA_ROOT UTS_DIR KERNEL_OBJ_DIR   # kernel objects rebuilt with the original compilers, compared

## Limitations

- The console does not act on its settings (echo, erase, raw mode: increment 175); one terminal only.
- No core file; no ptrace (adb runs no process); zombies of guest processes are not in the process table; the entry
  of a process killed by a signal stays (hidden from the others).
- Mounted file systems are read only; ".." above a mounted directory is not modelled.
- Some flags that nothing evaluates are approximate (V after shifts and rotates, C and V after div, DA and H except
  after a byte add or subtract).
- Whether `fpe.s` of the tree is the code of the shipped kernel is not checked.
