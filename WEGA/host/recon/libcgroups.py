#!/usr/bin/env python3
"""libcgroups.py [-n TRIES] [-s] [-u PROG,PROG,...]: how few libc-vN variants the reconstructed programs need.

Input: host/LIBC_MEMBERS.md (host/recon/libcmatrix.py): per program its crt0 and source dates, the library it links and
per member its position in the program's libc part and its version. The nonsegmented table (libc) is analysed, -s the
segmented one (slibc). One row per binary (libcmatrix.py merges hard links).

Two programs are compatible when no member is needed in two versions and no two members lie in the opposite order (the
archive order decides the link order). A group of programs can share one library when its members agree in version
and the union of their orders has no cycle (the library is that order). __callex is left out of the order: its few
instructions are found at more than one place.

Output (markdown):
1. The lower bound: a set of programs that are pairwise incompatible (each needs a library of its own), found by random
   greedy cliques; the number of libraries the build has now.
2. Groupings: greedy over the programs by date (crt0, else the newest source date) and over TRIES random orders; each
   group with its date window, the libraries its programs link now and the programs.
3. The fit against the libraries of the build (the member orders behind the table of LIBC_MEMBERS.md): every program
   that fits more than one library, or not its own, with all that fit; per library its users, their date window and
   the programs that fit only there.
What the walk does not see is not checked: members without code (data, ctype_, errlst), members too small to be
found (__callex, _cleanup of exit), and so the place of a stub among them. A fit is a candidate: the program linked
with that library and compared (cmp) decides (2026-11-30: tee fits libc-v4, link, unlink, sync and test did not:
_cleanup missing in v1, a stub of v4 in another place).
-u PROG,...: whether these programs can share one library, and its member order (a topological merge of their orders,
ties in the order of the first program that has the member)."""
import os
import random
import re
import sys
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
TOP = os.path.normpath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(TOP, 'host', 'LIBC_MEMBERS.md')


def dkey(d):
    m = re.match(r'(\d\d)/(\d\d)/(\d\d)$', d)
    return (int(m[3]), int(m[1]), int(m[2])) if m else None


def fmt(d):
    return '%02d/%02d/%02d' % (d[1], d[2], d[0]) if d else '-'


def load(seg):
    text = open(SRC).read()
    sec = text.split('## slibc (segmented)')
    part = sec[1] if seg else sec[0]
    main, libs = part.split('### The libraries of the build')
    L = [l for l in main.split('\n') if l.startswith('| ')]
    head = [c.strip() for c in L[0].split('|')[1:-1]]
    P = []
    for l in L[1:]:
        c = [x.strip() for x in l.split('|')[1:-1]]
        if not c or c[0] == '---':
            continue
        mem = {}
        for name, cell in zip(head[6:], c[6:]):
            if cell:
                pos, v = cell.split(':', 1)
                mem[name] = (int(pos), v)
        order = [k for k in sorted(mem, key=lambda k: mem[k][0]) if k != '__callex']
        P.append(dict(rel=c[0], src=c[1], crt0=c[2], lib=c[5], date=dkey(c[2]) or dkey(c[1]),
                      ver={k: v for k, (_, v) in mem.items()}, order=order,
                      pairs={(a, b) for i, a in enumerate(order) for b in order[i + 1:]}))
    LIBS = {}
    for l in libs.split('\n'):
        c = [x.strip() for x in l.split('|')[1:-1]]
        if len(c) == 2 and c[0] not in ('Library', '---'):
            LIBS[c[0]] = [tuple(t.split(':', 1)[1].split(' ')) for t in c[1].split(', ')]
    return P, LIBS


def compat(a, b):
    if any(k in b['ver'] and b['ver'][k] != v for k, v in a['ver'].items()):
        return False
    return not any((y, x) in b['pairs'] for x, y in a['pairs'])


def merge(G):
    """the member order a library for the group G needs (None: versions or orders contradict)"""
    ver = {}
    for p in G:
        for k, v in p['ver'].items():
            if ver.setdefault(k, v) != v:
                return None
    adj, nodes, first = defaultdict(set), [], {}
    for p in G:
        for i, m in enumerate(p['order']):
            if m not in first:
                first[m] = len(nodes)
                nodes.append(m)
            if i:
                adj[p['order'][i - 1]].add(m)
    for m in ver:
        if m not in first:
            first[m] = len(nodes)
            nodes.append(m)
    indeg = defaultdict(int)
    for a in adj:
        for b in adj[a]:
            indeg[b] += 1
    ready = sorted([m for m in nodes if not indeg[m]], key=first.get)
    out = []
    while ready:
        m = ready.pop(0)
        out.append(m)
        for b in adj[m]:
            indeg[b] -= 1
            if not indeg[b]:
                ready.append(b)
        ready.sort(key=first.get)
    return [(m, ver[m]) for m in out] if len(out) == len(nodes) else None


def greedy(P, C, order):
    groups = []
    for k in order:
        for g in groups:
            if all(C[k][j] for j in g) and merge([P[j] for j in g + [k]]):
                g.append(k)
                break
        else:
            groups.append([k])
    return groups


def fits(p, lib):
    pos = {m: k for k, (m, v) in enumerate(lib)}
    ver = dict(lib)
    if any(m not in ver or ver[m] != v for m, v in p['ver'].items()):
        return False
    o = [pos[m] for m in p['order']]
    return o == sorted(o)


def current(p, seg):
    if p['lib'] in ('libc.a', '-lc', 'slibc.a'):
        return ('slibc' if seg else 'libc') + ' (shipped)'
    return re.sub(r'\.a$', '', p['lib'].split(', ')[-1])


def show(P, groups, title):
    print('\n### %s: %d groups\n' % (title, len(groups)))
    print('| programs | dates | linked now | programs |\n|---|---|---|---|')
    for g in sorted(groups, key=lambda g: min(P[k]['date'] or (99,) for k in g)):
        ds = [P[k]['date'] for k in g if P[k]['date']]
        now = defaultdict(int)
        for k in g:
            now[P[k]['lib']] += 1
        print('| %d | %s .. %s | %s | %s |' % (len(g), fmt(min(ds)) if ds else '-', fmt(max(ds)) if ds else '-',
              ', '.join('%s x%d' % x for x in sorted(now.items())), ' '.join(os.path.basename(P[k]['rel']) for k in g)))


def main():
    a = sys.argv[1:]
    tries, seg, union = 3000, False, None
    while a:
        if a[0] == '-n':
            tries = int(a[1])
            a = a[2:]
        elif a[0] == '-s':
            seg = True
            a = a[1:]
        elif a[0] == '-u':
            union = a[1].split(',')
            a = a[2:]
        else:
            sys.exit(__doc__)
    P, LIBS = load(seg)
    if union:
        G = [next(p for p in P if p['rel'] == u or os.path.basename(p['rel']) == u) for u in union]
        m = merge(G)
        print('cannot share a library' if m is None else '%d members: %s' % (len(m), ', '.join('%s %s' % x for x in m)))
        return
    n = len(P)
    C = [[compat(P[i], P[j]) for j in range(n)] for i in range(n)]
    random.seed(1)
    lb = []
    for _ in range(tries):
        o = list(range(n))
        random.shuffle(o)
        cl = []
        for k in o:
            if all(not C[k][j] for j in cl):
                cl.append(k)
        if len(cl) > len(lb):
            lb = cl
    now = sorted({current(p, seg) for p in P})
    print('# libc variants (%s), from %s\n' % ('slibc' if seg else 'libc', os.path.relpath(SRC, TOP)))
    print('%d programs; the build links %d libraries now (%s).\n' % (n, len(now), ', '.join(now)))
    print('Lower bound: %d programs pairwise incompatible, each needs a library of its own: %s.' % (
        len(lb), ' '.join(sorted(os.path.basename(P[k]['rel']) for k in lb))))
    byd = greedy(P, C, sorted(range(n), key=lambda k: P[k]['date'] or (99,)))
    best = byd
    for _ in range(tries):
        o = list(range(n))
        random.shuffle(o)
        g = greedy(P, C, o)
        if len(g) < len(best):
            best = g
    show(P, byd, 'Greedy by date')
    if len(best) < len(byd):
        show(P, best, 'Best of %d random orders' % tries)
    print('\n### The libraries of the build\n')
    print('| program | date | linked now | fits |\n|---|---|---|---|')
    users = defaultdict(list)
    for p in sorted(P, key=lambda p: p['date'] or (99,)):
        p['fits'] = [k for k in LIBS if fits(p, LIBS[k])]
        users[current(p, seg)].append(p)
        if len(p['fits']) > 1 or current(p, seg) not in p['fits']:
            print('| %s | %s | %s | %s |' % (p['rel'], fmt(p['date']), current(p, seg), ', '.join(p['fits']) or 'none'))
    print('\n| library | users | dates | only there |\n|---|---|---|---|')
    for k in sorted(users, key=lambda k: min(q['date'] or (99,) for q in users[k])):
        ds = [q['date'] for q in users[k] if q['date']]
        only = [os.path.basename(q['rel']) for q in users[k] if q['fits'] == [k]]
        print('| %s | %d | %s .. %s | %s |' % (k, len(users[k]), fmt(min(ds)) if ds else '-',
                                             fmt(max(ds)) if ds else '-', ' '.join(only)))


if __name__ == '__main__':
    main()
