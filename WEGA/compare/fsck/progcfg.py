"""Configuration of the recon toolkit (host/recon/progcfg.py) for fsck (nonsegmented); written by host/recon/setup.py."""
NAME = 'fsck'
ORIG = 'etc/fsck'
OWN_LIM = 0x2716    # the own code: crt0 and the program; the first libc function (getpw) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/cc'      # the shipped cc (11/83, like ncheck)
