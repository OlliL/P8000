#!/usr/bin/env python3
"""wlog.py NAME N COMMAND... - run a tool of wbin.sh and write what it read and wrote to the build log (WBIN_LOG).

The scripts of wbin.sh call it when WBIN_LOG is set: `exec ${WBIN_LOG:+python3 wlog.py NAME N} EMU -r ROOT /bin/NAME "$@"`;
N is the number of words of COMMAND before the arguments of the caller. One JSON line per call:
  {"tool": NAME, "cwd": DIR, "args": [...], "rc": STATUS,
   "in": {path: sha1}  the arguments that are files, before the call,
   "out": {path: sha1} the files the call made or changed: the file of -o, the default output of the tool (x.o of
                       cc -c x.c, x.s of -S, a.out, y.tab.c), an argument it changed (ar, strip)}
Only these names are looked at: under a parallel make other calls write into the same directory at the same time.
The paths are absolute (as the host sees them). With WBIN_STORE every file of "in" and "out" is also kept there under its
sha1 (DIR/ab/cdef...), so that a later step can take an input that the build removed (x.c of ex). The log is appended under
a lock: parallel makes write whole lines.
"""
import fcntl
import hashlib
import json
import os
import shutil
import subprocess
import sys


def sha(p):
    h = hashlib.sha1()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 16), b''):
            h.update(b)
    return h.hexdigest()


def stat(p):
    try:
        s = os.stat(p)
    except OSError:
        return None
    return (s.st_mtime_ns, s.st_size, s.st_ino) if os.path.isfile(p) else None


def keep(store, p, h):
    d = os.path.join(store, h[:2])
    q = os.path.join(d, h[2:])
    if not os.path.exists(q):
        os.makedirs(d, exist_ok=True)
        t = '%s.%d' % (q, os.getpid())
        shutil.copyfile(p, t)
        os.replace(t, q)


def dash_o(args, cwd):
    return os.path.normpath(os.path.join(cwd, args[args.index('-o') + 1])) if '-o' in args[:-1] else None


def outputs(name, args, cwd):
    """the files a call of the tool NAME writes when no -o names one"""
    if dash_o(args, cwd):
        return [dash_o(args, cwd)]
    if name == 'yacc':
        return [os.path.join(cwd, 'y.tab.c'), os.path.join(cwd, 'y.tab.h')]
    srcs = [a for a in args if not a.startswith('-') and os.path.splitext(a)[1] in ('.c', '.s', '.y')]
    if name in ('cas', 'as'):
        return [os.path.join(cwd, os.path.splitext(os.path.basename(a))[0] + '.o') for a in srcs]
    if '-c' in args or '-S' in args:
        ext = '.s' if '-S' in args else '.o'
        return [os.path.join(cwd, os.path.splitext(os.path.basename(a))[0] + ext) for a in srcs]
    if name in ('ar', 'strip', 'sh'):       # they change their arguments
        return []
    return [os.path.join(cwd, 'a.out')]


def main():
    name, n = sys.argv[1], int(sys.argv[2])
    cmd = sys.argv[3:]
    args = cmd[n:]
    cwd = os.getcwd()
    files = {}
    for i, a in enumerate(args):
        if not a.startswith('-') or (i > 0 and args[i - 1] == '-o'):
            files[os.path.normpath(os.path.join(cwd, a))] = None
    made = set(outputs(name, args, cwd))
    for p in made:
        files.setdefault(p, None)
    before = {p: stat(p) for p in files}
    # an input: an argument that is a file, not one the call writes anew (-o, x.o of cc -c; ar and strip change theirs)
    inp = {p: sha(p) for p, s in before.items() if s and p not in made}
    rc = subprocess.call(cmd)
    out = {}
    for p, s0 in before.items():
        s = stat(p)
        if s and s != s0:
            out[p] = sha(p)
    store = os.environ.get('WBIN_STORE')
    if store:
        for m in (inp, out):
            for p, h in m.items():
                if os.path.isfile(p):
                    keep(store, p, h)
    rec = json.dumps({'tool': name, 'cwd': cwd, 'args': args, 'rc': rc, 'in': inp, 'out': out}, sort_keys=True)
    with open(os.environ['WBIN_LOG'], 'a') as f:
        fcntl.flock(f, fcntl.LOCK_EX)
        f.write(rec + '\n')
        f.flush()
        fcntl.flock(f, fcntl.LOCK_UN)
    sys.exit(rc)


if __name__ == '__main__':
    main()
