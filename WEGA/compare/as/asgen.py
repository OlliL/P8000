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



def cases():
    yield from op_cases()
    yield from rel_cases()
