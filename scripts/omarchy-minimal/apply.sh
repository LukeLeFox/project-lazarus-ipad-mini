#!/bin/bash
# Apply the Project Lazarus "minimal session" test files to a COPY of an
# Omarchy A disk file (orchard install --disk), offline, on the computer.
# Nothing is written to the iPad. The disk must not be in use (no
# `orchard launch --disk` serving it).
#
#   scripts/omarchy-minimal/apply.sh DISK.img [full|minimal]
#
# Writes into the root partition (ext4, found through the GPT, 4 KiB sectors):
#   /home/tablet/.config/labwc/autostart      (session chooser, see autostart)
#   /home/tablet/.config/lazarus/session      (full or minimal, default minimal)
#   /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf
# and keeps the previous autostart as autostart.omarchy.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
img=${1:?usage: apply.sh DISK.img [full|minimal]}
mode=${2:-minimal}
[[ $mode == full || $mode == minimal ]] || { echo "mode: full or minimal" >&2; exit 2; }
[[ -f $img ]] || { echo "no such file: $img" >&2; exit 1; }
case $(basename "$img") in
  omarchy-a-p107.img) echo "refusing: that is the run6 disk, work on a copy" >&2; exit 1 ;;
esac
if pgrep -af "orchard (launch|install)" | grep -qF -- "$(basename "$img")"; then
  echo "refusing: the disk is being served" >&2; exit 1
fi

# Root partition: the GPT's second entry, 4096-byte sectors (orchard's layout).
start=$(fdisk -b 4096 -l "$img" | awk -v i="${img}2" '$1 == i {print $2}')
[[ -n $start ]] || { echo "no root partition found" >&2; exit 1; }
dev="$img?offset=$((start * 4096))"
debugfs -R "stats" "$dev" 2>/dev/null | grep -q 'volume name: *omarchy-a' \
  || { echo "partition 2 is not the omarchy-a root" >&2; exit 1; }

work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
printf '%s\n' "$mode" > "$work/session"
cp "$here/autostart" "$work/autostart"
cp "$here/powerd-no-idle.conf" "$work/powerd.conf"

has() { debugfs -R "stat $1" "$dev" 2>/dev/null | grep -q '^Inode:'; }
cmds=$work/cmds
: > "$cmds"
if ! has /home/tablet/.config/labwc/autostart.omarchy; then
  echo "dump /home/tablet/.config/labwc/autostart $work/autostart.omarchy" | debugfs -f - "$dev" >/dev/null 2>&1
  echo "write $work/autostart.omarchy /home/tablet/.config/labwc/autostart.omarchy" >> "$cmds"
  echo "sif /home/tablet/.config/labwc/autostart.omarchy uid 1000" >> "$cmds"
  echo "sif /home/tablet/.config/labwc/autostart.omarchy gid 1000" >> "$cmds"
fi
{
  echo "rm /home/tablet/.config/labwc/autostart"
  echo "write $work/autostart /home/tablet/.config/labwc/autostart"
  echo "sif /home/tablet/.config/labwc/autostart mode 0100755"
  echo "sif /home/tablet/.config/labwc/autostart uid 1000"
  echo "sif /home/tablet/.config/labwc/autostart gid 1000"
  has /home/tablet/.config/lazarus || echo "mkdir /home/tablet/.config/lazarus"
  echo "sif /home/tablet/.config/lazarus uid 1000"
  echo "sif /home/tablet/.config/lazarus gid 1000"
  has /home/tablet/.config/lazarus/session && echo "rm /home/tablet/.config/lazarus/session"
  echo "write $work/session /home/tablet/.config/lazarus/session"
  echo "sif /home/tablet/.config/lazarus/session mode 0100644"
  echo "sif /home/tablet/.config/lazarus/session uid 1000"
  echo "sif /home/tablet/.config/lazarus/session gid 1000"
  has /etc/systemd/system/omarchy-powerd.service.d || echo "mkdir /etc/systemd/system/omarchy-powerd.service.d"
  echo "sif /etc/systemd/system/omarchy-powerd.service.d uid 0"
  echo "sif /etc/systemd/system/omarchy-powerd.service.d gid 0"
  has /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf \
    && echo "rm /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf"
  echo "write $work/powerd.conf /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf"
  echo "sif /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf mode 0100644"
  echo "sif /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf uid 0"
  echo "sif /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf gid 0"
} >> "$cmds"
debugfs -w -f "$cmds" "$dev" 2>&1 | grep -v -E '^debugfs [0-9]|^debugfs: ' || true

# Check: the filesystem is consistent and the files are what we wrote.
part=$work/check
e2fsck -fn "$dev" > "$part" 2>&1 || { cat "$part"; echo "e2fsck found problems" >&2; exit 1; }
for f in /home/tablet/.config/labwc/autostart /home/tablet/.config/lazarus/session \
         /etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf; do
  debugfs -R "stat $f" "$dev" 2>/dev/null | awk -v f="$f" '/^Inode:/ {mode=$6} /^User:/ {print f": uid "$2" gid "$4" mode "mode}'
done
echo "session: $(debugfs -R 'cat /home/tablet/.config/lazarus/session' "$dev" 2>/dev/null)"
echo "e2fsck: clean"
