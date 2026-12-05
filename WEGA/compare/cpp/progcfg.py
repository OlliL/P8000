"""Configuration of the recon toolkit (host/recon/progcfg.py) for cpp (/lib/cpp), built with ccv0p."""
import os
import sys as _psys; _psys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../host/tools')); import paths

NAME = 'cpp'
ORIG = 'lib/cpp'
OWN_LIM = 0x2272    # the own code ends here (the last ret of yyparse); fopen of the libc follows
ORIG_LIM = 0x10000  # the original is stripped
OWN_OBJ = r'^(crt0|cpp|cpy)'
MODULES = ['cpp', 'cpy']
MODCAS = {'cpp': ['-H']}   # $(PLZ) of the rule of cpp.o (src/cmd/cc/cpp/Makefile): the symbols in PLZ order
TABLES = []
D18 = True
COMBINED = True    # code and data together (strictcmp.py)
D6TABLES = True
STATICFUNCS = True


def model_link(work, objs):
    """the link of d12model.py: crt0.o (make crt0.o), our modules, the libc of the program"""
    here = os.path.dirname(os.path.abspath(__file__))
    src = os.path.normpath(os.path.join(here, '..', '..', 'src', 'cmd', 'cc', 'cpp'))
    hostld = os.path.normpath(os.path.join(src, '..', '..', '..', '..', 'host', 'ld', 'ld'))
    libc = [os.path.join(src, '..', '..', '..', 'lib', 'libc-v2.a')]
    return [os.environ.get('LDBIN', hostld), '-e', 'start', os.path.join(src, 'crt0.o')] + objs + libc + ['-o', 'cppm']


MODEL_OUT = os.path.join(paths.RECON_TMP, 'd12model_cpp', 'cppm')
STRICT_INPUT = MODEL_OUT


