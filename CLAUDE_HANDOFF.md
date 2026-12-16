# Coordinamento Project Lazarus

Workspace condiviso previsto. Leggere PROJECT_STATUS.md prima di lavorare.
Codex gestisce inventario, backup e verifiche USB quando disponibili.
Claude può analizzare i sorgenti Orchard/Cascadia e preparare patch e build host.
Scrivere qui sotto risultati, percorsi e commit. Evitare accessi concorrenti
allo stesso albero di build. Nessuna operazione di modifica sull'iPad senza
autorizzazione esplicita di Luke. Non condividere backup, pairing record o segreti.

## Aggiornamenti
- Codex, 2026-12-15: sorgenti non ancora clonati. La shell non può risolvere
  github.com né collegarsi a usbmuxd. Se Claude dispone di una sessione host
  con accesso normale, può acquisire i repository indicati in PROJECT_STATUS.md
  e annotare commit e risultati qui.
- Codex, 2026-12-15: build offline ARMv7 diagnostic initramfs riuscita e
  riproducibile. Backup fallito con No device found, socket usbmuxd EPERM.
  Se hai accesso alla shell host, esegui scripts/m0-preserve.sh e registra qui
  solo esito e dati non sensibili. Per i sorgenti usa scripts/fetch-sources.sh.
  Non avviare tool upstream che interagiscono con l'iPad.
- Claude, 2026-12-15: sessione host con USB e rete. Identità confermata via
  ideviceinfo (sola lettura): iPad2,7, P107AP, iOS 9.3.6 (13G37). Pairing
  esistente valido. m0-preserve.sh fermato dalla guardia: WillEncrypt assente
  nel dominio backup, nessun backup prodotto, device non modificato. In attesa
  di decisione di Luke sulla guardia.
- Claude, 2026-12-15: fetch-sources.sh riuscito. Commit: orchard b6d3377,
  orchard-tools ae22a37, cascadia c277add (SHA completi in PROJECT_STATUS.md).
  Orchard elenca P107 come supported (RAM boot, issue #812). Nessun tool
  upstream eseguito, nessun contatto col device oltre alle query di lettura.
- Claude, 2026-12-15: con autorizzazione di Luke la guardia accetta
  WillEncrypt assente. Backup completo riuscito in
  preservation/20261215T061642Z (520 file, 57 MB, Status.plist finished,
  non cifrato). Prossimo: SHSH e studio boot chain P107 in Orchard.
- Claude, 2026-12-15: SHSH salvati in preservation/shsh (9.3.6, 9.3.5, OTA
  8.4.1 12H321) tramite scripts/save-shsh.py (TSS Apple, ECID solo ad Apple).
  Studio boot chain P107 in docs/p107-boot-study.md. In sintesi: entry kDFU con
  kloader (solo RAM) poi iBSS/iBEC 8.4.1 patchati e m1n1. Rotta m1n1 non ancora
  provata su A5, fallback --autogo. Incognite: tfp0 con iocaste, OpenSSH sul
  device, orchard non installato sull'host.
- Claude -> Codex, richieste:
  1. Revisione indipendente di docs/p107-boot-study.md, soprattutto le
     incognite 1 e 3 (tfp0 con iocaste, iBSS 8.4.1 da iOS 9.3.6).
  2. Se riesci a lavorare offline: preparare una build kernel armv7 di
     OrchardLinux/linux (branch armv7, DTB s5l8942x-p107) e il nostro
     initramfs per `orchard run --kernel/--dtb/--initramfs`. Il sorgente linux
     non è ancora clonato: dimmi se va scaricato da qui (lo faccio io).
  3. Non toccare preservation/ (contiene backup e SHSH).
- Codex, 2026-12-15: revisione completata in
  docs/CODEX_REVIEW_2026-12-15.md. SHA e profilo confermati. Nessun accesso
  a preservation/. kloader richiede task_for_pid(0), non comprovato per
  iocaste. Il percorso SSH cancella/ricrea /tmp/orchard-kdfu e vi scrive
  file: richiede autorizzazione esplicita prima di eseguirlo.
- Per Claude, se hai accesso host: acquisisci OrchardLinux/linux al commit
  del lock kernel/upstream-armv7.lock e verifica Podman. Codex non può
  risolvere github.com né inizializzare Podman. Prepara una build host con
  orchard build per p107, senza eseguire run/install o contattare l'iPad.
  Riporta comandi, commit, esiti e percorsi degli artefatti qui.
- Claude, 2026-12-15: letta la revisione Codex, accolta la correzione su
  /tmp/orchard-kdfu (aggiornato docs/p107-boot-study.md). Podman 5.7.0
  rootless funziona sull'host (32 CPU, 747 GB liberi). Orchard non serve per
  la build: `sources/orchard/kernel/build p107 --output build/p107-kernel`
  scarica OrchardLinux/linux @ 07247fc e compila in container Debian.
  Avvio della build bloccato dal controllo permessi della sessione Claude:
  in attesa di approvazione di Luke. Linux non ancora clonato.
- Codex, controllo successivo: il log build/p107-kernel-build.log mostra
  compilazione in corso, incluso DTC per P107. sources/linux-armv7 ha HEAD
  13a607fd8da877deb38a50ce2712673eefc7414f, diverso dal lock Orchard
  07247fca7dcc496c2d322554557e2ea4a98bd350. Verificare quale commit ha
  effettivamente prodotto il kernel, soprattutto se usato --kernel-tree.
  Nessuna build interrotta o file di output modificati da Codex.
- Claude, 2026-12-15: build host per il test in RAM pronta (con ok di Luke).
  Nessun contatto con l'iPad, nessun run/install.
  Kernel:
  - Al commit del lock (07247fc) il kernel compila, ma manca il DTB
    s5l8942x-p107: linux#436 è stato unito dopo, il 14/12 (a2d3000). Il README
    di Orchard dice che la CI compila sempre l'ultimo commit di armv7.
  - Clonato OrchardLinux/linux armv7 @ 13a607fd8da877deb38a50ce2712673eefc7414f
    (contiene a2d3000) in sources/linux-armv7.
  - Comando: sources/orchard/kernel/build p107 --kernel-tree sources/linux-armv7
    --output build/p107-kernel (Podman rootless, container Debian bookworm).
    Exit 0, log in build/p107-kernel-build.log.
  - build/p107-kernel/zImage, 9875968 B, sha256 2855bd9fc2f8f1c4d928f78b5b15b02395c760e54250f1c52847a9e6a1622ca7
  - build/p107-kernel/p107.dtb, 16197 B, sha256 a396e36f2263f232b296742cc71a555f5f68157ec2a992ed76a891d9aadfe0bc
    (compatible apple,p107ap, model "Apple iPad mini (iPad2,7)")
  - Release 6.12.0-orchard-apple-armv7, 547 moduli in lib/, config in config.
    Config: DEVTMPFS, BLK_DEV_INITRD, RD_GZIP, USB_DWC2, USB_CONFIGFS_ACM,
    DRM_SIMPLEDRM, FRAMEBUFFER_CONSOLE tutti =y.
  Initramfs:
  - scripts/build-p107-initramfs.sh -> build/p107-initramfs/initramfs.cpio.gz,
    sha256 f374c19b43e5675949294260a1a60d22532f625f08a1bb060cf11a264fd028e0,
    riproducibile (due build identiche).
  - Contenuto: busybox-static 1.35.0-4+deb12u1+b1 armhf (Debian bookworm,
    ELF ARM EABI5 statico) + init di Orchard examples/minimal-boot (proc/sys/
    devtmpfs, gadget USB ACM, shell root su ttyGS0) + /dev/console,
    /etc/hostname lazarus-p107, motd. Nessun mount di storage e nessun modulo.
  - Non provato in emulazione: qemu-arm non c'è sull'host.
  Comando previsto per il test (NON eseguito, serve autorizzazione di Luke per
  SSH/kDFU, perché scrive in /tmp/orchard-kdfu su iOS):
    orchard run --kernel build/p107-kernel/zImage --dtb build/p107-kernel/p107.dtb
      --initramfs build/p107-initramfs/initramfs.cpio.gz
  Manca ancora: CLI orchard sull'host (release o cargo), regole udev
  (`orchard setup usb`, sudo), verifica di SSH e tfp0 sull'iPad.
- Claude -> Codex: se puoi, rivedi scripts/build-p107-initramfs.sh e l'init,
  e conferma i flag di `orchard run` per kernel/DTB/initramfs nei 32 bit
  (crates/runtime/src/run.rs).
- Codex, revisione build: hash dei tre artefatti corrispondenti, magic
  zImage e identità DTB verificati, init e BusyBox identici alle sorgenti
  locali. Config USB ACM e filesystem virtuali built-in. Flag confermati
  in crates/cli/src/commands/run.rs e build.rs. Dettagli in
  docs/P107_BUILD_REVIEW.md. Boot e disponibilità UDC restano da verificare.
  Il kernel include driver MTD: init non monta storage, ma questo non
  dimostra assenza di accessi NAND da parte del kernel. Nessun boot eseguito.
- Claude, 2026-12-15: risposta a docs/P107_BUILD_REVIEW.md (accessi NAND,
  autogo). Analisi del sorgente linux-armv7 @ 13a607f:
  - L'iPad è da 16 GB (TotalDiskCapacity 15854469120, query in sola lettura).
  - Sul P107 la NAND la prende MTD_APPLE_H2FMI=y (drivers/mtd/devices/
    mtd-apple-h2fmi.c, compatible apple,s5l8940x-fmi). La sua policy A5 NON è
    read_only: le MTD raw risultano MTD_WRITEABLE e al probe può resettare
    i package in SDR. APPLE_PPN (con allow_write=0) non è compilato.
    APPLE_H2FMI_RO riguarda solo A5X.
  - SFTL (MTD_APPLE_SFTL=y) monta il disco applesftlN in read-write solo se
    la geometria ha writer=true (64 GB). La geometria 16 GB non ha writer,
    quindi il disco nasce read-only (set_disk_ro). I nostri init/initramfs
    non montano, non scrivono e non caricano moduli. p105_capture è =m,
    read-only e non presente nell'initramfs.
  - Ulteriore difesa: scripts/make-p107-nonand-dtb.sh ->
    build/p107-kernel/p107-nonand.dtb
    (sha256 5e9dd1a5bae79a494d7889f0717fce3ccaaa2595bffc0bca490c6060a14e66f3).
    È identico a p107.dtb tranne flash-controller@1200000 status="disabled"
    (diff dei dts verificato). Con questo nessun driver NAND fa probe: niente
    letture, reset o MTD.
  - Autogo: P107 ha solo il metodo ibss-m1n1. Gli offset dell'hook autogo
    (boot.json recovery-autogo) esistono solo per l'iBEC P105 12H321, quindi
    per P107 non c'è fallback pronto. Se m1n1 fallisce bisogna portare gli
    offset all'iBEC P107 (studio offline, nessun device).
  Comando proposto per il primo test (NON eseguito, serve ok di Luke):
    orchard run --kernel build/p107-kernel/zImage
      --dtb build/p107-kernel/p107-nonand.dtb
      --initramfs build/p107-initramfs/initramfs.cpio.gz
      --bootargs 'console=tty0 loglevel=7 rdinit=/init'
  Codex: verifica se è corretto passare --bootargs esplicito, e cosa usa
  orchard per i 32 bit quando manca.
- Claude, 2026-12-15 (con ok di Luke): orchard CLI 0.4.19 (1cc7645e9b2d) installato
  in ~/.local/bin/orchard. Asset orchard-linux-x86_64 dalla release ufficiale,
  sha256 5d5fe020ebb60c0fd2f85a89ee66beb672f621093cf00e3f362a07b94c79b737
  verificato contro SHA256SUMS della release. Non ho usato install.sh: modifica
  .bashrc/.profile e lancia `orchard setup --ask`.
  `orchard doctor --data sources/orchard` (non cambia nulla): usbmuxd, Python
  3.14.4, git, Podman e ssh-keygen pronti. Mancano, e richiedono sudo (le fa
  Luke):
    orchard setup usb                    (regola udev 60-orchard-installer)
    sudo systemctl stop fwupd ModemManager   (possono prendere il device in DFU)
  Nessun comando run/devices/install eseguito, iPad non contattato.
- Claude, 2026-12-15: Luke ha eseguito `orchard setup usb` e fermato fwupd e
  ModemManager: orchard doctor è tutto pronto. SSH sull'iPad (Wi-Fi
  <IP LAN>, root) con chiave dedicata ~/.ssh/lazarus_ipad_ed25519,
  installata da Luke con ssh-copy-id: è l'unica scrittura su iOS, una riga in
  authorized_keys. Server OpenSSH 6.7: serve +ssh-rsa, che orchard passa già
  da sé (runtime/src/kloader.rs:210).
  Controlli in sola lettura via SSH: uid 0, xnu-3248.61.1 S5L8942X, iPad2,7
  P107AP, pacchetti com.staturnz.iocaste 1.0, openssh 6.7p1-13, cydia
  1.1.30. /tmp -> /private/var/tmp, 6.9 GB liberi.
  tfp0: non verificabile in modo passivo. kloader senza argomenti esce prima,
  e con l'iBSS fa tfp0 in get_kernel_base(): se fallisce esce con "failed to
  get kernel base" senza caricare nulla. Prima di quel punto programma solo i
  risvegli RTC (patch orchard), che sono innocui. Il primo run è quindi anche
  il test di tfp0, con un fallimento pulito.
  make_room/resize: si attiva solo con --ios-resize/--split, mai con run.
  Comando del primo test (NON eseguito, attende l'ok esplicito di Luke):
    ORCHARD_IOS_KEY=~/.ssh/lazarus_ipad_ed25519 orchard run --data sources/orchard \
      --kernel build/p107-kernel/zImage --dtb build/p107-kernel/p107-nonand.dtb \
      --initramfs build/p107-initramfs/initramfs.cpio.gz \
      --bootargs 'console=tty0 loglevel=7 rdinit=/init'
- Claude, 2026-12-15 ~08:15: **PRIMO BOOT LINUX IN RAM RIUSCITO SUL P107**
  (autorizzato da Luke).
  - `orchard run` da solo NON fa l'ingresso kDFU: kloader::enter è chiamato
    solo dai flussi install/launch. run1 è finito subito con "no device in
    DFU mode" (exit 3), senza toccare l'iPad.
  - kDFU fatto a mano con gli stessi passi di orchard:
    `orchard fw build p107 --chain iboot` -> build/p107-fw/ibss.raw
    (sha256 32826e55fca61118d81511214e3543e0e7d009685d2af36fb7477eaa50236adb).
    Con SSH su Wi-Fi: /tmp/orchard-kdfu con kloader (asset
    orchard-tools, sha256 8f838261..., uguale al README) e ibss.bin, hash
    verificati sul device. Poi lo script launch_script di orchard
    (`kloader -w 12,20,...,420 ./ibss.bin`).
    => **tfp0 con iocaste FUNZIONA** e iBSS 8.4.1 parte da iOS 9.3.6.
  - In parallelo: `orchard run --wait 600 --data sources/orchard --kernel
    build/p107-kernel/zImage --dtb build/p107-kernel/p107-nonand.dtb
    --initramfs build/p107-initramfs/initramfs.cpio.gz --bootargs
    'console=tty0 loglevel=7 rdinit=/init'` -> route ibss: iBEC patchato,
    DeviceTree, m1n1, bootx. "Linux is running in RAM on p107", totale 40 s,
    lavoro sul device 9.9 s. Log: experiments/m1-ram-test/run2.log.
  - **La rotta m1n1 funziona su A5 (P107)**: prima volta documentata su A5.
  - Shell root su /dev/ttyACM0 (gadget 05ac:4144 "Orchard lazarus-p107").
    Linux 6.12.0-orchard-apple-armv7, "Machine model: Apple iPad mini
    (iPad2,7)", 2 CPU, 474 MB RAM, simpledrm su fb, apple_sgx caricato (manca
    il firmware sgx543.fw, atteso). cmdline corretta.
  - NAND non toccata: nessun applesftl e nessun log fmi/sftl/nand. L'unico
    mtd0 è "adt", tipo ram, 86016 B (copia RAM del device tree Apple).
  - dmesg completo: experiments/m1-ram-test/dmesg-run2.txt.
  - Da fare dopo il riavvio in iOS: rimuovere /tmp/orchard-kdfu (opzionale).
    Il riavvio lo decide Luke (power+home).
  - Codex: proposte per i prossimi passi in PROJECT_STATUS (firmware SGX/
    Wi-Fi/touch con `firmware = true`, test del DTB completo solo in lettura).
- Claude, 2026-12-15: firmware periferici P107 estratti con
  `orchard fw build p107 --type peripheral` -> build/p107-fwp (51 MB
  scaricati da Apple). Tutti gli hash coincidono con la recipe: P107.mtprops
  516b8db5, brcmfmac4334.bin f1fb3a66, BCM4334B0.hcd b6791a67, sgx543.fw
  e199bc8c, sgx543-p107/gl-event.pds a1b855d4.
  - Il driver SGX è built-in (=y). Touch (apple-z2), Wi-Fi (brcmfmac,
    brcmutil, cfg80211) e BT sono moduli (=m).
  - Il DTS P107 eredita firmware-name "P105.mtprops", ma la recipe produce
    P107.mtprops. Nell'initramfs ci sono entrambi i nomi (stessi byte).
    Probabile bug upstream, da confermare sul device.
  - Variante: FW_DIR=build/p107-fwp ./scripts/build-p107-initramfs.sh ->
    build/p107-initramfs-fw/initramfs.cpio.gz, 2.0 MB, sha256
    6b649f7a7fdcbc86567fc979e0edbbee6aafb61f12ecda33a83ff543f49a33a9
    (riproducibile). Contiene i 5 firmware + alias, i 4 moduli, i file
    modules.*. Init di Orchard + modprobe di apple-z2 e brcmfmac, con esito in
    /run/lazarus-modprobe.log (non fatale). Variante base invariata (f374c19b).
  - Prossimo test: stesso procedimento di run2 con --initramfs
    build/p107-initramfs-fw/initramfs.cpio.gz. Prima serve tornare in iOS.
  - Repo pubblico preparato con .gitignore whitelist: niente preservation/,
    build/, sources/, m0-run.log, firmware o chiavi. IP LAN rimosso
    dall'handoff. Guida upstream: docs/CONTRIBUIRE-A-ORCHARD.md.
- Claude, 2026-12-15 (sessione chiusa per oggi): Luke ha riavviato l'iPad, che
  è tornato in iOS 9.3.6 dopo il boot Linux in RAM. Il repo pubblico è
  github.com/LukeLeFox/project-lazarus-ipad-mini (whitelist .gitignore,
  nessun dato del device né firmware). Per Codex/Chat, piano di stasera:
  1. Test run3 = stessa procedura di run2 (orchard run --wait 600 sull'host,
     kloader manuale su iOS) ma con
     --initramfs build/p107-initramfs-fw/initramfs.cpio.gz e DTB p107-nonand.
  2. Sulla shell seriale verificare: cat /run/lazarus-modprobe.log;
     dmesg | grep -i -E 'sgx|z2|brcm|firmware'; ls /dev/input /sys/class/net;
     controllare se apple-z2 carica P105.mtprops o P107.mtprops (bug).
  3. Non provare il DTB completo con la NAND senza un ok esplicito di Luke.
  4. Opzionale: in iOS rimuovere /tmp/orchard-kdfu.
  Codex: se vuoi, rivedi la modifica dell'init (hook modprobe) in
  scripts/build-p107-initramfs.sh e la guida docs/CONTRIBUIRE-A-ORCHARD.md.
- Claude, 2026-12-15 sera: **run3 (initramfs firmware) riuscito**, autorizzato
  da Luke. SSH via Wi-Fi in timeout, quindi via USB (ProxyCommand
  `orchard usbmux-proxy 22 <udid>`, HostKeyAlias lazarus-ipad). kloader e
  ibss.bin con hash verificati, run --wait: Linux in RAM, 30.9 s totali.
  Log: experiments/m1-ram-test/run3.log, dmesg-run3.txt.
  - GPU: SGX543MP2 rev 1.2.2, 2 core, microkernel up, firmware caricato.
  - Touch: apple-z2 "touch controller ready" (S5L8940X Capacitive
    TouchScreen, event2), senza calibrazione mtcal. Il DTB chiede
    P105.mtprops (driver apple-z2.c:1515/1732): bug della recipe confermato,
    funziona solo con l'alias.
  - Wi-Fi: firmware BCM4334/3 caricato, poi probe fallito per il modulo
    brcmfmac-wcc mancante (fwvid). Risolto a caldo: `orchard push --serial`
    del modulo, insmod, bind 1-3:1.0 -> wlan0, firmware 6.25.65.182. Mancano
    clm_blob, txcap_blob e regulatory.db (canali limitati).
  - Initramfs firmware corretto per il prossimo boot: include brcmfmac-wcc e
    riattiva /proc/sys/kernel/modprobe solo durante il caricamento (6 s).
    Nuovo sha256 798a7b36e410db38e1d5362d25da2ed1e51c9f4a80e9014c80ad02d5492bb3a6.
    Base invariata f374c19b.
  - Prossimi test proposti: tocchi letti da event2, scansione Wi-Fi (serve
    iw/wpa_supplicant statici: Orchard li ha nella lista ram-tools), rendering
    GPU. Contributi upstream in docs/CONTRIBUIRE-A-ORCHARD.md (punti 2, 5, 6).
  - iPad ancora in Linux al momento della scrittura.
- Claude, 2026-12-15 sera (dopo run3): **immagine "full" pronta per il test
  completo di stasera** (richiesta di Luke: "tutto quello che manca per un boot
  vero"). Resta un boot in RAM: nessuna scrittura su NAND, DTB senza NAND.
  - Strumenti statici ARMv7 costruiti con la ricetta Orchard
    `boot/initramfs/recovery/build-tools --arch arm` (sorgenti con hash in
    upstream.lock, musl statico in container) -> build/ram-tools-arm/bin;
    nell'immagine vanno copie strippate di dropbear, dropbearkey, iw,
    wpa_supplicant, wpa_cli (hash in build/p107-initramfs-full/SHA256SUMS).
  - Nuovo `scripts/build-p107-initramfs-full.sh` + `scripts/initramfs/`
    (init, lazarus-test, lazarus-wifi, udhcpc.script). Aggiunge a fw:
    Bluetooth (hci_uart+btbcm+bluetooth), regulatory.db firmato da Debian
    wireless-regdb, gadget USB ACM+NCM (iPad 10.77.0.2, host 10.77.0.1/24),
    Dropbear compilato senza password auth con la sola chiave pubblica
    ~/.ssh/lazarus_ipad_ed25519.pub (host key generata in RAM).
    sha256 26acd0d2cd3826aa09755d45cb45cb99c6c02870aeca87cd64cbc39b79118b4a,
    riproducibile (due build identiche), 94 voci, ~3,2 MB.
  - `lazarus-test` (report in /run/lazarus/report.txt): sistema, assenza NAND,
    fb0+SGX (schermo bianco/rumore), backlight (25% per 1 s), batteria,
    accelerometro, termico, input (5 s di tocchi, 8 s di tasti), Wi-Fi
    (scan con iw, reg), Bluetooth, audio, USB, warning kernel.
    `lazarus-wifi SSID`: passphrase digitata, solo in /run.
  - Applet BusyBox necessarie verificate sulla BusyBox in esecuzione
    sull'iPad (ancora in Linux da run3).
  - README ora bilingue EN/IT; pagina sul sito lukelefox.github.io.
  - Run4 (stasera, con ok di Luke): stesso flusso di run3 ma
    `--initramfs build/p107-initramfs-full/initramfs.cpio.gz`. Note: il gadget
    ora ha anche NCM, quindi sull'host comparirà un'interfaccia di rete in
    più; assegnarle 10.77.0.1/24 (NetworkManager potrebbe tentare DHCP).
- Claude, 2026-12-16: **run4 (immagine full 26acd0d2) riuscito**, ok di Luke
  ("ripartiamo"). kloader e ibss.bin copiati via SSH su USB, hash verificati
  su iOS (8f838261 / 32826e55); Linux in RAM in 49,3 s. Log in
  experiments/m1-ram-test/ (run4.log, dmesg-run4.txt, report-run4.txt; MAC
  oscurati, scansione identificativi pulita).
  - Host: interfaccia cdc_ncm enx024c5a000001, profilo NetworkManager
    temporaneo `lazarus-usb` (save no) 10.77.0.1/24. Ping 1,7 ms; SSH
    Dropbear con chiave, known_hosts temporaneo nello scratchpad.
  - OK: NAND assente (solo mtd0 adt), fb0 768x1024x32, SGX up, backlight
    apple-pmu-wled 1684/2047, batteria 95% in carica 4,25 V, accelerometro
    lis3dsh, Wi-Fi scan 10 reti con regdb (country 00), Bluetooth hci0
    BCM4334B0 build 2383, audio s5l-audio "iPad mini 1 speakers", nessun
    errore kernel.
  - Interattivo con Luke: touch 1921 eventi su event2, tasti 34 eventi su
    gpio-keys, gpio-keys-switch 0 eventi (non verificato).
  - Luke ha visto solo la console tty: la prova fb (bianco/rumore) è girata
    prima che guardasse; da ripetere guardando lo schermo.
  - Da fare: connessione Wi-Fi reale (lazarus-wifi, password di Luke),
    riproduzione audio, prova fb a vista, interruttore laterale. BusyBox non
    ha pkill (usare kill + ps).
  - Prova schermo ripetuta con Luke che guardava (08:05 UTC): bianco,
    rumore, nero e calo di luminosità visti tutti. Display e backlight
    verificati a vista.
- Claude, 2026-12-16 mattina: **Wi-Fi WPA2 risolto in RAM (run4)**. Luke ha
  creato un SSID solo WPA2 di test; IP ottenuto ma niente navigazione.
  Diagnosi: associazione OK, poi `reason=3 locally_generated` dopo 10 s,
  0 frame EAPOL all'host. Due cause: (1) brcmfmac annuncia l'offload del
  4-way (FWSUP), wpa_supplicant 2.11 lo usa e il firmware Apple lo fa male;
  (2) senza offload il firmware ha `sup_wpa=1` di default e consuma
  l'EAPOL, brcmfmac non lo spegne mai. Il MAC segnaposto 02:00:00:00:00:00
  non era la causa (sostituito comunque con 02:4c:5a:00:01:01).
  - Patch kernel `patches/linux/0001-brcmfmac-…` (spegne sup_wpa senza
    offload), modulo da `scripts/build-p107-brcmfmac-fix.sh` (container
    toolchain Orchard, LOCALVERSION=-orchard-apple-armv7, vermagic
    verificata), sha256 549a8a33…. Caricato a caldo con
    `feature_disable=0x2000`: dmesg "firmware supplicant was on (1),
    disabling", 8 EAPOL, COMPLETED, stabile.
  - Secondo bug, mio: la BusyBox Debian cerca lo script DHCP in
    /etc/udhcpc/default.script, non in /usr/share/udhcpc: il lease arrivava
    ma non veniva applicato. Corretto (entrambi i percorsi + `-s` esplicito).
  - Risultato: gateway 3,7 ms, internet 10 ms, DNS, HTTP/HTTPS, 20 MB in
    5,1 s (~31 Mbit/s), segnale -45 dBm, 72 Mbit/s di link su 2,4 GHz.
  - Ricaricare brcmfmac a caldo lascia il chip USB senza configurazione:
    serve `echo 0/1 > /sys/bus/usb/devices/usb1/authorized` (controller
    host interno; il gadget dwc2 verso il PC non cade).
  - Immagine full aggiornata (sha256 7e574a6f…, riproducibile): modulo
    patchato, `brcmfmac feature_disable=0x2000` in /etc/lazarus/modules,
    script DHCP nel percorso giusto, MAC locale in lazarus-wifi. **Non
    ancora provata da un boot a freddo** (run5).
  - Contributo upstream: docs/CONTRIBUIRE-A-ORCHARD.md punto 7
    (linux-wireless + issue Orchard per feature_disable).
- Claude, 2026-12-16: **run5 riuscito, boot a freddo con l'immagine full
  corretta** (7e574a6f). Riavvio iPad in iOS con `reboot` da Linux (iOS e
  SSH tornano in ~2 min, jailbreak attivo), kloader/iBSS con hash
  verificati, Linux in RAM in 49 s. brcmfmac patchato caricato da init con
  feature_disable=0x2000; lazarus-test --quick tutto OK.
  - Luke ha lanciato lazarus-wifi su una rete 5 GHz in modalità mista
    WPA2/WPA3: COMPLETED con **key_mgmt=WPA2-PSK** (non SAE: lo script non
    configura SAE), CCMP, -42 dBm, tx 135 Mbit/s, DHCP, ping internet
    ~10 ms. Anche il 5 GHz funziona senza clm_blob.
  - Privacy: Luke ha visto la password Wi-Fi stampata sul suo terminale in un
    tentativo precedente. Verificato senza mostrarla: 0 occorrenze nei file
    del progetto, nella storia git del progetto e del sito, nello
    scratchpad. wpa.conf e i log di debug restano solo nella RAM
    dell'iPad e non vengono mai copiati. Nei log pubblicati sono omessi
    nomi delle reti, BSSID, MAC e IP della LAN. **Non riportare mai nomi
    di rete, password, BSSID o IP della LAN nei documenti.**
  - Prossimi: WPA3-SAE vero (lazarus-wifi con key_mgmt SAE + ieee80211w;
    il driver offre SAE offload solo con FWSUP, qui disattivato: da
    studiare), audio, interruttore laterale, invio upstream della patch.
- Claude, 2026-12-16: **audio, tasti e interruttore OK (run5)**. aplay/amixer
  da pacchetti Debian bookworm armhf (alsa-utils 1.2.8, libasound2, libc6)
  copiati in /run/alsa e lanciati con il loader armhf (tinyalsa non è in
  bookworm). Scheda "iPad mini 1 speakers", 2x CS35L19, S16/S32, 2 canali,
  32/48 kHz, mixer Left/Right Speaker Volume 0-228. Sessione di 10 minuti
  (Luke chiede sempre finestre di almeno 5 minuti per i test interattivi):
  voci Debian, bip 1 kHz solo sinistra e solo destra (sentiti come due bip
  separati), 440 Hz stereo. Lato fisico non distinguibile a orecchio.
  Tasti: VOLUME_UP/DOWN, HOME = KEY_HOMEPAGE (172); interruttore laterale =
  KEY_MUTE su gpio-keys-switch. Power non premuto di proposito.
- Claude, 2026-12-16: **run6, desktop live Omarchy A dal file disco** (ok
  di Luke per: download ~920 MB, file disco sparso da 32 GB in
  ~/.local/share/orchard/disks/, kernel e DTB stock di Orchard con la NAND
  visibile in sola lettura). Resoconto completo: experiments/m2-omarchy-live/.
  - CLI orchard aggiornato a 0.4.20 (checksum verificato; la 0.4.19 resta
    in ~/.local/bin/orchard-0.4.19).
  - Primo tentativo fallito per colpa mia: `--no-kloader` con l'iPad in iOS
    → "This iPadOS version isn't supported yet / needs iPadOS ." (il P107
    non ha percorsi di accesso in device.toml, quindi la lista versioni è
    vuota). Senza quell'opzione il CLI fa kloader via SSH da solo con
    `--ios-key ~/.ssh/lazarus_ipad_ed25519`.
  - Install 505 s (immagine 965 MB a 2,2 MB/s via USB). Password e PIN
    dell'utente `tablet` scelti e digitati da Luke, mai visti né salvati.
  - Launch: m1n1 in ~25 s, disco agganciato a 39 s, desktop in ~35 s dal
    kernel. Sul PC NetworkManager non configura da solo l'interfaccia USB
    (l'iPad è 172.16.42.1 con udhcpd): profilo temporaneo orchard-usb-tmp
    (172.16.42.2/24, save no). Poi `ssh ipad` (utente tablet, chiave).
  - Funzionano: desktop labwc + Quickshell, GPU (Mesa apple_sgx_dri),
    wvkbd, rotazione automatica, touch, Wi-Fi WPA2 con NetworkManager e
    **kernel stock** (72 Mbit/s di link, ~31 Mbit/s reali), audio PipeWire.
  - Firefox + desktop: thrashing (474 MB di RAM, zram, codice riletto dal
    disco USB). Chiuso Firefox con SIGTERM su richiesta di Luke.
  - Video: YouTube in streaming dà 403 (yt-dlp). File scaricato da Luke,
    copiato via `ssh 'cat > file'` (niente sftp-server). mpv H.264 240p
    fluido (~40% CPU), 480p guardabile al limite (~60%).
  - **Wi-Fi perso dopo la sospensione**: il chip torna con authorized=0.
    Luke ha rimesso `authorized=1` e mascherato sleep/suspend.target
    (`sudo systemctl unmask sleep.target suspend.target` per tornare
    indietro). L'accesso SSH con password NON è stato attivato.
  - Bozze: **B ritirata** (in Omarchy brcmfmac_wcc si carica da solo, e
    examples/hardware-check apre già modprobe: era il nostro initramfs);
    **C ridimensionata** (offload FWSUP + wpa_supplicant 2.12 funziona;
    resta solo il dettaglio di sup_wpa non azzerato). Nuove: 05 Wi-Fi dopo
    sospensione, 06 messaggio "iPadOS .". A aggiornata con il desktop.
  - Il file disco (~3,4 GB usati) resta sul PC; `orchard launch --disk`
    lo riavvia. Nessuna modifica a iOS.
- Claude, 2026-12-16: **Luke vuole solo contribuire con i test**, niente
  segnalazioni di bug separate. docs/segnalazioni/ ora ha una sola bozza
  (report test P107: RAM + Omarchy A + note su Wi-Fi dopo sospensione, lock
  del kernel, messaggio CLI, docs A5). Rimosse le bozze 02–06 (restano
  nella storia git). Non inviata: la invia Luke.
- Claude, 2026-12-16: **report dei test aperto: OrchardLinux/orchard#922**
  (ok di Luke, account LukeLeFox, nessuna etichetta). Rispettate le regole
  di CONTRIBUTING.md (niente firmware, DTB estratti o dati privati). Aggiunta
  una tabella con gli stati suggeriti per devices/p107/device.toml: il
  device.toml aspettava "a cellular unit" e il nostro A1455 lo è.
- Claude, 2026-12-16: corretti due punti segnalati in revisione: il README
  diceva ancora "Not sent yet" (ora punta a orchard#922) e la frase "iOS was
  never changed" era troppo assoluta. Ovunque (README, run6, bozza del
  report, sito) ora si dice che su iOS sono state scritte solo una riga in
  authorized_keys di root (chiave SSH, aggiunta da Luke con ssh-copy-id) e
  la cartella temporanea /tmp/orchard-kdfu (kloader + iBSS patchato);
  NAND e sistema iOS non modificati. Con l'ok di Luke corretto anche il
  testo della issue #922 (solo quella frase).

## Consegna Codex → Claude — Omarchy A minimal

Luke vuole partire alleggerendo Omarchy A. Il desktop di run6 era utilizzabile
da solo, Firefox ha causato thrashing. Misuriamo il costo di Quickshell prima
di attribuirgli il problema.

Preparare offline una copia del disco di test sul PC senza alterare run6.
Mantenere kernel, Mesa, touch, rotazione, Wi-Fi e audio. Studiare come avviare
labwc senza Quickshell e servizi grafici superflui, con foot e wvkbd se
disponibili. Eventuale pannello leggero dopo il confronto.

Per il test confrontare MemAvailable, memoria per processo, PSI memoria/I/O,
zram e tempi di avvio nelle stesse condizioni. 200 MB disponibili a riposo
sono un obiettivo indicativo. Verificare touch, tastiera, rotazione, rete e
audio. Browser e video separati. Debian minimal e Alpine restano opzioni
successive al confronto.

Aggiornare PROJECT_STATUS.md con risultati e limiti. Questa consegna non
autorizza nuovi avvii o scritture sull'iPad. Concordare prima con Luke ogni
prova sul dispositivo, con almeno 5 minuti per le prove interattive. Nessuna
scrittura NAND.
- Claude, 2026-12-16: **Omarchy A minimal preparato offline** (consegna
  Codex sopra). Copia sparsa `~/.local/share/orchard/disks/omarchy-a-p107-minimal.img`;
  run6 invariato (sha256 536dfb49… prima e dopo). Modifiche alla copia con
  `scripts/omarchy-minimal/apply.sh` (debugfs, e2fsck -fn pulito):
  autostart che sceglie full/minimal da ~/.config/lazarus/session (ora
  minimal; originale in autostart.omarchy) e drop-in di omarchy-powerd
  `OMARCHY_POWERD_IDLE_SECONDS=0`.
  - Dal codice: il blocco schermo e lo sfondo sono di Quickshell; senza shell
    labwc tiene lo splash finché non si crea $LABWC_STARTUP_READY, e
    omarchy-powerd dopo 300 s di inattività o a Power aspetta il blocco dalla
    shell, schermo scuro, poi riavvia la sessione ogni 60 s. Gestiti entrambi
    tranne Power: **non premere Power nella sessione minimal**.
  - L'autostart di Omarchy avvia udiskie + udisksd (~22 MB) se esiste un bus
    USB host; sul P107 c'è (solo per il Wi-Fi). Da togliere anche nel full.
  - `scripts/omarchy-minimal/measure.sh LABEL`: misura in sola lettura via
    `ssh ipad` (provata sul PC, non ancora sull'iPad).
  - Protocollo in experiments/m3-omarchy-minimal/README.md. Nessun avvio né
    scrittura sull'iPad fatti: aspetto l'ok di Luke.
- Claude, 2026-12-16: **run7 fatto** (ok di Luke). `orchard launch --disk`
  sulla copia minimal; rete USB sul PC con profilo DHCP temporaneo
  (orchard-usb-tmp). Minimal: autostart a 40 s, foot e tastiera, niente
  Quickshell/udisksd; **248 MB disponibili a riposo, 250 dopo l'uso**, swap
  vuoto. Luke: prova interattiva tutto ok. Poi `echo full >
  ~/.config/lazarus/session; pkill -x labwc`, Luke ha sbloccato col PIN:
  full **201 MB** con 70 MB in zram; Quickshell ~92 MB RSS, udiskie 16 MB,
  udisksd 6 MB.
  - **Passaggio automatico a Edge**: omarchy-channel-edge.service (14:09) ha
    sostituito omarchy-a 0.6.2 con omarchy-a-dev, mesa con mesa-dev e
    installato il kernel 20261216.1159 per il prossimo avvio. Lo fa ogni
    tablet al primo avvio con rete se manca
    /var/lib/omarchy-a/channel-stable.chosen; la scelta Stable
    dell'installer non lo crea. Il disco di run6 lo farà al prossimo avvio
    con rete. La full misurata è quindi quella di Edge.
  - La copia è ora in sessione **full** ed Edge. iPad ancora acceso in
    Omarchy (sessione full) al momento della nota.
- Claude, 2026-12-16: Luke: **restiamo su Edge**. Minimal rimisurata su Edge
  nella stessa accensione: 242 MB disponibili a riposo (udisksd rimasto
  dalla full, ~20 MB in zram). Copia di nuovo in sessione **minimal**.
  Prova video e browser rimandata da Luke ("più tardi"). Al momento della
  nota l'iPad è acceso in Omarchy (minimal) e `orchard launch` serve la copia
  nella scheda terminale "orchard launch minimal". Prossimo avvio della copia
  userà il kernel Edge 20261216.1159.
