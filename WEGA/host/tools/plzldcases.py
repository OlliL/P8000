#!/usr/bin/env python3
"""plzldcases.py: the test cases of plzld (host/PLZ, ld/tests) from the corpus of ld.

    host/tools/plzldcases.py [--out DIR] [--jobs N] [PATTERN]

The cases of compare/ld (the fixed and the random command lines of its fixtures.py, named as the corpus names them:
fNNN, rNNN): the original /bin/ld of the WEGA root runs under the emulator (paths.py: EMU, WEGA_ROOT) in a directory
with the prepared files of the corpus. Written to OUT (default: host/PLZ/ld/tests, the format: tests/README.md there):

    base/     the prepared files (made once by the original cc, ar, ranlib: compare/ld/fixtures.py)
    root/     the files of the WEGA root the command lines name (lib/crt0.o, the libraries of -l)
    cases/NAME/args, out/, stdout, stderr (when not empty), status

Every file of base and root gets the time 1980-01-01 00:00 before a run (the loader compares the time of an archive
with that of its table of contents; check.sh does the same), and the original sees root through a layer (Z8K_OVERLAY)
with those times. PATTERN: only the cases whose name contains it (base and root are written anyway).
"""
import argparse
import concurrent.futures
import importlib.util
import os
import shlex
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import paths  # noqa: E402

TIMEOUT = 600
T1980 = 315532800	# 1980-01-01 00:00 UTC


def rootfiles(cs):
    """the files of the WEGA root the command lines name: absolute names, and for -lX libX.a and libX.8 in /lib,
    /usr/lib, /z/bin/lib (the places the loader looks at), those that exist"""
    out = set()
    for _name, args in cs:
        for w in args:
            if w.startswith('/'):
                out.add(w[1:])
            elif w.startswith('-l'):
                for d in ('lib', 'usr/lib', 'z/bin/lib'):
                    for ext in ('.a', '.8'):
                        out.add('%s/lib%s%s' % (d, w[2:] or 'c', ext))
    return sorted(f for f in out if os.path.isfile(os.path.join(paths.WEGA_ROOT, f)))


def fixtures():
    spec = importlib.util.spec_from_file_location('fixtures_ld', os.path.join(paths.REPO, 'compare', 'ld', 'fixtures.py'))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    m.ROOT = paths.WEGA_ROOT
    m.EMU = paths.EMU
    return m


def cases(fx):
    """(name, args) as compare/ld/corpus.py generate() names them"""
    lines = list(fx.FIXED) + [' '.join(a) for a in fx.rnd(100, 1)]
    return [('%s%03d' % ('f' if i < len(fx.FIXED) else 'r', i), shlex.split(l)) for i, l in enumerate(lines)]


def touch(d):
    for dp, _dn, fn in os.walk(d):
        for f in fn:
            os.utime(os.path.join(dp, f), (T1980, T1980))


def snapshot(d):
    return {f: open(os.path.join(d, f), 'rb').read() for f in sorted(os.listdir(d)) if os.path.isfile(os.path.join(d, f))}


def run(case, base, layer, out):
    name, args = case
    with tempfile.TemporaryDirectory(prefix='plzldcases.') as d:
        for f in os.listdir(base):
            shutil.copy(os.path.join(base, f), d)
        touch(d)
        before = snapshot(d)
        env = dict(os.environ, Z8K_OVERLAY=layer)
        try:
            p = subprocess.run([paths.EMU, '-r', paths.WEGA_ROOT, '-0', 'ld', '/bin/ld'] + args, cwd=d, env=env,
                               capture_output=True, timeout=TIMEOUT)
        except subprocess.TimeoutExpired:
            return name, 'timeout of the original (%d s)' % TIMEOUT
        if p.returncode < 0:
            return name, 'status %d' % p.returncode
        after = snapshot(d)
        gone = [f for f in before if f not in after]
        if gone:
            return name, 'removes ' + ' '.join(gone)
        c = os.path.join(out, 'cases', name)
        shutil.rmtree(c, ignore_errors=True)
        os.makedirs(os.path.join(c, 'out'))
        for f, v in after.items():
            if before.get(f) != v:
                open(os.path.join(c, 'out', f), 'wb').write(v)
        open(os.path.join(c, 'args'), 'w').write(''.join(a + '\n' for a in args))
        open(os.path.join(c, 'stdout'), 'wb').write(p.stdout)
        if p.stderr:
            open(os.path.join(c, 'stderr'), 'wb').write(p.stderr)
        open(os.path.join(c, 'status'), 'w').write('%d\n' % p.returncode)
    return name, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=os.path.join(paths.REPO, 'host', 'PLZ', 'ld', 'tests'))
    ap.add_argument('--jobs', type=int, default=4)
    ap.add_argument('pattern', nargs='?', default='')
    a = ap.parse_args()
    fx = fixtures()
    base = os.path.join(a.out, 'base')
    root = os.path.join(a.out, 'root')
    for d in (base, root):
        shutil.rmtree(d, ignore_errors=True)
    w = tempfile.mkdtemp(prefix='plzldbase.')
    try:
        fx.W = w
        fx.setup()
        shutil.copytree(os.path.join(w, 'base'), base)
    finally:
        shutil.rmtree(w, ignore_errors=True)
    allcases = cases(fx)
    for f in rootfiles(allcases):
        os.makedirs(os.path.dirname(os.path.join(root, f)), exist_ok=True)
        shutil.copy(os.path.join(paths.WEGA_ROOT, f), os.path.join(root, f))
    touch(root)
    cs = [c for c in allcases if a.pattern in c[0]]
    if not a.pattern:
        shutil.rmtree(os.path.join(a.out, 'cases'), ignore_errors=True)
    os.makedirs(os.path.join(a.out, 'cases'), exist_ok=True)
    skipped = []
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        for name, why in ex.map(lambda c: run(c, base, root, a.out), cs):
            if why:
                skipped.append('%s: %s' % (name, why))
    if not a.pattern:
        open(os.path.join(a.out, 'cases', 'SKIPPED'), 'w').write(''.join(s + '\n' for s in sorted(skipped)))
    print('%d cases, %d written, %d skipped' % (len(cs), len(cs) - len(skipped), len(skipped)))
    for s in skipped:
        print('  skipped ' + s)


if __name__ == '__main__':
    main()
