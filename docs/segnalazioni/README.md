# Segnalazioni upstream / Upstream reports (bozze / drafts)

Bozze pronte, **non ancora inviate**: Luke le rilegge e le invia (o dà l'ok).
Drafts, **not sent yet**: Luke reviews and sends them (or approves).

Verifica di duplicati fatta il 16/12/2026 (gh search su OrchardLinux/*),
aggiornata dopo run6 (desktop Omarchy A dal file disco):

| # | Bozza | Dove | Stato |
|---|---|---|---|
| A | [01-orchard-p107-hardware-report.md](01-orchard-p107-hardware-report.md) | OrchardLinux/orchard, issue | pronta; ora include il desktop (run6). Nessun report P107 dopo #812; #902 tiene il P107 `untested` |
| B | [02-orchard-brcmfmac-wcc.md](02-orchard-brcmfmac-wcc.md) | – | **ritirata**: era un limite del nostro initramfs, Orchard lo gestisce già |
| C | [03-brcmfmac-sup-wpa.md](03-brcmfmac-sup-wpa.md) | linux-wireless (patch, bassa priorità) | **ridimensionata**: con il sistema completo il Wi-Fi funziona; resta un dettaglio del driver |
| D | [04-orchard-kernel-lock-p107.md](04-orchard-kernel-lock-p107.md) | OrchardLinux/orchard, issue | pronta; lock ancora 07247fc (senza DTB P107) |
| E | [05-orchard-p107-wifi-after-suspend.md](05-orchard-p107-wifi-after-suspend.md) | OrchardLinux/orchard, issue | **nuova** (run6); nessun duplicato (cercati suspend, s2idle, "not authorized", brcmfmac resume); #751 (j82, BLE dopo resume) e #870 (P105) sono vicine ma diverse |
| F | [06-orchard-tools-no-kloader-message.md](06-orchard-tools-no-kloader-message.md) | OrchardLinux/tools, issue | **nuova** (run6), piccola, UX. Stesso messaggio già visto in orchard#769 (P105, chiusa come duplicato di #510, causa diversa); nessuna issue sul messaggio in sé |
| – | m1n1 su A5 nei docs | orchard, PR docs | i docs dicono ancora che nessuna A5 l'ha avviato, ma #870/#599 (P105) e noi sì: da proporre dentro A |

Scartati / già fatti:
- `P105.mtprops`: corretto da linux#484 (@lockekk, unito il 16/12/2026).
- `orchard run` e kDFU: già supportato da tools#327 (0.4.17, `guide_first`),
  ma solo con un terminale interattivo; noi lo lanciavamo in background.
- `brcmfmac-wcc` (B): vedi sopra.
- Rete USB lato PC senza indirizzo: NetworkManager di Ubuntu non ha creato
  la connessione per la nuova interfaccia, mentre l'iPad offre DHCP. È del
  PC, non di Orchard.
