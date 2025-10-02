#!/bin/bash

path="/"

eval $(stat -f --format="total=%b block_size=%S free=%f avail=%a" $path)

total_bytes=$(( total * block_size ))
free_bytes=$(( free * block_size ))
avail_bytes=$(( avail * block_size ))
used_bytes=$(( total_bytes - free_bytes ))
reserved_bytes=$(( free_bytes - avail_bytes ))
used_plus_reserved=$(( used_bytes + reserved_bytes ))

# MB ve GB hesaplamaları
total_mb=$(( total_bytes / 1024 / 1024 ))
total_gb=$(echo "scale=2; $total_bytes/1024/1024/1024" | bc)

used_mb=$(( used_bytes / 1024 / 1024 ))
used_gb=$(echo "scale=2; $used_bytes/1024/1024/1024" | bc)

reserved_mb=$(( reserved_bytes / 1024 / 1024 ))
reserved_gb=$(echo "scale=2; $reserved_bytes/1024/1024/1024" | bc)

used_plus_reserved_mb=$(( used_plus_reserved / 1024 / 1024 ))
used_plus_reserved_gb=$(echo "scale=2; $used_plus_reserved/1024/1024/1024" | bc)

avail_mb=$(( avail_bytes / 1024 / 1024 ))
avail_gb=$(echo "scale=2; $avail_bytes/1024/1024/1024" | bc)

# Yüzdeler
used_percent=$(echo "scale=2; $used_bytes*100/$total_bytes" | bc)
reserved_percent=$(echo "scale=2; $reserved_bytes*100/$total_bytes" | bc)
used_plus_reserved_percent=$(echo "scale=2; $used_plus_reserved*100/$total_bytes" | bc)
avail_percent=$(echo "scale=2; $avail_bytes*100/$total_bytes" | bc)

echo "total            : ${total_mb} MB (${total_gb} GB) (100%)"
echo "used             : ${used_mb} MB (${used_gb} GB) (${used_percent}%)"
echo "reserved         : ${reserved_mb} MB (${reserved_gb} GB) (${reserved_percent}%)"
echo "used+reserved    : ${used_plus_reserved_mb} MB (${used_plus_reserved_gb} GB) (${used_plus_reserved_percent}%)"
echo "free             : ${avail_mb} MB (${avail_gb} GB) (${avail_percent}%)"
