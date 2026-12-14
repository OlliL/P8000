"""Corpus of as (host/recon/corpusrun.py; increment 170, step 3.4): the original /bin/as with its pass 2 (/lib/as2,
/lib/as2d, /lib/asz2, /lib/asz2d) against the build of src/cmd/plz/asm (its pass 2 at the same places: COMPANIONS) and
against plzasmz8000, the C99 port (host/PLZ, `make -C host plz`; the ovl_ cases not: NATIVE_NA). The
acceptance test of a later C99 version, so it covers the language and the behaviour as completely as it can (owner
2026-12-13); nothing is random. The cases:
  the generated cases of asgen.py, by group (the comment of each group there): op, opblk (instructions), rel, jpr,
                ext, undef (jumps and labels), decl, expr, p1 (what pass 1 evaluates, the sizing of JPR and CALLR), epu,
                stmt, dir, opt, io, src (options, files, forms of the source), err, limit, comments; most also with -z
  tree_PATH     every PLZ/ASM source of src/ (a MODULE in a .s file; build directories left out) as t.s, with -l and
                with -z: what real modules use, besides the generated cases
  the cases of tests.txt (host/recon/casefile.py): written by hand
Not in the corpus: what depends on the layout of the build (the room left for the symbols and the jump table at the
edge: the shipped build has its bss higher), a wrong escape at the line end (the original loops without end), a
directory as the source (its inode numbers), the read and write errors of the files (owner 2026-12-14), `$SECTION 5`
(the original writes the section into the symbol NIL, over the data of the overlay loader: its result depends on the
layout; the shipped build gives errors 99 and 91, host/increments/170-plz.md 3.5.9).
How much of the original the corpus reaches: run it with Z8K_COVER=FILE and --show (only the original), then
host/tools/execcov.py (README.md of this directory)."""
import functools
import os
import re
import shutil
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
CANDIDATES = {'wega': B + 'as', 'host': 'host/PLZ/z8000/plzasm/plzasmz8000'}
# the files of pass 2 come from the directory of the candidate: CORPUS_BIN_WEGA=DIR/as (a shipped build elsewhere,
# host/increments/170-plz.md 3.5) takes DIR/as2 ...
_BD = os.path.dirname(os.environ['CORPUS_BIN_WEGA']) + '/' if os.environ.get('CORPUS_BIN_WEGA') else B
COMPANIONS = {'wega': {'lib/as2': _BD + 'as2', 'lib/as2d': _BD + 'as2d', 'lib/asz2': _BD + 'asz2', 'lib/asz2d': _BD + 'asz2d'}}
TIMEOUT = 120
# plzasmz8000 (host/PLZ) has pass 2 linked in: the cases that remove or replace the overlay files of the tree are not for it
NATIVE_NA = ['ovl_*']
ROOT_WRITES = ['lib/as2', 'lib/as2d', 'lib/asz2', 'lib/asz2d']	# the ovl_ cases remove or replace the files of pass 2


SRC = os.path.normpath(os.path.join(HERE, '..', '..', 'src'))
MODULE_RE = re.compile(rb'^\s*\w+\s+module\b', re.I | re.M)


def tree_sources():
    """the PLZ/ASM sources of src/: a .s file with a MODULE line, not in a build directory"""
    out = []
    for d, dirs, files in os.walk(SRC):
        dirs[:] = sorted(x for x in dirs if x != 'build')
        for f in sorted(files):
            if f.endswith('.s'):
                p = os.path.join(d, f)
                with open(p, 'rb') as fh:
                    if MODULE_RE.search(fh.read()):
                        out.append(p)
    return out


# the sources the Makefiles assemble with -f (the floating point of libc and libm)
FLOAT = ('atof.s', 'ecvt.s', 'pow10.s', 'fputil.s', 'sfputil.s')


CPP_RE = re.compile(rb'^#', re.M)


def cpp_tree(p):
    """a source with lines of cpp (#ifdef SHIPPED): as gets what /lib/cpp -P gives (plz/asm/Makefile)"""
    with open(p, 'rb') as fh:
        return bool(CPP_RE.search(fh.read()))


def prepare_tree(src, work):
    shutil.copyfile(src, os.path.join(work, 't.s'))
    return True


def prepare_tree_cpp(src, work):
    """the source as src.s for the step of cpp (a function of its own: the store keys a prepared directory by its name)"""
    shutil.copyfile(src, os.path.join(work, 'src.s'))
    return True


def generate(g):
    for name, files, text in asgen.cases():
        yield g.case(None, functools.partial(casefile.prepare, tuple(sorted(files.items()))), text, name=name, sources=[])
    for p in tree_sources():
        name = 'tree_' + os.path.relpath(p, SRC).replace('/', '_')
        f = ' -f' if os.path.basename(p) in FLOAT else ''
        pre = 'step: /lib/cpp -P src.s t.s\n' if cpp_tree(p) else ''	# without -D: the byte-identical build
        yield g.case(p, prepare_tree_cpp if pre else prepare_tree, pre + 'step: as -u%s -l -o t.o t.s\nstep: as -u%s -z -o z.o t.s\n' % (f, f),
                     name=name, sources=[p])
    yield from casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'as -u -o t.o t.s', first='t.s')
    # bytes of %80 and more (mkhigh.py writes high.txt: the fixed: lines from the original alone)
    yield from casefile.generate(g, os.path.join(HERE, 'high.txt'), 'as -u -l -o t.o t.s', first='t.s')
    # SHL and SHR at every count (mkshift.py writes shift.txt: the fixed: lines from the original and a model)
    yield from casefile.generate(g, os.path.join(HERE, 'shift.txt'), 'as -u -l -o t.o t.s', first='t.s')
    # / and MOD by 2 ** 31 and more (mkdiv.py writes div.txt: the fixed: lines from the original and a model)
    yield from casefile.generate(g, os.path.join(HERE, 'div.txt'), 'as -u -l -o t.o t.s', first='t.s')
    # the cases whose original overflows its stack (mknest.py writes nest.txt: the result of the original with getmem
    # turned, asgen.NEST)
    yield from casefile.generate(g, os.path.join(HERE, 'nest.txt'), 'as -u -l -o t.o t.s', first='t.s')
