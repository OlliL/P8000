"""Configuration of the recon toolkit (host/recon/progcfg.py) for what (nonsegmented); written by host/recon/setup.py."""
NAME = 'what'
ORIG = 'usr/bin/what'
OWN_LIM = 0x0250    # the own code: crt0, the program and any of libPW; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
