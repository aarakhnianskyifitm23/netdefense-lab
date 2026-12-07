#!/bin/sh
# Виконати на target-vm (Debian Live, вхід root/user за замовчуванням live-образу).
# Налаштовує IP, SSH-сервер і простий Apache HTTP-сервер з Basic Auth,
# з навмисно слабким тестовим паролем — ціль для brute-force атак.
set -eu

IFACE="$(ip -o link show | awk -F': ' '$2!="lo"{print $2; exit}')"
sudo ip addr add 10.70.2.20/24 dev "$IFACE"
sudo ip link set "$IFACE" up
sudo ip route add default via 10.70.2.1 || true

sudo apt update
sudo apt install -y openssh-server apache2 apache2-utils

sudo useradd -m -s /bin/bash webadmin || true
echo "webadmin:Summer2024" | sudo chpasswd
sudo systemctl enable --now ssh

sudo mkdir -p /var/www/html/admin
echo "<h1>Internal Admin Panel (test target)</h1>" | sudo tee /var/www/html/admin/index.html >/dev/null
sudo htpasswd -cb /etc/apache2/.htpasswd webadmin Summer2024
cat <<'EOF' | sudo tee /etc/apache2/conf-available/admin-auth.conf >/dev/null
<Directory "/var/www/html/admin">
    AuthType Basic
    AuthName "Restricted"
    AuthUserFile /etc/apache2/.htpasswd
    Require valid-user
</Directory>
EOF
sudo a2enconf admin-auth
sudo systemctl enable --now apache2
sudo systemctl restart apache2

echo "Target готовий: IP 10.70.2.20/24, SSH + HTTP(/admin, Basic Auth) з webadmin/Summer2024"
ip -4 addr show "$IFACE"
sudo systemctl status ssh --no-pager | head -5
sudo systemctl status apache2 --no-pager | head -5
