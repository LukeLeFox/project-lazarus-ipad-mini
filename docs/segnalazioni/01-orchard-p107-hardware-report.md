**Repo:** OrchardLinux/orchard · **Label:** documentation

**Title:** P107 (iPad mini 1 Wi-Fi+Cellular): hardware report, RAM boot and Omarchy A from a disk file

Hardware report for `devices/p107`, following #812 and #889/#902 (which keep
the P107 `untested` pending a cellular unit). Everything below was seen on a
real A1455 (iPad2,7, 16 GB, iOS 9.3.6 + iocaste), Linux in RAM, iOS and NAND
untouched (test DTB with `flash-controller@1200000` disabled).

**Boot route:** kloader (orchard-tools asset) from iOS 9.3.6 → kDFU → patched
iBSS 8.4.1 (12H321, `orchard fw build p107 --chain iboot`) → m1n1 → Linux
6.12.0-orchard-apple-armv7 built from OrchardLinux/linux armv7 @ 13a607f
(the lock 07247fc has no P107 DTB, see the separate issue). `orchard run`
0.4.19 with `--kernel/--dtb/--initramfs`; Linux up ~4 s after bootx, ~49 s
total. Note for the docs: `docs/platforms/apple-armv7.md` and
`docs/bring-up/armv7-m1n1.md` still say no A5 board has run m1n1; the P107
(and the P105 in #599/#870) has.

| Feature | Result | Evidence |
|---|---|---|
| Display simpledrm + `/dev/fb0` writes | working (seen) | white/noise/black written to fb0 |
| Backlight `apple-pmu-wled` | working (seen) | dimmed and restored |
| GPU SGX543MP2 | working | microkernel up (2 cores); under Omarchy A labwc and mpv render through Mesa `apple_sgx_dri` |
| Touch `apple-z2` | working, real events | 1921 events while touching (needed `P105.mtprops` before linux#484) |
| Buttons | working | VOLUME_UP/DOWN, HOME = KEY_HOMEPAGE; side switch = KEY_MUTE on `gpio-keys-switch` |
| Wi-Fi BCM4334 (`brcmfmac`) | working | under Omarchy A (stock kernel, NetworkManager, wpa_supplicant 2.12): WPA2-PSK, 72 Mbit/s link, ~31 Mbit/s download. Lost after suspend, see the separate issue |
| Bluetooth BCM4334B0 (`hci_uart`) | `hci0` up, fw build 2383 | dmesg; no pairing tested |
| Audio s5l-audio + 2× CS35L19 | playback on both channels (heard) | `aplay` at 48 kHz S16, left-only and right-only tones |
| Battery/charger (PMU, HDQ) | working | capacity, voltage, current, temperature |
| Accelerometer lis3dsh | working | raw x/y/z follow gravity |
| USB gadget ACM + NCM | working | serial shell, SSH over NCM |

**Omarchy A 0.6.2 from a disk file** (`orchard install omarchy-a --disk`,
then `orchard launch --disk`, CLI 0.4.20, stock kernel
20261216.0658, NAND visible read-only and not mounted):

| Feature | Result |
|---|---|
| Install via kloader over SSH from iOS 9.3.6 | 505 s (965 MB root at 2.2 MB/s) |
| Launch → disk attached → graphical target | 39 s, then ~35 s from the kernel |
| labwc + Quickshell, touch, `wvkbd`, auto-rotate | working |
| Wi-Fi with NetworkManager | working (above) |
| PipeWire audio | sink present, `mpv` audio plays |
| `mpv` H.264, software decode | 426×240: ~40% of both cores, no drops after start; 854×480: ~60%, drops whenever anything else runs |
| Firefox 157 + desktop | memory thrashing on 474 MB (zram 343 MB, PSI io `some` 80%), unusable; desktop recovers when it closes |

Logs, scripts and the exact images: https://github.com/LukeLeFox/project-lazarus-ipad-mini
(`experiments/m1-ram-test/run4*`, `run5*`, `report-run5.txt`; desktop run in `experiments/m2-omarchy-live/`).

Happy to open a PR updating `devices/p107/device.toml` (statuses, `tested_by`)
and the two docs above if you prefer that.
