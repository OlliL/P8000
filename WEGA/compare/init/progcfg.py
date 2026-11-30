"""Configuration of the recon toolkit (host/recon/progcfg.py) for init (nonsegmented); written by host/recon/setup.py."""
NAME = 'init'
ORIG = 'etc/init'
OWN_LIM = 0x0ebe    # the own code: crt0, init.c, ttytype.c; the termcap of libtermlib (tgetent) starts here, libc at 0x136c
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
