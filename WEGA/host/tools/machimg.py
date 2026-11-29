"""machimg.py: the memory of a machine for z8k-emu (`device: memory FILE`, host/z8k-emu/drv_mm.c), in the format of a WEGA
crash dump as /bin/ps (kva.c, kpa.c), pstat and adb -k read it: the kernel's MMU table in the first 1024 bytes (the segment
descriptors at 256, 4 bytes each, mmu.h struct segd: base in clicks of 256 bytes, limit (clicks - 1), attributes), the physical
memory from byte 1024. A segment the image does not map has CPUI_AT (not for the CPU): /dev/kmem gives ENXIO there.
All numbers big endian (Z8000)."""
import struct

CPUI_AT = 0o4


class Machine:
    def __init__(self):
        self.mmu = bytearray(1024)
        for seg in range(64):
            struct.pack_into('>HBB', self.mmu, 256 + 4 * seg, 0, 0, CPUI_AT)
        self.base = {}
        self.mem = bytearray()

    def seg(self, n, base, limit=0xff, attr=0):
        """kernel segment n at the physical click base, limit + 1 clicks"""
        struct.pack_into('>HBB', self.mmu, 256 + 4 * n, base, limit, attr)
        self.base[n] = base

    def pput(self, pa, data):
        """bytes at the physical address pa"""
        if len(self.mem) < pa + len(data):
            self.mem.extend(b'\0' * (pa + len(data) - len(self.mem)))
        self.mem[pa:pa + len(data)] = data

    def kput(self, addr, data):
        """bytes at the kernel address addr (segment << 24 | offset, as the name list of /wega gives it)"""
        self.pput((self.base[addr >> 24 & 0x7f] << 8) + (addr & 0xffff), data)

    def write(self, path, size=0):
        """the image; size: the bytes of physical memory at least (installed memory behind the data)"""
        if len(self.mem) < size:
            self.mem.extend(b'\0' * (size - len(self.mem)))
        with open(path, 'wb') as f:
            f.write(bytes(self.mmu) + bytes(self.mem))
