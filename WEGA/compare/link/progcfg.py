"""Configuration of the recon toolkit (host/recon/progcfg.py) for link (nonsegmented)."""
NAME = 'link'
ORIG = 'etc/link'
OWN_LIM = 0x008e    # the own code: crt0 and the program; the first libc function (_callex) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv0'    # byte-identical with it (src/cmd/Makefile, libc-v6.a); under WEGA_ROOT=$OLDROOT
