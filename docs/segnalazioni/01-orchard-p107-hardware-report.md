**Repo:** OrchardLinux/orchard · **Label:** documentation

**Title:** P107 (iPad mini 1 Wi-Fi+Cellular): RAM boot hardware report, GPU/touch/Wi-Fi/BT/audio/sensors on hardware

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
| GPU SGX543MP2 | firmware loaded, microkernel up (2 cores) | dmesg; no GL client tested |
| Touch `apple-z2` | working, real events | 1921 events while touching (needed `P105.mtprops` before linux#484) |
| Buttons | working | VOLUME_UP/DOWN, HOME = KEY_HOMEPAGE; side switch = KEY_MUTE on `gpio-keys-switch` |
| Wi-Fi BCM4334 (`brcmfmac`) | scan OK; WPA2 join needs a fix | needs `brcmfmac-wcc` (separate issue) and a `sup_wpa` fix (separate issue); then WPA2-PSK on 2.4 and 5 GHz, ~31 Mbit/s |
| Bluetooth BCM4334B0 (`hci_uart`) | `hci0` up, fw build 2383 | dmesg; no pairing tested |
| Audio s5l-audio + 2× CS35L19 | playback on both channels (heard) | `aplay` at 48 kHz S16, left-only and right-only tones |
| Battery/charger (PMU, HDQ) | working | capacity, voltage, current, temperature |
| Accelerometer lis3dsh | working | raw x/y/z follow gravity |
| USB gadget ACM + NCM | working | serial shell, SSH over NCM |

Logs, scripts and the exact images: https://github.com/LukeLeFox/project-lazarus-ipad-mini
(`experiments/m1-ram-test/run4*`, `run5*`, `report-run5.txt`).

Happy to open a PR updating `devices/p107/device.toml` (statuses, `tested_by`)
and the two docs above if you prefer that.
