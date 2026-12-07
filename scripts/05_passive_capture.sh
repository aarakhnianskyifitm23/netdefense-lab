#!/bin/sh
# Виконати на monitor-ids. Пасивний збір трафіку обох внутрішніх інтерфейсів у окремі
# pcap-файли з ротацією, плюс приклади фільтрів для подальшого аналізу у Wireshark.
set -eu
IF_ATK="${1:?Інтерфейс atk-net, напр. enp0s8}"
IF_TGT="${2:?Інтерфейс tgt-net, напр. enp0s9}"
OUT=/var/log/pcap
sudo mkdir -p "$OUT"

echo "Запуск tcpdump на $IF_ATK і $IF_TGT, файли у $OUT (Ctrl+C для зупинки одного з них)"
echo "Приклади фільтрів для аналізу зібраних pcap у Wireshark/tshark:"
echo "  tcp.port == 22            # лише SSH-трафік"
echo "  tcp.flags.syn==1 && tcp.flags.ack==0   # лише SYN-пакети (сканування/SYN-flood)"
echo "  http                      # лише HTTP"
echo "  ip.addr == 10.70.1.10     # лише трафік атакуючого вузла"

# Запускаємо обидва захоплення у фоні з ротацією по 50МБ, зберігаємо до 10 файлів
sudo tcpdump -i "$IF_ATK" -w "$OUT/atk-net-%Y%m%d-%H%M%S.pcap" -G 300 -W 10 -Z root &
sudo tcpdump -i "$IF_TGT" -w "$OUT/tgt-net-%Y%m%d-%H%M%S.pcap" -G 300 -W 10 -Z root &
wait
