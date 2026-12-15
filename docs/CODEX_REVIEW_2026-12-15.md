# Revisione indipendente M0 e P107

## Verifiche svolte

- I checkout locali corrispondono agli SHA riportati da Claude e non hanno
  modifiche tracciate. Orchard risolve P107 in apple-armv7 / s5l8942x-p107.
- Il profilo dichiara iPad2,7, A1455, CPID 0x8942 e BDID 0x0e. Il lock
  kernel è 07247fca7dcc496c2d322554557e2ea4a98bd350.
- Gli hash SHA-256 dei sorgenti kloader e del plist coincidono con il
  README di Orchard. Il codice usa task_for_pid(mach_task_self(), 0, ...).
- M0 e SHSH risultano completati nel resoconto di Claude. Su richiesta
  della consegna non ho aperto o modificato preservation/. La verifica
  indipendente del contenuto dei backup e dei ticket resta da fare in host.

## Incognite

1. Il README di iocaste dichiara supporto iOS 9.3.5/6 a 32 bit. Non
   documenta la disponibilità di task_for_pid(0) per il processo kloader.
   Il possesso di una porta kernel speciale non prova da solo che questa
   chiamata riesca. Nessuna prova sul dispositivo è stata effettuata.
2. Il profilo usa iBSS/iBEC/DeviceTree P107 da 8.4.1. La compatibilità
   dell'entrata kDFU da iOS 9.3.6 con questo specifico dispositivo resta
   da dimostrare. Il profilo cita issue #812 per log video e seriale USB,
   senza specificare la modalità di ingresso o la versione iOS.
   Non sono riuscito ad aprire direttamente l'issue dalla sessione.
3. Il server SSH del dispositivo e l'autenticazione non sono verificati da
   questa sessione. Le sole query USB precedenti non li confermano.

## Scritture e autorizzazione

Il codice crates/runtime/src/kloader.rs rimuove e ricrea
/tmp/orchard-kdfu, vi copia kloader e ibss.bin, scrive un log, avvia kloader
e programma risvegli RTC. Anche un boot con root in RAM comporta quindi
scritture sul dispositivo durante l'ingresso da iOS. Non eseguire il
percorso senza autorizzazione esplicita di Luke per queste operazioni.
make_room può richiamare un helper di ridimensionamento quando configurato.
Non abilitare resize o installazione su flash.

Il flag --bare avvia m1n1 senza Linux. Il codice di run.rs usa --kernel
per una directory sorgente oppure un'immagine se il percorso non è una
directory, insieme a --dtb e --initramfs. Nessun comando run è stato eseguito.

## Build host

La sessione non risolve github.com e non può usare Podman a causa dei
permessi su /run/user/1000. Il kernel upstream non è presente nel workspace.
Non è stata prodotta una build kernel P107. Il piccolo initramfs ARMv7
precedente resta solo una prova della toolchain.

Il checkout Orchard prescrive orchard build per le proprie build.
Per il profilo bloccato dal lock serviranno sorgenti OrchardLinux/linux e
l'ambiente di build previsto dal progetto. Preparare la build su host
con rete e Podman funzionanti, senza avviare alcun comando run/install.
