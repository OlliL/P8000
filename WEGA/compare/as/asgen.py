"""The generated cases of the corpus of as (compare/as/corpus.py): asgen.cases() gives (name, {file: text}, case text).
Nothing is random: the same cases every time."""
import functools
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'tools'))
sys.path.insert(0, os.path.join(HERE, '..', 'cas', 'test'))

BLOCK = 2000


def module(name, body, procs='tproc'):
    """a module with one procedure holding the lines of body"""
    return '%s MODULE\nGLOBAL\n%s PROCEDURE\nENTRY\n%s\nEND %s\nEND %s\n' % (
        name, procs, '\n'.join('\t' + l for l in body), procs, name)


@functools.lru_cache(maxsize=None)
def _ops(mode):
    import casgen
    return [o[1] for o in casgen.opcodes(mode)]


def op_cases():
    ops = _ops('ns')
    for k in range(0, len(ops), BLOCK):
        yield ('op_ns_%02d' % (k // BLOCK), {'t.s': module('t', ops[k:k + BLOCK])},
               'step: as -u -o t.o t.s\n')


def cases():
    yield from op_cases()
