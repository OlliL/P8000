"""Configuration of the recon toolkit (host/recon/progcfg.py) for awk (nonsegmented); written by host/recon/setup.py."""
NAME = 'awk'
ORIG = 'usr/bin/awk'
OWN_LIM = 0x4f22    # the own code: crt0, the program and libm; the first libc member (popen 0_1) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
SRCDIR = 'src/cmd/awk'
