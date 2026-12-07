#!/usr/bin/env bash
# Створює дві нові VM для лабораторної "Виявлення та запобігання мережевим атакам":
#   monitor-ids  — маршрутизатор + IDS/IPS (Suricata) + SIEM (ELK)
#   target-vm    — ціль із SSH/HTTP службами
# Існуюча VM "lab" (з ЛР11) використовується як attacker — дивись 02_setup_attacker.sh
#
# Використання: ./00_create_vms.sh /path/to/debian-live-standard.iso
set -euo pipefail
ISO="${1:?Вкажи шлях до debian-live-*-standard.iso}"
BASE="E:\\BEBESHKO\\NetDefenseVMs"

VBoxManage natnetwork list >/dev/null 2>&1 || true
VBoxManage internalnetwork 2>/dev/null || true

# monitor-ids: 3 NIC — NAT (встановлення), atk-net, tgt-net
VBoxManage createvm --name "monitor-ids" --ostype Debian_64 --register --basefolder "$BASE"
VBoxManage modifyvm "monitor-ids" --memory 4096 --cpus 2
VBoxManage modifyvm "monitor-ids" --nic1 nat
VBoxManage modifyvm "monitor-ids" --nic2 intnet --intnet2 "atk-net" --nicpromisc2 allow-all
VBoxManage modifyvm "monitor-ids" --nic3 intnet --intnet3 "tgt-net" --nicpromisc3 allow-all
VBoxManage storagectl "monitor-ids" --name IDE --add ide
VBoxManage storageattach "monitor-ids" --storagectl IDE --port 0 --device 0 --type dvddrive --medium "$ISO"

# target-vm: 2 NIC — NAT (встановлення), tgt-net
VBoxManage createvm --name "target-vm" --ostype Debian_64 --register --basefolder "$BASE"
VBoxManage modifyvm "target-vm" --memory 768 --cpus 1
VBoxManage modifyvm "target-vm" --nic1 nat
VBoxManage modifyvm "target-vm" --nic2 intnet --intnet2 "tgt-net"
VBoxManage storagectl "target-vm" --name IDE --add ide
VBoxManage storageattach "target-vm" --storagectl IDE --port 0 --device 0 --type dvddrive --medium "$ISO"

# attacker (VM "lab") отримує третій NIC на atk-net, не чіпаючи nic2 (pentestlab з ЛР11)
VBoxManage modifyvm "lab" --nic3 intnet --intnet3 "atk-net"

VBoxManage startvm "monitor-ids" --type gui
VBoxManage startvm "target-vm" --type gui

echo "Створено monitor-ids і target-vm; VM lab отримала третій NIC (atk-net)."
VBoxManage list vms
