"""Configuration of the recon toolkit (host/recon/progcfg.py) for expr (nonsegmented); written by host/recon/setup.py."""
NAME = 'expr'
ORIG = 'usr/bin/expr'
OWN_LIM = 0x0fa0    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # the candidate of the dating (D1 loose); old compilers under WEGA_ROOT=$OLDROOT
