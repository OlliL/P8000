"""The paths of the system for Python: the values of host/tools/paths.sh (the single point of truth; Linux and macOS, the
environment wins), as module attributes: REPO, P8000, WEGA_ROOT, OLDROOT, WBIN, EMU, WORK, RECON_TMP, MATRIX_LOG, SYS3SRC,
SYS3LIBC, UNIX_ARCHIVE, MAME_ROMS8. A script puts host/tools on sys.path and says `import paths`."""
import os
import subprocess

_HERE = os.path.dirname(os.path.abspath(__file__))
_out = subprocess.run(['sh', os.path.join(_HERE, 'paths.sh')], env=dict(os.environ, PATHS_MODE='print', REPO=os.path.normpath(os.path.join(_HERE, '..', '..'))),
                      stdout=subprocess.PIPE, universal_newlines=True, check=True).stdout
for _l in _out.splitlines():
    _k, _, _v = _l.partition('=')
    globals()[_k] = _v
