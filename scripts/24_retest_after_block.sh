#!/usr/bin/env bash
# Виконати на attacker ПІСЛЯ 11_enable_ips_nfqueue.sh і одного прогону 22_attack_ssh_bruteforce.sh
# (яке мало перевищити поріг і викликати блокування). Перевіряє, чи IP і далі блокується.
set -euo pipefail
TARGET=10.70.2.20

echo "=== Спроба SSH-з'єднання одразу після очікуваного блокування ==="
date
time timeout 5 ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no webadmin@"$TARGET" exit 2>&1 || echo "З'єднання НЕ встановлено (очікувано, якщо IP заблоковано)"

echo "=== Повторна спроба hydra (кілька паролів) для перевірки стабільності блокування ==="
hydra -l webadmin -P wordlist.txt -t 2 -f "ssh://$TARGET" -o ssh_retest_result.txt || true
cat ssh_retest_result.txt
