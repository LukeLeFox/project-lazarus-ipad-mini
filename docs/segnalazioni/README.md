# Contributo a Orchard / Contribution to Orchard (bozza / draft)

Un solo contributo: il **report dei test sul P107**, da aprire come issue su
OrchardLinux/orchard. **Aperto il 16/12/2026: [orchard#922](https://github.com/OrchardLinux/orchard/issues/922)**
(con l'ok di Luke, dal suo account).
One contribution only: the **P107 test report**, opened as orchard#922.

- [01-orchard-p107-hardware-report.md](01-orchard-p107-hardware-report.md):
  Linux in RAM, Omarchy A dal file disco, e in fondo le note emerse dai
  test (Wi-Fi dopo la sospensione, lock del kernel, messaggio del CLI,
  documentazione A5).

Verifica duplicati del 16/12/2026 (gh search su OrchardLinux/*): nessun
report P107 dopo #812; #902 tiene il P107 `untested`; il lock del kernel è
ancora 07247fc; il messaggio "iPadOS ." era già comparso in #769 (P105).

Scartate (16/12/2026, decisione di Luke): le segnalazioni separate su
`brcmfmac-wcc` (era un limite del nostro initramfs) e `sup_wpa` (con il
sistema completo il Wi-Fi funziona). La patch resta in `patches/linux/`
solo come documentazione del nostro test. Le altre bozze separate (lock del
kernel, Wi-Fi dopo la sospensione, messaggio del CLI) sono diventate note
del report. Le versioni precedenti sono nella storia git.
