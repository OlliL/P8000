"""Configuration of the recon toolkit (host/recon/progcfg.py) for upkeep (nonsegmented); written by host/recon/setup.py."""
NAME = 'upkeep'
ORIG = 'etc/upkeep'
OWN_LIM = 0x1716    # the own code: crt0 and the program (onintr ends with its exit call at 0x1710); the first libc function (fseek) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0p'     # measured: ccv0p (find, the passes: v0p in 11/83); old compilers under WEGA_ROOT=$OLDROOT
