# pack: the WEGA file packer (Huffman) built for the host (Linux, macOS; gcc, clang). Source: pack.c, derived from
# WEGA/src/cmd/pack.c (port rules: ../HANDOFF_wega_disasm.md).
#
#   make                 build ./pack
#   test                 ../tools/corpus.sh --host pack   (the corpus of ../../compare/pack, no make target)

HOSTCC = cc
CFLAGS = -O2 -Wall -Wextra -fsigned-char

all: pack

pack: pack.c
	$(HOSTCC) $(CFLAGS) -o $@ pack.c

clean:
	rm -f pack

.PHONY: all clean
