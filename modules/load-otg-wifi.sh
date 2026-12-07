#!/usr/bin/env bash
# Carrega os módulos de WiFi OTG do KERNEL16 (raphael).
#
# Esses adaptadores NÃO vêm embutidos no kernel (ao contrário do RT2800USB e
# do RTL8188EU, que já estão no Image.gz) porque:
#  - ATH9K_HTC colidia (símbolos duplicados) com o WiFi interno Qualcomm se
#    fosse embutido, então virou módulo.
#  - RTL8812AU/RTL88XXAU/RTL88X2BU são drivers de fora da árvore do kernel
#    (fora do projeto Loukious/crDroid), então só existem como módulo mesmo.
#
# Rode como root, com o adaptador OTG já conectado.
# Uso: ./load-otg-wifi.sh <chipset>
#   ath9k_htc   -> Atheros AR9271 / AR7010 (ex: AWUS036NHA e similares)
#   88xxau      -> Realtek RTL8812AU / RTL8821AU / RTL88XXAU (ex: Alfa AWUS036ACH)
#   88x2bu      -> Realtek RTL8812BU / RTL8822BU (chip "BU", ex: Alfa AWUS036ACM)
#   all         -> tenta carregar os três (o que não achar hardware, só fica
#                  carregado sem interface - não tem problema)
#
# Resultado: cria uma interface wlanX (ou wlx..., dependendo do driver).
# Para descarregar: ./load-otg-wifi.sh unload

set -e
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR"

if [ "$(id -u)" != "0" ]; then
  echo "Rode como root." >&2
  exit 1
fi

load_ath9k_htc() {
  echo ">>> Carregando ATH9K_HTC (Atheros AR9271/AR7010)..."
  insmod ./ath.ko 2>/dev/null || true
  insmod ./ath9k_hw.ko 2>/dev/null || true
  insmod ./ath9k_common.ko 2>/dev/null || true
  insmod ./ath9k_htc.ko
  echo "OK - aguarde alguns segundos pro firmware carregar e a interface aparecer (iw dev)."
}

load_88xxau() {
  echo ">>> Carregando 88XXau (RTL8812AU/RTL8821AU/RTL88XXAU)..."
  insmod ./88XXau.ko
  echo "OK - confira a interface com iw dev (geralmente wlanX)."
}

load_88x2bu() {
  echo ">>> Carregando 88x2bu (RTL8812BU/RTL8822BU)..."
  insmod ./88x2bu.ko
  echo "OK - confira a interface com iw dev (geralmente wlanX)."
}

unload_all() {
  echo ">>> Descarregando todos os módulos OTG..."
  rmmod 88x2bu 2>/dev/null || true
  rmmod 88XXau 2>/dev/null || true
  rmmod ath9k_htc 2>/dev/null || true
  rmmod ath9k_common 2>/dev/null || true
  rmmod ath9k_hw 2>/dev/null || true
  rmmod ath 2>/dev/null || true
  echo "Feito (módulos que não estavam carregados são ignorados)."
}

case "${1:-}" in
  ath9k_htc) load_ath9k_htc ;;
  88xxau) load_88xxau ;;
  88x2bu) load_88x2bu ;;
  all)
    load_ath9k_htc || true
    load_88xxau || true
    load_88x2bu || true
    ;;
  unload) unload_all ;;
  *)
    echo "Uso: $0 {ath9k_htc|88xxau|88x2bu|all|unload}"
    exit 1
    ;;
esac
