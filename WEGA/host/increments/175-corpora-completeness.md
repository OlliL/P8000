# 175 Completeness of all corpora, and the features the emulator still lacks

## Status

planned (owner 2026-11-25); not started. Runs at the end of the restoration, before the tag `WEGA_3.1`.

## Goal

The emulator was extended step by step (devices, signals, the console state, ...). Corpora written before such a step
left out cases "because the emulator does not support it", and these cases were in places never added once the
emulator could do it. This increment goes through every corpus (`compare/CORPORA`) once more:

- each case left out because of the emulator is added if the emulator can do it now;
- what the emulator still cannot do is collected in one list of missing features (like increment 162 for the kernel
  memory), with the programs and cases waiting for each feature;
- the features of that list are built in the emulator (one step per feature, `host/z8k-emu/README.md` kept current),
  and the waiting cases are added.

## Steps

1. Inventory: for every corpus, the cases left out or cut short because of the emulator. Sources: the comments in
   `corpus.py` and `tests.txt`, the notes in `findings.json`, `SYSIII.md`, the man page of the program against its
   cases (an option or a message without a case is suspect). A first grep (2026-11-25) for remarks about the emulator
   in `compare/` hits only a few corpora (e.g. df: "the emulator has no /dev/kmem (increment 162)"); most gaps are
   therefore not marked and have to be found from the man page and the source.
2. For each gap: can the emulator do it today (measure with a case), or which feature is missing.
3. The list of missing features, in this file: feature, programs and cases waiting for it, effort, order. Features
   already planned elsewhere (162: /dev/kmem, /dev/mem, /dev/swap) are referenced, not repeated.
4. Add every case that is possible now; then build the features in the order of step 3 and add their cases.
5. checkall ALL OK; `compare/CORPORA` and the corpora's `findings.json` current.

## Missing features (the list of step 3)

### login (entered 2026-11-25, owner)

`compare/login` has only the cases that end before a user is logged in (10: unknown name, wrong password, name from
argv, `-`, NUL, blanks, long name, end of input; all on `terminal: console`). The rest of `src/cmd/login.c` needs:

| What login does | Emulator today (measured 2026-11-25 with the original, Z8K_UID=0, an overlay with passwd, utmp, wtmp) | Needed |
|---|---|---|
| `chroot(pw_dir)` for a shell field `*` (subsystem root), then `execl("/etc/login")` / `/bin/login` in it | sc 61 answers EPERM: "No Root Directory" | chroot (sc 61): a new guest root below ROOT for the process and its children (the paths, `..` at the new root, exec); EPERM for a user that is not root (sys4.c) |
| `open("/usr/adm/wtmp", O_WRONLY\|O_APPEND)`, write | the record overwrites the start of the file: wtmp stays 20 bytes after two logins | open with FAPPEND (the kernel's flag of O_APPEND): every write at the end |
| `/etc/utmp`: utscan finds the entry of `ttyname(0)` (console), writes the record over it; "No entry in utmp" otherwise | works (with the file in the case layer) | nothing; the corpus needs ROOT_COPY etc/utmp (and usr/adm/wtmp) and an utmp with a console entry |
| `getpass` on /dev/tty, `crypt`, a user with a password | works (console); the case needs an entry with a known crypt hash in a passwd of the case | a passwd of the corpus (ROOT_FILES or the layer) with a user and a known password |
| `chown(ttyn, uid, gid)`, `setgid`, `setuid`, `chdir(pw_dir)` | setgid/setuid/chown modelled with Z8K_UID; chown of a device of the devtab: to measure | to measure: chown and stat of /dev/console in the devtab model |
| no password: `execl("/bin/passwd", ...)` | works (passwd runs and asks) | nothing |
| the password age (`a64l` of pw_age, `time`): "Your password has expired", execl passwd | not measured | a passwd entry with an age field; Z8K_TIME |
| motd (`/etc/motd`, stopped by SIGINT through `catch`), "You have mail." (`stat` of /usr/spool/mail/NAME) | not measured | an interrupt to the console during the output (the console model has none yet) for the SIGINT case |
| `setenv`: HOME SHELL PATH LOGNAME TERM over the environment of getty; TERM from /etc/ttytype by the tty name | not measured | the environment of the step (`env:`); a shell that prints it |
| `execlp(pw_shell, "-csh", 0)`, the shell reads the console | not measured | the shell as the next step on the same console (csh with `-` in argv[0]: .login of HOME) |
| `alarm(60)` (argv[2]), SIGALRM: bailout, TCSETA with B0\|HUPCL, exit 1 | alarm and signals work; input that blocks is not possible (stdin is a file) | a console that waits (no EOF) for the timeout case |

When these are there: the cases of a successful login (shell and environment, utmp and wtmp records, the subsystem
root, the expired password, motd and mail, the timeout) go into `compare/login/tests.txt`.

### chroot, link, unlink, devnm, clri, dcheck (entered 2026-11-28)

The corpora of 2026-11-28 (`compare/{chroot,link,unlink,devnm,clri,dcheck}`) are cut short where the emulator differs
from the kernel; measured with the originals under z8k-emu (Z8K_UID, Z8K_DEVTAB):

| Feature | Emulator today (measured 2026-11-28) | Witnesses waiting for it | Needed |
|---|---|---|---|
| chroot (sc 61) | EPERM for every user, also root | chroot: cases `root`, `args` end with "r: Not owner"; the paths behind a successful chroot (chdir to the new root, "Can't chdir to new root", execv of the command, "CMD: not found" through /dev/tty) have no case; login (above: subsystem root) | the same feature as for login: a new guest root below ROOT for the process and its children; EPERM for a user that is not root |
| link of a directory by root (sys2.c link: the super-user may) | the host cannot link a directory: it is renamed (the support of mv), the old name is gone (`/etc/link d d2`: only d2 is left) | link: no case for a directory as root (only `dir-not-root`, exit 2) | a second name of a directory as the kernel makes it (link count +1, both names), or a recorded limit with the case marked |
| unlink of a directory by root (sys2.c unlink: the super-user may; the name goes, the directory and what is in it stay without a name) | an empty directory is removed (host rmdir); a directory with entries stays, the call answers 0 (`/etc/unlink d2`: d2 and d2/f still there) | unlink: no case for a directory as root (only `dir-not-root`) | the name removed also from a directory with entries (the content unreachable as on WEGA), or a recorded limit |
| the files of the guest on a WEGA device | done by 162 step 3: st_dev from the mounts of the machine (md2 /, md0 /usr, md3 /tmp, the guest's mounts) | devnm: the real output (root, several, below-mounts, mounted) | — |
| a guest /dev that is not WEGA's without devtab | done by 162 step 2: every case runs on WEGA's /dev (devfs of the machine) | devnm: the `device:` lines are gone | — |
| devnm's error paths | not reachable: /dev always opens; a stat of a name of the devtab never fails | devnm: "Cannot open /dev" (exit 1), "/dev stat error" (exit 1) have no case | a run without /dev (or a devtab entry whose stat fails), if wanted |

Possible today, added 2026-11-28: clri and dcheck on a device file (`machine: device rmd2 image:z.img`, cases `device`).

### The line discipline of the console (entered 2026-11-29, owner)

The console model keeps every setting (TIOCGETP/SETP/SETN, TIOCGETC/SETC, TCGETA/TCSETA/TCSETAW; with `console keep` for the
whole run): a program that sets a mode reads it back, also in a later step (measured 2026-11-29: `stty raw`, then `stty`
prints the raw modes). The settings do not act on the bytes (`host/z8k-emu/README.md`, "Console": "the bytes are the step's stdin and output"): no echo, no erase and kill, no line assembly (ICANON) or its absence (RAW, CBREAK: a read returns what
the file has, not one character), no ICRNL, ONLCR, tab expansion, no speed. stty itself is complete (it sets and prints);
the witnesses are the programs whose input or output depends on the modes they set (from their sources: the mode calls):

| Program | What it sets (source) | Behaviour the corpus cannot show today |
|---|---|---|
| more | CBREAK, -ECHO (TIOCSETP, TCSETA) | a key read one at a time without echo (space, q, /pattern), the erase character in the pattern |
| ex, vi | RAW, CBREAK, -ECHO, -ICANON (TIOCSETN, TCSETAW) | the screen mode: keys one at a time, no echo; ex's line input with erase and kill |
| fse | RAW, -ECHO (stty) | the full screen editor's keys |
| dog | -ECHO (TCSETAW) | the input without echo |
| ed | -ECHO (TCSETA; the key of `x`) | the key typed without echo |
| csh | RAW (gtty) | the line editing of the terminal it relies on |
| remote | RAW, -ECHO, -ICANON (TCSETA) | the bytes passed one at a time (also a terminal of its own: "New devices" below) |
| login, su, passwd, newgrp, gpasswd | -ECHO (getpass of the libc; login TCSETA) | the password not echoed; the echo of the name |

Needed: a line discipline in the console driver (`drv_sio.c`, as `src/uts/dev/tty.c` of the kernel: canonical input with
erase and kill, echo, the output modes, RAW and CBREAK reads) on a console backend that has a typist (the operator of a
case types at a text, increment 162 "terminal" backend), so that what a program reads depends on the modes it set. Built in
this increment (owner 2026-11-29), in the architecture of 162 (the sio driver, the terminal backend); the line
discipline is then the one of every further terminal that comes after this increment ("New devices" below).

### setlp, ttyconfig (entered 2026-11-30)

The corpora of 2026-11-30 (`compare/{setlp,ttyconfig}`) stop at the device; measured with the originals under z8k-emu
(the machine of the corpus):

| Feature | Emulator today (measured 2026-11-30) | Witnesses waiting for it | Needed |
|---|---|---|---|
| the line printer /dev/lp (c 9 3) with the ioctls SHOWLPR, SETLPR (`struct lparms` of sgtty.h: lines, cols, indent) | /dev/lp is in the devtab, the open fails: "can't open device /dev/lp", exit 255 | setlp: the parameters shown (no option) and set (-l, -w, -s, read back with the same call) have no case, only the options and errors | the lp driver of "New devices" below, with the two ioctls (the values kept per device) |
| mdmctl (sc 62): request 0x7413 reads the modem mask of a serial board (major 8, 23: a long, a bit per line), 0x7414 sets it (mdmctl(2)) | "unimplemented system call 62" on stderr, -1: every board reads as missing, "Modem ports: none", "Terminal ports: none"; -m/-t set nothing | ttyconfig: the port lists of the boards (tty0 ... of major 8 are known from /dev) and the switch between modem and terminal have no case | sc 62 with a mask per board (all lines terminal at the start, as the man page says), EINVAL for a major that is no board; the effect on open (DTR, DSR, CTS) belongs to the terminals of "New devices" |

### getty, UGETTY: the output on the console (entered 2026-11-30)

| Feature | Emulator today (measured 2026-11-30) | Witnesses waiting for it | Needed |
|---|---|---|---|
| a write to `dup(0)` of the console (getty opens nothing: it writes its prompt and echo to the descriptor it got as fd 0, and /etc/login inherits it) | EBADF: fd 0 of `machine: console` is the step's input, its dup cannot be written; the output is lost | getty: the prompt (clear string, message, node name, " login: ") and the echo of erase, kill and the name have no case; UGETTY: its only difference to getty (no output at all) cannot be seen, its corpus (the getty cases) passes with getty as well | fd 0 of the console readable and writable (the console device open for both, as `/dev/console` on WEGA), its output in the record of the step |

### upkeep: a directory read while it changes (entered 2026-12-01)

| Feature | Emulator today (measured 2026-12-01) | Witnesses waiting for it | Needed |
|---|---|---|---|
| a directory opened and then written (a file created in it) is read with the new entry, as the kernel reads the directory file | the reads of the open directory give its entries as they were at the open: upkeep -i creates .contents after the open of the directory and does not list it | upkeep: the cases make .contents before -i (an empty file), so that it is there at the open | the directory read at each read(2), not at open |

### dqueuer: processes of a daemon (entered 2026-12-01)

| Feature | Emulator today | Witnesses waiting for it | Needed |
|---|---|---|---|
| a daemon that outlives its step (`dqueuer` forks and the parent exits 0; the child runs for ever) | works (measured 2026-12-08, compare/xq): the child stays behind for the later steps of the case, the runner ends it after the last step (20 s) | dqueuer without option and with -r: the active configuration file, the start, the devices reset | a step that leaves a process behind, which a later step of the case signals and which the runner ends at the end of the case |
| signals between processes of a case (kill of the pid in the active configuration file: SIGUSR1 = reparse, SIGTERM = end, SIGEMT = wake) | `signal:` reaches the process group of the step only | dqueuer -k, -r with a running daemon; nq and xq wake it | a `kill` of a process of an earlier step, by the pid that the program wrote into a file |
| locks by `lkdata` between processes (getlkpid: who holds the lock of a request, a device, the active configuration file) | not seen by another process (measured 2026-12-08, compare/xq: with dqueuer running xq shows "INACTIVE", every device action ends with "device not active", dqueuer -k "cannot find dqueuer"; compare/nq: with dqueuer running every request ends with "dqueuer not active - request accepted anyway") | dqueuer (sched, dispatch, backmgr, summary -> "RUNNING"), nq, xq | the lock table of the kernel as the programs see it |
| a backend started by the grandchild (fork, setuid, execv of /usr/lib/lp on /dev/lp) | no /dev/lp (see New devices) | dqueuer backmgr: the printing of a request, the mail to the user | lp or a device with a backend of the machine file |

### prof: a mon.out (entered 2026-12-06, owner)

| Feature | Emulator today | Witnesses waiting for it | Needed |
|---|---|---|---|
| a mon.out to read: the header (lowpc, highpc, ncount), the call counts (`struct cnt`), the histogram of the pc samples (mon.out(5)) | not measured; the corpus has no mon.out: `compare/prof` has only the messages (a.out not found, bad format, No mon.out) | prof: the table (name, %time, cumsecs, #call, ms/call), -l (by value), -a (local symbols), the range `-low -high`, "No time accumulated", "no symbols" | one of two ways, to decide in this increment: (a) a mon.out written by the case itself, built after mon.out(5) and monitor(3) (a file of the corpus, with the symbols of an a.out of the case); or (b) a test program compiled with `cc -p` (the start-up `mcrt0.o`, `src/lib/mcrt0.s`, with monitor and the call counting of the compiler) and run under the emulator, which then writes mon.out at exit. For (b) the emulator needs the profil system call (the pc samples by the clock); without it the histogram is empty and only the call counts are real |

### timex: the counters of the kernel (entered 2026-12-06)

| Feature | Emulator today (measured 2026-12-06) | Witnesses waiting for it | Needed |
|---|---|---|---|
| `_sysinfo` (cpu and wait ticks, reads, writes, swaps, syscalls, iget, namei, ...) and `_hpstat` (the I/O counts per disk) of /wega that change while a command runs | the machine of a case has the symbols, /dev/kmem reads them, but nothing counts: every difference is 0, the percentages 0/0 print as NAN | timex: the report with real values (cpu idle/user/sys, cached reads, disk0..3 I/O); the cases check only that it is printed | the kernel counters kept by the emulator (at least syscall, readch, writech, the cpu ticks), or a machine line that sets other values for the second read |
| /dev/kmem missing | `machine: use none` still has /dev/kmem | timex: "Can't read /dev/kmem" has no case | a case without /dev/kmem, if wanted |

### tbl: messages of the source without a case (entered 2026-12-07, owner)

Not a gap of the emulator: `compare/tbl/tests.txt` (15 cases) does not reach these messages of `src/cmd/text/tbl.d`; the
inputs tried (2026-12-07, the original under z8k-emu) end without the message. To do here: find the input from the
source and add the case.

| Message | Source | Tried, without the message |
|---|---|---|
| too many columns in table | t4.c (MAXCOL 30) | a format line of 31 `l` (case many, cols31.in: the table is printed) |
| tried to widen table in T&, not allowed | t4.c | `l l.` and then `.T&` with `l l l.` (case errors-format, widen.in) |
| Vertical spanning in first row not allowed | t5.c | `\^` as the first entry of the first data line (case errors-data, vfirst.in) |
| Wierd.  No data in table. / Wierd.  No real lines in table. | t9.c | a table without data lines, with `.sp` only, with `_` only (case errors-data) |
| too long spec line | t4.c (FLNLIM) | 400 blanks in a format line |
| Couldn't get memory, Too many characters in table, no space for characters, no space for vectors | t4.c, tb.c | not tried (the limits of the storage: MAXCHS 2000 per block, calloc) |
| Too many columns for registers | tr.c | not tried |
| Too many text block diversions | tg.c | not tried (more text blocks than names) |
| too much backup | te.c | not tried |
| couldn't find characters to use for delimiters | tc.c | not tried (a table that uses every candidate character) |

Also without a case: `-TX` only with a boxed table of two lines; the 1403 forms of the double lines and of text blocks.

### neqn and eqn: messages of the source without a case (entered 2026-12-07, owner)

Not a gap of the emulator. `compare/neqn/tests.txt` and `compare/eqn/tests.txt` (18 cases each, the same inputs) reach:
syntax error, missing ", Include not yet implemented, can't open file, Unexpected end of input, token too long, quoted
string too long, pushback overflow, no eqn strings left, converted token too long (measured 2026-12-07 with the
originals). Not reached, to do here:

| Message | Source | Tried, without the message |
|---|---|---|
| Bizarre delimiters at | lex.c delim | `delim` at the end of the input (Unexpected end of input comes first), `delim x`, `delim`, `delim ""` with a line behind (no message) |
| Unterminated definition at | lex.c define | a definition without its end quote, with and without a last newline (Unexpected end of input comes first: cstr reports the end itself; perhaps not reachable) |
| input line too long | io.c inline (MAXLINE 1200) | a text line of 400 in-line equations with `delim $$` |
| out of space in strsave, out of space in lookup | lex.c, lookup.c | not tried (malloc fails) |
| funny type %d in funny | funny.c | not reachable from the grammar (the default of the switch) |
| yacc stack overflow | e.c yyparse | not tried; yyerror prints nothing, only the end of the parse shows |

The three fatal cases of `delim` and `define` print `file NAME` with a name read behind the arguments (the environment of
the case: `PATH=/bin:/usr/bin`, `HOME=/`): the corpus compares it as it comes.

### nroffv7 and troffv7: cases left out (entered 2026-12-07)

`compare/nroffv7/tests.txt` (14 cases) and `compare/troffv7/tests.txt` (13 cases; troffv7 with `-t` or `-a`).

| What | Why it has no case | Needed |
|---|---|---|
| "Too many page numbers" (`-o` with more than 20 entries) | the program ends with `chmod("", 0)`: the case directory has mode 0 afterwards and corpusrun cannot remove it (KNOWLEDGE.md quirks) | the runner gives a case directory its mode back before it removes it (and compares the mode as a result) |
| `-q`, `.rd` (a prompt, the input from the terminal), `-i` (the standard input after the files) | need a terminal (`terminal: console`) | cases with the console model |
| the date registers (`\n(yr`, `mo`, `dy`, `dw`), `\n($$` | the time and the process id | Z8K_TIME; the pid of the emulator is fixed per case: to measure |
| troffv7 without `-t`: /dev/cat, "Typesetter busy.", "Waiting for Typesetter.", `-b`, `-w`, `-g`, `-s` (stop between pages), the accounting file /usr/adm/tracct | no typesetter device | a device /dev/cat in the devtab model |
| `.pi` (pipe the output: "Pipe not created.", "Cannot exec:"), `.!` | not tried | to measure: fork and exec of the case |
| "Too many string/macro names.", "Out of temp file space.", "Bad storage allocation.", "Cannot divert.", "Exception word list full.", "Zero field width.", "Excessive paper use.", "Cannot create temp file.", "Interrupt" | not tried (limits and signals) | inputs that reach the limits; a signal during the run |
| `.fp` with a font file: the widths read at offset 26 (KNOWLEDGE.md quirks) | the case typesetter mounts H: original and build alike; the wrong widths are not shown against a right table | a case that shows the widths of a mounted font against the table of the file |

### Read and write errors of files (entered 2026-12-14, owner)

| Feature | Emulator today | Witnesses waiting for it | Needed |
|---|---|---|---|
| a write that fails (a full file system: ENOSPC; a file size limit) and a read that fails (EIO) on a file of the case | the files of the guest are host files: `machine: mount DEV DIR` only sets st_dev below DIR, it has no size; no ulimit; EIO only for a block behind the end of an md partition | /bin/as, /lib/as2, /lib/asz2 (170 3.4): the read and write errors of the intermediate and object files (diskeror and its codes); most programs of the corpora: their messages of a failed read or write have no case | to decide here: e.g. `machine: mount DEV DIR size=N` (the bytes below DIR counted, write and creat fail with ENOSPC at N) and a machine line for EIO on reads below DIR; then the cases of every program that checks its reads and writes |

### New devices (entered 2026-11-28, owner): after this increment, in the architecture of increment 162

Devices that the emulator does not support today are built after 175, as drivers of the architecture of
`162-kernel-memory-model.md` (layers 1 to 6): further terminals (sio tty0, tty2..tty7 with their own backends, sy
/dev/tty), lp, mt, rd, cpu2 and usr1..6. Witnesses: write and wall to another user's terminal (write `no-permission`:
ENXIO without a model), remote on /dev/tty0, login and getty beyond the console, rm with a terminal on stdin (its
corpus says "the emulator has no terminal", written before the console model: to check here first), tar, cpio,
dump, restor on a tape (mt is not in the installation's /dev: by mknod).

## Done when

- Every corpus has the cases its man page and source call for, or a recorded reason why not (in its `findings.json`).
- No case is left out for an emulator limit that no longer exists.
- The list of the emulator's missing features is in this file, each either built or recorded as not to be built, with
  the reason.
