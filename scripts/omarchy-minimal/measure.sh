#!/bin/bash
# Read-only snapshot of memory and pressure on a running Omarchy A, over the
# USB SSH that `orchard install` set up (`ssh ipad`). Nothing is written on the
# iPad. Prints a report on stdout; run it a few minutes after the desktop is up,
# with no app touched, for an "at rest" number.
#
#   scripts/omarchy-minimal/measure.sh [LABEL] > report.txt
#
# No network names, addresses or identifiers are printed.
set -euo pipefail
label=${1:-snapshot}
host=${LAZARUS_SSH_HOST:-ipad}
ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" LABEL="$label" bash -s <<'REMOTE' 2>&1 \
  | grep -v -E 'post-quantum|store now, decrypt later|upgraded'
set -u
export LC_ALL=C
echo "# lazarus-measure: $LABEL"
echo "date: $(date -u +%FT%TZ)  uptime_s: $(cut -d' ' -f1 /proc/uptime)  load: $(cut -d' ' -f1-3 /proc/loadavg)"
echo "session: $(head -n1 ~/.config/lazarus/session 2>/dev/null || echo full)"
echo "kernel: $(uname -r)"
echo
echo "## boot"
systemd-analyze 2>/dev/null | head -2 || true
echo
echo "## meminfo (MB)"
awk '/^(MemTotal|MemFree|MemAvailable|Buffers|Cached|Shmem|AnonPages|Mapped|SwapTotal|SwapFree|Slab|KernelStack|PageTables):/ {printf "%-14s %7.1f\n", $1, $2/1024}' /proc/meminfo
echo
echo "## zram"
for z in /sys/block/zram*; do
  [ -r "$z/mm_stat" ] || continue
  awk -v n="${z##*/}" '{printf "%s data %.1f MB, compressed %.1f MB, in RAM %.1f MB\n", n, $1/1048576, $2/1048576, $3/1048576}' "$z/mm_stat"
done
echo
echo "## PSI (avg10 avg60 avg300)"
for r in cpu memory io; do
  [ -r /proc/pressure/$r ] || continue
  while read -r kind a10 a60 a300 _; do
    printf '%-7s %-5s %s %s %s\n' "$r" "$kind" "${a10#avg10=}" "${a60#avg60=}" "${a300#avg300=}"
  done < /proc/pressure/$r
done
echo
echo "## vmstat 1 s x 5 (si/so swap in/out KB/s, bi/bo disk KB/s)"
vmstat 1 5 | sed -n '2,7p'
echo
echo "## processes by RSS (MB), top 25"
ps -eo rss=,user=,comm= --sort=-rss | head -25 | awk '{printf "%7.1f  %-8s %s\n", $1/1024, $2, $3}'
echo "total RSS of all processes: $(ps -eo rss= | awk '{s+=$1} END {printf "%.1f MB", s/1024}')"
echo
echo "## tablet's processes by PSS (MB), from smaps_rollup"
for p in /proc/[0-9]*; do
  [ -O "$p" ] || continue
  pss=$(awk '/^Pss:/ {print $2}' "$p/smaps_rollup" 2>/dev/null) || continue
  [ -n "$pss" ] && printf '%s %s\n' "$pss" "$(cat "$p/comm")"
done | sort -rn | awk '{t+=$1; if (NR<=20) printf "%7.1f  %s\n", $1/1024, $2} END {printf "total PSS (tablet): %.1f MB\n", t/1024}'
echo
echo "## desktop pieces running"
for c in labwc quickshell qs foot wvkbd-mobintl-v omarchy-keyboar udiskie udisksd pipewire wireplumber firefox mpv; do
  n=$(pgrep -c -x "$c" 2>/dev/null || true)
  [ "${n:-0}" -gt 0 ] && echo "$c: $n"
done
echo
echo "## Wi-Fi"
nmcli -t -f DEVICE,STATE device 2>/dev/null | grep '^wlan' || echo "no wlan device"
REMOTE
