#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/toolchain-probe
printf 'unsigned int probe(unsigned int x) { return x + 1; }\n' > build/toolchain-probe/probe.c
clang --target=armv7-linux-gnueabihf -march=armv7-a -ffreestanding -c \
  build/toolchain-probe/probe.c -o build/toolchain-probe/probe.o
file build/toolchain-probe/probe.o
readelf -h build/toolchain-probe/probe.o | grep -E 'Class:|Machine:|Flags:'
