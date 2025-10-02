#!/bin/bash

DURATION=60
INTERVAL=1

echo "CPU kullanımları izleniyor ($DURATION saniye boyunca)..."

NUM_CORES=$(grep -c ^processor /proc/cpuinfo)

declare -A SUMS
SUMS[all]=0
for ((i=0; i<NUM_CORES; i++)); do
  SUMS[$i]=0
done

for ((t=0; t<DURATION; t+=INTERVAL)); do
  declare -A start_idle start_total
  while read -r cpu user nice system idle iowait irq softirq steal guest gnice; do
    [[ $cpu =~ ^cpu[0-9]*$ ]] || continue
    core=${cpu#cpu}
    [[ $cpu == "cpu" ]] && core="all"
    start_idle[$core]=$idle
    start_total[$core]=$((user+nice+system+idle+iowait+irq+softirq+steal))
  done < /proc/stat

  sleep $INTERVAL

  while read -r cpu user nice system idle iowait irq softirq steal guest gnice; do
    [[ $cpu =~ ^cpu[0-9]*$ ]] || continue
    core=${cpu#cpu}
    [[ $cpu == "cpu" ]] && core="all"
    end_idle=$idle
    end_total=$((user+nice+system+idle+iowait+irq+softirq+steal))
    diff_idle=$((end_idle - start_idle[$core]))
    diff_total=$((end_total - start_total[$core]))
    usage=$((100 * (diff_total - diff_idle) / diff_total))
    SUMS[$core]=$((SUMS[$core] + usage))
  done < /proc/stat
done

echo "----- 5 Dakikanın Ortalama CPU Kullanımı -----"
echo "Toplam CPU: %$((SUMS[all] / DURATION))"
for ((i=0; i<NUM_CORES; i++)); do
  avg=$((SUMS[$i] / DURATION))
  echo "Core $i: %$avg"
done
