# Базовий дашборд Kibana — кроки для скріншотів

1. **Stack Management → Data Views** → створити Data View `filebeat-*`, поле часу
   `@timestamp`.
2. **Discover** → обрати Data View `filebeat-*`, перевірити, що видно події з
   `event.module: suricata` і типи `alert`/`flow`.
3. **Фільтри для швидкого пошуку** (зберегти як Saved Search):
   - `suricata.eve.alert.severity <= 2` — лише критичні/високопріоритетні алерти
   - `suricata.eve.alert.signature: *brute force*` — всі події по brute-force
   - `suricata.eve.alert.signature: *port scan*` — події сканування портів
   - `destination.ip: "10.70.2.20"` — весь трафік на ціль
4. **Dashboard → Create dashboard**, додати:
   - Панель "Alerts over time" (Lens, vertical bar, X = `@timestamp` per minute, Y = count, split by `suricata.eve.alert.signature`)
   - Панель "Top source IPs" (Lens, data table, split rows by `source.ip`, metric = count)
   - Збережений пошук "Критичні події" (severity ≤ 2) як таблицю внизу дашборда
5. Зберегти дашборд під назвою **"NetDefense Lab – IDS/IPS Overview"**.

Знімки екрана для звіту: Discover з відфільтрованими алертами, сам дашборд з
обома панелями та даними після прогону атак.
