#!/usr/bin/env python3
"""plzcases.py: the test cases of plzasmz8000 (host/PLZ, z8000/plzasm/tests/cases) from the corpus of as.

    host/tools/plzcases.py [--out DIR] [--jobs N] [--names FILE] [PATTERN]

The cases of compare/as (the generated ones of asgen.py and the hand-written ones of tests.txt) with one step
`as ARGS`: the original /bin/as of the WEGA root runs under the emulator (paths.py: EMU, WEGA_ROOT) in an empty
directory with the input files of the case; the result is written to OUT/NAME (default:
host/PLZ/z8000/plzasm/tests/cases, the format: tests/README.md there):

    args      the arguments, one per line (the program name not included)
    in/       the input files
    out/      every file afterwards that is new or changed
    stdout    the standard output
    status    the exit status

Cases the check cannot take are listed in OUT/SKIPPED with the reason: more than one step, a timeout of the
original (it loops), standard error output (the emulator's
messages: a crash of the original, its stack overflow). PATTERN: only the cases whose name contains it; --names FILE:
only the cases named in FILE (one per line, as SKIPPED lists them: the name up to a colon).
"""
import argparse
import concurrent.futures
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


def cases(wega):
    asdir = os.path.join(wega, 'compare', 'as')
    sys.path.insert(0, asdir)
    sys.path.insert(0, os.path.join(wega, 'host', 'recon'))
    import asgen
    import casefile
    for name, files, text in asgen.cases():
        yield name, files, [l[5:].strip() for l in text.splitlines() if l.startswith('step:')]
    for name, files, lines, _exp in casefile.blocks(os.path.join(asdir, 'tests.txt'), first='t.s'):
        steps = [l[5:].strip() for l in lines if l.startswith('step:')] or ['as -u -o t.o t.s']
        other = [l for l in lines if not l.startswith(('step:', 'expect:'))]
        yield name, files, steps + (['?' + l for l in other])


def data(v):
    return v if isinstance(v, bytes) else v.encode('latin-1')


def snapshot(d):
    out = {}
    for fn in sorted(os.listdir(d)):
        p = os.path.join(d, fn)
        if os.path.isfile(p):
            out[fn] = open(p, 'rb').read()
    return out


def run(case, emu, root, out):
    name, files, steps = case
    if len(steps) != 1 or not steps[0].startswith('as '):
        return name, 'steps: ' + ' | '.join(steps)
    args = shlex.split(steps[0])[1:]
    with tempfile.TemporaryDirectory(prefix='mkcases.') as d:
        for fn, v in files.items():
            with open(os.path.join(d, fn), 'wb') as f:
                f.write(data(v))
        before = snapshot(d)
        try:
            p = subprocess.run([emu, '-r', root, '-0', 'as', '/bin/as'] + args, cwd=d, stdout=subprocess.PIPE,
                               stderr=subprocess.PIPE, timeout=TIMEOUT)
        except subprocess.TimeoutExpired:
            return name, 'timeout of the original (%d s)' % TIMEOUT
        if p.returncode < 0 or p.stderr:	# the emulator reports a signal of the guest on its standard error
            return name, 'status %d, standard error: %s' % (p.returncode, p.stderr.decode('latin-1').strip()[:80])
        after = snapshot(d)
        c = os.path.join(out, name)
        shutil.rmtree(c, ignore_errors=True)
        os.makedirs(os.path.join(c, 'in'))
        os.makedirs(os.path.join(c, 'out'))
        for fn, v in before.items():
            open(os.path.join(c, 'in', fn), 'wb').write(v)
        for fn, v in after.items():
            if before.get(fn) != v:
                open(os.path.join(c, 'out', fn), 'wb').write(v)
        gone = [fn for fn in before if fn not in after]
        if gone:
            shutil.rmtree(c)
            return name, 'removes its input ' + ' '.join(gone)
        open(os.path.join(c, 'args'), 'w').write(''.join(a + '\n' for a in args))
        open(os.path.join(c, 'stdout'), 'wb').write(p.stdout)
        open(os.path.join(c, 'status'), 'w').write('%d\n' % p.returncode)
    return name, None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', default=os.path.join(paths.REPO, 'host', 'PLZ', 'z8000', 'plzasm', 'tests', 'cases'))
    ap.add_argument('--jobs', type=int, default=4)
    ap.add_argument('--names')
    ap.add_argument('pattern', nargs='?', default='')
    a = ap.parse_args()
    wega = paths.REPO
    emu = paths.EMU
    root = paths.WEGA_ROOT
    os.makedirs(a.out, exist_ok=True)
    names = {l.split(':')[0].strip() for l in open(a.names)} if a.names else None
    cs = [c for c in cases(wega) if a.pattern in c[0] and (names is None or c[0] in names)]
    skipped = []
    with concurrent.futures.ThreadPoolExecutor(a.jobs) as ex:
        for name, why in ex.map(lambda c: run(c, emu, root, a.out), cs):
            if why:
                skipped.append('%s: %s' % (name, why))
    if not a.pattern and not names:
        open(os.path.join(a.out, 'SKIPPED'), 'w').write(''.join(s + '\n' for s in sorted(skipped)))
    print('%d cases, %d written, %d skipped' % (len(cs), len(cs) - len(skipped), len(skipped)))
    for s in skipped:
        print('  skipped ' + s)


if __name__ == '__main__':
    main()
