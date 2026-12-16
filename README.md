# Project Lazarus – Linux on the iPad mini 1 (P107, A1455)

**[English](#english) · [Italiano](#italiano)** · Web: <https://lukelefox.github.io/project-lazarus-ipad-mini/>

---

## English

Work log, scripts and hardware logs for booting Linux **in RAM** on a
first-generation iPad mini, Wi-Fi + Cellular (iPad2,7 / P107AP / Apple A5
S5L8942X, 16 GB), running iOS 9.3.6 with the iocaste jailbreak, **without
touching the NAND or iOS's system and data**. Only two things were written on
iOS: one line in root's `authorized_keys` (a dedicated SSH key, added by the
owner with `ssh-copy-id`) and the temporary folder `/tmp/orchard-kdfu`
(kloader and the patched iBSS, copied over SSH for each kDFU entry). Everything builds on
[OrchardLinux](https://github.com/OrchardLinux/orchard) (kernel, m1n1,
firmware recipes, the `orchard` CLI) and Project Cascadia.

> Status 2026-12-16: **Linux 6.12 runs in RAM on the P107, with display, GPU, touch, buttons, Wi-Fi, Bluetooth, battery, sensors and SSH over USB working.** Entry through
> kDFU (kloader on iOS 9.3.6 + iocaste), then patched iBSS/iBEC 8.4.1 →
> m1n1 → Linux. As far as Orchard's documentation says, this is the first
> time the m1n1 route has run on an A5 board.
>
> **run6: a full desktop (Omarchy A, labwc) runs on the P107 from a disk
> file on the computer**, with GPU, on-screen keyboard, auto-rotate and
> Wi-Fi on Orchard's stock kernel. See [Live desktop](#live-desktop-omarchy-a-run6).

### Results

| What | Result |
|---|---|
| Device identity | iPad2,7, P107AP, iOS 9.3.6 (13G37), 16 GB |
| kDFU with kloader from iOS 9.3.6 + iocaste (tfp0) | ✅ |
| Patched iBSS/iBEC 8.4.1 (12H321) from kDFU | ✅ |
| 32-bit m1n1 + bootx → Linux 6.12.0-orchard-apple-armv7 | ✅ ~4 s after bootx |
| Root shell over USB serial (ACM gadget) | ✅ |
| Framebuffer console (simpledrm) and direct `/dev/fb0` writes | ✅ white, noise and black seen on screen (run4) |
| GPU SGX543MP2 (`sgx543.fw`) | ✅ microkernel up, 2 cores (run3) |
| Touch `apple-z2` (`P105.mtprops`) | ✅ controller ready, input event (run3) |
| Wi-Fi BCM4334 (`brcmfmac` + `brcmfmac-wcc`) | ✅ `wlan0` (run3) |
| SSH over USB network (NCM, key only) | ✅ (run4) |
| Touch events | ✅ 1921 events read from the touchscreen (run4) |
| Buttons (volume, home) and side switch | ✅ `gpio-keys` VOLUME_UP/DOWN, HOME (KEY_HOMEPAGE); side switch as KEY_MUTE (run4–run5) |
| Wi-Fi scan with `iw` + signed regulatory.db | ✅ 10 networks (run4) |
| Wi-Fi WPA2 join, DHCP, internet | ✅ ~31 Mbit/s down; in our minimal RAM image it needed a brcmfmac fix ([`patches/linux/`](patches/linux/), run4), the full system does not (run6) |
| Same from a cold boot, 2.4 and 5 GHz | ✅ run5: WPA2-PSK on 5 GHz (WPA2/WPA3 transition network), -42 dBm; WPA3-SAE not tested yet |
| Bluetooth BCM4334B0 (`hci_uart`) | ✅ `hci0` up, firmware build 2383 (run4) |
| Battery and charger (PMU, HDQ) | ✅ capacity, voltage, current, temperature (run4) |
| Backlight `apple-pmu-wled` | ✅ dimmed and restored, seen on screen (run4) |
| Accelerometer lis3dsh | ✅ (run4) |
| Audio (s5l-audio, 2x CS35L19) | ✅ playback on both channels, by ear (run5, Debian `aplay` from RAM) |
| NAND | untouched: flash controller disabled in the test DTB |

Logs: [`experiments/m1-ram-test/`](experiments/m1-ram-test/)
(`run2` = first boot, `run3` = boot with firmware, `run4` = full image, `run5` = cold boot with the Wi-Fi fix).

### Live desktop (Omarchy A, run6)

Omarchy A 0.6.2 (Arch Linux ARM, labwc + Quickshell) installed with
`orchard install omarchy-a --disk` into a **disk file on the computer** and
started with `orchard launch --disk`: the iPad reads its root over USB, iOS
and the NAND are not changed (the NAND is visible read-only, not mounted).
Orchard's stock kernel, none of our patches.

| What | Result |
|---|---|
| Desktop, touch, GPU (Mesa `apple_sgx_dri`, GLES2) | ✅ |
| On-screen keyboard (`wvkbd`), auto-rotate | ✅ |
| Wi-Fi WPA2-PSK with NetworkManager | ✅ 72 Mbit/s link, ~31 Mbit/s download |
| Kernel → graphical target | ~35 s |
| Firefox + desktop | ❌ memory thrashing (474 MB RAM): unusable |
| Video, `mpv` H.264 240p / 480p, software decode | ✅ smooth (~40% CPU) / watchable at the limit (~60%) |
| Wi-Fi after suspend | ❌ chip comes back unauthorized; workaround in the log |

Details, numbers and workarounds: [`experiments/m2-omarchy-live/`](experiments/m2-omarchy-live/).

### RAM images

| Image | Script | Contents |
|---|---|---|
| base | `scripts/build-p107-initramfs.sh` | BusyBox + Orchard minimal-boot init (USB serial shell) |
| fw | `FW_DIR=build/p107-fwp scripts/build-p107-initramfs.sh` | base + firmware + touch/Wi-Fi modules |
| **full** | `scripts/build-p107-initramfs-full.sh` | fw + Bluetooth, signed `regulatory.db`, `iw`, `wpa_supplicant`, Dropbear over USB network (key only), `lazarus-test`, `lazarus-wifi` |

The **full** image (reproducible, ~3.2 MB) gives:
- serial shell: `screen /dev/ttyACM0 115200`
- USB network (NCM): iPad `10.77.0.2`, computer `10.77.0.1/24` on the new
  USB interface, then `ssh -i ~/.ssh/lazarus_ipad_ed25519 root@10.77.0.2`
  (only the public key given at build time is accepted; no passwords)
- `lazarus-test`: one report of every peripheral (asks for touches and
  buttons); `lazarus-test --quick` skips the interactive steps
- `lazarus-wifi SSID`: joins a network; the passphrase is typed and kept in RAM only

### How to reproduce

You need a Linux host with Podman, usbmuxd, the `orchard` CLI and root SSH
to the jailbroken iOS. Details: [`docs/p107-boot-study.md`](docs/p107-boot-study.md)
and the journal [`CLAUDE_HANDOFF.md`](CLAUDE_HANDOFF.md) (Italian).

```bash
./scripts/fetch-sources.sh                       # Orchard, tools, Cascadia
git clone --branch armv7 https://github.com/OrchardLinux/linux sources/linux-armv7
# Orchard's kernel lock 07247fc lacks the P107 DTB: armv7 >= a2d3000 is needed
sources/orchard/kernel/build p107 --kernel-tree sources/linux-armv7 --output build/p107-kernel
./scripts/make-p107-nonand-dtb.sh                # test DTB, NAND disabled
orchard fw build p107 --chain iboot --data sources/orchard --out build/p107-fw          # ibss.raw
orchard fw build p107 --type peripheral --data sources/orchard --out build/p107-fwp     # Wi-Fi, BT, touch, GPU
./scripts/build-p107-brcmfmac-fix.sh            # brcmfmac with the WPA2 fix
OMA_RECOVERY_TOOLS_WORK=$PWD/build/ram-tools-arm \
  sources/orchard/boot/initramfs/recovery/build-tools --arch arm                        # static dropbear, iw, wpa
./scripts/build-p107-initramfs.sh                # BusyBox armhf
./scripts/build-p107-initramfs-full.sh           # full image
```

Boot (writes only `/tmp/orchard-kdfu` on iOS; Linux runs in RAM):

```bash
# 1) computer: wait for kDFU
orchard run --wait 600 --data sources/orchard \
  --kernel build/p107-kernel/zImage --dtb build/p107-kernel/p107-nonand.dtb \
  --initramfs build/p107-initramfs-full/initramfs.cpio.gz \
  --bootargs 'console=tty0 loglevel=7 rdinit=/init'
# 2) iOS over SSH: copy kloader (orchard-tools asset) and build/p107-fw/ibss.raw
#    to /tmp/orchard-kdfu (as ibss.bin), then run
#    ./kloader -w 12,20,30,45,60,90,150,240,420 ./ibss.bin
# 3) computer: serial shell or SSH over USB
screen /dev/ttyACM0 115200
```

`orchard run` 0.4.19 does **not** enter kDFU from iOS by itself (only
`install`/`launch` do), so step 2 is manual. Back to iOS: force restart
(power + home) or `reboot`.

### What this repository does NOT contain

No iOS backup, SHSH blobs, ECID, UDID, serial number or IMEI; no Apple
firmware (it is extracted on your host from Orchard's recipes); no binaries,
private keys, tokens or passwords. `.gitignore` is a whitelist.

### Layout

- `PROJECT_STATUS.md` (short status), `CLAUDE_HANDOFF.md` (shared journal between AI assistants and Luke, Italian).
- `docs/`: boot chain study, independent reviews, upstream contribution guide.
- `scripts/`: preservation (backup, SHSH), source fetch, DTB and initramfs builds; `scripts/initramfs/` holds the RAM init, `lazarus-test`, `lazarus-wifi`.
- `experiments/`: hardware test logs.
- `patches/linux/`: kernel patches found during the tests (brcmfmac WPA2 fix).

### Contributing upstream

[`docs/CONTRIBUIRE-A-ORCHARD.md`](docs/CONTRIBUIRE-A-ORCHARD.md) (Italian)
has the background. The contribution is one **P107 test report** (RAM boot
and Omarchy A, with notes from the tests), drafted in
[`docs/segnalazioni/`](docs/segnalazioni/) and checked for duplicates. Opened as
[OrchardLinux/orchard#922](https://github.com/OrchardLinux/orchard/issues/922) on 2026-12-16.

---

## Italiano

Diario di lavoro, script e log per avviare Linux **in RAM** su un iPad mini di
prima generazione, variante Wi-Fi + Cellular (iPad2,7 / P107AP / A5
S5L8942X, 16 GB), con iOS 9.3.6 e jailbreak iocaste, **senza toccare la NAND
né il sistema e i dati di iOS**. Su iOS sono state scritte solo due cose: una
riga in `authorized_keys` di root (una chiave SSH dedicata, aggiunta dal
proprietario con `ssh-copy-id`) e la cartella temporanea `/tmp/orchard-kdfu`
(kloader e l'iBSS patchato, copiati via SSH a ogni ingresso in kDFU). Il lavoro si appoggia interamente su
[OrchardLinux](https://github.com/OrchardLinux/orchard) (kernel, m1n1,
recipe firmware, CLI `orchard`) e su Project Cascadia.

> Stato al 16/12/2026: **Linux 6.12 gira in RAM sul P107, con schermo, GPU, touch, tasti, Wi-Fi, Bluetooth, batteria, sensori e SSH via USB funzionanti**, entrando da kDFU
> (kloader da iOS 9.3.6 + iocaste) e poi iBSS/iBEC 8.4.1 patchati → m1n1 →
> Linux. Per quanto risulta dalla documentazione Orchard, è la prima volta che
> la rotta m1n1 gira su una scheda A5.
>
> **run6: un desktop completo (Omarchy A, labwc) gira sul P107 da un file
> disco sul PC**, con GPU, tastiera a schermo, rotazione automatica e Wi-Fi
> con il kernel stock di Orchard. Vedi [Desktop live](#desktop-live-omarchy-a-run6).

### Risultati

| Cosa | Esito |
|---|---|
| Identità device | iPad2,7, P107AP, iOS 9.3.6 (13G37), 16 GB |
| Ingresso kDFU con kloader da iOS 9.3.6 + iocaste (tfp0) | ✅ |
| iBSS/iBEC 8.4.1 (12H321) patchati, avviati da kDFU | ✅ |
| m1n1 32 bit + bootx → Linux 6.12.0-orchard-apple-armv7 | ✅ in ~4 s dopo bootx |
| Shell root su USB serial (gadget ACM) | ✅ |
| Console su framebuffer (simpledrm) e scrittura diretta su `/dev/fb0` | ✅ bianco, rumore e nero visti sullo schermo (run4) |
| GPU SGX543MP2 (`sgx543.fw`) | ✅ microkernel avviato, 2 core (run3) |
| Touch `apple-z2` (`P105.mtprops`) | ✅ controller pronto, input event (run3) |
| Wi-Fi BCM4334 (`brcmfmac` + `brcmfmac-wcc`) | ✅ `wlan0` (run3) |
| SSH su rete USB (NCM, solo chiave) | ✅ (run4) |
| Eventi touch | ✅ 1921 eventi letti dal touchscreen (run4) |
| Tasti (volume, home) e interruttore laterale | ✅ `gpio-keys` VOLUME_UP/DOWN, HOME (KEY_HOMEPAGE); interruttore come KEY_MUTE (run4–run5) |
| Scansione Wi-Fi con `iw` + regulatory.db firmato | ✅ 10 reti (run4) |
| Connessione Wi-Fi WPA2, DHCP, internet | ✅ ~31 Mbit/s in download; nella nostra immagine RAM minima serviva una correzione a brcmfmac ([`patches/linux/`](patches/linux/), run4), nel sistema completo no (run6) |
| Lo stesso da boot a freddo, 2,4 e 5 GHz | ✅ run5: WPA2-PSK a 5 GHz (rete mista WPA2/WPA3), -42 dBm; WPA3-SAE non ancora provato |
| Bluetooth BCM4334B0 (`hci_uart`) | ✅ `hci0` attivo, firmware build 2383 (run4) |
| Batteria e caricatore (PMU, HDQ) | ✅ carica, tensione, corrente, temperatura (run4) |
| Retroilluminazione `apple-pmu-wled` | ✅ abbassata e ripristinata, verificata a vista (run4) |
| Accelerometro lis3dsh | ✅ (run4) |
| Audio (s5l-audio, 2x CS35L19) | ✅ riproduzione su entrambi i canali, verificata a orecchio (run5, `aplay` Debian in RAM) |
| NAND | non toccata: controller disattivato nel DTB di test |

Log: [`experiments/m1-ram-test/`](experiments/m1-ram-test/)
(`run2` = primo boot, `run3` = boot con firmware, `run4` = immagine full, `run5` = boot a freddo con la correzione Wi-Fi).

### Desktop live (Omarchy A, run6)

Omarchy A 0.6.2 (Arch Linux ARM, labwc + Quickshell) installato con
`orchard install omarchy-a --disk` in un **file disco sul PC** e avviato con
`orchard launch --disk`: l'iPad legge la sua root via USB, iOS e NAND non
vengono modificati (la NAND è visibile in sola lettura, non montata).
Kernel stock di Orchard, nessuna nostra patch.

| Cosa | Esito |
|---|---|
| Desktop, touch, GPU (Mesa `apple_sgx_dri`, GLES2) | ✅ |
| Tastiera a schermo (`wvkbd`), rotazione automatica | ✅ |
| Wi-Fi WPA2-PSK con NetworkManager | ✅ link 72 Mbit/s, ~31 Mbit/s in download |
| Kernel → desktop grafico | ~35 s |
| Firefox + desktop | ❌ la RAM (474 MB) finisce, il sistema rallenta fino a essere inutilizzabile |
| Video, `mpv` H.264 240p / 480p, decodifica software | ✅ fluido (~40% CPU) / guardabile, al limite (~60%) |
| Wi-Fi dopo la sospensione | ❌ il chip torna non autorizzato; rimedio nel resoconto |

Dettagli, misure e rimedi: [`experiments/m2-omarchy-live/`](experiments/m2-omarchy-live/).

### Immagini RAM

| Immagine | Script | Contenuto |
|---|---|---|
| base | `scripts/build-p107-initramfs.sh` | BusyBox + init minimal-boot di Orchard (shell seriale) |
| fw | `FW_DIR=build/p107-fwp scripts/build-p107-initramfs.sh` | base + firmware + moduli touch e Wi-Fi |
| **full** | `scripts/build-p107-initramfs-full.sh` | fw + Bluetooth, `regulatory.db` firmato, `iw`, `wpa_supplicant`, Dropbear su rete USB (solo chiave), `lazarus-test`, `lazarus-wifi` |

Con l'immagine **full** (riproducibile, ~3,2 MB):
- shell seriale: `screen /dev/ttyACM0 115200`
- rete USB (NCM): iPad `10.77.0.2`, computer `10.77.0.1/24` sulla nuova
  interfaccia USB, poi `ssh -i ~/.ssh/lazarus_ipad_ed25519 root@10.77.0.2`
  (accetta solo la chiave pubblica data in fase di build; niente password)
- `lazarus-test`: report di tutte le periferiche (chiede di toccare lo
  schermo e premere i tasti); `lazarus-test --quick` salta i passi interattivi
- `lazarus-wifi SSID`: si collega a una rete; la passphrase si digita e resta solo in RAM

### Come riprodurre

Gli stessi comandi della sezione inglese. Serve un host Linux con Podman,
usbmuxd, il CLI `orchard` e SSH come root sull'iOS jailbroken; dettagli in
[`docs/p107-boot-study.md`](docs/p107-boot-study.md) e nel diario
[`CLAUDE_HANDOFF.md`](CLAUDE_HANDOFF.md).

`orchard run` (0.4.19) **non** fa da solo l'ingresso kDFU da iOS (lo fanno
solo `install`/`launch`): il passo con kloader è manuale. Per tornare a iOS:
riavvio forzato (power + home) o `reboot` da Linux.

### Cosa questo repo NON contiene

Nessun backup iOS, blob SHSH, ECID, UDID, numero di serie o IMEI; nessun
firmware Apple (si estrae sull'host dalle recipe di Orchard); nessun binario,
chiave privata, token o password. Il `.gitignore` è una whitelist.

### Struttura

- `PROJECT_STATUS.md` (stato sintetico), `CLAUDE_HANDOFF.md` (diario condiviso tra assistenti AI e Luke).
- `docs/`: studio della boot chain, revisioni indipendenti, guida al contributo upstream.
- `scripts/`: preservazione (backup, SHSH), fetch sorgenti, build di DTB e initramfs; `scripts/initramfs/` contiene init, `lazarus-test`, `lazarus-wifi`.
- `experiments/`: log dei test su hardware.
- `patches/linux/`: patch del kernel nate dai test (correzione WPA2 di brcmfmac).

### Contribuire a Orchard

[`docs/CONTRIBUIRE-A-ORCHARD.md`](docs/CONTRIBUIRE-A-ORCHARD.md) spiega cosa
mandare a quale repository di Orchard. Il contributo è un solo **report
dei test sul P107** (boot in RAM e Omarchy A, con le note emerse), in bozza
in [`docs/segnalazioni/`](docs/segnalazioni/), verificato contro i duplicati.
Aperto il 16/12/2026 come
[OrchardLinux/orchard#922](https://github.com/OrchardLinux/orchard/issues/922).

---

## Credits / Crediti

OrchardLinux (kernel, m1n1, tools, P107 data by
[@infirms](https://github.com/infirms), issue #812), Project Cascadia (rzxvx),
kloader (winocm, xerub), iocaste (staturnz), Dropbear, wpa_supplicant, iw,
BusyBox, Debian wireless-regdb.
