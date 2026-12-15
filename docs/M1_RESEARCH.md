# M1 — Studio del boot in RAM

## Evidenze disponibili

- [Cascadia Quickstart](https://github.com/rzxvx/Project-Cascadia/blob/main/devices/a5/docs/QUICKSTART.md) dichiara che i mini cellulari iPad2,6 e iPad2,7 non sono supportati. Il percorso documentato è per P105/iPad2,5, con iBEC iOS 8.4.1 e patch a offset specifici.
- [Orchard, piattaforme](https://github.com/OrchardLinux/orchard/blob/main/docs/platforms-and-builds.md) descrive iBSS/iBEC con m1n1 per ARM32 e la catena Cascadia come fallback. Verificare il supporto effettivo della scheda e dei firmware prima di scegliere una catena.
- [Cascadia A5](https://github.com/rzxvx/Project-Cascadia/blob/main/devices/a5/README.md) documenta initramfs, driver, firmware e limiti di storage. La documentazione è una fonte upstream, le sue prove non sono state ripetute su questo iPad.

## Analisi da svolgere sul checkout

1. Confermare iPad2,7, HardwareModel, iOS e build attraverso USB.
2. Identificare nelle descrizioni Orchard l'eventuale profilo P107 e il relativo stato di test.
3. Confrontare DTS P105 con ADT/firmware della scheda effettiva. Non copiare indirizzi o configurazioni di alimentazione senza riscontro.
4. Verificare disponibilità e licenza dei componenti del loader, dipendenze dal firmware e compatibilità della build iOS 9.
5. Preparare kernel e rootfs in sola modalità host. Per M1 preferire RAM e niente installazione NAND.
6. Registrare hash, commit, configurazione e comandi di build. Il primo avvio richiede autorizzazione esplicita di Luke.

## Esperimento offline disponibile

`scripts/build-armv7-initramfs.sh` compila un piccolo PID 1 ARM EABI e crea
un archivio initramfs newc compresso. È una prova della toolchain, priva di
kernel, Alpine, OpenRC e driver. Non è stato avviato su hardware.
