# Segnalazioni upstream / Upstream reports (bozze / drafts)

Bozze pronte, **non ancora inviate**: Luke le rilegge e le invia (o dà l'ok).
Drafts, **not sent yet**: Luke reviews and sends them (or approves).

Verifica di duplicati fatta il 16/12/2026 (gh search su OrchardLinux/*):

| # | Bozza | Dove | Stato upstream al 16/12 |
|---|---|---|---|
| A | [01-orchard-p107-hardware-report.md](01-orchard-p107-hardware-report.md) | OrchardLinux/orchard, issue | nessun report P107 dopo #812; #902 tiene il P107 `untested` in attesa di un'unità cellular |
| B | [02-orchard-brcmfmac-wcc.md](02-orchard-brcmfmac-wcc.md) | OrchardLinux/orchard, issue | niente per A5; per A7 `a7-wifi-start` carica già `brcmfmac_wcc` |
| C | [03-brcmfmac-sup-wpa.md](03-brcmfmac-sup-wpa.md) | issue orchard + PR OrchardLinux/linux (armv7) / linux-wireless | niente in nessun repo OrchardLinux |
| D | [04-orchard-kernel-lock-p107.md](04-orchard-kernel-lock-p107.md) | OrchardLinux/orchard, issue | lock ancora 07247fc (senza DTB P107) |
| – | m1n1 su A5 nei docs | orchard, PR docs | i docs dicono ancora che nessuna A5 l'ha avviato, ma #870/#599 (P105) e noi sì: da proporre dentro A |

Scartati / già fatti:
- `P105.mtprops`: corretto da linux#484 (@lockekk, unito il 16/12/2026).
- `orchard run` e kDFU: già supportato da tools#327 (0.4.17, `guide_first`),
  ma solo con un terminale interattivo; noi lo lanciavamo in background.
