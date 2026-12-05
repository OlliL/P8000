"""Configuration of the recon toolkit (host/recon/progcfg.py) for delta (nonsegmented); written by host/recon/setup.py."""
NAME = 'delta'
ORIG = 'usr/bin/delta'
OWN_LIM = 0x4180    # the own code: crt0, the program, comobj and libPW; the first libc function starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
