"""Configuration of the recon toolkit (host/recon/progcfg.py) for cparse (/lib/cparse: nonsegmented E711, stripped).

cparse is pass 1 of cc (PCC front end): it reads the cpp output from stdin and writes base.I (intermediate text for
codgen), base.D (data and string literals as cas text) and base.S (symbol table) for `cparse -E base`.
"""
import os
import sys as _psys; _psys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../host/tools')); import paths

NAME = 'cparse'
ORIG = 'lib/cparse'
OWN_LIM = 0x9f06    # the own code ends here; the libc part follows
ORIG_LIM = 0x10000  # the original is stripped
OWN_OBJ = r'^(crt0|cgram1|xdefs1|scan1|pftn1|trees1|optim1|code1|local1|comm1|vinit1|sym1|sym2)'
CC = '/bin/cc'
# modules in the order of their SCCS stamps in the data of /lib/cparse (optim and common are files included by
# optim1.c and comm1.c, guess from PCC; cgram1.y is made into cgram1.c by yacc)
MODULES = ['cgram1', 'xdefs1', 'scan1', 'pftn1', 'trees1', 'optim1', 'code1', 'local1', 'comm1', 'vinit1', 'sym1', 'sym2']
TABLES = []

ROOTDIR = paths.WEGA_ROOT
REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))


# D18: the cc that built /lib/cparse never writes @r15 (506 times %0000(r15), 0 times @r15; ld and codgen use @r15);
# the comparisons treat the two forms as equal
D18 = True


def model_prepare(work):
    """cgram1.c from cgram1.y with the yacc of WEGA, as src/cmd/cc/cparse/Makefile (cgram1.c is a build product, not in git)"""
    import subprocess
    root = paths.WEGA_ROOT
    emu = os.path.join(REPO, 'host', 'z8k-emu', 'z8k-emu')
    subprocess.check_call([emu, '-r', root, '/usr/bin/yacc', 'cgram1.y'], cwd=work, stdout=subprocess.DEVNULL)
    os.replace(os.path.join(work, 'y.tab.c'), os.path.join(work, 'cgram1.c'))


def model_link(work, objs):
    """the link of d12model.py: crt0.o (make crt0.o), our modules, the libc of the program, like `make cparse`"""
    import os
    here = os.path.dirname(os.path.abspath(__file__))
    cp = os.path.normpath(os.path.join(here, '..', '..', 'src', 'cmd', 'cc', 'cparse'))
    crt = os.path.join(cp, 'crt0.o')
    hostld = os.path.normpath(os.path.join(cp, '..', '..', '..', '..', 'host', 'ld', 'ld'))
    libc = [os.path.join(cp, '..', '..', '..', 'lib', 'libc-v7.a')]
    return [os.environ.get('LDBIN', hostld), '-i', '-e', 'start', crt] + objs + libc + ['-o', 'cparsem']


# the strict comparison runs on the d12model link (our data layout differs from the original only by D12)
import os as _os  # noqa: E402
MODEL_OUT = _os.path.join(paths.RECON_TMP, 'd12model_cparse', 'cparsem')
STRICT_INPUT = MODEL_OUT

# D6: the switch tables of the model in the layout of the old cc (host/recon/d12model.py d6tables)
D6TABLES = True
