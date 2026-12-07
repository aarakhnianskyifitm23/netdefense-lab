# Лабораторна робота: Виявлення та запобігання мережевим атакам

Комплексне ізольоване середовище з трьох вузлів для виявлення, аналізу та блокування
типових мережевих атак: сканування портів, SYN-flood, перебір пароля SSH/HTTP.
Усі вузли — одноразові, самостійно створені VirtualBox VM без жодних реальних
сторонніх цілей.

## Архітектура мережі

```
                      10.70.1.0/24 (atk-net)             10.70.2.0/24 (tgt-net)
   ┌───────────────┐   intnet "atk-net"   ┌───────────────┐   intnet "tgt-net"   ┌───────────────┐
   │   attacker     │ ───────────────────▶│    monitor     │◀─────────────────── │    target      │
   │  (VM "lab")    │  10.70.1.10/24       │ (IDS/IPS/SIEM) │  10.70.2.1/24        │ 10.70.2.20/24  │
   │  GW 10.70.1.1  │                      │ nic2 10.70.1.1 │  nic3 10.70.2.1      │  GW 10.70.2.1  │
   └───────────────┘                      │ nic3 10.70.2.1 │                      └───────────────┘
                                           │ nic1 NAT (лише │
                                           │ для встановл.) │
                                           └───────────────┘
```

Весь трафік між `attacker` і `target` **обов'язково проходить через `monitor`**,
оскільки це єдиний шлях між двома внутрішніми мережами (маршрутизація через
`ip_forward=1` + `iptables` на monitor, дефолтний шлюз на кожному вузлі вказує на
monitor). Це і є "правило маршрутизації", що спрямовує трафік між вузлами, та
водночас точка, де працюють IDS (пасивне прослуховування обох інтерфейсів) та IPS
(inline-фільтрація через NFQUEUE).

| Вузол | VM | ОС | IP (atk-net) | IP (tgt-net) | Роль |
|---|---|---|---|---|---|
| attacker | lab (існуюча з ЛР11) | Ubuntu | 10.70.1.10/24 | – | генерація атак (nmap, hping3, hydra) |
| monitor | monitor-ids | Debian Live | 10.70.1.1/24 | 10.70.2.1/24 | маршрутизатор + IDS/IPS (Suricata) + SIEM (ELK) |
| target | target-vm | Debian Live | – | 10.70.2.20/24 | SSH + HTTP служби-цілі з тестовими обліковими даними |

Після завершення встановлення пакетів NAT-адаптери (nic1) на `monitor` і `target`
вимикаються (`03_isolate_network.sh`), залишаючи середовище повністю ізольованим від
хоста й Інтернету — весь обмін відбувається лише через внутрішні мережі `atk-net`/`tgt-net`.

## Структура репозиторію

- `scripts/00_create_vms.sh` — створення VM monitor-ids і target-vm, мережеві адаптери
- `scripts/01_setup_target.sh` — SSH+Apache на target, тестовий користувач/слабкий пароль
- `scripts/02_setup_attacker.sh` — встановлення nmap/hping3/hydra на існуючій VM "lab"
- `scripts/03_setup_monitor.sh` — IP-адреси, ip_forward, iptables NAT/forward правила на monitor
- `scripts/04_isolate_network.sh` — вимкнення NAT-адаптерів після встановлення
- `scripts/10_install_suricata.sh` — встановлення Suricata, suricata-update (ET-open), af-packet IDS-режим
- `scripts/11_enable_ips_nfqueue.sh` — переведення Suricata в inline IPS-режим через NFQUEUE
- `scripts/20_attack_portscan.sh`, `21_attack_synflood.sh`, `22_attack_ssh_bruteforce.sh`, `23_attack_http_bruteforce.sh` — скрипти атак з attacker
- `scripts/30_log_monitor.sh` — аналіз логів IDS/IPS у реальному часі (critical/high severity)
- `scripts/40_install_siem.sh` — Elasticsearch + Kibana + Filebeat (suricata module)
- `rules/local.rules` — власні сигнатури Suricata (SYN-flood поріг, HTTP brute force поріг)
- `siem/kibana_dashboard_notes.md` — кроки створення дашборда/фільтрів у Kibana

## Облікові дані (тестові, лабораторні, не справжні)

- target SSH: користувач `webadmin`, пароль `Summer2024` (навмисно слабкий, для brute-force тесту)
- target HTTP Basic Auth: той самий користувач/пароль на `/admin/`
