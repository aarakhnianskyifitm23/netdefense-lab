#!/usr/bin/env bash
# Виконати на ХОСТІ після завершення встановлення пакетів на monitor-ids і target-vm.
# Вимикає NAT-адаптери (nic1), залишаючи лише внутрішні мережі atk-net/tgt-net.
set -euo pipefail
STATE="${1:-off}"  # off = ізолювати, on = тимчасово повернути інтернет

VBoxManage controlvm "monitor-ids" setlinkstate1 "$STATE"
VBoxManage controlvm "target-vm" setlinkstate1 "$STATE"

echo "NAT-адаптери monitor-ids і target-vm переведено у стан: $STATE"
VBoxManage list runningvms
