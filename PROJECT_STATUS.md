# Project Lazarus – iPad Mini Resurrection

## Stato al 2026-12-15

M0 Preservation completata (backup iOS + SHSH). Studio M1 in `docs/p107-boot-study.md`. M1 boot in RAM pianificata, nessun boot eseguito.

## Contesto recuperato

- Target dichiarato: iPad mini 1 Wi-Fi + Cellular, MD540TY/A, A1455,
  iPad2,7 / P107, iOS 9.3.6, jailbreak iocaste untethered.
  Identità e versione confermate da Claude via USB.
- Decisioni precedenti: preservare iOS e jailbreak, raccogliere SHSH se
  ottenibili senza modifiche. M1 Linux in RAM. Orchard come riferimento
  kernel, Cascadia come riferimento driver, Alpine ARMv7/OpenRC,
  Wayland/Weston come obiettivo grafico. Verificare compatibilità prima
  di scegliere il loader. kloader/P107 è un adattamento da studiare.
- Le dimostrazioni pubbliche citate nella conversazione precedente non
  provano il supporto di questa specifica variante cellulare.

## M0 Preservation

Stato corrente completato secondo il resoconto di Claude. I primi esiti
Codex sotto si riferiscono alla sessione isolata precedente.

- Shell su Penguin-Rig confermata tramite hostname e uname.
- USB non accessibile dalla shell corrente. lsusb fallisce con libusb -99,
  idevice_id non ottiene l'elenco, connessione a /run/usbmuxd restituisce EPERM.
  /dev/bus/usb assente in questo ambiente.
- idevicebackup2 1.4.0 disponibile. Tentativo `backup --full` terminato con exit 255 e `No device found`. Nessun backup valido prodotto.
  scripts/m0-preserve.sh valida un pairing esistente e verifica lo stato
  di cifratura prima di creare il backup completo locale. Non cambia
  impostazioni di cifratura. Se cifratura attiva si ferma.
- Un backup iOS non è un'immagine integrale del dispositivo e non garantisce
  la conservazione del jailbreak o dei blob SHSH.
- SHSH da valutare separatamente. Nessun comando di ripristino eseguito.
- Claude, 2026-12-15, shell host Penguin-Rig con USB: iPad visibile su usbmuxd
  (05ac:12ab), pairing esistente validato. Identità confermata in sola lettura:
  ProductType iPad2,7, HardwareModel P107AP, iOS 9.3.6 build 13G37.
- `m0-preserve.sh` eseguito: fermato dalla guardia cifratura (exit 1), nessun
  backup creato, nessuna impostazione modificata. Causa: nel dominio
  com.apple.mobile.backup la chiave WillEncrypt è assente (presenti solo
  CloudBackupEnabled=false e Version=2.0). Chiave assente di solito significa
  cifratura mai attivata, ma lo script la tratta come non verificabile.
- Luke ha autorizzato a trattare WillEncrypt assente come non cifrato. La
  guardia lo accetta solo se il dominio backup è leggibile e la chiave manca.
- Claude, 2026-12-15: backup completo riuscito in
  `preservation/20261215T061642Z/` (exit 0). "Backup will be unencrypted",
  520 file ricevuti, 57 MB, Status.plist SnapshotState=finished verificato.
  inventory.txt conferma iPad2,7 / P107AP / 9.3.6 / 13G37. Dimensione ridotta
  coerente con un device con pochi dati utente; da non condividere.

## Sorgenti e ricerca

- [Orchard](https://github.com/OrchardLinux/orchard) e
  [tools](https://github.com/OrchardLinux/tools).
- [Project Cascadia](https://github.com/rzxvx/Project-Cascadia).
  La documentazione consultata indica p105ap / iPad2,5 per il mini Wi-Fi.
  La procedura NAND è dichiarata verificata su iOS 8.4.1.
  La strada NFS/kDFU è descritta separatamente. Nessuna delle due è stata
  eseguita qui. Non usare immagini P105 sul P107 senza verifica.
- [Quickstart Cascadia](https://github.com/rzxvx/Project-Cascadia/blob/main/devices/a5/docs/QUICKSTART.md) esclude esplicitamente i mini cellulari iPad2,6/2,7. La precedente affermazione di boot già riuscito su A1455 non è verificata dalle fonti consultate.
- [iocaste](https://github.com/staturnzz/iocaste).
- Claude, 2026-12-15: `fetch-sources.sh` eseguito con successo (clone depth 1):
  - orchard b6d337798657f324bb55ed71e36bf075d4be4501
  - orchard-tools ae22a372a9196200f0468ad774f9b0c06e112d7e
  - cascadia c277add24f9b5e5606a116595e59d653fa18f8a0
- Orchard al commit sopra include `devices/p107/` e `docs/devices/p107.md`:
  P107 / iPad2,7 / A1455 con status "supported". Boot in RAM (issue #812,
  infirms, 2026-12-13) con kernel log sul framebuffer di iBoot e shell via USB
  serial. Metodo ibss-m1n1, entry pico-checkm8 o kdfu. DTB s5l8942x-p107
  (albero P105 con identità P107), firmware recipe dall'IPSW 12H321.
  Cellular non supportato. Gran parte delle periferiche "untested".
  Questo supera la nota Cascadia sopra per la variante cellulare, ma resta
  una dichiarazione upstream non verificata qui.

## Toolchain

- clang 21, ld.lld, llvm-objcopy, gcc, make disponibili.
- Cross compiler ARM GNU, cmake, ninja, bison e flex non trovati nel PATH.
- scripts/check-arm-toolchain.sh verifica emissione ELF ARMv7 con clang.
  Una prova di compilazione non equivale alla build del kernel.
- Verificata emissione ELF ARMv7 e compilato un init statico ARM EABI. Creato initramfs newc compresso in `build/armv7-initramfs/initramfs.cpio.gz`. Verificati struttura, ELF, decompressione e riproducibilità SHA-256.
- Questa prova non include kernel, Alpine, OpenRC o driver. Nessun avvio su hardware. Build kernel e rootfs non ancora eseguite.
- `git init` fallisce perché `.git` è montata in sola lettura. Repository non inizializzato.

## Coordinamento

CLAUDE_HANDOFF.md contiene la consegna nel workspace. Non è confermato
che Claude l'abbia letta. Nessuna interazione diretta con la sua finestra. La sessione non conferma che Claude abbia ricevuto la consegna.

## Revisione Codex del 2026-12-15

- SHA dei tre checkout verificati. Profilo P107 e lock del kernel verificati.
- Revisione indipendente in docs/CODEX_REVIEW_2026-12-15.md.
- M0 riportata completata da Claude. preservation/ non è stata aperta
  durante questa revisione, come richiesto nella consegna.
- tfp0 con iocaste e ingresso da 9.3.6 con iBSS 8.4.1 restano incognite.
- Il percorso kDFU scrive file temporanei su iOS e avvia kloader.
  Nessuna operazione di boot è stata eseguita.

## Prossime attività

1. Acquisire il kernel al commit 07247fca7dcc496c2d322554557e2ea4a98bd350
   in una sessione host con rete. Il tentativo Codex fallisce per DNS.
2. Preparare la build host con orchard build e Podman. Podman non funziona
   nella sessione Codex per permessi su /run/user/1000.
3. Verificare i risultati kernel, DTB e initramfs senza contattare l'iPad.
4. Richiedere a Luke autorizzazione esplicita prima di ogni scrittura,
   modifica o avvio sperimentale sull'iPad.

## Build host M1 (Claude, 2026-12-15)

- Kernel 6.12.0-orchard-apple-armv7 da OrchardLinux/linux armv7 @ 13a607f
  (il lock di Orchard, 07247fc, non contiene il DTB P107):
  `build/p107-kernel/zImage`, `build/p107-kernel/p107.dtb`.
- Initramfs RAM-only: `build/p107-initramfs/initramfs.cpio.gz`
  (`scripts/build-p107-initramfs.sh`, riproducibile).
- Hash e dettagli in CLAUDE_HANDOFF.md. Nessun test sul device.

## Revisione build Codex

Artefatti P107 e hash verificati. La build dichiarata usa Linux
13a607f, che contiene il DTS assente nel lock 07247fc. Initramfs e
config verificati offline. Dettagli e limiti in docs/P107_BUILD_REVIEW.md.
I flag --kernel, --dtb e --initramfs sono coerenti con il codice CLI.
Nessun boot eseguito. Prima del test su iPad serve autorizzazione
esplicita per l'ingresso kDFU e le scritture temporanee su iOS.

## M1 RAM boot – RIUSCITO (2026-12-15)

Linux 6.12 in RAM sul P107 via kDFU (kloader da iOS 9.3.6 + iocaste) poi
iBSS/iBEC 8.4.1 patchati, m1n1 e bootx. Shell root via USB serial. NAND
disattivata nel DTB e non toccata. Dettagli e log in CLAUDE_HANDOFF.md e
experiments/m1-ram-test/.

Prossimi passi possibili, ognuno con ok di Luke:
1. Firmware (Wi-Fi, touch, SGX) nell'initramfs dalla recipe Orchard.
2. Prova con p107.dtb completo: NAND in sola lettura, disco 16 GB read-only.
3. Segnalazione upstream (issue Orchard): kDFU via kloader da iOS 9.3.6 +
   iocaste e rotta m1n1 funzionanti su A5.

## Run3 + immagine full (2026-12-15 sera)

Run3: GPU SGX, touch apple-z2 e Wi-Fi (wlan0) funzionanti in RAM.
Pronta l'immagine **full** (`scripts/build-p107-initramfs-full.sh`,
sha256 26acd0d2…): Bluetooth, regulatory.db, iw/wpa_supplicant, Dropbear
su rete USB (solo chiave), `lazarus-test` per il test completo. Run4 con
questa immagine: stasera, con ok di Luke. Solo RAM, NAND disattivata.

## Run4 – test completo (2026-12-16)

Immagine full in RAM: SSH su rete USB, schermo, GPU, touch (eventi reali),
tasti, Wi-Fi (scan), Bluetooth, batteria, backlight, accelerometro e audio
riconosciuti. Wi-Fi WPA2 con internet funzionante dopo una patch a brcmfmac
(patches/linux/). Run5 (boot a freddo, immagine 7e574a6f): Wi-Fi WPA2 a 5 GHz con internet.
Restano: WPA3-SAE, riproduzione audio, interruttore laterale. Report in experiments/m1-ram-test/report-run4.txt.

## Run6 – desktop live Omarchy A (2026-12-16)

Omarchy A 0.6.2 installato con `orchard install omarchy-a --disk` in un
file disco sul PC e avviato con `orchard launch --disk`: desktop labwc,
GPU, tastiera a schermo, rotazione, touch e Wi-Fi WPA2 funzionano con il
kernel stock. Firefox esaurisce la RAM; video H.264 240p fluido, 480p al
limite. Wi-Fi perso dopo la sospensione (rimedio noto). iOS e NAND non
toccati. Dettagli in experiments/m2-omarchy-live/.

## Prossimo esperimento proposto — Omarchy A minimal

Dopo run6, Luke ha approvato di documentare la proposta di alleggerimento.
Il desktop labwc + Quickshell da solo era utilizzabile. Firefox ha causato
thrashing con 474 MB di RAM e disco USB. Il contributo specifico di Quickshell
alla pressione di memoria resta da misurare.

- Preparare una copia di test del disco Omarchy sul PC, preservando run6.
- Mantenere kernel, Mesa, touch, rotazione, Wi-Fi e audio già verificati.
- Confrontare prima il desktop attuale con labwc senza Quickshell e servizi
  grafici non necessari. Aggiungere foot e wvkbd se disponibili, un pannello
  leggero solo se utile.
- Registrare MemAvailable, uso per processo, PSI memoria/I/O, zram e tempi di
  avvio. Obiettivo indicativo 200 MB disponibili a riposo, da verificare.
- Verificare fluidità touch, tastiera, rotazione, rete e audio. Browser e video
  in prove separate, con finestra concordata per i test interattivi.
- Valutare Debian minimal ARMv7 e Alpine solo dopo il confronto.

Nessun nuovo test su iPad autorizzato da questa consegna. Per avvio o scritture
su iOS serve l'ok esplicito di Luke. Nessuna modifica alla NAND.

### Omarchy A minimal – preparazione offline (2026-12-16)

Fatto senza toccare l'iPad: copia del disco di run6
(`omarchy-a-p107-minimal.img`, run6 verificato invariato via sha256) con una
sessione scelta da `~/.config/lazarus/session` (full o minimal). La minimal
toglie Quickshell, auto-luminosità e udiskie/udisksd (~22 MB, avviati perché
il P107 ha un bus USB host solo per il Wi-Fi); tiene rotazione, interruttore,
tastiera a schermo e apre `foot`. Due adattamenti: lo splash di avvio va
rilasciato dall'autostart, e il timeout di inattività di omarchy-powerd va
disattivato (senza shell il blocco non arriva mai e la sessione riparte in
ciclo). La minimal non ha blocco schermo. Script di misura in sola lettura.
Protocollo e dettagli: experiments/m3-omarchy-minimal/. **Prova
sull'iPad non ancora fatta: serve l'ok di Luke.**

### Run7 – Omarchy A minimal provato (2026-12-16)

Stessa accensione, copia del disco: **minimal 248 MB disponibili a riposo**
(swap vuoto), full 201 MB con 70 MB già in zram. Quickshell ~80–90 MB,
udiskie+udisksd ~22 MB. Prova interattiva di Luke sulla minimal: tutto ok.
Attenzione: al primo avvio con rete Omarchy passa da solo al canale Edge
(omarchy-a-dev, mesa-dev, kernel nuovo) se non esiste
/var/lib/omarchy-a/channel-stable.chosen; è successo durante questa prova,
quindi la full misurata è quella di Edge. Dettagli in
experiments/m3-omarchy-minimal/.
