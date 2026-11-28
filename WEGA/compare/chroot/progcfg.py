"""Configuration of the recon toolkit (host/recon/progcfg.py) for chroot (nonsegmented)."""
NAME = 'chroot'
ORIG = 'etc/chroot'
OWN_LIM = 0x0112    # the own code: crt0 and the program; the first libc function (printf) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccv1'    # byte-identical with it (src/cmd/Makefile, libc-v4.a); under WEGA_ROOT=$OLDROOT
