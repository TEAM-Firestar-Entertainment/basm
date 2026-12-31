CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra
WINCC ?= x86_64-w64-mingw32-gcc
PREFIX ?= /usr/local
EXAMPLES := $(patsubst %.basm,%.brick,$(wildcard examples/*.basm))

all: brickc

brickc: brickc.c brick.h
	$(CC) $(CFLAGS) brickc.c -o $@

brickc.exe: brickc.c brick.h
	$(WINCC) $(CFLAGS) -static -s brickc.c -o $@

examples: $(EXAMPLES)

examples/%.brick: examples/%.basm brickc
	./brickc $< -o $@

install: brickc
	install -D -m 755 brickc $(DESTDIR)$(PREFIX)/bin/brickc

clean:
	rm -f brickc brickc.exe examples/*.brick examples/*.brickpack

.PHONY: all examples install clean
