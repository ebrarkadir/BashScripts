#!/bin/bash
LC_NUMERIC=C

while read -r key value unit; do
  case $key in
    MemTotal:)      total=$value ;;
    MemFree:)       free=$value ;;
    Buffers:)       buffer=$value ;;
    Cached:)        cached=$value ;;
    SReclaimable:)  sreclaim=$value ;;
    Shmem:)         shared=$value ;;
  esac
done < /proc/meminfo

buff_cache=$(( buffer + cached + sreclaim - shared ))
used=$(( total - free - buff_cache ))

toMB()  { awk -v val="$1" 'BEGIN { printf "%.2f", val/1024 }'; }
toPct() { awk -v val="$1" -v tot="$total" 'BEGIN { printf "%.2f", val*100/tot }'; }

printf "total       : %s MB\n"   "$(toMB "$total")"
printf "used        : %s MB (%.2f%%)\n" "$(toMB "$used")" "$(toPct "$used")"
printf "free        : %s MB (%.2f%%)\n" "$(toMB "$free")" "$(toPct "$free")"
printf "buffer      : %s MB\n"   "$(toMB "$buffer")"
printf "cached      : %s MB\n"   "$(toMB "$cached")"
printf "sreclaim    : %s MB\n"   "$(toMB "$sreclaim")"
printf "shared      : %s MB\n"   "$(toMB "$shared")"
printf "buff/cache  : %s MB (%.2f%%)\n" "$(toMB "$buff_cache")" "$(toPct "$buff_cache")"
