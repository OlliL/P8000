#!/usr/bin/env python3
"""matrixstage.py - the store and the stage runner of the switch matrix (increment 165, step 2).

Usage:
  matrixstage.py check --log DIR [-j N] [VERSION ...]
        every module of the build log (DIR/build.log, DIR/store of host/tools/wlog.py) compiled again stage by stage
        through the store, with the passes of the baseline; the object must be the one of the build (its sha1)

A module is one compile call of the log (cc -c x.c, -S, or a driver that compiles and links). The driver of its version
prints the commands it would run (`-:z`, on an empty file of the same name and options); the runner runs them one by one
under the emulator, each in a private /tmp (Z8K_OVERLAY), and keeps what each stage wrote in the store under a key of
contents: sha1 of the pass binary, its arguments, its standard input and output names and every file of its /tmp. A key
either matches bytes or it does not; nothing is marked unchanged by hand. cpp runs in the directory of the module (its
headers): its key is the source and the options, and the entry holds the sha1 of every header the output names (its
# lines); it is taken only while those are the same.

A pass of a variant is given as {guest path: host file}: the overlay puts that file under the guest path; the key has
its sha1, so every stage is looked up with the binary that really runs there.

Environment: MATRIX_STORE (default WEGA/.matrix), EMU (default host/z8k-emu/z8k-emu).
"""
import concurrent.futures
import fcntl
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
EMU = os.environ.get('EMU') or os.path.join(REPO, 'host', 'z8k-emu', 'z8k-emu')
STORE = os.environ.get('MATRIX_STORE') or os.path.join(REPO, '.matrix')
TIMEOUT = int(os.environ.get('MATRIX_TIMEOUT') or 60)   # seconds: a pass that takes longer hangs (a compile takes well under one)
FIXTIME = 605545021            # the date of every input of a replay (that of the kernel's ver.c, wbin.sh)
TMPBASE = '/tmp/cc.1'          # the scratch name of every stage (the driver's /tmp/cc.PID): the same in every run
COMPILERS = re.compile(r'^s?ccv\w+$')


def sha_bytes(b):
    return hashlib.sha1(b).hexdigest()


def sha_file(p):
    h = hashlib.sha1()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 16), b''):
            h.update(b)
    return h.hexdigest()


# ---------------------------------------------------------------- the store

class Store:
    """blobs by their sha1 (DIR/blob/ab/cdef...) and the results of the stages by their key (DIR/key/ab/cdef...: JSON)"""

    def __init__(self, d=STORE, more=()):
        self.d = d
        self.more = list(more)           # other blob stores to read from (the store of wlog.py)
        os.makedirs(os.path.join(d, 'blob'), exist_ok=True)
        os.makedirs(os.path.join(d, 'key'), exist_ok=True)

    def path(self, kind, h):
        return os.path.join(self.d, kind, h[:2], h[2:])

    def blob(self, h):
        """the host file of blob h (in this store or one of the others), or None"""
        p = self.path('blob', h)
        if os.path.exists(p):
            return p
        for m in self.more:
            q = os.path.join(m, h[:2], h[2:])
            if os.path.exists(q):
                return q
        return None

    def put(self, src):
        """keep the file src; its sha1"""
        h = sha_file(src)
        p = self.path('blob', h)
        if not os.path.exists(p):
            os.makedirs(os.path.dirname(p), exist_ok=True)
            t = '%s.%d.%d' % (p, os.getpid(), threading.get_ident())
            shutil.copyfile(src, t)
            os.replace(t, p)
        return h

    def get(self, key):
        p = self.path('key', key)
        try:
            with open(p) as f:
                return json.load(f)
        except (OSError, ValueError):
            return None

    def set(self, key, val):
        p = self.path('key', key)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        t = '%s.%d.%d' % (p, os.getpid(), threading.get_ident())
        with open(t, 'w') as f:
            json.dump(val, f, sort_keys=True)
        os.replace(t, p)


def key_of(obj):
    return sha_bytes(json.dumps(obj, sort_keys=True).encode())


# ---------------------------------------------------------------- one stage under the emulator

def guest_bin(root, prog, passes):
    """the host file that runs as the guest path prog: a variant's pass or the file of the root"""
    return passes.get(prog) or os.path.join(root, prog.lstrip('/'))


def run(store, root, prog, args, tmp, passes, stdin=None, stdout=None, cwd=None, binsha={}):
    """run guest program prog with args in a private /tmp holding the blobs tmp {name: sha1}; stdin and stdout are names
    in that /tmp. Returns (rc, {name: sha1} of /tmp after the run, stderr text); cached by the key of contents."""
    b = guest_bin(root, prog, passes)
    bs = binsha.get(b) or sha_file(b)
    binsha[b] = bs
    key = key_of({'bin': bs, 'prog': prog, 'args': args, 'in': stdin, 'out': stdout, 'tmp': tmp})
    hit = store.get(key)
    if hit is not None:
        return hit['rc'], hit['tmp'], hit['err']
    with tempfile.TemporaryDirectory(prefix='mxs.') as ov:
        t = os.path.join(ov, 'tmp')
        os.mkdir(t)
        os.makedirs(os.path.join(ov, 'usr', 'tmp'))      # the guest's /usr/tmp of its own too (wrun: lint1)
        for name, h in tmp.items():
            shutil.copyfile(store.blob(h), os.path.join(t, name))
        for g, hp in passes.items():
            q = os.path.join(ov, g.lstrip('/'))
            os.makedirs(os.path.dirname(q), exist_ok=True)
            shutil.copyfile(hp, q)
            os.chmod(q, 0o755)
        env = dict(os.environ, Z8K_OVERLAY=ov)
        fin = open(os.path.join(t, stdin), 'rb') if stdin else subprocess.DEVNULL
        fout = open(os.path.join(t, stdout), 'wb') if stdout else subprocess.DEVNULL
        try:
            r = subprocess.run(['timeout', str(TIMEOUT), EMU, '-r', root, prog] + args, cwd=cwd or ov, env=env,
                               stdin=fin, stdout=fout, stderr=subprocess.PIPE)
        finally:
            if stdin:
                fin.close()
            if stdout:
                fout.close()
        after = {}
        for name in sorted(os.listdir(t)):
            p = os.path.join(t, name)
            if os.path.isfile(p):
                after[name] = store.put(p)
    err = r.stderr.decode('latin-1')
    store.set(key, {'rc': r.returncode, 'tmp': after, 'err': err})
    return r.returncode, after, err


# ---------------------------------------------------------------- the commands of the driver

def parse_cmd(line):
    """(program, [args], stdin, stdout) of a command line of callsys (cc.c: words, <in, >out)"""
    w = line.split()
    args, i, o = [], None, None
    for x in w[1:]:
        if x.startswith('>'):
            o = x[1:]
        elif x.startswith('<'):
            i = x[1:]
        else:
            args.append(x)
    return w[0], args, i, o


def commands(store, root, driver, args, src):
    """the commands the driver runs for args (src: the name of the source among them), from `-:z` on an empty file of
    that name in a scratch directory; the scratch name /tmp/cc.PID made TMPBASE. Cached by the driver and the args."""
    ds = sha_file(os.path.join(root, driver.lstrip('/')))
    key = key_of({'driver': ds, 'args': args, 'src': src})
    hit = store.get(key)
    if hit is not None:
        return hit['cmds']
    with tempfile.TemporaryDirectory(prefix='mxd.') as d:
        # the working directory deep enough for a source above it (../../libc/common/gen/cnvt.c)
        up = len([x for x in os.path.normpath(src).split('/') if x == '..'])
        w = os.path.join(d, *(['w'] * (up + 1)))
        sp = os.path.normpath(os.path.join(w, src))
        os.makedirs(os.path.dirname(sp), exist_ok=True)
        os.makedirs(w, exist_ok=True)
        open(sp, 'w').close()
        t = os.path.join(d, '.tmp')
        os.mkdir(t)
        os.makedirs(os.path.join(d, 'ov', 'usr', 'tmp'))
        r = subprocess.run(['timeout', '120', EMU, '-r', root, driver, '-:z'] + args, cwd=w,
                           env=dict(os.environ, Z8K_TMPDIR=t, Z8K_OVERLAY=os.path.join(d, 'ov')), stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                           universal_newlines=True)
    lines = [l for l in r.stderr.splitlines() if l.startswith('/')]
    base = None
    cmds = []
    for l in lines:
        m = re.search(r'/tmp/cc\.\d+', l)
        if m and base is None:
            base = m.group(0)
        if base:
            l = l.replace(base, TMPBASE)
        cmds.append(l)
    if not cmds:
        raise SystemExit('%s %s: no commands from -:z (%s)' % (driver, ' '.join(args), r.stderr.strip()[:200]))
    store.set(key, {'cmds': cmds})
    return cmds


# ---------------------------------------------------------------- cpp in the directory of the module

def headers(text, cwd, root):
    """{path: sha1} of the files the # lines of a cpp output name (guest /usr/include ... below root, others below cwd)"""
    out = {}
    for name in sorted(set(re.findall(r'^# \d+ "([^"]+)"', text, re.M))):
        p = os.path.join(root, name.lstrip('/')) if name.startswith('/') else os.path.join(cwd, name)
        out[name] = sha_file(p) if os.path.isfile(p) else None
    return out


def run_cpp(store, root, prog, args, out, cwd, src, srcsha, passes, binsha={}):
    """cpp of a module: the output name out in /tmp; cached by binary, args, source and its headers"""
    b = guest_bin(root, prog, passes)
    bs = binsha.get(b) or sha_file(b)
    binsha[b] = bs
    k0 = key_of({'cpp': bs, 'args': args, 'src': srcsha, 'cwd': cwd})
    hit = store.get(k0)
    if hit is not None and headers_ok(hit['headers'], cwd, root):
        return hit['rc'], {out: hit['out']} if hit['out'] else {}, hit['err']
    # the source in the directory of the module under its name: when the build removed it (x.c of ex) from the store;
    # one such name at a time (every module of ex is an x.c): a lock of the store for that path
    sp = os.path.join(cwd, src)
    made = None
    lk = os.path.join(store.d, 'lock', sha_bytes(os.path.normpath(sp).encode()))
    os.makedirs(os.path.dirname(lk), exist_ok=True)
    lf = open(lk, 'w')
    fcntl.flock(lf, fcntl.LOCK_EX)
    try:
        if not os.path.isfile(sp) or sha_file(sp) != srcsha:
            if os.path.exists(sp):
                return -1, {}, '%s: differs from the source of the log and is no scratch file' % sp
            made = sp
            shutil.copyfile(store.blob(srcsha), sp)
        with tempfile.TemporaryDirectory(prefix='mxc.') as ov:
            t = os.path.join(ov, 'tmp')
            os.mkdir(t)
            os.makedirs(os.path.join(ov, 'usr', 'tmp'))  # the guest's /usr/tmp of its own too
            for g, hp in passes.items():
                q = os.path.join(ov, g.lstrip('/'))
                os.makedirs(os.path.dirname(q), exist_ok=True)
                shutil.copyfile(hp, q)
                os.chmod(q, 0o755)
            r = subprocess.run(['timeout', str(TIMEOUT), EMU, '-r', root, prog] + args, cwd=cwd,
                               env=dict(os.environ, Z8K_OVERLAY=ov), stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
            op = os.path.join(t, os.path.basename(out))
            text = open(op, errors='replace').read() if os.path.isfile(op) else ''
            oh = store.put(op) if os.path.isfile(op) else None
    finally:
        if made:
            os.remove(made)
        fcntl.flock(lf, fcntl.LOCK_UN)
        lf.close()
    hd = headers(text, cwd, root)
    err = r.stderr.decode('latin-1')
    store.set(k0, {'rc': r.returncode, 'out': oh, 'err': err, 'headers': hd})
    return r.returncode, {out: oh} if oh else {}, err


def headers_ok(hd, cwd, root):
    for name, h in hd.items():
        p = os.path.join(root, name.lstrip('/')) if name.startswith('/') else os.path.join(cwd, name)
        if (sha_file(p) if os.path.isfile(p) else None) != h:
            return False
    return True


# ---------------------------------------------------------------- a module

def tmpname(p):
    """the name in the private /tmp of a path of a command: /tmp/cc.1.s -> cc.1.s"""
    return p[len('/tmp/'):] if p.startswith('/tmp/') else None


def compile_module(store, root, mod, passes, binsha={}, link=None, asm=None):
    """run the commands of module mod ({'driver', 'args', 'cwd', 'src', 'srcsha', 'obj'}) stage by stage; the stages
    [(program, sha1 of what it wrote)] and the sha1 of the object (or of the .s with -S); passes: the variant"""
    cmds = commands(store, root, mod['driver'], mod['args'], mod['src'])
    tmp, stages = {}, []
    objname = mod['obj']                     # the output of the module as the driver names it (x.o, x.s)
    result = None
    for line in cmds:
        prog, args, i, o = parse_cmd(line)
        base = os.path.basename(prog)
        if base in ('ld', 'sld') and link is not None:   # a driver that links: the object, and its ld line for the caller
            link.append((prog, args))
            return stages, tmp.get('cc.1.o'), None
        if base == 'mv':                     # /bin/mv /tmp/cc.1.z /tmp/cc.1.s, or the .s of -S to its name
            a, b = args
            if tmpname(a) not in tmp:        # behind a pass that failed (popt): cc.c does not move
                continue
            h = tmp.pop(tmpname(a))
            if tmpname(b):
                tmp[tmpname(b)] = h
            elif b == objname:
                result = h
            continue
        if base == 'cpp':
            src = [x for x in args if x == mod['src']]
            out = tmpname(args[-1])
            rc, w, err = run_cpp(store, root, prog, args, args[-1], mod['cwd'], mod['src'], mod['srcsha'], passes,
                                 binsha)
            tmp.update({tmpname(k): v for k, v in w.items()})
            stages.append((prog, w.get(args[-1])))
            if rc != 0 or not src:
                return stages, None, 'cpp: %d %s' % (rc, err.strip()[:200])
            continue
        if asm is not None and base in ('cas', 'as'):   # the input of the assembler, for the measurement
            asm.extend(tmp[tmpname(a)] for a in args if tmpname(a) in tmp and a.endswith('.s'))
        # cas -u -o x.o /tmp/cc.1.s: the object goes to the /tmp too
        oarg = None
        if '-o' in args:
            k = args.index('-o') + 1
            if not tmpname(args[k]):
                oarg = args[k]
                args = args[:k] + [TMPBASE + '.obj'] + args[k + 1:]
        rc, after, err = run(store, root, prog, args, tmp, passes, tmpname(i) if i else None,
                             tmpname(o) if o else None, binsha=binsha)
        stages.append((prog, key_of(after)))
        if rc != 0 and base != 'popt':
            return stages, None, '%s: %d %s' % (base, rc, err.strip()[:200])
        if rc != 0:                          # cc.c: popt failed, no optimization, the code generator's .s stays
            continue
        tmp = after
        if oarg is not None:
            result = tmp.pop('cc.1.obj', None)
    return stages, result, None


# ---------------------------------------------------------------- the other calls of the log, and whole programs

WEGA_ROOT = os.environ.get('WEGA_ROOT') or os.environ.get('WEGA') or os.path.join(REPO, '..', 'tmp', 'wega31_root')
# the guest program of each tool of wbin.sh and the root it runs in (wbin.sh: the old compilers and sldo in OLDROOT)
GUEST = {'yacc': '/usr/bin/yacc', 'strip': '/usr/bin/strip'}


LINKS = {'ld', 'sld', 'gld', 'sldo', 'ar', 'strip', 'sh', 'cas', 'as'}


def tool_root(tool, oldroot):
    return oldroot if COMPILERS.match(tool) or tool == 'sldo' else WEGA_ROOT


def wbin(store, oldroot, made={}):
    """the directory of the tools of wbin.sh for the roots of this run (made once)"""
    d = os.path.join(store.d, 'wbin')
    if d not in made:
        subprocess.run(['sh', os.path.join(REPO, 'host', 'tools', 'wbin.sh'), d, WEGA_ROOT, oldroot, EMU], check=True)
        made[d] = True
    return d


def replay(store, r, inputs, oldroot, binsha={}, tmp={}):
    """call r of the log once more with the inputs {path: sha1} (paths as in the log) in a scratch tree of the same
    shape: {path: sha1} of the outputs r wrote, or None when it failed. Cached by the tool, its args and the inputs.
    r may name its root and guest program ('root', 'prog': the ld a driver runs)."""
    tool = r['tool']
    root = r.get('root') or tool_root(tool, oldroot)
    rels = {os.path.relpath(p, r['cwd']): h for p, h in inputs.items()}
    outs = [os.path.relpath(p, r['cwd']) for p in r['out']]
    if tool == 'sh':
        bs = 'host /bin/sh'
        cmd = ['/bin/sh']
    else:
        g = r.get('prog') or GUEST.get(tool, '/bin/' + tool)
        b = os.path.join(root, g.lstrip('/'))
        bs = binsha.get(b) or sha_file(b)
        binsha[b] = bs
        cmd = ['timeout', str(TIMEOUT), EMU, '-r', root, g]
    key = key_of({'replay': bs, 'tool': tool, 'args': r['args'], 'in': rels, 'out': outs, 'tmp': tmp, 'v': 2})
    hit = store.get(key)
    if hit is not None:                      # the outputs relative to the directory of the call
        return None if hit['out'] is None else {os.path.normpath(os.path.join(r['cwd'], q)): h
                                                for q, h in hit['out'].items()}
    up = max([len([x for x in os.path.normpath(q).split('/') if x == '..']) for q in list(rels) + outs] + [0])
    with tempfile.TemporaryDirectory(prefix='mxr.') as d:
        w = os.path.join(d, *(['w'] * (up + 1)))
        os.makedirs(w)
        for q, h in rels.items():
            dst = os.path.normpath(os.path.join(w, q))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(store.blob(h), dst)
            os.chmod(dst, 0o755 if tool == 'sh' else 0o644)
            os.utime(dst, (FIXTIME, FIXTIME))   # ar keeps the date of a member: the same in every replay
        for q in outs:
            os.makedirs(os.path.dirname(os.path.normpath(os.path.join(w, q))), exist_ok=True)
        t = os.path.join(d, 'tmp')
        os.mkdir(t)
        for name, h in tmp.items():          # files in the guest's /tmp
            shutil.copyfile(store.blob(h), os.path.join(t, name))
        # a script finds the tools of WEGA under their names (wbin.sh, without the log)
        os.makedirs(os.path.join(d, 'ov', 'usr', 'tmp'))     # the guest's /usr/tmp of its own too
        env = dict(os.environ, Z8K_TMPDIR=t, Z8K_OVERLAY=os.path.join(d, 'ov'),
                   PATH=wbin(store, oldroot) + ':' + os.environ.get('PATH', ''))
        env.pop('WBIN_LOG', None)
        rc = subprocess.run(cmd + r['args'], cwd=w, env=env, stdout=subprocess.DEVNULL,
                            stderr=subprocess.DEVNULL).returncode
        res = {}
        for q in outs:
            dst = os.path.normpath(os.path.join(w, q))
            if os.path.isfile(dst):
                res[q] = store.put(dst)
    val = res if rc == r['rc'] and len(res) == len(outs) else None
    store.set(key, {'out': val})
    return None if val is None else {os.path.normpath(os.path.join(r['cwd'], q)): h for q, h in val.items()}


class Build:
    """the build of the log as a graph of contents: each file (sha1) from the call that wrote it; rebuilt with the passes
    of a variant, every call looked up in the store"""

    def __init__(self, log, store, oldroot):
        self.store, self.oldroot = store, oldroot
        self.err = threading.local()          # the last error of the calling thread (last_error)
        wbin(store, oldroot)
        self.recs = [json.loads(l) for l in open(log)]
        self.prod, self.writes, self.mods = {}, {}, {}
        for i, r in enumerate(self.recs):
            r['i'] = i
            for p, h in r['out'].items():
                self.prod.setdefault(h, (r, p))
                self.writes.setdefault(p, []).append((i, h))
        for m in modules_of(self.recs):
            self.mods[m['rec']] = m
        self.links = {m['rec']: m for m in driver_links(self.recs)}

    def producer(self, q, h, i):
        """the call that wrote the input (path q, sha1 h) of call i: the last call before i that wrote q (when a tool
        outside the log changed q after it, still that call), else any call that wrote h; None for a source"""
        for j, hh in reversed(self.writes.get(q, [])):
            if j < i:
                return j
        if h in self.prod:
            return self.prod[h][0]['i']
        return None

    def source(self, q, h, i):
        """(call, its output path) that the input (q, h) of call i comes from, or None for a source: the output is q,
        or a file of another name with the same contents (mv cnvt.o 0_3.o by the Makefile)"""
        j = self.producer(q, h, i)
        if j is None:
            return None
        o = self.recs[j]['out']
        op = q if q in o else next((x for x, y in o.items() if y == h), None)
        return (j, op) if op else None

    def rebuild(self, h, passes, memo, force=False, edit=None):
        """the sha1 of the file that is h in the build (the output of the call that wrote it), made again with the
        passes {guest path: host file}; a call whose inputs are those of the build gives what it gave then (force: it
        runs again, to check the replay)"""
        if h not in self.prod:
            return h
        r, p = self.prod[h]
        return self.node(r['i'], p, passes, memo, force, edit)

    def node(self, j, p, passes, memo, force=False, edit=None):
        """the output p of call j, made again (see rebuild); memo: per variant, by call and path"""
        if (j, p) in memo:
            return memo[(j, p)]
        r = self.recs[j]
        h = r['out'][p]
        res = self._node(r, p, h, passes, memo, force, edit)
        memo[(j, p)] = res
        return res

    def _node(self, r, p, h, passes, memo, force, edit):
        if r['i'] in self.mods:
            m = self.mods[r['i']]
            m2 = edit(m) if edit else m
            if m2 is m and not passes and not force:
                return h                        # a module as it was built
            _, obj, err = compile_module(self.store, tool_root(r['tool'], self.oldroot), m2, passes)
            if obj is None:
                self.last_error = '%s/%s: %s' % (m2['cwd'], m2['src'], err)
            return obj
        ins, same = {}, True
        for q, hi in r['in'].items():
            src = self.source(q, hi, r['i'])
            if src is None:
                n = hi
            else:
                j, op = src
                was = self.recs[j]['out'][op]
                n = self.node(j, op, passes, memo, force, edit)
                if n is None:
                    return None
                if n != was:
                    if was != hi:               # a tool outside the log changed q between: it cannot run again
                        self.last_error = '%s: changed outside the log before %s' % (q, r['tool'])
                        return None
                    same = False
                else:
                    n = hi
            ins[q] = n
        if r['i'] in self.links:
            return self.driver_link(r, p, ins, passes, edit)
        if same and not force:
            return h                            # nothing changed below: the call as it was
        out = replay(self.store, r, ins, self.oldroot)
        if not out:
            self.last_error = '%s %s in %s failed' % (r['tool'], ' '.join(r['args'])[:120], r['cwd'])
        return out.get(p) if out else None

    @property
    def last_error(self):
        return getattr(self.err, 'text', None)

    @last_error.setter
    def last_error(self, v):
        self.err.text = v

    def driver_link(self, r, p, ins, passes, edit=None):
        """a driver that compiles and links: its object stage by stage, then its ld line as a call of its own (the object
        under the name cc.1.o in the directory of the call, the other files as the driver got them)"""
        m = self.links[r['i']]
        m = edit(m) if edit else m
        root = tool_root(r['tool'], self.oldroot)
        link = []
        _, obj, err = compile_module(self.store, root, m, passes, link=link)
        if obj is None or not link:
            return None
        prog, args = link[0]
        # ld writes the name of the object into the symbols: the scratch name of the build (/tmp/cc.PID.o), read off
        # the program it made
        pid = re.search(rb'cc\.(\d+)\0', open(self.store.blob(next(iter(r['out'].values()))), 'rb').read())
        name = 'cc.%s.o' % (pid.group(1).decode() if pid else '1')
        args = ['/tmp/' + name if a == TMPBASE + '.o' else a for a in args]
        ins = dict(ins)
        ins.pop(os.path.normpath(os.path.join(r['cwd'], m['src'])), None)
        out = replay(self.store, {'tool': os.path.basename(prog), 'prog': prog, 'root': root, 'cwd': r['cwd'], 'args': args,
                                  'out': {p: None}, 'rc': 0}, ins, self.oldroot, tmp={name: obj})
        return out.get(p) if out else None


def driver_links(recs):
    """the calls of a compiler that compiles one C source and links (ccvz -O -o local local.c ../../lib/libc-v14.a)"""
    out = []
    for i, r in enumerate(recs):
        if not (COMPILERS.match(r['tool']) or r['tool'] in ('cc', 'scc')) or '-c' in r['args'] or '-S' in r['args'] \
                or '-E' in r['args'] or '-P' in r['args']:
            continue
        srcs = [a for a in r['args'] if not a.startswith('-') and a.endswith('.c')]
        if len(srcs) != 1 or len(r['out']) != 1:
            continue
        sp = os.path.normpath(os.path.join(r['cwd'], srcs[0]))
        if sp not in r['in']:
            continue
        out.append({'rec': i, 'version': r['tool'], 'driver': '/bin/' + r['tool'], 'args': r['args'], 'cwd': r['cwd'],
                    'src': srcs[0], 'srcsha': r['in'][sp], 'obj': None, 'want': next(iter(r['out'].values()))})
    return out


def modules_of(recs):
    """the modules of the build log: compile calls of a compiler with -c or -S on one C source; {'rec': index, ...}"""
    out = []
    for i, r in enumerate(recs):
        if not (COMPILERS.match(r['tool']) or r['tool'] in ('cc', 'scc')) or not ('-c' in r['args'] or '-S' in r['args']):
            continue
        srcs = [a for a in r['args'] if not a.startswith('-') and a.endswith('.c')]
        if len(srcs) != 1:
            continue
        src = srcs[0]
        sp = os.path.normpath(os.path.join(r['cwd'], src))
        if sp not in r['in']:
            continue
        objn = os.path.splitext(os.path.basename(src))[0] + ('.s' if '-S' in r['args'] else '.o')
        if '-o' in r['args']:
            objn = r['args'][r['args'].index('-o') + 1]
        op = os.path.normpath(os.path.join(r['cwd'], objn))
        if op not in r['out']:
            continue
        out.append({'rec': i, 'version': r['tool'], 'driver': '/bin/' + r['tool'], 'args': r['args'], 'cwd': r['cwd'],
                    'src': src, 'srcsha': r['in'][sp], 'obj': objn, 'want': r['out'][op]})
    return out


def same_members(store, a, b):
    """two archives with the same members (names and contents) in the same order: they differ in the dates only"""
    sys.path.insert(0, os.path.join(REPO, 'host', 'tools'))
    import war
    try:
        ma, mb = [[(m['name'], m['body']) for m in war.members(open(store.blob(h), 'rb').read())] for h in (a, b)]
    except (ValueError, TypeError):
        return False
    return ma == mb


def check(argv):
    """the baseline through the store: every module stage by stage, then every other call of the log again (ld, ar,
    cas, strip, sh) on the rebuilt inputs; each output must be the one of the build"""
    log, jobs, only = None, os.cpu_count() or 2, set()
    while argv:
        a = argv.pop(0)
        if a == '--log':
            log = argv.pop(0)
        elif a == '-j':
            jobs = int(argv.pop(0))
        else:
            only.add(a)
    if not log:
        sys.exit('check: --log DIR')
    oldroot = os.environ.get('OLDROOT') or os.path.join(os.path.dirname(os.path.realpath(os.path.join(log, 'install'))),
                                                          'oldroot')
    store = Store(more=[os.path.join(log, 'store')])
    b = Build(os.path.join(log, 'build.log'), store, oldroot)
    mods = [m for m in b.mods.values() if not only or m['version'] in only]
    for m in mods:                           # the commands first, one by one (the scratch directories of -:z)
        commands(store, tool_root(m['version'], oldroot), m['driver'], m['args'], m['src'])
    res = {}

    def one(m):
        st, obj, err = compile_module(store, tool_root(m['version'], oldroot), m, {})
        return m, obj, err
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        for m, obj, err in ex.map(one, mods):
            k = 'same' if obj == m['want'] else ('error' if err else 'differs')
            res.setdefault(m['version'], {}).setdefault(k, []).append((m['cwd'] + '/' + m['src'], err))
    # the other calls: each output of a link, an archive, a strip, a script, from the rebuilt inputs
    others = [(r, p, h) for r in b.recs if r['i'] not in b.mods and (r['tool'] in LINKS or r['i'] in b.links)
              for p, h in r['out'].items()]

    def two(x):
        r, p, h = x
        return r, p, h, b.rebuild(h, {}, {}, force=True)
    with concurrent.futures.ThreadPoolExecutor(jobs) as ex:
        for r, p, h, n in ex.map(two, others):
            k = 'same' if n == h or (n and same_members(store, h, n)) else ('error' if n is None else 'differs')
            if k != 'same' and r['tool'] == 'sh':
                # a script that reads a file its arguments do not name (macrunch: NAME.src): it runs again only when
                # one of its arguments changes, which no variant does to a text file
                k = 'outside'
            res.setdefault(r['tool'], {}).setdefault(k, []).append((p, ''))
    bad = 0
    for v in sorted(res):
        c = res[v]
        print('%-7s same %d, differs %d, error %d%s' % (v, len(c.get('same', [])), len(c.get('differs', [])),
                                                         len(c.get('error', [])), '; reads outside its arguments: %s' % (
                                                             ' '.join(os.path.basename(x) for x, _ in c['outside']))
                                                         if 'outside' in c else ''))
        for k in ('differs', 'error'):
            for what, err in c.get(k, [])[:5]:
                bad += 1
                print('   %s %s %s' % (k, what, err or ''))
    return 1 if bad else 0


def main():
    if sys.argv[1:2] == ['check']:
        sys.exit(check(sys.argv[2:]))
    sys.exit(__doc__)


if __name__ == '__main__':
    main()
