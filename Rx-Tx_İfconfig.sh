#!/usr/bin/env bash
set -euo pipefail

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

printf "%-12s %12s %12s %12s %12s %12s %12s\n" "INTERFACE" "RX_PACKETS" "RX_BYTES" "RX_TOTAL" "TX_PACKETS" "TX_BYTES" "TX_TOTAL"
printf "%-12s %12s %12s %12s %12s %12s %12s\n" "---------" "----------" "--------" "--------" "----------" "--------" "--------"

total_rx_pkts=0
total_tx_pkts=0
total_rx_bytes=0
total_tx_bytes=0

for iface_path in /sys/class/net/*; do
  iface=$(basename "$iface_path")
  if [ "$iface" = "lo" ]; then
    continue
  fi

  rx_pk_file="$iface_path/statistics/rx_packets"
  rx_by_file="$iface_path/statistics/rx_bytes"
  tx_pk_file="$iface_path/statistics/tx_packets"
  tx_by_file="$iface_path/statistics/tx_bytes"

  if [ ! -r "$rx_pk_file" ] || [ ! -r "$rx_by_file" ] || [ ! -r "$tx_pk_file" ] || [ ! -r "$tx_by_file" ]; then
    continue
  fi

  rx_pk=$(cat "$rx_pk_file")
  rx_by=$(cat "$rx_by_file")
  tx_pk=$(cat "$tx_pk_file")
  tx_by=$(cat "$tx_by_file")

  rx_hr=$(humanize_bytes "$rx_by")
  tx_hr=$(humanize_bytes "$tx_by")

  printf "%-12s %12s %12s %12s %12s %12s %12s\n" \
    "$iface" "$rx_pk" "$rx_by" "$rx_hr" "$tx_pk" "$tx_by" "$tx_hr"

  total_rx_pkts=$((total_rx_pkts + rx_pk))
  total_tx_pkts=$((total_tx_pkts + tx_pk))
  total_rx_bytes=$((total_rx_bytes + rx_by))
  total_tx_bytes=$((total_tx_bytes + tx_by))
done

echo "------------------------------------------------------------------------------------------"
total_rx_hr=$(humanize_bytes "$total_rx_bytes")
total_tx_hr=$(humanize_bytes "$total_tx_bytes")
printf "%-12s %12s %12s %12s %12s %12s %12s\n" "TOTAL" "$total_rx_pkts" "$total_rx_bytes" "$total_rx_hr" "$total_tx_pkts" "$total_tx_bytes" "$total_tx_hr"
