# run7 — Omarchy A minimal / Omarchy A without Quickshell

Stato 16/12/2026: **provato sull'iPad** (ok di Luke), risultati in fondo.
Nessuna scrittura NAND; su iOS solo ciò che `orchard launch` fa sempre
(kloader e iBSS in `/tmp/orchard-kdfu`).

Status: **tested on the iPad**, results at the end.

## Obiettivo / Goal

Capire quanto costa Quickshell (pannello, blocco schermo, launcher, sfondo) sui
474 MB del P107, confrontando nella stessa copia del disco:

- **full**: Omarchy A come installato in run6;
- **minimal**: labwc senza Quickshell, con rotazione, interruttore laterale,
  tastiera a schermo e un terminale `foot` aperto all'avvio.

Obiettivo indicativo: 200 MB di `MemAvailable` a riposo. Browser e video in
prove separate, dopo il confronto. Debian minimal e Alpine solo dopo.

## Cosa è stato preparato / What was prepared

- Copia sparsa del disco di run6:
  `~/.local/share/orchard/disks/omarchy-a-p107-minimal.img`. Il disco di run6
  (`omarchy-a-p107.img`) non è stato modificato: hash sha256 uguale prima e
  dopo (536dfb49…).
- [`scripts/omarchy-minimal/apply.sh`](../../scripts/omarchy-minimal/apply.sh):
  scrive nella copia, offline con `debugfs` (partizione root ext4 trovata nella
  GPT a settori da 4 KiB), poi controlla con `e2fsck -fn` (pulito). Rifiuta il
  disco di run6 e un disco in uso. File scritti:
  - `/home/tablet/.config/labwc/autostart`: sceglie la sessione da
    `~/.config/lazarus/session` (`full` o `minimal`); l'originale resta in
    `autostart.omarchy`. È il file che Omarchy lascia all'utente, e nessuna
    migrazione lo sostituisce (solo quelli che puntano ai vecchi percorsi).
  - `/home/tablet/.config/lazarus/session` = `minimal`.
  - `/etc/systemd/system/omarchy-powerd.service.d/lazarus-no-idle.conf`:
    `OMARCHY_POWERD_IDLE_SECONDS=0`.
- [`scripts/omarchy-minimal/measure.sh`](../../scripts/omarchy-minimal/measure.sh):
  istantanea in sola lettura via `ssh ipad`: `MemAvailable` e meminfo, zram,
  PSI cpu/memoria/I/O, vmstat, processi per RSS, processi di `tablet` per PSS,
  pezzi del desktop attivi, stato Wi-Fi. Niente nomi di rete o indirizzi.

## Cosa la sessione minimal toglie, e perché funziona / What minimal drops

Letto dalla copia del disco (`/usr/share/omarchy/default/labwc/autostart`,
`/usr/libexec/arch-ipad-login-session`) e dal sorgente di `omarchy-powerd`
(OrchardLinux/omarchy-a, `desktop/configuration/powerd.c`):

| Pezzo | full | minimal | Nota |
|---|---|---|---|
| labwc (GLES2 sulla SGX) | sì | sì | stessa sessione greetd, stesso ambiente GPU |
| scala e rotazione dello schermo | sì | sì | `arch-ipad-scale-output`, `arch-ipad-rotate-output` |
| interruttore laterale | sì | sì | `omarchy-mute-switch` |
| tastiera a schermo | sì | sì | `omarchy-keyboard run`; si apre da sola sui campi di testo (labwc la avvisa) |
| Quickshell | sì | **no** | pannello, launcher, sfondo, **blocco schermo** |
| auto-luminosità | sì | no | spenta finché non la si attiva |
| udiskie + udisksd | sì | **no** | ~22 MB; l'autostart li avvia se esiste un bus USB host, e il P107 ne ha uno solo per il chip Wi-Fi |
| terminale `foot` | no | sì | da lì si lanciano mpv, firefox ecc. |
| PipeWire, NetworkManager, omarchy-powerd | sì | sì | servizi di sistema o utente, invariati |

Due adattamenti necessari senza Quickshell:

1. **Splash di avvio.** labwc tiene lo splash finché la shell non crea il file
   `$LABWC_STARTUP_READY`; nella sessione minimal lo crea l'autostart.
2. **Blocco per inattività.** `omarchy-powerd` dopo 300 s senza input (e alla
   pressione di Power) chiede il blocco a Quickshell; senza shell lo schermo
   resta scuro e dopo 60 s riavvia la sessione, in ciclo. Con
   `OMARCHY_POWERD_IDLE_SECONDS=0` il timeout è "mai". Nella sessione full la
   shell manda il suo valore, che sostituisce questo. **Power va comunque
   evitato nella sessione minimal.**

La sessione minimal **non ha blocco schermo né PIN**: va bene per una prova
collegata al PC, non per l'uso quotidiano.

## Protocollo / Protocol

1. iPad in iOS, collegato. Avvio della copia:
   `orchard launch --disk ~/.local/share/orchard/disks/omarchy-a-p107-minimal.img --ios-key ~/.ssh/lazarus_ipad_ed25519 --wait 1200`
2. Se serve, rete USB sul PC (profilo temporaneo, come in run6).
3. **minimal a riposo**: 5 minuti senza toccare, poi
   `scripts/omarchy-minimal/measure.sh minimal-riposo`.
4. **minimal interattivo** (Luke, almeno 5 minuti): touch e scorrimento in
   foot, tastiera a schermo, rotazione, Wi-Fi (si ricollega da solo), audio.
   Poi `measure.sh minimal-dopo-uso`.
5. **full nella stessa accensione**: via SSH
   `echo full > ~/.config/lazarus/session; pkill -x labwc`; la sessione riparte
   con Quickshell e il blocco PIN (lo sblocca Luke). 5 minuti a riposo, poi
   `measure.sh full-riposo`.
6. Tempi di avvio: `systemd-analyze` del primo avvio (minimal). Per il full
   si confronta con run6 (~35 s dal kernel al desktop); un secondo avvio solo
   se serve.
7. Browser e video in prove separate, con finestra concordata.

Per tornare alla sessione completa nella copia, anche offline:
`scripts/omarchy-minimal/apply.sh <copia> full`.

## Risultati / Results

Una sola accensione (16/12/2026, 14:08–14:23), copia minimal del disco,
kernel 6.12.0-orchard-apple-armv7. Report completi: `minimal-riposo.txt`,
`minimal-dopo-uso.txt`, `full-riposo.txt`.

| | minimal a riposo | minimal dopo l'uso | full a riposo |
|---|---|---|---|
| uptime | 341 s | 448 s | 854 s (8 min dopo il cambio) |
| **MemAvailable** | **248 MB** | **250 MB** | **201 MB** |
| dati in zram | 1 MB | 1 MB | 70 MB (28 MB di RAM) |
| PSS dei processi di `tablet` | 75 MB | 77 MB | 107 MB (con 70 MB già in zram) |
| PSI memoria / I/O (avg60) | 0 / 0.5% | 0 / 1.2% | 0 / 0.1% |
| pezzi del desktop | labwc, foot, wvkbd | uguale | labwc, **quickshell**, wvkbd, **udiskie**, **udisksd** |

- **La minimal sta sopra l'obiettivo di 200 MB** con margine (248 MB) e senza
  swap. La full ci arriva appena (201 MB) e solo spingendo 70 MB in zram.
- Costo della full rispetto alla minimal: ~47 MB di `MemAvailable` in meno
  **più** 70 MB spostati in zram, cioè circa 90 MB di memoria di lavoro in
  più. I più pesanti: **Quickshell ~92 MB RSS** (78 MB PSS), **udiskie 16 MB**
  + **udisksd 6 MB**, portali xdg e at-spi ~20 MB.
- Avvio: il desktop minimal è partito a 40 s dal kernel (autostart a 40,3 s,
  splash rilasciato correttamente).
- Prova interattiva di Luke sulla minimal (touch, tastiera a schermo,
  rotazione, tasti, reattività): **tutto ok**.
- Wi-Fi connesso da solo in entrambe le sessioni.
- Rete USB sul PC: un profilo NetworkManager **DHCP** (temporaneo) basta;
  l'iPad assegna 172.16.42.2.

### Attenzione: il passaggio automatico a Edge / Caveat: automatic move to edge

Durante questa accensione (14:09, ~1 min dopo l'avvio)
`omarchy-channel-edge.service` ha portato il sistema dal canale Stable al
canale **Edge**: `omarchy-a` 0.6.2 → `omarchy-a-dev` 0.6.2.1421, `mesa` →
`mesa-dev`, e un kernel più recente (20261216.1159) installato per il
prossimo avvio. Lo script (`/usr/lib/omarchy-a/channel-edge`) lo fa su ogni
tablet al primo avvio con rete, **a meno che esista
`/var/lib/omarchy-a/channel-stable.chosen`** (`omarchy-channel-set stable`):
la scelta "Stable" dell'installer non basta. In run6 non era successo
(probabilmente niente rete al momento dell'avvio); il disco di run6 lo farà
al prossimo avvio con Wi-Fi.

Effetto sulle misure: la minimal era già partita (labwc e i suoi processi
con i file di prima), la full è ripartita dopo il cambio, quindi con la
Quickshell e la Mesa di **omarchy-a-dev**. Le versioni di labwc (0.20.2-27) e
quickshell (0.3.2-1) sono le stesse. Il confronto principale (Quickshell e
udiskie) regge, ma non è tra due 0.6.2 identiche.

Il ritardo di `graphical.target` (2 min 44 s in `systemd-analyze`) viene da questo
servizio, non il desktop.

### Minimal su Edge (stessa accensione) / Minimal on edge

Decisione di Luke: restare su Edge. Tornati alla minimal dopo la full
(`minimal-edge-riposo.txt`, 5 min a riposo): **MemAvailable 242 MB**, PSI a
zero, PSS di `tablet` 69 MB. I 6 MB in meno rispetto alla prima misura
vengono da `udisksd` (servizio di sistema avviato da udiskie nella full, non
si chiude da solo) e da ~20 MB rimasti in zram dalla full. Su Edge la minimal
si comporta come sulla 0.6.2.

### Prossimi passi / Next steps

- Canale: **si resta su Edge** (Luke). Il kernel Edge 20261216.1159 è
  installato ma partirà solo dal prossimo avvio della copia.
- Browser e video nella minimal, in prove separate.
- Pannello leggero solo se serve (Quickshell da solo vale ~80–90 MB).
- Valutare se togliere udiskie anche dalla full: sul P107 il bus USB host
  serve solo al Wi-Fi.
