"""The generated cases of the corpus of as (compare/as/corpus.py): asgen.cases() gives (name, {file: text}, case text).
Nothing is random: the same cases every time."""
import functools
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'tools'))
sys.path.insert(0, os.path.join(HERE, '..', 'cas', 'test'))

BLOCK = 2000


def module(name, body, procs='tproc', head=''):
    """a module with one procedure holding the lines of body; head: lines before GLOBAL"""
    return '%s MODULE\n%sGLOBAL\n%s PROCEDURE\nENTRY\n%s\nEND %s\nEND %s\n' % (
        name, head, procs, '\n'.join('\t' + l for l in body), procs, name)


@functools.lru_cache(maxsize=None)
def _ops(mode):
    import casgen
    return [o[1] for o in casgen.opcodes(mode)]


def rejected(mode):
    """{line: error number} of the instructions of mode the original rejects (oprej_MODE.txt)"""
    out = {}
    for l in open(os.path.join(HERE, 'oprej_%s.txt' % mode)):
        if not l.startswith('#'):
            e, text = l.rstrip('\n').split('\t', 1)
            out[text] = e
    return out


def op_cases():
    """the instructions of z8k.py: the ones the original takes in blocks (its whole object), the ones it rejects in a
    block of their own per mode (the error of each); MODE ns nonsegmented, sl and ss segmented ($SEGMENTED; long and
    short addresses)"""
    for mode in ('ns', 'sl', 'ss'):
        rej = rejected(mode)
        ops = [o for o in _ops(mode) if o not in rej]
        head = '$SEGMENTED\n' if mode != 'ns' else ''
        for k in range(0, len(ops), BLOCK):
            yield ('op_%s_%02d' % (mode, k // BLOCK), {'t.s': module('t', ops[k:k + BLOCK], head=head)},
                   'step: as -u -o t.o t.s\n')
        bad = [o for o in _ops(mode) if o in rej]
        for k in range(0, len(bad), BLOCK):
            yield ('oprej_%s_%02d' % (mode, k // BLOCK), {'t.s': module('t', bad[k:k + BLOCK], head=head)},
                   'step: as -u -o t.o t.s\n')


# group 2: jumps and labels. A relative instruction at a distance of n words of filler (nop, one word) from its label,
# forward (the instruction, n nops, the label) and backward (the label, n nops, the instruction), n around the bounds of
# its displacement; chains of k JPR to one label (the optimizer of pass 1 lengthens one, which pushes the others out);
# references to EXTERNAL procedures and data with offsets. Each in a case of its own (an error stops the object).
REL = [
    ('jr', 'jr %s', (125, 126, 127, 128, 129), (126, 127, 128, 129)),
    ('jrcc', 'jr nz,%s', (126, 127, 128), (127, 128, 129)),
    ('jpr', 'jpr %s', (125, 126, 127, 128, 129), (126, 127, 128, 129)),
    ('jprcc', 'jpr ult,%s', (126, 127, 128), (127, 128, 129)),
    ('djnz', 'djnz r3,%s', (0, 1), (125, 126, 127, 128)),
    ('dbjnz', 'dbjnz rl3,%s', (0,), (126, 127, 128)),
    ('calr', 'calr %s', (2045, 2046, 2047, 2048), (2046, 2047, 2048, 2049)),
    ('callr', 'callr %s', (2045, 2046, 2047, 2048), (2046, 2047, 2048, 2049)),
    ('ldr', 'ldr r4,%s', (16381, 16382, 16383, 16384), (16381, 16382, 16383, 16384)),
    ('ldrb', 'ldrb rl4,%s', (16382, 16383, 16384), (16382, 16383, 16384)),
    ('ldrl', 'ldrl rr4,%s', (16382, 16383, 16384), (16382, 16383, 16384)),
    ('ldar', 'ldar r4,%s', (16382, 16383, 16384), (16382, 16383, 16384)),
]
CC = ['f', 'lt', 'le', 'ule', 'ov', 'pe', 'mi', 'eq', 'z', 'c', 'ult', 't', 'ge', 'gt', 'ugt', 'nov', 'po', 'pl', 'ne', 'nz',
      'nc', 'uge']


def rel_cases():
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg != 'ns' else ''
        for name, form, fwd, back in REL:
            for n in fwd:
                body = [form % 'lab'] + ['nop'] * n + ['lab:', 'ret']
                yield ('rel_%s_%s_f%d' % (seg, name, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
            for n in back:
                body = ['lab:'] + ['nop'] * n + [form % 'lab', 'ret']
                yield ('rel_%s_%s_b%d' % (seg, name, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # every condition code with jr, jpr, and the ones of the flags with jp, call (absolute, relocated)
        body = ['lab:'] + ['jr %s,lab' % c for c in CC] + ['jpr %s,lab' % c for c in CC] + ['jp %s,lab' % c for c in CC] + \
            ['jp %s,@%s' % (c, 'rr4' if seg != 'ns' else 'r4') for c in CC] + ['call lab', 'ret']
        yield ('rel_%s_cc' % seg, {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # chains of k JPR (forward and backward) at the bound
        for k in (1, 2, 3, 4, 6):
            for n in (123, 124, 125, 126, 127):
                body = ['jpr lab'] * k + ['nop'] * n + ['lab:', 'ret']
                yield ('jprchain_%s_f%d_%d' % (seg, k, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
                body = ['lab:'] + ['nop'] * n + ['jpr lab'] * k + ['ret']
                yield ('jprchain_%s_b%d_%d' % (seg, k, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # JPR over JPR: two labels, the jumps of each crossing the other's
        for n in (60, 62, 63, 64, 65):
            body = ['jpr l1', 'jpr l2'] + ['nop'] * n + ['l1:'] + ['jpr l2', 'jpr l1'] + ['nop'] * n + ['l2:', 'ret']
            yield ('jprcross_%s_%d' % (seg, n), {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        # EXTERNAL procedures and data, with offsets, as operands of every kind of instruction that takes an address
        ext = 'EXTERNAL\nxproc PROCEDURE\nxdat WORD\nxarr ARRAY [10 WORD]\nxb BYTE\nxl LONG\n'
        r = 'rr4' if seg != 'ns' else 'r4'
        body = ['callr xproc', 'jpr xproc', 'call xproc', 'jp xproc', 'jp nz,xproc', 'ld r5,xdat', 'ld r5,xdat+4',
                'ld r5,xarr+18', 'ld xdat,r5', 'ldb rl5,xb', 'ldl rr6,xl', 'lda %s,xarr' % r, 'lda %s,xarr+2' % r,
                'ld r5,xarr(r3)', 'ld r5,xarr+6(r3)', 'ld xarr(r3),r5', 'inc xdat,#2', 'clr xdat', 'push @r15,xdat',
                'ld r5,#xdat', 'ld r5,#xarr+4', 'ldl rr6,#xproc', 'ret']
        yield ('ext_%s' % seg, {'t.s': module('t', body, head=head + ext)}, 'step: as -u -o t.o t.s\n')
        # the same without -u (undefined names are errors) and the EXTERNAL list left out with -u
        yield ('ext_%s_nou' % seg, {'t.s': module('t', body, head=head + ext)}, 'step: as -o t.o t.s\n')
        yield ('undef_%s_u' % seg, {'t.s': module('t', body, head=head)}, 'step: as -u -o t.o t.s\n')
        yield ('undef_%s_nou' % seg, {'t.s': module('t', body, head=head)}, 'step: as -o t.o t.s\n')



# group 3: declarations. One declaration per case (an error stops only its own case), in GLOBAL, INTERNAL, LOCAL and
# EXTERNAL, of every shape of type, with its kinds of initial value, used by an instruction; assembled with a listing
# (-l: the addresses and the data). CONSTANT and TYPE in front of every module.
DHEAD = """CONSTANT
  K := 7
  KC := 'A'
  KN := -3
TYPE
  TW WORD
  TB BYTE
  REC RECORD [a b BYTE w WORD l LONG]
  ARR ARRAY [4 WORD]
GLOBAL
  other WORD
  glab LABEL
"""
SCALARS = ['5', '-1', '%FF', '%FFFF', '%7FFF', '%8000', '%12345678', "'A'", "'%R'", "'%%'", 'K', 'K * 2 + 1', 'KN',
           'KC', 'SIZEOF REC', 'SIZEOF ARR', 'glab', 'other', 'other + 2', '?', '65536', '256', '-129', '- - 3',
           '(K + 1) * (K - 1)', 'K / 2', 'K MOD 4', 'K SHL 2', 'K SHR 1', 'K LAND 3', 'K LOR 8', 'K LXOR 5', 'LNOT K']
SHAPES = [
    # name, type, use, initial values (None: the SCALARS)
    ('byte', 'BYTE', 'ldb rl5,%s', None),
    ('word', 'WORD', 'ld r5,%s', None),
    ('long', 'LONG', 'ldl rr4,%s', None),
    ('short', 'SHORT_INTEGER', 'ldb rl5,%s', ['-1', '127', '-128', '255', '256']),
    ('integer', 'INTEGER', 'ld r5,%s', ['-1', '32767', '-32768', '65535']),
    ('longint', 'LONG_INTEGER', 'ldl rr4,%s', ['-1', '%7FFFFFFF', '%80000000']),
    ('tw', 'TW', 'ld r5,%s', ['K']),
    ('tb', 'TB', 'ldb rl5,%s', ['K']),
    ('arr1', 'ARRAY [4 WORD]', 'ld r5,%s[2]', ['[1 2 3 4]', '[1 2]', '[1 2 ...]', '[7 ...]', '[1 2 3 4 5]', '[? 2 ? 4]',
                                                 '[]', '[K KN KC glab]']),
    ('arr2', 'ARRAY [2 3 BYTE]', 'ldb rl5,%s[1 2]', ['[1 2 3 4 5 6]', '[[1 2 3] [4 5 6]]', '[[1 2 ...] ...]']),
    ('arrarr', 'ARRAY [2 ARRAY [3 BYTE]]', 'ldb rl5,%s[1][2]', ['[[1 2 3] [4 5 6]]', '[[1 ...] [2 ...]]']),
    ('arrlong', 'ARRAY [3 LONG]', 'ldl rr4,%s[1]', ['[1 2 3]', '[%12345678 ...]']),
    ('arrtype', 'ARR', 'ld r5,%s[3]', ['[1 2 3 4]', '[1 2 ...]']),
    ('star_byte', 'ARRAY [* BYTE]', 'ldb rl5,%s[1]', ["'abc'", "'a%Rb'", "'%%'", "''", "'ab' 'cd'", '[1 2 3]',
                                                       "'%41%42'", "'%q'"]),
    ('star_word', 'ARRAY [* WORD]', 'ld r5,%s[1]', ['[1 2 3]', '[K glab other]', "'ab'"]),
    ('rec', 'RECORD [a b BYTE w WORD l LONG]', 'ld r5,%s.w', ['[1 2 3 4]', '[1 2 ...]', '[1]', '[? ? 3 ?]']),
    ('recarr', 'RECORD [x WORD y ARRAY [2 WORD]]', 'ld r5,%s.y[1]', ['[1 [2 3]]', '[1 2 3]']),
    ('rectype', 'REC', 'ldl rr4,%s.l', ['[1 2 3 4]']),
    ('arrrec', 'ARRAY [3 REC]', 'ld r5,%s[1].w', ['[[1 2 3 4] [5 6 7 8] [9 10 11 12]]', '[[1 2 3 4] ...]']),
    ('recrec', 'RECORD [r REC z BYTE]', 'ld r5,%s.r.w', ['[[1 2 3 4] 5]']),
]


def decl_module(section, decl, use):
    if section == 'LOCAL':
        return 't MODULE\n%sGLOBAL\ntproc PROCEDURE\nLOCAL\n  %s\nENTRY\nglab:\n  %s\n  ret\nEND tproc\nEND t\n' % (
            DHEAD, decl, use)
    return 't MODULE\n%s%s\n  %s\nGLOBAL\ntproc PROCEDURE\nENTRY\nglab:\n  %s\n  ret\nEND tproc\nEND t\n' % (
        DHEAD, section, decl, use)


def decl_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for name, typ, use, inits in SHAPES:
        for section in ('GLOBAL', 'INTERNAL', 'LOCAL', 'EXTERNAL'):
            sname = section.lower()[:3]
            yield ('decl_%s_%s' % (name, sname), {'t.s': decl_module(section, 'var1 %s' % typ, use % 'var1')}, step)
            yield ('decl_%s_%s_multi' % (name, sname), {'t.s': decl_module(section, 'var1 var2 var3 %s' % typ, use % 'var3')}, step)
            if section == 'EXTERNAL':
                continue
            for k, init in enumerate(SCALARS if inits is None else inits):
                yield ('decl_%s_%s_i%02d' % (name, sname, k), {'t.s': decl_module(section, 'var1 %s := %s' % (typ, init),
                                                                                  use % 'var1')}, step)
            if inits is None:
                yield ('decl_%s_%s_mi' % (name, sname), {'t.s': decl_module(section, 'var1 var2 var3 %s := [1 2 3]' % typ,
                                                                             use % 'var2')}, step)
                yield ('decl_%s_%s_mr' % (name, sname), {'t.s': decl_module(section, 'var1 var2 var3 %s := [1 ...]' % typ,
                                                                             use % 'var2')}, step)
    # CONSTANT and TYPE alone, labels, SIZEOF of every type, a type used before its definition
    yield ('decl_labels', {'t.s': decl_module('GLOBAL', 'l1 l2 LABEL', 'jp l1\nl1:\n  jr l2\nl2:')}, step)
    body = ['ld r5,#SIZEOF %s' % x for x in ('BYTE', 'WORD', 'LONG', 'TW', 'TB', 'REC', 'ARR', 'INTEGER')]
    yield ('decl_sizeof', {'t.s': decl_module('GLOBAL', 'x WORD', '\n  '.join(body))}, step)
    yield ('decl_typefwd', {'t.s': 't MODULE\nTYPE\n  A1 ARRAY [2 B1]\n  B1 WORD\nGLOBAL\n  var1 A1\nEND t\n'}, step)
    yield ('decl_constexpr', {'t.s': 't MODULE\nCONSTANT\n  A := 1\n  B := A + 1\n  C := B * B SHL 2\n  D := C / 0\n'
                                     '  E := %FFFF + 1\n  F := \'AB\'\nGLOBAL\n  var1 ARRAY [6 WORD] := [A B C D E F]\nEND t\n'}, step)
    yield ('decl_redefine', {'t.s': decl_module('GLOBAL', 'other WORD', 'ld r5,other')}, step)



# group 4: expressions. Every binary operator with every kind of operand on both sides (constants of each size and sign,
# characters, CONSTANT names, a label before and one after the use (open in pass 1: pass 2 computes it), an EXTERNAL
# name, SIZEOF), unary operators, precedence and parentheses, as an immediate of a byte, word and long instruction and as
# an address; SEG and OFFSET segmented. One module per operator and context (an error is shown in its line).
EOPND = ['0', '1', '5', '-5', '%7F', '%FF', '%7FFF', '%FFFF', '%8000', '%12345678', '%FFFFFFFF', "'A'", "'AB'", 'K', 'KN',
         'SIZEOF REC', 'back', 'fwd', 'xdat', 'other', '33', '16', '32']
EOPS = ['+', '-', '*', '/', 'MOD', 'SHL', 'SHR', 'LAND', 'LOR', 'LXOR', '=', '<>', '<', '>', '<=', '>=']
ECTX = [('b', 'ldb rl5,#(%s)'), ('w', 'ld r5,#(%s)'), ('l', 'ldl rr4,#(%s)'), ('a', 'ld r5,%s'), ('bv', 'wval %s')]
EHEAD = """CONSTANT
  K := 7
  KN := -3
TYPE
  REC RECORD [a b BYTE w WORD l LONG]
EXTERNAL
  xdat WORD
GLOBAL
  other WORD
"""


def expr_module(lines, head=''):
    return 't MODULE\n%s%sGLOBAL\ntproc PROCEDURE\nENTRY\nback:\n%s\nfwd:\n  ret\nEND tproc\nEND t\n' % (
        head, EHEAD, '\n'.join('  ' + l for l in lines))


def expr_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for k, op in enumerate(EOPS):
        for cn, form in ECTX:
            # a shift count beyond 40: the original shifts bit by bit as often as the count says (%FFFFFFFF: hours)
            lines = [form % ('%s %s %s' % (a, op, b)) for a in EOPND for b in EOPND
                     if op not in ('SHL', 'SHR') or b in ('0', '1', '5', '33', '16', '32', 'K', "'A'", 'SIZEOF REC')]
            yield ('expr_op%02d_%s' % (k, cn), {'t.s': expr_module(lines)}, step)
    for cn, form in ECTX:
        lines = [form % ('%s%s' % (u, a)) for u in ('-', '+', 'LNOT ', '- -', 'LNOT LNOT ', '-(', ) for a in EOPND
                 if u != '-('] + [form % ('-(%s)' % a) for a in EOPND]
        yield ('expr_unary_%s' % cn, {'t.s': expr_module(lines)}, step)
        # precedence: every pair of operators in a op1 b op2 c, and with parentheses
        lines = []
        for o1 in EOPS:
            for o2 in EOPS:
                lines += [form % ('7 %s 3 %s 2' % (o1, o2)), form % ('(7 %s 3) %s 2' % (o1, o2)),
                          form % ('7 %s (3 %s 2)' % (o1, o2))]
        yield ('expr_prec_%s' % cn, {'t.s': expr_module(lines)}, step)
    # labels and externals in address operands of each kind
    lines = []
    for a in ('back', 'fwd', 'xdat', 'other'):
        for off in ('', '+2', '-2', '+fwd-back', '-back+fwd', '*2', '+%10000'):
            lines += ['ld r5,%s%s' % (a, off), 'ld r5,%s%s(r3)' % (a, off), 'ld r5,#%s%s' % (a, off), 'jp %s%s' % (a, off),
                      'lda r5,%s%s' % (a, off)]
    yield ('expr_addr', {'t.s': expr_module(lines)}, step)
    lines = []
    for a in ('back', 'fwd', 'xdat', 'other', '%12345678', '5'):
        lines += ['ldl rr4,#SEG %s' % a, 'ld r5,#OFFSET %s' % a, 'ldb rl5,#SEG %s' % a, 'ld r5,#SEG %s' % a,
                  'ldl rr4,#%s' % a, 'ld r5,%s' % a, 'ld r5,<<5>>%s' % a, 'ld r5,|%s|' % a]
    yield ('expr_seg_ss', {'t.s': expr_module(lines, '$SEGMENTED\n')}, step)
    yield ('expr_seg_ns', {'t.s': expr_module(lines)}, step)



# group 4b: the expressions pass 1 evaluates itself (longmath.p, expr.p: execop, topisrel, samesect): CONSTANT, the size
# of an array, with every operator and operand of group 4; data labels of the module (dA dB, before and after)
# in differences and sums; the constants used in operands, so their values reach the object
def p1_module(consts, decls, body):
    return ('t MODULE\n%sCONSTANT\n%s%sGLOBAL\n%stproc PROCEDURE\nENTRY\nback:\n%s\nfwd:\n  ret\nEND tproc\n'
            'GLOBAL\n  dZ WORD\nEND t\n') % (
        EHEAD, ''.join('  %s\n' % c for c in consts), 'GLOBAL\n  dA WORD\n  dB ARRAY [3 WORD]\n',
        ''.join('  %s\n' % d for d in decls), '\n'.join('  ' + l for l in body))


P1OPND = [o for o in EOPND if o not in ('back', 'fwd')] + ['dA', 'dB', 'dZ', 'SIZEOF dB']


def p1_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for k, op in enumerate(EOPS):
        pairs = [(a, b) for a in P1OPND for b in P1OPND
                 if op not in ('SHL', 'SHR') or b in ('0', '1', '5', '33', '16', '32', 'K', "'A'", 'SIZEOF REC')]
        consts = ['c%03d := %s %s %s' % (n, a, op, b) for n, (a, b) in enumerate(pairs)]
        body = ['ldl rr4,#c%03d' % n for n in range(len(pairs))]
        yield ('p1_const_op%02d' % k, {'t.s': p1_module(consts, [], body)}, step)
        decls = ['a%03d ARRAY [%s %s %s BYTE]' % (n, a, op, b) for n, (a, b) in enumerate(pairs)]
        body = ['ld r5,#SIZEOF a%03d' % n for n in range(len(pairs))]
        yield ('p1_size_op%02d' % k, {'t.s': p1_module([], decls, body)}, step)
    consts = ['u%03d := %s%s' % (n, u, a) for n, (u, a) in
              enumerate((u, a) for u in ('-', '+', 'LNOT ', '- -', 'LNOT LNOT ') for a in P1OPND)]
    consts += ['p%03d := 7 %s 3 %s 2' % (n, o1, o2) for n, (o1, o2) in enumerate((x, y) for x in EOPS for y in EOPS)]
    consts += ['q%03d := (7 %s 3) %s 2' % (n, o1, o2) for n, (o1, o2) in enumerate((x, y) for x in EOPS for y in EOPS)]
    body = ['ldl rr4,#%s' % c.split()[0] for c in consts]
    yield ('p1_const_unary_prec', {'t.s': p1_module(consts, [], body)}, step)
    body = []	# $IF takes one name or constant (condval, direct.p): every operand, and one expression
    for a in P1OPND + ['1 + 1', 'c000']:
        body += ['$IF %s $THEN' % a, 'nop', '$ELSE', 'ld r0,r0', '$FI']
    yield ('p1_if_operands', {'t.s': p1_module(['c000 := 0'], [], body)}, step)
    # label arithmetic: the same section, other sections, externals
    consts = ['l%02d := %s' % (n, e) for n, e in enumerate(
        ['dB - dA', 'dA - dB', 'dZ - dA', 'dA + 2', 'dB - 2', 'dA - xdat', 'xdat - dA', 'xdat - xdat', 'dA + dB',
         'dA * 2', 'dA - other', 'other - dA', 'dZ - dB + 1', '(dB - dA) * 3', 'dA = dA', 'dA < dB', 'SIZEOF dB - 2'])]
    body = ['ldl rr4,#%s' % c.split()[0] for c in consts] + ['ld r5,%s' % c.split()[0] for c in consts]
    yield ('p1_labels', {'t.s': p1_module(consts, [], body)}, step)
    body = []
    for e in ('fwd - back', 'back - fwd', 'dA - back', 'fwd', 'back', 'dB - dA', 'dZ - dA', 'xdat'):
        body += ['$IF %s $THEN' % e, 'nop', '$ELSE', 'ld r0,r0', '$FI', 'ld r5,#%s' % e]
    yield ('p1_labels_code', {'t.s': p1_module([], [], body)}, step)
    # many open jumps in one section: pass 1 decides the jumps (jumpopt) when a section has more than %AF of them
    for n in (170, 176, 200, 400):
        body = ['jp lab%03d' % k for k in range(n)] + ['nop'] + ['lab%03d: nop' % k for k in range(n)]
        yield ('p1_jumps_%d' % n, {'t.s': expr_module(body)}, step)
        body = ['jr lab%03d' % k for k in range(n)] + ['lab%03d: nop' % k for k in range(n)]
        yield ('p1_jumps_jr_%d' % n, {'t.s': expr_module(body)}, step)
        body = ['lab%03d: nop' % k for k in range(n)] + ['jp lab%03d' % k for k in range(n)]
        yield ('p1_jumps_back_%d' % n, {'t.s': expr_module(body)}, step)
        body = ['lab%03d: jp lab%03d' % (k, n - 1 - k) for k in range(n)]
        yield ('p1_jumps_cross_%d' % n, {'t.s': expr_module(body)}, step)


# group 5: structured statements and directives. IF with every condition, with and without ELSE; the select IF reg
# CASE .. with byte, word and long registers and many and repeated values; DO with EXIT and REPEAT, FROM a label of an
# outer loop; nesting to depth 60; the mistakes (a missing FI or OD, EXIT outside a loop, an unknown label); every
# directive ($ABS, $REL, $SECTION, $SDEFAULT, $IF/$THEN/$ELSE/$FI, $LISTON/$LISTOFF, $PAGE, $EVEN, $CODE, $DATA, $BEX, $TTY,
# $SEGMENTED, $NONSEGMENTED) in code and data; BVAL, WVAL, LVAL; numbered labels ($1).
def stmt_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for seg in ('ns', 'ss'):
        head = '$SEGMENTED\n' if seg != 'ns' else ''
        for nm, ccs in (('ifcc', [c for c in CC if c not in ('f', 't')]), ('ifcc_ft', ['f', 't'])):
            body = []
            for c in ccs:
                body += ['IF %s THEN' % c, '  inc r3', 'FI', 'IF %s THEN' % c, '  inc r3', 'ELSE', '  dec r3', 'FI']
            yield ('stmt_%s_%s' % (seg, nm), {'t.s': module('t', body, head=head)}, step)
        for reg in ('rl5', 'r5', 'rr4', 'rh5', '@r5', 'r15'):
            for n in (1, 2, 8, 40, 130):
                body = ['IF %s' % reg] + sum([['CASE %d THEN' % k, '  inc r3,#%d' % (k % 16 + 1)] for k in range(n)], []) + \
                    ['CASE 1000 2000 %FFFF THEN', '  nop', 'CASE K K+1 THEN', '  nop', 'ELSE', '  dec r3', 'FI']
                yield ('stmt_%s_case_%s_%d' % (seg, reg.replace('@', 'i'), n),
                       {'t.s': module('t', body, head=head + 'CONSTANT\nK := 7\n')}, step)
        body = ['IF r5', 'CASE 1 THEN', 'CASE 1 THEN', '  nop', 'FI', 'IF r5', 'ELSE', '  nop', 'FI', 'IF rl5', 'CASE 300 THEN',
                'FI', 'IF r5', 'CASE ext THEN', 'FI', 'IF r5', 'CASE fwdlab THEN', 'FI', 'fwdlab:']
        yield ('stmt_%s_case_odd' % seg, {'t.s': module('t', body, head=head)}, step)
        body = ['outer: DO', '  inner: DO', '    IF z THEN EXIT FROM outer FI', '    IF c THEN REPEAT FROM outer FI',
                '    IF nc THEN EXIT FI', '    IF ov THEN REPEAT FI', '    EXIT FROM inner', '    REPEAT FROM inner', '  OD',
                '  EXIT', 'OD', 'DO', 'OD', 'DO', '  EXIT', 'OD', 'DO', '  REPEAT', 'OD']
        yield ('stmt_%s_do' % seg, {'t.s': module('t', body, head=head)}, step)
        for depth in (5, 20, 40, 60):
            body = ['IF z THEN'] * depth + ['nop'] + ['FI'] * depth
            yield ('stmt_%s_nestif_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
            body = ['DO'] * depth + ['EXIT'] + ['OD'] * depth
            yield ('stmt_%s_nestdo_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
            body = sum([['l%d: DO' % k] for k in range(depth)], []) + ['EXIT FROM l0', 'REPEAT FROM l%d' % (depth // 2)] + \
                ['OD'] * depth
            yield ('stmt_%s_nestfrom_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
            body = sum([['IF r%d' % (k % 14 + 1), 'CASE %d THEN' % k] for k in range(depth)], []) + ['nop'] + ['FI'] * depth
            yield ('stmt_%s_nestcase_%d' % (seg, depth), {'t.s': module('t', body, head=head)}, step)
    bad = {
        'nofi': ['IF z THEN', 'nop'], 'nood': ['DO', 'nop'], 'extrafi': ['nop', 'FI'], 'extraod': ['OD'],
        'exitout': ['EXIT'], 'repeatout': ['REPEAT'], 'fromunknown': ['DO', 'EXIT FROM nolab', 'OD'],
        'fromnotloop': ['lab:', 'DO', 'EXIT FROM lab', 'OD'], 'elsetwice': ['IF z THEN', 'ELSE', 'ELSE', 'FI'],
        'casenoif': ['CASE 1 THEN', 'nop'], 'thennoif': ['THEN'], 'ifnothen': ['IF z', 'nop', 'FI'],
        'ifbadcc': ['IF q THEN', 'FI'], 'odfi': ['DO', 'IF z THEN', 'OD', 'FI'],
    }
    for name, body in sorted(bad.items()):
        yield ('stmt_bad_%s' % name, {'t.s': module('t', body)}, step)
    # directives
    dirs = {
        'abs': ['$ABS', 'nop', '$ABS %100', 'nop', '$REL', 'nop', '$REL %20', 'nop', '$ABS K', 'nop', '$REL'],
        'section': ['$SECTION s1', 'nop', '$SECTION s2', 'nop', '$SECTION s1', 'nop', '$SDEFAULT', 'nop'],
        'cond': ['$IF 1 $THEN', 'nop', '$ELSE', 'inc r3', '$FI', '$IF 0 $THEN', 'nop', '$ELSE', 'inc r3', '$FI',
                 '$IF K = 7 $THEN', '$IF K > 8 $THEN', 'nop', '$FI', '$FI', '$IF 0 $THEN', '$IF 1 $THEN', 'nop', '$ELSE',
                 'nop', '$FI', '$FI'],
        'list': ['$LISTOFF', 'nop', 'nop', '$LISTON', 'nop', '$PAGE', 'nop', '$TTY', 'nop', '$BEX', 'nop'],
        'even': ['bval 1', '$EVEN', 'nop', 'bval 1', 'bval 2', '$EVEN', 'nop'],
        'codedata': ['$DATA', 'nop', '$CODE', 'nop'],
        'segswitch': ['$SEGMENTED', 'ld r5,ext', 'call ext', '$NONSEGMENTED', 'ld r5,ext', 'call ext'],
        'vals': ['bval 1', 'bval %FF', 'bval -1', 'bval 256', 'wval 1', 'wval %FFFF', 'wval -1', 'wval %10000', 'lval 1',
                 'lval %FFFFFFFF', 'lval -1', 'bval K', 'wval ext', 'lval ext', 'wval fwd', 'lval fwd', 'bval fwd', 'fwd:'],
        'numlabels': ['$1:', 'jr $2', '$2:', 'jr $1', 'DO', '$3: nop', 'OD'],
        'condbad': ['$IF 1 $THEN', 'nop', '$ELSE', '$ELSE', '$FI', '$FI', '$THEN', '$IF ext $THEN', '$FI'],
        'unknown': ['$FOO', '$', '$ABS ext', '$SECTION', '$REL fwd', 'fwd:'],
    }
    for name, body in sorted(dirs.items()):
        yield ('dir_%s' % name, {'t.s': module('t', body, head='CONSTANT\nK := 7\nEXTERNAL\next WORD\n')}, step)
    # directives outside a procedure: around declarations
    src = ('t MODULE\n$SECTION d1\nGLOBAL\n  a WORD := 1\n$ABS %200\n  b WORD := 2\n$REL\n$SDEFAULT\n  c WORD := 3\n'
           '$IF 0 $THEN\n  d WORD\n$ELSE\n  e WORD\n$FI\n$EVEN\n  f BYTE\n$LISTOFF\n  g BYTE\n$LISTON\n  h WORD\n'
           'tproc PROCEDURE\nENTRY\n  ld r5,a\n  ld r5,b\n  ld r5,e\n  ret\nEND tproc\nEND t\n')
    yield ('dir_data', {'t.s': src}, step)



# group 6: the options. Every generated case again with -z (zobj by /lib/asz2); the options one by one and together on
# a small module and on its errors: -l (t.l), -p (the listing on stdout), -f (EPU instructions), -u, -o; without -o as
# calls the loader (a.out, t.out with -z); unknown options, no file, a missing or unreadable file, names of every length
# (the listing name is the source name with .l), a source without .s, two sources.
SMALL = module('t', ['ld r5,#1', 'call ext', 'ld r5,dat', 'ret'], head='EXTERNAL\next PROCEDURE\nGLOBAL\n  dat WORD := 5\n')
SMALLERR = module('t', ['ld r5,#1', 'call undef', 'ld r99,dat', 'ret'], head='GLOBAL\n  dat WORD := 5\n')
EPU = module('t', ['fadd f0,f1', 'fld f2,@r3', 'fldctl fflags,r4', 'fcp f0,f1', 'fsqr f1,f2', 'ret'])


def opt_cases():
    for name, files, text in OPTS:
        yield name, files, text


OPTS = []
for _o in ('', '-u', '-l', '-p', '-f', '-z', '-u -l', '-u -p', '-u -l -p', '-u -z -l', '-u -z -p', '-u -f -l', '-l -u',
           '-ul', '-u -u', '-x', '-o', '-u -o x.o', '-u -z -o x.o'):
    _n = _o.replace('-', '').replace(' ', '_') or 'none'
    for _src, _sn in ((SMALL, 'ok'), (SMALLERR, 'err'), (EPU, 'epu')):
        _step = 'step: as %s t.s\n' % _o if '-o' in _o else 'step: as %s -o t.o t.s\n' % _o
        OPTS.append(('opt_%s_%s' % (_n, _sn), {'t.s': _src}, _step))
    OPTS.append(('opt_%s_ld' % _n, {'t.s': SMALL.replace('call ext', 'nop')},
                 'step: as %s t.s\n' % _o.replace('-o', '').replace('x.o', '')))
OPTS += [
    ('opt_nofile', {'t.s': SMALL}, 'step: as\n'),
    ('opt_nofile_u', {'t.s': SMALL}, 'step: as -u\n'),
    ('opt_missing', {'t.s': SMALL}, 'step: as -u -o t.o nosuch.s\n'),
    ('opt_unreadable', {'t.s': SMALL}, 'host: chmod 0 t.s\nstep: as -u -o t.o t.s\nhost: chmod 644 t.s\n'),
    ('opt_nosuffix', {'t': SMALL}, 'step: as -u -l -o t.o t\n'),
    ('opt_othersuffix', {'t.x': SMALL}, 'step: as -u -l -o t.o t.x\n'),
    ('opt_two', {'t.s': SMALL, 'u.s': SMALL.replace('t MODULE', 'u MODULE').replace('END t', 'END u')},
     'step: as -u -o t.o t.s u.s\n'),
    ('opt_dir', {'t.s': SMALL}, 'host: mkdir d.s\nstep: as -u -o t.o d.s\n'),
    ('opt_outdir', {'t.s': SMALL}, 'host: mkdir o.o\nstep: as -u -o o.o t.s\n'),
    ('opt_empty', {'t.s': ''}, 'step: as -u -l -o t.o t.s\n'),
    ('opt_nomodule', {'t.s': 'nop\n'}, 'step: as -u -l -o t.o t.s\n'),
]
for _k in range(1, 16):
    _f = ('n' * _k) + '.s'
    OPTS.append(('opt_name%02d' % _k, {_f: SMALL}, 'step: as -u -l -o t.o %s\n' % _f))
    OPTS.append(('opt_name%02d_z' % _k, {_f: SMALL}, 'step: as -u -z -o t.o %s\n' % _f))


def zvariants(gen):
    """every case, and again with -z"""
    for name, files, text in gen:
        yield name, files, text
        if 'as -u' in text and '-z' not in text:
            yield name + '_z', files, text.replace('as -u', 'as -u -z', 1)



# group 7: errors. A case per suspected cause of every error number of the sources (error, eolerror, saverror of pass 1
# and pass 2), the limits included (a full symbol table, a full hash, long names, strings and lines, deep parentheses).
EHEAD7 = """CONSTANT
  K := 7
TYPE
  REC RECORD [a b BYTE w WORD]
EXTERNAL
  ext WORD
GLOBAL
  wv WORD
  arr ARRAY [4 WORD]
  arr2 ARRAY [2 3 BYTE]
  rec REC
"""


def err_module(body, decls=''):
    return 't MODULE\n%s%sGLOBAL\ntproc PROCEDURE\nENTRY\n%s\n  ret\nEND tproc\nEND t\n' % (
        EHEAD7, decls, '\n'.join('  ' + l for l in body))


ERRS = {
    'badchar': (['ld r5,#1 @@', 'ld r5,#1 `', 'ld r5,#1 {', 'ld r5,#1 \x01', 'ld r5,#1 \x7f', 'ld r5,#1 ~'], ''),
    'radix': (['ld r5,#%(17)10', 'ld r5,#%(2)102', 'ld r5,#%(1)0', 'ld r5,#%(0)0', 'ld r5,#%(16)FF', 'ld r5,#%(8)777',
               'ld r5,#%(36)Z', 'ld r5,#%()1', 'ld r5,#%(2', 'ld r5,#%G'], ''),
    'bignum': (['ldl rr4,#4294967296', 'ldl rr4,#99999999999', 'ldl rr4,#%123456789', 'ld r5,#123456'], ''),
    'strings': (["ld r5,#'%q'", "ld r5,#'%G1'", "ld r5,#'%(300)'", "ld r5,#'%", "ld r5,#'abc", "ld r5,#''", "ld r5,#'%%%'",
                 "ld r5,#'%R%L%T%P%Q%%'", "ld r5,#'%41'", "ld r5,#'ABC'"], ''),
    'paren': (['ld r5,#(3+4', 'ld r5,arr(r3', 'ld r5,#((1)', 'ld r5,#)', 'ld r5,arr[1', 'ld r5,arr[', 'ld r5,#arr[]',
               'ld r5,rec.', 'ld r5,rec.zz', 'ld r5,wv[1]', 'ld r5,arr[1 2]', 'ld r5,arr2[1]', 'ld r5,arr2[1 2 3]',
               'ld r5,rec[1]', 'ld r5,arr.a'], ''),
    'sizeof': (['ld r5,#SIZEOF 5', 'ld r5,#SIZEOF wv', 'ld r5,#SIZEOF [', 'ld r5,#SIZEOF ]', 'ld r5,#SIZEOF', 'ld r5,#SIZEOF K',
                'ld r5,#SIZEOF ext'], ''),
    'operand': (['ld r5,#', 'ld r5,', 'ld r5', 'ld r5,@', 'ld r5,@r0', 'ld ,r5', 'ld r5,r6,r7', 'ld r5,#1,', 'ld r5,(r3)',
                 'ld r5,arr(r0)', 'ld r5,r3(#2)', 'ld r5,r3(r4)', 'ld r5,rr3', 'ldl rr3,rr4', 'ld r16,r5', 'ld r5,#K K'], ''),
    'select': (['IF rq0 CASE 1 THEN', 'FI', 'IF rr4', 'CASE 1 THEN', 'FI', 'IF @rr4', 'CASE 1 THEN', 'FI', 'IF #3', 'CASE 1 THEN',
                'FI', 'IF wv', 'CASE 1 THEN', 'FI', 'IF fcw', 'CASE 1 THEN', 'FI'], ''),
    'arraytype': ([], '  a1 ARRAY [4 WORD\n  a2 ARRAY [4 * WORD]\n  a3 ARRAY [* ARRAY [* BYTE]] := [\'ab\']\n'
                      '  a4 RECORD [f ARRAY [* BYTE]] := [\'ab\']\n  a5 ARRAY [0 WORD]\n  a6 ARRAY [-1 WORD]\n'
                      '  a7 ARRAY [ext WORD]\n  a8 ARRAY [4]\n  a9 RECORD [f WORD\n  a10 RECORD []\n'
                      '  a11 ARRAY [* WORD]\n  a12 ARRAY [70000 WORD]\n  a13 ARRAY [2 2 2 2 2 2 2 2 2 BYTE]\n'),
    'constdec': ([], 'CONSTANT\n  c1 := ext\n  c2 := fwdl\n  c3 WORD\n  c4 :=\n  c5 := wv\n  K := 8\n  c6 := c6 + 1\n'),
    'redecl': (['ld r5,wv'], '  wv WORD\n  arr BYTE\nTYPE\n  REC WORD\n  WORD BYTE\nGLOBAL\n  K WORD\n  ext WORD\n'),
    'strinit': ([], "  s1 ARRAY [3 BYTE] := 'abcdef'\n  s2 ARRAY [3 WORD] := 'ab'\n  s3 WORD := 'abc'\n"
                    "  s4 BYTE := 'ab'\n  s5 ARRAY [2 REC] := 'ab'\n  s6 LONG := 'abcde'\n"),
    'procdef': ([], '  p2 PROCEDURE\n  p3 PROCEDURE\n  ENTRY\n  END p4\n  p5 PROCEDURE\n  LOCAL\n  x WORD := 1\n  ENTRY\n'
                    '  END p5\n  tproc PROCEDURE\n  ENTRY\n  END tproc\n'),
    'section': (['$SECTION 5', '$SECTION wv', '$SECTION ext', '$SECTION K', '$SECTION tproc', '$SECTION s1', '$ABS fwdl',
                 '$IF fwdl $THEN', '$FI', '$IF ext $THEN', '$FI', '$IF wv $THEN', '$FI', '$REL ext', 'fwdl:'], ''),
    'datastmt': ([], '  bval 1\n  wval 2\n  lval 3\n'),
    'longtok': (['ld r5,#' + 'a' * 300, 'ld r5,#' + '1' * 300, "ld r5,#'" + 'x' * 300 + "'", 'l' + 'b' * 200 + ':',
                 'ld r5,#' + '+'.join(['1'] * 200), 'ld r5,#' + '(' * 60 + '1' + ')' * 60,
                 'ld r5,#' + '-' * 100 + '1'], ''),
    'endname': (['nop'], ''),
    'nested_ext': (['ld r5,ext[1]', 'ld r5,ext.a', 'ld r5,#SIZEOF ext', 'jp wv', 'call arr', 'jr ext', 'djnz r3,ext',
                    'calr wv', 'ldr r5,ext', 'callr wv'], ''),
    # the errors no other case gives, from the condition at each call in the source (1, 11, 43, 82, 171, 172, 183,
    # 186, 236, 242; 72 below); 33, 71, 180, 181, 229 are not reachable (KNOWLEDGE.md, quirks of /bin/as)
    'adjacent': (["ld r5,wv%", "ld r5,wv'a'", "ld r5,#'ab'x", "ld r5,#'ab'5", "ld r5,#1 ^"], ''),
    'typehead': ([], '  a1 ARRAY 4 WORD\n  a2 ARRAY (4 WORD)\n  r1 RECORD a WORD\n'),
    'typeinit': ([], 'TYPE\n  T1 WORD := 1\n  T2 ARRAY [2 WORD] := [1 2]\nGLOBAL\n'),
    'ifcond': (['$IF REC $THEN', '$FI', '$IF $LISTON $THEN', '$FI', '$IF ARRAY $THEN', '$FI', '$IF r3 $THEN', '$FI',
                '$IF tproc $THEN', '$FI'], ''),
    'segaddr': (['$SEGMENTED', 'ld r5,|ext', 'ld r5,|ext+2', 'ld r5,|ext(r3)', 'ld r5,#|ext', 'ld r5,|ext|(r3)',
                 'ld r5,<<3 5', 'ld r5,<<3>5', 'ld r5,<<3>>5'], ''),
    'sections': ([l for k in range(16) for l in ('$SECTION s%02d' % k, 'nop')], ''),
    # pass 2 (ofilerr, sout.p): code in a section of kind 2 (its name ends in _B) 84; the offset of a short segmented
    # external above %FF 226; 227 (an external above number 4095) is not reachable: the symbol table is full first
    'bsssect': (['$SECTION d_b', 'nop', 'wval 1', 'bval 1', '$SECTION d_B', 'lval 1', 'ld r5,#1'], ''),
    'segshort': (['$SEGMENTED', 'ld r5,|ext+%FF|', 'ld r5,|ext+%100|', 'ld r5,|ext+300|', 'ld r5,|ext+%10000|',
                  'ld r5,|ext-1|', 'ldl rr4,|ext+%100|'], ''),
    'exprdepth': ([], ''.join('CONSTANT\n  c%d := %s\nGLOBAL\n  a%d ARRAY [%s WORD]\n' % (n, '1+(' * n + '1' + ')' * n,
                                                                                    n, '1+(' * n + '1' + ')' * n)
                              for n in (9, 10, 11))),
}


def err_cases():
    step = 'step: as -u -l -o t.o t.s\n'
    for name, (body, decls) in sorted(ERRS.items()):
        yield ('err_%s' % name, {'t.s': err_module(body, decls)}, step)
        for k, line in enumerate(body):	# each line alone: the error it gives without the others
            yield ('err_%s_%02d' % (name, k), {'t.s': err_module([line], decls)}, step)
    yield ('err_endname_wrong', {'t.s': err_module(['nop']).replace('END tproc', 'END other')}, step)
    yield ('err_endmodule_wrong', {'t.s': err_module(['nop']).replace('END t\n', 'END u\n')}, step)
    yield ('err_noend', {'t.s': err_module(['nop']).replace('END t\n', '')}, step)
    yield ('err_after_end', {'t.s': err_module(['nop']) + 'nop\nx WORD\n'}, step)
    yield ('err_nested_proc', {'t.s': err_module(['q PROCEDURE', 'ENTRY', 'END q'])}, step)
    yield ('err_endname_number', {'t.s': err_module(['nop']).replace('END tproc', 'END 5')}, step)
    for n in (20, 21, 25):	# an external declared again: its old size in a table of 20 records per declaration
        names = ' '.join('e%02d' % k for k in range(n))
        for scope in ('GLOBAL', 'EXTERNAL', 'INTERNAL'):
            yield ('err_extagain_%s_%d' % (scope.lower(), n),
                   {'t.s': err_module(['nop'], 'EXTERNAL\n  %s WORD\n%s\n  %s WORD\n' % (names, scope, names))}, step)
    # limits: many names (symbol table and hash), many labels, a long module
    for n in (500, 1000, 2000, 2100, 3000, 5000):
        decls = ''.join('  n%04d WORD\n' % k for k in range(n))
        yield ('limit_names_%d' % n, {'t.s': err_module(['ld r5,n0000'], decls)}, step)
    for n in (500, 1000, 2000):
        body = ['lb%04d: nop' % k for k in range(n)] + ['jp lb0000']
        yield ('limit_labels_%d' % n, {'t.s': err_module(body)}, step)
    for n in (100, 300, 600):
        decls = ''.join('  nm%03d%s WORD\n' % (k, 'x' * 100) for k in range(n))
        yield ('limit_longnames_%d' % n, {'t.s': err_module(['nop'], decls)}, step)
    yield ('limit_bigmodule', {'t.s': err_module(['ld r5,#%d' % (k % 7) for k in range(16000)])}, step)



def cases():
    yield from zvariants(op_cases())
    yield from zvariants(rel_cases())
    yield from zvariants(decl_cases())
    yield from zvariants(expr_cases())
    yield from zvariants(p1_cases())
    yield from zvariants(stmt_cases())
    yield from opt_cases()
    yield from zvariants(err_cases())
