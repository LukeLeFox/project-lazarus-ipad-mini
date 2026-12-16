# run6 — Omarchy A live dal file disco / Omarchy A live from a disk file

16/12/2026 · iPad mini 1 A1455 (P107, iPad2,7) · iOS 9.3.6 + iocaste

**IT** — Primo sistema completo con desktop sul P107. Omarchy A 0.6.2
(Arch Linux ARM armv7h, labwc + Quickshell) installato con il CLI Orchard
in un **file disco sul PC** (`--disk`), servito all'iPad via USB. NAND e
sistema iOS non toccati (su iOS il CLI copia solo kloader e l'iBSS in
`/tmp/orchard-kdfu`, via SSH con la chiave già installata): il kernel vede la NAND ma in sola lettura (`ro=1`) e non
la monta. Kernel e DTB sono quelli stock di Orchard (nessuna nostra patch).

**EN** — First full desktop system on the P107. Omarchy A 0.6.2 (Arch
Linux ARM armv7h, labwc + Quickshell) installed by the Orchard CLI into a
**disk file on the computer** (`--disk`), served to the iPad over USB. The
NAND and iOS's system untouched (on iOS the CLI only copies kloader and the
iBSS into `/tmp/orchard-kdfu`, over SSH with the key already installed): the kernel sees the NAND read-only (`ro=1`) and
does not mount it. Orchard's stock kernel and DTB (none of our patches).

## Comandi / Commands

```bash
orchard install omarchy-a --channel stable --disk --ios-key ~/.ssh/lazarus_ipad_ed25519 --wait 1200 --log build/live/install.log
orchard launch --disk --ios-key ~/.ssh/lazarus_ipad_ed25519 --wait 1200
```

- CLI `orchard` 0.4.20 (6f8fc13c801b), install tools Orchard dev-20261216.0658.
- **Non usare `--no-kloader`** con l'iPad in iOS: senza kloader non c'è
  altra via per il kDFU e il CLI dice "This iPadOS version isn't supported
  yet / needs iPadOS ." (nota nel report, `docs/segnalazioni/`). Senza quell'opzione
  il CLI avvia kloader via SSH da solo (`--ios-key`).
- Password e PIN del nuovo utente li ha scelti e digitati Luke; non sono
  registrati da nessuna parte.
- **Do not pass `--no-kloader`** with the iPad in iOS (see above). Luke
  typed the new user's password and PIN; they are not recorded anywhere.

## Tempi / Timings

| Fase / Step | Tempo / Time |
|---|---|
| install: iOS → kDFU → m1n1 (kloader via SSH) | ~70 s |
| install: stream immagine root 965 MB (verificata sul device) | 445 s (2.2 MB/s) |
| install: totale | 505 s |
| launch: iOS → kDFU → m1n1 | ~25 s |
| launch: il sistema ha il suo disco / system has its disk | 39 s |
| kernel → `graphical.target` | 12.6 s + 22.2 s |
| primo avvio: `omarchy-pacman-init` (una volta) | 3 min 35 s, in background |

## Risultati / Results

| Area | Esito / Result | Note |
|---|---|---|
| Desktop labwc + Quickshell | funziona / works | visto da Luke |
| GPU SGX543MP2 | funziona / works | Mesa 27.0.0 `apple_sgx_dri`, OpenGL ES 2; `mpv` rende via EGL/Wayland |
| Tastiera a schermo / OSK `wvkbd-mobintl` | in esecuzione / running | — |
| Rotazione automatica / auto-rotate | funziona / works | accelerometro → `iio-sensor-proxy`; Luke ha girato lo schermo |
| Touch | funziona / works | usato da Luke |
| Wi-Fi (kernel stock + NetworkManager 1.58, wpa_supplicant 2.12) | **WPA2-PSK funziona** | 2.4 GHz, −47 dBm, 72 Mbit/s; 20 MB in 5.1 s (~31 Mbit/s); MAC casuale di NM |
| Wi-Fi dopo sospensione / after suspend | **perso / lost** | vedi sotto / see below |
| SSH via USB (`ssh ipad`) | funziona / works | dopo aver dato un indirizzo all'interfaccia del PC (vedi sotto) |
| Audio | PipeWire vede la scheda `iPadMini` | traccia audio di `mpv` riprodotta; un underrun all'avvio del 480p |
| Memoria / RAM | 474 MB + 947 MB zram (lz4) | Firefox + desktop = thrashing (vedi sotto) |
| NAND | `applesftl0` ro=1, non montata | — |

### Prestazioni / Performance

- **Desktop da solo**: usabile. **Con Firefox 157 aperto**: "atroce".
  Misure con Firefox: load 6.8, 90 MB disponibili, 343 MB in zram, PSI
  memoria `some` 25%, PSI I/O `some` 80%, ~20 MB/s di letture continue dal
  disco USB. È thrashing: la RAM finisce, il kernel scarta le pagine di
  codice e le rilegge dal file disco via USB. Chiuso Firefox (SIGTERM, 2 s):
  zram 343 → 166 MB, PSI I/O 80 → 25% in 15 s.
- **Desktop alone**: usable. **With Firefox open**: unusable, memory
  thrashing (numbers above). Closing Firefox recovers it within seconds.
- Nessun cpufreq esposto (`scaling_*` assenti): la CPU gira a frequenza fissa.
- Un OOM ha ucciso `wireplumber` e poi `mpv` (primo tentativo, AV1 360p
  in streaming).

### Video (mpv 0.42, decodifica software, `--profile=fast --vd-lavc-threads=2 --framedrop=vo`)

YouTube in streaming con `yt-dlp` 2025.12.08: elenco formati OK, poi
HTTP 403 sui flussi (problema di `yt-dlp`/YouTube, non dell'iPad). Video
scaricato sul PC e copiato via SSH (Omarchy non ha `sftp-server`, quindi
`scp` fallisce: usato `ssh ipad 'cat > file' < file`).

| File | CPU `mpv` (max 200%) | Drop | A-V |
|---|---|---|---|
| H.264 426×240 25 fps + AAC | ~75% | 32 all'avvio, poi 0 in 47 s | 0.000 |
| H.264 854×480 25 fps + AAC | ~117% | 78 all'avvio, poi ~5% mentre misuravo con `top`, poi 0 in 35 s | 0.000 |

**IT** — 240p fluido con margine; 480p guardabile ma al limite: qualsiasi
altro processo per un paio di secondi fa perdere fotogrammi. L'A5 non ha
decodifica video hardware in Linux. Evitare AV1 e VP9.
**EN** — 240p smooth with headroom; 480p watchable but at the limit. No
hardware video decode. Avoid AV1/VP9.

## Problemi trovati / Issues found

1. **Wi-Fi perso dopo la sospensione (s2idle).** Alla ripresa il chip
   BCM4334 sull'HSIC si ripresenta con "device firmware changed",
   `USB disconnect`, poi torna come dispositivo nuovo e resta
   `Device is not authorized for usage` (`/sys/bus/usb/devices/1-3/authorized`
   = 0): niente `wlan0`. Successo due volte (la prima ~1 s dopo un OOM).
   Rimedio: `echo 1 > /sys/bus/usb/devices/1-3/authorized` → `wlan0` torna e
   NetworkManager si ricollega. Per i test: `systemctl mask sleep.target
   suspend.target`. Nota nel report per Orchard (`docs/segnalazioni/`).
   Il disco via USB invece sopravvive: `orchard-disk-usb` riapre la sessione
   e rimanda le richieste in sospeso.
2. **Rete USB lato PC senza indirizzo.** L'iPad è 172.16.42.1 e il suo
   `udhcpd` assegna .2, ma NetworkManager di Ubuntu 26.04 non ha creato una
   connessione per la nuova interfaccia `enx…`, quindi `ssh ipad` andava in
   timeout. È una cosa del PC, non di Orchard. Rimedio (temporaneo, non
   salvato):
   `nmcli connection add type ethernet ifname <enx…> con-name orchard-usb-tmp ipv4.method auto ipv4.never-default yes save no`
   (noi abbiamo usato 172.16.42.2/24 statico, che è lo stesso indirizzo).
3. **`--no-kloader` → messaggio fuorviante "iPadOS ."** Nota nel report
   per Orchard (`docs/segnalazioni/`).
4. **SSH solo con chiave.** `orchard-ssh.service` avvia Dropbear con `-s -g`.
   Per abilitare la password (non fatto) si può sovrascrivere `ExecStart`
   senza `-s` con un drop-in systemd.

## Effetto sul contributo / Effect on the contribution

Un solo report di test per Orchard (`docs/segnalazioni/`), con queste note
in fondo. Scartate le segnalazioni separate su `brcmfmac-wcc` (in Omarchy si
carica da solo: era il nostro initramfs) e su `sup_wpa` (con il kernel stock
e wpa_supplicant 2.12 il WPA2 funziona).
One test report for Orchard, with these notes; no separate bug reports.
