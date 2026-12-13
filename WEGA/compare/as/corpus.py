"""Corpus of as (host/recon/corpusrun.py; increment 170, step 3.4): the original /bin/as with its pass 2 (/lib/as2,
/lib/as2d, /lib/asz2, /lib/asz2d) against the build of src/cmd/plz/asm (its pass 2 at the same places: COMPANIONS). The
acceptance test of a later C99 version, so it covers the language and the behaviour as completely as it can (owner
2026-12-13); nothing is random. The cases:
  op_MODE_K     block K of the instructions host/tools/z8k.py decodes (compare/cas/test/casgen.py), each written as
                PLZ/ASM and assembled: MODE ns (nonsegmented)
  the cases of tests.txt (host/recon/casefile.py): written by hand
How much of the original the corpus reaches: run it with Z8K_COVER=FILE and --show (only the original), then
host/tools/execcov.py (README.md of this directory)."""
import functools
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
sys.path.insert(0, HERE)
import casefile  # noqa: E402
import asgen  # noqa: E402

NAME = 'as'
ORIG = 'bin/as'
PROG = 'as'
B = 'src/cmd/plz/asm/build/'
CANDIDATES = {'wega': B + 'as'}
COMPANIONS = {'wega': {'lib/as2': B + 'as2', 'lib/as2d': B + 'as2d', 'lib/asz2': B + 'asz2', 'lib/asz2d': B + 'asz2d'}}
TIMEOUT = 120


def generate(g):
    for name, files, text in asgen.cases():
        yield g.case(None, functools.partial(casefile.prepare, tuple(sorted(files.items()))), text, name=name, sources=[])
    yield from casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'as -u -o t.o t.s', first='t.s')
