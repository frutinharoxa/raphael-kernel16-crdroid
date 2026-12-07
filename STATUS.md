# Status

Atualizado em: 2026-12-07

## Build

- ✅ `Image.gz` compila limpo (base crDroid 16.0-raphael, commit `8a36a9539`).
- ✅ `make modules` compila limpo para `ath9k_htc` + deps, `88XXau`, `88x2bu`.
- ✅ Versão do kernel reporta `-KERNEL16` (visível em Configurações > Sobre
  o telefone).

## Testado em dispositivo real (herdado do kernel14, já validado lá)

- ✅ `rt2800usb` / AWUS036NH (reconectado, ainda não reconfirmado neste
  kernel16 especificamente — funcionava 100% no kernel14 com o cabo antigo
  que o usuário está trocando).
- ✅ Bluetooth interno completo via VHCI (`hci0` exposto, BT Arsenal/BlueZ
  funcionando).
- ✅ Injeção de pacotes (patch Loukious) com WiFi interno Qualcomm.
- ✅ Gadget HID USB (teclado/mouse/consumer control via DuckHunter) — ver
  `raphael-kernel14-crdroid` para os scripts de teste.

## Ainda não testado em hardware real (só build confirmado)

- ⬜ ATH9K_HTC (Atheros AR9271/AR7010)
- ⬜ RTL8188EU embutido (TP-Link TL-WN725N e similares)
- ⬜ RTL8812AU/RTL88XXAU (`88XXau.ko`)
- ⬜ RTL88X2BU (`88x2bu.ko`)

"Testes em breve" conforme combinado — assim que o usuário tiver os
adaptadores em mãos.

## Riscos conhecidos / decisões de design

- ATH9K_HTC teve que virar módulo (não embutido) por colisão de símbolo com
  o HTC interno do QCACLD — ver nota no README.
- RTL8812AU e RTL88XXAU não foram integrados como dois drivers separados
  (mesmo chip, risco de conflito) — só o fork `aircrack-ng/rtl8812au` foi
  usado, que cobre os dois.
- Nenhum dos 3 módulos novos carrega automaticamente no boot (não há
  infraestrutura de systemless/Magisk/KernelSU module configurada para
  isso ainda) — precisa rodar `modules/load-otg-wifi.sh` manualmente depois
  de conectar o adaptador.
