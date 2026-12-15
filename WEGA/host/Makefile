
# WEGA tool chain, Linux side. Everything in here runs on the Linux host:
#
#   z8k-emu/   emulator that runs the original WEGA binaries (the oracle)
#   tools/     analysis scripts (disassembler, object and archive readers)
#   cc/        the WEGA cc and scc drivers built for Linux (cross tools)
#   ar/        the WEGA ar built for Linux (cross tool)
#   pack/      the WEGA pack (Huffman file packer) built for Linux and macOS (gcc, clang)
#   binutils/  the WEGA ranlib, strip and size built for Linux (cross tools)
#   cc/popt/     the WEGA peephole optimizer built for Linux (cross tool)
#   cc/codgen/   the WEGA code generators codgen and scodgen built for Linux (cross tools)
#   cc/gopt/     the WEGA global optimizer gopt built for Linux (cross tool)
#   cc/cparse/   the WEGA front ends cparse and scparse built for Linux (cross tools)
#   cas/       the WEGA assembler cas built for Linux (cross tool)
#   ld/        the WEGA loaders ld, sld and gld built for Linux (cross tools)
#
# The WEGA programs themselves are built from ../src (make -C ../src/cmd);
# here they are built with the original WEGA tools (under z8k-emu) and
# compared with the originals:
#
#   make checkall [NAME=n] [PATCH=file|ref]  everything that is byte-identical (a variant: increment 105), each program with its compiler, on a copy of the
#                        files in git, and the corpora (tools/checkall.sh): the check to run before a commit
#   make checkall-nocache  the same, the corpora without their store (now and then: checks the cache itself)
#   make oldroot         the old compilers and libraries from the sources, into OLDROOT: a WEGA tree of symbolic links to WEGA
#                        (tools/oldroot.sh) with bin/ccvN and lib/vN/{cparse,codgen,popt}, and src/lib: stage1 lib stage2 of ../src/Makefile;
#                        then: z8k-emu -r OLDROOT /bin/ccv1 -c -O foo.c
#   make src             the same and ../src/cmd
#

# WEGA: the original WEGA 3.1 file tree (ROOT of the emulator); default: the placeholder of CLAUDE.md (tmp/wega31_root, not in git)
WEGA = ../../tmp/wega31_root
# the complete root of WEGA of this host (tools/wegaroot.sh: macOS gets getty, GETTY, init, INIT)
WEGAABS = $(shell WEGA_ROOT=$(abspath $(WEGA)) sh tools/wegaroot.sh)
EMU  = $(abspath z8k-emu/z8k-emu)

# the WEGA tree of the old compiler versions (not in git)
OLDROOT = ../../tmp/oldroot
OLDROOTABS = $(abspath $(OLDROOT))

# the original tools under the emulator, for the PATH of make (tools/wbin.sh); the Makefiles of src use the plain names
WBIN = $(abspath ../../tmp/wbin)
WPATH = RUN=wrun PATH=$(WBIN):$$PATH

all: conf cc popt codgen gopt cparse ar binutils cas ld cpp pack

# cc/cc.conf, cc/scc.conf, ld/ld.conf: local files (not in git), made from the .example files with the paths of tools/paths.sh
conf:
	REPO=$(abspath ..) PATHS_MODE=conf sh tools/paths.sh

cc ar binutils cas ld pack:
	$(MAKE) -C $@ all

# the passes of the compiler: below cc/, as in src/cmd/cc (increment 155)
popt codgen gopt cparse cpp:
	$(MAKE) -C cc/$@ all

# the PLZ tools in C99 (the submodule PLZ, github.com/OlliL/PLZ): the host candidates of the corpora of as, plzsys and plzcg;
# built from its sources each time (a copy of the tree may bring objects along)
plz:
	$(MAKE) -C PLZ clean
	$(MAKE) -C PLZ all

checkall:
	WEGA=$(WEGAABS) CHECK_NAME="$(NAME)" CHECK_PATCH="$(PATCH)" sh tools/checkall.sh

checkall-nocache:
	WEGA=$(WEGAABS) CHECK_NAME="$(NAME)" CHECK_PATCH="$(PATCH)" CORPUS_NOCACHE=1 sh tools/checkall.sh

# the host builds with the sanitizers of clang on their corpora (tools/sanitize.sh; PROGS=...: only these corpora)
sanitize:
	WEGA=$(WEGAABS) OLDROOT=$(OLDROOTABS) sh tools/sanitize.sh $(PROGS)

wbin:
	sh tools/oldroot.sh $(WEGAABS) $(OLDROOTABS)
	sh tools/wbin.sh $(WBIN) $(WEGAABS) $(OLDROOTABS) $(EMU)

oldroot: wbin
	$(WPATH) $(MAKE) -C ../src MAKEARGS="-j8" stage1 lib stage2 OLDROOT=$(OLDROOTABS)

# host/LIBC_MEMBERS.md: the old compilers, the objects of the libraries, then the table (recon/libc.py table)
libmembers: oldroot
	$(WPATH) $(MAKE) -C ../src/lib/oldlibc
	$(WPATH) $(MAKE) -C ../src/lib/oldslibc
	python3 recon/libc.py table

src: wbin
	$(WPATH) $(MAKE) -C ../src MAKEARGS="-j8" all OLDROOT=$(OLDROOTABS)

clean:
	$(MAKE) -C cc clean
	$(MAKE) -C ar clean
	$(MAKE) -C pack clean
	$(MAKE) -C binutils clean
	$(MAKE) -C cc/popt clean
	$(MAKE) -C cc/codgen clean
	$(MAKE) -C cc/gopt clean
	$(MAKE) -C cc/cparse clean
	$(MAKE) -C cas clean
	$(MAKE) -C cc/cpp clean

.PHONY: conf libmembers all checkall checkall-nocache sanitize wbin oldroot src clean cc popt codgen gopt cparse ar binutils cas ld cpp pack
