#!/usr/bin/env python3
"""corpusrun.py - the corpus test of a program (increment 110): the original of the WEGA tree and every candidate on the same
cases, compared. Usage: corpusrun.py [-c CANDIDATE[,CANDIDATE]] [-k] [-f FILTER] [--nocache] [--show] NAME|DIR   (normally
host/tools/corpus.sh). --show: only the original, every case printed (run in parallel, JOBS, printed in order) (steps with output and exit status, the files
afterwards, the expectations that fail); no store, no candidate: for writing cases.

A corpus is compare/NAME/corpus.py (NAME, ORIG, PROG, CANDIDATES, optional RC_UNDEFINED (the exit status is not compared:
main of the original ends without exit), ROOT_FILES, ROOT_ENV, ALIASES, DEPENDS, HOST_ENV, TIMEOUT (seconds per step, default 600), ROOT_COPY (files of the tree a case may change: each case gets a copy in its layer, e.g.
etc/mnttab), ROOT_WRITES (paths of the tree, a directory with a trailing /, that the program may write without a copy:
every other write into the tree that the case did not put into the layer itself and that is a change at the end fails the
case; z8k-emu Z8K_WRITELOG), COMPANIONS ({candidate: {path in the tree: path in the repository}}: files that belong to the
candidate (the passes of /bin/as: /lib/as2 ...), put at their place in the case's layer for that candidate, part of its
key; left out of the listing of the layer while unchanged, a step that removes or replaces one shows as with the
original), NATIVE_NA (patterns of case names, fnmatch: cases a native candidate (host) cannot run, e.g. those that change
files of the tree it does not read; counted as the cases with user:), INSTALLED (the candidate lies at its place in the tree, ORIG and
the paths of ALIASES, in the case's layer over ROOT, z8k-emu Z8K_OVERLAY; the steps call it by that path; a shell script
is run as execvp() of the libc does it: by /bin/csh when its first byte is #, else by /bin/sh, with $0 that path), IN_TMP (the case
directory is the guest's /tmp/CASE.N.SIDE, its parent the guest /tmp: for programs that find their directory by pwd), host_setup(),
generate(), normalize(), after_step(), fixed(), host_keep(), host_fixed()) and
the hand-written cases compare/NAME/cases/CASE/ (a file `case`, the starting files in `in/`). The case file (one field per line,
# a comment line):
  step: WORDS         a run of a WEGA program under the emulator; first word PROG (or a name of ALIASES of the corpus, e.g.
                      cp, ln for mv: {word: path of the original}): the program under test (the original, or the candidate
                      under that name, beside the case directory), another: /bin/WORD of the WEGA tree, or the path when
                      the word is one (/usr/bin/NAME); the original for both sides; argv[0] is the word (z8k-emu -0), as a shell gives it; shell-like words, no
                      shell operators; a word with * ? [ is expanded in the case directory as by the shell, $V by the
                      words of the variant
  stdin: FILE         stdin of the step before (a file of the case directory after in/)
  env: NAME=VALUE     environment of the step before, or of every step when it comes before the first one
  host: LINE          a line of the host shell between the steps (preparation; WEGA_ROOT and WEGA_HOST (WEGA/host) are
                      set; each line its own shell)
The whole run has umask 022 (main: the starting files written here, every step and host line), whatever the umask of
the caller: the modes of the files are not in the keys of the store.
  signal: SIG after SECONDS | signal: SIG at 'TEXT' | signal: SIG at file NAME 'TEXT'
                      (after a step) the signal SIG (a WEGA name: INT QUIT ... USR1, or a number) to the process group
                      of the step, as ^C of a terminal: after SECONDS (and when every process of the step is
                      blocked, asleep in a system call: not while it starts under load), or when TEXT has
                      appeared in its output (or in the file NAME of the case directory); the processes are blocked then (3 seconds at most); the
                      stdin of the step stays open until then (a program that reads waits). A step killed by a signal
                      has exit=-N with the WEGA number N
                      (every step starts with INT and QUIT at their default and no signal blocked, as from a
                      terminal)
  operator: [at 'TEXT'] [insert driveN FILE] [type 'TEXT']
                      (after a step, any number, in order) what the operator does when TEXT has appeared in the
                      output of the step (after the text of the action before; without at: when the step starts):
                      puts the disk FILE into drive N (the disk stays in it for the next steps),
                      types TEXT (\n a newline) on the standard input; the stdin of the step stays open until the
                      last action (then a signal: comes, if any)
  machine: KIND ARGS  the machine the steps run on (z8k-emu: the file machine of the run directory, machine_text below);
                      every case runs on one, WEGA's /dev (never the host's). A later line of the same kind and key replaces
                      an earlier one (MACHINE below; the prefix of the corpus, a template of tests.txt), drop KIND KEY
                      removes one. The kinds:
                      user UID GID: the steps run as the WEGA user UID, group GID (the kernel's permission rules, root is 0;
                        the owners of the files: those of the case belong to UID, GID, those of ROOT to root;
                        host/z8k-emu/README.md, "Users"); the candidate belongs to root as the original in the tree; a
                        native candidate (host) does not run the case
                      time SECONDS: the clock of the guest stands at SECONDS since 1970: times written to files or printed
                        do not change between the runs
                      console [keep]: the minimal terminal: stdin/out of the steps are the console for isatty, ttyname,
                        the tty ioctls; /dev/console and /dev/tty are it. Its settings belong to one process (a fork is a
                        host fork); keep: to the case, every process and step sees what one of them set
                      pids: the process numbers of a step are the same in every run (100, then by the tree of forks; a
                        directory per step)
                      mount DEV DIR: a file system mounted when the machine starts (default md2 /, md0 /usr, md3 /tmp)
                      kernel, segment, ram, set, raw, proc, inode, file, text, tty, regs, dump: the memory of the machine
                        (/dev/mem, /dev/kmem, the swap partition; a crash dump of it in the case directory): the kernel's
                        tables, made by host/tools/mkmachine.py (its text: the words of each kind). Every machine has
                        its memory (without such a line the kernel's data of /wega) and in it the live process table:
                        the guest processes of the run (z8k-emu ktab.c)
                      device NAME BACKEND [excl] [console]: a device of /dev with a backend of z8k-emu (image:FILE of
                        the case directory, host:PATH, proc:CMD, console)
                      drive N FILE [ro], ud, eprom FILE TYPE ...: the floppy drives and the 8-bit part (machine_text)
  variant: N=V ...    the case runs once per variant line with that environment (default: once, none)
  expect: exit N | output contains TEXT | output is TEXT (the whole output of the last step, \n a newline) | file PATH contains TEXT (escapes as there) | file PATH same-as in/FILE|PATH | missing PATH
                      checked on the original's run
  fixed: output 'OLD' 'NEW' | file PATH 'OLD' 'NEW' | file PATH zero FROM TO
                      a quirk of the original that the sources fix under -DSHIPPED (KNOWLEDGE.md, "Quirks fixed in the
                      shipped build"): the candidates are compared with the original's result in which OLD is replaced by NEW
                      (in the output of the steps, or in the file PATH afterwards; escapes as in output is), or the bytes
                      FROM .. TO-1 of the file are 0; file PATH '' 'NEW': a file the original did not write (it stops
                      before, e.g. a crash the fix removes) with the contents NEW, mode 644; the same for every case:
                      fixed(name, data) of corpus.py (a file afterwards as the fixed program writes it)
A host candidate that always has its fixes, while the build of src/ is the original byte for byte: host_keep(dir) of
corpus.py gives what is needed of the original's files afterwards (kept with its result), and host_fixed(case, orig, host,
kept, dir) is asked only for the candidate host and only when its result differs: the name of the fixed bug when every
difference is one that this bug explains, else None (DIFF as ever). The other candidates are compared as before. The
numbers of these cases are printed by the name of the bug
Compared: per step its output (stdout, then stderr apart; after_step(argv, rc, out, err, dir) of the corpus may cut what the
original leaves undefined) and exit status, afterwards every entry of the directory: type, mode, size,
checksum, link count (not owner and times), and every file of the layer over the tree (what the steps wrote into the
tree: the tree itself never changes, z8k-emu copies on write; a removed name as a whiteout).

The files of the tree (ROOT) a run or a preparation reads through the emulator are measured (Z8K_ROOTLOG) and kept with
the result: a result or prepared input whose files have changed since is made again; the candidate's key holds them too.
ROOT_FILES and prep_files remain for files read outside the emulator.
Store (WEGA/.corpus, or CORPUS_DB): results/orig/KEY (the original's result; computed twice, kept only when both are
equal), results/ok/KEY (a candidate was identical), inputs/KEY (prepared starting files; KEY.made: the mark of this making, an
original's result of another making is made again), locks/. Every use sets the
time of an entry: host/tools/corpus_prune.py removes what a full run of checkall has not used. Keys: case (case file and in/ by names and contents) + variant +
original binary + ROOT_FILES + emulator + this runner -> original; + candidate binary + DEPENDS -> candidate. Written by rename;
one run computes a key at a time (flock).
Output: one line per differing case (with the differing lines), then per candidate "NAME [CAND]: N of M inputs identical";
exit status 1 when a case differs, an expectation fails or the original is unstable.
"""
import base64
import re
import concurrent.futures
import fcntl
import filecmp
import fnmatch
import functools
import glob
import hashlib
import importlib.util
import json
import os
import shlex
import shutil
import signal
import stat
import subprocess
import sys
import threading
import time
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(REPO, 'host', 'tools'))
import mkmachine  # noqa: E402
ROOT = os.environ.get('WEGA_ROOT') or os.environ.get('WEGA') or os.path.normpath(os.path.join(REPO, '..', 'tmp', 'wega31_root'))
EMU = os.environ.get('EMU') or os.path.join(REPO, 'host', 'z8k-emu', 'z8k-emu')
STORE = os.environ.get('CORPUS_DB') or os.path.join(REPO, '.corpus')
WORK = os.path.join(os.environ.get('CORPUS_TMP', '/tmp/wega_corpus'), 'corpusrun')
os.environ.setdefault('WEGA_ROOT', ROOT)
# every emulator writes the guest paths it looks up below its ROOT to this file of its starting directory (Z8K_ROOTLOG):
# the measured dependencies of a run or a preparation on the WEGA tree
ROOTLOG = '.z8k_rootlog'
os.environ['Z8K_ROOTLOG'] = ROOTLOG
RUNROOT = ROOT		# the tree the original and the WEGA programs of the steps run in (ROOT_ENV of the corpus, else ROOT)

_SHA = {}


def sha1file(p):
    if p not in _SHA:
        h = hashlib.sha1()
        with open(p, 'rb') as f:
            for b in iter(lambda: f.read(1 << 20), b''):
                h.update(b)
        _SHA[p] = h.hexdigest()
    return _SHA[p]


def fstate(p):
    """a file as an input of a case: its contents and its mode (the cases copy files with their mode, and listing() shows it)"""
    return '%s %o' % (sha1file(p), os.stat(p).st_mode & 0o7777)


def sha1tree(p):
    if os.path.isfile(p):
        return fstate(p)
    h = hashlib.sha1()
    for dp, dn, fn in os.walk(p):
        dn.sort()
        for f in sorted(fn):
            q = os.path.join(dp, f)
            h.update(os.path.relpath(q, p).encode() + b'\0' + (fstate(q) if os.path.isfile(q) else 'x').encode())
    return h.hexdigest()


def mix(*parts):
    return hashlib.sha1('\n'.join(parts).encode()).hexdigest()


# ---- the case -----------------------------------------------------------------------------------------------------------

class CaseError(Exception):
    pass


# the lines of the machine of a case (machine: KIND ARGS): the words of each kind, and its key: a later line of the same
# kind and key replaces the earlier one (a template's line, a line of the prefix of the corpus); () one per machine
MACHINE = {
    'user': (r'\d+ \d+$', ()),			# user UID GID
    'time': (r'\d+$', ()),				# time SECONDS
    'console': (r'(keep)?$', ()),			# console [keep]
    'pids': (r'$', ()),				# pids
    'mount': (r'\S+ /\S*$', (1,)),			# mount DEV DIR
    'device': (r'\S+ \S+:?.*$', (0,)),		# device NAME BACKEND [excl] [console]
    'drive': (r'[0-3] \S+( ro)?$', (0,)),		# drive N FILE [ro]
    'ud': (r'$', ()),				# ud
    'eprom': (r'\S+ \S+( \S+)*$', ()),		# eprom FILE TYPE [board=N] [short] [busy=S]
    # the memory of the machine (host/tools/mkmachine.py: the kernel's tables); file, text: no key, always added
    'kernel': (r'\S+$', ()),			# kernel FILE
    'segment': (r'\d+( \w+=\S+)*$', (0,)),	# segment N [base=] [limit=] [attr=]
    'ram': (r'\S+$', ()),				# ram BYTES
    'set': (r'\w+ \S+( [124])?$', (0,)),		# set SYMBOL VALUE [SIZE]
    'raw': (r'\S+ ([0-9a-fA-F]{2})+$', (0,)),	# raw ADDR HEX
    'proc': (r'\d+( \S+)*$', (0,)),		# proc PID [KEY=VALUE ...]
    'inode': (r'\S+ \d+( \S+)*$', (0, 1)),	# inode DEV NUMBER [KEY=VALUE ...]
    'file': (r'.*$', None),			# file inode=DEV:NUMBER [KEY=VALUE ...]
    'text': (r'.*$', None),			# text inode=DEV:NUMBER [KEY=VALUE ...]
    'tty': (r'\d+( \S+)*$', (0,)),			# tty N [KEY=VALUE ...]
    'regs': (r'(\w+=\S+ ?)+$', ()),		# regs NAME=VALUE ... (the registers of the dump)
    'dump': (r'\S+$', (0,)),			# dump FILE
}
BUILDER = ('kernel', 'segment', 'ram', 'set', 'raw', 'proc', 'inode', 'file', 'text', 'tty', 'regs', 'dump')


def machine_key(ws):
    if MACHINE[ws[0]][1] is None:	# never replaced
        return (ws[0], id(ws))
    return (ws[0],) + tuple(ws[1 + i] for i in MACHINE[ws[0]][1])


def machine_check(ws):
    """None, or what is wrong with the machine line ws"""
    if ws[:1] == ['drop']:
        return None if len(ws) >= 2 and ws[1] in MACHINE and MACHINE[ws[1]][1] is not None and \
            len(ws) == 2 + len(MACHINE[ws[1]][1]) else \
            'drop KIND KEY (a line of the template or the prefix)'
    if ws[:1] == ['use']:
        return 'use NAME: only in tests.txt (host/recon/casefile.py: the templates)'
    if not ws or ws[0] not in MACHINE:
        return 'unknown kind %s (%s)' % (ws[0] if ws else '', ' '.join(sorted(MACHINE)))
    if not re.match(MACHINE[ws[0]][0], ' '.join(ws[1:])):
        return 'the words of %s: %s' % (ws[0], MACHINE[ws[0]][0])
    return None


def machine_add(lines, ws):
    """the line ws to the machine lines: it replaces one of the same kind and key; drop KIND KEY removes it"""
    k = tuple(ws[1:]) if ws[0] == 'drop' else machine_key(ws)
    lines[:] = [l for l in lines if machine_key(l) != k]
    if ws[0] != 'drop':
        lines.append(ws)


def mline(case, kind):
    """the words after the kind of the machine line of kind (the first), or None"""
    for ws in case['machine']:
        if ws[0] == kind:
            return ws[1:]
    return None

# the signals of WEGA (System III) by name, and the host's number of each (z8k-emu sig.c sig_host)
WSIG = ['HUP', 'INT', 'QUIT', 'ILL', 'TRAP', 'IOT', 'EMT', 'FPE', 'KILL', 'BUS', 'SEGV', 'SYS', 'PIPE', 'ALRM', 'TERM',
        'USR1', 'USR2', 'CLD', 'PWR']


def host_signal(w):
    if w == 7:
        return signal.SIGRTMIN + 7 if hasattr(signal, 'SIGRTMIN') else signal.SIGEMT
    if w == 19 and not hasattr(signal, 'SIGPWR'):
        return signal.SIGINFO	# as the emulator on macOS
    return getattr(signal, 'SIG' + {'IOT': 'ABRT', 'CLD': 'CHLD', 'SEGV': 'SEGV'}.get(WSIG[w - 1], WSIG[w - 1]))


def wega_signal(h):
    for w in range(1, 20):
        if host_signal(w) == h:
            return w
    return h


def parse_case(text, where):
    """{'env': {..}, 'steps': [{'kind': 'step'|'host', 'argv'|'line', 'stdin', 'env'}], 'variants': [{..}], 'expect': [..]}"""
    c = {'env': {}, 'steps': [], 'variants': [], 'expect': [], 'machine': [], 'fixed': []}
    for n, line in enumerate(text.split('\n'), 1):
        line = line.rstrip()
        if not line.strip() or line.lstrip().startswith('#'):
            continue
        if ':' not in line:
            raise CaseError('%s:%d: no field' % (where, n))
        k, v = line.split(':', 1)
        k, v = k.strip(), v.strip()
        if k == 'step':
            argv = shlex.split(v)
            if not argv:
                raise CaseError('%s:%d: empty step' % (where, n))
            c['steps'].append({'kind': 'step', 'argv': argv, 'stdin': None, 'env': {}, 'signal': None, 'ops': []})
        elif k == 'host':
            c['steps'].append({'kind': 'host', 'line': v})
        elif k == 'operator':
            ws = shlex.split(v)
            op = {'at': None, 'insert': None, 'type': None}
            ok = len(ws) >= 2
            i = 2 if ws and ws[0] == 'at' else 0
            while ok and i < len(ws):
                if ws[i] == 'insert' and i + 2 < len(ws) + 0 and re.match(r'drive[0-3]$', ws[i + 1]):
                    op['insert'] = (int(ws[i + 1][5:]), ws[i + 2])
                    i += 3
                elif ws[i] == 'type' and i + 1 < len(ws):
                    op['type'] = ws[i + 1].encode('latin-1').decode('unicode_escape').encode('latin-1')
                    i += 2
                else:
                    ok = False
            if not ok or not c['steps'] or c['steps'][-1]['kind'] != 'step':
                raise CaseError("%s:%d: operator: [at 'TEXT'] [insert driveN FILE] [type 'TEXT'] (after a step)" % (where, n))
            op['at'] = ws[1] if ws[0] == 'at' else None
            c['steps'][-1]['ops'].append(op)
        elif k == 'signal':
            m = re.match(r"([A-Z0-9]+)\s+(after\s+(\d+(?:\.\d+)?)|at\s+'([^']*)'|at\s+file\s+([^\s']+)\s+'([^']*)')$", v)
            if not c['steps'] or c['steps'][-1]['kind'] != 'step':
                raise CaseError('%s:%d: signal without a step' % (where, n))
            w = m and (int(m.group(1)) if m.group(1).isdigit() else (WSIG.index(m.group(1)) + 1 if m.group(1) in WSIG
                                                                     else 0))
            if not m or not 1 <= w <= 19:
                raise CaseError("%s:%d: signal: NAME|NUMBER after SECONDS, or NAME|NUMBER at 'TEXT' | at file NAME 'TEXT' (NAME: %s)"
                                % (where, n, ' '.join(WSIG)))
            c['steps'][-1]['signal'] = (w, float(m.group(3)) if m.group(3) else None, m.group(4) or m.group(6), m.group(5))
        elif k == 'stdin':
            if not c['steps'] or c['steps'][-1]['kind'] != 'step':
                raise CaseError('%s:%d: stdin without a step' % (where, n))
            c['steps'][-1]['stdin'] = v
        elif k == 'env':
            name, _, val = v.partition('=')
            if c['steps']:
                if c['steps'][-1]['kind'] != 'step':
                    raise CaseError('%s:%d: env after a host line' % (where, n))
                c['steps'][-1]['env'][name] = val
            else:
                c['env'][name] = val
        elif k == 'variant':
            ws = shlex.split(v)
            env = [w for w in ws if re.match(r'[A-Za-z_][A-Za-z0-9_]*=', w)]
            c['variants'].append({'env': dict(w.split('=', 1) for w in env), 'words': [w for w in ws if w not in env]})
        elif k == 'expect':
            c['expect'].append(shlex.split(v))
        elif k == 'fixed':
            ws = shlex.split(v)
            if not (ws[:1] == ['output'] and len(ws) == 3 or ws[:1] == ['file'] and len(ws) == 4 and ws[2] != 'zero' or
                    ws[:1] == ['file'] and len(ws) == 5 and ws[2] == 'zero' and ws[3].isdigit() and ws[4].isdigit()):
                raise CaseError("%s:%d: fixed: output 'OLD' 'NEW' | file PATH 'OLD' 'NEW' | file PATH zero FROM TO" % (where, n))
            c['fixed'].append(ws)
        elif k == 'machine':
            ws = shlex.split(v)
            err = machine_check(ws)
            if err:
                raise CaseError('%s:%d: machine: %s' % (where, n, err))
            machine_add(c['machine'], ws)
        else:
            raise CaseError('%s:%d: unknown field %s' % (where, n, k))
    if not c['steps']:
        raise CaseError('%s: no step' % where)
    for e in c['expect']:
        ok = (e[:1] == ['exit'] and len(e) == 2) or (e[:1] == ['output'] and e[1:2] in (['contains'], ['is']) and len(e) == 3) or \
             (e[:1] == ['file'] and len(e) == 4 and e[2] in ('contains', 'same-as')) or (e[:1] == ['missing'] and len(e) == 2)
        if not ok:
            raise CaseError('%s: unknown expect %s' % (where, ' '.join(e)))
    return c


def case_hash(d):
    h = hashlib.sha1()
    for dp, dn, fn in os.walk(d):
        dn.sort()
        for f in sorted(fn):
            q = os.path.join(dp, f)
            h.update(os.path.relpath(q, d).encode() + b'\0' + fstate(q).encode() + b'\n')
    return h.hexdigest()


# ---- running ------------------------------------------------------------------------------------------------------------

# copying a file and starting a process exclude each other (ETXTBSY: a fork of another thread holds the write descriptor
# of a copy until its exec, and the exec of that copy fails). Every process start of this python process (subprocess.Popen,
# also through subprocess.run and in the modules of the corpora: corpusc.py) and every file copy (shutil.copyfile, also
# through shutil.copy, copy2, copytree) takes the lock: no place can forget it. Popen returns after the exec of the child.
SPAWN = threading.RLock()


class _SpawnPopen(subprocess.Popen):
    def __init__(self, *a, **k):
        with SPAWN:
            super().__init__(*a, **k)


subprocess.Popen = _SpawnPopen
_copyfile = shutil.copyfile


def _spawn_copyfile(*a, **k):
    with SPAWN:
        return _copyfile(*a, **k)


shutil.copyfile = _spawn_copyfile


def wait_run(md, secs=20):
    """until every emulator process of the run has ended (z8k-emu run.c: each holds a shared lock on MD/alive, a fork
    inherits it): a program that left a process in the background (uucp's uucico) is part of the result. After secs the
    processes still there are killed and named: a case that leaves a process running is wrong, not flaky."""
    f = os.path.join(md, 'alive')
    if not os.path.exists(f):
        return None
    end = time.time() + secs
    with open(f, 'rb') as fp:
        while True:
            try:
                fcntl.flock(fp, fcntl.LOCK_EX | fcntl.LOCK_NB)
                return None
            except OSError:
                if time.time() >= end:
                    break
                time.sleep(0.05)
        left = []
        for w in open(f).read().split():
            try:
                os.kill(int(w), 0)
            except (OSError, ValueError):
                continue
            left.append(int(w))
        for pid in left:
            try:
                os.kill(pid, signal.SIGKILL)
            except OSError:
                pass
        end = time.time() + 5
        while time.time() < end:
            try:
                fcntl.flock(fp, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except OSError:
                time.sleep(0.05)
    return 'processes left running after the last step: %d (killed after %d s)' % (len(left), secs)


def group_waiting(pgid):
    """every process of the process group sleeps (blocked in a system call: an open of a FIFO, a read, a wait)"""
    states = []
    if not os.path.isdir('/proc'):
        # no /proc (macOS): ps; I idle, S sleeping, T stopped; not U (uninterruptible: a program that starts waits for its pages)
        out = subprocess.run(['ps', '-A', '-o', 'pgid=,stat='], stdout=subprocess.PIPE, text=True).stdout
        for ln in out.splitlines():
            w = ln.split()
            if len(w) == 2 and w[0] == str(pgid):
                states.append(w[1][0])
        return bool(states) and all(x in 'IST' for x in states)
    for d in os.listdir('/proc'):
        if d.isdigit():
            try:
                f = open('/proc/%s/stat' % d).read()
            except OSError:
                continue
            w = f[f.rindex(')') + 2:].split()
            if int(w[2]) == pgid:
                states.append(w[0])
    return bool(states) and all(x in 'SDtT' for x in states)


def wait_blocked(p, end):
    """until the step's process group has been asleep twice 0.2 s apart (a signal then meets the program where it
    waits, not while it starts under load)"""
    calm = 0
    while time.time() < end and p.poll() is None and calm < 2:
        calm = calm + 1 if group_waiting(p.pid) else 0
        time.sleep(0.2)


def spawn_signal(args, cwd, env, stdin, timeout, sig, ops=()):
    """spawn with the operator's actions (ops: in order, each when its text has appeared in stdout or stderr after the
    one before: a disk inserted into a drive, text typed) and then a signal to the step's process group (as ^C of a terminal reaches the job): sig = (WEGA number,
    seconds or None, text or None, file or None): after the seconds, or when the text has appeared in stdout or stderr (or in the file of the case directory: a
    program that writes its readiness to a device image). Stdin (the
    file's bytes) stays open until the signal is sent: a program that reads on waits for it."""
    w, secs, text, sfile = sig or (None, None, None, None)
    ops = list(ops)
    pre = b''
    while ops and not ops[0]['at']:	# the actions when the step starts: before it starts (a disk in the drive before
        op = ops.pop(0)		# the program opens it)
        if op['insert']:
            n, f = op['insert']
            link = cwd + '.drive%d' % n
            os.symlink(os.path.join(cwd, f), link + '.new')
            os.replace(link + '.new', link)
        pre += op['type'] or b''
    with SPAWN:
        p = subprocess.Popen(args, cwd=cwd, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                             stderr=subprocess.PIPE, start_new_session=True)
    data = (stdin.read() if stdin else b'') + pre
    bufs = {p.stdout: bytearray(), p.stderr: bytearray()}
    cond = threading.Condition()

    def reader(f):
        while True:
            d = os.read(f.fileno(), 65536)
            with cond:
                if not d:
                    bufs[f] = bytes(bufs[f])
                    cond.notify_all()
                    return
                bufs[f] += d
                cond.notify_all()
    ts = [threading.Thread(target=reader, args=(f,), daemon=True) for f in bufs]
    for t in ts:
        t.start()
    try:
        p.stdin.write(data)
        p.stdin.flush()
    except BrokenPipeError:
        pass
    end = time.time() + timeout
    pos = {f: 0 for f in bufs}
    for op in ops:
        t = (op['at'] or '').encode('latin-1')
        with cond:
            def seen():
                for f in bufs:
                    i = bytes(bufs[f]).find(t, pos[f])
                    if i >= 0:
                        pos[f] = i + len(t)
                        return True
                return p.poll() is not None
            if op['at']:
                cond.wait_for(seen, max(end - time.time(), 0))
        if p.poll() is not None or time.time() >= end:
            break
        if op['insert']:	# the disk changed: the drive's link points to the new one
            n, f = op['insert']
            link = cwd + '.drive%d' % n
            os.symlink(os.path.join(cwd, f), link + '.new')
            os.replace(link + '.new', link)
        if op['type']:
            try:
                p.stdin.write(op['type'])
                p.stdin.flush()
            except BrokenPipeError:
                pass
    with cond:
        if w is None:
            pass
        elif secs is not None:
            cond.wait_for(lambda: p.poll() is not None, secs)
    if w is not None and secs is not None:
        wait_blocked(p, end)
    with cond:
        if w is None or secs is not None:
            pass
        else:
            def ready():
                if sfile:
                    try:
                        return text.encode('latin-1') in open(os.path.join(cwd, sfile), 'rb').read()
                    except OSError:
                        return False
                return any(text.encode('latin-1') in bytes(b) for b in bufs.values())
            while not cond.wait_for(lambda: p.poll() is not None or ready(), 0.05 if sfile else max(end - time.time(), 0)) \
                    and sfile and time.time() < end:
                pass
    if w is not None and secs is None and p.poll() is None and time.time() < end:	# the text is out: the program goes on (halt: who, then sleep), a signal meets it where it waits
        wait_blocked(p, min(end, time.time() + 3))
    if w is not None and p.poll() is None:
        try:
            os.killpg(p.pid, host_signal(w))
        except ProcessLookupError:
            pass
    try:
        p.stdin.close()
    except BrokenPipeError:
        pass
    try:
        p.wait(max(end - time.time(), 1))
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        p.wait()
        return -999, b'timeout\n', b''
    for t in ts:
        t.join(10)
    return p.returncode, bytes(bufs[p.stdout]), bytes(bufs[p.stderr])


def spawn(args, cwd, env, stdin=None, timeout=600, sig=None, ops=()):
    if sig or ops:
        return spawn_signal(args, cwd, env, stdin, timeout, sig, ops)
    with SPAWN:
        p = subprocess.Popen(args, cwd=cwd, env=env, stdin=stdin or subprocess.DEVNULL, stdout=subprocess.PIPE,
                             stderr=subprocess.PIPE)
    try:
        out, err = p.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        p.kill()
        p.communicate()
        return -999, b'timeout\n', b''
    return p.returncode, out, err


def joined(out, err):
    """stdout, then stderr apart (the order of the two in one pipe depends on the buffering of the C library)"""
    return out + ('-- stderr\n' + err if err else '')


def listing(d, norm=None):
    """every entry below d: type, mode, size, checksum (of the file as norm(name, data) gives it), link count"""
    out = []
    for dp, dn, fn in os.walk(d):
        dn.sort()
        for name in sorted(dn) + sorted(fn):
            p = os.path.join(dp, name)
            st = os.lstat(p)
            rel = os.path.relpath(p, d)
            if os.path.islink(p):
                out.append('l %s -> %s' % (rel, os.readlink(p)))
            elif os.path.isdir(p):
                out.append('d %o %s' % (st.st_mode & 0o7777, rel))
            elif not stat.S_ISREG(st.st_mode):	# a FIFO (a program waits at it in a case of signals): not read
                out.append('%s %o %s' % ('p' if stat.S_ISFIFO(st.st_mode) else '?', st.st_mode & 0o7777, rel))
            else:
                data = open(p, 'rb').read()
                if norm:
                    data = norm(rel, data)
                out.append('f %o %d %08x %d %s' % (st.st_mode & 0o7777, len(data), zlib.crc32(data), st.st_nlink, rel))
    return '\n'.join(out)


def layer_listing(ov, skip, norm=None):
    """the files of the layer over the tree after a case (z8k-emu Z8K_OVERLAY: what the program wrote into the tree, the
    tree itself stays as it is): type, mode, size, checksum as listing(), the names as guest paths (/etc/mnttab); a
    whiteout (.wh.NAME, a name of the tree removed) as "w PATH"; not the directories (the layer makes the ones above a
    file) and not the paths in skip (the candidate at its place in the tree: INSTALLED)"""
    out = []
    for dp, dn, fn in os.walk(ov):
        dn.sort()
        for name in sorted(fn):
            p = os.path.join(dp, name)
            rel = '/' + os.path.relpath(p, ov)
            if rel in skip or rel == '/tmp' or rel.startswith('/tmp/'):
                continue
            if name.startswith('.wh.'):
                out.append('w %s' % os.path.join(os.path.dirname(rel), name[4:]))
                continue
            st = os.lstat(p)
            if os.path.islink(p):
                out.append('l %s -> %s' % (rel, os.readlink(p)))
            elif not stat.S_ISREG(st.st_mode):
                out.append('%s %o %s' % ('p' if stat.S_ISFIFO(st.st_mode) else '?', st.st_mode & 0o7777, rel))
            else:
                data = readall(p)
                if norm:
                    data = norm(rel, data)
                out.append('f %o %d %08x %d %s' % (st.st_mode & 0o7777, len(data), zlib.crc32(data), st.st_nlink, rel))
    return '\n'.join(out)


def layer_names(ov):
    """the guest paths in the layer (files and directories, whiteouts as their names)"""
    out = set()
    for dp, dn, fn in os.walk(ov):
        for name in dn + fn:
            rel = '/' + os.path.relpath(os.path.join(dp, name), ov)
            out.add(os.path.join(os.path.dirname(rel), name[4:]) if name.startswith('.wh.') else rel)
    return out


def undeclared_writes(cfg, aliases, logf, pos, pre):
    """the guest paths the steps wrote in the tree (z8k-emu Z8K_WRITELOG, read from pos on; run_case keeps those that are
    changed at the end: tree_changed) that the case did not put into
    the layer itself before the step (ROOT_COPY, INSTALLED, a host: line) and that ROOT_WRITES of the corpus does not name
    (a path, or a directory with a trailing /); (the paths, the new position)"""
    if not os.path.exists(logf):
        return set(), pos
    with open(logf, encoding='latin-1') as f:
        f.seek(pos)
        lines = f.read().split('\n')
        pos = f.tell()
    decl = ['/' + x for x in list(getattr(cfg, 'ROOT_COPY', [])) + list(getattr(cfg, 'ROOT_WRITES', []))]
    if getattr(cfg, 'INSTALLED', False):
        decl += ['/' + a for a in aliases.values()]
    bad = set()
    for g in lines:
        g = os.path.normpath(g) if g else ''
        if not g or g in pre or any(g == d.rstrip('/') or (d.endswith('/') and g.startswith(d)) for d in decl):
            continue
        bad.add(g)
    return bad, pos


def tree_changed(ov, g):
    """whether the guest path g is changed in the tree after the run, by the layer ov over RUNROOT: a new file or directory, a
    file whose contents or mode differ from the tree's, a name of the tree removed (whiteout). A temporary file that a program
    makes and removes again, or a copy the layer took for a call that then failed, is no change"""
    lp, tp = ov + g, RUNROOT + g
    wh = os.path.join(os.path.dirname(lp), '.wh.' + os.path.basename(lp))
    if os.path.lexists(wh):
        return os.path.lexists(tp)
    if not os.path.lexists(lp):
        return False
    if not os.path.lexists(tp):
        return True
    a, b = os.lstat(lp), os.lstat(tp)
    if stat.S_IFMT(a.st_mode) != stat.S_IFMT(b.st_mode) or (a.st_mode & 0o7777) != (b.st_mode & 0o7777):
        return True
    if stat.S_ISREG(a.st_mode):
        return a.st_size != b.st_size or readall(lp) != readall(tp)
    return False


def readall(p):
    """the bytes of a file of the layer or the tree; one without a read bit for its owner (a copy keeps the mode of the
    guest: /usr/adm/wtmp) is read after giving it one for the moment"""
    try:
        with open(p, 'rb') as f:
            return f.read()
    except PermissionError:
        m = os.stat(p).st_mode
        os.chmod(p, m | 0o400)
        try:
            with open(p, 'rb') as f:
                return f.read()
        finally:
            os.chmod(p, m & 0o7777)


def _read_rootlog(p, paths):
    # not the work directories of the run themselves: a program that finds its working directory by name (find, pwd) looks up
    # the path of the case directory, which differs by side and run (orig, orig2) and is no file of the tree
    own = '/' + os.path.basename(os.path.dirname(WORK)) + '/' + os.path.basename(WORK) + '/'
    paths.update(l for l in open(p, encoding='latin-1').read().split('\n')
                 if l and not l.startswith(('/tmp/', '/dev/')) and l != '/tmp' and own not in l + '/')
    os.remove(p)


DEVTAB = os.path.join(REPO, 'host', 'z8k-emu', 'devtab.wega')
UD8 = os.path.join(REPO, 'host', 'z8k-emu', 'models', 'ud8.py')


def script_shell(prog, rd, overlay):
    """None when the program of a step (a guest path, or a path relative to the case) is a binary; else the shell that runs
    the text: as execvp() of the libc does when exec gives ENOEXEC (whichshell: the first byte # is /bin/csh, else /bin/sh)"""
    if prog.startswith('/'):
        p = overlay + prog if os.path.exists(overlay + prog) else RUNROOT + prog
    else:
        p = os.path.join(rd, prog)
    try:
        with open(p, 'rb') as f:
            m = f.read(2)
            if m == b'#!':	# the kernel runs the program named on the first line (z8k-emu do_exec): no path: /bin, then /usr/bin
                w = f.readline().decode('latin-1').split()
                if w:
                    if '/' in w[0]:
                        return w[0]
                    return '/bin/' + w[0] if os.path.exists(os.path.join(RUNROOT, 'bin', w[0])) else '/usr/bin/' + w[0]
    except OSError:
        return None
    if len(m) == 2 and m[0] not in (0xE6, 0xE7) and m != b'\x01\x07' and m != b'\x01\x08':
        return '/bin/csh' if m[:1] == b'#' else '/bin/sh'
    return None


def machine_text(cfg, case, rd, md):
    """the file machine of the run (z8k-emu Z8K_MACHINE, run.c) of the machine lines of the case: those of the emulator
    as they are (a file of the case directory by its path), and those the runner makes into device lines:
    drive N FILE [ro]   every floppy device of drive N (fd(4): minor & 3) reads and writes the image FILE (a symbolic
                        link beside the case directory: operator insert changes it); ro: the disk is write protected for
                        the 8-bit part (FORMAT, COPYDISK, W: error C3)
    ud                  /dev/ud is the 8-bit part (models/ud8.py) with the drives of the case; what the 8-bit part prints
                        on its console is recorded as part of the result
    eprom FILE TYPE [board=N] [short] [busy=S]   the EPROM programmer of the 8-bit part: the EPROM of TYPE (e2708 ..
                        e27512) in its socket is FILE (made erased when missing), the card board 1 (old) or 2 (new,
                        default), short: the card reports a short circuit, busy=S: the card works S seconds on every
                        request (WEGA waits in its read: a time for a signal)
    and those of the memory of the machine (BUILDER: host/tools/mkmachine.py makes its image in md, the dumps in rd)"""
    out = []
    build = [ws for ws in case['machine'] if ws[0] in BUILDER]
    clock = mline(case, 'time')
    try:	# every machine has its memory: the kernel's data, the live process table (z8k-emu ktab.c)
        out += mkmachine.build(build, md, RUNROOT, rd, int(clock[0]) if clock else 0)
    except mkmachine.Error as e:
        raise CaseError('machine: %s' % e)
    drives = {}
    ro = []
    eprom = []
    for ws in case['machine']:
        k = ws[0]
        if k == 'device':
            kind, _, arg = ws[2].partition(':')
            back = '%s:%s' % (kind, os.path.join(rd, arg)) if kind == 'image' else ws[2]
            out.append(' '.join(['device', ws[1], back] + ws[3:]))
        elif k == 'drive':
            n = int(ws[1])
            img = rd + '.drive%d' % n
            if os.path.lexists(img):
                os.remove(img)
            os.symlink(os.path.join(rd, ws[2]), img)
            drives[n] = img
            if ws[3:] == ['ro']:
                ro.append(n)
            out += ['device %s image:%s' % (name, img) for name in _fd_names()[n]]
        elif k == 'eprom':
            eprom = ['--eprom', os.path.join(rd, ws[1]), '--eprom-type', ws[2]]
            for w in ws[3:]:
                eprom += (['--board', w[6:]] if w.startswith('board=') else ['--short'] if w == 'short' else
                          ['--busy', w[5:]] if w.startswith('busy=') else [])
        elif k != 'ud' and k not in BUILDER:
            out.append(' '.join(ws))
    if mline(case, 'ud') is not None:
        args = ''.join(' --drive%d %s' % (n, shlex.quote(p)) for n, p in sorted(drives.items()))
        args += ''.join(' ' + shlex.quote(w) for w in eprom)
        args += ''.join(' --ro %d' % n for n in ro)
        out.append('device ud proc:%s %s%s --console %s excl console' % (sys.executable, UD8, args,
                                                                       shlex.quote(rd + '.udcon')))
    return ''.join(l + '\n' for l in out)


@functools.lru_cache(maxsize=None)
def _fd_names():
    """per drive: the names of WEGA's /dev of the floppy devices of that drive (major 1, minor & 3)"""
    names = {0: [], 1: [], 2: [], 3: []}
    last = None
    for l in open(DEVTAB).read().split('\n'):
        w = l.split()
        if len(w) == 6 and w[0][0] in 'bc':
            last = (int(w[3]), int(w[4]))
            if last[0] == 1:
                names[last[1] & 3].append(w[5])
        elif len(w) == 2 and w[0] == 'l' and last and last[0] == 1:
            names[last[1] & 3].append(w[1])
    return names


def collect_rootlog(d, extra=None):
    """the guest paths the emulators started below d (or writing to the file extra) looked up in their ROOT (the log
    files are removed); not /tmp, /dev"""
    paths = set()
    for dp, dn, fn in os.walk(d):
        if ROOTLOG in fn:
            _read_rootlog(os.path.join(dp, ROOTLOG), paths)
    if extra and os.path.exists(extra):
        _read_rootlog(extra, paths)
    return paths


_DEPMEMO = {}
_DEPLOCK = threading.Lock()


def dep_hash(root, g):
    """the state of the guest path g of the tree root: a file by its contents and mode, a directory by its names and mode,
    '-' when missing"""
    p = root + g
    try:
        st = os.stat(p)
    except OSError:
        return '-'
    k = (p, st.st_ino, st.st_mtime_ns, st.st_size, st.st_mode)
    with _DEPLOCK:
        if k in _DEPMEMO:
            return _DEPMEMO[k]
    if os.path.isdir(p):
        h = 'd%o ' % (st.st_mode & 0o7777) + hashlib.sha1('\n'.join(sorted(os.listdir(p))).encode('latin-1', 'replace')).hexdigest()
    else:
        try:
            h = fstate(p)
        except OSError:
            h = '?'
    with _DEPLOCK:
        _DEPMEMO[k] = h
    return h


def deps_of(root, paths):
    return {g: dep_hash(root, g) for g in sorted(paths)}


def deps_ok(root, deps):
    """the files of the tree a result was made from are as they were"""
    return all(dep_hash(root, g) == h for g, h in (deps or {}).items())


STAGE = threading.Lock()


def staged(cfg_name, binary, mode):
    """a native candidate as a file of its own with this mode, one per binary and mode: a hardlink to it is the program of every run.
    macOS examines the code of every new file at its first exec (some 120 ms against 6), a copy per run paid that every time.
    The links stay until the work directory goes: a program that is started while another link of its file is removed is
    killed now and then (SIGKILL, seen 1 in 5000 on macOS)"""
    st = os.stat(binary)
    name = hashlib.sha1(('%s %d %d %o' % (os.path.abspath(binary), st.st_mtime_ns, st.st_size, mode)).encode()).hexdigest()
    d = os.path.join(WORK, cfg_name, 'stage')
    path = os.path.join(d, name)
    with STAGE:
        if not os.path.exists(path):
            os.makedirs(d, exist_ok=True)
            shutil.copyfile(binary, path + '.new')
            os.chmod(path + '.new', mode)
            os.replace(path + '.new', path)
    return path


def run_case(cfg, indir, case, variant, side, binary, rd):
    """one run of the case (its starting files in indir): side 'orig', or a candidate name with its binary; the result as a
    dict of strings"""
    shutil.rmtree(rd, ignore_errors=True)
    if os.path.isdir(indir):
        shutil.copytree(indir, rd, symlinks=True)
    else:
        os.makedirs(rd)
    native = side == 'host'
    # the candidate lies beside the case directory, not in it (a program that reads its directory must not see it), under
    # every name of ALIASES (one binary, several names: mv, cp, ln)
    aliases = dict(getattr(cfg, 'ALIASES', {}))
    aliases.setdefault(cfg.PROG, cfg.ORIG)
    progdir = rd + '.prog'
    shutil.rmtree(progdir, ignore_errors=True)
    if side != 'orig':
        os.makedirs(progdir)
        if native:
            mode = stat.S_IMODE(os.stat(binary).st_mode)
            if getattr(cfg, 'INSTALLED', False) or mline(case, 'user') is not None:	# the original's mode (see below)
                mode = os.stat(os.path.join(RUNROOT, cfg.ORIG)).st_mode & 0o7777
            os.link(staged(cfg.NAME, binary, mode), os.path.join(progdir, cfg.PROG))
        else:
            with SPAWN:
                shutil.copy(binary, os.path.join(progdir, cfg.PROG))
        for a in aliases:
            if a != cfg.PROG:
                os.link(os.path.join(progdir, cfg.PROG), os.path.join(progdir, a))
        if native and hasattr(cfg, 'host_setup'):
            cfg.host_setup(progdir)
    # the layer over the tree (z8k-emu Z8K_OVERLAY): what a case writes below a directory of it stays there; a program of
    # INSTALLED lies there at its place in the tree (the candidate, under every name of ALIASES), the original in ROOT
    overlay = rd + '.overlay'
    shutil.rmtree(overlay, ignore_errors=True)
    os.makedirs(overlay)
    if getattr(cfg, 'INSTALLED', False) and side != 'orig':
        for a, path in aliases.items():
            dest = os.path.join(overlay, path)
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            os.link(os.path.join(progdir, a), dest)
        if not native:
            os.chmod(os.path.join(progdir, cfg.PROG), os.stat(os.path.join(RUNROOT, cfg.ORIG)).st_mode & 0o7777)
    for path, src in getattr(cfg, 'COMPANIONS', {}).get(side, {}).items():	# files that belong to the candidate
        dest = os.path.join(overlay, path)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copy2(os.path.join(REPO, src), dest)
        os.chmod(dest, os.stat(os.path.join(RUNROOT, path)).st_mode & 0o7777)	# the mode of the original
    for f in getattr(cfg, 'ROOT_COPY', []):	# files of the tree a case changes: a copy of its own in the layer
        dest = os.path.join(overlay, f)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copy2(os.path.join(RUNROOT, f), dest)
    # the machine of the run (z8k-emu Z8K_MACHINE, host/z8k-emu/run.c): a directory of its own per run, the description in
    # its file machine, the state the processes of the run share (dev, mounts, owners, console, kill.log, pids)
    md = rd + '.machine'
    if os.path.isdir(md):
        subprocess.run(['chmod', '-R', 'u+rwx', md], stderr=subprocess.DEVNULL)	# the trees a mount unpacked
        shutil.rmtree(md, ignore_errors=True)
    os.makedirs(md)
    env = dict(os.environ)
    env['Z8K_MACHINE'] = md
    env['Z8K_OVERLAY'] = overlay
    env['Z8K_WEGAFS'] = os.path.join(REPO, 'host', 'tools', 'wegafs.py')
    env['Z8K_KILLLOG'] = os.path.join(md, 'kill.log')	# for the host: lines: the signals to the numbers of a process table model
    env['Z8K_MOUNTS'] = os.path.join(md, 'mounts')	# for the host: lines: the table of the mounts, the trees beside it (mounts.N)
    env['Z8K_ROOTLOG'] = rd + '.rootlog'	# beside the case directory: a program that reads its directory must not see it
    env['Z8K_WRITELOG'] = rd + '.writelog'	# what the steps change in the tree (in the layer): held against ROOT_WRITES
    if os.path.exists(rd + '.writelog'):
        os.remove(rd + '.writelog')
    # CORPUS_SC_TRACE=NAME,...: the system calls of every process of the cases of these corpora (z8k-emu Z8K_SC_TRACE,
    # lines with the host pid) beside the case directory, rd.sctrace; for a case that fails only under load (checkall)
    if getattr(cfg, 'NAME', None) in os.environ.get('CORPUS_SC_TRACE', '').split(','):
        env['Z8K_SC_TRACE'] = rd + '.sctrace'
        if os.path.exists(rd + '.sctrace'):
            os.remove(rd + '.sctrace')
    wpos, undecl = 0, set()
    pre = layer_names(overlay)	# what the case has put into the layer before a step
    if mline(case, 'user') is not None and side != 'orig':	# the user model: the candidate belongs to root as the original in
        cand = os.path.join(progdir, cfg.PROG)	# the tree does, with the original's mode (its set-user-id bit: mv, rmdir; the
        if not native:
            os.chmod(cand, os.stat(os.path.join(RUNROOT, cfg.ORIG)).st_mode & 0o7777)	# build does not set it)
        st = os.stat(cand)
        with open(os.path.join(md, 'owners'), 'a') as f:
            f.write('%d %d 0 0\n' % (st.st_dev, st.st_ino))
    with open(os.path.join(md, 'machine'), 'w') as f:	# every case on a machine: WEGA's /dev, never the host's
        f.write(machine_text(cfg, case, rd, md))
    if getattr(cfg, 'IN_TMP', False):	# the case directory is /tmp/NAME of the guest (pwd works: z8k-emu, Z8K_TMPDIR)
        env['Z8K_TMPDIR'] = os.path.dirname(rd)
    else:	# the guest /tmp of this run only: the process numbers are the same in every run (pids), so the temporary names
        td = rd + '.gtmp'	# of the programs (cc.100.s) would be the same in parallel runs that share a /tmp
        shutil.rmtree(td, ignore_errors=True)
        os.makedirs(td)
        env['Z8K_TMPDIR'] = td
    if os.path.exists(rd + '.rootlog'):
        os.remove(rd + '.rootlog')
    env.pop('TZ', None)
    env['LC_ALL'] = 'C'
    genv = dict(case['env'])
    genv.update(variant['env'])
    res = {'steps': []}
    for i, st in enumerate(case['steps']):
        if st['kind'] == 'host':
            e = dict(env)
            e['WEGA_ROOT'] = ROOT
            e['WEGA_HOST'] = os.path.join(REPO, 'host')	# the tools of the repository (e.g. $WEGA_HOST/tools/udosfs.py)
            e['TZ'] = 'Europe/Berlin'	# the zone the dates of the cases (touch -d without UTC, ls output) are written for
            if sys.platform == 'darwin':	# GNU touch -d and stat -c for the host steps
                e['PATH'] = os.path.join(REPO, 'host', 'tools', 'shim') + os.pathsep + e.get('PATH', os.defpath)
            rc, out, err = spawn(['sh', '-c', 'umask 022; ' + st['line']], rd, e)
            res['steps'].append('host %d: exit=%d\n%s' % (i, rc, joined(out.decode('latin-1'), err.decode('latin-1'))))
            continue
        argv = []
        for w in st['argv']:
            if w == '$V':
                argv += variant['words']
            elif any(c in w for c in '*?['):	# a pattern is expanded in the case directory as the shell does it
                m = sorted(os.path.relpath(x, rd) for x in glob.glob(os.path.join(rd, w)))
                argv += m or [w]
            else:
                argv.append(w)
        senv = dict(genv)
        senv.update(st['env'])
        if argv[0] in aliases and native:
            e = dict(env)
            e.update(senv)
            he = getattr(cfg, 'HOST_ENV', {})
            e.update(he(ROOT) if callable(he) else he)
            args = [os.path.join(progdir, argv[0])] + argv[1:]
        else:
            if argv[0] in aliases:
                prog = '/' + aliases[argv[0]] if side == 'orig' else os.path.relpath(os.path.join(progdir, argv[0]), rd)
            elif argv[0].startswith('/'):
                prog = argv[0]		# a program of the tree by its path (e.g. /usr/bin/dosls)
            else:
                prog = '/bin/' + argv[0]
            args = [EMU]
            for k, v in senv.items():
                args += ['-e', '%s=%s' % (k, v)]
            shell = script_shell(prog, rd, overlay)
            if shell:	# a shell script: the shell runs it as execvp() does when exec fails (# first: csh), $0 the name
                args += ['-r', RUNROOT, '-0', os.path.basename(shell), shell, prog] + argv[1:]
            else:
                args += ['-r', RUNROOT, '-0', argv[0], prog] + argv[1:]	# argv[0] the word, as the shell gives it
            e = dict(env)
            if mline(case, 'pids') is not None:	# pids: the guest's process numbers of a step are the same in every run (the
                pd = os.path.join(md, 'pids.%d' % i)	# machine's pids: 100, then by the tree of forks), a directory per step: the link pids
                os.makedirs(pd)	# points to it (a process of an earlier step still running keeps the directory it began with: run.c). Only for the
                ln = os.path.join(md, 'pids.link')	# corpora that need it (passwd's salt, the model of the process table): the names of
                os.symlink(os.path.basename(pd), ln)	# temporary files (/tmp/cc.100.s) are then the same in every run, and runs that share
                os.replace(ln, os.path.join(md, 'pids'))	# a /tmp (IN_TMP) clash
        args = ['sh', '-c', 'umask 022; exec "$@"', 'sh'] + args	# every step with umask 022 (the modes of new files)
        pre = layer_names(overlay)	# what the case has put into the layer up to here
        fin = open(os.path.join(rd, st['stdin']), 'rb') if st['stdin'] else None
        try:
            rc, out, err = spawn(args, rd, e, fin, getattr(cfg, 'TIMEOUT', 600), st.get('signal'),
                                 st.get('ops', ()))
            if rc < 0 and rc != -999:	# killed by a signal: its WEGA number (the host's numbers differ)
                rc = -wega_signal(-rc)
        finally:
            if fin:
                fin.close()
        out, err = out.decode('latin-1'), err.decode('latin-1')
        if hasattr(cfg, 'after_step'):
            out, err = cfg.after_step(argv, rc, out, err, rd)
        text = joined(out, err)
        norm = getattr(cfg, 'normalize', None)
        if norm:
            text = norm('output', text)
        bad, wpos = undeclared_writes(cfg, aliases, rd + '.writelog', wpos, pre)
        undecl |= bad
        if getattr(cfg, 'RC_UNDEFINED', False) and rc >= 0:	# main of the original ends without exit: its status is a register left over
            res['steps'].append('step %d %s: exit=undefined\n%s' % (i, argv[0], text))
        else:
            res['steps'].append('step %d %s: exit=%d\n%s' % (i, argv[0], rc, text))
    left = wait_run(md)
    if left:
        res['steps'].append(left)
    bad, wpos = undeclared_writes(cfg, aliases, rd + '.writelog', wpos, pre)
    undecl |= bad
    if os.path.exists(rd + '.udcon'):	# what the 8-bit part printed on its console
        res['steps'].append('8-bit console:\n' + open(rd + '.udcon', encoding='latin-1').read())
        os.remove(rd + '.udcon')
    used = collect_rootlog(rd, rd + '.rootlog')
    res['tree'] = listing(rd, getattr(cfg, 'normalize', None))
    lay = layer_listing(overlay, ({'/' + a for a in aliases.values()} if getattr(cfg, 'INSTALLED', False) and side != 'orig' else set())
                        | {'/' + p for p, src in getattr(cfg, 'COMPANIONS', {}).get(side, {}).items()	# a companion only
                           if os.path.isfile(os.path.join(overlay, p))	# as copied: removed or replaced, it shows as
                           and filecmp.cmp(os.path.join(overlay, p), os.path.join(REPO, src), shallow=False)},	# the original's
                        getattr(cfg, 'normalize', None))
    if lay:	# what the steps wrote into the tree: compared as the files of the case directory
        res['tree'] += ('\n' if res['tree'] else '') + '--- the tree (layer) ---\n' + lay
    undecl = {g for g in undecl if tree_changed(overlay, g)}	# what the tree holds changed at the end, not every call
    if undecl:
        res['undeclared'] = sorted(undecl)
    res['deps'] = deps_of(RUNROOT, used)
    if not native:
        shutil.rmtree(progdir, ignore_errors=True)
    return res


def check_expect(case, res, rd):
    bad = []
    if res.get('undeclared'):	# a write into the tree the case does not name: a side effect nobody described
        bad.append('writes into the tree not declared (ROOT_WRITES of corpus.py, or a file the case puts there): %s'
                   % ' '.join(res['undeclared']))
    last = [s for s in res['steps'] if s.startswith('step ')]
    for e in case['expect']:
        if e[0] == 'exit':
            if not last or not last[-1].split('\n', 1)[0].endswith('exit=%s' % e[1]):
                bad.append('exit %s' % e[1])
        elif e[0] == 'output' and e[1] == 'is':	# the whole output of the last step; \n is a newline
            want = e[2].encode('latin-1').decode('unicode_escape')
            if not last or last[-1].split('\n', 1)[1] != want:
                bad.append('output is %s (got %s)' % (e[2], repr(last[-1].split('\n', 1)[1][:300]) if last else 'no step'))
        elif e[0] == 'output':
            if not any(e[2] in s for s in res['steps']):
                bad.append('output contains %s (got %s)' % (e[2], repr('\n'.join(res['steps'])[-300:])))
        elif e[0] == 'file':
            p = os.path.join(rd, e[1])
            if not os.path.isfile(p):
                bad.append('file %s (missing)' % e[1])
            elif e[2] == 'contains':	# \n, \t, \ooo, \xNN as in output is
                if e[3].encode('latin-1').decode('unicode_escape').encode('latin-1') not in open(p, 'rb').read():
                    bad.append('file %s contains %s' % (e[1], e[3]))
            else:
                if case.get('_dir') and e[3].startswith('in/'):	# a starting file of a hand-written case
                    ref = os.path.join(case['_dir'], e[3])
                else:	# another file of the directory after the run
                    ref = os.path.join(rd, e[3])
                if not os.path.isfile(ref) or open(ref, 'rb').read() != open(p, 'rb').read():
                    bad.append('file %s same-as %s' % (e[1], e[3]))
        elif e[0] == 'missing':
            if os.path.lexists(os.path.join(rd, e[1])):
                bad.append('missing %s' % e[1])
    return bad


def _esc(t):
    return t.encode('latin-1').decode('unicode_escape')


def fixed_result(cfg, case, res, rd):
    """the original's result as the program with its quirks fixed (-DSHIPPED) gives it: the fixed: lines of the case and
    fixed() of corpus.py; (result or None, [the fixed: lines that change nothing])"""
    hook = getattr(cfg, 'fixed', None)
    if not case['fixed'] and not hook:
        return None, []
    stale = []
    steps = list(res['steps'])
    for f in case['fixed']:
        if f[0] == 'output':
            old, new = _esc(f[1]), _esc(f[2])
            if not any(old in s for s in steps):
                stale.append(' '.join(f))
            steps = [s.replace(old, new) for s in steps]
    files = {}
    create = {}	# file PATH '' 'NEW': written into rd for the listing, removed afterwards
    for f in case['fixed']:
        if f[0] == 'file' and f[2] == '':
            if os.path.lexists(os.path.join(rd, f[1])) or f[1] in create:
                stale.append(' '.join(f))
            else:
                create[f[1]] = _esc(f[3]).encode('latin-1')
    for f in case['fixed']:
        if f[0] != 'file' or f[2] == '':
            continue
        p = os.path.join(rd, f[1])
        data = open(p, 'rb').read() if os.path.isfile(p) else create.get(f[1])
        if f[2] == 'zero':
            a, b = int(f[3]), int(f[4])
            op = (lambda d, a=a, b=b: d[:a] + bytes(len(d[a:b])) + d[b:])
            if data is None or len(data) < b or not any(data[a:b]):
                stale.append(' '.join(f))
        else:
            old, new = _esc(f[2]).encode('latin-1'), _esc(f[3]).encode('latin-1')
            op = (lambda d, old=old, new=new: d.replace(old, new))
            if data is None or old not in data:
                stale.append(' '.join(f))
        files.setdefault(f[1], []).append(op)
    norm = getattr(cfg, 'normalize', None)

    def fix(rel, data):
        if norm:
            data = norm(rel, data)
        if hook:
            data = hook(rel, data)
        for op in files.get(rel, []):
            data = op(data)
        return data
    made = []
    try:
        for rel, data in sorted(create.items()):
            p = os.path.join(rd, rel)
            with open(p, 'wb') as fh:
                fh.write(data)
            os.chmod(p, 0o644)
            made.append(p)
        r = {'steps': steps, 'tree': listing(rd, fix)}
    finally:
        for p in made:
            os.unlink(p)
    lay = layer_listing(rd + '.overlay', set(), fix)	# the original's side: the candidate is not in its layer
    if lay:
        r['tree'] += ('\n' if r['tree'] else '') + '--- the tree (layer) ---\n' + lay
    return (r if r != {'steps': res['steps'], 'tree': res['tree']} else None), stale


def explain(r1, r2, n=12):
    import difflib
    out = []
    a = '\n'.join(r1['steps']) + '\n--tree--\n' + r1['tree']
    b = '\n'.join(r2['steps']) + '\n--tree--\n' + r2['tree']
    dl = [l for l in difflib.unified_diff(a.split('\n'), b.split('\n'), lineterm='', n=0) if l[:1] in '-+' and l[:3] not in ('---', '+++')]
    out.append(' | '.join(dl[:n]) + (' ...' if len(dl) > n else ''))
    d1, d2 = r1.get('deps') or {}, r2.get('deps') or {}
    if d1 != d2:	# the files of the tree the runs read differ (the measured dependencies)
        out[0] += ' | deps differ: ' + ' '.join(sorted(set(d1) ^ set(d2))[:8])
    for k in sorted(set(r1) | set(r2)):	# another field (the undeclared writes)
        if k not in ('steps', 'tree', 'deps') and r1.get(k) != r2.get(k):
            out[0] += ' | %s: %r | %r' % (k, r1.get(k), r2.get(k))
    return out


# ---- the store ----------------------------------------------------------------------------------------------------------
# The keys hold every input file by its contents and its mode (fstate): the cases copy their files with the mode and
# listing() shows it, so a tree whose modes differ (a snapshot by git archive: 664; one by tar of the working tree: the
# modes there) must not reuse the results of the other (found 2026-11-21: cchain, scchain [host] against [wega] from the store).

def store_path(kind, key):
    return os.path.join(STORE, 'results', kind, key[:2], key)


def store_read(kind, key):
    try:
        with open(store_path(kind, key), 'rb') as f:
            os.utime(store_path(kind, key))
            return json.loads(zlib.decompress(f.read()))
    except (OSError, ValueError, zlib.error):
        return None


def store_write(kind, key, obj):
    p = store_path(kind, key)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    tmp = '%s.tmp%d.%d' % (p, os.getpid(), threading.get_ident())
    with open(tmp, 'wb') as f:
        f.write(zlib.compress(json.dumps(obj).encode(), 6))
    os.replace(tmp, p)


class KeyLock:
    def __init__(self, key):
        d = os.path.join(STORE, 'locks')
        os.makedirs(d, exist_ok=True)
        self.f = open(os.path.join(d, key), 'w')

    def __enter__(self):
        fcntl.flock(self.f, fcntl.LOCK_EX)
        return self

    def __exit__(self, *a):
        self.f.close()


# ---- the corpus ---------------------------------------------------------------------------------------------------------

def load(name):
    d = name if os.path.isdir(name) and os.path.exists(os.path.join(name, 'corpus.py')) else os.path.join(REPO, 'compare', name)
    spec = importlib.util.spec_from_file_location('corpus_' + os.path.basename(d), os.path.join(d, 'corpus.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.DIR = d
    return m


def cases(cfg):
    out = []
    cd = os.path.join(cfg.DIR, 'cases')
    if os.path.isdir(cd):
        for n in sorted(os.listdir(cd)):
            if os.path.isfile(os.path.join(cd, n, 'case')):
                out.append((n, os.path.join(cd, n)))
    return out


_VALID = set()	# prepared inputs checked in this run


class Generated:
    """a derived case: its name, the source files it is made from, the preparation prep(src, work) -> base or None (made with
    the original tools; None: the original cannot make it, the case is skipped), the text of the case"""

    def __init__(self, cfg, name, src, sources, prep, text, prep_files=()):
        self.cfg, self.name, self.src, self.sources, self.prep, self.text = cfg, name, src, sources, prep, text
        self.prep_files = prep_files
        self._key = None

    def key(self):
        if self._key is None:
            pr = self.prep
            if pr is None:
                pn = 'none'
            elif hasattr(pr, 'func'):	# functools.partial: the function and its arguments (no addresses)
                pn = '%s %r %r' % (pr.func.__name__, pr.args, sorted(pr.keywords.items()))
            else:
                pn = pr.__name__
            parts = ['in', pn, 'src ' + (os.path.basename(self.src) if self.src else '-'), sha1file(EMU)]	# which file of the directory the case is made from
            parts += [os.path.basename(f) + ' ' + fstate(f) for f in sorted(self.sources)]
            parts += [f + ' ' + sha1tree(os.path.join(ROOT, f)) for f in self.prep_files if os.path.exists(os.path.join(ROOT, f))]
            self._key = mix(*parts)
        return self._key

    def indir(self):
        """the prepared starting files in the store (made when missing), or None when the original cannot make them"""
        k = self.key()
        d = os.path.join(STORE, 'inputs', k[:2], k)
        r = self._valid(d)
        if r is not False:
            return r
        with KeyLock('in' + k):
            r = self._valid(d)
            if r is not False:
                return r
            for old in (d, d + '.skip'):	# made from files of the tree that have changed since (rare: the tree is fixed)
                if os.path.isdir(old):
                    gone = '%s.old%d.%d' % (old, os.getpid(), threading.get_ident())
                    os.rename(old, gone)
                    shutil.rmtree(gone, ignore_errors=True)
                elif os.path.exists(old):
                    os.remove(old)
            tmp = '%s.tmp%d.%d' % (d, os.getpid(), threading.get_ident())
            shutil.rmtree(tmp, ignore_errors=True)
            os.makedirs(tmp)
            r = self.prep(self.src, tmp) if self.prep else True
            deps = json.dumps(deps_of(ROOT, collect_rootlog(tmp)))
            if r is None:
                shutil.rmtree(tmp, ignore_errors=True)
                with open(d + '.skip', 'w') as f:
                    f.write(deps)
                return None
            with open(d + '.deps.tmp', 'w') as f:
                f.write(deps)
            os.replace(d + '.deps.tmp', d + '.deps')
            with open(d + '.made.tmp', 'w') as f:	# which making of the input it is: an archive holds the time it was made
                f.write(os.urandom(8).hex())
            os.replace(d + '.made.tmp', d + '.made')
            os.replace(tmp, d)
            return d

    def _valid(self, d):
        """d when the prepared input is there and its files of the tree are unchanged, None for a valid skip, else False"""
        for p, val in ((d, d), (d + '.skip', None)):
            if os.path.exists(p):
                if p in _VALID:
                    return val
                dp = d + '.deps' if val else p
                try:
                    deps = json.loads(open(dp).read() or '{}')
                except (OSError, ValueError):
                    return False
                if deps_ok(ROOT, deps):
                    _VALID.add(p)
                    try:	# used: the time of use (host/tools/corpus_prune.py keeps what a run has used)
                        os.utime(p)
                    except OSError:
                        pass
                    return val
                return False
        return False


def made_of(indir):
    """the mark of a prepared input (None: a case of the corpus itself, or made before there were marks): a result of the
    original counts only for the making of the input it ran on"""
    try:
        return open(indir + '.made').read()
    except OSError:
        return None


class Gen:
    """what a generator of corpus.py gets: the sources of the tree and how a case is made of them"""

    def __init__(self, cfg):
        self.cfg = cfg

    def c_sources(self):
        import corpusc
        return corpusc.c_sources()

    def dir_files(self, src):
        """the files git knows in the directory of src (what corpusc.copy_dir copies)"""
        import corpusc
        d = os.path.dirname(src)
        names = corpusc.dir_names(d)
        names = os.listdir(d) if names is None else sorted(names)
        return [os.path.join(d, f) for f in names if os.path.isfile(os.path.join(d, f))]

    def name(self, src):
        return os.path.relpath(src, REPO)

    def case(self, src, prep, text, prep_files=(), name=None, sources=None):
        """a case made from the file src of the tree (with the files of its directory), or with src None from nothing
        (an empty directory; name needed); sources: the files the preparation reads, when not those of src's directory
        (cases with the same preparation and sources share one prepared directory)"""
        if sources is None:
            sources = self.dir_files(src) if src else []
        return Generated(self.cfg, name or self.name(src), src, sources, prep, text, prep_files)


HOST_TOOLS = ('dcpimg.py', 'udosfs.py', 'wegafs.py', 'mkmachine.py', 'kernel_layout.json', 'sout.py')	# what the host: lines of the cases run (WEGA_HOST/tools)


def runner_key():
    """the runner and the tools of the cases' host: lines: a change of one of them makes the stored results stale"""
    tools = [sha1file(os.path.join(REPO, 'host', 'tools', t)) for t in HOST_TOOLS if os.path.exists(os.path.join(REPO, 'host', 'tools', t))]
    return mix(sha1file(os.path.abspath(__file__)), *tools)


def model_key(case):
    """the model of /dev/ud (ud8.py) is part of a case that names a device: a change of it makes those results stale"""
    return [sha1file(UD8)] if mline(case, 'ud') is not None and os.path.exists(UD8) else []


def main():
    os.umask(0o022)	# the modes of the starting files and of the files of the steps do not depend on the caller (checkall: 002)
    # the steps start as from a terminal: INT and QUIT at their default, whatever the runner inherits (a corpus started
    # with & by a shell script has them ignored, and an ignored signal stays ignored through exec, for the guest too)
    signal.signal(signal.SIGINT, signal.default_int_handler)
    signal.signal(signal.SIGQUIT, signal.SIG_DFL)
    # HUP: nohup leaves it ignored, and the steps would not die by it (the case signal of cas waited for ever). A handler of
    # the runner that does nothing: the runner lives on when the terminal goes, and exec gives the steps the default
    signal.signal(signal.SIGHUP, lambda s, f: None)
    signal.pthread_sigmask(signal.SIG_SETMASK, [])	# and no blocked signal (QUIT may come blocked): the threads and
    # the steps inherit the mask
    a = sys.argv[1:]
    cands_only = None
    keep = nocache = show = False
    filt = None
    while a and a[0].startswith('-'):
        o = a.pop(0)
        if o == '-c':
            cands_only = a.pop(0).split(',')
        elif o == '-k':
            keep = True
        elif o == '-f':
            filt = a.pop(0)
        elif o == '--nocache':
            nocache = True
        elif o == '--show':
            show = True
        else:
            print(__doc__)
            return 2
    nocache = nocache or bool(os.environ.get('CORPUS_NOCACHE'))
    cfg = load(a[0])
    cands = {}
    for c, p in cfg.CANDIDATES.items():
        if show or (cands_only and c not in cands_only):
            continue
        path = os.environ.get('CORPUS_BIN_' + c.upper()) or os.path.join(REPO, p)
        if not os.path.exists(path):
            print('%s: %s (%s) not built' % (cfg.NAME, path, c))
            return 1
        cands[c] = path
    global RUNROOT
    if getattr(cfg, 'ROOT_ENV', None):
        RUNROOT = os.environ.get(cfg.ROOT_ENV)
        if not RUNROOT or not os.path.isdir(RUNROOT):
            print('%s: the tree of the original (%s) is not set' % (cfg.NAME, cfg.ROOT_ENV))
            return 1
    # corpus.py too: its normalize() and after_step() shape the stored result (a change of them made stored results stale)
    base = [fstate(os.path.join(RUNROOT, cfg.ORIG)), sha1file(EMU), runner_key(), sha1file(os.path.abspath(cfg.__file__))]
    base += [f + ' ' + (sha1tree(os.path.join(RUNROOT, f)) if os.path.exists(os.path.join(RUNROOT, f)) else 'missing')
             for f in getattr(cfg, 'ROOT_FILES', [])]
    work = os.path.join(WORK, cfg.NAME)
    shutil.rmtree(work, ignore_errors=True)
    os.makedirs(work)
    jobs = []
    for cname, cdir in cases(cfg):
        if filt and filt not in cname:
            continue
        try:
            case = parse_case(open(os.path.join(cdir, 'case')).read(), os.path.join(cdir, 'case'))
        except CaseError as e:
            print('CASE %s' % e)
            return 1
        case['_dir'] = cdir
        ch = case_hash(cdir)
        indir = os.path.join(cdir, 'in')
        for vi, var in enumerate(case['variants'] or [{'env': {}, 'words': []}]):
            jobs.append((cname, (lambda d=indir: d), case, vi, var, mix(*([ch, json.dumps(var, sort_keys=True)] + model_key(case) + base))))
    if hasattr(cfg, 'generate'):
        gen = Gen(cfg)
        for g in cfg.generate(gen):
            if filt and filt not in g.name:
                continue
            try:
                case = parse_case(g.text, '%s (generated)' % g.name)
            except CaseError as e:
                print('CASE %s' % e)
                return 1
            case['_dir'] = None
            pkey = g.key()
            ch = mix(pkey, g.text)
            for vi, var in enumerate(case['variants'] or [{'env': {}, 'words': []}]):
                jobs.append((g.name, g.indir, case, vi, var, mix(*([ch, json.dumps(var, sort_keys=True)] + model_key(case) + base))))
    if show:
        def show_one(job):	# the text of one case; the cases run in parallel, printed in their order
            cname, getin, case, vi, var, okey = job
            out = []
            vt = ' '.join(['%s=%s' % kv for kv in var['env'].items()] + var['words'])
            indir = getin()
            out.append('=== %s%s' % (cname, ' [%s]' % vt if vt else ''))
            if indir is None:
                out.append('    skipped: the original tools cannot prepare it')
                return out
            rdir = os.path.join(work, 'show', '%s.%d' % (cname.replace('/', '_'), vi))
            r = run_case(cfg, indir, case, var, 'orig', None, rdir)
            for st in r['steps']:
                out.append('    ' + st.rstrip('\n').replace('\n', '\n    '))
            out.append('    files afterwards:\n      ' + (r['tree'].replace('\n', '\n      ') or '(none)'))
            bad = check_expect(case, r, rdir)
            out.append('    expectations: ' + ('FAILED: ' + '; '.join(bad) if bad else 'all hold (%d)' % len(case['expect'])))
            fx, stale = fixed_result(cfg, case, r, rdir)
            if fx:	# what the candidates are compared with
                out.append('    with the quirks fixed:')
                for st in fx['steps']:
                    out.append('    ' + st.rstrip('\n').replace('\n', '\n    '))
                out.append('    files afterwards, fixed:\n      ' + (fx['tree'].replace('\n', '\n      ') or '(none)'))
            if stale:
                out.append('    fixed: FAILED: ' + '; '.join(stale))
            shutil.rmtree(rdir, ignore_errors=True)
            return out
        n = int(os.environ.get('JOBS') or max(1, (os.cpu_count() or 2) - 1))
        with concurrent.futures.ThreadPoolExecutor(n) as ex:
            for out in ex.map(show_one, jobs):
                print('\n'.join(out), flush=True)
        return 0
    t0 = time.monotonic()
    same = {c: 0 for c in cands}
    bad = []
    skipped = []
    native_na = {}	# per candidate: the cases with user: and those of NATIVE_NA (not for a native program)
    known = {}	# the cases of the host candidate whose difference host_fixed() of corpus.py explains: label -> the reason
    fixed_cases = []	# the cases compared with the original's result with its quirks fixed (fixed:, fixed())

    def one(job):
        cname, getin, case, vi, var, okey = job
        vt = ' '.join(['%s=%s' % kv for kv in var['env'].items()] + var['words'])
        label = cname + ('[%s]' % vt if vt else '')
        base = '%s.%d' % (cname.replace('/', '_'), vi)
        # every side runs in a directory of the same name (WORK/NAME/SIDE/CASE.N): a program that writes its working
        # directory or leftover memory holding it (tar) gives the same bytes on every side
        rd = lambda side: os.path.join(work, side, base)
        msgs = []
        def cached():
            r = None if nocache else store_read('orig', okey)
            return r if r is not None and deps_ok(RUNROOT, r.get('deps')) else None
        def original(indir):
            """runs the original twice and keeps its result; a text when it is unstable"""
            ra = run_case(cfg, indir, case, var, 'orig', None, rd('orig'))
            rb = run_case(cfg, indir, case, var, 'orig', None, rd('orig2'))
            if ra != rb:
                return 'UNSTABLE original: ' + explain(ra, rb)[0]
            shutil.rmtree(rd('orig2'), ignore_errors=True)
            r1 = ra
            r1['expect'] = check_expect(case, ra, rd('orig'))
            fx, stale = fixed_result(cfg, case, ra, rd('orig'))
            if fx:
                r1['fixed'] = fx
            if hasattr(cfg, 'host_keep'):
                r1['keep'] = cfg.host_keep(rd('orig'))
            if stale:	# a fixed: line that finds nothing of the original's result to fix
                r1['expect'] = r1['expect'] + ['fixed: %s not in the result' % s for s in stale]
            r1['made'] = made_of(indir)
            store_write('orig', okey, r1)
            return r1
        r1 = cached()
        if r1 is None:
            with KeyLock(okey):
                r1 = cached()
                if r1 is None:
                    indir = getin()
                    if indir is None:
                        return label, None, {}
                    r1 = original(indir)
                    if isinstance(r1, str):
                        return label, [r1], {c: False for c in cands}
        if r1.get('expect'):
            msgs.append('EXPECT failed on the original: ' + '; '.join(r1['expect']))
        if r1.get('fixed'):
            fixed_cases.append(label)
        res = {}
        for c, path in cands.items():
            if c == 'host' and (mline(case, 'user') is not None or	# a native program runs as the host user: user: is the emulator's
                                any(fnmatch.fnmatchcase(cname, p) for p in getattr(cfg, 'NATIVE_NA', ()))):
                res[c] = 'n/a'
                continue
            ckey = mix(okey, json.dumps(r1.get('deps', {}), sort_keys=True), sha1file(path),
                       *[sha1tree(os.path.join(REPO, d)) for d in getattr(cfg, 'DEPENDS', {}).get(c, [])],
                       *[sha1tree(os.path.join(REPO, d)) for d in sorted(getattr(cfg, 'COMPANIONS', {}).get(c, {}).values())])
            ok = None if nocache else store_read('ok', ckey)
            if isinstance(ok, dict) and deps_ok(RUNROOT, ok.get('deps')):
                res[c] = not msgs
                if ok.get('known'):
                    known[label] = ok['known']
                continue
            indir = getin()
            if indir is None:
                return label, None, {}
            if r1.get('made') != made_of(indir):	# the input was made again since the original ran (corpus_prune.py took it away): other times in it
                with KeyLock(okey):
                    r1 = cached()
                    if r1 is None or r1.get('made') != made_of(indir):
                        r1 = original(indir)
                if isinstance(r1, str):
                    return label, [r1], {c: False for c in cands}
            r2 = run_case(cfg, indir, case, var, c, path, rd(c))
            r1c = r1.get('fixed') or {'steps': r1['steps'], 'tree': r1['tree']}
            if r1c == {'steps': r2['steps'], 'tree': r2['tree']}:
                store_write('ok', ckey, {'deps': r2['deps']})
                res[c] = not msgs
                if not keep:
                    shutil.rmtree(rd(c), ignore_errors=True)
                continue
            why = None
            if c == 'host' and hasattr(cfg, 'host_fixed'):
                why = cfg.host_fixed(cname, r1c, r2, r1.get('keep'), rd(c))
            if why:
                store_write('ok', ckey, {'deps': r2['deps'], 'known': why})
                known[label] = why
                res[c] = not msgs
                if not keep:
                    shutil.rmtree(rd(c), ignore_errors=True)
            else:
                res[c] = False
                msgs.append('[%s] %s' % (c, explain(r1c, {'steps': r2['steps'], 'tree': r2['tree']})[0]))
        if not keep:
            shutil.rmtree(rd('orig'), ignore_errors=True)
        return label, msgs, res

    n = int(os.environ.get('JOBS') or max(1, (os.cpu_count() or 2) - 1))
    # a long corpus asks for more jobs (JOBS of its corpus.py): at least that many, also when checkall gives 2
    n = max(n, getattr(cfg, 'JOBS', 0))
    with concurrent.futures.ThreadPoolExecutor(n) as ex:
        for label, msgs, res in ex.map(one, jobs):
            if msgs is None:
                skipped.append(label)
                continue
            for c, ok in res.items():
                if ok == 'n/a':
                    native_na[c] = native_na.get(c, 0) + 1
                elif ok:
                    same[c] += 1
            if msgs:
                bad.append(label)
                print('DIFF %s: %s' % (label, '\n    '.join(msgs)), flush=True)
    if known:
        n = {}
        for why in known.values():
            n[why] = n.get(why, 0) + 1
        print('%s [host]: bugs of the original fixed in the host program, checked by host_fixed(): %s' % (
            cfg.NAME, ', '.join('%s %d' % kv for kv in sorted(n.items()))), flush=True)
    for c in cands:
        na = native_na.get(c, 0)
        print('%s [%s]: %d of %d inputs identical (%d sources skipped%s%s)' % (
            cfg.NAME, c, same[c], len(jobs) - len(skipped) - na, len(skipped),
            ', %d not for a native program (user:, NATIVE_NA)' % na if na else '',
            ', %d against the original with its quirks fixed' % len(fixed_cases) if fixed_cases else ''), flush=True)
    print('TIME %-8s wall %7.1f   %d cases' % (cfg.NAME, time.monotonic() - t0, len(jobs)))
    return 1 if bad or any(same[c] != len(jobs) - len(skipped) - native_na.get(c, 0) for c in cands) else 0


if __name__ == '__main__':
    sys.exit(main())
