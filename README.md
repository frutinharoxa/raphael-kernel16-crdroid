# raphael-kernel16-crdroid

Kernel personalizado para o **Redmi K20 Pro / Mi 9T Pro (raphael)** rodando
**crDroid 16 (Android 16)**, com codinome **KERNEL16** (aparece em
Configurações > Sobre o telefone > Versão do kernel:
`4.14.357-openela-KERNEL16-...`).

Testado em instalação limpa do crDroid 16 (o kernel14, com o mesmo conjunto
de funções, já estava confirmado estável e operacional no aparelho; este
kernel16 herda tudo que foi validado lá). **Suporte aos adaptadores OTG
novos (ATH9K_HTC, RTL8812AU/88XXAU, RTL88X2BU) ainda não testado em
hardware real — só compilação confirmada.**

## Base

- Repositório: [`crdroidandroid/android_kernel_xiaomi_sm8150`](https://github.com/crdroidandroid/android_kernel_xiaomi_sm8150)
- Branch: `16.0-raphael`
- Commit base: `8a36a9539` (30/08/2026)
- Versão: Linux 4.14.357-openela

## O que foi adicionado em cima do kernel oficial

### Herdado do kernel14 (confirmado funcionando em dispositivo real)

1. **`rt2800usb`** (adaptador Ralink/Alfa AWUS036NH) + firmware `rt2870.bin`
   embutido via `CONFIG_EXTRA_FIRMWARE`.
2. **Bluetooth interno completo** (RFCOMM, BNEP, HIDP, VHCI, HCIUART H4,
   HCIBTUSB) — permite expor `hci0` via `bluebinder`/VHCI para as
   ferramentas BlueZ do NetHunter (BT Arsenal).
3. **Patch de injeção de frames do Loukious** (`patches/07_packet_injection.patch`
   + `patches/15_wlan_injection_headers.patch`) no driver QCACLD-3.0 (WiFi
   interno), habilitando modo monitor/injeção via `con_mode` sem precisar
   recompilar o firmware. O patch 15 (symlinks na pasta `inc/` "achatada")
   só existe porque o crDroid 16/17 usa um layout de include diferente do
   14 — no kernel14 o patch 07 sozinho já era suficiente.

### Novo neste kernel (suporte adicional a adaptadores OTG)

4. **ATH9K_HTC** (Atheros AR9271/AR7010, ex.: AWUS036NHA e clones) — firmware
   `htc_9271.fw`/`htc_7010.fw` embutido no kernel via `CONFIG_EXTRA_FIRMWARE`.
   Compilado como **módulo** (`ath9k_htc.ko` + dependências), não embutido:
   embutido colidia (símbolos duplicados `htc_start`/`htc_stop`/
   `htc_connect_service`) com o HTC interno do WiFi Qualcomm (QCACLD), que
   usa os mesmos nomes de função para um protocolo completamente diferente.
5. **RTL8188EU** (Realtek, ex.: TP-Link TL-WN725N) — embutido no kernel
   (`CONFIG_R8188EU=y`), removendo a restrição `depends on m` do Kconfig
   original de staging (ver `patches/rtl8188eu-allow-builtin.patch`).
6. **RTL8812AU / RTL8821AU / RTL88XXAU** (ex.: Alfa AWUS036ACH) — driver
   externo (`aircrack-ng/rtl8812au`), módulo `88XXau.ko`.
7. **RTL88X2BU** (chip "BU": RTL8812BU/RTL8822BU, ex.: Alfa AWUS036ACM) —
   driver externo (`morrownr/88x2bu-20210702`), módulo `88x2bu.ko`.

> **Nota sobre RTL8812AU vs RTL88XXAU:** são o mesmo chip/família
> (8812au/8821au) em forks diferentes do mesmo projeto. Em vez de integrar
> dois drivers que disputariam o mesmo hardware (risco de colisão igual ao
> do ATH9K_HTC), só o `aircrack-ng/rtl8812au` foi integrado — ele já cobre
> os dois nomes.

Os módulos (4, 6, 7) não entram no `Image.gz` nem são carregados
automaticamente no boot: ficam em `modules/`, junto com o script
`modules/load-otg-wifi.sh` para carregar sob demanda quando o adaptador for
conectado.

## Estrutura

```
configs/    fragmentos de config usados (inject16.config = atual)
patches/    patches aplicados sobre o kernel-base, com notas
modules/    módulos OTG compilados (.ko) + script de carregamento
builds/     zip flashável via AnyKernel3 (adb sideload)
build.sh    script que reproduz o processo do zero
```

## Como flashar

Backup do `boot.img` original primeiro. Depois `adb sideload` do zip em
`builds/`. Reverter com `fastboot flash boot boot-original.img`.

## Como usar os adaptadores OTG novos

1. Copie a pasta `modules/` para o celular (ou baixe o
   `KERNEL16-raphael-modules-OTG.zip` da release).
2. Conecte o adaptador.
3. Como root: `./load-otg-wifi.sh ath9k_htc` (ou `88xxau`, `88x2bu`, `all`).
4. Confirme com `iw dev` / `ip link` que a interface apareceu.
