#!/bin/sh
# Виконати на monitor-ids. Переводить Suricata з пасивного IDS у inline IPS-режим
# (NFQUEUE) для forward-трафіку atk-net -> tgt-net, з блокуванням SSH brute force
# (щонайменше один тип атаки, як вимагає завдання).
set -eu
IF_ATK="${1:?Інтерфейс atk-net}"

sudo systemctl stop suricata 2>/dev/null || sudo pkill suricata || true
sleep 1

sudo apt install -y iptables

# Увесь форвардинг з atk-net у чергу NFQUEUE 0 — Suricata вирішує accept/drop
sudo iptables -I FORWARD -i "$IF_ATK" -j NFQUEUE --queue-num 0

# Замінюємо alert-правило 1000002 (SSH brute force) на drop-версію (detection_filter)
# з окремого файлу rules/local_ips.rules — дія спрацьовує лише після перевищення
# порогу спроб, а не на кожен SYN-пакет.
sudo cp /etc/suricata/rules/local.rules /etc/suricata/rules/local.rules.idsbackup
sudo grep -v 'sid:1000002' /etc/suricata/rules/local.rules.idsbackup | sudo tee /etc/suricata/rules/local.rules >/dev/null
cat /path/to/repo/rules/local_ips.rules | sudo tee -a /etc/suricata/rules/local.rules >/dev/null \
  || echo "!!! Додай вміст rules/local_ips.rules у /etc/suricata/rules/local.rules вручну"

sudo suricata -c /etc/suricata/suricata.yaml -q 0 -D
sleep 2
sudo systemctl status suricata --no-pager | head -10 || ps aux | grep suricata

echo "IPS активний: drop-правило sid:1000002 (SSH brute force) через NFQUEUE на $IF_ATK."
echo "Повернути чистий IDS-режим: sudo cp /etc/suricata/rules/local.rules.idsbackup /etc/suricata/rules/local.rules && sudo iptables -D FORWARD -i $IF_ATK -j NFQUEUE --queue-num 0 && перезапустити suricata без -q."
