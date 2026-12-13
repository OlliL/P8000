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



def cases():
    yield from op_cases()
    yield from rel_cases()
    yield from decl_cases()
