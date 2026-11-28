"""Configuration of the recon toolkit (host/recon/progcfg.py) for clri (nonsegmented)."""
NAME = 'clri'
ORIG = 'etc/clri'
OWN_LIM = 0x023c    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # byte-identical with it (src/cmd/Makefile, libc-v1.a); under WEGA_ROOT=$OLDROOT
