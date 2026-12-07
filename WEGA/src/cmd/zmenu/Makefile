# zmenu: the menu system of WEGA (mkmenu(1): "UEBERBLICK UEBER DAS MENUESYSTEM"): mkmenu (a csh script that makes a menu
# file), zmenu (the menu driver) and zmprint (the documentation of a menu); the formats in dotmenu(5) and menupath(5).
#
#   make                       build the programs
#   make install PREFIX=dir    install below dir/usr/bin (the modes of the WEGA root)
#   make clean

PREFIX = /

all:

install:
	mkdir -p $(PREFIX)/usr/bin
	rm -f $(PREFIX)/usr/bin/mkmenu ; cp mkmenu.sh $(PREFIX)/usr/bin/mkmenu ; chmod 755 $(PREFIX)/usr/bin/mkmenu

clean:

.PHONY: all install clean
