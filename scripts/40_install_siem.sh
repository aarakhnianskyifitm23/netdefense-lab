#!/bin/sh
# Виконати на monitor-ids (потребує NAT nic1 увімкненим для завантаження пакетів).
# Легка SIEM-інтеграція: Elasticsearch + Kibana (single-node) + Filebeat з модулем
# suricata — замість повного Logstash-пайплайна (достатньо для лабораторного обсягу
# даних, ELK Stack "або подібний сервіс" за текстом завдання).
set -eu

sudo apt update
sudo apt install -y apt-transport-https gnupg curl

curl -fsSL https://artifacts.elastic.co/GPG-KEY-elasticsearch | sudo gpg --dearmor -o /usr/share/keyrings/elastic.gpg
echo "deb [signed-by=/usr/share/keyrings/elastic.gpg] https://artifacts.elastic.co/packages/8.x/apt stable main" | \
  sudo tee /etc/apt/sources.list.d/elastic-8.x.list
sudo apt update
sudo apt install -y elasticsearch kibana filebeat

# Обмежена heap-пам'ять для лабораторного обсягу даних (загалом у VM 4096МБ)
echo '-Xms512m' | sudo tee -a /etc/elasticsearch/jvm.options.d/lab-heap.options
echo '-Xmx512m' | sudo tee -a /etc/elasticsearch/jvm.options.d/lab-heap.options
sudo sed -i 's/#xpack.security.enabled: true/xpack.security.enabled: false/' /etc/elasticsearch/elasticsearch.yml || true
sudo sed -i 's/^discovery.type.*/discovery.type: single-node/' /etc/elasticsearch/elasticsearch.yml || \
  echo 'discovery.type: single-node' | sudo tee -a /etc/elasticsearch/elasticsearch.yml

sudo systemctl enable --now elasticsearch
sleep 10
sudo systemctl enable --now kibana

sudo filebeat modules enable suricata
sudo sed -i 's#var.paths:.*#var.paths: ["/var/log/suricata/eve.json"]#' \
  /etc/filebeat/modules.d/suricata.yml.disabled 2>/dev/null || true
sudo filebeat setup -e || true
sudo systemctl enable --now filebeat

echo "Elasticsearch: http://10.70.1.1:9200 (доступ лише з внутрішньої мережі)"
echo "Kibana: http://<IP monitor-ids на тому інтерфейсі, з якого відкриваєш>:5601"
echo "Далі: у Kibana створити Data View 'filebeat-*' і дашборд — дивись siem/kibana_dashboard_notes.md"
