#!/usr/bin/env bash
# Project Lazarus "full" RAM initramfs for the P107: everything the RAM test
# needs. Inputs (all built on this host, never fetched from the iPad):
#   build/p107-initramfs/deb/busybox   ./scripts/build-p107-initramfs.sh
#   build/p107-fwp/lib/firmware        orchard fw build p107 --type peripheral
#   build/p107-kernel/lib/modules      sources/orchard/kernel/build p107 ...
#   build/ram-tools-arm/bin            sources/orchard/boot/initramfs/recovery/build-tools --arch arm
#   build/p107-wifi-fix/brcmfmac.ko    ./scripts/build-p107-brcmfmac-fix.sh (WPA2 fix)
#   wireless-regdb (Debian bookworm, signed regulatory.db), fetched here
#   LAZARUS_SSH_PUBKEY (default ~/.ssh/lazarus_ipad_ed25519.pub): the one key
#     Dropbear accepts. A public key only; nothing secret goes in the image.
# Output: build/p107-initramfs-full/initramfs.cpio.gz (reproducible).
set -euo pipefail
cd "$(dirname "$0")/.."
out=build/p107-initramfs-full
pub=${LAZARUS_SSH_PUBKEY:-$HOME/.ssh/lazarus_ipad_ed25519.pub}
for need in build/p107-initramfs/deb/busybox build/p107-fwp/lib/firmware \
            build/p107-kernel/lib/modules build/ram-tools-arm/bin \
            build/p107-wifi-fix/brcmfmac.ko "$pub"; do
    [[ -e $need ]] || { echo "Manca $need" >&2; exit 1; }
done
rm -rf "$out"; mkdir -p "$out/regdb"

podman run --rm -v "$PWD/$out/regdb:/out:Z" docker.io/library/debian:bookworm sh -euc '
  apt-get update -qq
  cd /tmp && apt-get download -qq wireless-regdb
  deb=$(ls wireless-regdb_*_all.deb); dpkg-deb -x "$deb" /tmp/x; cp "$deb" /out/
  cp /tmp/x/lib/firmware/regulatory.db-upstream /out/regulatory.db
  cp /tmp/x/lib/firmware/regulatory.db.p7s-upstream /out/regulatory.db.p7s
'

# Orchard builds the tools with debug info; ship stripped copies.
mkdir -p "$out/tools"
for t in dropbear dropbearkey wpa_supplicant wpa_cli iw; do
    llvm-strip --strip-all -o "$out/tools/$t" "build/ram-tools-arm/bin/$t"
done

python3 -I - "$out" "$pub" <<'PY'
import gzip, io, os, sys
out, pub = sys.argv[1], sys.argv[2]
MODULES = ["apple-z2", "brcmfmac", "hci_uart"]   # loaded by init, in order
# brcmfmac: no firmware 4-way handshake offload (FWSUP, bit 13); with the
# patched module the host supplicant gets the EAPOL frames.
MODULE_ARGS = {"brcmfmac": "feature_disable=0x2000"}
EXTRA = ["brcmfmac-wcc"]                          # requested by brcmfmac itself
TOOLS = {  # Orchard's ram-tools.toml paths
    "dropbear": "usr/sbin/dropbear", "dropbearkey": "usr/bin/dropbearkey",
    "wpa_supplicant": "usr/sbin/wpa_supplicant", "wpa_cli": "usr/bin/wpa_cli",
    "iw": "usr/sbin/iw",
}
E, seen = [], set()
def d(p):
    parts = p.split("/")
    for i in range(1, len(parts) + 1):
        q = "/".join(parts[:i])
        if q not in seen:
            seen.add(q); E.append((q, 0o040755, b"", 0, 0))
def f(p, data, mode=0o100644):
    d(os.path.dirname(p)) if os.path.dirname(p) else None
    E.append((p, mode, data, 0, 0))
rd = lambda p: open(p, "rb").read()

for x in ["bin", "sbin", "usr/bin", "usr/sbin", "dev", "proc", "sys", "run", "tmp", "var", "etc/lazarus", "etc/dropbear"]:
    d(x)
d("root"); E[-1] = ("root", 0o040700, b"", 0, 0)
E.append(("dev/console", 0o020600, b"", 5, 1))
f("bin/busybox", rd("build/p107-initramfs/deb/busybox"), 0o100755)
f("init", rd("scripts/initramfs/init"), 0o100755)
f("usr/bin/lazarus-test", rd("scripts/initramfs/lazarus-test"), 0o100755)
f("usr/bin/lazarus-wifi", rd("scripts/initramfs/lazarus-wifi"), 0o100755)
f("usr/share/udhcpc/default.script", rd("scripts/initramfs/udhcpc.script"), 0o100755)
f("etc/udhcpc/default.script", rd("scripts/initramfs/udhcpc.script"), 0o100755)  # Debian BusyBox default
for name, path in TOOLS.items():
    f(path, rd(f"{out}/tools/{name}"), 0o100755)
f("etc/hostname", b"lazarus-p107\n")
f("etc/passwd", b"root:x:0:0:root:/root:/bin/sh\n")
f("etc/group", b"root:x:0:\n")
f("etc/shadow", b"root:*:0:0:99999:7:::\n", 0o100600)
f("etc/shells", b"/bin/sh\n")
f("etc/lazarus/modules", "".join(f"{m} {MODULE_ARGS.get(m, '')}".rstrip() + "\n" for m in MODULES).encode())
f("etc/motd", b"Project Lazarus - P107 full RAM test. Nothing here touches the NAND.\n"
              b"  lazarus-test        report of every peripheral\n"
              b"  lazarus-wifi SSID   join a network (passphrase asked, RAM only)\n"
              b"  ssh root@10.77.0.2  from the computer, over USB (key only)\n"
              b"Reboot (power+home or 'reboot') returns to iOS.\n")
d("root/.ssh"); E[-1] = ("root/.ssh", 0o040700, b"", 0, 0)
key = rd(pub).strip()
if not key.startswith(b"ssh-") or b"PRIVATE" in key:
    raise SystemExit("LAZARUS_SSH_PUBKEY non è una chiave pubblica")
f("root/.ssh/authorized_keys", key + b"\n", 0o100600)

# Firmware: Orchard's recipe output, the P105.mtprops name the P107 DT asks
# for, and the signed regulatory database.
fw = "build/p107-fwp"
for root, _, files in sorted(os.walk(f"{fw}/lib/firmware")):
    for n in sorted(files):
        p = os.path.join(root, n); f(os.path.relpath(p, fw), rd(p))
f("lib/firmware/P105.mtprops", rd(f"{fw}/lib/firmware/P107.mtprops"))
f("lib/firmware/regulatory.db", rd(f"{out}/regdb/regulatory.db"))
f("lib/firmware/regulatory.db.p7s", rd(f"{out}/regdb/regulatory.db.p7s"))

# Modules with their dependencies.
kroot = "build/p107-kernel/lib/modules"; rel = os.listdir(kroot)[0]; mdir = f"{kroot}/{rel}"
dep = {}
for line in open(f"{mdir}/modules.dep"):
    k, _, v = line.partition(":"); dep[k] = v.split()
want = set()
def add(p):
    if p not in want:
        want.add(p); [add(q) for q in dep.get(p, [])]
for m in MODULES + EXTRA:
    hits = [k for k in dep if os.path.basename(k).split(".ko")[0] in (m, m.replace("-", "_"), m.replace("_", "-"))]
    if len(hits) != 1: raise SystemExit(f"modulo {m}: {hits}")
    add(hits[0])
for n in sorted(os.listdir(mdir)):
    if n.startswith("modules."): f(f"lib/modules/{rel}/{n}", rd(f"{mdir}/{n}"))
PATCHED = {"brcmfmac.ko": "build/p107-wifi-fix/brcmfmac.ko"}
for p in sorted(want):
    f(f"lib/modules/{rel}/{p}", rd(PATCHED.get(os.path.basename(p), f"{mdir}/{p}")))
print("moduli:", " ".join(sorted(os.path.basename(p) for p in want)))

buf = io.BytesIO()
def put(name, mode, data, maj, mnr, ino):
    nm = name.encode() + b"\0"
    buf.write(("070701" + "".join(f"{v:08X}" for v in (ino, mode, 0, 0, 1, 0, len(data), 0, 0, maj, mnr, len(nm), 0))).encode() + nm)
    buf.write(b"\0" * (-(110 + len(nm)) % 4)); buf.write(data); buf.write(b"\0" * (-len(data) % 4))
for i, e in enumerate(E, 1): put(*e, i)
put("TRAILER!!!", 0, b"", 0, 0, 0)
with open(f"{out}/initramfs.cpio.gz", "wb") as fh:
    with gzip.GzipFile(fileobj=fh, mode="wb", mtime=0, filename="") as g: g.write(buf.getvalue())
print("file:", len(E))
PY
(cd "$out" && sha256sum initramfs.cpio.gz regdb/* tools/* > SHA256SUMS && cat SHA256SUMS)
ls -la "$out/initramfs.cpio.gz"
