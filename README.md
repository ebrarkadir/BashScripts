# Linux System Monitoring Scripts

Bu repo, Linux sistemlerde CPU, RAM, disk ve ağ trafiğini izlemek için hazırlanmış beş adet bağımsız **Bash script** içerir.  
Tüm veriler doğrudan `/proc` ve `/sys` dizinlerinden okunur; ek bağımlılık (ör. bc, ifconfig, vmstat) gerektirmez.  
Amaç, **minimum bağımlılıkla sistem kaynaklarının net şekilde izlenmesini** sağlamaktır.

---

##  İçindekiler

| Script | Açıklama |
|---------|-----------|
| `cpu_monitor.sh` | CPU çekirdeklerinin ortalama kullanım oranını ölçer. |
| `memory_monitor.sh` | RAM kullanımını MB ve yüzde cinsinden gösterir. |
| `disk_monitor.sh` | Disk doluluk oranlarını MB/GB ve yüzde cinsinden hesaplar. |
| `rxtx_ifconfig.sh` | Tüm ağ arayüzlerinin RX/TX toplamlarını listeler. |
| `rxtx_iftop.sh` | Belirli bir arayüzde trafik ölçer ve Peak (KB/s) hızlarını gösterir. |

---

## Kullanım

### CPU İzleme
Sistem CPU’sunu ve tüm çekirdekleri 60 saniye boyunca ölçer.  
```bash
chmod +x cpu.sh
./cpu.sh
```

### Ram İzleme
RAM kullanımını, cache ve buffer dahil detaylı biçimde gösterir.
```bash
chmod +x memory.sh
./memory.sh
```
### Disk Kullanımı
Kök dizin (/) üzerinde dosya sistemi istatistiklerini gösterir.
MB, GB ve yüzde oranları aynı anda sunulur.
```bash
chmod +x disk.sh
./disk.sh
```
### Ağ Arayüzleri (Ifconfig Tarzı)
Tüm ağ arayüzlerini listeler ve RX/TX toplamlarını gösterir.
Loopback (lo) hariç tüm aktif arayüzler dahil edilir.
```bash
chmod +x Rx-Tx_İfconfig.sh
./Rx-Tx_İfconfig.sh
```

### Gerçek Zamanlı Ağ Trafiği (Iftop Tarzı)
Belirli bir ağ arayüzünü (eth0, wlp2s0 vb.) izleyerek toplam trafik ve en yüksek anlık hız (Peak) değerlerini raporlar.
```bash
chmod +x RX-Tx_iftop.sh
./RX-Tx_iftop.sh <interface> [süre_saniye]

```
