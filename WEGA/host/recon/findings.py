#!/usr/bin/env python3
"""findings.py PROG: brings compare/PROG/findings.json up to the current model and writes FINDINGS.md from it.
findings.py -w PROG ...: writes FINDINGS.md only, nothing is measured; -w alone: of all programs with a findings.json.

The status is measured only for the programs with a model of the old compiler v0p (MODELS; oldcc.sh model
PROG first); for the others the json is taken as it is (byte-identical programs: every function exact). The status comes from strictcmp and is never
edited by hand: exact (strictcmp -c finds no difference), masked (strictly equal, but call against calr differs: the old cas,
OLDCC.md D17), open (strictly different; lines = differing lines). Written by hand: note, for an open difference, an odd
source form, a guessed name, dead code; base and deviations, the source the program comes from and each place that differs from it
(increments/171-odd-forms.md; checked by basecmp.py check). Which function needs which switch: host/OLDCC_SWITCHES_<VERSION>.md.
A program with "comparison" in its json (cas) is measured the same way, by the model in RECON_TMP (d12model.py).
"""
import json
import os
import subprocess
import sys

# the programs with a model of the old compiler v0p (oldcc.sh model PROG)
MODELS = ['cparse', 'popt', 'codgen', 'spopt', 'scparse', 'scodgen', 'cpp']
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))


def measure(tools, opts):
    r = subprocess.run([sys.executable, os.path.join(HERE, 'strictcmp.py')] + opts, cwd=os.path.dirname(tools),
                       env=dict(os.environ, RECON_PROG=tools), capture_output=True, text=True)
    res = {}
    for line in r.stdout.split('\n'):
        f = line.split()
        if len(f) > 2 and f[-1] == 'SAME':
            res[f[0]] = 0
        elif len(f) > 2 and f[-2] == 'DIFF':
            res[f[0]] = int(f[-1])
    if not res:
        sys.exit('no result from strictcmp: run oldcc.sh model first\n' + r.stderr[-400:])
    return res


def main():
    if sys.argv[1] == '-w':
        comp = os.path.join(REPO, 'compare')
        for prog in sys.argv[2:] or sorted(p for p in os.listdir(comp) if os.path.exists(os.path.join(comp, p, 'findings.json'))):
            d = json.load(open(os.path.join(comp, prog, 'findings.json')))
            if 'functions' in d:	# a library has members
                write_md(d, os.path.join(comp, prog, 'FINDINGS.md'), prog)
        return
    prog = sys.argv[1]
    tools = os.path.join(REPO, 'compare', prog)
    path = os.path.join(tools, 'findings.json')
    d = json.load(open(path))
    if prog not in MODELS and 'comparison' not in d:	# no model: the program is byte-identical (checkall), only FINDINGS.md is written
        write_md(d, os.path.join(tools, 'FINDINGS.md'), prog)
        return
    strict = measure(tools, [])
    forms = measure(tools, ['-c'])
    for name, f in d['functions'].items():
        if f.get('status') == 'crt0':
            continue
        f.pop('lines', None)
        if name not in strict:
            f['status'] = 'open'
            f['lines'] = -1
        elif strict[name]:
            f['status'] = 'open'
            f['lines'] = strict[name]
        elif forms.get(name):
            f['status'] = 'masked'
            f['lines'] = forms[name]
        else:
            f['status'] = 'exact'
    d['measured_at'] = subprocess.run(['git', '-C', REPO, 'log', '-1', '--format=%h'], capture_output=True,
                                      text=True).stdout.strip()
    json.dump(d, open(path, 'w'), indent=1)
    open(path, 'a').write('\n')
    write_md(d, os.path.join(tools, 'FINDINGS.md'), prog)


def cell(t):
    """a text for a cell of a Markdown table"""
    return str(t).replace('|', '\\|').replace('\n', ' ')


def write_deviations(o, d, fn):
    if 'base' not in d:
        return
    o.write('\n## Differences from the base\n\nBase: %s (tree and directory, `host/recon/basecmp.py`). wega: a real change; suspect: a form our compiler needs '
            'for the bytes, its group in `host/ODD_FORMS.md`.\n' % d['base'])
    other = [k for k in fn if 'base' in fn[k]]
    if other:
        o.write('From another base: %s.\n' % ', '.join('%s (%s)' % (k, fn[k]['base']) for k in other))
    rows = [(k, x) for k in sorted(fn, key=lambda k: fn[k]['orig']) for x in fn[k].get('deviations', [])]
    for verdict, last in (('suspect', 'Group'), ('wega', 'Reason')):
        part = [(k, x) for k, x in rows if x['verdict'] == verdict]
        if not part:
            continue
        head = ['Function', 'Base', 'Ours'] + (['Bytes'] if verdict == 'suspect' else []) + [last]
        o.write('\n### %s\n\n| %s |\n|%s\n' % (verdict, ' | '.join(head), '---|' * len(head)))
        for k, x in part:
            c = [k, x['base'], x['ours']] + ([x.get('bytes', ''), x.get('group', '')] if verdict == 'suspect' else [x.get('reason', '')])
            c[1:3] = [cell(t) if t[0] in '(-' or '`' in t else '`%s`' % cell(t) for t in c[1:3]]
            o.write('| %s |\n' % ' | '.join(c[:3] + [cell(t) for t in c[3:]]))


def write_md(d, path, prog):
    fn = {k: f for k, f in d['functions'].items() if f.get('status') not in ('crt0', 'libc', 'lib')}
    st = lambda s: sorted((k for k, f in fn.items() if f['status'] == s), key=lambda k: fn[k]['orig'])
    with open(path, 'w') as o:
        o.write('# %s: findings\n\nGenerated by `host/recon/findings.py %s` from `findings.json`, do not edit.\n\n' % (prog, prog))
        o.write('Against %s, built with %s%s. %d functions: %d exact, %d masked, %d open.\n\n' % (
            d['binary'], d['compiler'], ', commit ' + d['measured_at'] if 'measured_at' in d else '', len(fn),
            len(st('exact')), len(st('masked')), len(st('open'))))
        if 'measured_at' in d:
            o.write('exact: no difference in `strictcmp -c`, jump and call targets included. masked: strictly equal, `call` against `calr` differs (the old cas, `OLDCC.md` '
                    'D17). open: strictly different. Which switch a function needs: `host/OLDCC_SWITCHES_<VERSION>.md`.\n\n')
        else:
            o.write('exact: the program is byte-identical with the original (`host/tools/checkall.sh`).\n\n')
        for s, title in (('open', 'Open'), ('masked', 'Masked')):
            if not st(s):
                continue	# an empty section is left out
            o.write('## %s\n\n' % title)
            o.write('| Function | Address | Lines | Note |\n|---|---|---|---|\n')
            for k in st(s):
                o.write('| %s | %s | %s | %s |\n' % (k, fn[k]['orig'], fn[k].get('lines', ''), cell(fn[k].get('note', ''))))
            o.write('\n')
        notes = [k for k in st('exact') if fn[k].get('note')]
        o.write('## Exact, with a note\n\nOdd source forms, guessed names, dead code: the bytes fit, what was really written is not known.\n\n')
        o.write('| Function | Address | Note |\n|---|---|---|\n')
        for k in notes:
            o.write('| %s | %s | %s |\n' % (k, fn[k]['orig'], cell(fn[k]['note'])))
        write_deviations(o, d, fn)


if __name__ == '__main__':
    main()
