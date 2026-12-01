"""Configuration of the recon toolkit (host/recon/progcfg.py) for text_nf (nonsegmented); written by host/recon/setup.py."""
NAME = 'text_nf'
ORIG = 'usr/lib/text_nf'
OWN_LIM = 0x12a0    # the own code: crt0 and the program; the first libc function (fgets) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
