"""Configuration of the recon toolkit (host/recon/progcfg.py) for eqn (nonsegmented); written by host/recon/setup.py."""
NAME = 'eqn'
ORIG = 'usr/bin/eqn'
OWN_LIM = 0x3a8e    # the own code: crt0 and the program; the first libc function (fopen) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # the candidate of the dating (D1 tight); old compilers under WEGA_ROOT=$OLDROOT
SRCDIR = 'src/cmd/text/eqn.d'
