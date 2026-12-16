> **RITIRATA / WITHDRAWN (16/12/2026, run6).** Non inviare. In Omarchy A
> `brcmfmac_wcc` si carica da solo tramite request_module, e
> `examples/hardware-check/init` di Orchard apre già
> `/proc/sys/kernel/modprobe`. Il fallimento di run3 era del nostro
> initramfs, che chiudeva il percorso di modprobe. Do not send: the failure
> came from our own initramfs; Orchard's payloads already handle it.

**Repo:** OrchardLinux/orchard · **Label:** bug

**Title:** P105/P107 RAM payloads: brcmfmac fails to probe without brcmfmac-wcc

On the P107 (BCM4334/3 over USB, firmware 6.25.65.182) `brcmfmac` loads the
firmware and then the probe fails because the vendor module is missing:
`brcmf_fwvid_request_module: mod=wcc: failed 256` then `brcmf_fwvid_attach failed` (no `brcmfmac-wcc.ko` in the payload, and
the RAM init blocks module autoloading). With `brcmfmac-wcc.ko` added and
`/proc/sys/kernel/modprobe` pointing at modprobe while the modules load,
`wlan0` appears.

The A7 path already handles this (`system/defaults/usr/lib/orchard/a7-wifi-start`
runs `modprobe brcmfmac_wcc`); `examples/minimal-boot` and the A5 boards do
not. Suggestion: ship `brcmfmac-wcc` with `brcmfmac` wherever the RAM payload
carries Wi-Fi, and load it explicitly (or allow request_module during the
module load window).

Seen on a real P107; details in run3 of
https://github.com/LukeLeFox/project-lazarus-ipad-mini (`experiments/m1-ram-test/`).
