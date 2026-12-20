# SPDX-License-Identifier: GPL-3.0-only
# Host-side build of the portable parts of the firmware.
CC ?= cc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror -O2

TESTS := build/test_hollerith build/test_keypunch

test: $(TESTS)
	./build/test_hollerith
	./build/test_keypunch

build/test_hollerith: src/hollerith.c src/hollerith.h test/test_hollerith.c
	mkdir -p build
	$(CC) $(CFLAGS) -o $@ src/hollerith.c test/test_hollerith.c

build/test_keypunch: src/hollerith.c src/keypunch.c src/hollerith.h src/keypunch.h test/test_keypunch.c
	mkdir -p build
	$(CC) $(CFLAGS) -o $@ src/hollerith.c src/keypunch.c test/test_keypunch.c

clean:
	rm -rf build

.PHONY: test clean
