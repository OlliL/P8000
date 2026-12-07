"""Configuration of the recon toolkit (host/recon/progcfg.py) for tbl (nonsegmented); written by host/recon/setup.py."""
NAME = 'tbl'
ORIG = 'usr/bin/tbl'
OWN_LIM = 0x5688    # the own code: crt0 and the program; the first libc function (fgets) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
SRCDIR = 'src/cmd/text/tbl.d'
