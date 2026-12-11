.PHONY: all build test bench install clean

PREFIX ?= $(HOME)/.local
HLC ?= hlc
UNAME_M := $(shell uname -m)
ifeq ($(UNAME_M),x86_64)
HLC_CPU ?= x86-64-v2
endif
HLC_OPT := -O3 $(if $(HLC_CPU),--cpu $(HLC_CPU),)

all: build

build:
	mkdir -p build
	$(HLC) build $(HLC_OPT) $(HLC_FLAGS) -o build/hlsand

test:
	$(HLC) test $(if $(HLC_CPU),--cpu $(HLC_CPU),) $(HLC_FLAGS) tests/

bench: build
	./build/hlsand --bench -n 240

install: build
	mkdir -p $(PREFIX)/bin $(PREFIX)/share/man/man1
	cp build/hlsand $(PREFIX)/bin/hlsand
	chmod +x $(PREFIX)/bin/hlsand
	cp man/man1/hlsand.1 $(PREFIX)/share/man/man1/hlsand.1

clean:
	rm -rf build
