#!/bin/sh
# Виконати на monitor-ids (Debian Live).
# Налаштовує IP на обох внутрішніх інтерфейсах і робить VM маршрутизатором
# між atk-net (10.70.1.0/24) і tgt-net (10.70.2.0/24).
set -eu

# Автовизначення двох внутрішніх інтерфейсів (не lo, не NAT-інтерфейс з інтернетом)
IFACES="$(ip -o link show | awk -F': ' '$2!="lo"{print $2}')"
set -- $IFACES
# Припускаємо порядок nic1(NAT) нехай буде перший у списку; обираємо 2-й і 3-й за появою
NAT_IF=$1; IF_ATK=$2; IF_TGT=$3
echo "NAT=$NAT_IF  atk-net=$IF_ATK  tgt-net=$IF_TGT (перевір і виправ вручну за потреби)"

sudo ip addr add 10.70.1.1/24 dev "$IF_ATK"
sudo ip link set "$IF_ATK" up
sudo ip addr add 10.70.2.1/24 dev "$IF_TGT"
sudo ip link set "$IF_TGT" up

sudo sysctl -w net.ipv4.ip_forward=1
echo 'net.ipv4.ip_forward=1' | sudo tee -a /etc/sysctl.conf >/dev/null

sudo apt update
sudo apt install -y iptables tcpdump

# Базові правила: дозволити форвардинг лише між atk-net і tgt-net, інше по потребі
sudo iptables -P FORWARD DROP
sudo iptables -A FORWARD -i "$IF_ATK" -o "$IF_TGT" -j ACCEPT
sudo iptables -A FORWARD -i "$IF_TGT" -o "$IF_ATK" -m state --state ESTABLISHED,RELATED -j ACCEPT

echo "Маршрутизація налаштована. Перевірка:"
ip -4 addr show "$IF_ATK"
ip -4 addr show "$IF_TGT"
sudo iptables -L FORWARD -v -n
