"""Configuration of the recon toolkit (host/recon/progcfg.py) for nroffv7 (nonsegmented); written by host/recon/setup.py."""
NAME = 'nroffv7'
ORIG = 'usr/bin/nroffv7'
OWN_LIM = 0x698e    # the own code: crt0 and the program; the first libc function (__callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
SRCDIR = 'src/cmd/text/roffv7.d'
