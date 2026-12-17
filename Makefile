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
	mkdir -p "$(DESTDIR)$(PREFIX)/bin" "$(DESTDIR)$(PREFIX)/share/man/man1"
	cp build/hlsand "$(DESTDIR)$(PREFIX)/bin/hlsand"
	chmod 755 "$(DESTDIR)$(PREFIX)/bin/hlsand"
	cp man/man1/hlsand.1 "$(DESTDIR)$(PREFIX)/share/man/man1/hlsand.1"
	chmod 644 "$(DESTDIR)$(PREFIX)/share/man/man1/hlsand.1"
	@PREFIX_NORM="$(PREFIX)"; PREFIX_NORM="$${PREFIX_NORM%/}"; \
	BIN_PATH="$${PREFIX_NORM}/bin/hlsand"; \
	if [ -n "$(DESTDIR)" ]; then \
		mkdir -p "$(DESTDIR)$(PREFIX)/share/applications" "$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps"; \
		awk -v bin="$$BIN_PATH" '/^TryExec=/{print "TryExec=" bin; next} /^Exec=/{print "Exec=" bin; next} {print}' assets/hlsand.desktop > "$(DESTDIR)$(PREFIX)/share/applications/hlsand.desktop"; \
		chmod 644 "$(DESTDIR)$(PREFIX)/share/applications/hlsand.desktop"; \
		cp assets/hlsand.svg "$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/hlsand.svg"; \
		chmod 644 "$(DESTDIR)$(PREFIX)/share/icons/hicolor/scalable/apps/hlsand.svg"; \
	else \
		USER_DATA_DIR="$${XDG_DATA_HOME:-$(HOME)/.local/share}"; \
		USER_DATA_DIR="$${USER_DATA_DIR%/}"; \
		mkdir -p "$$USER_DATA_DIR/applications" "$$USER_DATA_DIR/icons/hicolor/scalable/apps"; \
		awk -v bin="$$BIN_PATH" '/^TryExec=/{print "TryExec=" bin; next} /^Exec=/{print "Exec=" bin; next} {print}' assets/hlsand.desktop > "$$USER_DATA_DIR/applications/hlsand.desktop"; \
		chmod 644 "$$USER_DATA_DIR/applications/hlsand.desktop"; \
		cp assets/hlsand.svg "$$USER_DATA_DIR/icons/hicolor/scalable/apps/hlsand.svg"; \
		chmod 644 "$$USER_DATA_DIR/icons/hicolor/scalable/apps/hlsand.svg"; \
		if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database "$$USER_DATA_DIR/applications" >/dev/null 2>&1 || true; fi; \
		if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -f -t "$$USER_DATA_DIR/icons/hicolor" >/dev/null 2>&1 || true; fi; \
		case "$$PREFIX_NORM" in \
			/usr/local|/usr/local/*) SYS_DATA_DIR="/usr/local/share" ;; \
			/usr|/usr/*) SYS_DATA_DIR="/usr/share" ;; \
			*) SYS_DATA_DIR="" ;; \
		esac; \
		if [ -n "$$SYS_DATA_DIR" ] && [ "$$SYS_DATA_DIR" != "$$USER_DATA_DIR" ] && [ -w "$$SYS_DATA_DIR" ]; then \
			mkdir -p "$$SYS_DATA_DIR/applications" "$$SYS_DATA_DIR/icons/hicolor/scalable/apps"; \
			cp "$$USER_DATA_DIR/applications/hlsand.desktop" "$$SYS_DATA_DIR/applications/hlsand.desktop"; \
			cp assets/hlsand.svg "$$SYS_DATA_DIR/icons/hicolor/scalable/apps/hlsand.svg"; \
			if command -v update-desktop-database >/dev/null 2>&1; then update-desktop-database "$$SYS_DATA_DIR/applications" >/dev/null 2>&1 || true; fi; \
			if command -v gtk-update-icon-cache >/dev/null 2>&1; then gtk-update-icon-cache -f -t "$$SYS_DATA_DIR/icons/hicolor" >/dev/null 2>&1 || true; fi; \
		fi; \
	fi

clean:
	rm -rf build
