#!/usr/bin/env python3
"""plzdec.py - decompiler of the code of plzcg into PLZ/SYS (increment 170, step 4)

    plzdec.py SYM [-p ADDR ...] [-m MODULE ...] [-w DIR] [-c] [-u] [-v]

SYM: the symbol file of a program (lines, # starts a comment):
    program FILE [DFILE]                the program below the root (usr/bin/plzsys); DFILE: its data file (usr/lib/plzcg2d)
    mod NAME CLO CHI DLO DHI [SLO]      a module: its code and its data (hex), SLO the start of its string constants and CASE tables
    asm CLO CHI                         code that is not PLZ/SYS
    const NAME VALUE                    a constant (printed in every module that uses its name)
    type NAME DEF                       RECORD [f g TYPE h TYPE], ARRAY [n TYPE], ^TYPE
    var ADDR NAME TYPE [extern]         TYPE: BYTE WORD INTEGER SHORT_INTEGER LONG LONG_INTEGER, ^T, [n T], [n m T], a type name
    proc ADDR NAME [(p T, p T)] [(r T)] a procedure; without the lists they are read off the code
    loc PADDR OFF NAME [TYPE]           a frame variable of the procedure at PADDR (OFF as FFF0)
    note ADDR TEXT                      the comment before the procedure
-p: the procedures at ADDR; -m: the module (default: all); -w: write the modules into DIR; -b: what the module bounds may be; -c: compile them (plz of the
tree under the emulator) and compare with the original, the relocations resolved with SYM; -u: list what is open.
"""
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../tools'))
import paths  # noqa: E402
import z8k  # noqa: E402
from sout import SOut  # noqa: E402

CC = z8k.COND
NEG = {'lt': 'ge', 'ge': 'lt', 'le': 'gt', 'gt': 'le', 'ule': 'ugt', 'ugt': 'ule', 'eq': 'ne', 'ne': 'eq', 'c': 'nc', 'nc': 'c',
       'mi': 'pl', 'pl': 'mi'}
REL = {'eq': '=', 'ne': '<>', 'c': '<', 'nc': '>=', 'ule': '<=', 'ugt': '>', 'lt': '<', 'ge': '>=', 'le': '<=', 'gt': '>'}
SIZE = {'BYTE': 1, 'SHORT_INTEGER': 1, 'WORD': 2, 'INTEGER': 2, 'LONG': 4, 'LONG_INTEGER': 4}
SIMPLE = set(SIZE)


# ---------------------------------------------------------------- expressions
class E:
    """op, args: c(v) m(addr) ga(a) fa(off) + - * / % s/ s% & | ^ neg com abs zx sx tr hi call(node,k) mk(hi,lo); sz 1 2 4"""
    __slots__ = ('op', 'a', 'sz', 'f')

    def __init__(self, op, a, sz=2, f=None):
        self.op, self.a, self.sz, self.f = op, a, sz, f

    def __repr__(self):
        return '%s%d(%s)' % (self.op, self.sz, ','.join(map(repr, self.a)))

    def eq(self, o):
        return isinstance(o, E) and self.op == o.op and self.sz == o.sz and len(self.a) == len(o.a) and \
            all((x.eq(y) if isinstance(x, E) else x == y) for x, y in zip(self.a, o.a))


def C(v, sz=2):
    return E('c', (v,), sz)


class Call:
    res = None          # the results by the heading of the caller (extp)

    def __init__(self, addr, args, pc):
        self.addr, self.args, self.pc = addr, args, pc


def has_call(e):
    if not isinstance(e, E):
        return False
    return e.op == 'call' or any(has_call(x) for x in e.a if isinstance(x, E))


def lastcall(e):
    if not isinstance(e, E):
        return -1
    r = max([lastcall(x) for x in e.a if isinstance(x, E)] or [-1])
    return max(r, e.a[0].pc) if e.op == 'call' else r


# ---------------------------------------------------------------- symbols and types
class Sym:
    def __init__(self, fn):
        self.mods, self.types, self.vars, self.procs, self.locs, self.notes = [], {}, {}, {}, {}, {}
        self.asm, self.consts, self.torder, self.program, self.raw = [], {}, [], None, []
        self.opts = {}
        self.defrec, self.mnotes = [], {}
        self.glob, self.hand, self.semn = [], set(), []
        self.nm, self.vnames, self.vnotes, self.enums, self.sems, self.semf = {}, {}, {}, {}, {}, {}
        self.ext, self.refb, self.extp, self.own, self.nstk = {}, {}, {}, {}, {}
        for ln in self.lines(fn):
            if ln == 'endinclude\n':        # the modules of an included file are made with the first program
                self.hand |= set(m['name'] for m in self.mods)
                continue
            ln = ln.split('#@')[0].rstrip()
            if not ln.strip() or ln.lstrip().startswith('#'):
                continue
            w = ln.split()
            k = w[0]
            if k == 'program':
                self.program = w[1]
                self.dprogram = w[2] if len(w) > 2 else w[1]
            elif k == 'mod':
                self.mods.append(dict(name=w[1], clo=int(w[2], 16), chi=int(w[3], 16), dlo=int(w[4], 16), dhi=int(w[5], 16),
                                      slo=int(w[6], 16) if len(w) > 6 else None))
            elif k == 'asm':
                self.asm.append((int(w[1], 16), int(w[2], 16)))
            elif k == 'hand':           # hand MODULE: its source is written by hand: not written, not compiled
                self.hand.add(w[1])
            elif k == 'n':              # n ADDR NAME [P ...] [> R ...] [| L ...] [; TEXT]: names in their order (- none), comment
                self.names(ln.split(None, 1)[1])
            elif k == 'v':              # v ADDR NAME [; TEXT]: the name of a variable, its comment
                a, _, c = ln.split(None, 1)[1].partition(';')
                a = a.split()
                self.vnames[int(a[0], 16)] = a[1]
                if c.strip():
                    self.vnotes[int(a[0], 16)] = c.strip()
            elif k == 'enum':           # enum NAME CONST=VALUE ...: constants (a name of its own for CHAR, DEC)
                for x in w[2:]:
                    n, v = x.split('=')
                    self.enums.setdefault(w[1], {})[int(v[1:], 16) if v[0] == '%' else int(v)] = n
            elif k == 'sem':            # sem ENUM KEY ...: ADDR a variable, PADDR.OFF a frame variable, REC.FIELD a field
                for x in w[2:]:
                    if ':' in x:                # ADDR:NAME a parameter, result or local by its name in the n line
                        a, _, o = x.partition(':')
                        self.semn.append((w[1], int(a, 16), o))
                        continue
                    a, _, o = x.partition('.')
                    if a in self.types:
                        self.semf[(a, o)] = w[1]
                    else:
                        self.sems[('f', int(a, 16), int(o, 16)) if o else ('g', int(a, 16))] = w[1]
            elif k == 'glob':           # glob ADDR: used by a module that is not PLZ/SYS
                self.glob.append((int(w[1], 16), 0))
            elif k == 'ext':            # ext MODULE ADDR TYPE: the type the EXTERNAL declaration of this module gives
                self.ext[(w[1], int(w[2], 16))] = self.ptype(ln.split(None, 3)[3])
            elif k == 'ref':            # ref PADDR ADDR BASE: the procedure reaches ADDR as an element of the variable at BASE
                self.refb[(int(w[1], 16), int(w[2], 16))] = int(w[3], 16)
            elif k == 'extp':           # extp MODULE ADDR (p T ...) (r T ...): the EXTERNAL heading of this module
                m = re.match(r'\s*extp\s+(\w+)\s+([0-9A-Fa-f]+)\s*\((.*?)\)\s*(\((.*?)\))?\s*$', ln)
                self.extp[(m.group(1), int(m.group(2), 16))] = [[self.parg(x) for x in (y or '').split(',') if x.strip()]
                                                                for y in (m.group(3), m.group(5))]
            elif k == 'defrec':         # defrec REC [REC ...]: what a pointer without a type points to, by the offsets used
                self.defrec = w[1:]
            elif k == 'const':
                self.consts[w[1]] = w[2]
            elif k == 'type':
                self.types[w[1]] = self.ptype(ln.split(None, 2)[2])
                self.torder.append(w[1])
            elif k == 'var':
                r = ln.split(None, 3)
                t = r[3]
                self.vars[int(w[1], 16)] = [w[2], self.ptype(t)]
            elif k == 'proc':
                m = re.match(r'\s*proc\s+([0-9A-Fa-f]+)\s+(\w+)\s*(\((.*?)\))?\s*(\((.*?)\))?\s*$', ln)
                p = dict(name=m.group(2), args=None, res=None)
                if m.group(3):
                    p['args'] = [self.parg(x) for x in m.group(4).split(',') if x.strip()]
                    p['res'] = [self.parg(x) for x in (m.group(6) or '').split(',') if x.strip()]
                self.procs[int(m.group(1), 16)] = p
            elif k == 'loc':
                self.locs[(int(w[1], 16), int(w[2], 16))] = (w[3], self.ptype(' '.join(w[4:])) if len(w) > 4 else None)
            elif k == 'nstack':         # nstack PADDR N: the words of parameters on the stack, where the procedure does not use them
                self.nstk[int(w[1], 16)] = int(w[2])
            elif k == 'own':            # own PADDR OFF TYPE: the type in the procedure itself; the callers declare the one of loc
                self.own[(int(w[1], 16), int(w[2], 16))] = self.ptype(' '.join(w[3:]))
            elif k == 'note':
                self.notes[int(w[1], 16)] = ln.split(None, 2)[2]
            elif k == 'mnote':          # mnote MODULE TEXT: the comment at the head of the module
                self.mnotes[w[1]] = ln.split(None, 2)[2]
            elif k == 'opt':            # opt ADDR WORD: a hint for the source form of the procedure
                self.opts.setdefault(int(w[1], 16), []).append(' '.join(w[2:]))
            else:
                sys.exit('%s: %s' % (fn, ln))
        self.canonall()

    def lines(self, fn):
        for ln in open(fn):
            if ln.startswith('include '):       # include FILE: beside this file
                yield from self.lines(os.path.join(os.path.dirname(fn), ln.split()[1]))
                if 'done' in ln.split()[2:]:
                    yield 'endinclude\n'
            else:
                yield ln

    def names(self, s):
        s, _, c = s.partition(';')
        s, _, l = s.partition('|')
        s, _, r = s.partition('>')
        w = s.split()
        a = int(w[0], 16)
        self.nm[a] = (w[2:], r.split(), l.split())
        if a in self.procs:
            self.procs[a]['name'] = w[1]
        else:
            self.procs[a] = dict(name=w[1], args=None, res=None)
        if c.strip():
            self.notes[a] = c.strip()

    def canon(self, t):
        """the names of pointer types replaced by what they are (tname gives the name back)"""
        if isinstance(t, str):
            d = self.types.get(t)
            return self.canon(d) if d is not None and d[0] == 'ptr' else t
        if t[0] == 'ptr':
            return ('ptr', self.canon(t[1]))
        if t[0] == 'arr':
            return ('arr', t[1], self.canon(t[2]))
        return ('rec', tuple((n, self.canon(x)) for n, x in t[1]))

    def canonall(self):
        self.types = dict((n, self.canon(t)) for n, t in self.types.items())
        for v in self.vars.values():
            v[1] = self.canon(v[1])
        for p in self.procs.values():
            for k in ('args', 'res'):
                if p[k] is not None:
                    p[k] = [(n, self.canon(t) if t else t) for n, t in p[k]]
        for k, (n, t) in self.locs.items():
            self.locs[k] = (n, self.canon(t) if t else t)

    def parg(self, s):
        w = s.split(None, 1)
        return (w[0], self.ptype(w[1]) if len(w) > 1 else None)

    def ptype(self, s):
        toks = re.findall(r'\^|\[|\]|[\w%*]+', s)
        t, n = self.pt(toks, 0)
        if n != len(toks):
            sys.exit('type: ' + s)
        return t

    def pt(self, k, i):
        if k[i] == '^':
            t, i = self.pt(k, i + 1)
            return ('ptr', t), i
        if k[i] == 'ARRAY':
            i += 1
        if k[i] == '[':
            i += 1
            dims = []
            while re.match(r'%?[0-9A-Fa-f]+$', k[i]) and (k[i][0].isdigit() or k[i][0] == '%'):
                dims.append(int(k[i][1:], 16) if k[i][0] == '%' else int(k[i]))
                i += 1
            t, i = self.pt(k, i)
            for d in reversed(dims):
                t = ('arr', d, t)
            return t, i + 1
        if k[i] == 'RECORD':
            i += 2
            fs, names = [], []
            while k[i] != ']':
                # names up to a type: the last word before the next name list is a type
                if k[i] in ('^', '[', 'ARRAY', 'RECORD') or k[i] in SIMPLE or (k[i] in self.types and names):
                    t, i = self.pt(k, i)
                    fs += [(n, t) for n in names]
                    names = []
                else:
                    names.append(k[i])
                    i += 1
            return ('rec', tuple(fs)), i + 1
        return k[i], i + 1

    def base(self, t):
        while isinstance(t, str) and t not in SIMPLE:
            if t not in self.types:
                sys.exit('unknown type ' + t)
            t = self.types[t]
        return t

    def size(self, t):
        t = self.base(t)
        if isinstance(t, str):
            return SIZE[t]
        if t[0] == 'ptr':
            return 2
        if t[0] == 'arr':
            return t[1] * self.esize(t[2])
        o = 0
        for n, ft in t[1]:
            o = self.align(o, ft) + self.size(ft)
        return o + (o & 1) if self.aligned(t) else o

    def esize(self, t):
        s = self.size(t)
        return s + (s & 1) if self.aligned(t) else s

    def aligned(self, t):
        t = self.base(t)
        if isinstance(t, str):
            return SIZE[t] > 1
        if t[0] == 'ptr':
            return True
        if t[0] == 'arr':
            return self.aligned(t[2])
        return True

    def align(self, o, t):
        return o + (o & 1) if self.aligned(t) else o

    def fields(self, t):
        o, r = 0, []
        for n, ft in self.base(t)[1]:
            o = self.align(o, ft)
            r.append((n, o, ft))
            o += self.size(ft)
        return r

    def tname(self, t, used=None):
        """the text of a type in a declaration; pointers get a name"""
        if isinstance(t, str):
            if used is not None and t not in SIMPLE:
                used.add(t)
            return t
        if t[0] == 'ptr':
            n = self.pname(t)
            if used is not None:
                used.add(n)
            return n
        if t[0] == 'arr':
            return 'ARRAY [%d %s]' % (t[1], self.tname(t[2], used))
        return 'RECORD [%s]' % ' '.join('%s %s' % (n, self.tname(x, used)) for n, x in t[1])

    def pname(self, t):
        for n, d in self.types.items():
            if d == t:
                return n
        x = t[1]
        b = {'BYTE': 'PB', 'WORD': 'PW', 'INTEGER': 'PI', 'LONG': 'PL', 'LONG_INTEGER': 'PLI', 'SHORT_INTEGER': 'PSI'}
        n = b.get(x) if isinstance(x, str) else None
        if n is None:
            n = 'P' + (x if isinstance(x, str) else self.pname(x) if x[0] == 'ptr' else 'ARR%d' % len(self.types))
        self.types[n] = t
        self.torder.append(n)
        return n


# ---------------------------------------------------------------- the program
class Prog:
    def __init__(self, fn):
        self.sym = s = Sym(fn)
        self.code = self.parts(s.program)[0]
        self.data = self.parts(s.dprogram)[1]
        self.ins, self.at = [], {}
        buf, pc = z8k.Buf(self.code, 0), 0
        while pc + 2 <= len(self.code):
            i = z8k.decode(buf, pc, False) if self.code[pc:pc + 2] != b'\0\0' else None
            if i is None:
                pc += 2
                continue
            self.at[pc] = len(self.ins)
            self.ins.append(i)
            pc = i.end
        self.procs = {}
        st = []
        for k, i in enumerate(self.ins):
            if z8k.text(i) == 'push\t@r15,r14' and k + 1 < len(self.ins) and z8k.text(self.ins[k + 1]) == 'ld\tr14,r15':
                if not any(lo <= i.pc < hi for lo, hi in s.asm):
                    st.append(k)
        ends = st[1:] + [len(self.ins)]
        for k, e in zip(st, ends):
            # the end: the ret behind pop r14
            j = k
            while not (self.ins[j].mn == 'ret' and z8k.text(self.ins[j - 1]) == 'pop\tr14,@r15'):
                j += 1
            p = Proc(self, k, j)
            self.procs[p.addr] = p
        for a, p in s.procs.items():
            if a not in self.procs:
                self.procs[a] = Asm(a, p)
        self.refs = {}
        self.tables = {}
        for p in self.order():
            p.build()
        for a in list(self.refs):       # the CASE tables are no variables
            if any(lo <= a < hi for lo, hi in self.tables.items()):
                del self.refs[a]
        for m in s.mods:
            t = [a for a in self.tables if m['dlo'] <= a < m['dhi']]
            if m['slo'] is None and t:
                m['slo'] = min(t)
        self.strs()
        self.mkvars()
        self.infer()
        self.targets()
        for a, n in s.vnames.items():
            if a in self.vars:
                self.vars[a][0] = n
            else:
                s.hand or print('v %04x %s: no variable' % (a, n))
        self.semprop()

    def parts(self, f):
        a = SOut(open(os.path.join(paths.WEGA_ROOT, f), 'rb').read())
        c = a.segs[0]['code']
        return bytes(a.image[:c]), bytes(a.image[c:])

    def order(self):
        return [self.procs[a] for a in sorted(self.procs) if isinstance(self.procs[a], Proc)]

    def mod(self, a, kind='c'):
        for m in self.sym.mods:
            if m[kind + 'lo'] <= a < m[kind + 'hi']:
                return m
        return None

    def strs(self):
        """the lengths of the string constants: up to the next one or the first table"""
        for m in self.sym.mods:
            if m['slo'] is None:
                continue
            t = min([a for a in self.tables if m['dlo'] <= a < m['dhi']] + [m['dhi']])
            l = sorted(a for a in self.refs if m['slo'] <= a < t) + [t]
            for a, b in zip(l, l[1:]):
                raw = self.data[a:b]
                if b == t and raw.endswith(b'\0') and len(raw) > 1 and b & 1 == 0:
                    raw = raw[:-1]
                Proc.strlen[a] = len(raw)

    def cross(self):
        """what the other modules use: xp the procedures, xg the variables"""
        self.xp, self.xg = set(), set()
        for m in self.sym.mods:
            M = Mod(self, m)
            M.text()
            self.xp |= M.up - set(p.addr for p in M.procs)
            self.xg |= set(a for a in M.ug if not m['dlo'] <= a < m['dhi'])
        for a, n in self.sym.glob:
            (self.xp if a in self.procs else self.xg).add(a)

    xp = xg = ()

    # the variables: those of SYM, the referenced addresses
    def mkvars(self):
        s = self.sym
        self.vars = dict((a, v[:]) for a, v in s.vars.items())
        self.open = set()
        for a, acc in self.refs.items():
            if self.cover(a) is None and not self.isstr(a):
                if a in self.vars:
                    continue
                sz = acc.get('sz', 0)
                self.vars[a] = ['x%04X' % a, None]
                self.open.add(a)
        # default sizes: arrays up to the next variable
        al = sorted(self.vars)
        for k, a in enumerate(al):
            if self.vars[a][1] is None:
                acc = self.refs[a]
                m = self.mod(a, 'd')
                nx = al[k + 1] if k + 1 < len(al) else len(self.data)
                if m:
                    nx = min(nx, m['slo'] or m['dhi'], m['dhi']) if nx > a else nx
                if acc.get('lda') or acc.get('idx') or not acc.get('sz'):
                    sz = acc.get('esz', acc.get('sz', 1)) or 1
                    n = max(1, (nx - a) // sz)
                    if n == 1 and not acc.get('idx'):
                        if sz == 1:
                            self.vars[a][1] = 'BYTE'
                        continue
                    self.vars[a][1] = ('arr', n, {1: 'BYTE', 2: 'WORD', 4: 'LONG'}[sz])

    def isstr(self, a):
        m = self.mod(a, 'd')
        return bool(m and m['slo'] is not None and a >= m['slo'])

    def cover(self, a):
        if a in self.vars:
            return a
        for b, (n, t) in self.vars.items():
            if t is not None and b < a < b + self.sym.size(t):
                return b
        return None

    # ---------------------------------------------------------- types
    cur = None

    def vtype(self, a):
        if (self.cur, a) in self.sym.ext:
            return self.sym.canon(self.sym.ext[(self.cur, a)])
        t = self.vars[a][1]
        return t if t is not None else self.ty.get(('g', a))

    def infer(self):
        self.ty, s = {}, self.sym
        for p in self.order():
            sp = self.sym.procs.get(p.addr)
            for k, (off, sz) in enumerate(p.params):
                if sp and sp['args'] is not None:
                    if k >= len(sp['args']):
                        sys.exit('%04x: %d parameters in the code' % (p.addr, len(p.params)))
                    if sp['args'][k][1]:
                        self.ty[('f', p.addr, off)] = sp['args'][k][1]
            for k, (off, sz) in enumerate(p.results):
                if sp and sp['res'] is not None and k < len(sp['res']) and sp['res'][k][1]:
                    self.ty[('f', p.addr, off)] = sp['res'][k][1]
        for (a, off), (n, t) in self.sym.locs.items():
            if t:
                self.ty[('f', a, off)] = t
        cons, rels, der, num = [], [], [], []
        self.cons = cons
        for p in self.order():
            p.walk(cons, rels, der, num)
        # the results of calls whose types are given: what takes them has the same type
        for a, b, p in cons:
            if isinstance(a, E) and isinstance(b, E) and b.op == 'call':
                k, t = self.key(a, p), self.typeof(b, p)
                if k and t and k not in self.ty and self.sym.size(t) == a.sz and (k[0] != 'g' or self.vars[k[1]][1] is None):
                    self.ty[k] = t
        # what the use of a variable itself says, before the assignments
        ev = {}
        for addr, sz, off, p in der:
            k = self.ptrkey(addr, p)
            if k and k not in self.ty and self.ksize(k) == 2:
                ev.setdefault(k, set()).add((off, sz))
        for k, x in ev.items():
            if any(o > 1 for o, z in x) and all(z >= 0 for o, z in x):
                for t in s.defrec:
                    fs = [(o, s.size(ft)) for n, o, ft in s.fields(t)]
                    if all(y in fs for y in x if y[1]):
                        self.ty[k] = ('ptr', t)
                        break
            elif (0, 1) in x and (0, 0) in x:
                self.ty[k] = ('ptr', 'BYTE')
            elif all(z in (-1, -2) for o, z in x):
                self.ty[k] = ('ptr', 'BA' if -1 in [z for o, z in x] else 'WA')
            elif x == {(0, 0)}:
                num.append((k, None))
        for x, p in num:
            k = x if p is None else self.key(x, p)
            if k and k not in self.ty and self.ksize(k) == 2 and not any(z for o, z in ev.get(k, ())):
                self.ty[k] = 'WORD'
        self.prop(cons)
        for rnd in range(12):
            ev = {}
            for addr, sz, off, p in der:         # what is dereferenced
                k = self.ptrkey(addr, p)
                if k and k not in self.ty and self.ksize(k) == 2:
                    ev.setdefault(k, set()).add((off, sz))
            if not ev:
                break
            rec = [k for k in ev if any(o > 1 for o, z in ev[k] if z)]
            if rec and s.defrec:
                for k in rec:
                    for t in s.defrec:
                        fs = [(o, s.size(ft)) for n, o, ft in s.fields(t)]
                        if all(x in fs for x in ev[k] if x[1]):
                            self.ty[k] = ('ptr', t)
                            break
                    else:
                        self.ty[k] = ('ptr', s.defrec[0])
                self.prop(cons)
                continue
            arr = [(k, -z) for k in ev for o, z in ev[k] if z < 0 and -z in (1, 2)]
            if arr:
                for k, z in arr:
                    self.ty[k] = ('ptr', 'BA' if z == 1 else 'WA')
                self.prop(cons)
                continue
            wk = [k for k in ev if any(z == 1 for o, z in ev[k]) or len(ev[k]) > 1 and any(z == 0 for o, z in ev[k])] or \
                [k for k in ev if any(z for o, z in ev[k])]
            for k in wk:
                zs = [z for o, z in ev[k]]
                if zs == [0]:
                    continue
                self.ty[k] = ('ptr', 'BYTE' if 1 in zs or 0 in zs else 'WORD' if 2 in zs else 'LONG')
            if not any(k in self.ty for k in wk):
                break
            self.prop(cons)
        for cc, a, b, p in rels:
            if cc in ('lt', 'ge', 'le', 'gt'):
                for x in (a, b):
                    k = self.key(x, p)
                    if k and k not in self.ty:
                        self.ty[k] = 'INTEGER' if x.sz == 2 else 'SHORT_INTEGER' if x.sz == 1 else 'LONG_INTEGER'
        self.prop(cons, False)

    def ksize(self, k):
        if k[0] == 'g':
            return 2 if self.vars[k[1]][1] is None else 0
        return 2

    def semprop(self):
        """the enumerations along assignments, comparisons, calls"""
        self.sem = dict(self.sym.sems)
        for t, a, o in self.sym.semn:
            q = self.procs.get(a)
            if isinstance(q, Proc):
                f = [x for x in [y[0] for y in q.params + q.results] + q.locoff if q.fname(x) == o]
                if not f:
                    sys.exit('sem %s %04x:%s: no such name' % (t, a, o))
                self.sem[('f', a, f[0])] = t
        ch = True
        while ch:
            ch = False
            for a, b, p in self.cons:
                for x, y in ((a, b), (b, a)):
                    k = self.key(x, p) if isinstance(x, E) else x
                    if k is None or k in self.sem or isinstance(x, E) and x.sz != 1:
                        continue
                    t = self.semof(y, p) if isinstance(y, E) else self.sem.get(y)
                    if t:
                        self.sem[k] = t
                        ch = True

    def semof(self, e, p):
        """the enumeration of the value e"""
        if e.op in ('zx', 'tr'):
            return self.semof(e.a[0], p)
        k = self.key(e, p)
        if k:
            return self.sem.get(k)
        if e.op == 'm' and self.sym.semf:
            b, o, x = self.split(e.a[0])
            if b.op not in ('ga', 'fa') and not x:
                t = self.typeof(b, p)
                if self.isptr(t):
                    r = self.sym.base(t)[1]
                    if isinstance(r, str) and not isinstance(self.sym.base(r), str) and self.sym.base(r)[0] == 'rec':
                        for n, fo, ft in self.sym.fields(r):
                            if fo == o:
                                return self.sym.semf.get((r, n))
        return None

    def targets(self):
        """variables for what initialized pointers point to"""
        for a in sorted(self.vars):
            t = self.vtype(a)
            if t is None or isinstance(t, str) or t[0] != 'ptr':
                continue
            v = int.from_bytes(self.data[a:a + 2], 'big')
            if v and self.cover(v) is None:
                nx = min([x for x in self.vars if x > v] + [self.mod(v, 'd')['dhi']])
                self.vars[v] = ['x%04X' % v, ('arr', nx - v, 'BYTE')]
                self.open.add(v)

    def show(self, k):
        if os.environ.get('PLZDEC_TYPE') == '%s %x' % (k[0], k[1] if k[0] == 'g' else k[1] << 16 | k[2]):
            import traceback
            print(k, self.ty[k], self.now, traceback.format_stack()[-2].split(chr(10))[0])

    def prop(self, cons, ptr=True):
        """the types along the assignments, comparisons and calls; ptr: pointers only"""
        ch = True
        while ch:
            ch = False
            for a, b, p in cons:
                for x, y in ((a, b), (b, a)):
                    k = self.key(x, p) if isinstance(x, E) else x
                    if k is None or k in self.ty:
                        continue
                    if k[0] == 'g' and self.vars[k[1]][1] is not None:
                        continue
                    t = self.typeof(y, p) if isinstance(y, E) else self.ty.get(y)
                    if t is None or (isinstance(y, E) and y.op == 'c'):
                        continue
                    if not isinstance(self.sym.base(t), str) and self.sym.base(t)[0] != 'ptr':
                        continue
                    if isinstance(x, E) and self.sym.size(t) != x.sz or ptr and isinstance(self.sym.base(t), str):
                        continue
                    self.ty[k] = t
                    self.now = (x, y, '%04x' % p.addr)
                    self.show(k)
                    ch = True

    def key(self, e, p):
        if e.op == 'm':
            a = e.a[0]
            if a.op == 'fa':
                return ('f', p.addr, a.a[0])
            if a.op == 'ga' and a.a[0] in self.vars:
                return ('g', a.a[0])
        if e.op == 'call':
            q = self.procs.get(e.a[0].addr) if e.a[0].res is None else None
            if isinstance(q, Proc) and e.a[1] < len(q.results):
                return ('f', q.addr, q.results[e.a[1]][0])
        return None

    def ptrkey(self, addr, p):
        """the variable whose value is the base pointer of addr"""
        e = addr
        while e.op in '+-' and isinstance(e.a[0], E):
            e = e.a[0]
        return self.key(e, p)

    def isptr(self, t):
        b = self.sym.base(t) if t is not None else None
        return b is not None and not isinstance(b, str) and b[0] == 'ptr'

    def incs(self, e, t):
        """the number of INC or DEC that gives pointer + constant (0: none)"""
        ts = self.sym.size(self.sym.base(t)[1])
        n = e.a[1].a[0]
        return n // ts if n % ts == 0 and n // ts <= 5 else 0

    def typeof(self, e, p):
        op = e.op
        if op == 'm':
            k = self.key(e, p)
            if k:
                t = self.vtype(k[1]) if k[0] == 'g' else self.ty.get(k)
                if t is None:
                    return None
                r = self.resolve(e.a[0], e.sz, p)
                return r[1] if r and r[1] else t
            r = self.resolve(e.a[0], e.sz, p)
            return r[1] if r else None
        if op == 'call':
            k = self.key(e, p)
            if k:
                return self.ty.get(k)
            q = self.procs.get(e.a[0].addr)
            if e.a[0].res is not None:
                return self.sym.canon(e.a[0].res[e.a[1]][1])
            if isinstance(q, Asm) and q.res and e.a[1] < len(q.res):
                return q.res[e.a[1]][1]
            return None
        if op == 'ga':
            b = self.cover(e.a[0])
            if b is None:
                return ('ptr', 'BYTE')
            r = self.resolve(e, 0, p)
            return ('ptr', r[1]) if r and r[1] else None
        if op == 'fa':
            r = self.resolve(e, 0, p)
            return ('ptr', r[1]) if r and r[1] else None
        if op in ('zx',):
            return 'WORD'
        if op == 'sx':
            return 'INTEGER'
        if op == 'tr':
            t = self.typeof(e.a[0], p)
            return 'BYTE'
        if op in ('hi',):
            return 'BYTE'
        if op in ('c',):
            return None
        if op in ('s/', 's%', 'abs'):
            return 'INTEGER' if e.sz == 2 else 'SHORT_INTEGER'
        if op in ('+', '-'):
            t = self.typeof(e.a[0], p)
            if t == ('ptr', None):
                return None
            if t is not None and not isinstance(self.sym.base(t), str):
                if self.split(e)[0] is e:
                    return 'WORD'
                if e.a[1].op == 'c' and self.isptr(t) and self.incs(e, t):
                    return t
                r = self.resolve(e, 0, p)
                return ('ptr', r[1]) if r and r[1] else 'WORD'
            if t is None:
                t = self.typeof(e.a[1], p)
            return t
        if op in ('*', '/', '%', '&', '|', '^', '<<', 'neg', 'com'):
            t = self.typeof(e.a[0], p)
            if t is None and len(e.a) > 1:
                t = self.typeof(e.a[1], p)
            return t or {1: 'BYTE', 2: 'WORD', 4: 'LONG'}[e.sz]
        return None

    # ---------------------------------------------------------- addresses to selections
    def split(self, a):
        """address -> base expression, constant offset, [(index expression, scale)]"""
        if a.op in ('ga', 'fa'):
            return E(a.op, (a.a[0],)), 0, []
        if a.op == '+':
            l, r = a.a
            if l.op in ('ga', 'fa') and r.op != 'c':
                b, o, x = self.split(l)
                return b, o, x + self.terms(r)
            if r.op in ('ga', 'fa'):
                b, o, x = self.split(r)
                return b, o, x + self.terms(l)
            b, o, x = self.split(l)
            if r.op == 'c':
                return b, o + r.a[0], x
            while r.op in '+-' and len(r.a) > 1 and r.a[1].op == 'c' and self.scaled(r.a[0]):
                o += r.a[1].a[0] if r.op == '+' else -r.a[1].a[0]
                r = r.a[0]
            return b, o, x + self.terms(r)
        if a.op == '-' and a.a[1].op == 'c':
            b, o, x = self.split(a.a[0])
            return b, o - a.a[1].a[0], x
        return a, 0, []

    def terms(self, e):
        if e.op == '+' and e.a[1].op != 'c' and (self.scaled(e.a[0]) and self.scaled(e.a[1])):
            return self.terms(e.a[0]) + self.terms(e.a[1])
        if e.op == '<<':
            return [(e.a[0], 1 << e.a[1].a[0], e)]
        if e.op == '*' and e.a[1].op == 'c':
            return [(e.a[0], e.a[1].a[0], e)]
        return [(e, 1, e)]

    def deep(self, x):
        """an index that is a sum: its terms"""
        e = x[2]
        if x[1] == 1 and e.op == '+' and e.a[1].op != 'c' and (self.scaled(e.a[0]) or self.scaled(e.a[1])):
            return [z for a in e.a for y in self.terms(a) for z in self.deep(y)]
        return [x]

    def scaled(self, e):
        return e.op == '<<' or (e.op == '*' and e.a[1].op == 'c') or (e.op == '+' and self.scaled(e.a[1]))

    def resolve(self, a, sz, p, render=None, wt=None, unsplit=False):
        """the selection at the address a: (text, type) or None; sz 0: the address itself"""
        b, off, ix = self.split(a)
        if unsplit:
            dp = [y for x in ix for y in self.deep(x)]
            if len(dp) == len(ix):
                return None
            ix = dp
        elif ix:
            r = self.resolve(a, sz, p, render, wt, True)
            if r:
                return r
        if b.op == 'ga':
            v = self.sym.refb.get((p.addr, b.a[0])) or self.cover(b.a[0])
            if v is None:
                return None
            off += b.a[0] - v
            t, txt = self.vtype(v), self.vars[v][0]
            if t is None:
                t = {1: 'BYTE', 2: 'WORD', 4: 'LONG'}.get(sz) or 'WORD'
        elif b.op == 'fa':
            v = p.fcover(b.a[0])
            if v is None:
                return None
            off += b.a[0] - v
            t, txt = p.ftype(v, True), p.fname(v)
        else:
            t = self.typeof(b, p)
            if t is None:
                return None
            bt = self.sym.base(t)
            if isinstance(bt, str) or bt[0] != 'ptr':
                return None
            txt, t = (render(b) if render else '?') + '^', bt[1]
            if txt.startswith('#') and txt.endswith('^'):
                txt = txt[1:-1]
        while True:
            bt = self.sym.base(t)
            if isinstance(bt, str) or bt[0] == 'ptr':
                break
            if wt is not None and t == wt and off == 0 and not ix:
                break
            if sz and off == 0 and not ix and self.sym.size(bt) == sz and sz > 4:
                break
            if bt[0] == 'arr':
                es = self.sym.esize(bt[2])
                if sz == 0 and not ix and off == 0 and p.keeparr:
                    break
                hit = next((x for x in ix if x[1] == es), None)
                if hit is None and es == 1 and ix:
                    hit = (ix[0][2], 1, ix[0][2])
                    ix = [hit] + ix[1:]
                if hit:
                    ix = [x for x in ix if x is not hit]
                    k = off // es
                    off -= k * es
                    h = hit[0]
                    if render:
                        if h.op == 'zx':
                            h = h.a[0]
                        i = render(h, 1 if k else 0)
                        if self.isptr(self.typeof(h, p)):
                            i = 'WORD ' + render(h)
                        if k:
                            i += ' + %s' % num(k) if k > 0 else ' - %s' % num(-k)
                        txt += '[%s]' % i
                    else:
                        txt += '[]'
                else:
                    k = off // es
                    if k < 0 or k >= bt[1] and bt[1] > 1 and sz:
                        return None
                    off -= k * es
                    txt += '[%s]' % num(k)
                t = bt[2]
                continue
            if bt[0] == 'rec':
                f = None
                for n, o, ft in self.sym.fields(t):
                    if o <= off < o + self.sym.size(ft):
                        f = (n, o, ft)
                if f is None or (sz == 0 and off == 0 and not ix and not p.firstfield(t)):
                    if sz == 0 and off == 0 and not ix:
                        break
                    return None
                txt += '.' + f[0]
                off -= f[1]
                t = f[2]
        if off or ix:
            return None
        if sz and self.sym.size(t) != sz:
            return None
        return txt, t


def num(v, sz=2):
    if v < 10:
        return str(v)
    return '%%%0*X' % (2 if v < 256 else 4, v)


class Asm:
    def __init__(self, addr, p):
        self.addr, self.name = addr, p['name']
        self.args, self.res = p['args'] or [], p['res'] or []


class Bad(Exception):
    pass


# ---------------------------------------------------------------- a procedure
PARG_W = [7, 6, 5, 4, 3, 2]


class Proc:
    def __init__(self, prog, lo, hi):
        self.g, self.lo, self.hi = prog, lo, hi
        self.ins = prog.ins
        self.addr = prog.ins[lo].pc
        self.keeparr = False
        self.facc = {}
        self.errs = []
        self.nofall = None
        self.prologue()

    def T(self, k):
        return z8k.text(self.ins[k]).replace('\t', ' ')

    def prologue(self):
        k = self.lo + 2
        t = self.T(k)
        m = re.match(r'(dec|sub) r15,#(%?)(\w+)$', t)
        if not m:
            raise Bad('%04x: prologue %s' % (self.addr, t))
        n = int(m.group(3), 16 if m.group(2) else 10)
        k += 1
        self.saves = self.T(k).startswith('ldm %FFF4(r14),r8')
        if self.saves:
            k += 1
        self.nloc = n - 12
        off = 0x10000 - n
        pushes = []
        while True:
            t = self.T(k)
            m = re.match(r'push(l?) @r15,r(r?)(\d+)$', t)
            if m and not m.group(1):
                pushes.append((off - 2, 2, int(m.group(3)), 'w'))
                off -= 2
                k += 1
                continue
            if m:
                pushes.append((off - 4, 4, int(m.group(3)), 'l'))
                off -= 4
                k += 1
                continue
            m = re.match(r'ldb (rl1),rh(\d)$', t)
            if m and self.T(k + 1) == 'push @r15,r1':
                pushes.append((off - 2, 2, int(m.group(2)), 'h'))
                off -= 2
                k += 2
                continue
            break
        self.rlo = self.rhi = off
        m = re.match(r'(dec|sub) r15,#(%?)(\w+)$', self.T(k))
        self.nres = 0
        if m:
            self.nres = int(m.group(3), 16 if m.group(2) else 10)
            self.rlo = off - self.nres
            k += 1
        self.body = k
        # the parameters in their order: the last pushed is the first
        self.pushes = list(reversed(pushes))
        # the epilogue
        j = self.hi - 2
        while not re.match(r'ld r15,r14$', self.T(j)):
            j -= 1
        if self.T(j - 1).startswith('ldm r8,'):
            j -= 1
        self.epi2 = j
        self.resreg = []
        if self.nres:
            e = j
            while e - 1 >= self.body:
                m = re.match(r'(ld|ldb|ldl) (r|rl|rh|rr)(\d+),(.*)$', self.T(e - 1))
                if not m or int(m.group(3)) > 7 or not re.match(r'%FF\w\w\(r14\)$|r', m.group(4)):
                    break
                n = int(m.group(4)[1:5], 16) if m.group(4)[0] == '%' else None
                if n is None or not self.rlo <= n < self.rhi:
                    break
                self.resreg.insert(0, (n, {'ld': 2, 'ldb': 1, 'ldl': 4}[m.group(1)], m.group(2) + m.group(3)))
                e -= 1
            j = e
        self.epi = j
        self.end = self.ins[j].pc

    # ------------------------------------------------------ frame variables
    def frame(self):
        """the frame variables after build: params, results, locals"""
        g = self.g
        acc = self.facc
        self.params = []
        for off, sz, reg, k in self.pushes:
            if k != 'l' and off not in acc and off + 1 in acc or k == 'h':
                self.params.append((off + 1, 1))
            else:
                self.params.append((off, sz))
        a = 4
        while a in acc or a + 1 in acc or a < 4 + 2 * g.sym.nstk.get(self.addr, 0):     # parameters on the stack
            if a not in acc and a + 1 not in acc:
                self.params.append((a, 2))
                a += 2
            elif a in acc:
                self.params.append((a, acc[a][0]))
                a += max(acc[a][0], 2)
            else:
                self.params.append((a + 1, 1))
                a += 2
        self.results = [(o, s) for o, s, r in self.resreg]
        if self.nres and not self.results:
            self.errs.append('results?')

    def build(self):
        self.labels = set()
        for k in range(self.body, self.epi):
            i = self.ins[k]
            if i.mn in ('jr', 'jp') and i.ops[-1].kind in ('rel', 'da'):
                self.labels.add(self.target(k))
        # the jumps inside the patterns (unsigned division, ABS) are no structure
        inner = set()
        for k in range(self.body, self.epi):
            if self.ins[k].mn == 'test' and self.isudiv(k):
                e = self.idx(self.target(k + 3))
                inner |= set(range(k, e))
            elif self.ins[k].mn in ('bit', 'bitb') and self.ins[k + 2].mn in ('neg', 'negb'):
                inner.add(k + 1)
        self.labels = set(self.target(k) for k in range(self.body, self.epi)
                          if k not in inner and self.ins[k].mn in ('jr', 'jp') and self.ins[k].ops[-1].kind in ('rel', 'da'))
        self.reset()
        self.out = []
        self.lastdo = 0
        try:
            self.stmts, _ = self.block(self.body, self.epi, {self.end}, [])
        except Bad as x:
            self.errs.append(str(x) + (' in ' + '; '.join(self.nest) if os.environ.get('PLZDEC_NEST') else ''))
            self.stmts = self.out
        self.frame()
        self.mklocals()

    def mklocals(self):
        used = {}
        for off, (sz, idx) in self.facc.items():
            if self.rhi <= off < 0xFFF4 or off in (0, 2):
                used[off] = (sz, idx)
        ps = set(o for o, s in self.params)
        lo = self.rhi + 2 * 0
        top = 0xFFF4 - 0
        base = 0xFFF4 - self.nloc
        self.locoff = [o for o in sorted(used) if base <= o < 0xFFF4]
        self.locbase = base

    def ftype(self, off, own=False):
        t = self.g.sym.own.get((self.addr, off)) if own else None
        t = t or self.g.ty.get(('f', self.addr, off))
        if t is None:
            sz, idx = self.facc.get(off, (2, False))
            for o, s in self.params + self.results:
                if o == off:
                    sz = s
            t = {0: 'WORD', 1: 'BYTE', 2: 'WORD', 4: 'LONG'}[sz]
            if idx:
                nx = [o for o in self.locoff if o > off]
                n = (nx[0] if nx else 0xFFF4) - off
                es = idx if idx in (1, 2, 4) else 1
                t = ('arr', n // es, {1: 'BYTE', 2: 'WORD', 4: 'LONG'}[es])
        return t

    def fcover(self, off):
        if off in self.facc or any(off == o for o, s in self.params + self.results):
            t = self.g.ty.get(('f', self.addr, off))
            best = off
        else:
            best = None
        for (a, o), (n, t) in self.g.sym.locs.items():
            if a == self.addr and t and o <= off < o + self.g.sym.size(t):
                return o
        return best

    def nth(self, k, i):
        n = self.g.sym.nm.get(self.addr)
        return n[k][i] if n and i < len(n[k]) and n[k][i] != '-' else None

    def fname(self, off):
        for k, l in ((0, self.params), (1, self.results)):
            for i, (o, s) in enumerate(l):
                if o == off and self.nth(k, i):
                    return self.nth(k, i)
        if off in self.locoff and self.nth(2, self.locoff.index(off)):
            return self.nth(2, self.locoff.index(off))
        n = self.g.sym.locs.get((self.addr, off))
        if n:
            return n[0]
        sp = self.g.sym.procs.get(self.addr)
        for k, (o, s) in enumerate(self.params):
            if o == off:
                return sp['args'][k][0] if sp and sp['args'] else 'a%d' % (k + 1)
        for k, (o, s) in enumerate(self.results):
            if o == off:
                return sp['res'][k][0] if sp and sp['res'] else 'r%d' % (k + 1) if len(self.results) > 1 else 'r'
        return 'v%d' % ((off - self.locbase) // 2 + 1) + ('b' if off & 1 else '')

    def firstfield(self, t):
        return False

    # ------------------------------------------------------ the machine state
    def reset(self):
        self.W, self.B, self.L = {}, {}, {}
        self.cmp = None

    def snap(self):
        return dict(self.W), dict(self.B), dict(self.L), self.cmp, list(self.stack), len(self.out)

    def restore(self, s):
        self.W, self.B, self.L, self.cmp, self.stack = dict(s[0]), dict(s[1]), dict(s[2]), s[3], list(s[4])
        del self.out[s[5]:]

    stack = []

    def getw(self, n):
        if n in self.W:
            return self.W[n]
        if n & ~1 in self.L:
            return E('lw', (self.L[n & ~1], n & 1))
        if n < 8:
            h, l = self.B.get(n), self.B.get(n + 8)
            if h is not None and l is not None:
                if h.op == 'c' and h.a[0] == 0:
                    if l.op == 'c':
                        return E('c', (l.a[0],), 2, 'byte')
                    return E('zx', (l,))
                return E('mk', (h, l))
            if l is not None:
                return E('lo?', (l,))
        raise Bad('%04x: r%d not known %s' % (self.pc, n, (self.W, self.B) if os.environ.get('PLZDEC_NEST') else ''))

    def getb(self, n):
        if n in self.B:
            return self.B[n]
        w = self.W.get(n & 7)
        if w is None:
            raise Bad('%04x: byte register %d not known' % (self.pc, n))
        if n & 8:
            if w.op == 'zx' or w.op == 'sx':
                return w.a[0]
            if w.op == 'c':
                return C(w.a[0] & 255, 1)
            return E('tr', (w,), 1)
        if w.op == 'c':
            return C(w.a[0] >> 8, 1)
        return E('hi', (w,), 1)

    def getl(self, n):
        if n in self.L:
            return self.L[n]
        if n in self.W and n + 1 in self.W:
            return self.pair(self.W[n], self.W[n + 1])
        raise Bad('%04x: rr%d not known' % (self.pc, n))

    def pair(self, h, l):
            if h.op == 'lw' and l.op == 'lw' and h.a[0] is l.a[0] and h.a[1] == 0 and l.a[1] == 1:
                return h.a[0]
            if h.op == l.op and h.op in '&|^' and h.sz == 2:    # a logical operation, word by word
                return E(h.op, (self.pair(h.a[0], l.a[0]), self.pair(h.a[1], l.a[1])), 4)
            if h.op == 'c' and l.op == 'c':
                return C(h.a[0] << 16 | l.a[0], 4)
            if h.op == 'c' and h.a[0] == 0:
                return E('zx', (l,), 4)
            return E('mk', (h, l), 4)

    def setw(self, n, e):
        self.L.pop(n & ~1, None)
        self.W[n] = e
        self.kill(n)

    def kill(self, n):
        if n < 8:
            self.B.pop(n, None)
            self.B.pop(n + 8, None)

    def setb(self, n, e):
        w = self.W.pop(n & 7, None)
        self.L.pop(n & 6, None)
        if w is not None:
            o = n ^ 8
            if o not in self.B:
                self.W[n & 7] = w
                self.B[o] = self.getb(o)
                del self.W[n & 7]
        self.B[n] = e

    def setl(self, n, e):
        for k in (n, n + 1):
            self.W.pop(k, None)
            self.kill(k)
        self.L[n] = e

    def get(self, o):
        if o.kind == 'imm':
            return C(o.a, {8: 1, 16: 2, 32: 4, 4: 2}[o.b])
        if o.kind == 'reg':
            return {'b': self.getb, 'w': self.getw, 'l': self.getl}[o.a](o.b)
        raise Bad('%04x: operand %s' % (self.pc, o.kind))

    def put(self, o, e):
        {'b': self.setb, 'w': self.setw, 'l': self.setl}[o.a](o.b, e)

    def ea(self, o, sz):
        """the address of a memory operand"""
        g = self.g
        if o.kind == 'da':
            a = o.a[1]
            r = g.refs.setdefault(a, {})
            if sz:
                r['sz'] = max(sz, r.get('sz', 0))
            else:
                r['lda'] = True
            return E('ga', (a,))
        if o.kind == 'x':
            a = o.a[1]
            if o.b == 14:
                f = self.facc.setdefault(a, (sz, False))
                if sz and (f[0] == 0 or sz > f[0]):
                    self.facc[a] = (sz, f[1])
                return E('fa', (a,))
            if o.b == 15:
                return E('sp', (a,))
            x = self.getw(o.b)
            if x.op == '+' and x.a[1].op == 'r14':
                f = self.facc.setdefault(a, (0, sz or 1))
                self.facc[a] = (f[0], f[1] or sz or 1)
                return E('+', (E('fa', (a,)), x.a[0]))
            r = g.refs.setdefault(a, {})
            r['idx'] = True
            r['esz'] = min(sz or 2, r.get('esz', 9))
            return E('+', (E('ga', (a,)), x))
        if o.kind == 'ir':
            if o.a == 15:
                return E('sp', (0,))
            return self.getw(o.a)
        if o.kind == 'ba':
            b = self.getw(o.a[1])
            d = o.b if o.b < 0x8000 else o.b - 0x10000
            return E('+', (b, C(d))) if d >= 0 else E('-', (b, C(-d)))
        if o.kind == 'bx':
            return E('+', (self.getw(o.a[1]), self.getw(o.b)))
        raise Bad('%04x: address %s' % (self.pc, o.kind))

    def src(self, o, sz):
        if o.kind in ('imm', 'reg'):
            return self.get(o)
        a = self.ea(o, sz)
        if a.op == 'sp':
            return self.stackget(a.a[0], sz)
        return E('m', (a,), sz, 'ld')

    def stackget(self, off, sz):
        top = self.stack[-1 - off // 2]
        if sz == 2:
            if 'w' not in top:
                raise Bad('%04x: stack word' % self.pc)
            return top['w']
        if off & 1:
            return top['l'] if 'l' in top else self.lowbyte(top['w'])
        return top['h']

    def lowbyte(self, w):
        if w.op in ('zx', 'sx'):
            return w.a[0]
        if w.op == 'c':
            return C(w.a[0] & 255, 1)
        return E('tr', (w,), 1)

    def target(self, k):
        o = self.ins[k].ops[-1]
        return o.a if o.kind == 'rel' else o.a[1] if o.kind == 'da' else None

    def emit(self, s):
        self.out.append(s)

    # ------------------------------------------------------ one instruction without a jump
    def step(self, k):
        """executes the instruction k (or a pattern from k on); returns the next index"""
        i = self.ins[k]
        self.pc = i.pc
        mn, o = i.mn, i.ops
        if mn in ('ld', 'ldb', 'ldl', 'ldk'):
            sz = {'ld': 2, 'ldb': 1, 'ldl': 4, 'ldk': 2}[mn]
            if o[0].kind == 'reg':
                v = self.src(o[1], sz)
                if mn == 'ldb' and v.op == 'c' and o[1].kind == 'reg' and o[1].b == o[0].b and o[0].b not in self.B:
                    v = E('tr', (self.getw(o[0].b & 7),), 1)    # BYTE and a constant
                self.put(o[0], v)
                return k + 1
            a = self.ea(o[0], sz)
            v = self.src(o[1], sz)
            if a.op == 'sp':
                self.stack[-1 - a.a[0] // 2] = {'w': v}
                return k + 1
            self.assign(a, sz, v)
            if o[1].kind == 'reg':          # the register now holds the variable
                r = o[1]
                al = E('m', (a,), sz)
                if sz == 2:
                    self.W[r.b] = al
                elif sz == 1:
                    self.B[r.b] = al
                else:
                    self.L[r.b] = al
            return k + 1
        if mn == 'lda':
            a = self.ea(o[1], 0)
            self.put(o[0], a)
            return k + 1
        if mn in ('xor', 'xorb') and o[1].kind == 'reg' and o[0].b == o[1].b:
            self.put(o[0], C(0, 1 if mn == 'xorb' else 2))
            return k + 1
        if mn in ('subl', 'xorl') and o[1].kind == 'reg' and o[0].b == o[1].b:
            self.put(o[0], C(0, 4))
            return k + 1
        if mn in ('clr', 'clrb'):
            sz = 2 if mn == 'clr' else 1
            if o[0].kind == 'reg':
                self.put(o[0], C(0, sz))
            else:
                self.assign(self.ea(o[0], sz), sz, C(0, sz))
            return k + 1
        ALU = {'add': '+', 'sub': '-', 'and': '&', 'or': '|', 'xor': '^'}
        m = re.match(r'(add|sub|and|or|xor)([bl]?)$', mn)
        if m:
            sz = {'': 2, 'b': 1, 'l': 4}[m.group(2)]
            if o[1].kind == 'reg' and o[1].a == 'w' and o[1].b == 14:
                self.put(o[0], E('+', (self.get(o[0]), E('r14', ()))))
                return k + 1
            s = self.src(o[1], sz)
            self.put(o[0], E(ALU[m.group(1)], (self.get(o[0]), s), sz))
            return k + 1
        if mn in ('inc', 'dec', 'incb', 'decb'):
            sz = 1 if mn[-1] == 'b' else 2
            op = '+' if mn[0] == 'i' else '-'
            if o[0].kind == 'reg':
                if o[0].a == 'w' and o[0].b == 15:
                    n = o[1].a // 2
                    if op == '+':
                        for _ in range(n):
                            self.stack.pop()
                    else:
                        for _ in range(n):
                            self.stack.append({})
                    return k + 1
                self.put(o[0], E(op, (self.get(o[0]), C(o[1].a, sz)), sz, 'inc'))
            else:
                self.emit(('inc', self.ea(o[0], sz), sz, op, o[1].a))
            return k + 1
        if mn in ('sla', 'sll', 'srl', 'sra', 'slab', 'sllb', 'srlb', 'srab', 'slll', 'srll', 'slal', 'sral'):
            sz = {'b': 1, 'l': 4}.get(mn[3:], 2)
            e, n = self.get(o[0]), o[1].a
            if mn[1:3] == 'la':
                r = E('<<', (e, C(n)), sz)
            elif mn[1:3] == 'll':
                r = E('*', (e, C(1 << n, sz)), sz)
            else:
                r = E('/' if mn[2] == 'l' else 's/', (e, C(1 << n, sz)), sz)
            self.put(o[0], r)
            return k + 1
        if mn in ('neg', 'negb', 'com', 'comb'):
            sz = 1 if mn[-1] == 'b' else 2
            self.put(o[0], E(mn[:3], (self.get(o[0]),), sz))
            return k + 1
        if mn == 'mult':
            n = o[0].b
            self.setw(n + 1, E('*', (self.getw(n + 1), self.src(o[1], 2)), 2, 'mult'))
            self.W.pop(n, None)
            return k + 1
        if mn in ('div',):
            n = o[0].b
            a, d = self.getw(n + 1), self.src(o[1], 2)
            h = self.W.get(n)
            s = '' if h is not None and h.op == 'c' else 's'
            self.setw(n + 1, E(s + '/', (a, d), 2, 'div'))
            self.setw(n, E(s + '%', (a, d), 2, 'div'))
            return k + 1
        if mn == 'exts':
            n = o[0].b
            self.setw(n, E('ext', (self.getw(n + 1),)))
            return k + 1
        if mn == 'extsb':
            self.setw(o[0].b, E('sx', (self.getb(o[0].b + 8),)))
            return k + 1
        if mn == 'test' or mn == 'testb':
            sz = 1 if mn == 'testb' else 2
            self.cmp = (self.src(o[0], sz), C(0, sz), sz)
            return k + 1
        if mn in ('cp', 'cpb', 'cpl'):
            sz = {'cp': 2, 'cpb': 1, 'cpl': 4}[mn]
            a, b = self.src(o[0], sz), self.src(o[1], sz)
            self.cmp = (a, b, sz)
            return k + 1
        if mn in ('push', 'pushl'):
            s = o[1]
            if mn == 'pushl':
                self.stack.append({'L': self.src(s, 4)})
                self.stack.append({})
                return k + 1
            if s.kind == 'reg':
                t = {}
                n = s.b
                if n in self.W:
                    t['w'] = self.W[n]
                else:
                    if n < 8 and n + 8 in self.B:
                        t['l'] = self.B[n + 8]
                        if n in self.B:
                            t['w'] = self.getw(n)
                    if n < 8 and n in self.B:
                        t['h'] = self.B[n]
                if not t:
                    self.getw(n)
            else:
                t = {'w': self.src(s, 2)}
            self.stack.append(t)
            return k + 1
        if mn == 'popl':
            self.stack.pop()
            v = self.stack.pop()['L']
            if o[0].kind != 'reg':
                self.assign(self.ea(o[0], 4), 4, v)
            else:
                self.setl(o[0].b, v)
            return k + 1
        if mn == 'pop':
            t = self.stack.pop()
            if o[0].kind != 'reg':
                if 'w' not in t:
                    raise Bad('%04x: pop' % self.pc)
                self.assign(self.ea(o[0], 2), 2, t['w'])
                return k + 1
            n = o[0].b
            self.W.pop(n, None)
            self.kill(n)
            self.L.pop(n & ~1, None)
            if 'w' in t and t['w'].op == 'call' and k and self.ins[k - 1].mn == 'push' and self.ins[k - 1].ops[1].kind == 'reg' and \
                    self.ins[k + 1].mn == 'ld' and self.ins[k + 1].ops[1].kind == 'reg' and self.ins[k + 1].ops[1].b == n >= 8:
                t = {'w': E('+', (t['w'], C(0)), 2)}        # f + 0 (or 0 + f): the addition is dropped
            if 'w' in t:
                self.W[n] = t['w']
            else:
                if 'l' in t:
                    self.B[n + 8] = t['l']
                if 'h' in t:
                    self.B[n] = t['h']
            return k + 1
        if mn == 'call':
            return self.call(k, o[0].a[1] if o[0].kind == 'da' else None)
        if mn in ('ldirb', 'ldir'):
            d, s, n = self.getw(o[0].a), self.getw(o[1].a), self.getw(o[2].b)
            n = n.a[0] * (1 if mn == 'ldirb' else 2)
            self.emit(('copy', d, s, n))
            return k + 1
        raise Bad('%04x: %s' % (i.pc, z8k.text(i)))

    def assign(self, a, sz, v):
        self.emit(('asg', a, sz, v))

    def call(self, k, addr):
        g = self.g
        q = g.procs.get(addr)
        if q is None:
            raise Bad('%04x: call of %s' % (self.pc, addr))
        if isinstance(q, Asm):
            regs = []
            nb = 0
            av = [7, 6, 5, 4, 3, 2]
            for n, t in q.args:
                sz = g.sym.size(t)
                if sz == 1:
                    regs.append(('b', None))
                elif sz == 2:
                    regs.append(('w', None))
                else:
                    regs.append(('l', None))
            regs = self.regs([r[0] for r in regs])
        else:
            kinds = []
            for off, sz, reg, kd in q.pushes:
                kinds.append(({'h': 'h', 'l': 'l', 'w': 'w'}[kd], reg))
            regs = kinds
        args = []
        for kd, n in regs:
            if kd == 'l':
                args.append(self.getl(n))
            elif kd == 'h':
                args.append(self.getb(n))
            elif kd == 'b':
                args.append(self.getb(n + 8))
            else:
                # a word, or a byte parameter (rlN only)
                if isinstance(q, Proc) and self.isbyte(q, n):
                    args.append(self.getb(n + 8))
                else:
                    args.append(self.getw(n))
        ns = self.nstack(q)
        for j in range(ns):
            t = self.stack[-1 - j]
            args.append(t.get('w') or t.get('l'))
        if isinstance(q, Asm):          # the register as the caller loads it
            m = g.mod(self.addr)
            x = g.sym.extp.get((m and m['name'], addr))
            if x:
                args = [self.getb(n + 8) if g.sym.size(t) == 1 else self.getw(n) for n, (_, t) in zip((7, 6, 5, 4), x[0])]
        node = Call(addr, args, self.pc)
        for n in range(8):
            self.W.pop(n, None)
            self.B.pop(n, None)
            self.B.pop(n + 8, None)
            self.L.pop(n, None)
        m = g.mod(self.addr)
        xh = g.sym.extp.get((m and m['name'], addr)) if isinstance(q, Proc) else None
        if xh:
            node.res = xh[1]
        if self.used(k + 1):
            res = self.asmres(q, xh[1]) if xh else q.resreg if isinstance(q, Proc) else self.asmres(q)
            for j, (off, sz, r) in enumerate(res):
                m = re.match(r'(r|rl|rh|rr)(\d+)$', r)
                n = int(m.group(2))
                e = E('call', (node, j), sz)
                if m.group(1) == 'r':
                    self.W[n] = e
                elif m.group(1) == 'rr':
                    self.L[n] = e
                else:
                    self.B[n + (8 if m.group(1) == 'rl' else 0)] = e
        else:
            self.emit(('call', node))
        return k + 1

    def nstack(self, q):
        if isinstance(q, Asm):
            return 0
        n = 0
        # parameters read above the return address
        if not hasattr(q, '_ns'):
            mx = 0
            for j in range(q.body, q.epi):
                for o in q.ins[j].ops:
                    if o.kind == 'x' and o.b == 14 and 4 <= o.a[1] < 0x40:
                        mx = max(mx, (o.a[1] - 2) // 2)
            q._ns = max(mx, self.g.sym.nstk.get(q.addr, 0))
        return q._ns

    def asmres(self, q, res=None):
        r = []
        for k, (n, t) in enumerate(res if res is not None else q.res):
            sz = self.g.sym.size(t)
            r.append((0, sz, {1: 'rl', 2: 'r', 4: 'rr'}[sz] + str(2 + k)))
        return r

    def regs(self, kinds):
        free = [7, 6, 5, 4, 3, 2]
        out, half = [], []
        for kd in kinds:
            if kd == 'b':
                if half:
                    out.append(('h', half.pop()))
                else:
                    n = free.pop(0)
                    half.append(n)
                    out.append(('b', n))
            elif kd == 'w':
                out.append(('w', free.pop(0)))
            else:
                n = 6
                while not (n in free and n + 1 in free):
                    n -= 2
                free = [x for x in free if x < n]
                out.append(('l', n))
        return out

    def isbyte(self, q, n):
        """whether the parameter of q in rN is a byte: only its low byte is read in q"""
        if not hasattr(q, '_by'):
            q._by = {}
        if n not in q._by:
            off = next(o for o, s, r, kd in q.pushes if r == n and kd != 'h')
            w = b = False
            for j in range(q.body, q.epi + 1):
                for o in q.ins[j].ops:
                    if o.kind == 'x' and o.b == 14:
                        if o.a[1] == off:
                            w = True
                        if o.a[1] == off + 1:
                            b = True
            sp = self.g.sym.procs.get(q.addr)
            if sp and sp['args'] is not None:
                x = [kk for kk, pu in enumerate(q.pushes) if pu[2] == n and pu[3] != 'h'][0]
                t = sp['args'][x][1]
                if t:
                    w = self.g.sym.size(t) == 2
                    b = not w
            q._by[n] = b and not w
            if not b and not w:         # not used: by the callers (the first)
                for c in range(len(self.ins)):
                    i = self.ins[c]
                    if i.mn == 'call' and i.ops[0].kind == 'da' and i.ops[0].a[1] == q.addr:
                        for d in range(c - 1, c - 12, -1):
                            x = self.ins[d]
                            if x.ops and x.ops[0].kind == 'reg' and x.mn[:2] in ('ld', 'xo', 'po'):
                                if x.ops[0].a == 'b' and x.ops[0].b == n + 8:
                                    q._by[n] = True
                                    q.facc[off + 1] = (1, False)
                                    break
                                if x.ops[0].a == 'w' and x.ops[0].b == n:
                                    break
                        break
        return q._by[n]

    def used(self, k):
        """whether r2 (or rl2, rr2) is read before it is written from k on"""
        while k <= self.hi:
            i = self.ins[k]
            if i.mn in ('jr', 'jp', 'call', 'ret'):
                return False
            for n, o in enumerate(i.ops):
                dst = n == 0 and i.mn not in ('cp', 'cpir', 'cpirb', 'cpb', 'cpl', 'test', 'testb', 'inc', 'dec', 'incb', 'decb', 'sla', 'sll', 'srl', 'sra',
                                              'neg', 'com', 'negb', 'comb', 'push', 'pushl', 'extsb', 'bit', 'bitb',
                                              'add', 'sub', 'and', 'or', 'addb', 'subb', 'andb', 'orb', 'sllb', 'srlb', 'mult', 'div')
                if o.kind == 'reg':
                    r = {'b': o.b & 7, 'w': o.b, 'l': o.b}[o.a] if o.a != 'q' else 99
                    if r == 2:
                        if not dst:
                            return True
                        if i.mn in ('xor', 'xorb') and i.ops[1].kind == 'reg':
                            return o.a == 'b' and o.b < 8 and self.used(k + 1)
                        if n == 0 and len(i.ops) > 1 and i.ops[1].kind == 'reg' and i.ops[1].b & 7 == 2 and i.ops[1].a != 'l':
                            return True
                        return False
                elif o.kind in ('ir',) and o.a == 2:
                    return True
                elif o.kind in ('x',) and o.b == 2:
                    return True
                elif o.kind in ('ba', 'bx') and (o.a[1] == 2 or o.kind == 'bx' and o.b == 2):
                    return True
            k += 1
        return False

    # ------------------------------------------------------ structure
    def idx(self, a):
        return self.g.at[a]

    def block(self, i, end, eq, loops, nofall=False):
        """the statements of the instructions [i, end); eq: the addresses that mean the end of the block"""
        save, self.out = self.out, []
        res = self.out
        self.nest = getattr(self, 'nest', [])
        self.nest.append('%04x-%04x eq %s' % (self.ins[i].pc, self.ins[end].pc, ' '.join('%04x' % x for x in eq)))
        eq = set(eq)
        if nofall:
            self.nofall = self.ins[end].pc
        if getattr(self, 'nofall', None) != self.ins[end].pc:
            eq.add(self.ins[end].pc)
        opened = None
        while i < end:
            pc = self.ins[i].pc
            if pc in self.labels and pc != opened:
                st = list(self.stack)
                self.reset()
                back = [k for k in range(i, end) if self.ins[k].mn in ('jr', 'jp') and self.ins[k].ops[-1].kind != 'ir' and
                        self.target(k) == pc]
                if back:
                    last, e, cond = self.extent(i, back[-1], pc, end, eq, loops)
                    self.lastdo += 1
                    n = self.lastdo
                    xit = self.ins[last + 1].pc
                    xs = {xit} | (eq if last + 1 >= end else set())
                    x = last + 1
                    while self.ins[x].mn in ('jr', 'jp') and len(self.ins[x].ops) == 1 and self.target(x) not in xs and x < end:
                        xs.add(self.target(x))
                        x = self.idx(self.target(x))
                    self.loopstart = pc
                    body = self.loop(i, e, pc, xit, xs - {pc}, loops, n, cond)
                    res.append(('do', n, body))
                    if not cond or xit in self.labels:
                        self.reset()
                    i = last + 1
                    continue
            opened = None
            n = self.case(i, end, eq, loops)
            if n is not None:
                i = n
                continue
            ins = self.ins[i]
            if ins.mn in ('jr', 'jp'):
                if len(ins.ops) > 1:
                    i = self.cond(i, end, eq, loops)
                    continue
                t = self.target(i)
                i += 1
                s = self.jump(t, eq, loops, i >= end)
                if s:
                    self.out.append(s)
                self.reset()
                continue
            # a condition: from here on only a test and a jump
            n = self.cond(i, end, eq, loops)
            if n is not None:
                i = n
                continue
            i = self.pat(i)
        self.out = save
        self.nest.pop()
        return res, i

    def pat(self, i):
        n = self.udiv(i)
        if n is not None:
            return n
        n = self.absv(i)
        if n is not None:
            return n
        return self.step(i)

    def absv(self, i):
        if self.ins[i].mn in ('bit', 'bitb') and self.ins[i + 1].mn == 'jr' and self.ins[i + 2].mn in ('neg', 'negb'):
            o = self.ins[i].ops[0]
            self.pc = self.ins[i].pc
            self.put(o, E('abs', (self.get(o),), 1 if o.a == 'b' else 2))
            return i + 3
        return None

    def udiv(self, i):
        """the unsigned division by a variable: test d; jr mi; div rr,d; jr; cp lo,d; jr ult; sub/inc"""
        if not self.isudiv(i):
            return None
        self.pc = self.ins[i].pc
        dv = self.ins[i + 2]
        n = dv.ops[0].b
        a, d = self.getw(n + 1), self.get(self.ins[i].ops[0])
        self.setw(n + 1, E('/', (a, d), 2, 'div'))
        self.setw(n, E('%', (a, d), 2, 'div'))
        # the end: the target of the jr behind div
        return self.idx(self.target(i + 3))

    def isudiv(self, i):
        return self.ins[i].mn == 'test' and self.ins[i].ops[0].kind == 'reg' and self.ins[i + 2].mn == 'div'

    def jump(self, t, eq, loops, last):
        for d, (n, top, xit, tl) in enumerate(reversed(loops)):
            if t == top and not (last and t in eq):
                return ('rep', n, d)
            if t in xit and not (last and t in eq):
                return ('exit', n, d)
        if t in eq and last:
            return None
        if t == self.end:
            return ('ret',)
        if t in eq:
            return ('follow',)
        raise Bad('%04x: jump to %04x' % (self.pc, t))

    def extent(self, i, last, top, end, eq, loops):
        """the last instruction of the loop from i on, the end of its body, whether its last jump is conditional"""
        jmp = [(k, self.target(k)) for k in range(i, end) if self.ins[k].mn in ('jr', 'jp') and self.ins[k].ops[-1].kind != 'ir']
        out = eq | {self.end}
        for l in loops:
            out |= l[2] | {l[1]}
        l0 = last
        while True:
            m = last
            for k, t in jmp:
                # a loop inside goes on behind
                if k > m and top < t <= self.ins[last].pc:
                    m = k
                # a jump out of the loop to none of the known places: the loop ends there
                if k <= last and self.ins[last].pc < t and t not in out and t in self.g.at and self.idx(t) <= end and \
                        self.idx(t) - 1 > m:
                    m = self.idx(t) - 1
            if m == last:
                break
            last = m
        if last != l0:          # the body falls out of the loop where no jump ends it
            return last, last + 1, not (self.ins[last].mn in ('jr', 'jp') and len(self.ins[last].ops) == 1)
        cond = len(self.ins[last].ops) > 1
        return last, (last + 1 if cond else last), cond

    def loop(self, i, e, top, xit, xs, loops, n, cond):
        lp = loops + [(n, top, xs, None)]
        # opened: the label of the loop must not open it again
        self.labels_save = self.labels
        self.labels = self.labels - {top}
        try:
            if cond:
                # the last jump is IF c THEN EXIT FI: it falls into the exit
                body, _ = self.block(i, e, {xit}, lp)
                body = self.condtail(body, n, top, xit)
            else:
                body, _ = self.block(i, e, {top}, lp, self.ins[e].pc in xs)
                self.nofall = None
        finally:
            self.labels = self.labels | {top}
        return body

    def condtail(self, body, n, top, xit):
        # falling out of the block means the exit
        body.append(('exit', n, 0))
        if len(body) > 1 and body[-2][0] == 'if' and not body[-2][3] and body[-2][2] and body[-2][2][-1][0] == 'rep' \
                and len(body[-2][2]) == 1 and body[-2][2][0][1] == n:
            c = body[-2][1]
            body[-2:] = [('if', self.neg(c), [('exit', n, 0)], [])]
        return body

    # -------------------- conditions
    def neg(self, c):
        if c[0] == 'rel':
            return ('rel', NEG[c[1]], c[2], c[3], c[4])
        return ({'and': 'or', 'or': 'and'}[c[0]], self.neg(c[1]), self.neg(c[2]))

    def leaf(self, i, end, first, allowed):
        """a test: pure instructions up to a conditional jump: (condition of the jump, target, next) or None"""
        n0 = len(self.out)
        k = i
        while k < end:
            ins = self.ins[k]
            if k > i and ins.pc in self.labels:
                return None
            if ins.mn in ('jr', 'jp'):
                if len(ins.ops) < 2 or self.cmp is None or k == i and not first == 'mid':
                    return None
                cc = CC[ins.ops[0].a]
                a, b, sz = self.cmp
                if cc not in REL:
                    raise Bad('%04x: condition %s' % (ins.pc, cc))
                return ('rel', cc, a, b, sz), self.target(k), k + 1
            if ins.mn in ('cpir', 'cpirb'):
                return None
            # only instructions without a statement
            n = self.pat(k)
            if len(self.out) != n0:
                return None
            if ins.mn not in ('cp', 'cpb', 'cpl', 'test', 'testb'):
                self.cmp = None
            k = n
        return None

    def cond(self, i, end, eq, loops):
        s0 = self.snap()
        lst, snaps, k = [], [], i
        self.cmp = None if self.ins[i].mn not in ('jr', 'jp') else self.cmp
        while True:
            try:
                if lst and self.ins[k].pc in self.labels:
                    # only jumps of the tests before may lead here
                    tg = [x for x in range(self.body, self.epi) if self.ins[x].mn in ('jr', 'jp') and
                          self.ins[x].ops[-1].kind != 'ir' and self.target(x) == self.ins[k].pc]
                    if any(x not in [y[2] - 1 for y in lst] for x in tg):
                        break
                    self.reset()
                l = self.leaf(k, end, 'mid' if not lst and self.ins[i].mn in ('jr', 'jp') else True, None)
            except Bad:
                if not lst:
                    raise
                l = None
            if l is None:
                break
            lst.append((l[0], l[1], l[2], self.ins[k].pc))
            snaps.append(self.snap())
            k = l[2]
        if not lst:
            self.restore(s0)
            if self.ins[i].mn in ('jr', 'jp'):
                raise Bad('%04x: jump without a test' % self.ins[i].pc)
            return None
        for m in range(len(lst) - 1, -1, -1):
            r = self.compound(lst[:m + 1])
            if r:
                break
        else:
            raise Bad('%04x: condition' % self.ins[i].pc)
        c, F = r
        self.restore(snaps[m])
        self.cmp = None
        b = lst[m][2]
        bpc = self.ins[b].pc
        # c true: falls into b, false: F
        if bpc in self.labels:
            self.reset()
        top = [x for x in loops]
        if F in eq and not any(F in l[2] for l in loops[-1:]) and not (F == self.end and self.big(b, end)):
            # the rest of the block
            body, _ = self.block(b, end, eq, loops)
            self.out.append(('if', c, body, []))
            self.reset()
            return end
        if F in self.g.at and bpc <= F <= self.ins[end].pc and (F != self.ins[end].pc or F in eq or self.nofall != F):
            f = self.idx(F)
            # ELSE: an unconditional jump before F
            p = self.ins[f - 1]
            if f - 1 >= b and p.mn in ('jr', 'jp') and len(p.ops) == 1 and p.ops[0].kind != 'ir' and f < end + 1:
                G = self.target(f - 1)
                isx = any(G == l[1] or G in l[2] for l in loops) or G == self.end
                # a jump from inside to F: what follows is no ELSE part
                inn = any(self.ins[k].mn in ('jr', 'jp') and self.ins[k].ops[-1].kind != 'ir' and self.target(k) == F
                          for k in range(b, f - 1))
                ov = self.over(b, f - 1, F, end, eq, loops)
                inn = inn or ov is not None and ov != G
                if not inn and (F < G <= self.ins[end].pc and G in self.g.at and not (isx and G not in eq)) or not inn and (G in eq and f < end):
                    ge = end if G in eq or G == self.ins[end].pc else self.idx(G)
                    th, _ = self.block(b, f - 1, {G} | (eq if ge == end else set()), loops)
                    self.reset()
                    el, _ = self.block(f, ge, eq if ge == end else set(), loops)
                    self.reset()
                    self.out.append(('if', c, th, el or [('empty',)]))
                    return ge
            G = self.over(b, f, F, end, eq, loops)
            if G is not None and not (p.mn in ('jr', 'jp') and len(p.ops) == 1):
                # the THEN part falls into F, yet a jump leaves behind it: DO ... EXIT ... OD without a way back
                self.restore(s0)
                self.lastdo += 1
                n = self.lastdo
                ge = self.idx(G) if G != self.ins[end].pc else end
                body, _ = self.block(i, ge, set(), loops + [(n, 0, {G}, None)], True)
                self.nofall = None
                self.out.append(('do', n, body))
                self.reset()
                return ge
            if G is not None:
                ge = self.idx(G) if G != self.ins[end].pc else end
                th, _ = self.block(b, f, {G} | (eq if ge == end else set()), loops)
                self.reset()
                el, _ = self.block(f, ge, eq if ge == end else set(), loops)
                self.reset()
                self.out.append(('if', c, th, el or [('empty',)]))
                return ge
            th, _ = self.block(b, f, set() if f < end else eq, loops)
            self.reset()
            self.out.append(('if', c, th, []))
            return f
        # IF NOT c THEN EXIT / REPEAT / RETURN
        self.pc = self.ins[b - 1].pc
        s = self.jump(F, set(), loops, False)
        self.out.append(('if', self.neg(c), [s], []))
        return b

    def over(self, b, f, F, end, eq, loops):
        """the target behind F of a jump in [b, f): the end of an ELSE part whose jump the compiler left out"""
        x = set().union(*[l[2] for l in loops]) | {self.end}
        r = [self.target(k) for k in range(b, f) if self.ins[k].mn in ('jr', 'jp') and self.ins[k].ops[-1].kind != 'ir']
        r = [t for t in r if F < t <= self.ins[end].pc and t not in x]
        return max(r) if r else None

    def big(self, b, end):
        return end - b > 60

    def compound(self, lst):
        """the tests lst as one condition: (condition true = falls behind the last, false target) or None"""
        end = self.ins[lst[-1][2]].pc
        nodes = []
        for c, t, nx, st in lst:
            # true: falls through
            nodes.append([st, self.neg(c), self.ins[nx].pc, t])
        while len(nodes) > 1:
            for k in range(len(nodes) - 1):
                a, b = nodes[k], nodes[k + 1]
                if any(b[0] in (n[2], n[3]) for n in nodes if n is not a):
                    continue
                if a[2] != b[0]:
                    continue
                if a[3] == b[3]:
                    nodes[k:k + 2] = [[a[0], ('and', a[1], b[1]), b[2], b[3]]]
                    break
                if a[3] == b[2]:
                    nodes[k:k + 2] = [[a[0], ('or', self.neg(a[1]), b[1]), b[2], b[3]]]
                    break
            else:
                return None
        n = nodes[0]
        if n[2] != end:
            return None
        return n[1], n[3]

    # -------------------- CASE
    def case(self, i, end, eq, loops):
        """the dispatch: lda t,table; ldk n,#k; cpir v,@t,n,eq; sla n,#1; ld t,adr(n); jp @t from i on"""
        if self.ins[i].mn != 'lda' or i + 5 >= end or self.ins[i + 2].mn not in ('cpir', 'cpirb'):
            return None
        g = self.g
        cp = self.ins[i + 2]
        sz = 1 if cp.mn == 'cpirb' else 2
        self.pc = cp.pc
        v = self.get(cp.ops[0])
        n = self.ins[i + 1].ops[1].a
        ta = self.ins[i].ops[1].a[1]
        aa = self.ins[i + 4].ops[1].a[1]
        d = g.data
        vals = [int.from_bytes(d[ta + sz * x:ta + sz * x + sz], 'big') for x in range(n)]
        adr = [int.from_bytes(d[aa + 2 * x:aa + 2 * x + 2], 'big') for x in range(n)]
        g.tables[ta] = aa + 2 * n
        els = adr[0]
        arms = {}
        for x in range(n - 1):              # in the order of the source: the table is reversed
            arms.setdefault(adr[n - 1 - x], []).insert(0, vals[x])
        st = sorted(arms)
        first = self.ins[i + 6].pc
        # the end: where the bodies go
        starts = sorted(set(st + [els]))
        lastst = starts[-1]
        ends = []
        for s in starts[1:]:
            p = self.ins[self.idx(s) - 1]
            if p.mn in ('jr', 'jp') and len(p.ops) == 1 and p.ops[0].kind != 'ir':
                ends.append(self.target(self.idx(s) - 1))
        epc = self.ins[end].pc
        if len(starts) > 1:
            t = self.over(self.idx(starts[0]), self.idx(lastst), lastst - 1, end, eq, loops)
            if t is not None:
                ends.append(t)
        fw = [t for t in ends if lastst <= t <= epc]
        xits = set().union(*[l[2] for l in loops]) | {self.end}
        loc = [t for t in fw if t not in xits or t in eq]
        if loc:
            E1 = min(loc)
        elif any(t in eq for t in ends):
            E1 = epc
        elif els == lastst and els not in arms:
            E1 = els
        else:
            E1 = epc
        if E1 == els:
            els = None
        starts = [s for s in starts if s < E1]
        e1 = self.idx(E1) if E1 != epc else end
        beq = {E1} | (eq if e1 == end else set())
        if E1 == epc and epc in xits and epc not in eq:     # the end of a loop body: a jump behind it is EXIT
            beq -= {E1}
        out = []
        ebody = []
        self.reset()
        for x, s in enumerate(starts):
            be = self.idx(starts[x + 1]) if x + 1 < len(starts) else e1
            self.reset()
            b0 = self.idx(s)
            p = self.ins[be - 1]
            e = be
            if be > b0 and x + 1 < len(starts) and p.mn in ('jr', 'jp') and len(p.ops) == 1 and self.target(be - 1) in beq:
                e = be - 1
            bd, _ = self.block(b0, e, beq, loops)
            if s in arms:
                out.append((arms[s], bd))
                if s == els:
                    els = None
            else:
                ebody = bd or [('empty',)]
        self.pc = cp.pc
        for s in sorted(arms):
            if s >= E1 or s < first:
                j = self.jump(s, beq, loops, s == E1 or s in beq and s not in xits)
                out.append((arms[s], [j] if j else []))
        if els is not None and (els > E1 or els < first):
            j = self.jump(els, beq, loops, els in beq and els not in xits)
            if j:
                ebody = [j]
        self.out.append(('case', v, sz, out, ebody))
        self.reset()
        return e1

    # ------------------------------------------------------ constraints for the types
    def walk(self, cons, rels, der, num):
        g = self.g

        def ex(e):
            if not isinstance(e, E):
                return
            if e.op == 'm':
                ad = e.a[0]
                if ad.op not in ('ga', 'fa'):
                    b, o, x = g.split(ad)
                    if b.op not in ('ga', 'fa'):
                        der.append((b, -x[0][1] if x else e.sz, o, self))
            if e.op == 'call' and e.a[1] == 0:
                cl(e.a[0])
            if e.op in ('*', '/', '%', '&', '|', '^', 'tr', 'hi', 'neg', 'com', '<<', 'zx') or e.op in '+-' and e.sz == 2 and len(e.a) > 1 and \
                    e.a[0].op in ('c', 'zx', '*'):      # used as a number
                for x in e.a:
                    if x.sz == 2 and x.op in ('m', 'call'):
                        num.append((x, self))
            for x in e.a:
                ex(x)

        def cl(n):
            q = g.procs[n.addr]
            for k, a in enumerate(n.args):
                if a is None:
                    continue
                ex(a)
                if isinstance(q, Proc) and k < len(q.params):
                    cons.append((('f', q.addr, q.params[k][0]), a, self))
                    if a.sz == q.params[k][1]:
                        cons.append((a, ('f', q.addr, q.params[k][0]), self))
                elif isinstance(q, Asm) and k < len(q.args):
                    kk = ('a', q.addr, k)
                    g.ty[kk] = q.args[k][1]
                    cons.append((a, kk, self))

        def co(c):
            if c[0] == 'rel':
                ex(c[2])
                ex(c[3])
                cons.append((c[2], c[3], self))
                rels.append((c[1], c[2], c[3], self))
                if c[3].op == 'c' and c[4] == 2 and c[3].a[0] not in (0, 1):
                    num.append((c[2], self))
            else:
                co(c[1])
                co(c[2])

        def st(l):
            for s in l:
                if s[0] == 'asg':
                    m = E('m', (s[1],), s[2])
                    ex(m)
                    ex(s[3])
                    cons.append((m, s[3], self))
                elif s[0] == 'inc':
                    if s[4] & 1 and s[2] == 2:
                        der.append((E('m', (s[1],), 2), 0, 0, self))
                    ex(E('m', (s[1],), s[2]))
                elif s[0] == 'call':
                    cl(s[1])
                elif s[0] == 'copy':
                    ex(s[1])
                    ex(s[2])
                elif s[0] == 'if':
                    co(s[1])
                    st(s[2])
                    st(s[3])
                elif s[0] == 'do':
                    st(s[2])
                elif s[0] == 'case':
                    ex(s[1])
                    for v, b in s[3]:
                        st(b)
                    st(s[4])
        st(self.stmts)

    # ------------------------------------------------------ text
    def err(self, s):
        self.errs.append(s)

    def isptr(self, t):
        b = self.g.sym.base(t) if t is not None else None
        return b is not None and not isinstance(b, str) and b[0] == 'ptr'

    def cst(self, e, sem):
        """a constant of the enumeration sem"""
        v = e.a[0]
        if sem == 'CHAR' and 32 < v < 127 and v not in (37, 39):
            return "'%c'" % v
        if sem == 'CHAR' and v == 32:
            return "' '"
        if sem == 'DEC':
            return str(v)
        n = self.g.sym.enums.get(sem, {}).get(v)
        if n:
            self.used_c.add((n, v))
        return n

    def txt(self, e, want=None, prec=0, sem=None):
        """the expression as text; want: the type needed"""
        g = self.g
        op = e.op
        if op == 'c' and sem:
            n = self.cst(e, sem)
            if n:
                return n
        if op == 'c':
            v = e.a[0]
            if want is not None:
                if self.isptr(want):
                    return 'NIL' if v == 0 else '%s %s' % (g.sym.tname(want, self.used_t), num(v))
                if g.sym.base(want) in ('INTEGER', 'SHORT_INTEGER') and v >= (0x8000 if e.sz == 2 else 0x80):
                    v -= 0x10000 if e.sz == 2 else 0x100
                    return '(-%s)' % num(-v) if prec else '-%s' % num(-v)
            return num(v, e.sz)
        if want is not None and self.isptr(want) and op in ('ga', 'fa', '+', '-') and not (op == 'ga' and g.isstr(e.a[0])) and \
                g.split(e)[0] is not e:
            bt = g.typeof(e.a[0], self) if op in '+-' else None
            if not (op in '+-' and e.a[1].op == 'c' and self.isptr(bt) and g.incs(e, bt)):
                r = g.resolve(e, 0, self, lambda x, q=9: self.txt(x, None, q), g.sym.base(want)[1])
                if r and r[1] == g.sym.base(want)[1]:
                    self.note(e)
                    return '#' + r[0]
        t = g.typeof(e, self)
        if op == 'tr' and want == 'SHORT_INTEGER':
            t = want
        if want is not None and t is not None and t != want and g.sym.size(t) == g.sym.size(want) == e.sz and \
                not (isinstance(want, str) and isinstance(t, str) and op in ('+', '-', '*', '/', '%', '&', '|', '^', 'tr', 'zx') and want in ('BYTE', 'WORD') and t == want):
            if self.isptr(want) or isinstance(want, str):
                s = '%s %s' % (g.sym.tname(want, self.used_t), self.txt(e, None, 9))
                return '(%s)' % s if prec >= 9 else s
        if op == 'm':
            r = g.resolve(e.a[0], e.sz, self, lambda x, q=9: self.txt(x, None, q))
            if r is None:
                self.err('address %r' % e.a[0])
                return '?%s^' % self.adr(e.a[0])
            self.note(e.a[0])
            return r[0]
        if op == 'call':
            return self.calltxt(e.a[0])
        if op in ('ga', 'fa'):
            if op == 'ga' and g.isstr(e.a[0]):
                return self.strtxt(e.a[0])
            rb = g.sym.refb.get((self.addr, e.a[0])) if op == 'ga' else None
            if rb and rb > e.a[0]:
                return 'DEC ' * (rb - e.a[0]) + self.txt(E('ga', (rb,)), want, 9)
            self.note(e)
            r = g.resolve(e, 0, self, lambda x, q=9: self.txt(x, None, q))
            if r is None:
                self.err('address %r' % e)
                return '?#%04X' % e.a[0]
            return '#' + r[0]
        if op == 'tr' and e.a[0].op == '*' and e.a[0].a[0].op == 'zx' and (e.a[0].a[1].op == 'zx' or e.a[0].a[1].f == 'byte'):
            a, b = e.a[0].a     # BYTE * BYTE
            b = b.a[0] if b.op == 'zx' else C(b.a[0], 1)
            a = a.a[0]
            if b.op == 'c' and b.a[0] & (b.a[0] - 1) == 0:
                a, b = b, a
            return self.txt(E('*', (a, b), 1), want, prec)
        if op == 'zx' or op == 'sx' or op == 'tr':
            if op == 'zx':
                n = 'WORD' if e.sz == 2 else 'LONG'
            elif op == 'sx':
                n = 'INTEGER'
            else:
                n = want if want == 'SHORT_INTEGER' else 'BYTE'
            s = '%s %s' % (n, self.txt(e.a[0], 'SHORT_INTEGER' if op == 'sx' and e.a[0].op == 'tr' else None, 9))
            return '(%s)' % s if prec >= 9 else s
        if op == 'hi':
            return self.txt(E('tr', (E('/', (e.a[0], C(256)), 2),), 1), want, prec)
        if op == 'neg' and e.a[0].op == 'c':    # a conversion: else the constant were negative
            s = '%s (-%s)' % ((want if isinstance(want, str) else None) or t or 'WORD', self.txt(e.a[0]))
            return '(%s)' % s if prec >= 9 else s
        if op in ('neg', 'com', 'abs'):
            s = {'neg': '-', 'com': 'NOT ', 'abs': 'ABS '}[op] + self.txt(
                e.a[0], {1: 'SHORT_INTEGER', 2: 'INTEGER'}.get(e.sz) if op == 'abs' else None, 9)
            return '(%s)' % s if prec >= 1 else s
        if op in ('+', '-') and self.isptr(t):
            b = e.a[1]
            base = self.txt(e.a[0], None, 9)
            bt = g.typeof(e.a[0], self)
            if not self.isptr(bt):
                bt = ('ptr', 'BYTE')
            if b.op == 'c' and g.incs(e, bt):
                return ('INC ' if op == '+' else 'DEC ') * g.incs(e, bt) + base
            r = None if g.split(e)[0] is e else g.resolve(e, 0, self, lambda x, q=9: self.txt(x, None, q))
            if r:
                return '#' + r[0]
            s = 'WORD %s %s %s' % (base, op, self.txt(b, None, 2))
            return '(%s)' % s if prec else s
        OPS = {'+': ('+', 1), '-': ('-', 1), '|': ('OR', 1), '^': ('XOR', 1), '*': ('*', 2), '/': ('/', 2), 's/': ('/', 2),
               's%': ('MOD', 2), '%': ('MOD', 2), '&': ('AND', 2)}
        if op == '<<':
            return self.txt(E('*', (e.a[0], C(1 << e.a[1].a[0], e.sz)), e.sz), want, prec)
        if op in OPS:
            o, p = OPS[op]
            a, b = e.a
            if op == '*' and e.f == 'mult' and b.op == 'c' and b.a[0] & (b.a[0] - 1) == 0:
                a, b = b, a
            ta, tb = g.typeof(a, self), g.typeof(b, self)
            wt = 'WORD' if self.isptr(ta) or self.isptr(tb) else None
            if op in ('s/', 's%'):
                s = '%s %s %s' % (self.txt(a, 'INTEGER' if e.sz == 2 else 'SHORT_INTEGER', p), o,
                                  self.txt(b, 'INTEGER' if e.sz == 2 else 'SHORT_INTEGER', p + 1))
                return '(%s)' % s if prec > p else s
            if ta is not None and tb is not None and ta != tb and wt is None and isinstance(tb, str):
                wt2 = ta
            else:
                wt2 = None
            sm = g.semof(a, self) if op in '+-' else None
            s = '%s %s %s' % (self.txt(a, wt if self.isptr(ta) else None, p), o,
                              self.txt(b, wt if self.isptr(tb) else wt2, p + 1, sm if sm == 'CHAR' else None))
            return '(%s)' % s if prec > p else s
        self.err('expression %r' % e)
        return '?' + repr(e).replace(' ', '')

    def adr(self, a):
        g = self.g
        b, o, x = g.split(a)
        s = self.txt(b, None, 9) if b.op not in ('ga', 'fa') else '%s%04X' % (b.op, b.a[0])
        return '{%s+%d%s}' % (s, o, ''.join('+%s*%d' % (self.txt(i[0]), i[1]) for i in x))

    def strtxt(self, a):
        d = self.g.data
        e = a
        while 32 <= d[e] < 127 or d[e] in (13, 10):
            e += 1
        n = self.strlen.get(a)
        return '#' + qstr(d[a:a + n] if n else d[a:e])

    strlen = {}

    def note(self, a):
        b, o, x = self.g.split(a)
        if b.op == 'ga':
            v = self.g.cover(b.a[0])
            if v is not None:
                self.used_g.add(v)

    def pname(self, q):
        sp = self.g.sym.procs.get(q.addr)
        return sp['name'] if sp else 'p%04X' % q.addr

    def ptypes(self, q):
        g = self.g
        if isinstance(q, Asm):
            return [t for n, t in q.args]
        return [q.ftype(o) for o, s in q.params]

    def calltxt(self, n):
        q = self.g.procs[n.addr]
        self.used_p.add(q.addr)
        ts = self.ptypes(q)
        s = self.pname(q)
        if n.args:
            l = []
            for k, a in enumerate(n.args):
                if a is None:
                    self.err('argument %d of %s' % (k + 1, s))
                    l.append('?')
                    continue
                t = ts[k] if k < len(ts) else None
                x = self.txt(a, t, 0, self.g.sem.get(('f', q.addr, q.params[k][0])) if isinstance(q, Proc) and k < len(q.params) else None)
                if re.match(r'[-+(]', x) and l:
                    x = x if x[0] == '(' and x.endswith(')') else '(%s)' % x
                    l[-1] += ','
                l.append(x)
            s += '(' + self.seplist(l) + ')'
        return s

    def seplist(self, l):
        return ', '.join(x.rstrip(',') for x in l)

    def condtxt(self, c, prec=0):
        g = self.g
        if c[0] == 'rel':
            _, cc, a, b, sz = c
            if has_call(a) and has_call(b) and lastcall(a) > lastcall(b):      # in the order of the calls
                a, b = b, a
                cc = {'c': 'ugt', 'ugt': 'c', 'nc': 'ule', 'ule': 'nc', 'lt': 'gt', 'gt': 'lt', 'le': 'ge', 'ge': 'le'}.get(cc, cc)
            ta, tb = g.typeof(a, self), g.typeof(b, self)
            if cc in ('lt', 'ge', 'le', 'gt') and sz < 4:
                w = 'INTEGER' if sz == 2 else 'SHORT_INTEGER'
                if ta != w:
                    ta2 = self.txt(a, w)
                else:
                    ta2 = self.txt(a)
                return '%s %s %s' % (ta2, REL[cc], self.txt(b, w))
            if b.op == 'c':
                return '%s %s %s' % (self.txt(a, None, 1), REL[cc], self.txt(b, ta if ta else None, 1, g.semof(a, self)))
            if ta is not None and tb is not None and ta != tb:
                if self.isptr(ta) or self.isptr(tb):
                    if self.isptr(ta) and self.isptr(tb):
                        return '%s %s %s' % (self.txt(a, None, 1), REL[cc], self.txt(b, ta, 1))
                    return '%s %s %s' % (self.txt(a, 'WORD', 1), REL[cc], self.txt(b, 'WORD', 1))
                return '%s %s %s' % (self.txt(a, None, 1), REL[cc], self.txt(b, ta, 1))
            return '%s %s %s' % (self.txt(a, None, 1), REL[cc], self.txt(b, None, 1))
        p = {'or': 1, 'and': 2}[c[0]]
        s = '%s %s %s' % (self.condtxt(c[1], p), {'or': 'ORIF', 'and': 'ANDIF'}[c[0]], self.condtxt(c[2], p + 1))
        return '(%s)' % s if prec > p else s

    def lv(self, a, sz):
        return self.txt(E('m', (a,), sz))

    def render(self):
        self.used_t, self.used_g, self.used_p, self.labs, self.used_c = set(), set(), set(), set(), set()
        self.lines = []
        self.st(self.merge(self.stmts), 2)
        return self.lines

    def resn(self, q, n):
        if n.res is not None:
            return len(n.res)
        return len(q.res) if isinstance(q, Asm) else len(q.resreg)

    def merge(self, l):
        """a, b := f: the stores of the results of one call"""
        r = []
        k = 0
        while k < len(l):
            s = l[k]
            if s[0] == 'asg' and s[3].op == 'call' and self.resn(self.g.procs[s[3].a[0].addr], s[3].a[0]) > 1:
                n = s[3].a[0]
                grp = [s]
                while k + 1 < len(l) and l[k + 1][0] == 'asg' and l[k + 1][3].op == 'call' and l[k + 1][3].a[0] is n:
                    k += 1
                    grp.append(l[k])
                grp.sort(key=lambda x: x[3].a[1])
                r.append(('massg', grp, n))
            else:
                r.append(s)
            k += 1
        return r

    def w(self, ind, s):
        s = '  ' * ind + s
        while len(s) > 116:
            k = max(s.rfind(' ANDIF ', 0, 112), s.rfind(' ORIF ', 0, 112), s.rfind(', ', 0, 112) + 1 if s.count("'") == 0 else 0)
            if k < 2 * ind + 10:
                break
            j = k + (6 if s[k:k + 7] == ' ANDIF ' else 5 if s[k:k + 6] == ' ORIF ' else 0)
            self.lines.append(s[:j])
            s = '  ' * ind + '    ' + s[j + 1:]
        self.lines.append(s)

    def st(self, l, ind):
        g = self.g
        for s in self.merge(l):
            k = s[0]
            if k == 'asg':
                self.asgtxt(s, ind)
            elif k == 'massg':
                self.w(ind, '%s := %s' % (', '.join(self.lv(x[1], x[2]) for x in s[1]), self.calltxt(s[2])))
            elif k == 'inc':
                _, a, sz, op, n = s
                lv = self.lv(a, sz)
                t = g.typeof(E('m', (a,), sz), self)
                if self.isptr(t):
                    ts = g.sym.size(g.sym.base(t)[1])
                    if n % ts:
                        self.err('INC %s by %d' % (lv, n))
                        ts = 1
                    self.w(ind, '%s := %s%s' % (lv, ('INC ' if op == '+' else 'DEC ') * (n // ts), lv))
                else:
                    self.w(ind, '%s %s= %s' % (lv, op, num(n)))
            elif k == 'call':
                self.w(ind, self.calltxt(s[1]))
            elif k == 'copy':
                r1 = g.resolve(s[1], s[3], self, lambda x, q=9: self.txt(x, None, q))
                r2 = g.resolve(s[2], s[3], self, lambda x, q=9: self.txt(x, None, q))
                if r1 is None or r2 is None:
                    self.err('copy of %d' % s[3])
                    self.w(ind, '? copy %s %s %d' % (self.txt(s[1]), self.txt(s[2]), s[3]))
                else:
                    self.note(s[1])
                    self.note(s[2])
                    self.w(ind, '%s := %s' % (r1[0], r2[0]))
            elif k == 'if':
                self.iftxt(s, ind)
            elif k == 'do':
                body = s[2]
                n = len(self.lines)
                self.w(ind, 'DO')
                self.st(body, ind + 1)
                self.w(ind, 'OD')
                if s[1] in self.labs:
                    self.lines[n] = '  ' * ind + 'lab%d: DO' % s[1]
            elif k in ('exit', 'rep'):
                t = {'exit': 'EXIT', 'rep': 'REPEAT'}[k]
                if s[2]:
                    t += ' FROM lab%d' % s[1]
                    self.labs.add(s[1])
                self.w(ind, t)
            elif k == 'ret':
                self.w(ind, 'RETURN')
            elif k == 'case':
                _, v, sz, arms, els = s
                t = g.typeof(v, self)
                if self.isptr(t):
                    t = 'WORD'
                    self.w(ind, 'IF %s' % self.txt(v, 'WORD'))
                else:
                    self.w(ind, 'IF %s' % self.txt(v))
                for vals, b in arms:
                    cs = []
                    for x in vals:
                        cs.append(self.txt(C(x, sz), t, 0, g.semof(v, self)))
                    self.w(ind, 'CASE %s THEN' % ' '.join(cs))
                    self.st(b, ind + 1)
                if els:
                    self.w(ind, 'ELSE')
                    self.st(els, ind + 1)
                self.w(ind, 'FI')
            elif k == 'follow':
                self.err('jump to the end of the block')
                self.w(ind, '? follow')
            elif k == 'empty':
                pass
            else:
                self.w(ind, '? %r' % (s,))

    def iftxt(self, s, ind):
        _, c, th, el = s
        ct = self.condtxt(c)
        if not el and len(th) == 1 and th[0][0] in ('exit', 'rep', 'ret', 'asg', 'call', 'inc'):
            n = len(self.lines)
            self.st(th, 0)
            x = self.lines[n:]
            del self.lines[n:]
            if len(x) == 1 and len(ct) + len(x[0]) + 2 * ind < 100:
                self.w(ind, 'IF %s THEN %s FI' % (ct, x[0]))
                return
            self.w(ind, 'IF %s THEN' % ct)
            for y in x:
                self.w(ind + 1, y)
            self.w(ind, 'FI')
            return
        self.w(ind, 'IF %s THEN' % ct)
        self.st(th, ind + 1)
        if el:
            self.w(ind, 'ELSE')
            self.st(el, ind + 1)
        self.w(ind, 'FI')

    def asgtxt(self, s, ind):
        g = self.g
        _, a, sz, v = s
        m = E('m', (a,), sz)
        lv = self.lv(a, sz)
        t = g.typeof(m, self) or {1: 'BYTE', 2: 'WORD', 4: 'LONG'}[sz]
        if v.op in ('+', '-') and not self.isptr(t):
            x, y = v.a
            if v.f == 'inc' and x.eq(m) and a.op in ('ga', 'fa'):
                # ld r,v; inc r; ld v,r: v += 1 would be inc v,#1
                self.w(ind, '%s := %s' % (lv, self.txt(v, t, 0, g.semof(m, self))))
                return
            # v += e: e first, then the variable from memory; the address of v computed once
            if v.op == '+' and y.eq(m) and not x.eq(m) and x.op != 'c':
                self.w(ind, '%s += %s' % (lv, self.txt(x, t)))
                return
            if x.eq(m) and x.f == 'ld' and (a.op in ('ga', 'fa') or x.a[0] is a or x.a[0].op == a.op and (
                    x.a[0].a[0] is a.a[0] or len(a.a) > 1 and isinstance(a.a[1], E) and x.a[0].a[1] is a.a[1] and x.a[0].a[0].eq(a.a[0]))):
                self.w(ind, '%s %s= %s' % (lv, v.op, self.txt(y, t)))
                return
        self.w(ind, '%s := %s' % (lv, self.txt(v, t, 0, g.semof(m, self))))

    def heading(self, ext=False):
        sp = self.g.sym.procs.get(self.addr)
        s = '%s PROCEDURE' % self.pname(self)
        sy = self.g.sym
        x = sy.extp.get((self.g.cur, self.addr)) if ext else None
        if x:
            for k, l in (('', x[0]), (' RETURNS', x[1])):
                if l:
                    s += k + ' (' + ' '.join(sy.tname(sy.canon(t), self.used_t) for n, t in l) + ')'
            return s
        if self.params:
            if ext:
                s += ' (' + ' '.join(sy.tname(self.ftype(o), self.used_t) for o, x in self.params) + ')'
            else:
                s += ' (' + ', '.join('%s %s' % (self.fname(o), sy.tname(self.ftype(o, True), self.used_t)) for o, x in self.params) + ')'
        if self.results:
            if ext:
                s += ' RETURNS (' + ' '.join(sy.tname(self.ftype(o), self.used_t) for o, x in self.results) + ')'
            else:
                s += ' RETURNS (' + ', '.join('%s %s' % (self.fname(o), sy.tname(self.ftype(o), self.used_t)) for o, x in self.results) + ')'
        return s

    def text(self):
        body = self.render()
        out = []
        n = self.g.sym.notes.get(self.addr)
        if n:
            out += para(n, 2)
        out.append('  ' + self.heading())
        loc = self.locals()
        if loc:
            out.append('  LOCAL')
            out += ['    ' + x for x in loc]
        out.append('  ENTRY')
        out += body
        out.append('  END ' + self.pname(self))
        return out

    def locals(self):
        """the declarations of the locals: the frame from locbase up to FFF4"""
        sy, r = self.g.sym, []
        o = self.locbase
        offs = set(self.locoff) | set(x for (a, x) in sy.locs if a == self.addr and self.locbase <= x < 0xFFF4)
        n = 0
        for x in sorted(offs):
            if x < o:
                continue
            if x > o and x - o > (1 if x & 1 == 0 and o & 1 and sy.size(self.ftype(x, True)) > 1 else 0):
                n += 1
                d = x - o
                r.append('u%d %s' % (n, 'WORD' if d == 2 and not o & 1 else 'BYTE' if d == 1 else 'ARRAY [%d BYTE]' % d))
            t = self.ftype(x, True)
            r.append('%s %s' % (self.fname(x), sy.tname(t, self.used_t)))
            o = x + sy.size(t)
        if 0xFFF4 - o >= 2:
            d = 0xFFF4 - o - (o & 1)
            r.append('u%d %s' % (n + 1, 'WORD' if d == 2 else 'ARRAY [%d BYTE]' % d))
        return r


# ---------------------------------------------------------------- a module
class Mod:
    def __init__(self, g, m):
        self.g, self.m = g, m
        self.procs = [p for p in g.order() if m['clo'] <= p.addr < m['chi']]

    def head(self):
        g, m = self.g, self.m
        s = '%s: /%s 0x%04x..0x%04x (PLZ/SYS), its data 0x%04x..0x%04x' % (self.file(), g.sym.program, m['clo'], m['chi'], m['dlo'], m['dhi'])
        n = g.sym.mnotes.get(m['name'])
        return para(s + (': ' + n if n else '.'), 0) + ['']

    def file(self):
        """the name of the source: the one of the SCCS line"""
        x = re.match(rb'@\[\$\](?:\S*/)?([^\t]*)\t', self.g.data[self.m['dlo']:self.m['dhi']])
        return x.group(1).decode() if x else self.m['name'] + '.p'

    def text(self):
        g, m, sy = self.g, self.m, self.g.sym
        g.cur = m['name']
        for a, q in g.procs.items():
            if isinstance(q, Asm):
                x = sy.extp.get((m['name'], a))
                d = sy.procs[a]
                q.args, q.res = x if x else (d['args'] or [], d['res'] or [])
        used_t, used_g, used_p = set(), set(), set()
        txt = {}
        for p in self.procs:
            txt[p.addr] = p.text()
            used_t |= p.used_t
            used_g |= p.used_g
            used_p |= p.used_p
        own = set(p.addr for p in self.procs)
        self.up, self.ug = used_p, used_g
        mine = [a for a in sorted(g.vars) if m['dlo'] <= a < m['dhi']]
        ext = []
        for a in sorted(used_p - own):
            q = g.procs[a]
            if isinstance(q, Proc):
                q.used_t = used_t
                ext.append(q.heading(True))
            else:
                s = '%s PROCEDURE' % q.name
                if q.args:
                    s += ' (' + ' '.join(sy.tname(t, used_t) for n, t in q.args) + ')'
                if q.res:
                    s += ' RETURNS (' + ' '.join(sy.tname(t, used_t) for n, t in q.res) + ')'
                ext.append(s)
        data = self.datatext(mine, used_t, used_g)
        for a in sorted(used_g - set(mine)):
            t = g.vtype(a) or {1: 'BYTE', 2: 'WORD', 4: 'LONG'}[g.refs[a].get('sz', 2) or 2]
            ext.append('%s %s' % (g.vars[a][0], sy.tname(t, used_t)))
        out = self.head() + ['%s MODULE' % m['name'].replace('.', '_').lower(), '']
        uc = sorted(set().union(*[p.used_c for p in self.procs]) if self.procs else [], key=lambda x: (x[1], x[0]))
        if uc:
            out += ['CONSTANT'] + ['  %s := %s' % (n, num(v)) for n, v in uc] + ['']
        ts = self.types(used_t)
        if ts:
            out += ['TYPE'] + ['  ' + x for x in ts] + ['']
        if ext:
            out += ['EXTERNAL'] + ['  ' + x for x in ext] + ['']
        cls = None
        for c, l in data:
            if c != cls:
                out += ([''] if cls else []) + [c]
                cls = c
            out += ['  ' + x for x in l]
        if data:
            out.append('')
        cls = None
        for p in self.procs:
            c = 'GLOBAL' if p.addr in self.g.xp else 'INTERNAL'
            if c != cls:
                out += [c, '']
                cls = c
            out += txt[p.addr] + ['']
        out.append('END %s' % m['name'].replace('.', '_').lower())
        return '\n'.join(out) + '\n'

    def types(self, used):
        sy = self.g.sym
        need, todo = set(), list(used)
        while todo:
            t = todo.pop()
            if t in need or t in SIMPLE:
                continue
            need.add(t)
            u = set()
            d = sy.types[t]
            if d[0] == 'ptr':
                if isinstance(d[1], str):
                    u.add(d[1])
                else:
                    sy.tname(d[1], u)
            else:
                sy.tname(d, u)
            todo += list(u)
        r = []
        order = [t for t in sy.torder if t in need]
        # a pointer may name a later type; the others after what they use
        done, res = set(), []

        def put(t):
            if t in done:
                return
            done.add(t)
            d = sy.types[t]
            u = set()
            if d[0] == 'ptr':
                res.append('%s ^%s' % (t, d[1] if isinstance(d[1], str) else sy.tname(d[1])))
                return
            sy.tname(d, u)
            for x in sorted(u):
                if x not in SIMPLE:
                    put(x)
            res.append('%s %s' % (t, sy.tname(d)))
        for t in order:
            put(t)
        return res

    def datatext(self, mine, used_t, used_g):
        g, m, sy = self.g, self.m, self.g.sym
        o, hi = m['dlo'], m['slo'] if m['slo'] is not None else m['dhi']
        out = []
        n = 0
        for a in mine + [hi]:
            if a > hi:
                break
            if a < o:
                print('%s: variable %04x overlaps' % (m['name'], a))
                continue
            if a > o:
                odd = o & 1
                raw = g.data[o:a]
                if not (len(raw) == 1 and raw == b'\0' and a & 1 == 0 and self.needs(a)):
                    out += [('INTERNAL', [x]) for x in self.filler(o, a)]
            if a == hi:
                break
            t = g.vtype(a) or {1: 'BYTE', 2: 'WORD', 4: 'LONG'}[g.refs[a].get('sz', 1) or 1]
            sz = sy.size(t)
            raw = g.data[a:a + sz]
            s = '%s %s' % (g.vars[a][0], sy.tname(t, used_t))
            if raw.strip(b'\0'):
                v = self.init(a, t, used_g)
                if v[0] == "'":
                    s = re.sub(r'\[\d+ BYTE\]$', '[* BYTE]', s)
                s += ' := ' + v
            l = self.wrap(s)
            n = g.sym.vnotes.get(a)
            if n:
                if len(l[-1]) + len(n) + 7 <= 116:
                    l[-1] += '  ! %s !' % n
                else:
                    l = [x[2:] for x in para(n, 2)] + l
            out.append(('GLOBAL' if a in g.xg else 'INTERNAL', l))
            o = a + sz
        return out

    def needs(self, a):
        g = self.g
        t = g.vtype(a) if a in g.vars else None
        if a in g.vars:
            return g.sym.aligned(t) if t else g.refs[a].get('sz', 1) > 1
        return True

    def filler(self, lo, hi):
        d = self.g.data
        out = []
        raw = d[lo:hi]
        m = re.match(rb'@\[\$\][ -~\t]*\x00?', raw)
        if m:
            s = raw[:m.end()]
            out.append("sccsid ARRAY [* BYTE] := %s" % qstr(s))
            lo += len(s)
            raw = d[lo:hi]
        if not raw or (len(raw) == 1 and raw == b'\0' and hi & 1 == 0 and self.needs(hi)):
            return out
        if not raw.strip(b'\0'):
            out.append('y%04X ARRAY [%d BYTE]' % (lo, len(raw)))
        else:
            out += self.wrap('y%04X ARRAY [%d BYTE] := [%s]' % (lo, len(raw), blist(raw)))
        return out

    def wrap(self, s, w=116):
        out = []
        while len(s) > w:
            k = s.rfind(' ', 0, w)
            # not inside a string
            while s[:k].count("'") & 1:
                k = s.rfind(' ', 0, k)
            if k <= 8:
                break
            out.append(s[:k])
            s = '    ' + s[k + 1:]
        return out + [s]

    def init(self, a, t, used_g):
        g, sy = self.g, self.g.sym
        b = sy.base(t)
        d = g.data
        if isinstance(b, str):
            v = int.from_bytes(d[a:a + SIZE[b]], 'big')
            if b == 'BYTE' and g.sem.get(('g', a)) == 'CHAR' and 32 <= v < 127 and v not in (37, 39):
                return "'%c'" % v
            if b in ('INTEGER', 'SHORT_INTEGER') and v >> (8 * SIZE[b] - 1):
                return '-%s' % num((1 << 8 * SIZE[b]) - v)
            return num(v)
        if b[0] == 'ptr':
            v = int.from_bytes(d[a:a + 2], 'big')
            if not v:
                return 'NIL'
            c = g.cover(v)
            if c is None:
                return '?%04X' % v
            used_g.add(c)
            r = g.resolve(E('ga', (v,)), 0, g.order()[0], None, b[1])
            return ('' if r[1] == b[1] else sy.tname(b) + ' ') + '#' + r[0]
        if b[0] == 'arr':
            if sy.base(b[2]) == 'BYTE':
                raw = d[a:a + b[1]]
                z = len(raw.rstrip(b'\0'))
                many = len(raw) > 40 and sum(32 <= c < 127 for c in raw) > len(raw) * 2 // 3      # texts of a table, 0 between them
                if all(32 <= c < 127 or c in (9, 13) or c == 0 and (k >= z or many) for k, c in enumerate(raw)) and 2 < len(raw) < 110 \
                        and len(raw) - z < 3 and raw.strip(b'\0\r\t'):
                    return qstr(raw)
                if g.sem.get(('g', a)) == 'CHAR' or len(raw) == 2 and all(32 < c < 127 for c in raw):
                    return '[' + ' '.join("'%c'" % c if 32 <= c < 127 and c not in (37, 39) else num(c) for c in raw) + ']'
                return '[' + blist(raw) + ']'
            es = sy.esize(b[2])
            return '[' + self.lst([self.init(a + k * es, b[2], used_g) for k in range(b[1])]) + ']'
        return '[' + self.lst([self.init(a + o, ft, used_g) for n, o, ft in sy.fields(t)]) + ']'

    def lst(self, l):
        n = len(l)
        while n > 1 and l[n - 1] == l[n - 2]:
            n -= 1
        s = ' '.join(x if x[0] != '-' else '(%s)' % x for x in l[:n])
        return s + ' ...' if n < len(l) else s


def para(s, ind):
    """a comment of lines of at most 118 characters"""
    import textwrap
    return textwrap.wrap('! %s !' % s, 118, initial_indent=' ' * ind, subsequent_indent=' ' * (ind + 2), break_long_words=False,
                         break_on_hyphens=False)


def blist(raw):
    l = [num(c) for c in raw]
    n = len(l)
    while n > 1 and l[n - 1] == l[n - 2]:
        n -= 1
    return ' '.join(l[:n]) + (' ...' if n < len(l) else '')


def qstr(raw):
    return "'" + ''.join({39: '%Q', 37: '%%', 9: '%T', 13: '%R'}.get(c) or (chr(c) if 32 <= c < 127 else '%%%02X' % c) for c in raw) + "'"


# ---------------------------------------------------------------- compile and compare
def compile_mod(src, name, work):
    os.makedirs(work, exist_ok=True)
    f = os.path.join(work, 'm.p')
    for x in ('m.o', 'm.p'):
        if os.path.exists(os.path.join(work, x)):
            os.unlink(os.path.join(work, x))
    open(f, 'w').write(src)
    p = subprocess.run([os.path.join(paths.WBIN, 'plz'), '-c', 'm.p'], cwd=work, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       timeout=600)
    o = os.path.join(work, 'm.o')
    return (o if os.path.exists(o) else None), p.stdout.decode('latin-1')


def compare(g, m, obj, verbose):
    """the object with its relocations resolved against the original"""
    s = SOut(open(obj, 'rb').read())
    c = s.segs[0]['code']
    img = bytearray(s.image)
    names = {}
    for a, p in g.procs.items():
        sp = g.sym.procs.get(a)
        names['_' + (sp['name'] if sp else 'p%04X' % a)] = a
    for a, v in g.vars.items():
        names['_' + v[0]] = a
    bad = []
    for k in range(0, len(img), 2):
        w = int.from_bytes(s.reloc[k:k + 2], 'big')
        if not w:
            continue
        v = int.from_bytes(img[k:k + 2], 'big')
        if w & 8:
            n = s.symidx[w >> 4]['name']
            if n not in names:
                bad.append(n)
                continue
            v += names[n]
        else:
            ar = (w >> 1) & 3
            v += m['clo'] if ar == 1 else m['dlo'] - c if ar == 2 else 0
        img[k:k + 2] = (v & 0xFFFF).to_bytes(2, 'big')
    if bad:
        print('%s: names without address: %s' % (m['name'], ' '.join(sorted(set(bad)))))
    code, data = bytes(img[:c]), bytes(img[c:])
    return code, data


def dis(code, base):
    buf, pc, out = z8k.Buf(code, base), base, []
    while pc + 2 <= base + len(code):
        i = z8k.decode(buf, pc, False)
        if i is None:
            out.append((pc, '.word'))
            pc += 2
        else:
            out.append((pc, z8k.text(i).replace('\t', ' ')))
            pc = i.end
    return out


def report(g, m, code, data, show):
    import difflib
    lo, hi = m['clo'], m['chi']
    oc, od = g.code[lo:hi], g.data[m['dlo']:m['dhi']]
    if len(oc) > len(code) and not oc[len(code):].strip(b'\0'):
        oc = oc[:len(code)]             # the code rounded up to 256 bytes by ld -r
    if len(od) > len(data) and not od[len(data):].strip(b'\0'):
        od = od[:len(data)]
    if code == oc and data == od:
        print('%s: EQUAL (code %d, data %d)' % (m['name'], len(code), len(data)))
        return True
    a, b = [x for x in dis(oc, lo)], dis(code, lo)

    def cut(x):
        r = []
        for k, (pc, t) in enumerate(x):
            if t == 'push @r15,r14' and x[k + 1][1] == 'ld r14,r15':
                r.append((pc, []))
            if r:
                r[-1][1].append((pc, t))
        return r
    pa, pb = cut(a), cut(b)
    ok = 0
    for k in range(max(len(pa), len(pb))):
        if k >= len(pa) or k >= len(pb):
            print('  MISSING', k)
            break
        d1, d2 = pa[k][0] - pb[k][0], 0

        def norm(t, dl):
            # jumps inside the procedure relative to its start
            mm = re.match(r'(j[rp] (?:\w+,)?)%([0-9A-F]{4})$', t)
            if mm:
                return mm.group(1) + '+%04X' % ((int(mm.group(2), 16) - dl) & 0xFFFF)
            mm = re.match(r'call %([0-9A-F]{4})$', t)
            if mm and lo <= int(mm.group(1), 16) < hi:
                v = int(mm.group(1), 16)
                q = pa if dl == pa[k][0] else pb
                for n, x in enumerate(q):
                    if x[0] == v:
                        return 'call own%d' % n
            return t
        la = [norm(t, pa[k][0]) for pc, t in pa[k][1]]
        lb = [norm(t, pb[k][0]) for pc, t in pb[k][1]]
        if la == lb:
            ok += 1
            continue
        l = [x for x in difflib.unified_diff(la, lb, lineterm='', n=2 if show else 0)][2:]
        print('  %04x %s: %d lines differ' % (pa[k][0], g.sym.procs.get(pa[k][0], {}).get('name', ''),
                                              sum(x[0] in '+-' for x in l)))
        if show:
            for x in l[:show]:
                print('      ' + x)
    n = next((k for k in range(min(len(od), len(data))) if od[k] != data[k]), None)
    print('%s: %d of %d procedures equal; data %s' % (m['name'], ok, len(pa),
          'equal' if od == data else 'first difference at %s (%d, %d bytes)' % (
              '%04x' % (m['dlo'] + n) if n is not None else 'the end', len(od), len(data))))
    return False


def bounds(g):
    """the module bounds: what the data and the calls allow (a procedure is called only behind its definition)"""
    own, calls = {}, set()
    for a, p in ((p.addr, p) for p in g.order()):
        own[a] = set()
        for k in range(p.lo, p.hi + 1):
            i = p.ins[k]
            if i.mn == 'call' and i.ops[0].kind == 'da' and isinstance(g.procs.get(i.ops[0].a[1]), Proc):
                calls.add((a, i.ops[0].a[1]))
            if i.mn in ('cpir', 'cpirb'):
                m = g.mod(p.ins[k - 2].ops[1].a[1], 'd')
                if m:
                    own[a].add(m['name'])
    ms = [m for m in g.sym.mods if m['chi'] > m['clo']]
    al = sorted(own)
    for x, y in zip(ms, ms[1:]):
        if x['chi'] != y['clo']:
            continue
        lo = max([a for a in al if x['name'] in own[a]] + [x['clo']])
        hi = min([a for a in al if y['name'] in own[a]] + [y['chi']])
        # calls forward inside x or y
        bad = [(a, b) for a, b in calls if a < b and any(m['clo'] <= a < m['chi'] and m['clo'] <= b < m['chi'] for m in (x, y))]
        fw = [(a, b) for a, b in calls if a < b and x['clo'] <= a and b < y['chi']]
        up = min([b for a, b in fw if a < x['chi'] or a < hi and b <= hi] + [hi])
        dn = max([a for a, b in fw if b >= y['clo']] + [lo])
        print('%-10s %-10s at %04x, possible (%04x .. %04x]%s' % (x['name'], y['name'], x['chi'], dn, up,
              ' FORWARD ' + ' '.join('%04x>%04x' % z for z in sorted(bad)) if bad else ''))
    for n, m in ((m['name'], m) for m in ms):
        t = [a for a in al if m['clo'] <= a < m['chi'] and own[a] - {n}]
        if t:
            print('%s: CASE tables of another module: %s' % (n, ' '.join('%04x' % a for a in t)))


def main():
    a = sys.argv[1:]
    if not a:
        sys.exit(__doc__)
    g = Prog(a.pop(0))
    ps, ms, wd, comp, openl, show = [], [], None, False, False, 0
    while a:
        x = a.pop(0)
        if x == '-p':
            while a and a[0][0] != '-':
                ps.append(int(a.pop(0), 16))
        elif x == '-m':
            while a and a[0][0] != '-':
                ms.append(a.pop(0))
        elif x == '-w':
            wd = a.pop(0)
        elif x == '-c':
            comp = True
        elif x == '-u':
            openl = True
        elif x == '-b':
            return bounds(g)
        elif x == '-v':
            show = 40
    if ps:
        for p in ps:
            print('\n'.join(g.procs[p].text()))
            for e in g.procs[p].errs:
                print('  !! ' + e)
        return
    g.cross()
    for m in g.sym.mods:
        if ms and m['name'] not in ms or not ms and m['name'] in g.sym.hand:
            continue
        M = Mod(g, m)
        if not M.procs and not comp and not wd:
            continue
        t = M.text()
        if wd:
            os.makedirs(wd, exist_ok=True)
            open(os.path.join(wd, M.file()), 'w').write(t)
        errs = [(p.addr, e) for p in M.procs for e in p.errs]
        if openl or comp:
            for ad, e in errs:
                print('  %04x: %s' % (ad, e))
        if comp:
            o, msg = compile_mod(t, m['name'], os.path.join(paths.RECON_TMP, 'plzdec', m['name']))
            if o is None or 'error' in msg and ' 0 error' not in msg:
                print('%s: not compiled\n%s' % (m['name'], msg[-3000:]))
                continue
            code, data = compare(g, m, o, show)
            report(g, m, code, data, show)
        elif not wd and not openl:
            print(t)


if __name__ == '__main__':
    main()
