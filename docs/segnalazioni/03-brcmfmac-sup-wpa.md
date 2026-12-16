> **RIDIMENSIONATA (16/12/2026, run6).** Con il kernel stock di Orchard,
> NetworkManager 1.58 e wpa_supplicant 2.12, il P107 si collega in WPA2
> sulla stessa rete con l'offload del firmware (FWSUP). Il guasto di run3/run4
> riguardava il nostro ambiente minimo (wpa_supplicant 2.11 statico dei
> recovery tools, avviato a mano). **Non è un bug che blocca il Wi-Fi.**
> Resta un dettaglio del driver (punto 2 sotto), utile solo a chi spegne
> l'offload. Proposta: non aprire una issue Orchard; al massimo mandare la
> patch a linux-wireless come miglioramento, dopo averla provata anche con
> wpa_supplicant 2.12. Decide Luke.

**Repo:** linux-wireless (patch, low priority) · optionally an FYI comment
on OrchardLinux/linux armv7

**Title:** wifi: brcmfmac: clear the firmware supplicant when the host does the 4-way handshake

**What we saw.** On the P107 (BCM4334/3 over HSIC, firmware 6.25.65.182)
with a static wpa_supplicant 2.11 started by hand, the client associated,
stayed in `ASSOCIATED`, and deauthenticated itself after 10 s
(`reason=3 locally_generated=1`) with no EAPOL frame reaching the host. With
Omarchy A (stock Orchard kernel, NetworkManager, wpa_supplicant 2.12) the
same AP works with the handshake offloaded, so the offload itself is fine
with a current supplicant.

**The driver detail.** brcmfmac sets the `sup_wpa` iovar to 1 when it
offloads the handshake, but never sets it back to 0 when it does not. The
firmware boots with `sup_wpa=1`, so with offload turned off
(`brcmfmac.feature_disable=0x2000`, FWSUP is bit 13) the firmware still
consumes the EAPOL frames and the host handshake never completes. The patch
reads `sup_wpa` when no offload is used and clears it if set; with it and
`feature_disable=0x2000`: `firmware supplicant was on (1), disabling`,
8 EAPOL frames, `COMPLETED`, WPA2-PSK on 2.4 and 5 GHz from a cold boot.

**Not yet known:** whether wpa_supplicant 2.11 with offload fails because of
the version or because of our configuration (we did not retry 2.11 under
Omarchy).

Patch: https://github.com/LukeLeFox/project-lazarus-ipad-mini/tree/main/patches/linux
It needs a real `Signed-off-by:` (Developer Certificate of Origin) from the
person sending it.
