"""Configuration of the recon toolkit (host/recon/progcfg.py) for objsu (nonsegmented); written by host/recon/setup.py."""
NAME = 'objsu'
ORIG = 'usr/bin/objsu'
OWN_LIM = 0x07fc    # the own code: crt0 and the program; the first libc function (fseek) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
