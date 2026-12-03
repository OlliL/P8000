"""Configuration of the recon toolkit (host/recon/progcfg.py) for scodgen: the sources of codgen with -DSEG."""
import importlib.util
import os
import sys as _psys; _psys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../host/tools')); import paths

HERE = os.path.dirname(os.path.abspath(__file__))
_s = importlib.util.spec_from_file_location('codgen_progcfg', os.path.join(HERE, '..', 'codgen', 'progcfg.py'))
_p = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_p)
globals().update({k: v for k, v in vars(_p).items() if k.isupper()})

NAME = 'scodgen'
ORIG = 'lib/scodgen'
OWN_LIM = 0xc022    # the own code ends here; the libc part follows
SRCDIR = os.path.normpath(os.path.join(HERE, '..', '..', 'src', 'cmd', 'cc', 'codgen'))
CCFLAGS = ['-DSEG']
MODULES = _p.MODULES
model_link = _p.model_link
MODEL_OUT = os.path.join(paths.RECON_TMP, 'd12model_scodgen', os.path.basename(_p.MODEL_OUT))
STRICT_INPUT = MODEL_OUT


