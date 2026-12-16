# run7 (proposta) — Omarchy A minimal / Omarchy A without Quickshell

Stato 16/12/2026: **preparato offline, non ancora provato sull'iPad.** La prova
sul dispositivo si fa solo con l'ok di Luke, con almeno 5 minuti per le parti
interattive. Nessuna scrittura NAND; su iOS solo ciò che `orchard launch` fa
sempre (kloader e iBSS in `/tmp/orchard-kdfu`).

Status: **prepared offline, not tried on the iPad yet.**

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

## Protocollo proposto / Proposed protocol (da approvare)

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

Da riempire dopo la prova.
