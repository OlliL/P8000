"""Configuration of the recon toolkit (host/recon/progcfg.py) for unlink (nonsegmented)."""
NAME = 'unlink'
ORIG = 'etc/unlink'
OWN_LIM = 0x0078    # the own code: crt0 and the program; the first libc function (_callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # byte-identical with it (src/cmd/Makefile, libc-v1.a); under WEGA_ROOT=$OLDROOT
