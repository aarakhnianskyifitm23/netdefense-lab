#!/usr/bin/env bash
# Виконати на attacker (VM "lab"). Сканування портів цілі через monitor-маршрутизатор.
set -euo pipefail
TARGET=10.70.2.20
echo "=== TCP SYN-скан (швидкий, для IDS/IPS-сигнатур сканування) ==="
sudo nmap -sS -T4 -p 1-1000 "$TARGET" -oN scan_syn.txt
echo "=== Повний скан сервісів і версій ==="
nmap -sV -sC -p 22,80 "$TARGET" -oN scan_services.txt
echo "Результати: scan_syn.txt, scan_services.txt"
