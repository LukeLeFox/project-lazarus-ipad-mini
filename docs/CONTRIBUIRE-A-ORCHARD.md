# Come portare questi risultati nel progetto madre (Orchard)

Orchard è diviso in più repository. Ogni contributo va in quello giusto, un
argomento per pull request (vedi `CONTRIBUTING.md` di Orchard):

| Repository | Cosa contiene | Cosa possiamo portarci noi |
|---|---|---|
| [OrchardLinux/orchard](https://github.com/OrchardLinux/orchard) | dati dei device (`devices/p107/`), recipe firmware, doc, test Python | report di test, stato delle feature, doc |
| [OrchardLinux/linux](https://github.com/OrchardLinux/linux) (branch `armv7`) | kernel e device tree | correzione `firmware-name` del touch P107 |
| [OrchardLinux/tools](https://github.com/OrchardLinux/tools) | CLI `orchard` (Rust) | richiesta: kDFU da iOS anche in `orchard run` |

## Regole importanti (da CONTRIBUTING.md di Orchard)

- Niente firmware Apple, dump del device tree, calibrazioni o credenziali nei
  file pubblici: solo recipe e codice.
- Una feature diventa `working` in `devices/<board>/device.toml` **solo dopo
  averla vista funzionare sul device**. Nella PR va scritto *come*: comando,
  immagine e cosa ha funzionato e cosa no.
- Test unitari, da lanciare prima di ogni PR su orchard:
  ```bash
  cd sources/orchard
  PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tests -v
  ```
  I test unitari non dimostrano che un device si avvii: per quello conta il
  report hardware.

## Contributi concreti da questo lavoro

### 1. Report: la rotta m1n1 funziona su A5 (P107), entrando da kDFU con iOS 9.3.6 + iocaste

La doc Orchard (`docs/platforms/apple-armv7.md`, `docs/bring-up/armv7-m1n1.md`)
dice ancora che "nessuna scheda A5 ha eseguito la rotta m1n1". Il nostro
`experiments/m1-ram-test/run2.log` lo smentisce. Cosa fare:
- aprire un'issue su OrchardLinux/orchard con: modello, iOS e jailbreak,
  commit di orchard (b6d3377), linux (13a607f), tools (0.4.19), comando
  esatto, estratto del log e del dmesg (senza identificativi);
- poi una PR che aggiorna la tabella "State per board today" e le due doc,
  aggiunge `luke` a `tested_by` in `devices/p107/device.toml` e, se richiesto,
  una riga in `CHANGELOG.md` sotto *Unreleased*.

### 2. Bug: il touch del P107 cerca `P105.mtprops`

`s5l8942x-p107.dts` include il DTS del P105 ed eredita
`firmware-name = "P105.mtprops"`, ma la recipe `devices/p107/firmware.json`
produce `lib/firmware/P107.mtprops`. **Confermato in run3**: il driver legge
`firmware-name` dal DT (`apple-z2.c:1732`, `request_firmware` a riga 1515), il
DTB P107 contiene `"P105.mtprops"`, e il touch è partito solo grazie a un
alias con lo stesso contenuto nel nostro initramfs. La correzione
va nel kernel: nel DTS del P107 si sovrascrive `firmware-name` con
`"P107.mtprops"` (PR su OrchardLinux/linux, branch `armv7`). In alternativa si
cambia la destinazione nella recipe (PR su orchard). Si sceglie con i
maintainer nell'issue.

### 3. Tools: `orchard run` non entra in kDFU da iOS

In 0.4.19 `kloader::enter` è chiamato solo dai flussi install/launch.
`run` richiede il device già in DFU/kDFU, ma `docs/run.md` lascia intendere
il contrario. Proposta: issue su OrchardLinux/tools con la procedura manuale
che abbiamo usato (vedi README), poi eventuale PR che aggiunge l'ingresso kDFU
a `run` per le schede con entry `kdfu`.

### 4. Nota: il lock del kernel non contiene ancora il DTB P107

`kernel/upstream-armv7.lock` punta a 07247fc, che precede linux#436. La CI
compila comunque la testa del branch, quindi è solo un'avvertenza per chi
compila in locale con `kernel/build p107` (fallisce con "Missing DTB").

## Come aggiungere un test alla build madre

Il modo più utile per un device è un **test di catalogo**: verifica che i dati
siano coerenti senza hardware. Esempio di idea per il bug 2, da mettere in
`tests/test_catalog.py` o in un file nuovo `tests/test_p107_firmware.py`
nello stile dei test esistenti (unittest, solo libreria standard):

> per ogni board con `firmware.json`, il nome richiesto da `firmware-name`
> nel DTS (letto dal kernel tree, se disponibile) deve comparire tra le
> `outputs[].destination` della sua recipe.

Flusso tipico:
```bash
gh repo fork OrchardLinux/orchard --clone
cd orchard && git switch -c p107-ram-boot-report
# ... modifiche ...
PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tests -v
git commit -s -m "p107: RAM boot via m1n1 from kDFU (iOS 9.3.6, iocaste)"
gh pr create --repo OrchardLinux/orchard
```
I maintainer spesso rielaborano la PR sul tuo branch; leggi il commento di
merge, che dice cosa è entrato e cosa resta aperto.

### 5. Wi-Fi: `brcmfmac` richiede il modulo vendor `brcmfmac-wcc`

Sul P107 (BCM4334/3 via HSIC) `brcmfmac` chiama
`brcmf_fwvid_request_module(wcc)`. Un initramfs che spegne il caricamento
automatico dei moduli (come `examples/minimal-boot`, che scrive `/bin/false` in
`/proc/sys/kernel/modprobe`) deve includere e caricare `brcmfmac-wcc.ko`,
altrimenti il probe fallisce con l'errore 256. Utile come nota nella doc del
P105/P107 o in `boot/initramfs` di Orchard.

### 6. Report feature P107 (run3)

Visti funzionare sul device, in RAM: display (simpledrm), GPU desktop di base
(SGX microkernel up, senza test di rendering), touch (controller ready e
evento di input, senza test di tocco), Wi-Fi (`wlan0` presente, firmware
6.25.65.182, senza scansione né associazione), USB serial. Per segnare
`working` in `device.toml` serve la prova d'uso: tocchi letti da
`/dev/input/event2`, scansione Wi-Fi con `iw`, rendering GPU.
