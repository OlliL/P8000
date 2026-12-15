#!/usr/bin/env python3
"""plzsyscases.py: the test cases of plzsys and plzcgz8000 (host/PLZ: sys/tests/cases, z8000/plzcg/tests/cases) from the
modules of compare/plzsys/plzgen.py (increment 170, step 4.6).

    host/tools/plzsyscases.py sys|cg [--jobs N]

The original (/usr/bin/plzsys, /usr/bin/plzcg of the WEGA root, paths.py) runs under the emulator on every module, the
C99 port (built before) too. The expected result is that of the original. Where the two differ the case is written with
the result of the port only when the difference is one the port has on purpose, and the file OWN beside the cases names
the case and the reason; any other difference ends the run with status 1 and nothing is written for the case:

  sys  column  the module has errors: the original puts every ^ into column 255 and keeps only the first error of a line,
               and it leaves what it has written in the Z code file. Checked: the same exit status, the first line with an
               error is the same, every line with an error in the original has one in the port
       plus    a + before a variable: no code (the original: a code plzcg does not take)
       select  IF with CASE and an array as the selector: error 113 (the original: none, then error 28 of plzcg)
  cg   abort   the program gives up: the object file is empty (the original leaves what it has written)
       -       else none: object, listing and messages have to be the same (the date of the listing as SOURCE_DATE_EPOCH=0)

The format of a case: tests/README.md of the tool."""
import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
WEGA = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [HERE, os.path.join(WEGA, 'compare', 'plzsys'), os.path.join(WEGA, 'host', 'recon')]
import paths  # noqa: E402
import plzgen  # noqa: E402

EMU = [paths.EMU, '-r', paths.WEGA_ROOT]
PLUS = ('cg_plus',)
SELECT = ('err_stmt_201',)
TARGETS = ('u80', 'u8000s', 'u8000ns')


def read(p):
    with open(p if os.path.isabs(p) else os.path.join(WEGA, p), 'rb') as f:
        return f.read()


def modules():
    """name, source, targets"""
    for g in (plzgen.modules, plzgen.cgerrors):
        for n, t in g():
            yield n, t.encode('latin-1') if isinstance(t, str) else t, TARGETS[1:]
    for n, t in plzgen.errors():
        yield n, t.encode('latin-1') if isinstance(t, str) else t, TARGETS[2:]
    for n, p in plzgen.catalogue():
        yield 'cat_' + n, read(p), TARGETS
    for n, p in plzgen.tree():
        if not plzgen.has_cpp(p):
            yield 'tree_' + n, read(p), TARGETS[2:]


def run(prog, args, files):
    """stdout, exit status, the new or changed files"""
    with tempfile.TemporaryDirectory(prefix='plzc.') as d:
        for n, b in files.items():
            with open(os.path.join(d, n), 'wb') as f:
                f.write(b)
        r = subprocess.run(prog + args, cwd=d, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=600,
                           env=dict(os.environ, SOURCE_DATE_EPOCH='0'))
        out = {}
        for n in sorted(os.listdir(d)):
            b = read(os.path.join(d, n))
            if files.get(n) != b:
                out[n] = b
        return r.stdout, r.returncode, out, r.stderr


def errlines(b):
    """the numbers of the source lines with an error or warning"""
    out, line = [], None
    for x in b.split(b'\n'):
        m = re.match(rb'^ {0,4}(\d+) ', x)
        if m:
            line = int(m.group(1))
        elif x.startswith((b'***error', b'***warning')):
            out.append(line)
    return out


def write(dest, name, args, files, res):
    d = os.path.join(dest, name)
    os.makedirs(os.path.join(d, 'in'))
    os.makedirs(os.path.join(d, 'out'))
    for n, b in files.items():
        with open(os.path.join(d, 'in', n), 'wb') as f:
            f.write(b)
    for n, b in res[2].items():
        with open(os.path.join(d, 'out', n), 'wb') as f:
            f.write(b)
    with open(os.path.join(d, 'args'), 'w') as f:
        f.write(''.join(a + '\n' for a in args))
    with open(os.path.join(d, 'stdout'), 'wb') as f:
        f.write(res[0])
    with open(os.path.join(d, 'status'), 'w') as f:
        f.write('%d\n' % res[1])


def one_sys(job):
    name, src, args = job
    files = {'t.p': src}
    o = run(EMU + ['/usr/bin/plzsys'], args, files)
    p = run([os.path.join(WEGA, 'host', 'PLZ', 'sys', 'plzsys')], args, files)
    if o[3] or p[3]:
        return name, args, files, None, 'standard error output: %r' % (o[3] or p[3])[:80]
    if o[:3] == p[:3]:
        return name, args, files, o, ''
    if o[1] != 0 or b'***' in o[0]:
        a, b = errlines(o[0]), errlines(p[0])
        if o[1] == p[1] and a and b and a[0] == b[0] and set(a) <= set(b):
            return name, args, files, p, 'column'
        return name, args, files, None, 'errors in the lines %s, port %s' % (a, b)
    if name.startswith(PLUS):
        return name, args, files, p, 'plus'
    if name in SELECT and p[1] == 1 and b' 113\n' in p[0]:
        return name, args, files, p, 'select'
    return name, args, files, None, 'differs'


def one_cg(job):
    name, src, args, target = job
    z = run(EMU + ['/usr/bin/plzsys'], ['-t', target, 't.p'], {'t.p': src})
    if z[1] != 0:
        return None
    files = {'t.z': z[2]['t.z']}
    o = run(EMU + ['/usr/bin/plzcg'], args, files)
    p = run([os.path.join(WEGA, 'host', 'PLZ', 'z8000', 'plzcg', 'plzcgz8000')], args, files)
    if 't.l' in o[2]:
        o[2]['t.l'] = re.sub(rb'(?m)\w{3} \w{3} [ \d]\d \d\d:\d\d:\d\d \d{4}$', b'Thu Jan  1 00:00:00 1970', o[2]['t.l'], count=1)
    if o[3] or p[3]:
        return name, args, files, None, 'standard error output: %r' % (o[3] or p[3])[:80]
    if o[:3] == p[:3]:
        return name, args, files, o, ''
    if o[1] == p[1] == 1 and o[0] == p[0] and p[2].get('t.out') == b'' and \
            {k: v for k, v in o[2].items() if k != 't.out'} == {k: v for k, v in p[2].items() if k != 't.out'}:
        return name, args, files, p, 'abort'
    return name, args, files, None, 'differs: ' + ' '.join(['stdout'] * (o[0] != p[0]) + ['status'] * (o[1] != p[1]) +
                                                            [n for n in sorted(set(o[2]) | set(p[2])) if o[2].get(n) != p[2].get(n)])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('tool', choices=('sys', 'cg'))
    ap.add_argument('--jobs', type=int, default=4)
    a = ap.parse_args()
    jobs = []
    for n, src, targets in modules():
        for t in targets:
            x = '' if t == 'u8000ns' else '_' + t
            if a.tool == 'sys':
                if t == 'u8000s' and not n.startswith('cat_'):
                    continue
                jobs.append((n + x, src, (['-t', t] if x else []) + ['-l', '-e', 't.p']))
                if not x and not n.startswith('err_'):
                    jobs.append((n + '_nd', src, ['-nd', '-o', 'u.z', 't.p']))
            elif t != 'u80':
                jobs.append((n + x, src, ['-l', '-v', 't.z'], t))
                if t == 'u8000s' and n.startswith('cat_'):
                    jobs.append((n + x + '_s', src, ['-s', '-o', 'u.o', 't.z'], t))
    dest = os.path.join(WEGA, 'host', 'PLZ', 'sys' if a.tool == 'sys' else os.path.join('z8000', 'plzcg'), 'tests', 'cases')
    shutil.rmtree(dest, ignore_errors=True)
    os.makedirs(dest)
    own, bad, n = [], 0, 0
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        for r in ex.map(one_sys if a.tool == 'sys' else one_cg, jobs):
            if r is None:
                continue
            name, args, files, res, why = r
            if res is None:
                print('%s: %s' % (name, why))
                bad += 1
                continue
            write(dest, name, args, files, res)
            n += 1
            if why:
                own.append('%s: %s\n' % (name, why))
    with open(os.path.join(dest, 'OWN'), 'w') as f:
        f.writelines(own)
    print('%d cases, %d of them with a result of the port, %d not written' % (n, len(own), bad))
    return 1 if bad else 0


sys.exit(main())
