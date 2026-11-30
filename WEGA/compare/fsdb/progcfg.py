"""Configuration of the recon toolkit (host/recon/progcfg.py) for fsdb (nonsegmented); written by host/recon/setup.py."""
NAME = 'fsdb'
ORIG = 'etc/fsdb'
OWN_LIM = 0x1f6a    # the own code: crt0 and fsdb.c; the first libc member (fseek) starts here
ORIG_LIM = 0x10000  # the original is stripped
CC = '/bin/ccvm'    # vm: the strings padded (D12), the register slots (OLDCC.md, section 2)
