# make            alle Buecher, deren Quellen neuer sind als das PDF
VENV   = .venv
PY     = $(VENV)/bin/python
STAMP  = $(VENV)/.fertig
TOOLS  = tools/mkbook.py $(wildcard covers/*.svg covers/logos/* fonts/*/*)
DIRS   = $(patsubst %/book.toml,%,$(wildcard */*/book.toml))
PDFS   = $(foreach d,$(DIRS),$(d)/$(firstword $(subst /, ,$(d))).pdf)

all: $(PDFS)

$(STAMP): tools/requirements.txt
	python3 -m venv $(VENV)
	$(PY) -m pip install -q -r $<
	touch $@

.SECONDEXPANSION:
$(PDFS): %.pdf: $$(wildcard $$(dir $$@)book.* $$(dir $$@)img/*) $(TOOLS) | $(STAMP)
	$(PY) tools/mkbook.py $(@D)

.PHONY: all
