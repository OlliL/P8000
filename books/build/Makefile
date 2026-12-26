# make            alle Buecher, deren Quellen neuer sind als das PDF
# Vorher einmal das Python-Projekt einrichten, siehe README.md.
MKBOOK = .venv/bin/mkbook
TOOLS  = mkbook.py $(wildcard covers/*.svg covers/logos/* fonts/*/*)
DIRS   = $(patsubst %/book.toml,%,$(wildcard ../*/*/book.toml))
PDFS   = $(foreach d,$(DIRS),$(d)/$(word 2,$(subst /, ,$(d))).pdf)

all: $(PDFS)

$(MKBOOK):
	@echo "$@ fehlt, zuerst: python3 -m venv .venv && .venv/bin/pip install -e ."; exit 1

.SECONDEXPANSION:
$(PDFS): %.pdf: $$(wildcard $$(dir $$@)book.* $$(dir $$@)img/*) $(TOOLS) | $(MKBOOK)
	$(MKBOOK) $(@D)

.PHONY: all
