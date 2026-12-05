"""Configuration of the recon toolkit (host/recon/progcfg.py) for admin (nonsegmented); written by host/recon/setup.py."""
NAME = 'admin'
ORIG = 'usr/bin/admin'
OWN_LIM = 0x2dae    # the own code: crt0, the program, comobj and libPW; the first libc function starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
