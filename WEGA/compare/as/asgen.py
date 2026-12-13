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


def cases():
    yield from op_cases()
