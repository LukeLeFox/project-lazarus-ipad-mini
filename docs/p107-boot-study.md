# Studio boot chain P107 (iPad2,7) – Claude, 2026-12-15

Fonti: `sources/orchard` @ b6d3377, `sources/orchard-tools` @ ae22a37,
OrchardLinux/orchard#812 (letta via GitHub API), README di iocaste.
Nessun comando eseguito sull'iPad oltre alle letture ideviceinfo.

## Dispositivo confermato

iPad2,7 / P107AP / iOS 9.3.6 (13G37), A5 S5L8942X, CPID 0x8942, BDID 0x0E.
Jailbreak iocaste (untether per 9.3.5/9.3.6, solo 32 bit).

## Cosa dice Orchard sul P107

- `devices/p107/device.toml`: status `supported`, metodo `ibss-m1n1`,
  entry `pico-checkm8` o `kdfu`, DTB `s5l8942x-p107` (albero P105 con
  compatible/model cambiati, linux#436).
- `devices/p107/boot.json`: iBSS, iBEC e DeviceTree dall'IPSW **8.4.1 12H321**
  di iPad2,7, con chiavi pubbliche verificate. SHA-256 dell'IPSW fissato.
- Issue #812 (infirms, 13/12/2026): `minimal-boot` avviato in RAM, kernel log
  a schermo e shell via USB serial. **L'issue non dice quale entry (Pico o
  kDFU) né quale iOS avesse il device.** Su WSL il boot ha superato
  l'hand-off solo dopo aver scollegato e ricollegato il cavo USB.
- Installazione su flash: non disponibile per ora (writer SFTL e Omarchy A
  32 bit). Per il P107 si parla quindi solo di **boot in RAM**.

## Catena di avvio (metodo ibss-m1n1)

```
entry: Pico con checkm8  |  kDFU da iOS jailbroken (kloader)
  -> iBSS patchato -> iBEC patchato -> DeviceTree Apple (decifrato)
  -> m1n1 32 bit (bootx) -> zImage + DTB + initramfs in RAM
```

- Questa catena m1n1 ha avviato Linux solo su un iPhone 5 (A6, 8.4.1, kDFU).
  **Sulle schede A5 la rotta m1n1 non risulta ancora provata**, nonostante lo
  status "supported" del P107. La rotta di riserva `--autogo` (loader di
  Cascadia) è quella nota per avviare le A5; la doc consiglia di provarle
  entrambe per isolare i guasti.
- Da kDFU l'iBEC accetta solo un DeviceTree decifrato: la chiave c'è in
  boot.json, quindi non serve `--keys`.

## Entry kDFU per il nostro device (la via senza hardware extra)

Come lo fa orchard-tools (`docs/install.md`, `orchard run`):
1. SSH come root sulla porta 22 via usbmuxd (serve OpenSSH sul device e una
   chiave o la password di root).
2. Copia kloader e `ibss.raw` patchato in `/tmp` sul device.
3. kloader programma dei risvegli RTC, carica l'iBSS in RAM tramite
   `task_for_pid(0)` e manda il sistema in sleep. Al risveglio parte l'iBSS:
   il device appare in kDFU dopo 12-100 s.

Note di sicurezza:
- kloader carica l'iBSS **solo in RAM**. Però, come nota Codex, orchard-tools
  prima cancella/ricrea `/tmp/orchard-kdfu` su iOS e ci copia kloader, ibss e
  un log (pochi file nel filesystem di iOS), e programma risvegli RTC.
  Nessuna scrittura su partizioni o bootloader. Un riavvio
  normale riporta a iOS 9.3.6 + iocaste. Il kDFU va rifatto a ogni boot.
- `orchard run` è un boot in RAM. Comandi da **non** usare senza decisione
  esplicita: `orchard install`, `--split` e `--ios-resize` (ridimensionano
  Data di iOS), tutto quanto è in `docs/remove-ios.md`.

Rischi e incognite:
1. **tfp0 con iocaste.** kloader usa `task_for_pid(mach_task_self(), 0)`.
   Il README di iocaste non dice se il jailbreak abilita tfp0 per pid 0 o se
   espone la porta kernel solo via `host_get_special_port(4)`. Se manca,
   kloader esce con "task_for_pid failed." senza danni. Va verificato.
2. **OpenSSH/root sul device**: da verificare (Cydia). Password di root:
   la inserisce Luke, non Claude.
3. **Mix di versioni**: iBSS 8.4.1 caricato da iOS 9.3.6 via kloader.
   Su kDFU è normale (iBSS non firmato), ma per il P107 non è documentato.
4. **Host**: `orchard` non è installato, cargo/rustc assenti, niente sudo
   non interattivo (servono regole udev: `orchard setup usb`). Il binario si
   ottiene dalla release GitHub (`install.sh`) o compilando con Rust 1.98.
   Scaricare ed eseguire richiede l'ok di Luke.

## SHSH salvati (preservation/shsh, non condividere)

APTicket + blob LLB/iBSS, ottenuti con `scripts/save-shsh.py` dal server TSS
Apple (l'ECID viene inviato solo ad Apple):
- 9.3.6 13G37 (IPSW)
- 9.3.5 13G36 (IPSW, ancora firmato al 15/12/2026)
- 8.4.1 12H321 (OTA, ancora firmato): stessa build di boot.json di Orchard.
  Rende possibile un ritorno a 8.4.1 senza blob vecchi (non pianificato).

## Proposta di sequenza M1 (tutto richiede l'ok di Luke)

1. Installare `orchard` sull'host (release ufficiale) e `orchard doctor`.
2. Verifica non distruttiva sul device: SSH raggiungibile, `id`, presenza
   tfp0 (metodo da concordare: kloader tenta subito tfp0 e poi agisce).
3. `orchard run --bare` (solo m1n1, in RAM): prova di hand-off e display.
4. Se fallisce: `orchard run --autogo` per separare iBEC da m1n1.
5. `orchard run` con minimal-boot: shell via USB serial.
6. Solo dopo, con build nostra di kernel/initramfs (`--kernel/--dtb/--initramfs`).

## Aggiornamento: NAND e fallback (Claude, 2026-12-15)

- Device da 16 GB. Il disco SFTL nasce read-only (geometria senza writer).
  Il driver H2FMI su A5 però non è read-only come policy.
- Per il primo test usare `build/p107-kernel/p107-nonand.dtb`: controller
  NAND disattivato nel DTB, nessun driver fa probe della flash.
- Per P107 non c'è fallback autogo pronto: gli offset dell'hook sono solo
  per l'iBEC P105.
