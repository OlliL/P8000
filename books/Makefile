# make            alle Buecher, deren Quellen neuer sind als das PDF
# make check ALT=/pfad/zum/alten/books     Vergleich mit den alten PDFs
VENV   = .venv
PY     = $(VENV)/bin/python
STAMP  = $(VENV)/.fertig
TOOLS  = tools/mkbook.py tools/pdftrace.py $(wildcard covers/*.svg covers/logos/* fonts/*/*)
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

check: $(PDFS)
	@test -n "$(ALT)" || { echo "ALT=<altes books-Verzeichnis> fehlt"; exit 1; }
	@r=0; for p in $(PDFS); do python3 tools/check.py $$p $(ALT)/$$p || r=1; done; exit $$r

.PHONY: all check
