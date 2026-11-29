#!/usr/bin/env python3
"""symptoms.py - the catalog of symptoms (host/SYMPTOMS.md) and the notes of every compare/*/findings.json.

Usage:
  symptoms.py find WORD ...   the entries and the notes that hold the words (case does not matter; an entry by its
                              title, keywords and text, ranked by the words found), best first
  symptoms.py write           the line "Examples:" of every entry from the notes that name it ("symptoms": ["S-..."])
  symptoms.py check           a note that names an unknown entry, an entry without an example; exit status 1 then

A function names its entries in findings.json: "functions": {NAME: {..., "note": "...", "symptoms": ["S-REG-RELOAD"]}}.
"""
import glob
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))
CATALOG = os.path.join(REPO, 'host', 'SYMPTOMS.md')
HEAD = re.compile(r'^### (S-[A-Z0-9-]+)\s+(.*)$')


def entries(text):
    """[(id, title, text of the entry)] of the catalog"""
    out, cur = [], None
    for line in text.split('\n'):
        m = HEAD.match(line)
        if m:
            cur = [m.group(1), m.group(2), []]
            out.append(cur)
        elif line.startswith('## ') or line.startswith('<a id='):
            cur = None
        elif cur is not None:
            cur[2].append(line)
    return [(i, t, '\n'.join(x)) for i, t, x in out]


def notes():
    """[(program, function, status, note, [symptoms])] of every findings.json"""
    out = []
    for f in sorted(glob.glob(os.path.join(REPO, 'compare', '*', 'findings.json'))):
        prog = os.path.basename(os.path.dirname(f))
        d = json.load(open(f))
        for name, v in d.get('functions', {}).items():
            if isinstance(v, dict) and (v.get('note') or v.get('symptoms')):
                out.append((prog, name, v.get('status', ''), v.get('note', ''), v.get('symptoms', [])))
    return out


def find(words):
    ws = [w.lower() for w in words]
    text = open(CATALOG).read()
    rank = []
    for i, t, body in entries(text):
        kw = re.search(r'^Keywords:(.*?)(?=^\S)', body + '\nX', re.S | re.M)
        kw = (kw.group(1) if kw else '').lower()
        whole = (t + '\n' + body).lower()
        score = sum(3 if w in kw else (1 if w in whole else 0) for w in ws)
        if score:
            rank.append((score, i, t))
    for s, i, t in sorted(rank, key=lambda x: (-x[0], x[1])):
        print('%-16s %s' % (i, t))
    hits = [(p, n, st, note, sy) for p, n, st, note, sy in notes() if all(w in note.lower() for w in ws)]
    if hits:
        print('\nnotes with all the words (%d):' % len(hits))
        for p, n, st, note, sy in hits[:40]:
            print('  %s %s [%s]%s: %s' % (p, n, st, (' ' + ','.join(sy)) if sy else '', note[:150]))
    return 0


def write():
    text = open(CATALOG).read()
    ids = {i for i, t, b in entries(text)}
    ex = {i: [] for i in ids}
    for p, n, st, note, sy in notes():
        for s in sy:
            if s in ex:
                ex[s].append('%s %s' % (p, n))
    out, cur = [], None
    for line in text.split('\n'):
        m = HEAD.match(line)
        if m:
            cur = m.group(1)
        if line.startswith('Examples:') and cur:
            xs = ex.get(cur, [])
            line = 'Examples (%d, generated): %s' % (len(xs), ', '.join(xs)) if xs else 'Examples: (generated) none yet'
        out.append(line)
    with open(CATALOG, 'w') as f:
        f.write('\n'.join(wrap_examples(out)))
    print('%s: %d entries, %d notes with an entry' % (os.path.relpath(CATALOG, REPO), len(ids),
                                                     sum(1 for x in notes() if x[4])))
    return 0


def wrap_examples(lines):
    """the generated Examples line wrapped at 120 columns (the continuation lines start with two blanks)"""
    out, skip = [], False
    for line in lines:
        if skip and line.startswith('  '):
            continue                      # an old continuation of an Examples line (the entry ends with it)
        skip = False
        if line.startswith('Examples'):
            words, cur = line.split(' '), ''
            for w in words:
                if cur and len(cur) + 1 + len(w) > 120:
                    out.append(cur)
                    cur = '  ' + w
                else:
                    cur = (cur + ' ' + w) if cur else w
            out.append(cur)
            skip = True
            continue
        out.append(line)
    return out


def check():
    ids = {i for i, t, b in entries(open(CATALOG).read())}
    bad = 0
    used = set()
    for p, n, st, note, sy in notes():
        for s in sy:
            used.add(s)
            if s not in ids:
                print('%s %s: unknown entry %s' % (p, n, s))
                bad += 1
    for i in sorted(ids - used):
        print('%s: no example' % i)
    print('symptoms check: %d entries, %d unknown names' % (len(ids), bad))
    return 1 if bad else 0


def main():
    a = sys.argv[1:]
    if a[:1] == ['find'] and len(a) > 1:
        return find(a[1:])
    if a == ['write']:
        return write()
    if a == ['check']:
        return check()
    sys.exit(__doc__)


if __name__ == '__main__':
    sys.exit(main())
