#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Kullanım: $0 <interface>"
  exit 1
fi

iface=$1
iface_path="/sys/class/net/$iface/statistics"

if [ ! -d "$iface_path" ]; then
  echo "Hata: Interface '$iface' bulunamadı."
  exit 1
fi

humanize_bytes() {
  local bytes=$1
  local unit=("B" "KB" "MB" "GB" "TB")
  local i=0
  while [ "$bytes" -ge 1024 ] && [ $i -lt 4 ]; do
    bytes=$((bytes / 1024))
    i=$((i + 1))
  done
  echo "${bytes}${unit[$i]}"
}

# Başlangıç değerleri
rx_start=$(<"$iface_path/rx_bytes")
tx_start=$(<"$iface_path/tx_bytes")
rxpk_start=$(<"$iface_path/rx_packets")
txpk_start=$(<"$iface_path/tx_packets")

echo "Interface: $iface izleniyor..."
echo "5 dakika bekleniyor..."
sleep 60

# Bitiş değerleri
rx_end=$(<"$iface_path/rx_bytes")
tx_end=$(<"$iface_path/tx_bytes")
rxpk_end=$(<"$iface_path/rx_packets")
txpk_end=$(<"$iface_path/tx_packets")

# Farkları hesapla
rx_diff=$((rx_end - rx_start))
tx_diff=$((tx_end - tx_start))
rxpk_diff=$((rxpk_end - rxpk_start))
txpk_diff=$((txpk_end - txpk_start))

rx_hr=$(humanize_bytes "$rx_diff")
tx_hr=$(humanize_bytes "$tx_diff")

echo "--------------------------------------------"
echo "5 dakika boyunca interface: $iface"
echo "Toplam RX: $rx_diff bytes ($rx_hr), $rxpk_diff packets"
echo "Toplam TX: $tx_diff bytes ($tx_hr), $txpk_diff packets"
echo "--------------------------------------------"
