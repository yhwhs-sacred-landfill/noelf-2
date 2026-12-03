.DEFAULT_GOAL := build

PREFIX ?= $(HOME)/.global
NASM ?= nasm
LD ?= ld
programs := bin/LD bin/mkdir.bin bin/rmdir.bin
libdir := $(DESTDIR)$(PREFIX)/lib/noelf
bindir := $(DESTDIR)$(PREFIX)/bin

.PHONY: build check install develop uninstall clean
build: $(programs)

bin/LD: src/LD.asm | bin
	$(NASM) -f elf64 -o bin/LD.o "$<"
	$(LD) -o "$@" bin/LD.o

bin/%.bin: src/%.asm | bin
	$(NASM) -f bin -o "$@" "$<"

bin:
	mkdir -p "$@"

check: build
	@set -eu; \
	tmp=$$(mktemp -d); \
	trap 'rm -rf -- "$$tmp"' EXIT; \
	cd "$$tmp"; \
	"$(CURDIR)/bin/LD" "$(CURDIR)/bin/mkdir.bin"; \
	test -d boop; \
	"$(CURDIR)/bin/LD" "$(CURDIR)/bin/rmdir.bin"; \
	test ! -e boop

install: build
	install -Dm755 bin/LD "$(bindir)/noelf"
	install -Dm644 bin/mkdir.bin "$(libdir)/mkdir.bin"
	install -Dm644 bin/rmdir.bin "$(libdir)/rmdir.bin"

develop: build
	mkdir -p "$(bindir)" "$(libdir)"
	ln -sfnT "$(CURDIR)/bin/LD" "$(bindir)/noelf"
	ln -sfnT "$(CURDIR)/bin/mkdir.bin" "$(libdir)/mkdir.bin"
	ln -sfnT "$(CURDIR)/bin/rmdir.bin" "$(libdir)/rmdir.bin"

uninstall:
	rm -f -- "$(bindir)/noelf" "$(libdir)/mkdir.bin" "$(libdir)/rmdir.bin"

clean:
	rm -rf -- bin
