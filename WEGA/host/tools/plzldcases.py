#!/usr/bin/env python3
"""plzldcases.py: the test cases of plzld (host/PLZ, ld/tests) from the corpus of ld.

    host/tools/plzldcases.py [--out DIR] [--jobs N] [PATTERN]

The cases of compare/ld (the fixed and the random command lines of its fixtures.py, named as the corpus names them:
fNNN, rNNN), and the cases of the image of plzld (img_*: -F, -W, -P, -Z, -D, which the original does not have; the
load module of the original made into the image by model(), not by plzld): the original /bin/ld of the WEGA root runs under the emulator (paths.py: EMU, WEGA_ROOT) in a directory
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
    for _name, args, _img in cs:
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
    """(name, args, image options) as compare/ld/corpus.py generate() names them, then the cases of the image"""
    lines = list(fx.FIXED) + [' '.join(a) for a in fx.rnd(100, 1)]
    out = [('%s%03d' % ('f' if i < len(fx.FIXED) else 'r', i), shlex.split(l), []) for i, l in enumerate(lines)]
    link = ['-o', 't', '/lib/crt0.o', 'a.o', 'b.o', 'u.o', '-lc']
    for name, opts, img in IMAGE:
        out.append((name, opts + link, img))
    return out


# the outputs of plzld that the original does not have (-F, -W, -P, -Z, -D: ld/image.c of PLZ): the load module of the
# original ld with the layout options, made into the image by model() below (not by plzld)
IMAGE = [
    ('img_bin', [], ['-F', 'bin']),
    ('img_bin_b200', ['-b', '0x200'], ['-F', 'bin']),
    ('img_bin_bd', ['-bd', '0x4000'], ['-F', 'bin']),
    ('img_bin_i', ['-i'], ['-F', 'bin']),
    ('img_bin_i_d', ['-i'], ['-D', '-F', 'bin']),
    ('img_bin_win', [], ['-F', 'bin', '-W', '0x100:0x0fff', '-P', '0']),
    ('img_bin_winwide', ['-b', '0x200'], ['-F', 'bin', '-W', '0:0x3fff']),
    ('img_split', [], ['-F', 'bin', '-W', '0:0x1fff', '-Z', '2048:2']),
    ('img_split1', [], ['-F', 'bin', '-Z', '4096']),
    ('img_ihex', ['-b', '0x200'], ['-F', 'ihex']),
    ('img_ihex_bd', ['-bd', '0x4000'], ['-F', 'ihex']),
    ('img_ihex_win', [], ['-F', 'ihex', '-W', '0x1000:0x17ff', '-P', '0x55']),
    ('img_ihex_split', [], ['-F', 'ihex', '-W', '0:0x1fff', '-Z', '0x1000:2']),
]


def model(lm, img):
    """the files of the image options img for the load module lm: ([(name suffix, bytes)], standard error); the
    description of the options: ld/image.c of PLZ"""
    o = {'-F': 'aout', '-W': None, '-P': '0xff', '-Z': None}
    dspace = False
    i = 0
    while i < len(img):
        if img[i] == '-D':
            dspace = True
            i += 1
        else:
            o[img[i]] = img[i + 1]
            i += 2
    magic = int.from_bytes(lm[0:2], 'big')
    code, data, atr = (int.from_bytes(lm[28:30], 'big'), int.from_bytes(lm[30:32], 'big'),
                       int.from_bytes(lm[34:36], 'big'))
    sep = magic in (0xE711, 0xE511)
    caddr = lm[25] << 8 if atr & 0x10 else 0
    daddr = lm[26] << 8 if atr & 0x20 else 0 if sep else caddr + code
    mem = {}
    if not sep or not dspace:
        mem.update((caddr + k, lm[40 + k]) for k in range(code))
    if not sep or dspace:
        mem.update((daddr + k, lm[40 + code + k]) for k in range(data))
    fill = int(o['-P'], 0)
    err = b''
    if o['-W']:
        lo, hi = (int(x, 0) for x in o['-W'].split(':'))
        n = sum(1 for a in mem if a < lo or a > hi)
        if n:
            err = b'ld: warning, %d bytes outside the window\n' % n
        whole = True
    else:
        lo, hi = min(mem), max(mem)
        whole = o['-Z'] is not None or o['-F'] == 'bin'
    span = [mem.get(a, fill) for a in range(lo, hi + 1)]
    defined = [whole or a in mem for a in range(lo, hi + 1)]
    if o['-Z']:
        size, _, lanes = o['-Z'].partition(':')
        size, lanes = int(size, 0), int(lanes or '1', 0)
        per = len(span) // lanes
        files = []
        for p in range((per + size - 1) // size):
            for ln in range(lanes):
                b = [span[(p * size + k) * lanes + ln] for k in range(size) if (p * size + k) * lanes + ln < len(span)]
                files.append(('.%d' % p if lanes == 1 else '.%d.%d' % (p, ln), b, [True] * len(b), 0))
    else:
        files = [('', span, defined, lo)]
    out = []
    for sfx, b, dfn, base in files:
        if o['-F'] == 'bin':
            out.append((sfx, bytes(b)))
            continue
        lines = []
        i = 0
        while i < len(b):
            if not dfn[i]:
                i += 1
                continue
            m = 0
            while m < 16 and i + m < len(b) and dfn[i + m]:
                m += 1
            a = (base + i) & 0xFFFF
            rec = bytes([m, a >> 8, a & 0xFF, 0]) + bytes(b[i:i + m])
            lines.append(':' + rec.hex().upper() + '%02X' % (-sum(rec) & 0xFF))
            i += m
        out.append((sfx, ('\n'.join(lines + [':00000001FF']) + '\n').encode()))
    return out, err


def touch(d):
    for dp, _dn, fn in os.walk(d):
        for f in fn:
            os.utime(os.path.join(dp, f), (T1980, T1980))


def snapshot(d):
    return {f: open(os.path.join(d, f), 'rb').read() for f in sorted(os.listdir(d)) if os.path.isfile(os.path.join(d, f))}


def run(case, base, layer, out):
    name, args, img = case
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
        stderr = p.stderr
        if img:	# the image instead of the load module t (a case of the image links without an error)
            if p.returncode or p.stderr or 't' not in after:
                return name, 'the load module of the image failed'
            files, stderr = model(after.pop('t'), img)
            after.update(('t' + sfx, b) for sfx, b in files)
            args = img + args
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
        if stderr:
            open(os.path.join(c, 'stderr'), 'wb').write(stderr)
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
