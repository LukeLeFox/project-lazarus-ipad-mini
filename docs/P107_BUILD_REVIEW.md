# Revisione build P107

## Esito host

- Log di compilazione con EXIT 0, zImage e DTB presenti.
- SHA-256 verificati e corrispondenti al resoconto di Claude.
- DTB contiene apple,p107ap e il modello iPad2,7.
- Il checkout Linux è pulito per i file tracciati, HEAD
  13a607fd8da877deb38a50ce2712673eefc7414f. Il DTS P107 è assente
  nel commit 07247fc del lock e presente in HEAD. La build usa HEAD,
  come dichiarato da Claude.
- Lo zImage ha il magic ARM atteso. Nel log compare un warning di
  dimensione dello stack in atags_to_fdt, senza errore di compilazione.

## Initramfs

- SHA256SUMS valido per archivio, BusyBox e pacchetto.
- Archivio newc leggibile. I byte di init e BusyBox coincidono con
  le rispettive sorgenti locali.
- Init passa il controllo sintattico bash. È uno script per BusyBox sh.
- Il config contiene built-in AEABI, VFP, ELF, script, devtmpfs, proc,
  sysfs, tmpfs, configfs, DWC2 peripheral e USB configfs ACM.
- Init monta filesystem virtuali e configura il gadget USB seriale.
  Non monta filesystem di storage e non carica moduli. Il kernel ha
  comunque driver MTD compilati: il solo esame di init non dimostra
  l'assenza di accessi alla NAND da parte dei driver.
- La shell root seriale è priva di autenticazione. Usare un host fidato.
- BusyBox ARM non è stato eseguito in emulazione e l'init non è stato
  avviato su hardware. La presenza dei simboli non garantisce che il
  controller USB si registri correttamente sul dispositivo.
- Lo script di build elimina la propria directory build/p107-initramfs
  prima di ricrearla e usa apt in un container. Versione e disponibilità
  dei pacchetti dipendono dai repository al momento della build.

## Interfaccia Orchard

Nel checkout orchard-tools ae22a37, crates/cli/src/commands/run.rs e
build.rs confermano che --kernel accetta un file zImage esistente,
--dtb un file DTB e --initramfs l'archivio. I tre flag sono coerenti
con la forma proposta da Claude. La selezione del dispositivo, il
loader e l'ingresso kDFU richiedono ancora verifica sull'host reale.

Il profilo P107 dichiara ibss-m1n1. La disponibilità del fallback
autogo per questo profilo va verificata prima di usarlo. L'ingresso
kDFU via SSH scrive su iOS e richiede autorizzazione esplicita di Luke.
Nessun comando di boot è stato eseguito durante la revisione.
