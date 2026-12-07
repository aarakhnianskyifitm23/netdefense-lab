#!/bin/sh
# Виконати на monitor-ids після 03_setup_monitor.sh (поки NAT nic1 ще увімкнений,
# потрібен для suricata-update і apt).
set -eu
IF_ATK="${1:?Інтерфейс atk-net}"
IF_TGT="${2:?Інтерфейс tgt-net}"

sudo apt update
sudo apt install -y suricata jq

sudo suricata-update update-sources || true
sudo suricata-update enable-source et/open || true
sudo suricata-update || true

sudo cp /path/to/repo/rules/local.rules /etc/suricata/rules/local.rules 2>/dev/null \
  || echo "!!! Скопіюй rules/local.rules у /etc/suricata/rules/local.rules вручну"

# Увімкнути local.rules у списку правил
grep -q '^local.rules' /etc/suricata/suricata.yaml || \
  sudo sed -i '/rule-files:/a\  - local.rules' /etc/suricata/suricata.yaml

# af-packet IDS-режим на обох внутрішніх інтерфейсах
sudo tee /etc/suricata/af-packet-extra.yaml >/dev/null <<EOF
af-packet:
  - interface: $IF_ATK
    threads: 1
    defrag: yes
  - interface: $IF_TGT
    threads: 1
    defrag: yes
EOF

echo "Suricata встановлено. Запуск у IDS-режимі (сканування трафіку, без блокування):"
sudo suricata -c /etc/suricata/suricata.yaml --af-packet=$IF_ATK --af-packet=$IF_TGT -D
sleep 2
sudo systemctl status suricata --no-pager | head -10 || true
echo "Логи алертів: sudo tail -f /var/log/suricata/eve.json | jq ."
