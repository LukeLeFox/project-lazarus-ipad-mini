# Project Lazarus – Linux su iPad mini 1 (P107, A1455)

Diario di lavoro, script e log per avviare Linux **in RAM** su un iPad mini di
prima generazione, variante Wi-Fi + Cellular (iPad2,7 / P107AP / A5
S5L8942X), con iOS 9.3.6 e jailbreak iocaste, **senza modificare iOS né la
NAND**. Il lavoro si appoggia interamente su [Orchard](https://github.com/OrchardLinux/orchard)
(kernel, m1n1, recipe firmware, CLI `orchard`) e su Project Cascadia.

> Stato al 2026-12-15: **Linux 6.12 avviato in RAM sul P107**, con shell di
> root via USB serial, entrando da kDFU (kloader da iOS 9.3.6 + iocaste) e poi
> iBSS/iBEC 8.4.1 patchati → m1n1 → Linux. Per quanto risulta dalla
> documentazione Orchard, è la prima volta che la rotta m1n1 gira su una
> scheda A5.

## Risultati

| Cosa | Esito |
|---|---|
| Identità device | iPad2,7, P107AP, iOS 9.3.6 (13G37), 16 GB |
| Ingresso kDFU con kloader da iOS 9.3.6 + iocaste (tfp0) | ✅ funziona |
| iBSS/iBEC 8.4.1 (12H321) patchati, avviati da kDFU | ✅ |
| m1n1 32 bit + bootx → Linux 6.12.0-orchard-apple-armv7 | ✅ in ~4 s dopo bootx |
| Shell root su USB serial (gadget ACM, `/dev/ttyACM0`) | ✅ |
| Console su framebuffer (simpledrm) | ✅ |
| NAND | non toccata: controller disattivato nel DTB di test |
| GPU SGX543MP2 (firmware `sgx543.fw`) | ✅ microkernel avviato, 2 core (run3) |
| Touch `apple-z2` (`P105.mtprops`) | ✅ "touch controller ready", input event2 (run3) |
| Wi-Fi BCM4334 (`brcmfmac`) | ✅ `wlan0` dopo il caricamento di `brcmfmac-wcc` (run3, a caldo; initramfs corretto) |

Log: [`experiments/m1-ram-test/`](experiments/m1-ram-test/) (`run2.log`/`dmesg-run2.txt` = primo boot, `run3.log`/`dmesg-run3.txt` =
boot con firmware).

## Come riprodurre (riassunto)

Serve un host Linux con Podman, usbmuxd, il CLI `orchard` e accesso SSH come
root all'iOS jailbroken. Dettagli e motivazioni in
[`docs/p107-boot-study.md`](docs/p107-boot-study.md) e nel diario
[`CLAUDE_HANDOFF.md`](CLAUDE_HANDOFF.md).

```bash
./scripts/fetch-sources.sh                       # Orchard, tools, Cascadia
git clone --branch armv7 https://github.com/OrchardLinux/linux sources/linux-armv7
# kernel + DTB (il lock di Orchard 07247fc non ha ancora il DTB P107: serve armv7 >= a2d3000)
sources/orchard/kernel/build p107 --kernel-tree sources/linux-armv7 --output build/p107-kernel
./scripts/make-p107-nonand-dtb.sh                # DTB di test con la NAND disattivata
./scripts/build-p107-initramfs.sh                # BusyBox armhf + init minimal-boot
orchard fw build p107 --chain iboot --data sources/orchard --out build/p107-fw   # ibss.raw
```

Avvio (scrive solo `/tmp/orchard-kdfu` su iOS; Linux gira in RAM):

```bash
# 1) host: attende il device in kDFU
orchard run --wait 600 --data sources/orchard \
  --kernel build/p107-kernel/zImage --dtb build/p107-kernel/p107-nonand.dtb \
  --initramfs build/p107-initramfs/initramfs.cpio.gz \
  --bootargs 'console=tty0 loglevel=7 rdinit=/init'
# 2) iOS, via SSH: copiare kloader (asset di orchard-tools) e build/p107-fw/ibss.raw
#    in /tmp/orchard-kdfu (come ibss.bin) e lanciare:
#    ./kloader -w 12,20,30,45,60,90,150,240,420 ./ibss.bin
# 3) host: shell
screen /dev/ttyACM0 115200
```

`orchard run` (0.4.19) **non** fa da solo l'ingresso kDFU da iOS: lo fanno
solo `install`/`launch`. Per questo il passo 2 è manuale. Per tornare a iOS:
riavvio forzato (power + home) o `reboot` da Linux.

## Sicurezza: cosa questo repo NON contiene

- nessun backup iOS, blob SHSH, ECID, UDID, numero di serie o IMEI;
- nessun firmware Apple (si estrae sull'host dalle recipe di Orchard);
- nessun binario, chiave SSH, token o password.

Il `.gitignore` è una whitelist: tutto è escluso salvo i file elencati.

## Struttura

- `PROJECT_STATUS.md`: stato sintetico; `CLAUDE_HANDOFF.md`: diario
  cronologico condiviso tra assistenti AI (Claude, Codex) e Luke.
- `docs/`: studio della boot chain, revisioni indipendenti, guida al contributo
  upstream ([`docs/CONTRIBUIRE-A-ORCHARD.md`](docs/CONTRIBUIRE-A-ORCHARD.md)).
- `scripts/`: preservazione (backup, SHSH), fetch sorgenti, build initramfs e
  DTB di test.
- `experiments/`: log dei test su hardware.

## Crediti

OrchardLinux (kernel, m1n1, tools, recipe P107 di
[@infirms](https://github.com/infirms), issue #812), Project Cascadia (rzxvx),
kloader (winocm, xerub), iocaste (staturnz).
