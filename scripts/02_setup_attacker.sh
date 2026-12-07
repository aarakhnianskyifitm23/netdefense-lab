#!/usr/bin/env bash
# Виконати на VM "lab" (Ubuntu, вже має nmap+Metasploit з ЛР11).
# Додає третій інтерфейс (atk-net) і необхідні утиліти для генерації трафіку атак.
set -euo pipefail

IFACE="${1:?Вкажи назву третього інтерфейсу (дивись: ip -br link)}"
sudo ip addr add 10.70.1.10/24 dev "$IFACE"
sudo ip link set "$IFACE" up
sudo ip route add 10.70.2.0/24 via 10.70.1.1 dev "$IFACE" || true

sudo apt update
sudo apt install -y hping3 hydra apache2-utils curl

echo "Attacker готовий: IP 10.70.1.10/24 на $IFACE, маршрут до 10.70.2.0/24 через 10.70.1.1"
ip -4 addr show "$IFACE"
nmap --version | head -1
hping3 --version 2>&1 | head -1
hydra -h >/dev/null 2>&1 && echo "hydra OK"
