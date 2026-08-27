SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c

VENV_BIN := .venv/bin
VENV := $(VENV_BIN)/activate
PY := $(VENV_BIN)/python

FEA := build/slop.fea

IN_TTF := $(wildcard fonts/in/*.ttf)
IN_OTF := $(wildcard fonts/in/*.otf)
OUT_TTF := $(patsubst fonts/in/%.ttf,fonts/out/%-slop.ttf,$(IN_TTF))
OUT_OTF := $(patsubst fonts/in/%.otf,fonts/out/%-slop.otf,$(IN_OTF))
OUT_FONTS := $(OUT_TTF) $(OUT_OTF)
OUT_WOFF2 := $(patsubst %.ttf,%.woff2,$(OUT_TTF)) $(patsubst %.otf,%.woff2,$(OUT_OTF))

.PHONY: all build serve clean
.PRECIOUS: fonts/out/%-slop.ttf fonts/out/%-slop.otf

PORT ?= 18765

all: serve

build: demo/index.html

serve: build
	@echo ""
	@echo "  → http://localhost:$(PORT)/demo/"
	@echo ""
	python3 -m http.server $(PORT)

$(VENV): requirements.txt
	python3 -m venv .venv
	$(VENV_BIN)/pip install -U pip
	$(VENV_BIN)/pip install -r requirements.txt
	touch $@

$(FEA): substitutions.tsv build.py $(VENV)
	@mkdir -p $(@D)
	$(PY) build.py fea --tsv $< --out $@

fonts/out/%-slop.ttf: fonts/in/%.ttf $(FEA) build.py $(VENV)
	@mkdir -p $(@D)
	$(PY) build.py font --in $< --fea $(FEA) --out $@

fonts/out/%-slop.otf: fonts/in/%.otf $(FEA) build.py $(VENV)
	@mkdir -p $(@D)
	$(PY) build.py font --in $< --fea $(FEA) --out $@

fonts/out/%.woff2: fonts/out/%.ttf build.py $(VENV)
	$(PY) build.py woff2 --in $< --out $@

fonts/out/%.woff2: fonts/out/%.otf build.py $(VENV)
	$(PY) build.py woff2 --in $< --out $@

demo/index.html: $(OUT_WOFF2) template.html build.py $(VENV)
	@mkdir -p $(@D)
	$(PY) build.py html --fonts-dir fonts/out --template template.html --out $@

clean:
	rm -rf build fonts/out demo/index.html
