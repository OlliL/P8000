"""Configuration of the recon toolkit (host/recon/progcfg.py) for icheck (nonsegmented); written by host/recon/setup.py."""
NAME = 'icheck'
ORIG = 'etc/icheck'
OWN_LIM = 0x0ac4    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # the candidate of the dating (D1 slots); old compilers under WEGA_ROOT=$OLDROOT
