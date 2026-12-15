"""Corpus of plzsys (host/recon/corpusrun.py; increment 170, step 4.5): the original /usr/bin/plzsys against the build
of src/cmd/plz/sys and the C99 port (host/PLZ/sys, `make -C host plz`; its fixes: plzhost.py). It covers the language as
completely as it can;
nothing is random. Compared are the Z code (t.z), the listing (-l) and the list of errors (-e). The cases:
  the modules of plzgen.py (its groups: the comment there), with and without the symbols for the debugger
  err_*         its modules with errors, every error number the compiler gives for a source (not reached: below)
  cat_*         the modules of the pattern catalogue (host/recon/plzcat.d) with every target and option
  tree_PATH     every PLZ/SYS source of src/ (the assembler, plzsys and plzcg themselves), behind /lib/cpp where it has
                lines of cpp
  the cases of tests.txt (host/recon/casefile.py): options, files, what does not depend on a module
Not in the corpus: more than 1024 names in a module (the hash table is full, the original does not end) and IF with about
150 CASE values and more (the stack of the CASE values runs into the code buffer: the original goes on with overwritten
memory; host/KNOWLEDGE.md, quirks). Error numbers no case gives: 12, 45, 131, 152, 153, 161, 228, 231, 236, 238, 241 to
251 and 253 to 255 (most are checks of the compiler itself).
How much of the original the corpus reaches: compare/plzsys/cover.sh."""
import functools
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
sys.path.insert(0, HERE)
import casefile  # noqa: E402
import plzgen  # noqa: E402
import plzhost  # noqa: E402

NAME = 'plzsys'
ORIG = 'usr/bin/plzsys'
PROG = 'plzsys'
# host: the C99 port (host/PLZ/sys), which has fixes the original does not: plzhost.py says which differences are theirs
CANDIDATES = {'wega': 'src/cmd/plz/sys/build/plzsys', 'host': 'host/PLZ/sys/plzsys'}
TIMEOUT = 120


DEPENDS = {'host': ['compare/plzsys/plzhost.py']}	# the rules belong to the key of the stored results
host_keep = plzhost.keep
host_fixed = plzhost.sys_fixed


def files(text, name='t.p'):
    return functools.partial(casefile.prepare, ((name, text),))


def generate(g):
    for name, text in list(plzgen.modules()) + list(plzgen.cgerrors()):
        yield g.case(None, files(text), 'step: plzsys -l -e t.p\nstep: plzsys -nd -nc -o u.z t.p\n', name=name, sources=[])
    for name, text in plzgen.errors():
        yield g.case(None, files(text), 'step: plzsys -l -e t.p\n', name=name, sources=[])
    for name, p in plzgen.catalogue():
        for t in ('u80', 'u8000s', 'u8000ns'):
            yield g.case(p, plzgen.prepare_src, 'step: plzsys -t %s -l -e t.p\nstep: plzsys -t %s -nd t.p\nstep: plzsys -t %s -nc -o v.z t.p\n' % (t, t, t),
                         name='cat_%s_%s' % (name, t), sources=[p])
    for name, p in plzgen.tree():
        pre = 'step: /lib/cpp -P src.p t.p\n' if plzgen.has_cpp(p) else ''
        yield g.case(p, plzgen.prepare_cpp if pre else plzgen.prepare_src, pre + 'step: plzsys -l -e t.p\n', name='tree_' + name, sources=[p])
    yield from casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'plzsys -l -e t.p', first='t.p')
