#!/bin/bash

path="/"

eval $(stat -f --format="total=%b block_size=%S free=%f avail=%a" $path)

total_bytes=$(( total * block_size ))
free_bytes=$(( free * block_size ))
avail_bytes=$(( avail * block_size ))
used_bytes=$(( total_bytes - free_bytes ))
reserved_bytes=$(( free_bytes - avail_bytes ))
used_plus_reserved=$(( used_bytes + reserved_bytes ))


toGB()  { awk -v x="$1" 'BEGIN { printf "%.2f", x/1024/1024/1024 }'; }
toPct() { awk -v x="$1" -v t="$2" 'BEGIN { printf "%.2f", x*100/t }'; }

total_mb=$(( total_bytes / 1024 / 1024 ))
used_mb=$(( used_bytes / 1024 / 1024 ))
reserved_mb=$(( reserved_bytes / 1024 / 1024 ))
used_plus_reserved_mb=$(( used_plus_reserved / 1024 / 1024 ))
avail_mb=$(( avail_bytes / 1024 / 1024 ))


echo "total            : ${total_mb} MB ($(toGB "$total_bytes") GB) (100%)"
echo "used             : ${used_mb} MB ($(toGB "$used_bytes") GB) ($(toPct "$used_bytes" "$total_bytes")%)"
echo "reserved         : ${reserved_mb} MB ($(toGB "$reserved_bytes") GB) ($(toPct "$reserved_bytes" "$total_bytes")%)"
echo "used+reserved    : ${used_plus_reserved_mb} MB ($(toGB "$used_plus_reserved") GB) ($(toPct "$used_plus_reserved" "$total_bytes")%)"
echo "free             : ${avail_mb} MB ($(toGB "$avail_bytes") GB) ($(toPct "$avail_bytes" "$total_bytes")%)"
