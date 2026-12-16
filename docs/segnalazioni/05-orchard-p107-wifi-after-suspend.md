**Repo:** OrchardLinux/orchard · **Label:** bug

**Title:** P107: Wi-Fi gone after suspend, the BCM4334 comes back "not authorized for usage"

Omarchy A 0.6.2 from a disk file (`orchard launch --disk`, CLI 0.4.20,
kernel `linux-orchard-dev-apple-armv7` 20261216.0658-1) on a P107 (iPad mini
1, BCM4334/3 on the internal HSIC/EHCI bus, firmware 6.25.65.182).

**What happens.** After an s2idle suspend and resume, `wlan0` is gone and
NetworkManager shows no Wi-Fi device. Seen twice in one session (once about
1 s after an OOM kill, once while idle). dmesg on resume:

```
PM: suspend entry (s2idle)
...
usb 1-3: reset high-speed USB device number 3 using ehci-platform
usb 1-3: device firmware changed
usb 1-3: USB disconnect, device number 3
...
usb 1-3: new high-speed USB device number 4 using ehci-platform
usb 1-3: New USB device found, idVendor=0a5c, idProduct=bd1a, bcdDevice= 0.01
usb 1-3: Device is not authorized for usage
```

The radio lost its firmware during suspend, came back as a new device
(the bootloader ID `0a5c:bd1a`), and stays unauthorized
(`/sys/bus/usb/devices/1-3/authorized` = 0 while
`usb1/authorized_default` = 1), so brcmfmac never binds again.

**Workaround.** `echo 1 > /sys/bus/usb/devices/1-3/authorized`: brcmfmac
loads the firmware, `wlan0` returns and NetworkManager reconnects by itself
within seconds. To avoid it during tests:
`systemctl mask sleep.target suspend.target`.

**For comparison:** the disk over USB survives the same suspend:
`orchard-disk-usb` reports "the computer is gone", opens a new session and
sends the owed requests again (the P105 freeze in #870 may be related).

**Questions:** is something deauthorizing the HSIC device on purpose (as
part of the radio power sequence, like `a7-wifi-start` on A7)? If so, a
resume hook that authorizes it again, or keeping the radio powered across
s2idle, would fix it. Happy to test patches on the P107.
