**Repo:** OrchardLinux/orchard (issue, label bug) + OrchardLinux/linux armv7
(PR with the patch; the same patch is meant for linux-wireless)

**Title:** P107 Wi-Fi: WPA2 never completes, the BCM4334 firmware supplicant swallows EAPOL (brcmfmac never clears sup_wpa)

**Symptom** (wpa_supplicant 2.11, static, P107, firmware 6.25.65.182): the
client associates, stays in `ASSOCIATED`, and after 10 s deauthenticates
itself (`reason=3 locally_generated=1`). No EAPOL frame reaches the host.

**Cause**, two parts:
1. The firmware answers the `sup_wpa` iovar, so brcmfmac sets FWSUP and
   advertises `NL80211_EXT_FEATURE_4WAY_HANDSHAKE_STA_PSK`; wpa_supplicant
   then offloads the handshake. With this firmware the offload completed
   once in many attempts.
2. Without offload (`brcmfmac.feature_disable=0x2000`, FWSUP is bit 13) the
   firmware still has `sup_wpa=1` from boot and consumes the EAPOL frames:
   brcmfmac sets `sup_wpa` to 1 for offload but never back to 0.

**Fix:** read `sup_wpa` when no offload is used and clear it if set
(patch below). With the patch and `feature_disable=0x2000`: dmesg
`firmware supplicant was on (1), disabling`, 8 EAPOL frames, `COMPLETED`,
DHCP and internet; WPA2-PSK on 2.4 GHz and 5 GHz (also on a WPA2/WPA3
transition network, as WPA2-PSK), ~31 Mbit/s download. Confirmed from a cold
boot.

**Caveat:** `devices/p105/device.toml` records the P105 (same chip and
firmware) joining WPA2 under Omarchy A with NetworkManager, so the AP, the
band or the supplicant version may matter; part 2 is still a driver bug on
its own (the driver relies on a firmware default).

Patch: https://github.com/LukeLeFox/project-lazarus-ipad-mini/tree/main/patches/linux
For the kernel PR it needs a real `Signed-off-by:` (Developer Certificate of
Origin) from the person sending it.
