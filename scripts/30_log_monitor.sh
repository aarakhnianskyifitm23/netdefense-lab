#!/bin/sh
# Виконати на monitor-ids. Відбирає у реальному часі критичні/високопріоритетні
# алерти Suricata (priority 1-2) з eve.json і виводить їх у зручному форматі.
# Демонструє точку розширення для автоматичних сповіщень (webhook/email) —
# ALERT_WEBHOOK_URL нижче лишено як приклад конфігурації, за замовчуванням вимкнено.
set -eu

ALERT_WEBHOOK_URL="${ALERT_WEBHOOK_URL:-}"   # напр. https://hooks.slack.com/services/...
LOGFILE=/var/log/suricata/eve.json

echo "Моніторинг критичних подій (priority <= 2) з $LOGFILE. Ctrl+C для зупинки."

sudo tail -F "$LOGFILE" | jq -c 'select(.event_type=="alert" and .alert.severity<=2)' | \
while read -r line; do
  ts=$(echo "$line" | jq -r '.timestamp')
  sig=$(echo "$line" | jq -r '.alert.signature')
  sev=$(echo "$line" | jq -r '.alert.severity')
  src=$(echo "$line" | jq -r '.src_ip')
  dst=$(echo "$line" | jq -r '.dest_ip')
  echo "[КРИТИЧНО][sev=$sev] $ts  $src -> $dst :: $sig"

  # Приклад розширення — автоматичне сповіщення (вимкнено, якщо URL не задано)
  if [ -n "$ALERT_WEBHOOK_URL" ]; then
    curl -s -X POST -H 'Content-Type: application/json' \
      -d "{\"text\":\"[Suricata][sev=$sev] $sig ($src -> $dst)\"}" \
      "$ALERT_WEBHOOK_URL" >/dev/null || true
  fi
done
