#!/usr/bin/env bash
# Derive a test DTB from build/p107-kernel/p107.dtb with the H2FMI flash
# controller disabled, so no NAND driver binds during the RAM test: no reads,
# no resets, no MTD/SFTL devices. Everything else is byte-for-byte the same tree.
set -euo pipefail
cd "$(dirname "$0")/.."
dtc=sources/linux-armv7/.orchard-out/apple-armv7/output/scripts/dtc/dtc
src=build/p107-kernel/p107.dtb
out=build/p107-kernel/p107-nonand.dtb
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
"$dtc" -q -I dtb -O dts -o "$tmp/in.dts" "$src"
python3 -I - "$tmp/in.dts" "$tmp/out.dts" <<'PY'
import re, sys
s = open(sys.argv[1]).read()
pat = re.compile(r'(flash-controller@1200000 \{\n\t+compatible = "apple,s5l8940x-fmi";.*?status = )"okay";', re.S)
s, n = pat.subn(r'\1"disabled";', s)
if n != 1:
    raise SystemExit(f"nodo flash-controller@1200000 non trovato una sola volta ({n})")
open(sys.argv[2], "w").write(s)
PY
"$dtc" -q -I dts -O dtb -o "$out" "$tmp/out.dts"
# Check: the only difference between the two trees is that status.
"$dtc" -q -I dtb -O dts -o "$tmp/check.dts" "$out"
"$dtc" -q -I dtb -O dts -o "$tmp/orig.dts" "$src"
diff "$tmp/orig.dts" "$tmp/check.dts" || true
sha256sum "$out"
