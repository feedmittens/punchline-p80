# SPDX-License-Identifier: GPL-3.0-only
# Host-side build of the portable parts of the firmware.
CC ?= cc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror -O2

test: build/test_hollerith
	./build/test_hollerith

build/test_hollerith: src/hollerith.c src/hollerith.h test/test_hollerith.c
	mkdir -p build
	$(CC) $(CFLAGS) -o $@ src/hollerith.c test/test_hollerith.c

clean:
	rm -rf build

.PHONY: test clean
