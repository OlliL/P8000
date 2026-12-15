#!/usr/bin/env python3
"""plz2c.py: PLZ/SYS modules of one program to C99 (increment 170, step 4.6: the first version of the C99 port of plzsys
and plzcg, from src/cmd/plz/sys and src/cmd/plz/cg; the result is then worked on by hand in host/PLZ).

  plz2c.py CONFIG.py OUTDIR

CONFIG.py (host/recon/plz2c.d/) sets:
  SRC      directory of the sources, relative to WEGA
  MODULES  list of (source, C file); a C file None: the module is read for its declarations only (written by hand)
  HEADER   the name of the header
  RENAME   {name: C name} for all modules (names of the C library, key words)
  LOCALREN {(source, name): C name}
Messages on stderr: what has to be looked at by hand (pointers as words, calls whose order matters, headings that differ
from the definition).

Semantics kept: BYTE, WORD, LONG arithmetic modulo 2**8, 2**16, 2**32 (a cast where the upper bits of a C int would be
seen), results as the return value, the second and further ones through pointers, written at the return.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
WEGA = os.path.dirname(os.path.dirname(HERE))

# ---------------------------------------------------------------- lexer
TOK = re.compile(r"""(?P<ws>(?:[\s,;]|:(?!=))+)|(?P<com>![^!]*!)|(?P<op>:=|\+=|-=|<>|<=|>=|\.\.\.|[-+*/=<>()\[\].^\#?])
 |(?P<hex>%[0-9A-Fa-f]+)|(?P<num>[0-9]+)|(?P<id>[A-Za-z_][A-Za-z0-9_]*)|(?P<str>'(?:[^'%]|%[0-9A-Fa-f]{2}|%.)*')""", re.X | re.S)
KEY = set("""MODULE CONSTANT TYPE GLOBAL INTERNAL EXTERNAL PROCEDURE RETURNS LOCAL ENTRY END IF THEN ELSE FI CASE DO OD
 EXIT REPEAT FROM RETURN ARRAY RECORD AND OR XOR MOD NOT ABS ANDIF ORIF INC DEC SIZEOF NIL BYTE WORD LONG INTEGER
 SHORT_INTEGER LONG_INTEGER""".split())
BASIC = {'BYTE': 8, 'SHORT_INTEGER': 8, 'WORD': 16, 'INTEGER': 16, 'LONG': 32, 'LONG_INTEGER': 32}
SIGNED = {'SHORT_INTEGER', 'INTEGER', 'LONG_INTEGER'}


class Tok:
    __slots__ = 'k v line own end colon'.split()

    def __init__(s, k, v, line, own, end):
        s.k, s.v, s.line, s.own, s.end, s.colon = k, v, line, own, end, False

    def __repr__(s):
        return '%s@%d' % (s.v, s.line)


def lex(text, fn):
    toks, coms, i, line = [], [], 0, 1
    while i < len(text):
        m = TOK.match(text, i)
        if not m:
            raise SystemExit('%s:%d: bad character %r' % (fn, line, text[i:i + 20]))
        k, v = m.lastgroup, m.group()
        own = text[text.rfind('\n', 0, i) + 1:i].strip() == ''
        end = line + v.count('\n')
        if k == 'com':
            coms.append(Tok('com', v[1:-1].strip(), line, own, end))
        elif k == 'id' and v in KEY:
            toks.append(Tok('kw', v, line, own, end))
        elif k != 'ws':
            toks.append(Tok(k, v, line, own, end))
        elif ':' in v and toks:
            toks[-1].colon = True
        line = end
        i = m.end()
    toks.append(Tok('eof', '', line, True, line))
    return toks, coms


# ---------------------------------------------------------------- types: 'BYTE'.., ('ptr', T), ('arr', n, T),
# ('rec', name), ('name', N) (looked up), 'CONST', 'NIL'
class Prog:
    def __init__(s):
        s.types = {}
        s.consts = {}       # name: (value, text)
        s.defs = {}         # global name: (kind, type/heading, module)

    def find(s, m, n):
        """the definition of the global name n for the module m: the one of its own pass first"""
        return s.defs.get((os.path.dirname(m.fn), n)) or s.defs.get(n)

    def res(s, t):
        while isinstance(t, tuple) and t[0] == 'name':
            t = s.types[t[1]]
        return t


def warn(*a):
    print(*a, file=sys.stderr)


class Var:
    def __init__(s, name, typ, scope, comment='', init=None):
        s.name, s.typ, s.scope, s.comment, s.init = name, typ, scope, comment, init
        s.used = False


class Proc:
    def __init__(s, name, params, results, scope):
        s.name, s.params, s.results, s.scope = name, params, results, scope
        s.comment = ''
        s.locals = []
        s.body = None
        s.used = False


class Parser:
    def __init__(s, prog, fn, cfile):
        s.p, s.fn, s.cfile = prog, fn, cfile
        s.src = fn.split('/')[-1]
        s.t, s.coms = lex(open(os.path.join(prog.src, fn), encoding='latin-1').read(), fn)
        s.i = 0
        s.names = {}
        s.items = []        # what the module defines, in order
        s.usedcom = set()
        s.head = s.coms[0].v if s.coms and s.coms[0].line == 1 else ''
        if s.head:
            s.usedcom.add(0)
        s.module()

    # helpers
    def err(s, m):
        raise SystemExit('%s:%d: %s at %r' % (s.fn, s.t[s.i].line, m, s.t[s.i].v))

    @property
    def c(s):
        return s.t[s.i]

    def at(s, *v):
        return s.c.v in v and s.c.k in ('kw', 'op')

    def eat(s, v=None):
        t = s.c
        if v is not None and not s.at(v):
            s.err('%s expected' % v)
        s.i += 1
        return t

    def ident(s):
        if s.c.k != 'id':
            s.err('name expected')
        s.i += 1
        return s.t[s.i - 1].v

    def trailing(s, line):
        for n, c in enumerate(s.coms):
            if c.line == line and not c.own and n not in s.usedcom:
                s.usedcom.add(n)
                return ' '.join(c.v.split())
        return ''

    def before(s, line):
        for n, c in enumerate(s.coms):
            if c.end in (line - 1, line) and c.own and n not in s.usedcom:
                s.usedcom.add(n)
                return ' '.join(c.v.split())
        return ''

    # declarations
    def module(s):
        s.mod = s.ident()
        s.eat('MODULE')
        while not s.at('END'):
            cls = s.eat().v
            if cls == 'CONSTANT':
                while s.c.k == 'id':
                    line = s.c.line
                    n = s.ident()
                    s.eat(':=')
                    st = s.i
                    e = s.expr()
                    v = constval(s.p, e)
                    txt = s.t[st].v if s.i == st + 1 else None
                    if n in s.p.consts and s.p.consts[n][0] != v:
                        warn('%s: constant %s differs: %s %s' % (s.fn, n, s.p.consts[n][0], v))
                    com = s.trailing(line)
                    old = s.p.consts.get(n)
                    s.p.consts[n] = (v, txt, com or (old[2] if old else ''))
                    s.names[n] = ('const', n)
            elif cls == 'TYPE':
                while s.c.k == 'id':
                    n = s.ident()
                    t = s.type(n)
                    if n in s.p.types and s.p.types[n] != t:
                        warn('%s: type %s differs: %s %s' % (s.fn, n, s.p.types[n], t))
                    s.p.types[n] = t
            elif cls in ('GLOBAL', 'INTERNAL', 'EXTERNAL'):
                while s.c.k == 'id':
                    s.decl(cls)
            else:
                s.err('declaration class')
        s.eat('END')
        s.ident()
        for n, c in enumerate(s.coms):
            if n not in s.usedcom:
                warn('%s:%d: comment lost: %s' % (s.fn, c.line, c.v[:60]))

    def type(s, own=None):
        if s.at(*BASIC):
            return s.eat().v
        if s.at('^'):
            s.eat()
            return ('ptr', s.type())
        if s.at('ARRAY'):
            s.eat()
            s.eat('[')
            dims = []
            while True:
                if s.at('*'):
                    s.eat()
                    dims.append(None)
                elif s.c.k in ('num', 'hex') or (s.c.k == 'id' and s.c.v in s.p.consts and s.c.v not in s.p.types):
                    dims.append(constval(s.p, s.expr()))
                else:
                    break
            t = s.type()
            s.eat(']')
            for d in reversed(dims):
                t = ('arr', d, t)
            return t
        if s.at('RECORD'):
            s.eat()
            s.eat('[')
            f = []
            while not s.at(']'):
                ns = [s.ident()]
                while s.c.k == 'id' and s.t[s.i + 1].v not in (']',) and not s.istypename():
                    ns.append(s.ident())
                t = s.type()
                f += [(n, t) for n in ns]
            s.eat(']')
            s.p.recs[own] = f
            return ('rec', own)
        return ('name', s.ident())

    def istypename(s):
        # a type name in a list of names: the last name before a name that begins the next field; here by the spelling
        return s.c.v.isupper()

    def heading(s, ext):
        s.eat('PROCEDURE')
        out = []
        for part in (0, 1):
            lst = []
            if part == 1:
                if not s.at('RETURNS'):
                    out.append(lst)
                    continue
                s.eat()
            if not s.at('('):
                out.append(lst)
                continue
            s.eat()
            while not s.at(')'):
                ns = []
                while s.c.k == 'id' and not s.istypename():
                    ns.append(s.ident())
                t = s.type()
                for n in ns or [None]:
                    lst.append((n, t))
            s.eat(')')
            out.append(lst)
        return out

    def decl(s, cls):
        line = s.c.line
        first = s.i
        names = [s.ident()]
        if s.at('PROCEDURE'):
            pr = Proc(names[0], *s.heading(cls == 'EXTERNAL'), cls)
            s.names[names[0]] = ('proc', pr)
            if cls == 'EXTERNAL':
                return
            pr.comment = s.before(line)
            pr.mod = s
            s.procbody(pr)
            s.items.append(pr)
            if cls == 'GLOBAL':
                s.p.defs[pr.name] = s.p.defs[os.path.dirname(s.fn), pr.name] = pr
            return
        while s.c.k == 'id' and not s.istypename():
            names.append(s.ident())
        t = s.type()
        init = None
        if s.at(':='):
            s.eat()
            init = s.init()
        com = s.trailing(line) or s.trailing(s.t[s.i - 1].line) or s.before(line)
        for n in names:
            v = Var(n, t, cls, com, init)
            v.mod = s
            s.names[n] = ('var', v)
            if cls != 'EXTERNAL':
                s.items.append(v)
                if cls == 'GLOBAL':
                    s.p.defs[n] = s.p.defs[os.path.dirname(s.fn), n] = v

    def init(s):
        if s.at('['):
            s.eat()
            l = []
            while not s.at(']'):
                if s.at('...'):
                    s.eat()
                    l.append('...')
                elif s.at('?'):
                    s.eat()
                    l.append(None)
                else:
                    l.append(s.init())
            s.eat(']')
            return l
        return s.expr()

    def procbody(s, pr):
        s.loc = {}
        for n, t in pr.params + pr.results:
            v = Var(n, t, 'param')
            s.loc[n] = v
        pr.pvars = [s.loc[n] for n, t in pr.params]
        pr.rvars = [s.loc[n] for n, t in pr.results]
        if s.at('LOCAL'):
            s.eat()
            while s.c.k == 'id':
                line = s.c.line
                ns = [s.ident()]
                while s.c.k == 'id' and not s.istypename():
                    ns.append(s.ident())
                t = s.type()
                com = s.trailing(line)
                for n in ns:
                    s.loc[n] = Var(n, t, 'local', com)
                    pr.locals.append(s.loc[n])
        s.eat('ENTRY')
        s.cur = pr
        pr.body = s.stmts()
        s.eat('END')
        if s.ident() != pr.name:
            s.err('END name')

    # statements
    def stmts(s):
        l = []
        while True:
            if s.at('END', 'FI', 'OD', 'ELSE', 'CASE'):
                return l
            com = s.before(s.c.line)
            if com:
                l.append(('com', com))
            l.append(s.stmt())

    def stmt(s):
        if s.at('IF'):
            s.eat()
            e = s.expr()
            if s.at('CASE'):
                arms, els = [], None
                while s.at('CASE'):
                    s.eat()
                    vals = []
                    while not s.at('THEN'):
                        vals.append(s.expr())
                    s.eat('THEN')
                    arms.append((vals, s.stmts()))
                if s.at('ELSE'):
                    s.eat()
                    els = s.stmts()
                s.eat('FI')
                return ('case', e, arms, els)
            s.eat('THEN')
            a = s.stmts()
            b = None
            if s.at('ELSE'):
                s.eat()
                b = s.stmts()
            s.eat('FI')
            return ('if', e, a, b)
        if s.at('DO'):
            return s.loop(None)
        if s.at('EXIT', 'REPEAT'):
            k = s.eat().v
            lab = None
            if s.at('FROM'):
                s.eat()
                lab = s.ident()
            return (k.lower(), lab)
        if s.at('RETURN'):
            s.eat()
            return ('return',)
        if s.c.k != 'id':
            s.err('statement')
        if s.t[s.i + 1].v == 'DO' and s.c.colon:
            return s.loop(s.ident())
        k = s.look(s.c.v)
        if k[0] == 'proc':
            return ('call', s.callexp())
        l = [s.desig()]
        while not s.at(':=', '+=', '-='):
            l.append(s.desig())
        op = s.eat().v
        return ('asg', op, l, s.expr())

    def loop(s, lab):
        s.eat('DO')
        b = s.stmts()
        s.eat('OD')
        return ('do', lab, b)

    def look(s, n):
        if getattr(s, 'loc', None) and n in s.loc:
            s.loc[n].used = True
            return ('var', s.loc[n])
        if n not in s.names:
            s.err('unknown name ' + n)
        k = s.names[n]
        if k[0] != 'const':
            k[1].used = True
            d = s.p.used
            d.add(n if k[1].scope != 'INTERNAL' else (s.fn, n))
        return k

    def callexp(s):
        pr = s.look(s.ident())[1]
        args = []
        if s.at('('):
            s.eat()
            while not s.at(')'):
                args.append(s.expr())
            s.eat(')')
        return ('callx', pr, args)

    def desig(s):
        v = s.look(s.ident())[1]
        e = ('var', v)
        return s.sel(e)

    def sel(s, e):
        while True:
            if s.at('^'):
                s.eat()
                e = ('deref', e)
            elif s.at('.'):
                s.eat()
                e = ('field', e, s.ident())
            elif s.at('['):
                s.eat()
                while not s.at(']'):
                    e = ('index', e, s.expr())
                s.eat(']')
            else:
                return e

    # expressions
    LEV = [['ORIF'], ['ANDIF'], ['=', '<>', '<', '>', '<=', '>='], ['+', '-', 'OR', 'XOR'], ['*', '/', 'MOD', 'AND']]

    def expr(s, lev=0):
        if lev == 5:
            return s.unary()
        a = s.expr(lev + 1)
        while s.at(*s.LEV[lev]):
            op = s.eat().v
            b = s.expr(lev + 1)
            a = ('bin', op, a, b)
        return a

    def unary(s):
        if s.at('+', '-', 'NOT', 'ABS', 'INC', 'DEC'):
            op = s.eat().v
            return ('un', op, s.unary())
        if s.at('#'):
            s.eat()
            if s.c.k == 'str':
                return ('addr', s.prim())
            return ('addr', s.desig())
        if s.at(*BASIC):
            t = s.eat().v
            return ('conv', t, s.unary())
        if s.c.k == 'id' and s.c.v in s.p.types and s.c.v not in s.names:
            return ('conv', ('name', s.ident()), s.unary())
        if s.at('SIZEOF'):
            s.eat()
            return ('sizeof', s.unary())
        return s.prim()

    def prim(s):
        t = s.c
        if s.at('('):
            s.eat()
            e = s.expr()
            s.eat(')')
            return ('par', e)
        if t.k in ('num', 'hex'):
            s.i += 1
            return ('num', int(t.v) if t.k == 'num' else int(t.v[1:], 16), t.v)
        if t.k == 'str':
            s.i += 1
            return ('str', unstr(t.v))
        if s.at('NIL'):
            s.eat()
            return ('nil',)
        if t.k == 'id':
            k = s.look(t.v)
            if k[0] == 'const':
                s.i += 1
                return ('const', t.v)
            if k[0] == 'proc':
                return s.sel(s.callexp())
            return s.desig()
        s.err('expression')


ESC = {'R': 13, 'L': 10, 'T': 9, 'P': 12, 'Q': 39, '%': 37, 'r': 13, 'l': 10, 't': 9, 'p': 12, 'q': 39}


def unstr(v):
    v = v[1:-1]
    out = []
    i = 0
    while i < len(v):
        if v[i] == '%':
            if re.match('[0-9A-Fa-f]{2}', v[i + 1:i + 3]):
                out.append(int(v[i + 1:i + 3], 16))
                i += 3
            else:
                out.append(ESC[v[i + 1]])
                i += 2
        else:
            out.append(ord(v[i]))
            i += 1
    return bytes(out)


def constval(p, e):
    """the value of a constant expression or None"""
    k = e[0]
    if k == 'num':
        return e[1]
    if k == 'str' and len(e[1]) <= 2:
        v = 0
        for b in e[1]:
            v = v * 256 + b
        return v
    if k == 'const':
        return p.consts[e[1]][0]
    if k == 'par':
        return constval(p, e[1])
    if k == 'un':
        v = constval(p, e[2])
        if v is None:
            return None
        return {'-': -v, '+': v, 'NOT': ~v}.get(e[1])
    if k == 'bin':
        a, b = constval(p, e[2]), constval(p, e[3])
        if a is None or b is None:
            return None
        return {'+': lambda: a + b, '-': lambda: a - b, '*': lambda: a * b, '/': lambda: a // b, 'AND': lambda: a & b,
                'OR': lambda: a | b, 'XOR': lambda: a ^ b, 'MOD': lambda: a % b}.get(e[1], lambda: None)()
    return None


# ---------------------------------------------------------------- C expressions
# precedence of C, the higher binds tighter
PREC = {'||': 1, '&&': 2, '|': 3, '^': 4, '&': 5, '==': 6, '!=': 6, '<': 7, '>': 7, '<=': 7, '>=': 7, '+': 9, '-': 9,
        '*': 10, '/': 10, '%': 10, 'un': 11, 'post': 12}
COP = {'=': '==', '<>': '!=', 'AND': '&', 'OR': '|', 'XOR': '^', 'MOD': '%', 'ANDIF': '&&', 'ORIF': '||'}
NEG = {'==': '!=', '!=': '==', '<': '>=', '>=': '<', '>': '<=', '<=': '>'}


class X:
    """a C expression: text, precedence, type, whether its C value is that of the PLZ type (no upper bits)"""

    def __init__(s, c, prec, typ, exact=True, val=None, calls=0, globs=False):
        s.c, s.prec, s.typ, s.exact, s.val, s.calls, s.globs = c, prec, typ, exact, val, calls, globs

    def at(s, prec):
        return s.c if s.prec >= prec else '(%s)' % s.c


def purity(p):
    """p.pure: the procedures that change nothing but their own variables (fatal aside)"""
    d = {}

    def walk(x, out):
        if isinstance(x, (list, tuple)):
            if x and x[0] == 'asg':
                for q in x[2]:
                    if not (q[0] == 'var' and q[1].scope in ('param', 'local')):
                        out.add(None)
            if x and x[0] == 'callx':
                out.add(x[1].name)
            for q in x:
                walk(q, out)
    for pr in p.defs.values():
        if isinstance(pr, Proc):
            walk(pr.body, d.setdefault(pr.name, set()))
    for m in p.mods:
        for pr in m.items:
            if isinstance(pr, Proc) and pr.name not in d:
                walk(pr.body, d.setdefault(pr.name, set()))
    pure = set(d) | {'fatal'}
    while True:
        bad = {n for n in pure if n != 'fatal' and any(q not in pure for q in d[n])}
        if not bad:
            return pure
        pure -= bad


class Gen:
    def __init__(s, prog, mod):
        s.p, s.m = prog, mod
        s.out = []
        s.labn = 0

    # types
    def ct(s, t):
        """(prefix, stars, suffix) of a declaration"""
        stars, suf = '', ''
        while True:
            r = t if isinstance(t, str) else t[0]
            if r == 'name':
                t = s.p.types[t[1]]
            elif r == 'ptr':
                stars += '*'
                t = s.p.res(t[1])
                if t[0] == 'arr':
                    t = t[2]
            elif r == 'rec':
                return t[1], stars, suf
            elif r == 'arr':
                suf += '[%s]' % ('' if t[1] is None else t[1])
                t = t[2]
            else:
                return t, stars, suf

    def cdecl(s, name, t):
        a, b, c = s.ct(t)
        return '%s %s%s%s' % (a, b, name, c)

    def ctype(s, t):
        a, b, c = s.ct(t)
        return a + (' ' + b if b else '') + c

    def same(s, a, b):
        return s.ctype(a) == s.ctype(b)

    def name(s, n, v=None):
        r = s.p.localren.get((s.m.src, n))
        if r and (v is None or v.scope != 'EXTERNAL'):
            return r
        if v is not None and v.scope in ('local', 'param'):
            return s.p.locren.get(n, n)
        d = s.p.find(s.m, n)
        if d is not None and v is not None and v.scope != 'INTERNAL':
            r = s.p.localren.get((d.mod.src, n))
            if r:
                return r
        return s.p.rename.get(n, n)

    def warn(s, m):
        warn('%s %s: %s' % (s.m.src, s.pr.name if s.pr else '', m))

    # expressions
    def narrow(s, x):
        if x.exact:
            return x
        return X('(%s)%s' % (s.ctype(x.typ), x.at(PREC['un'])), PREC['un'], x.typ, True, x.val, x.calls, x.globs)

    def x(s, e, want=None):
        k = e[0]
        p = s.p
        if k == 'num':
            v, txt = e[1], e[2]
            c = '0x%02X' % v if txt[0] == '%' and v > 9 else str(v)
            return X(c, 13, 'CONST', True, v)
        if k == 'str':
            if len(e[1]) == 1:
                return X(cchar(e[1][0]), 13, 'CONST', True, e[1][0])
            return X(cstr(e[1]), 13, ('arr', len(e[1]), 'BYTE'))
        if k == 'nil':
            return X('NIL' if p.nil else 'NULL', 13, 'NIL')
        if k == 'const':
            return X(p.rename.get(e[1], e[1]), 13, 'CONST', True, p.consts[e[1]][0])
        if k == 'par':
            return s.x(e[1], want)
        if k == 'var':
            v = e[1]
            return X(s.name(v.name, v), 13, v.typ, globs=v.scope in ('GLOBAL', 'INTERNAL', 'EXTERNAL'))
        if k == 'callx':
            return s.callc(e, [])
        if k == 'deref':
            a = s.x(e[1])
            t = p.res(a.typ)
            t2 = t[1]
            if p.res(t2)[0] == 'arr':
                return X(a.at(12), 12, t2, calls=a.calls, globs=True)   # the pointer itself is the array
            return X('*' + a.at(11), 11, t2, calls=a.calls, globs=True)
        if k == 'field':
            if e[1][0] == 'deref':
                a = s.x(e[1][1])
                t = p.res(p.res(a.typ)[1])
                c = '%s->%s'
            else:
                a = s.x(e[1])
                t = p.res(a.typ)
                c = '%s.%s'
            f = dict(p.recs[t[1]])[e[2]]
            return X(c % (a.at(12), p.fieldren.get(e[2], e[2])), 12, f, calls=a.calls, globs=True)
        if k == 'index':
            a = s.x(e[1])
            i = s.x(e[2])
            t = p.res(a.typ)
            if not (i.exact or (p.res(i.typ) == 'WORD' and i.prec == 9)):
                i = s.narrow(i)
            return X('%s[%s]' % (a.at(12), i.c), 12, t[2], calls=a.calls + i.calls, globs=True)
        if k == 'addr':
            return s.addr(e[1])
        if k == 'sizeof':
            s.warn('SIZEOF')
            a = s.x(e[1])
            return X('sizeof %s' % a.at(11), 11, 'CONST')
        if k == 'conv':
            return s.conv(e[1], s.x(e[2]))
        if k == 'un':
            return s.un(e)
        if k == 'bin':
            return s.bin(e, want)
        raise Exception(k)

    def addr(s, d):
        if d[0] == 'str':
            return X(cstr(d[1]), 13, ('ptr', 'BYTE'))
        if d[0] == 'index':
            a = s.x(d[1])
            t = s.p.res(a.typ)[2]
            i = s.x(d[2])
            if i.val == 0 and s.p.res(t)[0] != 'arr':
                return X(a.c, a.prec, ('ptr', t), calls=a.calls)
        a = s.x(d)
        if d[0] == 'deref':
            return s.x(d[1])
        if s.p.res(a.typ)[0] == 'arr':
            return X(a.c, a.prec, ('ptr', a.typ), calls=a.calls)
        return X('&' + a.at(11), 11, ('ptr', a.typ), calls=a.calls)

    def conv(s, t, a):
        rt, ra = s.p.res(t), s.p.res(a.typ)
        mk = lambda c, prec, exact=True: X(c, prec, t, exact, a.val, a.calls, a.globs)
        if rt[0] == 'ptr':
            if ra == 'CONST' or ra in BASIC:
                s.warn('number to pointer: %s' % a.c)
                return mk('(%s)%s' % (s.ctype(t), a.at(11)), 11)
            if ra == 'NIL' or s.same(t, a.typ):
                return mk(a.c, a.prec)
            return mk('(%s)%s' % (s.ctype(t), a.at(11)), 11)
        if ra[0] == 'ptr':
            s.warn('pointer to number: %s' % a.c)
            return mk('(%s)%s' % (rt, a.at(11)), 11)
        if ra == 'CONST':
            if inrange(a.val, rt) and rt not in ('LONG', 'LONG_INTEGER'):
                return mk(a.c, a.prec)
            return mk('(%s)%s' % (rt, a.at(11)), 11)
        if ra == rt:
            return mk(a.c, a.prec, a.exact)
        n, w = BASIC[ra], BASIC[rt]
        if w > n:
            a = s.narrow(a)
            if (ra not in SIGNED or rt in SIGNED) and w == 16:
                return mk(a.c, a.prec)      # the value fits
            return mk('(%s)%s' % (rt, a.at(11)), 11)
        if rt == 'INTEGER':
            return mk('S16(%s)' % a.c, 12)
        return mk('(%s)%s' % (rt, a.at(11)), 11)

    def un(s, e):
        op = e[1]
        if op in ('INC', 'DEC'):
            n = 1
            a = e[2]
            while a[0] == 'un' and a[1] == op:
                n += 1
                a = a[2]
            a = s.x(a)
            return X('%s %s %d' % (a.at(9), '+' if op == 'INC' else '-', n), 9, a.typ, calls=a.calls, globs=a.globs)
        a = s.x(e[2])
        if op == '+':
            return a
        if op == 'ABS':
            s.warn('ABS')
            return X('abs(%s)' % a.c, 12, a.typ)
        c = {'-': '-', 'NOT': '~'}[op]
        v = None if a.val is None else (-a.val if c == '-' else ~a.val)
        if c == '-' and a.c.startswith('-'):
            a.prec = 0
        return X(c + a.at(11), 11, a.typ, a.typ == 'CONST', v, a.calls, a.globs)

    def bin(s, e, want=None):
        op = COP.get(e[1], e[1])
        a, b = s.x(e[2]), s.x(e[3])
        ra, rb = s.p.res(a.typ), s.p.res(b.typ)
        if op not in ('&&', '||') and (a.calls and (b.calls or b.globs) or b.calls and a.globs):
            s.warn('order: %s %s %s' % (a.c, op, b.c))
        calls, globs = a.calls + b.calls, a.globs or b.globs
        pr = PREC[op]
        if op in ('&&', '||'):
            f = lambda y: y.at(pr) if not (op == '||' and y.prec == 2) else '(%s)' % y.c
            return X('%s %s %s' % (f(a), op, f(b)), pr, 'BOOL', True, None, calls, globs)
        t = b.typ if ra == 'CONST' else a.typ
        rt = s.p.res(t)
        if op in NEG:
            a, b = s.narrow(a), s.narrow(b)
            if ra != 'NIL' and ra[0] == 'ptr' or rb[0] == 'ptr':
                if ra != 'NIL' and rb != 'NIL' and not s.same(a.typ, b.typ):
                    s.warn('compare: %s %s' % (s.ctype(a.typ), s.ctype(b.typ)))
            else:
                for q in (a, b):
                    if s.p.res(q.typ) == 'CONST' and rt in BASIC and not inrange(q.val, rt):
                        q.c, q.prec = '(%s)%s' % (rt, q.at(11)), 11
            return X('%s %s %s' % (a.at(8), op, b.at(8)), pr, 'BOOL', True, None, calls, globs)
        val = None
        if ra == 'CONST' and rb == 'CONST':
            val = constval(s.p, e)
        if op in '/%':
            a, b = s.narrow(a), s.narrow(b)
            if rb != 'CONST':
                s.warn('division: %s %s %s' % (a.c, op, b.c))
            ex = True
        elif op in '&|^':
            ex = a.exact and b.exact
            for q in (a, b):
                if q.val is not None and q.val < 0:
                    ex = False
            if op == '&' and rt != 'CONST':
                for q, r in ((a, b), (b, a)):
                    if q.val is not None and 0 <= q.val < 1 << BASIC.get(rt, 16):
                        ex = True
        else:
            ex = val is not None or rt == 'LONG'
        ca, cb = a, b
        mix = {'+': 9, '-': 9, '*': 10, '/': 10, '%': 10}
        if op in mix:
            l, r = a.at(pr), b.at(pr + 1)
        else:       # & | ^: parentheses around everything else but the same operator
            par = lambda y: y.c if y.prec >= 11 or y.prec == pr else '(%s)' % y.c
            l, r = par(a), par(b)
        if op == '*' and rt == 'WORD' and not any(q.val is not None and 0 <= q.val < 32768 for q in (a, b)):
            l = '(LONG)' + a.at(11)
        if rt == 'LONG_INTEGER' and op in '+-*':
            s.warn('LONG_INTEGER arithmetic %s' % op)
        return X('%s %s %s' % (l, op, r), pr, t, ex, val, calls, globs)

    def passarg(s, x, t, what):
        """x as the value of the type t"""
        rt, ra = s.p.res(t), s.p.res(x.typ)
        if ra == 'NIL':
            return x.c
        if ra == 'CONST':
            if rt in BASIC and not inrange(x.val, rt):
                return '(%s)%s' % (rt, x.at(11))
            return x.c
        if rt[0] == 'ptr':
            if not s.same(t, x.typ):
                if ra[0] != 'ptr':
                    s.warn('%s: %s for %s' % (what, s.ctype(x.typ), s.ctype(t)))
                return '(%s)%s' % (s.ctype(t), x.at(11))
            return x.c
        if rt != ra:
            s.warn('%s: %s for %s: %s' % (what, s.ctype(x.typ), s.ctype(t), x.c))
        return x.c

    def heading(s, pr):
        d = s.p.find(s.m, pr.name) if pr.scope == 'EXTERNAL' else pr
        if d is None:
            if pr.name not in s.p.hand:
                s.warn('no definition of %s' % pr.name)
                s.p.hand.add(pr.name)
            d = pr
        return d

    def callc(s, e, targets):
        pr, args = e[1], e[2]
        d = s.heading(pr)
        if len(d.params) != len(args) or len(d.results) != len(pr.results):
            s.warn('call of %s: %d arguments for %d, %d results for %d' % (pr.name, len(args), len(d.params), len(pr.results), len(d.results)))
        cs, calls, globs = [], 0, False
        for n, a in enumerate(args):
            x = s.x(a)
            if x.calls and (calls or globs) or calls and x.globs:
                s.warn('order of arguments: %s(.. %s ..)' % (pr.name, x.c))
            calls += x.calls
            globs = globs or x.globs
            # the view of the caller (its heading), then the parameter
            t0 = pr.params[n][1] if n < len(pr.params) else x.typ
            t1 = d.params[n][1] if n < len(d.params) else t0
            if not s.same(t0, t1) and s.p.res(t0)[0] != 'ptr':
                s.warn('heading of %s: %s for %s' % (pr.name, s.ctype(t0), s.ctype(t1)))
                if s.p.res(t0) in BASIC and s.p.res(x.typ) != 'CONST':
                    x = X('(%s)%s' % (s.ctype(t0), x.at(11)), 11, t1)
            cs.append(s.passarg(x, t1, 'argument of ' + pr.name))
        cs += targets
        t = None
        if d.results:
            t = d.results[0][1]
            t0 = pr.results[0][1] if pr.results else t
            if not s.same(t, t0):
                if s.p.res(t)[0] == 'ptr' and s.p.res(t0)[0] == 'ptr':
                    return X('(%s)%s(%s)' % (s.ctype(t0), s.name(pr.name, pr), ', '.join(cs)), 11, t0, calls=int(pr.name not in s.p.pure) + calls, globs=True)
                s.warn('result of %s: %s for %s' % (pr.name, s.ctype(t0), s.ctype(t)))
        return X('%s(%s)' % (s.name(pr.name, pr), ', '.join(cs)), 12, t, calls=int(pr.name not in s.p.pure) + calls, globs=True)

    def cond(s, e, neg=False):
        while e[0] == 'par':
            e = e[1]
        if neg:
            if e[0] == 'bin' and e[1] in ('ANDIF', 'ORIF'):
                op = '||' if e[1] == 'ANDIF' else '&&'
                pr = PREC[op]
                a, b = s.cond(e[2], True), s.cond(e[3], True)
                f = lambda y: y.at(pr) if not (op == '||' and y.prec == 2) else '(%s)' % y.c
                return X('%s %s %s' % (f(a), op, f(b)), pr, 'BOOL')
            if e[0] == 'bin' and COP.get(e[1], e[1]) in NEG:
                inv = {'=': '<>', '<>': '=', '<': '>=', '>=': '<', '>': '<=', '<=': '>'}[e[1]]
                return s.x(('bin', inv, e[2], e[3]))
            raise Exception('negation')
        return s.x(e)

    # statements
    def line(s, ind, txt):
        """a line, broken at 110 columns"""
        pre = '\t' * ind
        w = 110 - 8 * ind
        while len(txt) > w:
            cut = -1
            depth = 0
            instr = None
            for i, ch in enumerate(txt[:w]):
                if instr:
                    if ch == instr and txt[i - 1] != '\\':
                        instr = None
                elif ch in '"\'':
                    instr = ch
                elif ch == ' ' and i > 20:
                    cut = i
            if cut < 0:
                break
            s.out.append(pre + txt[:cut])
            txt = '    ' + txt[cut + 1:]
        s.out.append(pre + txt)

    def block(s, l, ind):
        i = 0
        while i < len(l):
            st = l[i]
            # for: v := a  DO IF v >= n THEN EXIT FI ... v += 1 OD
            if st[0] == 'asg' and i + 1 < len(l) and l[i + 1][0] == 'do' and s.forloop(st, l[i + 1], ind):
                i += 2
                continue
            s.stmt(st, ind)
            i += 1
        if l and s.pendinglabel and l[-1][0] == 'do':
            s.line(ind, ';')
            s.pendinglabel = False

    def isstep(s, st, v):
        if st[0] != 'asg' or len(st[2]) != 1 or st[2][0] != ('var', v):
            return False
        e = st[3]
        if st[1] in ('+=', '-='):
            return constval(s.p, e) is not None
        return e[0] == 'un' and e[1] in ('INC', 'DEC') and e[2] == ('var', v) or \
            e[0] == 'bin' and e[1] in '+-' and e[2] == ('var', v) and constval(s.p, e[3]) is not None

    def forloop(s, ini, do, ind):
        if len(ini[2]) != 1 or ini[1] != ':=' or ini[2][0][0] != 'var':
            return False
        v = ini[2][0][1]
        b = do[2]
        if len(b) < 2 or not isexit(b[0]) or not s.isstep(b[-1], v) or not uses(b[0][1], v):
            return False
        if has(b[1:], 'repeat', do[1]):
            return False
        i, st = s.simple(ini), s.simple(b[-1])
        s.dobody('for (%s; %s; %s)' % (i, s.cond(b[0][1], True).c, st), b[1:-1], do, ind)
        return True

    def dobody(s, head, body, do, ind, tail=None):
        lab = None
        if needlabel(body, do[1]):
            s.labn += 1
            lab = 'out%s' % ('' if s.labn == 1 else s.labn)
        rlab = None
        if do[1] and has(body, 'repeat', do[1], onlylab=True):
            s.labn += 1
            rlab = 'again%d' % s.labn
        s.loops.append((do[1], lab, rlab))
        single = len(body) == 1 and simple1(body[0]) and tail is None
        if not body and tail is None:
            s.line(ind, head)
            s.line(ind + 1, ';')
        else:
            s.line(ind, head + ('' if single else ' {'))
            s.block(body, ind + 1)
            if rlab:
                s.line(ind, rlab + ':;')
            if not single:
                s.line(ind, '}' + (' ' + tail if tail else ''))
        s.loops.pop()
        if lab:
            s.out.append('\t' * max(ind - 1, 0) + lab + ':')
            s.pendinglabel = True

    def simple(s, st):
        """an assignment or call as a C expression"""
        if st[0] == 'call':
            e = st[1]
            d = s.heading(e[1])
            return s.callc(e, ['NULL'] * max(0, len(d.results) - 1)).c
        _, op, l, e = st
        if len(l) > 1:
            if e[0] != 'callx':
                raise Exception('multiple')
            d = s.heading(e[1])
            tg = []
            for n, q in enumerate(l[1:], 1):
                x = s.x(q)
                rt = d.results[n][1]
                if not s.same(rt, x.typ):
                    s.warn('result %d of %s: %s for %s' % (n + 1, e[1].name, s.ctype(x.typ), s.ctype(rt)))
                tg.append('&' + x.at(11))
            c = s.callc(e, tg)
            return '%s = %s' % (s.x(l[0]).c, s.passarg(c, s.x(l[0]).typ, 'assignment'))
        v = s.x(l[0])
        if op == ':=':
            # x := x + 1, p := INC p
            if e[0] == 'un' and e[1] in ('INC', 'DEC'):
                n, a = 1, e[2]
                while a[0] == 'un' and a[1] == e[1]:
                    n += 1
                    a = a[2]
                if a == l[0]:
                    o = '+' if e[1] == 'INC' else '-'
                    return '%s%s' % (v.at(12), o * 2) if n == 1 else '%s %s= %d' % (v.c, o, n)
            if e[0] == 'bin' and e[1] in ('+', '-', '*', '/', 'OR', 'AND', 'XOR', 'MOD') and e[2] == l[0]:
                op = COP.get(e[1], e[1]) + '='
                e = e[3]
                if op in ('/=', '%='):
                    s.x(('bin', '/', l[0], e))
            else:
                x = s.x(e)
                return '%s = %s' % (v.c, s.passarg(x, v.typ, 'assignment'))
        x = s.x(e)
        if op in ('+=', '-=') and x.val == 1:
            return v.at(12) + op[0] * 2
        if op == '*=' and s.p.res(v.typ) == 'WORD' and x.val is None:
            return '%s = (LONG)%s * %s' % (v.c, v.at(11), x.at(11))
        if op in ('/=', '%='):
            x = s.narrow(x)
        if s.p.res(v.typ) in BASIC and x.val is None and s.p.res(x.typ) != s.p.res(v.typ):
            s.warn('assignment %s: %s for %s' % (op, s.ctype(x.typ), s.ctype(v.typ)))
        return '%s %s %s' % (v.c, op, x.c)

    def ret(s):
        pr = s.pr
        for n, v in enumerate(pr.rvars[1:], 1):
            yield '*%sp = %s;' % (v.name, s.name(v.name, v))
        yield 'return %s;' % s.name(pr.rvars[0].name, pr.rvars[0]) if pr.rvars else 'return;'

    def stmt(s, st, ind):
        s.pendinglabel = False
        k = st[0]
        if k == 'com':
            for q in comment(st[1], ind):
                s.out.append(q)
        elif k in ('asg', 'call'):
            s.line(ind, s.simple(st) + ';')
        elif k == 'retval':
            if st[1][0] == 'callx' or True:
                x = s.x(st[1])
            s.line(ind, 'return %s;' % s.passarg(x, s.pr.results[0][1], 'return'))
        elif k == 'return':
            for q in s.ret():
                s.line(ind, q)
        elif k == 'exit':
            s.line(ind, s.jump(st[1], 0))
        elif k == 'repeat':
            s.line(ind, s.jump(st[1], 1))
        elif k == 'do':
            s.do(st, ind)
        elif k == 'if':
            s.iff(st, ind, 'if')
        elif k == 'case':
            s.case(st, ind)
        else:
            raise Exception(k)

    def jump(s, lab, rep):
        n = len(s.loops) - 1
        if lab:
            while s.loops[n][0] != lab:
                n -= 1
        else:
            while s.loops[n][0] == '<switch>':
                n -= 1
        inner = n == max(i for i, q in enumerate(s.loops) if q[0] != '<switch>')
        if rep:
            return 'continue;' if inner else 'goto %s;' % s.loops[n][2]
        while s.loops[n][0] == '<switch>':
            n -= 1
        return 'break;' if n == len(s.loops) - 1 else 'goto %s;' % s.loops[n][1]

    def do(s, st, ind):
        b = st[2]
        if b and isexit(b[0]) and len(b) > 1:
            s.dobody('while (%s)' % s.cond(b[0][1], True).c, b[1:], st, ind)
        elif b and len(b) > 1 and isexit(b[-1]) and not has(b, 'repeat', st[1]):
            s.dobody('do', b[:-1], st, ind, 'while (%s);' % s.cond(b[-1][1], True).c)
        else:
            s.dobody('for (;;)', b, st, ind)

    def arm(s, head, b, ind, more):
        single = len(b) == 1 and simple1(b[0]) and not (b[0][0] == 'return' and len(s.pr.results) > 1)
        s.line(ind, head + ('' if single else ' {'))
        s.block(b, ind + 1)
        if not single:
            s.line(ind, '}')
        return single

    def iff(s, st, ind, kw):
        first = len(s.out)
        arms = []
        while True:
            arms.append((s.cond(st[1]).c, st[2]))
            e = st[3]
            if e and len(e) == 1 and e[0][0] == 'if':
                st = e[0]
                continue
            break
        s.chain(arms, e, ind)

    def chain(s, arms, els, ind):
        bodies = [b for c, b in arms] + ([els] if els else [])
        braces = any(not (len(b) == 1 and simple1(b[0]) and not (b[0][0] == 'return' and len(s.pr.results) > 1)) for b in bodies)
        for n, (c, b) in enumerate(arms):
            s.line(ind, ('} ' if braces and n else '') + ('else ' if n else '') + 'if (%s)' % c + (' {' if braces else ''))
            if not b and not braces:
                s.line(ind + 1, ';')
            s.block(b, ind + 1)
        if els:
            s.line(ind, ('} else {' if braces else 'else'))
            s.block(els, ind + 1)
        if braces:
            s.line(ind, '}')

    def case(s, st, ind):
        _, e, arms, els = st
        x = s.x(e)
        nvals = sum(len(v) for v, b in arms)
        exits = any(hasexit(b) for v, b in arms) or (els and hasexit(els))
        if exits and nvals <= 4 and not x.calls or len(arms) == 1 and nvals <= 2 and not x.calls:
            # an if chain: break leaves the loop
            def eq(v):
                return s.x(('bin', '=', e, v)).c
            s.chain([(' || '.join(eq(v) for v in vs), b) for vs, b in arms], els, ind)
            return
        s.line(ind, 'switch (%s) {' % s.narrow(x).c)
        s.loops.append(('<switch>', None, None))
        rt = s.p.res(x.typ)
        for vs, b in arms:
            l = []
            for v in vs:
                q = s.x(v)
                c = q.c if inrange(q.val, rt) else '(%s)%s' % (rt, q.at(11))
                l.append('case %s:' % c)
            s.line(ind, ' '.join(l))
            s.block(b, ind + 1)
            if not (b and ends(b[-1])):
                s.line(ind + 1, 'break;')
        if els:
            s.line(ind, 'default:')
            s.block(els, ind + 1)
            if not ends(els[-1]):
                s.line(ind + 1, 'break;')
        s.loops.pop()
        s.line(ind, '}')

    # procedures and data
    def proto(s, pr, names=True):
        r = s.ctype(pr.results[0][1]) if pr.results else 'void'
        l = [s.cdecl(s.p.locren.get(n, n) if n else '', t).rstrip() for n, t in pr.params]
        l += [s.cdecl('*' + n + 'p', t) if n else s.ctype(('ptr', t)) for n, t in pr.results[1:]]
        return '%s%s%s(%s)' % (r, '' if r.endswith('*') else ' ', s.name(pr.name, pr), ', '.join(l) or 'void')

    def proc(s, pr):
        s.pr = pr
        s.loops = []
        s.labn = 0
        s.pendinglabel = False
        body = pr.body
        keep = list(pr.rvars)
        if len(pr.rvars) == 1:
            b2 = tail(body, pr.rvars[0])
            if b2 is not None and not uses(b2, pr.rvars[0]) and not uses(b2, None, 'return'):
                body, keep = b2, []
            else:
                body = [inner(q, pr.rvars[0]) for q in body]
        s.out.append('')
        if pr.comment:
            s.out += comment(pr.comment, 0)
        s.line(0, ('static ' if pr.scope == 'INTERNAL' else '') + s.proto(pr))
        s.out.append('{')
        n0 = len(s.out)
        decls = [v for v in keep] + [v for v in pr.locals if v.used]
        # one line per type
        seen = []
        for v in decls:
            a, b, c = s.ct(v.typ)
            nm = b + s.name(v.name, v) + c
            if v.comment:
                seen.append([a, [nm], v.comment])
                continue
            for q in seen:
                if q[0] == a and not q[2]:
                    q[1].append(nm)
                    break
            else:
                seen.append([a, [nm], ''])
        for a, l, c in seen:
            s.line(1, '%s %s;%s' % (a, ', '.join(l), ' /* %s */' % c if c else ''))
        if seen:
            s.out.append('')
        s.block(body, 1)
        if pr.results and not (body and ends(body[-1])):
            for q in s.ret():
                s.line(1, q)
        elif s.pendinglabel:
            s.line(1, ';')
        s.out.append('}')
        s.pr = None

    def initc(s, v, t):
        p = s.p
        rt = p.res(t)
        if isinstance(v, list):
            el = rt[2] if rt[0] == 'arr' else None
            fs = p.recs[rt[1]] if rt[0] == 'rec' else None
            out = []
            for n, q in enumerate(v):
                if q == '...':
                    last = v[n - 1]
                    z = last if isinstance(last, list) else [last]
                    rep = (rt[1] if rt[0] == 'arr' else len(fs)) - (n - 1)
                    out += [out[-1]] * (rep - 1)
                    break
                out.append('0' if q is None else s.initc(q, el if el else fs[n][1]))
            for n, ft in (fs or [])[len(out):]:
                ft = p.res(ft)
                out.append('NULL' if ft[0] == 'ptr' else '{ 0 }' if ft[0] == 'arr' else '0')
            return '{ %s }' % ', '.join(out)
        if v[0] == 'str' and rt[0] == 'arr':
            return cstr(v[1])
        return s.passarg(s.x(v), t, 'initial value')

    def data(s, v):
        st = 'static ' if v.scope == 'INTERNAL' else ''
        t = v.typ
        d = s.cdecl(s.name(v.name, v), t)
        i = ''
        if v.init is not None:
            i = ' = ' + s.initc(v.init, t)
        if i.startswith(' = {') and len(st + d + i + v.comment) > 100:
            if v.comment:
                s.out += comment(v.comment, 0)
            s.out.append(st + d + ' = {')
            rows, cur, depth = [], '', 0
            for q in re.findall(r"'(?:\\.|[^'])*'|.", i[4:-1]):
                depth += (q == '{') - (q == '}')
                cur += q
                if q == ',' and depth == 0:
                    rows.append(cur.strip())
                    cur = ''
            rows.append(cur.strip())
            ln = ''
            for q in rows:
                if ln and len(ln) + len(q) > 100:
                    s.out.append('\t' + ln)
                    ln = ''
                ln += (' ' if ln else '') + q
            s.out += ['\t' + ln, '};']
            return
        c = '; /* %s */' % v.comment if v.comment else ';'
        s.line(0, st + d + i + c)

    def module(s):
        s.pr = None
        m = s.m
        h = re.sub(r'/usr/\S+ 0x\S+ \(PLZ/SYS\), its data\s+0x\S+:\s*', '', ' '.join(m.head.split()))
        h = re.sub(r'^\S+: ', '', h)
        s.out += comment('%s: %s (PLZ/SYS): %s' % (m.cfile, m.src, h), 0, True)
        s.out.append('#include "%s"' % s.p.header)
        if any(isinstance(it, Var) and it.name != 'sccsid' and (it.used or it.scope != 'INTERNAL') for it in m.items):
            s.out.append('')
        for it in m.items:
            if isinstance(it, Var):
                if it.name == 'sccsid':
                    continue
                if it.scope == 'INTERNAL' and not it.used:
                    warn('%s: %s is never used: left out' % (m.src, it.name))
                    continue
                s.data(it)
            else:
                if it.scope == 'INTERNAL' and not it.used:
                    warn('%s: the procedure %s is never called: left out' % (m.src, it.name))
                    continue
                s.proc(it)
        return '\n'.join(s.out) + '\n'


def isexit(st):
    return st[0] == 'if' and not st[3] and len(st[2]) == 1 and st[2][0] == ('exit', None)


def simple1(st):
    """one line of C (no dangling else)"""
    return st[0] in ('asg', 'call', 'exit', 'repeat', 'retval', 'return')


def ends(st):
    k = st[0]
    if k in ('exit', 'repeat', 'return', 'retval'):
        return True
    if k == 'if':
        return bool(st[3]) and bool(st[2]) and ends(st[2][-1]) and ends(st[3][-1])
    if k == 'case':
        return bool(st[3]) and ends(st[3][-1]) and all(b and ends(b[-1]) for v, b in st[2])
    if k == 'do':
        return not hasexit(st[2], st[1])
    return False


def hasexit(b, lab=None):
    """an EXIT that leaves the loop around b"""
    return has(b, 'exit', lab)


def has(b, kind, lab, onlylab=False, depth=0):
    for st in b:
        k = st[0]
        if k == kind:
            if (st[1] is None and depth == 0 and not onlylab) or (lab and st[1] == lab and (depth > 0 or not onlylab)):
                return True
        elif k == 'if':
            if has(st[2], kind, lab, onlylab, depth) or st[3] and has(st[3], kind, lab, onlylab, depth):
                return True
        elif k == 'case':
            if any(has(q, kind, lab, onlylab, depth) for v, q in st[2]) or st[3] and has(st[3], kind, lab, onlylab, depth):
                return True
        elif k == 'do':
            if has(st[2], kind, lab, onlylab, depth + 1):
                return True
    return False


def smallcase(st):
    n = sum(len(v) for v, b in st[2])
    ex = any(hasexit(b) for v, b in st[2]) or (st[3] and hasexit(st[3]))
    call = uses(st[1], None, 'callx')
    return (ex and n <= 4 or len(st[2]) == 1 and n <= 2) and not call


def needlabel(b, lab, depth=0, sw=False):
    """an EXIT of this loop from inside a switch or an inner loop"""
    for st in b:
        k = st[0]
        if k == 'exit':
            if depth == 0 and sw and (st[1] is None or st[1] == lab) or depth > 0 and lab and st[1] == lab:
                return True
        elif k == 'if':
            if needlabel(st[2], lab, depth, sw) or st[3] and needlabel(st[3], lab, depth, sw):
                return True
        elif k == 'case':
            w = sw or not smallcase(st)
            if any(needlabel(q, lab, depth, w) for v, q in st[2]) or st[3] and needlabel(st[3], lab, depth, w):
                return True
        elif k == 'do':
            if needlabel(st[2], lab, depth + 1, False):
                return True
    return False


def uses(e, v, kind=None):
    if isinstance(e, (list, tuple)):
        if kind and e and e[0] == kind:
            return True
        return any(uses(q, v, kind) for q in e)
    return v is not None and e is v


def tail(b, r):
    """b with the last assignments to r as returns, or None when a path does not end so"""
    if not b:
        return None
    b = list(b)
    st = b[-1]
    if st == ('return',) and len(b) > 1:
        b.pop()
        st = b[-1]
    if st[0] == 'asg' and st[1] == ':=' and st[2] == [('var', r)]:
        b[-1] = ('retval', st[3])
    elif st[0] == 'if' and st[3]:
        x, y = tail(st[2], r), tail(st[3], r)
        if x is None or y is None:
            return None
        b[-1] = ('if', st[1], x, y)
    elif st[0] == 'case' and st[3]:
        l = [(v, tail(q, r)) for v, q in st[2]]
        y = tail(st[3], r)
        if y is None or any(q is None for v, q in l):
            return None
        b[-1] = ('case', st[1], l, y)
    else:
        return None
    for n in range(len(b) - 1):
        b[n] = inner(b[n], r)
    return b


def inner(st, r):
    """r := e RETURN inside"""
    def f(b):
        if b is None:
            return None
        o = []
        for q in b:
            if q == ('return',) and o and o[-1][0] == 'asg' and o[-1][1] == ':=' and o[-1][2] == [('var', r)]:
                o[-1] = ('retval', o[-1][3])
            else:
                o.append(inner(q, r))
        return o
    k = st[0]
    if k == 'if':
        return ('if', st[1], f(st[2]), f(st[3]))
    if k == 'case':
        return ('case', st[1], [(v, f(q)) for v, q in st[2]], f(st[3]))
    if k == 'do':
        return ('do', st[1], f(st[2]))
    return st


def inrange(v, t):
    if v is None:
        return True
    if isinstance(t, tuple) or t not in BASIC:
        return True
    n = BASIC[t]
    if t in SIGNED:
        return -(1 << n - 1) <= v < 1 << n - 1
    return 0 <= v < 1 << n


def cchar(b):
    if b == 39:
        return "'\\''"
    if b == 92:
        return "'\\\\'"
    if 32 <= b < 127:
        return "'%c'" % b
    return '0x%02X' % b


def cstr(b):
    o = ''
    for i, c in enumerate(b):
        if c in (34, 92):
            o += '\\' + chr(c)
        elif 32 <= c < 127:
            o += chr(c)
        else:
            o += {13: '\\r', 10: '\\n', 9: '\\t'}.get(c, '\\%03o' % c)
    return '"%s"' % o


def comment(t, ind, block=False):
    import textwrap
    pre = '\t' * ind
    if not block and len(t) + 8 * ind + 6 <= 116:
        return [pre + '/* %s */' % t]
    if block:
        return ['/*'] + [' * ' + q for q in textwrap.wrap(t, 112)] + [' */']
    l = textwrap.wrap(t, 110 - 8 * ind)
    return [pre + '/* ' + l[0]] + [pre + '   ' + q for q in l[1:-1]] + [pre + '   ' + l[-1] + ' */']


def main():
    cfg = {}
    exec(open(sys.argv[1]).read(), cfg)
    out = sys.argv[2]
    p = Prog()
    p.recs = {}
    p.used = set()
    p.src = os.path.join(WEGA, cfg['SRC'])
    p.header = cfg['HEADER']
    p.rename = cfg.get('RENAME', {})
    p.locren = cfg.get('LOCREN', {})
    p.localren = cfg.get('LOCALREN', {})
    p.fieldren = cfg.get('FIELDREN', {})
    p.nil = cfg.get('NILOBJ', False)
    p.hand = set()
    mods = [Parser(p, f, c) for f, c in cfg['MODULES']]
    p.mods = mods
    # arrays the original has in pieces (the initial values of one variable are limited)
    for m in mods:
        for (src, base), more in cfg.get('MERGE', {}).items():
            if src != m.src:
                continue
            v = m.names[base][1]
            for n in more:
                w = m.names[n][1]
                m.items.remove(w)
                if v.init[0] == 'str':
                    v.init = ('str', v.init[1] + w.init[1])
                else:
                    v.init = v.init + w.init
                    v.typ = ('arr', v.typ[1] + w.typ[1], v.typ[2])
    p.pure = purity(p)
    os.makedirs(out, exist_ok=True)
    # two things of one name
    glob = {}
    for m in mods:
        for it in m.items:
            if it.scope == 'GLOBAL':
                if it.name in glob and m.cfile and glob[it.name].cfile and (m.src, it.name) not in p.localren:
                    warn('%s is global in %s and %s' % (it.name, glob[it.name].src, m.src))
                glob[it.name] = m
    for m in mods:
        for it in m.items:
            if it.scope == 'INTERNAL' and it.name in glob and it.name != 'sccsid' and it.used and \
                    (m.src, it.name) not in p.localren:
                warn('%s: INTERNAL %s is global in %s' % (m.src, it.name, glob[it.name].src))
    hdr = ['/* %s: the shared declarations */' % p.header, '']
    hdr.append('/* constants */')
    for n, (v, txt, com) in sorted(p.consts.items(), key=lambda q: (q[0][0], q[1][0])):
        hdr.append('#define %s %s%s' % (p.rename.get(n, n), '0x%02X' % v if v > 9 else v, ' /* %s */' % com if com else ''))
    hdr.append('')
    g = Gen(p, mods[0])
    g.pr = None
    done = set()
    for n, t in p.types.items():
        if isinstance(t, tuple) and t[0] == 'rec':
            hdr.append('typedef struct %s %s;' % (n, n))
    for n, t in p.types.items():
        if isinstance(t, tuple) and t[0] == 'rec':
            hdr.append('struct %s {' % n)
            for f, ft in p.recs[n]:
                hdr.append('\t%s;' % g.cdecl(p.fieldren.get(f, f), ft))
            hdr.append('};')
    for m in mods:
        g = Gen(p, m)
        g.pr = None
        l = []
        for it in m.items:
            if it.scope != 'GLOBAL':
                continue
            if it.name not in p.used:
                warn('%s: GLOBAL %s has no user outside' % (m.src, it.name))
            if isinstance(it, Var):
                t = it.typ
                if t[0] == 'arr' and t[1] is None:
                    t = ('arr', len(it.init[1]) + 1 if it.init[0] == 'str' else len(it.init), t[2])
                l.append('extern %s;%s' % (g.cdecl(g.name(it.name, it), t), ' /* %s */' % it.comment if it.comment else ''))
            else:
                l.append(g.proto(it) + ';')
        if l:
            hdr += ['', '/* %s */' % (m.cfile or m.src + ' (by hand)')] + l
    open(os.path.join(out, 'GEN_' + p.header), 'w').write('\n'.join(hdr) + '\n')
    for m in mods:
        if m.cfile:
            open(os.path.join(out, m.cfile), 'w').write(Gen(p, m).module())


main()
