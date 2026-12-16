**Repo:** OrchardLinux/orchard · **Label:** documentation

**Title:** P107 (iPad mini 1 Wi-Fi+Cellular): test report, RAM boot and Omarchy A from a disk file

Test report for `devices/p107`, following #812 and #889/#902 (which keep the
P107 `untested` pending a cellular unit). This is a cellular unit: a real
A1455 (iPad2,7, 16 GB, iOS 9.3.6 + iocaste). Everything below was seen on it.
On iOS only two things were written: our SSH key in root's `authorized_keys`
and the temporary `/tmp/orchard-kdfu` (kloader and the patched iBSS); the NAND
and iOS's system were not changed.

## 1. Linux in RAM

kloader (orchard-tools asset) from iOS 9.3.6 → kDFU → patched iBSS 8.4.1
(12H321, `orchard fw build p107 --chain iboot`) → m1n1 → Linux
6.12.0-orchard-apple-armv7, built from OrchardLinux/linux armv7 @ 13a607f.
`orchard run` 0.4.19 with `--kernel/--dtb/--initramfs`, test DTB with
`flash-controller@1200000` disabled. Linux up ~4 s after bootx, ~49 s total.

| Feature | Result | Evidence |
|---|---|---|
| Display simpledrm + `/dev/fb0` writes | working (seen) | white/noise/black written to fb0 |
| Backlight `apple-pmu-wled` | working (seen) | dimmed and restored |
| GPU SGX543MP2 | working | microkernel up (2 cores) |
| Touch `apple-z2` | working, real events | 1921 events while touching (needed `P105.mtprops` before linux#484) |
| Buttons | working | VOLUME_UP/DOWN, HOME = KEY_HOMEPAGE; side switch = KEY_MUTE on `gpio-keys-switch` |
| Wi-Fi BCM4334 (`brcmfmac`) | scan | `iw` scan with the signed regulatory.db; for joining see section 2 |
| Bluetooth BCM4334B0 (`hci_uart`) | `hci0` up, fw build 2383 | no pairing tested |
| Audio s5l-audio + 2× CS35L19 | playback on both channels (heard) | `aplay` at 48 kHz S16, left-only and right-only tones |
| Battery/charger (PMU, HDQ) | working | capacity, voltage, current, temperature |
| Accelerometer lis3dsh | working | raw x/y/z follow gravity |
| USB gadget ACM + NCM | working | serial shell, SSH over NCM |

## 2. Omarchy A 0.6.2 from a disk file

`orchard install omarchy-a --disk`, then `orchard launch --disk` (CLI 0.4.20,
stock kernel 20261216.0658, stock DTB: NAND visible read-only, not mounted).

| Feature | Result |
|---|---|
| Install via kloader over SSH from iOS 9.3.6 | 505 s (965 MB root at 2.2 MB/s) |
| Launch → disk attached → graphical target | 39 s, then ~35 s from the kernel |
| labwc + Quickshell, touch, `wvkbd`, auto-rotate | working |
| GPU | labwc and mpv render through Mesa `apple_sgx_dri` |
| Wi-Fi, NetworkManager + wpa_supplicant 2.12 | WPA2-PSK, 72 Mbit/s link, ~31 Mbit/s download |
| PipeWire audio | sink present, `mpv` audio plays |
| `mpv` H.264, software decode | 426×240: ~40% of both cores, no drops after start; 854×480: ~60%, drops whenever anything else runs |
| Firefox 157 + desktop | memory thrashing on 474 MB (zram 343 MB, PSI io `some` 80%), unusable; the desktop recovers when it closes |

## 3. Suggested states for `devices/p107/device.toml`

| Feature | Seen | Where |
|---|---|---|
| `backlight` | working | RAM: dimmed and restored by eye |
| `gpu_desktop` | working | Omarchy A desktop and mpv on `apple_sgx_dri` |
| `touch` | working | RAM events and the Omarchy A desktop |
| `buttons` | working | volume, home, side switch (KEY_MUTE) |
| `accelerometer` | working | raw axes in RAM; auto-rotate in Omarchy A |
| `wifi` | working | WPA2-PSK under Omarchy A |
| `battery` | working | capacity, voltage, current, temperature |
| `usb_network` | working | NCM, SSH in RAM and under Omarchy A |
| `audio_output` | working | both channels by ear (RAM); mpv audio (Omarchy A) |
| `suspend` / `resume` | enters s2idle and resumes, but Wi-Fi is lost (below) | Omarchy A |
| `bluetooth_input`, `bluetooth_audio` | only `hci0` up, nothing paired | RAM |
| `storage_read`, `screen_off`, `charging` | not checked | – |

Add `LukeLeFox` to `tested_by` if that helps.

## 4. Notes from the tests

- **Wi-Fi after suspend:** twice, after an s2idle resume the radio came back
  as a new USB device (`0a5c:bd1a`, "device firmware changed") and stayed
  `Device is not authorized for usage`, so `wlan0` was gone.
  `echo 1 > /sys/bus/usb/devices/1-3/authorized` brought it back and
  NetworkManager reconnected. The disk over USB survived the same suspends.
- **Kernel lock:** `kernel/build p107` at the lock 07247fc fails with
  "Missing DTB s5l8942x-p107" (the DTB came with linux#436); we built from
  armv7 @ 13a607f.
- **CLI message:** `install --disk --no-kloader` with the iPad in iOS prints
  "This iPadOS version isn't supported yet / … needs iPadOS ." (as in #769);
  without `--no-kloader` the install works.
- **Docs:** `docs/platforms/apple-armv7.md` and `docs/bring-up/armv7-m1n1.md`
  still say no A5 board has run m1n1; the P107 (and the P105 in #599/#870) has.

Logs and scripts: https://github.com/LukeLeFox/project-lazarus-ipad-mini
(`experiments/m1-ram-test/`, `experiments/m2-omarchy-live/`).

Happy to open a PR with the states above, and to run more tests on this unit
(for example storage read, Bluetooth pairing, charging) if useful.
