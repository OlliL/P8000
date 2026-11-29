#!/usr/bin/env python3
"""mkkmem.py FILE [NMOUNT]: the memory of a machine (device: memory FILE; the format of a crash dump, host/tools/machimg.py)
for programs that read the kernel's tables. df reads the symbol _Nmount of /wega (the segmented address 0x01000032 in /dev/kmem,
a 16 bit number: how many mount table entries it allocates) and then counts the free blocks of the device it is given: this is
all of kmem that df -f needs. Kernel segment 1 at click 0."""
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import machimg  # noqa: E402

m = machimg.Machine()
m.seg(1, 0x000)
m.kput(0x01000032, struct.pack('>H', int(sys.argv[2]) if len(sys.argv) > 2 else 8))
m.write(sys.argv[1], 0x10000)
