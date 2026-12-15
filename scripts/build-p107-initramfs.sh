#!/usr/bin/env bash
# RAM-only diagnostic initramfs for the P107 (Orchard minimal-boot equivalent):
# static ARMv7 BusyBox from Debian bookworm armhf + Orchard's minimal-boot init
# (USB serial ACM root shell). No storage mounts, no module loading.
# Never contacts the iPad.
set -euo pipefail
cd "$(dirname "$0")/.."
# FW_DIR=build/p107-fwp adds its lib/firmware tree (Orchard peripheral recipe)
# and writes build/p107-initramfs-fw instead.
fw_dir=${FW_DIR:-}
out=build/p107-initramfs${fw_dir:+-fw}
[[ -z $fw_dir || -d $fw_dir/lib/firmware ]] || { echo "Manca $fw_dir/lib/firmware" >&2; exit 1; }
init_src=sources/orchard/examples/minimal-boot/init
[[ -f $init_src ]] || { echo "Manca $init_src (esegui fetch-sources.sh)" >&2; exit 1; }
rm -rf "$out"
mkdir -p "$out/deb"

# 1. busybox-static:armhf from Debian's signed archive, extracted without emulation.
podman run --rm -v "$PWD/$out/deb:/out:Z" docker.io/library/debian:bookworm sh -euc '
  dpkg --add-architecture armhf
  apt-get update -qq
  cd /tmp && apt-get download -qq busybox-static:armhf
  deb=$(ls busybox-static_*_armhf.deb)
  dpkg-deb -x "$deb" /tmp/x
  cp "$deb" /out/
  cp /tmp/x/bin/busybox /out/busybox
'
file "$out/deb/busybox" | grep -q 'ARM, EABI5' || { echo "BusyBox non ARMv7" >&2; exit 1; }

# 2. Pack a reproducible newc cpio (root-owned, mtime 0, /dev/console node).
python3 -I - "$out" "$init_src" "$fw_dir" <<'PY'
import gzip, io, os, sys
out, init_src, fw_dir = sys.argv[1], sys.argv[2], sys.argv[3]
entries = []  # (path, mode, data, rdev_major, rdev_minor)
for d in ["bin", "sbin", "usr", "usr/bin", "usr/sbin", "dev", "proc", "sys",
          "run", "tmp", "etc", "root"]:
    entries.append((d, 0o040755, b"", 0, 0))
entries.append(("dev/console", 0o020600, b"", 5, 1))
entries.append(("bin/busybox", 0o100755, open(f"{out}/deb/busybox", "rb").read(), 0, 0))
init = open(init_src, "rb").read()
MODULES = ["apple-z2", "brcmfmac"]  # touch, Wi-Fi; deps come from modules.dep
# Included but loaded by the kernel itself: brcmfmac asks for its vendor
# module (brcmf_fwvid_request_module) while probing the BCM4334.
EXTRA_MODULES = ["brcmfmac-wcc"]
if fw_dir:
    # Load only the listed modules (and their deps); a failure is logged, never fatal.
    hook = (b"# Project Lazarus: firmware variant, load touch and Wi-Fi modules.\n"
            b"# The kernel may request vendor modules (brcmfmac-wcc) meanwhile.\n"
            b"echo /bin/modprobe > /proc/sys/kernel/modprobe\n"
            b"for m in " + " ".join(MODULES).encode() + b"; do\n"
            b"    modprobe \"$m\" >>/run/lazarus-modprobe.log 2>&1 || echo \"modprobe $m failed\" >>/run/lazarus-modprobe.log\n"
            b"done\n"
            b"sleep 6\n"
            b"echo /bin/false > /proc/sys/kernel/modprobe\n")
    anchor = b"name=$(cat /etc/hostname)\n"
    if init.count(anchor) != 1:
        raise SystemExit("init: punto di inserimento non trovato")
    init = init.replace(anchor, hook + anchor)
entries.append(("init", 0o100755, init, 0, 0))
if fw_dir:
    kroot = "build/p107-kernel/lib/modules"
    rel = os.listdir(kroot)[0]
    mdir = os.path.join(kroot, rel)
    dep = {}
    for line in open(os.path.join(mdir, "modules.dep")):
        k, _, v = line.partition(":")
        dep[k] = v.split()
    want = set()
    def add(path):
        if path not in want:
            want.add(path)
            for d in dep.get(path, []):
                add(d)
    for m in MODULES + EXTRA_MODULES:
        hits = [k for k in dep if os.path.basename(k).split(".ko")[0] in (m, m.replace("-", "_"))]
        if len(hits) != 1:
            raise SystemExit(f"modulo {m}: {hits}")
        add(hits[0])
    mdirs = {"lib", "lib/modules", f"lib/modules/{rel}"}
    for p in want:
        d = os.path.dirname(p)
        while d:
            mdirs.add(f"lib/modules/{rel}/{d}")
            d = os.path.dirname(d)
    for d in sorted(mdirs):
        entries.append((d, 0o040755, b"", 0, 0))
    for f in sorted(os.listdir(mdir)):
        if f.startswith("modules."):
            entries.append((f"lib/modules/{rel}/{f}", 0o100644, open(os.path.join(mdir, f), "rb").read(), 0, 0))
    for p in sorted(want):
        entries.append((f"lib/modules/{rel}/{p}", 0o100644, open(os.path.join(mdir, p), "rb").read(), 0, 0))
    print("moduli:", ", ".join(sorted(os.path.basename(p) for p in want)))
if fw_dir:
    root = os.path.join(fw_dir, "lib", "firmware")
    dirs, files = set(["lib/firmware"]), []
    for d, _, fs in os.walk(root):
        rel = os.path.relpath(d, fw_dir)
        dirs.add(rel)
        files += [os.path.join(rel, f) for f in fs]
    for d in sorted(dirs):
        entries.append((d, 0o040755, b"", 0, 0))
    for f in sorted(files):
        entries.append((f, 0o100644, open(os.path.join(fw_dir, f), "rb").read(), 0, 0))
    # The P107 tree inherits firmware-name = "P105.mtprops" from the P105 one;
    # Orchard says the two files are byte-identical.
    mt = os.path.join(fw_dir, "lib/firmware/P107.mtprops")
    if os.path.exists(mt) and "lib/firmware/P105.mtprops" not in files:
        entries.append(("lib/firmware/P105.mtprops", 0o100644, open(mt, "rb").read(), 0, 0))
entries.append(("etc/hostname", 0o100644, b"lazarus-p107\n", 0, 0))
entries.append(("etc/motd", 0o100644,
    b"Project Lazarus - P107 RAM test. Nothing here touches the NAND.\n"
    b"Reboot (hold power+home) returns to iOS.\n", 0, 0))

buf = io.BytesIO()
def put(name, mode, data, maj, mnr, ino):
    nm = name.encode() + b"\0"
    hdr = "070701" + "".join(f"{v:08X}" for v in (
        ino, mode, 0, 0, 1, 0, len(data), 0, 0, maj, mnr, len(nm), 0))
    buf.write(hdr.encode() + nm)
    buf.write(b"\0" * (-(110 + len(nm)) % 4))
    buf.write(data)
    buf.write(b"\0" * (-len(data) % 4))
for i, e in enumerate(entries, 1):
    put(*e, i)
put("TRAILER!!!", 0, b"", 0, 0, 0)
with open(f"{out}/initramfs.cpio", "wb") as f:
    f.write(buf.getvalue())
with open(f"{out}/initramfs.cpio.gz", "wb") as f:
    with gzip.GzipFile(fileobj=f, mode="wb", mtime=0, filename="") as g:
        g.write(buf.getvalue())
PY
(cd "$out" && sha256sum initramfs.cpio.gz deb/busybox deb/*.deb > SHA256SUMS)
cat "$out/SHA256SUMS"
