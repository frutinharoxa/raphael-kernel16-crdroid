# raphael-kernel16-crdroid

Kernel personalizado para o **Redmi K20 Pro / Mi 9T Pro (raphael)** rodando
**crDroid 16 (Android 16)**.

**Não testado em aparelho.** Foi para este kernel que o teste do `apt` dentro
do chroot do Kali travava — ainda não se confirmou se a causa era o Android 16
em si ou outra coisa (ver `patches/README.md` no repositório
`raphael-kernel14-crdroid` para o contexto completo da investigação).

## Base

- Repositório: [`crdroidandroid/android_kernel_xiaomi_sm8150`](https://github.com/crdroidandroid/android_kernel_xiaomi_sm8150)
- Branch: `16.0-raphael`
- Commit base: `8a36a9539` (30/08/2026)
- Versão: Linux 4.14.357-openela

## O que foi adicionado em cima do kernel oficial

1. **Driver `rt2800usb`** (adaptador Ralink/Alfa AWUS036NH) + firmware
   `rt2870.bin` embutido via `CONFIG_EXTRA_FIRMWARE`.
2. KernelSU-Next + SUSFS já vinham no código-base do crDroid, mantidos como
   estavam.

Bluetooth interno completo e o patch de injeção de frames do Loukious
**não foram aplicados aqui** (só no `raphael-kernel14-crdroid`, que é o que
está em uso). Testei a aplicação do patch de injeção contra esta base e ele
entra 100% limpo, sem nenhum conflito — ver nota em
`raphael-kernel14-crdroid/patches/README.md`.

## Estrutura

```
configs/    fragmento de config usado e o .config final completo
build.sh    script que reproduz o processo do zero
```

## Como flashar

Mesmo processo do outro repositório: backup do `boot.img` original, depois
`adb sideload` do zip gerado. Reverter com `fastboot flash boot
boot-original.img`.
