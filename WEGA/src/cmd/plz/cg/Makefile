# plz/cg: the code generator of PLZ/SYS (/usr/bin/plzcg, /usr/lib/plzcg2, plzcg2d, plzcg3, plzcg3d; increment 170, not
# built yet) and its error messages /usr/lib/plzcg.errs (the file of the WEGA root).
#
#   make install PREFIX=dir    install below dir/usr/lib (mode 644)

PREFIX = /

all:

install:
	mkdir -p $(PREFIX)/usr/lib
	cp plzcg.errs $(PREFIX)/usr/lib/plzcg.errs ; chmod 644 $(PREFIX)/usr/lib/plzcg.errs

clean:

.PHONY: all install clean
