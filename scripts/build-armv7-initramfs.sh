#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out=build/armv7-initramfs
mkdir -p "$out"
clang --target=armv7-linux-gnueabihf -march=armv7-a -marm \
  -ffreestanding -fno-stack-protector -fno-builtin -fomit-frame-pointer \
  -nostdlib -static -fuse-ld=lld -Wl,-e,_start -Wl,--build-id=none \
  experiments/armv7-initramfs/init.c -o "$out/init"
python3 - "$out" <<'PY'
import gzip, pathlib, stat, sys
out = pathlib.Path(sys.argv[1])
buf = bytearray()
def entry(name, mode, data=b"", major=0, minor=0, ino=1):
    rawname = name.encode() + b"\0"
    fields = [ino, mode, 0, 0, 1, 0, len(data), 0, 0, major, minor, len(rawname), 0]
    buf.extend(b"070701" + b"".join(f"{n:08x}".encode() for n in fields))
    buf.extend(rawname)
    buf.extend(b"\0" * (-len(buf) % 4))
    buf.extend(data)
    buf.extend(b"\0" * (-len(buf) % 4))
entry(".", stat.S_IFDIR | 0o755)
entry("dev", stat.S_IFDIR | 0o755, ino=2)
entry("dev/console", stat.S_IFCHR | 0o600, major=5, minor=1, ino=3)
entry("init", stat.S_IFREG | 0o755, (out / "init").read_bytes(), ino=4)
entry("TRAILER!!!", 0, ino=5)
with (out / "initramfs.cpio.gz").open("wb") as f:
    with gzip.GzipFile(filename="", mode="wb", fileobj=f, mtime=0) as z:
        z.write(buf)
assert gzip.decompress((out / "initramfs.cpio.gz").read_bytes()) == buf
PY
file "$out/init" "$out/initramfs.cpio.gz"
readelf -h "$out/init" | grep -E 'Class:|Machine:|Entry point'
sha256sum "$out/init" "$out/initramfs.cpio.gz"
