"""The generated PLZ/SYS modules of the corpora of plzsys and plzcg (compare/plzsys/corpus.py, compare/plzcg/corpus.py):
plzgen.modules() gives (name, text) of modules plzsys accepts, plzgen.errors() (name, text) of modules with errors or
warnings. Nothing is random: the same modules every time. The groups:
  expr_TYPE_OP   every operator of every type with every pair of operand forms (FORMS: global, external, local,
                 parameter, over a pointer, array element, record field, constants)
  un_TYPE        unary operators, nested expressions, several levels of parentheses
  conv_TYPE      a value of the type converted to every other one, from every operand form
  rel_TYPE       the relations with every pair of operand forms; cond: ANDIF, ORIF, parentheses
  asg_TYPE       :=, +=, -= to every form of a variable
  ptr            pointers: ^, #, INC, DEC, NIL, records over pointers, pointers to pointers
  call_          parameters and results by type and number, structures, nested calls, recursion, several results
  struct_        structures of every small size: copied, compared, passed
  ctl_           IF, CASE (by type and number of values), DO, EXIT, REPEAT, labels, RETURN
  jump_          loops and IF parts whose jumps lie around the range of JR
  data_          initial values
  const_         constant expressions
  muldiv         multiplication and division by constants
  frame_         locals and their place in the frame
  limit_         the limits of both programs"""
import os
import re
import shutil

TYPES = [('b', 'BYTE'), ('s', 'SHORT_INTEGER'), ('w', 'WORD'), ('i', 'INTEGER'), ('l', 'LONG'), ('j', 'LONG_INTEGER')]
BINOPS = [('add', '+'), ('sub', '-'), ('mul', '*'), ('div', '/'), ('mod', 'MOD'), ('and', 'AND'), ('or', 'OR'), ('xor', 'XOR')]
RELS = ['=', '<>', '<', '>', '<=', '>=']


def decls(t):
    """the types and variables of the operand forms of the type t"""
    return ('TYPE\n  PT ^%(t)s\n  AT ARRAY [10 %(t)s]\n  RT RECORD [f0 BYTE f1 %(t)s f2 WORD f3 AT]\n  PR ^RT\n  PA ^AT\n'
            'EXTERNAL\n  ev ew %(t)s\n  ea AT\n  er RT\n  ep PT\n  ef PROCEDURE RETURNS (%(t)s)\n  eg PROCEDURE (%(t)s) RETURNS (%(t)s)\n'
            'GLOBAL\n  gv gw %(t)s\n  ga AT\n  gr RT\n  gp PT\nINTERNAL\n  iv %(t)s\n  k WORD\n  kb BYTE\n  ki INTEGER\n' % {'t': t})


HEAD = 'PROCEDURE (pv %s, pp PT, pr PR, n WORD) RETURNS (r %s)\n  LOCAL\n    lv lw %s\n    la AT\n    lr RT\n    lp PT\n    c BYTE\n  ENTRY\n'
# the operand forms: variables (also left sides), values
LV = ['gv', 'ev', 'iv', 'lv', 'pv', 'r', 'pp^', 'gp^', 'lp^', 'pr^.f1', 'ga[0]', 'ga[3]', 'ea[2]', 'la[4]', 'ga[k]', 'ga[n]',
      'la[n]', 'ea[kb]', 'gr.f1', 'er.f1', 'lr.f1', 'lr.f3[2]', 'pr^.f3[n]']
RV = ['1', '0', '100', 'ef', 'eg(gv)', 'gv + 1', 'SIZEOF WORD']
PAIR = ['gv', 'ew', 'lv', 'pv', 'pp^', 'ga[2]', 'la[n]', 'gr.f1', 'pr^.f1', '1', '5', 'ef']


def module(name, t, bodies, head=HEAD, pre=None):
    """a module with a procedure for each list of statements"""
    s = '%s MODULE\n%sGLOBAL\n' % (name, decls(t) if pre is None else pre)
    h = head % ((t,) * head.count('%s'))
    for k, b in enumerate(bodies):
        s += '  p%d %s%s\n  END p%d\n' % (k, h, '\n'.join('    ' + x for x in b), k)
    return s + 'END %s\n' % name


def chunks(l, n):
    return [l[k:k + n] for k in range(0, len(l), n)]


def exprs():
    for a, t in TYPES:
        for on, op in BINOPS:
            l = ['r := %s %s %s' % (x, op, y) for x in PAIR for y in PAIR if not (x in '15' and y in '15')]
            l += ['gv := (%s %s %s) %s %s' % (x, op, y, op, x) for x in PAIR[:4] for y in PAIR[4:8]]
            l += ['lv := %s %s (%s %s %s)' % (x, op, y, op, x) for x in PAIR[:4] for y in PAIR[4:8]]
            yield 'expr_%s_%s' % (a, on), module('e', t, chunks(l, 12))


def unary():
    for a, t in TYPES:
        l = ['r := %s%s' % (u, x) for u in ('-', 'NOT ', 'ABS ', '-(-', 'NOT NOT ') for x in LV[:20] + ['ef']]
        l = [x + ')' if '-(-' in x else x for x in l if not ('ABS' in x and a in 'bwl')]
        l += ['r := %s' % e for e in (
            '-(gv + lv)', 'NOT (gv AND 15) OR lv', '(gv + lv) * (pv - ew)', '((gv + lv) * (pv - ew)) / (ev + 1)', 'gv * lv + pv * ew',
            'gv - (lv - (pv - (ew - 1)))', 'ga[n] + ga[k] * la[n]', 'ef + ef', 'ef * ef - ef', 'eg(gv + 1) + eg(lv)', 'gv + lv + pv + ew + iv + r',
            'eg(eg(eg(gv)))', '(gv AND 1) + (lv OR 2) XOR pv', 'gv + (lv + (pv + (ew + (iv + (gv + (lv + pv))))))', 'pp^ + gp^ + lp^ + pr^.f1')]
        yield 'un_%s' % a, module('u', t, chunks(l, 12))


def convs():
    forms = ['gv', 'ev', 'lv', 'pv', 'pp^', 'ga[3]', 'la[n]', 'gr.f1', 'pr^.f1', 'ef', 'eg(gv)', '(gv + lv)', '(gv * 3)', '1', '200', '(-1)']
    for a, t in TYPES:
        pre = decls(t) + ''.join('  x%s %s\n' % x for x in TYPES)
        l = []
        for b, u in TYPES:
            l += ['x%s := %s %s' % (b, u, f) for f in forms]
            l += ['x%s := %s gv + %s lv' % (b, u, u), 'x%s := %s (%s pv)' % (b, u, u)]
        for b, u in TYPES:
            for c, v in TYPES:
                l += ['x%s := %s (%s gv)' % (c, v, u)]
        yield 'conv_%s' % a, module('c', t, chunks(l, 12), pre=pre)


def rels():
    for a, t in TYPES:
        l = []
        for r in RELS:
            l += ['IF %s %s %s THEN c := %d FI' % (x, r, y, k) for k, (x, y) in
                  enumerate((x, y) for x in ('gv', 'lv', 'pp^', 'ga[n]', 'ef', '0', '7') for y in ('ew', 'pv', 'la[2]', 'gr.f1', '0', '7', 'eg(gv)')
                            if not (x in '07' and y in '07'))]
        yield 'rel_%s' % a, module('r', t, chunks(l, 12))
    conds = ['gv = 1 ANDIF lv = 2', 'gv = 1 ORIF lv = 2', 'gv < lv ANDIF lv < pv ANDIF pv < ew', 'gv < lv ORIF lv < pv ORIF pv < ew',
             'gv = 1 ANDIF lv = 2 ORIF pv = 3', 'gv = 1 ORIF lv = 2 ANDIF pv = 3', '(gv = 1 ORIF lv = 2) ANDIF pv = 3',
             '(gv = 1 ORIF lv = 2) ANDIF (pv = 3 ORIF ew = 4)', 'gv = 1 ANDIF (lv = 2 ORIF (pv = 3 ANDIF (ew = 4 ORIF iv = 5)))',
             'ef = 1 ANDIF ef = 2', 'gv + 1 = lv * 2 ORIF pp^ <> ga[n]']
    l = ['IF %s THEN c := 1 FI' % c for c in conds] + ['IF %s THEN c := 1 ELSE c := 2 FI' % c for c in conds]
    l += ['DO IF %s THEN EXIT FI gv += 1 OD' % c for c in conds] + ['DO IF %s THEN gv += 1 ELSE EXIT FI OD' % c for c in conds]
    yield 'cond', module('c', 'INTEGER', chunks(l, 8))


def assigns():
    for a, t in TYPES:
        l = ['%s := %s' % (x, y) for x in LV for y in ('gv', 'lv', 'pp^', 'la[n]') + tuple(RV)]
        yield 'asg_%s' % a, module('a', t, chunks(l, 14))
        l = ['%s %s %s' % (x, o, y) for o in ('+=', '-=') for x in LV for y in ('1', '2', '16', '17', '0', 'gv', 'lv', 'pp^', 'ef', 'gv + lv')]
        yield 'asgop_%s' % a, module('a', t, chunks(l, 14))


def pointers():
    pre = ('TYPE\n  PR ^R\n  R RECORD [a BYTE b WORD c LONG n PR v ARRAY [4 WORD]]\n  PB ^BYTE\n  PW ^WORD\n  PL ^LONG\n  PPR ^PR\n'
           '  A ARRAY [5 R]\n  PA ^A\nEXTERNAL\n  er R\n  ea A\n  xf PROCEDURE (PR) RETURNS (PR)\nGLOBAL\n  g R\n  ga A\n  gp PR\n  pb PB\n'
           '  pw PW\n  pl PL\n  pp PPR\n  pa PA\n  w WORD\n  i INTEGER\n  b BYTE\n  l LONG\n  bb ARRAY [20 BYTE]\n')
    l = ('gp := #g|gp := #er|gp := #ga[0]|gp := #ga[2]|gp := #ga[w]|gp := #lr|gp := NIL|gp := gp^.n|gp := gp^.n^.n|gp := INC gp|gp := DEC gp|'
         'gp := INC INC gp|gp := xf(gp)|gp := xf(#lr)|gp := xf(INC gp)|gp := pp^|gp := #pp^^|gp := #pa^[1]|gp := #pa^[w]|gp := PR pb|'
         'gp := PR w|gp := PR WORD pb|w := WORD gp|w := WORD #g|w := WORD #lr|w := WORD INC gp|pb := #g.a|pb := #gp^.a|pb := #bb[w]|pb := #bb[3]|'
         'pb := INC pb|pb := DEC DEC DEC pb|pb := PB (WORD pb + 20)|pb := PB #w|pw := #gp^.v[2]|pw := #gp^.v[w]|pw := #g.b|pw := PW #l|'
         'pl := #g.c|pl := #gp^.n^.c|pl^ := 1|pw^ := w|pb^ := b|pw^ += 1|pw^ -= w|pb^ := pb^ + 1|gp^.a := 1|gp^.b := gp^.b + 1|gp^.c += 1|'
         'gp^.n := gp|gp^.n^.b := 5|gp^.v[0] := 1|gp^.v[w] := w|ga[w].b := ga[i].b|ga[w].v[i] := 3|pa^[w].v[2] := pa^[1].v[w]|pp^^.b := 7|'
         'g := gp^|gp^ := g|ga[1] := ga[2]|ga[w] := gp^|lr := g|g := lr|er := ea[w]|IF gp = NIL THEN w := 1 FI|IF gp <> NIL THEN w := 1 FI|'
         'IF gp = #g THEN w := 1 FI|IF gp < q THEN w := 1 FI|IF pb >= #bb[19] THEN w := 1 FI|IF gp^.n = gp THEN w := 1 FI|'
         'DO IF pb^ = 0 THEN EXIT FI pb := INC pb OD|w := WORD pb - WORD #bb[0]|b := bb[pb^]|b := bb[bb[b]]|q := #lr|q^.b := 1|'
         'w := SIZEOF R|w := SIZEOF g.v|w := SIZEOF PR').split('|')
    h = 'PROCEDURE (q PR) RETURNS (r PR)\n  LOCAL\n    lr R\n  ENTRY\n'
    yield 'ptr', module('p', '', chunks(l, 8), head=h, pre=pre)


def calls():
    ab = dict(TYPES)
    for a, t in TYPES:          # n parameters of one type, the values in several forms
        ex = ''.join('  f%d PROCEDURE (%s)\n' % (n, ' '.join([t] * n)) for n in range(1, 11))
        l = ['f%d(%s)' % (n, ', '.join(v[k % len(v)] for k in range(n))) for n in range(1, 11)
             for v in (['1'], ['gv'], ['lv', 'gv'], ['pv', '2', 'gv + 1'], ['pp^', 'ga[k]', '(-gv)'], ['ef', 'gv'], ['eg(gv)', 'ef', 'lv + gv'])
             if n < 7 or len(v) < 3 and 'ef' not in v]
        yield 'call_n_%s' % a, module('n', t, chunks(l, 10), pre=decls(t) + 'EXTERNAL\n' + ex)
        s = 'd MODULE\nGLOBAL\n'
        for n in range(1, 11):
            ps = ' '.join('a%d' % k for k in range(n))
            s += '  d%d PROCEDURE (%s %s) RETURNS (r %s)\n  LOCAL\n    x %s\n  ENTRY\n    x := a%d\n    r := %s\n  END d%d\n' % (
                n, ps, t, t, t, n - 1, ' + '.join('a%d' % k for k in range(n)), n)
        yield 'call_d_%s' % a, s + 'END d\n'
    mixes = ['bw', 'wb', 'bl', 'lb', 'wl', 'lw', 'bbl', 'blb', 'lbb', 'wlw', 'lwl', 'bwl', 'lwb', 'bbbbl', 'lblb', 'wwl', 'wwwwl', 'lllw', 'bbbbbbbb',
             'wbwbwbwb', 'lll', 'llll', 'bwlbwl', 'sij', 'jis', 'blwblw', 'wwwwwwww', 'bllb', 'wbl', 'lbwlb']
    ex = ''.join('  m%d PROCEDURE (%s)\n' % (k, ' '.join(ab[c] for c in m)) for k, m in enumerate(mixes))
    gl = ''.join('  g%s h%s %s\n' % (a, a, t) for a, t in TYPES)
    l = []
    for k, m in enumerate(mixes):
        l += ['m%d(%s)' % (k, ', '.join('g' + c for c in m)), 'm%d(%s)' % (k, ', '.join(str(j + 1) for j in range(len(m)))),
              'm%d(%s)' % (k, ', '.join(('g%s + h%s' if j & 1 else 'h%s') % ((c,) * (2 if j & 1 else 1)) for j, c in enumerate(m)))]
    s = 'm MODULE\nEXTERNAL\n' + ex + 'GLOBAL\n' + gl
    for k, c in enumerate(chunks(l, 10)):
        s += '  p%d PROCEDURE\n  ENTRY\n%s\n  END p%d\n' % (k, '\n'.join('    ' + x for x in c), k)
    for k, m in enumerate(mixes):
        s += '  d%d PROCEDURE (%s)\n  ENTRY\n%s\n  END d%d\n' % (
            k, ', '.join('a%d %s' % (j, ab[c]) for j, c in enumerate(m)), '\n'.join('    g%s := a%d' % (c, j) for j, c in enumerate(m)), k)
    yield 'call_mix', s + 'END m\n'
    # several results
    res = ['w', 'b', 'l', 'ww', 'bb', 'wb', 'bw', 'wl', 'lw', 'll', 'www', 'bwl', 'bbbb', 'wwww', 'lll', 'bwbwbw', 'wwwwww', 'wwwwwwww', 'lwlw']
    s = 'm MODULE\nEXTERNAL\n' + ''.join('  x%d PROCEDURE (WORD) RETURNS (%s)\n' % (k, ' '.join(ab[c] for c in m)) for k, m in enumerate(res))
    s += 'GLOBAL\n' + gl + ''.join('  t%s ARRAY [9 %s]\n' % x for x in TYPES) + '  i WORD\n'
    for k, m in enumerate(res):
        s += '  d%d PROCEDURE (n WORD) RETURNS (%s)\n  ENTRY\n%s\n  END d%d\n' % (
            k, ', '.join('r%d %s' % (j, ab[c]) for j, c in enumerate(m)), '\n'.join('    r%d := g%s' % (j, c) for j, c in enumerate(m)), k)
    for k, m in enumerate(res):
        s += '  u%d PROCEDURE\n  LOCAL\n%s  ENTRY\n' % (k, ''.join('    v%d %s\n' % (j, ab[c]) for j, c in enumerate(m)))
        for f in ('v%(j)d', 't%(c)s[%(j)d]', 't%(c)s[i]'):
            s += '    %s := x%d(%d)\n' % (', '.join(f % {'c': c, 'j': j} for j, c in enumerate(m)), k, k)
        s += '    %s := d%d(i)\n  END u%d\n' % (', '.join('v%d' % j for j in range(len(m))), k, k)
    yield 'call_res', s + 'END m\n'
    yield 'call_rec', ('m MODULE\nINTERNAL\n  depth WORD\nGLOBAL\n  fib PROCEDURE (n WORD) RETURNS (r WORD)\n  ENTRY\n    IF n < 2 THEN r := n '
                       'ELSE r := fib(n - 1) + fib(n - 2) FI\n  END fib\n  ack PROCEDURE (m n WORD) RETURNS (r WORD)\n  ENTRY\n    IF m = 0 THEN r := n + 1 '
                       'RETURN FI\n    IF n = 0 THEN r := ack(m - 1, 1) ELSE r := ack(m - 1, ack(m, n - 1)) FI\n  END ack\n'
                       '  none PROCEDURE\n  ENTRY\n  END none\n  noentry PROCEDURE\n  END noentry\n  ret PROCEDURE\n  ENTRY\n    none\n    RETURN\n'
                       '    noentry\n  END ret\nEND m\n')


def structs():
    sizes = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 16, 17, 100, 1000]
    pre = 'TYPE\n' + ''.join('  A%d ARRAY [%d BYTE]\n  P%d ^A%d\n' % (n, n, n, n) for n in sizes)
    pre += 'EXTERNAL\n' + ''.join('  f%d PROCEDURE (A%d)\n  g%d PROCEDURE (WORD A%d WORD)\n  h%d PROCEDURE RETURNS (A%d)\n  e%d A%d\n' % ((n,) * 8) for n in sizes)
    pre += 'GLOBAL\n' + ''.join('  x%d y%d A%d\n  p%d P%d\n  t%d ARRAY [3 A%d]\n' % ((n,) * 7) for n in sizes) + '  w WORD\n'
    s = 's MODULE\n' + pre
    for n in sizes:
        l = ['x%d := y%d', 'x%d := l%d', 'l%d := p%d^', 'p%d^ := e%d', 't%d[w] := x%d', 'x%d := t%d[2]', 'x%d := h%d', 'f%d(x%d)', 'f%d(l%d)', 'f%d(p%d^)',
             'f%d(h%d)', 'g%d(1, x%d, w)', 'g%d(w, t%d[w], 2)', 'IF x%d = y%d THEN w := 1 FI', 'IF x%d <> l%d THEN w := 1 FI', 'IF p%d^ = e%d THEN w := 1 FI',
             'r := x%d']
        s += '  c%d PROCEDURE (a A%d) RETURNS (r A%d)\n  LOCAL\n    l%d A%d\n  ENTRY\n' % ((n,) * 5)
        s += ''.join('    %s\n' % (x % ((n,) * x.count('%d'))) for x in l) + '    l%d := a\n  END c%d\n' % (n, n)
    yield 'struct_size', s + 'END s\n'
    yield 'struct_rec', ('s MODULE\nTYPE\n  P RECORD [x y INTEGER]\n  S RECORD [from to2 P c BYTE]\n  T RECORD [a BYTE b WORD c BYTE d LONG e BYTE f ARRAY [3 BYTE] g WORD]\n'
                         '  U RECORD [s ARRAY [4 S] t T]\nGLOBAL\n  s1 s2 S\n  t T\n  u ARRAY [3 U]\n  w WORD\n'
                         '  f PROCEDURE (s S, t T) RETURNS (r P)\n  ENTRY\n    s1 := s\n    s1.from := s.to2\n    s1.from.x := s.from.y\n    r := s.from\n    r.x := t.d AND 1 + INTEGER t.b\n'
                         '  END f\n  g PROCEDURE\n  LOCAL\n    p P\n    v U\n  ENTRY\n    p := f(s1, t)\n    s1 := s2\n    s2.to2 := p\n    t.a := 1\n    t.b := 2\n    t.c := t.a\n    t.d := 3\n    t.e := t.f[w]\n'
                         '    t.g := SIZEOF T\n    u[w].s[2].from.y := p.x\n    v := u[1]\n    u[w].t := v.t\n    v.s[w].c := u[0].s[1].c\n    v.t.f[2] := 9\n  END g\nEND s\n').replace(
                             'from', 'fr').replace('t.d AND 1 + INTEGER t.b', 'INTEGER t.b')


def control():
    for a, t in TYPES:
        big = {'b': 250, 's': 100, 'w': 60000, 'i': 30000, 'l': 60000, 'j': 30000}[a]
        l = []
        for n in (1, 2, 3, 5, 9, 14, 15, 16, 17, 30):
            vals = [(k * 7) % 97 for k in range(n)]
            l.append(['IF gv'] + ['CASE %d THEN c := %d' % (v, k) for k, v in enumerate(vals)] + ['ELSE c := 255', 'FI'])
            l.append(['IF lv + 1', 'CASE %s THEN c := 1' % ' '.join(map(str, vals)), 'CASE %d %d THEN c := 2' % (big, big - 1), 'FI'])
        l.append(['IF gv', 'CASE 1 THEN', 'CASE 2 THEN c := 1', 'CASE 3 THEN', 'ELSE', 'FI', 'c := 3'])
        l.append(['IF ef', 'CASE 1 THEN IF lv', 'CASE 1 THEN c := 1', 'CASE 2 THEN c := 2', 'FI', 'CASE 2 THEN IF lv', 'CASE 3 THEN c := 3', 'FI', 'FI'])
        if a in 'sij':
            l.append(['IF gv', 'CASE (-1) (-2) (-100) THEN c := 1', 'CASE 0 THEN c := 2', 'FI'])
        yield 'ctl_case_%s' % a, module('c', t, l)
    l = [['IF pv = 1 THEN gv := 1 ELSE IF pv = 2 THEN gv := 2 ELSE IF pv = 3 THEN gv := 3 ELSE gv := 4 FI FI FI'],
         ['IF pv = 1 THEN FI', 'IF pv = 1 THEN ELSE FI', 'IF pv = 1 THEN ELSE gv := 1 FI', 'IF pv = 1 THEN gv := 1 ELSE FI'],
         ['DO OD'], ['DO EXIT OD'], ['DO gv += 1 IF gv > 10 THEN EXIT FI OD'], ['DO gv += 1 IF gv > 10 THEN EXIT ELSE REPEAT FI OD'],
         ['a: DO b: DO c1: DO', 'IF gv = 1 THEN EXIT FROM a FI', 'IF gv = 2 THEN EXIT FROM b FI', 'IF gv = 3 THEN REPEAT FROM a FI', 'IF gv = 4 THEN REPEAT FROM b FI',
          'IF gv = 5 THEN EXIT FI', 'IF gv = 6 THEN REPEAT FI', 'gv += 1', 'OD', 'lv += 1', 'OD', 'pv += 1', 'OD'],
         ['DO IF gv', 'CASE 1 THEN EXIT', 'CASE 2 THEN REPEAT', 'CASE 3 THEN RETURN', 'ELSE gv := 0', 'FI', 'gv += 1', 'OD', 'gv := 5'],
         ['IF pv = 0 THEN RETURN FI', 'gv := 1', 'IF gv = 0 THEN r := 1 RETURN ELSE r := 2 RETURN FI', 'r := 3'],
         ['DO', 'IF gv = 1 ANDIF (lv = 2 ORIF pv = 3) THEN EXIT FI', 'DO IF gv = 4 THEN EXIT FI OD', 'OD']]
    for n in (5, 12):       # nested
        l.append(['IF gv = %d THEN' % k for k in range(n)] + ['lv := 1'] + ['FI'] * n)
        l.append(['DO'] * n + ['IF gv = 1 THEN EXIT FI'] + ['EXIT OD'] * n)
    yield 'ctl_loops', module('l', 'INTEGER', l)


def jumps():
    """a loop and an IF over n statements of 6 bytes (Z8002): around the range of JR (256 bytes)"""
    l = []
    for n in (1, 18, 19, 20, 21, 22, 23, 24, 25, 40, 41, 42, 43, 44, 45):
        f = ['gv := %d' % (1000 + k) for k in range(n)]
        l.append(['IF pv = 1 THEN'] + f + ['FI'])
        l.append(['DO'] + f + ['IF pv = 2 THEN EXIT FI', 'OD'])
        l.append(['IF pv = 1 THEN'] + f + ['ELSE'] + f + ['FI'])
    yield 'jump_near', module('j', 'WORD', l[:24])
    yield 'jump_far', module('j', 'WORD', l[24:])


def datas():
    s = 'd MODULE\nCONSTANT\n  K := 3\n  MASK := %FF\nTYPE\n  R RECORD [a BYTE b WORD c LONG]\n  PB ^BYTE\n  PR ^R\n  N ARRAY [2 ARRAY [3 BYTE]]\nEXTERNAL\n  ex WORD\n  er R\n  ea ARRAY [5 R]\n'
    s += '  ef PROCEDURE\n'
    for cl in ('GLOBAL', 'INTERNAL'):
        p = cl[0].lower()
        s += cl + '\n'
        for a, t in TYPES:
            s += ('  %(p)s%(a)s0 %(t)s\n  %(p)s%(a)s1 %(t)s := 1\n  %(p)s%(a)s2 %(t)s := K * 2 + 1\n  %(p)s%(a)s3 %(p)s%(a)s4 %(p)s%(a)s5 %(t)s := [1 2 3]\n  %(p)s%(a)s6 %(p)s%(a)s7 %(t)s := [5]\n'
                  '  %(p)s%(a)s8 %(p)s%(a)s9 %(t)s := [? 7]\n  %(p)sa%(a)s ARRAY [5 %(t)s] := [1 2 3 4 5]\n  %(p)sb%(a)s ARRAY [5 %(t)s] := [1 2]\n  %(p)sc%(a)s ARRAY [50 %(t)s] := [1 2 ...]\n'
                  '  %(p)sd%(a)s ARRAY [* %(t)s] := [9 8 7]\n  %(p)se%(a)s ARRAY [2 3 %(t)s] := [1 2 3 4 5 6]\n  %(p)sf%(a)s ARRAY [2 ARRAY [3 %(t)s]] := [[1 2 3] [4 5 6]]\n'
                  '  %(p)sg%(a)s ARRAY [3 ARRAY [3 %(t)s]] := [[1 ...] [2 ? 3] ...]\n  %(p)sh%(a)s ARRAY [3 %(t)s] := [0 ...]\n' % {'p': p, 'a': a, 't': t})
        s += ("  %(p)st1 ARRAY [* BYTE] := 'text'\n  %(p)st2 ARRAY [* BYTE] := 'a' 'bc' 'def%%R%%L%%T%%P%%Q%%%%%%00%%fF'\n  %(p)sr1 R := [1 2 3]\n  %(p)sr2 R := [1]\n"
              '  %(p)sr3 ARRAY [3 R] := [[1 2 3] [4 5 6]]\n  %(p)sr4 ARRAY [4 R] := [[1 2 3] ...]\n  %(p)sr5 %(p)sr6 R := [[1 2 3] [4 5 6]]\n  %(p)sn1 %(p)sn2 N := [[[1 2 3] [4 5 6]] [[7 8 9] []]]\n'
              "  %(p)sp1 PB := NIL\n  %(p)sp2 PB := #'string'\n  %(p)sp3 PR := #er\n  %(p)sp4 PR := #%(p)sr1\n  %(p)sp5 PR := #ea[2]\n  %(p)sp6 PR := INC #ea[2]\n  %(p)sp7 ARRAY [3 PR] := [#er NIL #%(p)sr3[1]]\n"
              "  %(p)sp8 PB := #%(p)st1[2]\n  %(p)sp9 PB := PB #%(p)sr1\n  %(p)sq1 PB := #%(p)sr1.a\n  %(p)sq2 ARRAY [3 PB] := [#'one' #'two' #'three']\n  %(p)sx ARRAY [4 WORD] := [%%FFFF (-1) MASK 'AB']\n"
              % {'p': p})
    yield 'data_init', s + 'END d\n'
    s = 'd MODULE\nGLOBAL\n'
    for n in (1, 2, 3, 127, 128, 129, 254, 255, 256, 257, 300, 1000):
        s += '  z%d ARRAY [%d BYTE]\n  v%d BYTE := 1\n' % ((n,) * 3)
        if n > 1:
            s += '  y%d ARRAY [%d BYTE] := [7 ...]\n  x%d ARRAY [%d WORD] := [258 ...]\n' % ((n,) * 4)
    for n in (1, 2, 60, 126, 127):
        s += "  s%d ARRAY [* BYTE] := '%s'\n" % (n, ('abcdefghij' * 13)[:n])
    s += '  l%d ARRAY [* BYTE] := [%s]\n' % (200, ' '.join(str(k) for k in range(200)))
    s += '  m%d ARRAY [* WORD] := [%s]\n' % (100, ' '.join(str(k * 300) for k in range(100)))
    yield 'data_runs', s + 'END d\n'


def consts():
    vals = ['0', '1', '2', '7', '255', '256', '%7FFF', '%8000', '%FFFF']
    for on, op in BINOPS:
        l = ['%s %s %s' % (a, op, b) for a in vals for b in vals if not (op in ('/', 'MOD') and b == '0')]
        s = 'k MODULE\nCONSTANT\n' + ''.join('  C%d := %s\n' % (k, x) for k, x in enumerate(l)) + 'GLOBAL\n  w WORD\n  i INTEGER\n  l LONG\n'
        s += ''.join('  x%d WORD := C%d\n' % (k, k) for k in range(len(l)))
        for k, c in enumerate(chunks(list(enumerate(l)), 12)):
            s += '  p%d PROCEDURE\n  ENTRY\n' % k + ''.join('    w := C%d\n    i := %s\n    w := w + (%s)\n' % (j, x, x) for j, x in c) + '  END p%d\n' % k
        yield 'const_%s' % on, s + 'END k\n'
    yield 'const_misc', ("k MODULE\nCONSTANT\n  A := 'a'\n  AB := 'AB'\n  Q := '%Q'\n  N := -1\n  M := -A\n  P := (A + 1) * (A - 1)\n  NN := NOT 0\n  AA := ABS (-5)\n  S1 := SIZEOF BYTE\n"
                         '  S2 := SIZEOF LONG * 2\n  X := %ABCD\n  Y := %abcd\n  Z := A + AB MOD 7 AND 15 OR 16 XOR 3\nTYPE\n  T ARRAY [A B1 C1 BYTE]\nGLOBAL\n  t T\nEND k\n').replace(
                             'TYPE\n  T ARRAY [A B1 C1 BYTE]\nGLOBAL\n  t T', 'TYPE\n  T ARRAY [A S2 BYTE]\nGLOBAL\n  t T\n  v ARRAY [SIZEOF T MOD 100 WORD]\n  n WORD := SIZEOF t\n  m WORD := SIZEOF v')


def muldiv():
    ns = [0, 1, 2, 3, 4, 5, 6, 8, 10, 16, 32, 64, 100, 128, 255, 256, 1024, 4096, 16384]
    for a, t in TYPES:
        lim = {'b': 255, 's': 127}.get(a, 65536)
        l = ['r := %s %s %d' % (x, op, n) for op in ('*', '/', 'MOD') for n in ns if n <= lim and not (n == 0 and op != '*') for x in ('gv', 'lv', 'ga[n]')]
        l += ['r := %d * gv' % n for n in ns if n <= lim] + ['r := gv * (-%d)' % n for n in (1, 2, 3)] if a in 'sij' else []
        yield 'muldiv_%s' % a, module('m', t, chunks(l, 12))


def frames():
    s = 'f MODULE\nGLOBAL\n  g WORD\n'
    for k, n in enumerate((1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 14, 16, 18, 127, 128, 129, 1000, 20000)):
        s += ('  p%d PROCEDURE (a WORD)\n  LOCAL\n    b BYTE\n    v ARRAY [%d BYTE]\n    w WORD\n    c d BYTE\n  ENTRY\n    b := v[0]\n    v[%d] := c\n    w := a\n    d := v[w]\n    g := w\n  END p%d\n' % (k, n, n - 1, k))
    s += '  many PROCEDURE (a b c d e f g1 h WORD) RETURNS (r WORD)\n  LOCAL\n' + ''.join('    l%d %s\n' % (k, TYPES[k % 6][1]) for k in range(20))
    s += '  LOCAL\n    m WORD\n  ENTRY\n    l2 := h\n    l14 := l2 + g1\n    r := l2 + l8 + l14 + a + h + m\n    l5 := 1\n    l0 := BYTE l5\n  END many\n'
    yield 'frame_sizes', s + 'END f\n'
    regs = 'w0 + (w1 + (w2 + (w3 + (w4 + (w5 + (w6 + w7))))))'
    s = 'f MODULE\nEXTERNAL\n  f PROCEDURE (WORD) RETURNS (WORD)\nGLOBAL\n  ' + ' '.join('w%d' % k for k in range(8)) + ' WORD\n  l0 l1 l2 l3 LONG\n  a ARRAY [9 9 WORD]\n'
    s += '  p PROCEDURE (x WORD) RETURNS (r WORD)\n  ENTRY\n    r := %s\n    r := f(x) + f(%s)\n    r := (w0 + f(1)) * (w1 + f(2)) + (w2 - f(3)) * (w3 - f(4))\n' % (regs, regs)
    s += '    l0 := (l0 + l1) * (l2 + l3) - (l1 * l2 + l3)\n    a[w0 + f(1) w1 + f(2)] := a[w2 * 2 w3 + 1] + a[f(5) f(6)]\n    r := a[a[x w1] a[w2 w3]]\n  END p\nEND f\n'
    yield 'frame_regs', s


def limits():
    yield 'limit_names', 'm%s MODULE\nGLOBAL\n%sEND m%s\n' % ('x' * 130, ''.join('  %s WORD\n' % (('n%03d' % n) + 'y' * (n - 4)) for n in (10, 64, 125, 126, 127)), 'x' * 130)
    s = 'm MODULE\nGLOBAL\n' + ''.join('  v%d WORD := %d\n' % (k, k) for k in range(300))
    s += ''.join('  p%d PROCEDURE\n  ENTRY\n    v%d := v%d\n  END p%d\n' % (k, k, k + 1, k) for k in range(60))
    yield 'limit_procs60', s + 'END m\n'
    yield 'limit_externs', 'm MODULE\nEXTERNAL\n' + ''.join('  e%d PROCEDURE\n  x%d WORD\n' % (k, k) for k in range(130)) + (
        'GLOBAL\n  p PROCEDURE\n  ENTRY\n' + ''.join('    e%d\n    x%d := 1\n' % (k, k) for k in range(130)) + '  END p\nEND m\n')
    yield 'limit_line', 'm MODULE ! ' + 'c' * 300 + ' !\nGLOBAL\n  w WORD ' + ' ' * 200 + ':= 5\nEND m\n'
    yield 'limit_tokens', 'm MODULE\nGLOBAL\n  w WORD\n  p PROCEDURE\n  ENTRY\n    w := ' + ' + '.join(['w'] * 12) + '\n  END p\nEND m'


# ---------------------------------------------------------------- errors
def wrap(stmts='', decl='', proc='', local='', body=None):
    """a module around the text of a case: decl (behind the declarations), proc (more procedures), stmts in p"""
    return ('m MODULE\nCONSTANT\n  K := 5\nTYPE\n  PR ^R\n  R RECORD [a BYTE b WORD n PR]\n  PB ^BYTE\n  A ARRAY [5 WORD]\n  A2 ARRAY [3 4 BYTE]\n'
            'EXTERNAL\n  f0 PROCEDURE\n  f1 PROCEDURE (WORD)\n  f2 PROCEDURE (BYTE PB) RETURNS (WORD)\n  f3 PROCEDURE RETURNS (WORD BYTE)\n'
            'GLOBAL\n  b c BYTE\n  w v WORD\n  i INTEGER\n  s SHORT_INTEGER\n  l LONG\n  j LONG_INTEGER\n  p PB\n  q PR\n  r R\n  a A\n  t A2\n%s\n'
            '  main PROCEDURE (pv WORD) RETURNS (rv WORD)\n  LOCAL\n    lv WORD\n%s\n  ENTRY\n%s\n  END main\n%s\nEND m\n' % (decl, local, stmts, proc))


# statements
ESTMT = """w := b|b := w|w := i|i := w|l := w|w := l|w := p|p := w|p := q|w := a|a := w|a := t|r := a|w := r|b := s|s := b|w := nix|nix := w|w := nix + 1|w := nix(1)|nix|nix(1)
w = 1|w := |w|w :=: 1|w + 1|:= w|w w := 1|5 := w|f0 := 1|K := 1|R := 1|w := R|w := f0|w := f1(1)|w := f3|f2(1, p)|f0(1)|f1|f1()|f1(1, 2)|f1(b)|f1(p)|w := f2(1)|w := f2(w, p)|w := f2(1, w)
w, b := f2(1, p)|w := f3|w, b, c := f3|b, w := f3|w, w := f3|w, b := w|w, b|w, 5 := f3|w, nix := f3|w[1] := 1|w := w[1]|a[] := 1|a[1 2] := 1|t[1] := 1|t[1 2 3] := 1|t[1][2] := 1|a[5] := 1|a[6] := 1
a[%FFFF] := 1|a[p] := 1|a[l] := 1|a[b] := 1|a[s] := 1|a[i] := 1|a[1 := 1|a 1] := 1|a[w = 1] := 1|a[nix] := 1|w.a := 1|r.nix := 1|r.a.b := 1|r. := 1|r.5 := 1|q.a := 1|w^ := 1|w := w^|r^ := r|a^ := a|q^.nix := 1|p^^ := 1
p += 1|p -= 1|a += 1|r -= 1|b += w|w += b|p := #w|p := #b|p := #K|p := #5|p := #f0|q := #r|p := #nix|p := #(b)|p := ##b|w := #w|p := #'text'|p := 'text'|w := 'abc'|w := 'ab'|w := ''|b := 'ab'|b := 300|b := -1|b := -200|s := 200|w := 70000|w := %10000|w := %|w := %G
w := 1 + |w := + |w := (1|w := 1)|w := ()|w := w w|w := w + b|w := w + i|w := w + p|w := p + 1|w := b + l|w := w AND b|w := NOT p|w := ABS w|w := ABS i|i := ABS i|w := -p|w := w * p|w := w MOD|w := w / 0|w := 5 / 0|w := 5 MOD 0|w := w < v|w := (w < v)
p := INC w|p := DEC w|p := INC|q := INC p|p := INC 5|w := WORD|w := WORD()|w := WORD p|p := PB w|q := PR p|p := PB l|w := WORD r|w := WORD a|w := WORD f0|b := BYTE w|w := SIZEOF|w := SIZEOF nix|w := SIZEOF 5|w := SIZEOF K|w := SIZEOF f0|w := SIZEOF w.a|w := SIZEOF a[1]|w := SIZEOF q^|w := SIZEOF p
IF w THEN v := 1 FI|IF w = 1 v := 1 FI|IF w = 1 THEN v := 1|IF w = 1 THEN v := 1 OD|IF THEN v := 1 FI|IF w = THEN v := 1 FI|IF w = 1 THEN v := 1 ELSE v := 2 ELSE v := 3 FI|IF w = b THEN v := 1 FI|IF w = p THEN v := 1 FI|IF p = 0 THEN v := 1 FI|IF p = NIL THEN v := 1 FI|IF p = q THEN v := 1 FI
IF a = t THEN v := 1 FI|IF a < a THEN v := 1 FI|IF a = a THEN v := 1 FI|IF r = r THEN v := 1 FI|IF w = 1 ANDIF THEN v := 1 FI|IF w ANDIF v = 1 THEN v := 1 FI|IF w = 1 ORIF v THEN v := 1 FI|IF w = 1 AND v = 1 THEN v := 1 FI|IF (w = 1) = 1 THEN v := 1 FI|IF (w = 1 THEN v := 1 FI|IF NOT (w = 1) THEN v := 1 FI|IF w = 1 = 2 THEN v := 1 FI|IF w := 1 THEN v := 1 FI
IF w CASE 1 THEN v := 1 FI|IF w CASE THEN v := 1 FI|IF w CASE v THEN v := 1 FI|IF w CASE 1 v := 1 FI|IF w CASE 1 THEN v := 1 CASE|IF w CASE 1 THEN v := 1 ELSE v := 2|IF b CASE 256 THEN v := 1 FI|IF b CASE 255 THEN v := 1 FI|IF s CASE 128 THEN v := 1 FI|IF s CASE (-128) THEN v := 1 FI|IF p CASE 1 THEN v := 1 FI|IF a CASE 1 THEN v := 1 FI|IF w = 1 CASE 1 THEN v := 1 FI|IF w CASE 1 1 THEN v := 1 CASE 1 THEN v := 2 FI|CASE 1 THEN v := 1 FI|IF w CASE 1 THEN v := 1 OD|IF w CASE 'abc' THEN v := 1 FI|IF f0 CASE 1 THEN FI
EXIT|REPEAT|DO EXIT FROM nix OD|DO REPEAT FROM nix OD|DO EXIT FROM OD|x: DO EXIT FROM x OD|x: w := 1|x DO EXIT OD|x: DO EXIT FROM y OD|DO w := 1|DO w := 1 FI|OD|FI|THEN|ELSE|ENTRY|x: DO x: DO EXIT FROM x OD OD|DO OD w := 1|RETURN w|RETURN w := 1|w := 1; v := 2, b := 1|w := 1 !comment! v := 2|w := 1 !open|w := 'open
w := 1 $ 2|w := 1 & 2|w := "x"|w := w @ 1|w := w ? 1|Global := 1|w := W|if w = 1 then w := 2 fi|If w = 1 THEN FI|w := w .. 1|w := [1]|w := w ... 1|a := [1 2 3]""".replace('\n', '|').split('|')
# declarations in the GLOBAL group
EDECL = """x|x y|x WORD WORD|x NIX|x 5|5 WORD|WORD WORD|x WORD := |x WORD = 1|x WORD := 1 2|x WORD := w|x WORD := #w|x PB := #w|x PB := #b|x PB := #nix|x PB := 5|x PB := NIL|x WORD := NIL|x BYTE := 256|x BYTE := (-1)|x BYTE := (-129)|x SHORT_INTEGER := 200|x WORD := 70000|x LONG := 70000|x WORD := 'a'|x WORD := 'ab'|x WORD := 'abc'|x PB := 'abc'|x PB := #'abc'|x WORD := #'abc'
x WORD := [1]|x y WORD := 1|x y WORD := [1 2 3]|x y WORD := [1]|x ARRAY|x ARRAY [5 WORD|x ARRAY 5 WORD]|x ARRAY []|x ARRAY [WORD]|x ARRAY [5]|x ARRAY [0 WORD]|x ARRAY [w WORD]|x ARRAY [K WORD]|x ARRAY [5 NIX]|x ARRAY [* BYTE]|x ARRAY [* BYTE] := []|x ARRAY [* BYTE] := ''|x ARRAY [* BYTE] := 'a'|x y ARRAY [* BYTE] := 'a'|x ARRAY [* 5 BYTE] := 'a'|x ARRAY [5 * BYTE]|x ARRAY [* WORD] := 'a'|x ARRAY [5 BYTE] := 'abcde'|x ARRAY [5 BYTE] := 'abcdef'|x ARRAY [5 BYTE] := 'abc'
x ARRAY [3 WORD] := [1 2 3 4]|x ARRAY [3 WORD] := 1|x ARRAY [3 WORD] := [[1 2 3]]|x ARRAY [3 WORD] := [1 2|x ARRAY [3 WORD] := 1 2 3]|x ARRAY [3 WORD] := [... 1]|x ARRAY [3 WORD] := [1 ... 2]|x ARRAY [* WORD] := [1 ...]|x ARRAY [3 WORD] := [1 2 3 ...]|x ARRAY [3 WORD] := [? ? ?]|x ARRAY [3 WORD] := [w]|x ARRAY [2 ARRAY [2 BYTE]] := [1 2 3 4]|x ARRAY [2 ARRAY [2 BYTE]] := [['ab'] ['cd']]|x ARRAY [2 ARRAY [2 BYTE]] := ['ab' 'cd']|x ARRAY [2 2 BYTE] := [[1 2] [3 4]]
x ARRAY [3 WORD] := [1; 2, 3]|x ARRAY [3 WORD] := [1 -2 3]|x ARRAY [3 WORD] := [1 (-2) 3]|x ARRAY [30000 LONG]|x ARRAY [300 300 WORD]|x ARRAY [65535 BYTE]|x ARRAY [40000 BYTE] y ARRAY [40000 BYTE]|x RECORD|x RECORD []|x RECORD [a]|x RECORD [a WORD|x RECORD a WORD]|x RECORD [a WORD a BYTE]|x RECORD [a NIX]|x RECORD [a b WORD c BYTE] := [1 2 3]|x RECORD [a b WORD] := [1 2 3]|x RECORD [a WORD b ARRAY [2 BYTE]] := [1 2 3]|x RECORD [a WORD b ARRAY [2 BYTE]] := [1 [2 3]]|x RECORD [a ARRAY [* BYTE]]|x R := [1 2 NIL]|x R := [1 2 #r]|x R := [1 2 #w]|x R := []
x ^|x ^WORD|x ^NIX|x ^5|x ^^BYTE|x ^ARRAY [3 BYTE]|x ^RECORD [a BYTE]|x WORD x WORD|w WORD|x BYTE := K|x PB := INC #b|x PB := INC INC #b|x PB := DEC #b|x PB := INC 5|x PB := INC NIL|x PR := #r|x PR := PR #b|x PB := PB 5|x PB := PB #w|x WORD := WORD #w|x WORD := SIZEOF A|x PB := #r.a|x PB := #r.nix|x PB := #a[1]|x ^WORD := #a[1]|x ^WORD := #a[w]|x ^WORD := #a[9]|x WORD := ?|x WORD := ...|x LABEL""".replace('\n', '|').split('|')
# procedures behind main
EPROC = """x PROCEDURE ENTRY END x|x PROCEDURE END x|x PROCEDURE ENTRY END|x PROCEDURE ENTRY END y|x PROCEDURE ENTRY END 5|x PROCEDURE ENTRY w := 1|x PROCEDURE (a) ENTRY END x|x PROCEDURE (a WORD ENTRY END x|x PROCEDURE a WORD) ENTRY END x|x PROCEDURE () ENTRY END x|x PROCEDURE (WORD) ENTRY END x|x PROCEDURE (a NIX) ENTRY END x|x PROCEDURE (a a WORD) ENTRY END x|x PROCEDURE (a WORD a BYTE) ENTRY END x
x PROCEDURE (a WORD) RETURNS ENTRY END x|x PROCEDURE RETURNS (WORD) ENTRY END x|x PROCEDURE RETURNS (a WORD) ENTRY END x|x PROCEDURE RETURNS (a WORD) (b WORD) ENTRY END x|x PROCEDURE (a WORD) LOCAL a BYTE ENTRY END x|x PROCEDURE LOCAL a BYTE a WORD ENTRY END x|x PROCEDURE LOCAL a BYTE LOCAL a WORD ENTRY END x|x PROCEDURE LOCAL a BYTE := 1 ENTRY END x|x PROCEDURE LOCAL a NIX ENTRY END x|x PROCEDURE LOCAL ENTRY END x
x PROCEDURE LOCAL a ARRAY [* BYTE] ENTRY END x|x PROCEDURE LOCAL a ARRAY [40000 BYTE] b ARRAY [40000 BYTE] ENTRY END x|x PROCEDURE LOCAL w BYTE ENTRY w := 1 b := w END x|x PROCEDURE (w BYTE) ENTRY b := w END x|x PROCEDURE (a A) ENTRY END x|x PROCEDURE (a ARRAY [3 WORD]) ENTRY END x|x PROCEDURE (a ^WORD) ENTRY END x|x PROCEDURE ENTRY LOCAL a WORD END x|x PROCEDURE ENTRY ENTRY END x|x PROCEDURE|x y PROCEDURE ENTRY END x|main PROCEDURE ENTRY END main|w PROCEDURE ENTRY END w
x PROCEDURE ENTRY x END x|x PROCEDURE ENTRY y END x y PROCEDURE ENTRY END y|x PROCEDURE ENTRY f1(main(1)) END x|INTERNAL x PROCEDURE ENTRY END x|EXTERNAL x PROCEDURE ENTRY END x|EXTERNAL x PROCEDURE (a b WORD) RETURNS (c WORD)|EXTERNAL x WORD := 1|EXTERNAL x PROCEDURE (NIX)|EXTERNAL w WORD|EXTERNAL x|CONSTANT X := 1|CONSTANT X = 1|CONSTANT X := w|CONSTANT X|CONSTANT X := |CONSTANT K := 1|CONSTANT X := X|CONSTANT 5 := 1|CONSTANT X := 'abc'|CONSTANT X := 1 / 0|CONSTANT X := 70000|CONSTANT X := (1 + 2|CONSTANT X := 1 <2
TYPE X WORD|TYPE X|TYPE X NIX|TYPE X X|TYPE X ARRAY [2 X]|TYPE X RECORD [a X]|TYPE X ^X|TYPE X ^Y|TYPE X ^Y Y WORD|TYPE A WORD|TYPE WORD BYTE|TYPE 5 WORD|TYPE X Y WORD|TYPE X := WORD|TYPE X ARRAY [* BYTE]|LOCAL x WORD|ENTRY|MODULE|x MODULE|END|5|INTERNAL|GLOBAL|RETURNS|;|,,,""".replace('\n', '|').split('|')
EMOD = ['', '\n', 'm', 'm MODULE', 'm MODULE\n', 'm MODULE END m', 'm MODULE END m\n', 'm MODULE\nEND n\n', 'm MODULE\nEND\n', 'm MODULE\nEND 5\n', 'MODULE\nEND m\n', '5 MODULE\nEND 5\n', 'm MODUL\nEND m\n',
        'm MODULE\nEND m\nx\n', 'm MODULE\nEND m\n! comment !\n', 'm MODULE\nw WORD\nEND m\n', 'm MODULE\nGLOBAL w WORD\n', 'm module global w word end m\n', 'm Module\nEND m\n', 'm MODULE\r\nGLOBAL\r\n  w WORD\r\nEND m\r\n',
        'm MODULE\tGLOBAL\tw\tWORD\tEND\tm\n', 'm MODULE\fGLOBAL w WORD END m\n', 'm MODULE ! no end', "m MODULE GLOBAL w WORD := 'a", 'm MODULE\n\x01\nEND m\n', 'm MODULE\n\x80\xe4\nEND m\n', 'm MODULE\n! \x80\xe4\xff !\nEND m\n',
        'm MODULE\nGLOBAL\n  x_y _a a_ WORD\nEND m\n', 'm MODULE\nm WORD\nEND m\n', 'm MODULE\nGLOBAL m WORD\nEND m\n', 'm MODULE GLOBAL w WORD END m n MODULE END n\n', 'm MODULE : ; , GLOBAL : w ; WORD , END m\n']


def errors():
    for g, l, f in (('stmt', ESTMT, lambda x: wrap(stmts='    ' + x)), ('decl', EDECL, lambda x: wrap(decl='  ' + x)), ('proc', EPROC, lambda x: wrap(proc='  ' + x)), ('mod', EMOD, str)):
        for k, x in enumerate(l):
            yield 'err_%s_%03d' % (g, k), f(x)
    # several errors in one module, and the recovery behind them
    yield 'err_many', wrap('\n'.join('    ' + x for x in ESTMT[:60]), '\n'.join('  ' + x.replace('x', 'x%d' % k, 1) for k, x in enumerate(EDECL[:25])))
    for n in (60, 61, 62, 70):
        yield 'err_procs%d' % n, 'm MODULE\nGLOBAL\n' + ''.join('  p%d PROCEDURE\n  ENTRY\n  END p%d\n' % (k, k) for k in range(n)) + 'END m\n'
    for n in (126, 127, 128, 129, 200):
        a = 'n' * n
        yield 'err_name%d' % n, wrap('    %s := 1\n    %sx := 2\n    %sxy := 3' % (a, a[:-1], a), '  %s WORD' % a)
        yield 'err_text%d' % n, wrap("    p := #'%s'" % ('t' * n), "  x ARRAY [* BYTE] := '%s'" % ('t' * n))
    for n in (9, 10, 11, 20):
        yield 'err_paren%d' % n, wrap('    w := %sw%s' % ('(' * n, ')' * n))
    for n in (15, 16, 17, 18):
        yield 'err_targets%d' % n, 'm MODULE\nEXTERNAL\n  f PROCEDURE RETURNS (%s)\nGLOBAL\n  %s WORD\n  p PROCEDURE\n  ENTRY\n    %s := f\n  END p\nEND m\n' % (
            ' '.join(['WORD'] * n), ' '.join('w%d' % k for k in range(n)), ', '.join('w%d' % k for k in range(n)))
    for n in (20, 50, 100):
        yield 'err_nest_if%d' % n, wrap('IF w = 1 THEN ' * n + 'v := 1' + ' FI' * n)
        yield 'err_nest_do%d' % n, wrap('DO ' * n + 'EXIT' + ' OD' * n)
    e3 = 'm MODULE\nEXTERNAL\n  f3 PROCEDURE RETURNS (WORD BYTE LONG)\n  f1 PROCEDURE (WORD)\nGLOBAL\n  w v WORD\n  b BYTE\n  l j LONG\n  p PROCEDURE\n  ENTRY\n    %s\n  END p\nEND m\n'
    for k, x in enumerate(('w, b := f3', 'w, b, l := f3', 'w, b, w := f3', 'f3', 'f1(+)', 'f1(w = 1)', 'f1(1 2)', 'f1(1', 'f1 1)', 'w, b, l, w := f3', 'w, , l := f3', 'l := ' + ' + '.join(str(n) for n in range(20)),
                           'l := l + ' + ' + '.join('(%d * l)' % n for n in range(20)), 'l := l * (' + ' + '.join('w' for n in range(5)) + ')', 'IF l = 1 ORIF ' + ' ORIF '.join('l = %d' % n for n in range(20)) + ' THEN w := 1 FI',
                           'l := (((((((((1 + 2) + 3) + 4) + 5) + l) + 6) + 7) + 8) + 9)', 'l := w', 'l := 5 + w', 'l := 5 + 6 + l', 'w := 5 + 6 + w')):
        yield 'err_more_%02d' % k, e3 % x
    for n in (500, 1000):
        yield 'err_symbols%d' % n, 'm MODULE\nGLOBAL\n' + ''.join('  v%d WORD\n' % k for k in range(n)) + 'END m\n'
    for n in (54, 55, 120):
        yield 'err_bigcase%d' % n, wrap('    IF w\n' + '\n'.join('    CASE %d THEN v := %d' % (k, k) for k in range(n)) + '\n    FI')
    for n in (100, 200, 400):
        yield 'err_big%d' % n, wrap('\n'.join('    w := w + %d * v' % k for k in range(n)))
        yield 'err_biginit%d' % n, 'm MODULE\nGLOBAL\n  x ARRAY [* WORD] := [%s]\n  y ARRAY [* BYTE] := [%s]\nEND m\n' % (
            ' '.join(str(k * 301 % 65536) for k in range(n)), ' '.join(str(k % 256) for k in range(n * 3)))


def cgerrors():
    """modules plzsys accepts and plzcg ends with an error (or might)"""
    yield 'cg_plus', wrap('    w := +v')             # unary plus of a variable: error 26 (KNOWLEDGE.md)
    yield 'cg_plusconst', wrap('    w := +5')
    for n in (13, 14, 15, 20, 40):
        yield 'cg_terms%d' % n, wrap('    w := ' + ' + '.join(['w'] * n))
        yield 'cg_right%d' % n, wrap('    w := ' + 'w + (' * (n - 1) + 'w' + ')' * (n - 1))
        yield 'cg_calls%d' % n, wrap('    w := ' + 'f2(1, p) + (' * (n - 1) + 'w' + ')' * (n - 1))
    for n in (7, 8, 9, 10):
        yield 'cg_parms%d' % n, 'm MODULE\nEXTERNAL\n  f PROCEDURE (%s)\n  g PROCEDURE RETURNS (WORD)\nGLOBAL\n  p PROCEDURE\n  ENTRY\n    f(%s)\n  END p\nEND m\n' % (
            ' '.join(['WORD'] * n), ', '.join(['g'] * n))
    for n in (8, 9, 10, 11):        # CASE statements in a procedure
        yield 'cg_cases%d' % n, wrap('\n'.join('    IF w\n    CASE 1 2 THEN v := %d\n    CASE 3 THEN v := 0\n    FI' % k for k in range(n)))
    for n in (15, 24, 25, 26, 40, 49, 50, 51):    # labels and jumps in a procedure
        yield 'cg_jumps%d' % n, wrap('\n'.join('    IF w = %d THEN v := 1 FI' % k for k in range(n)))
        yield 'cg_elses%d' % n, wrap('\n'.join('    IF w = %d THEN v := 1 ELSE v := 2 FI' % k for k in range(n)))
    for n in (18, 19, 20, 21):      # nested calls: the depth of the register map
        yield 'cg_nest%d' % n, 'm MODULE\nEXTERNAL\n  f PROCEDURE (WORD) RETURNS (WORD)\nGLOBAL\n  w WORD\n  p PROCEDURE\n  ENTRY\n    w := %sw%s\n  END p\nEND m\n' % ('f(' * n, ')' * n)


def modules():
    for g in (exprs, unary, convs, rels, assigns, pointers, calls, structs, control, jumps, datas, consts, muldiv, frames, limits):
        yield from g()


# ---------------------------------------------------------------- sources of the repository
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '..', '..'))


def catalogue():
    d = os.path.join(REPO, 'host', 'recon', 'plzcat.d')
    return [(f[:-2], os.path.join(d, f)) for f in sorted(os.listdir(d)) if f.endswith('.p')]


def tree():
    """the PLZ/SYS sources of src/ (not in a build directory): (name, path)"""
    src, out = os.path.join(REPO, 'src'), []
    for d, dirs, files in os.walk(src):
        dirs[:] = sorted(x for x in dirs if x != 'build')
        for f in sorted(files):
            p = os.path.join(d, f)
            if f.endswith('.p') and b' MODULE' in open(p, 'rb').read():
                out.append((os.path.relpath(p, src)[:-2].replace('/', '_'), p))
    return out


def has_cpp(p):
    return bool(re.search(rb'^#', open(p, 'rb').read(), re.M))


def prepare_src(src, work):
    shutil.copyfile(src, os.path.join(work, 't.p'))
    return True


def prepare_cpp(src, work):
    """the source as src.p for the step of cpp"""
    shutil.copyfile(src, os.path.join(work, 'src.p'))
    return True
