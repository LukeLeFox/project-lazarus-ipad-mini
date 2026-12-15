#!/usr/bin/env bash
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
command -v idevice_id >/dev/null
command -v ideviceinfo >/dev/null
command -v idevicepair >/dev/null
command -v idevicebackup2 >/dev/null
mapfile -t devices < <(idevice_id -l)
if (( ${#devices[@]} != 1 )); then
  echo "Serve esattamente un dispositivo USB visibile a usbmuxd." >&2
  exit 1
fi
device=${devices[0]}
# Validate an existing pairing. Never create or reset one here.
idevicepair -u "$device" validate >/dev/null
encryption=$(ideviceinfo -u "$device" -q com.apple.mobile.backup -k WillEncrypt)
if [[ -z "$encryption" ]]; then
  # Key absent: accepted as "never encrypted" (Luke, 2026-12-15), but only if
  # the domain itself was readable.
  domain=$(ideviceinfo -u "$device" -q com.apple.mobile.backup)
  if [[ "$domain" == *"Version:"* && "$domain" != *"WillEncrypt"* ]]; then
    echo "WillEncrypt assente nel dominio backup: trattato come non cifrato."
    encryption=false
  fi
fi
case "$encryption" in
  false|False|0) ;;
  *) echo "Cifratura attiva o stato non verificabile. Nessuna impostazione modificata." >&2; exit 1 ;;
esac
stamp=$(date -u +%Y%m%dT%H%M%SZ)
dest="preservation/$stamp"
mkdir -p "$dest/backup"
for key in ProductType HardwareModel ProductVersion BuildVersion; do
  printf '%s: ' "$key" >> "$dest/inventory.txt"
  ideviceinfo -s -u "$device" -k "$key" >> "$dest/inventory.txt"
done
idevicebackup2 -u "$device" backup --full "$dest/backup"
# A finished backup has a Status.plist with SnapshotState=finished.
python3 - "$dest/backup" <<'PY'
import pathlib, plistlib, sys
files = list(pathlib.Path(sys.argv[1]).glob("*/Status.plist"))
if len(files) != 1:
    raise SystemExit("Status.plist mancante o ambiguo")
with files[0].open("rb") as f:
    status = plistlib.load(f)
if status.get("SnapshotState") != "finished":
    raise SystemExit("Backup non completato")
print("Backup completato e Status.plist verificato.")
PY
