"""Corpus of plzcg (host/recon/corpusrun.py; increment 170, step 4.5): the original /usr/bin/plzcg with its passes
(/usr/lib/plzcg2, plzcg2d, plzcg3, plzcg3d) against the build of src/cmd/plz/cg (its passes at the same places:
COMPANIONS). Nothing is random. The Z code of the cases comes from the original plzsys, for the Z8002 (n.z) and the Z8001
(s.z); compared are the object (zobj), the listing with the instructions (-l) and the messages. The cases:
  the modules of compare/plzsys/plzgen.py that plzsys accepts; cg_* those plzcg ends with an error for
  err_*         the modules of its error groups that plzsys accepts after all
  cat_*         the modules of the pattern catalogue (host/recon/plzcat.d) with every option, also the trees (-t)
  tree_PATH     every PLZ/SYS source of src/
  the cases of tests.txt (host/recon/casefile.py): options, files, damaged Z code
The listing has the date: the cases run at a fixed time. How much of the original the corpus reaches:
compare/plzsys/cover.sh plzcg."""
import functools
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', 'host', 'recon'))
sys.path.insert(0, os.path.join(HERE, '..', 'plzsys'))
import casefile  # noqa: E402
import corpusc  # noqa: E402
import plzgen  # noqa: E402
import plzhost  # noqa: E402

NAME = 'plzcg'
ORIG = 'usr/bin/plzcg'
PROG = 'plzcg'
B = 'src/cmd/plz/cg/build/'
# host: the C99 port (host/PLZ/z8000/plzcg), the passes in one program, with fixes the original does not have: compare/plzsys/plzhost.py
CANDIDATES = {'wega': B + 'plzcg', 'host': 'host/PLZ/z8000/plzcg/plzcgz8000'}
HOST_ENV = {'SOURCE_DATE_EPOCH': '400003600'}	# the date of the listing is UTC then: the time of TIME in its zone
# the passes come from the directory of the candidate: CORPUS_BIN_WEGA=DIR/plzcg takes DIR/plzcg2 ...
_BD = os.path.dirname(os.environ['CORPUS_BIN_WEGA']) + '/' if os.environ.get('CORPUS_BIN_WEGA') else B
COMPANIONS = {'wega': dict(('usr/lib/' + f, _BD + f) for f in ('plzcg2', 'plzcg2d', 'plzcg3', 'plzcg3d'))}
TIMEOUT = 120
# ctime of the original (V7) takes the time zone of the kernel (MET), that of the shipped libc the variable TZ
TIME = 'machine: time 400000000\nenv: TZ=MET-1\n'


def zcode(work):
    """n.z and s.z from t.p by the original plzsys; None: it does not accept the module"""
    for t, o in (('u8000ns', 'n.z'), ('u8000s', 's.z')):
        if corpusc.run(['/usr/bin/plzsys', '-t', t, '-o', o, 't.p'], work).returncode:
            return None
    os.unlink(os.path.join(work, 't.p'))
    return True


def prepare_text(text, src, work):
    with open(os.path.join(work, 't.p'), 'w', encoding='latin-1') as fh:
        fh.write(text)
    return zcode(work)


def prepare_file(src, work):
    if plzgen.has_cpp(src):
        plzgen.prepare_cpp(src, work)
        if corpusc.run(['/lib/cpp', '-P', 'src.p', 't.p'], work).returncode:
            return None
        os.unlink(os.path.join(work, 'src.p'))
    else:
        plzgen.prepare_src(src, work)
    return zcode(work)


NODE = re.compile(rb'(^|[\r\n])[0-9A-F]{4}: ')


def normalize(what, data):
    """the trees (-t): each line begins with the address of its node, which depends on the size of the library"""
    return NODE.sub(rb'\1....: ', data) if what.endswith('.l') and isinstance(data, bytes) else data


DEPENDS = {'host': ['compare/plzsys/plzhost.py']}	# the rules belong to the key of the stored results
host_keep = plzhost.keep
host_fixed = plzhost.cg_fixed


STEPS = 'step: plzcg -l -o n.out n.z\nstep: plzcg -l -o s.out s.z\n'
ALL = STEPS + 'step: plzcg -v -s -l -o ss.out s.z\nstep: plzcg -t -o nt.out n.z\nhost: mv n.l nt.l\nstep: plzcg -t -l -s -o st.out s.z\nstep: plzcg n.z\n'


def generate(g):
    for name, text in list(plzgen.modules()) + list(plzgen.cgerrors()):
        yield g.case(None, functools.partial(prepare_text, text), TIME + (ALL if name in ('ptr', 'cond', 'call_rec', 'struct_rec', 'ctl_loops', 'frame_regs') else STEPS),
                     name=name, sources=[])
    for name, text in plzgen.errors():
        yield g.case(None, functools.partial(prepare_text, text), TIME + STEPS, name=name, sources=[])
    for name, p in plzgen.catalogue():
        yield g.case(p, prepare_file, TIME + ALL, name='cat_' + name, sources=[p])
    for name, p in plzgen.tree():
        yield g.case(p, prepare_file, TIME + STEPS, name='tree_' + name, sources=[p])
    yield from casefile.generate(g, os.path.join(HERE, 'tests.txt'), 'plzcg t.z', first='t.p', prefix=('machine: time 400000000', 'env: TZ=MET-1'))
