"""Configuration of the recon toolkit (host/recon/progcfg.py) for get (nonsegmented); written by host/recon/setup.py."""
NAME = 'get'
ORIG = 'usr/bin/get'
OWN_LIM = 0x4106    # the own code: crt0, the program, comobj and libPW; the first libc function starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
