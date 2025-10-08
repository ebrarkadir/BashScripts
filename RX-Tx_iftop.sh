#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Kullanım: $0 <interface> [süre_saniye]"
  exit 1
fi

iface=$1

if [ $# -ge 2 ]; then
  duration=$2
else
  duration=300
fi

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

rx_start=$(<"$iface_path/rx_bytes")
tx_start=$(<"$iface_path/tx_bytes")
rxpk_start=$(<"$iface_path/rx_packets")
txpk_start=$(<"$iface_path/tx_packets")

echo "Interface: $iface izleniyor..."
echo "$((duration / 60)) dakika bekleniyor..."

interval=5
peak_rx_rate=0
peak_tx_rate=0
rx_prev=$rx_start
tx_prev=$tx_start
start_time=$(date +%s)

while true; do
  sleep "$interval"
  now=$(date +%s)
  elapsed=$(( now - start_time ))
  [ "$elapsed" -ge "$duration" ] && break

  rx_now=$(<"$iface_path/rx_bytes")
  tx_now=$(<"$iface_path/tx_bytes")

  rx_diff=$(( rx_now - rx_prev ))
  tx_diff=$(( tx_now - tx_prev ))

  rx_rate=$(awk -v x="$rx_diff" -v i="$interval" 'BEGIN { printf "%.2f", x / i / 1024 }')
  tx_rate=$(awk -v x="$tx_diff" -v i="$interval" 'BEGIN { printf "%.2f", x / i / 1024 }')

  if (( $(awk "BEGIN {print ($rx_rate > $peak_rx_rate)}") )); then
    peak_rx_rate=$rx_rate
  fi
  if (( $(awk "BEGIN {print ($tx_rate > $peak_tx_rate)}") )); then
    peak_tx_rate=$tx_rate
  fi

  rx_prev=$rx_now
  tx_prev=$tx_now
done

rx_end=$(<"$iface_path/rx_bytes")
tx_end=$(<"$iface_path/tx_bytes")
rxpk_end=$(<"$iface_path/rx_packets")
txpk_end=$(<"$iface_path/tx_packets")

rx_diff=$((rx_end - rx_start))
tx_diff=$((tx_end - tx_start))
rxpk_diff=$((rxpk_end - rxpk_start))
txpk_diff=$((txpk_end - txpk_start))

rx_hr=$(humanize_bytes "$rx_diff")
tx_hr=$(humanize_bytes "$tx_diff")

echo "--------------------------------------------"
echo "$((duration / 60)) dakika boyunca interface: $iface"
echo "Toplam RX: $rx_diff bytes ($rx_hr), $rxpk_diff packets"
echo "Toplam TX: $tx_diff bytes ($tx_hr), $txpk_diff packets"
echo "Peak RX: ${peak_rx_rate} KB/s"
echo "Peak TX: ${peak_tx_rate} KB/s"
echo "--------------------------------------------"
