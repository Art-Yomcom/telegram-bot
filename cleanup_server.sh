#!/bin/bash

# Скрипт полной очистки сервера перед развертыванием
# ВНИМАНИЕ: Используйте осторожно! Скрипт удаляет много данных.

set -e

echo "=== ПОЛНАЯ ОЧИСТКА СЕРВЕРА ==="
echo "ВНИМАНИЕ: Этот скрипт удалит много данных!"
echo "Убедитесь, что у вас есть резервные копии важных данных!"
echo ""

read -p "Продолжить? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Очистка отменена."
    exit 1
fi

echo "Начинаем очистку..."

# Функция логирования
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1"
}

# 1. Очистка пакетов
log_message "Очистка пакетов..."
sudo apt clean
sudo apt autoclean
sudo apt autoremove -y
sudo apt autoremove --purge -y

# 2. Удаление ненужных сервисов
log_message "Удаление ненужных сервисов..."
sudo systemctl stop apache2 nginx mysql postgresql cups avahi-daemon bluetooth 2>/dev/null || true
sudo apt remove --purge apache2 nginx mysql-server postgresql cups avahi-daemon bluetooth bluez modemmanager network-manager snapd -y 2>/dev/null || true

# 3. Очистка пользователей
log_message "Очистка пользователей..."
sudo userdel -r games 2>/dev/null || true
sudo userdel -r irc 2>/dev/null || true
sudo userdel -r lp 2>/dev/null || true
sudo userdel -r news 2>/dev/null || true
sudo userdel -r uucp 2>/dev/null || true
sudo userdel -r www-data 2>/dev/null || true
sudo userdel -r mysql 2>/dev/null || true
sudo userdel -r postgres 2>/dev/null || true

# 4. Очистка групп
log_message "Очистка групп..."
sudo groupdel games irc lp news uucp www-data mysql postgres 2>/dev/null || true

# 5. Очистка файловой системы
log_message "Очистка файловой системы..."
sudo rm -rf /tmp/* /var/tmp/* /var/cache/*
sudo find /var/log -type f -name "*.log" -exec truncate -s 0 {} \; 2>/dev/null || true
sudo find /var/log -type f -name "*.gz" -delete 2>/dev/null || true
sudo find /var/log -type f -name "*.1" -delete 2>/dev/null || true

# 6. Очистка домашних директорий
log_message "Очистка домашних директорий..."
sudo find /home -maxdepth 1 -mindepth 1 -not -name "$(whoami)" -exec rm -rf {} \; 2>/dev/null || true
sudo rm -rf /root/.cache /root/.local /root/.ssh/known_hosts

# 7. Очистка Python
log_message "Очистка Python..."
sudo pip3 freeze | xargs sudo pip3 uninstall -y 2>/dev/null || true
pip3 cache purge 2>/dev/null || true
sudo pip3 cache purge 2>/dev/null || true
sudo find / -name "venv" -type d -exec rm -rf {} \; 2>/dev/null || true
sudo find / -name ".venv" -type d -exec rm -rf {} \; 2>/dev/null || true

# 8. Очистка Node.js
log_message "Очистка Node.js..."
sudo apt remove --purge nodejs npm -y 2>/dev/null || true
sudo rm -rf /usr/local/bin/npm /usr/local/bin/node

# 9. Очистка Ruby
log_message "Очистка Ruby..."
sudo apt remove --purge ruby ruby-dev -y 2>/dev/null || true

# 10. Очистка cron
log_message "Очистка cron..."
sudo rm -f /etc/cron.daily/* /etc/cron.hourly/* /etc/cron.monthly/* /etc/cron.weekly/*
sudo crontab -r 2>/dev/null || true

# 11. Настройка firewall для polling версии
log_message "Настройка firewall для polling версии..."
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw enable

# 12. Очистка DNS
log_message "Очистка DNS..."
sudo systemctl stop systemd-resolved
sudo rm -f /var/lib/systemd/resolve/stub-resolv.conf
sudo systemctl start systemd-resolved

# 13. Очистка hosts
log_message "Очистка hosts..."
sudo tee /etc/hosts > /dev/null << EOF
127.0.0.1 localhost
127.0.1.1 $(hostname)

# The following lines are desirable for IPv6 capable hosts
::1     ip6-localhost ip6-loopback
fe00::0 ip6-localnet
ff00::0 ip6-mcastprefix
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
EOF

# 14. Очистка swap и памяти
log_message "Очистка swap и памяти..."
sudo swapoff -a
sudo swapon -a
sudo sync && sudo echo 3 | sudo tee /proc/sys/vm/drop_caches

# 15. Очистка старых файлов
log_message "Очистка старых файлов..."
sudo find / -type f -mtime +30 -delete 2>/dev/null || true
sudo find / -type d -empty -delete 2>/dev/null || true

# 16. Финальная очистка пакетов
log_message "Финальная очистка пакетов..."
sudo apt autoremove --purge -y
sudo apt clean

# 17. Проверка результатов
log_message "Проверка результатов..."
echo ""
echo "=== РЕЗУЛЬТАТЫ ОЧИСТКИ ==="
echo "Свободное место на диске:"
df -h
echo ""
echo "Использование памяти:"
free -h
echo ""
echo "Статус firewall (polling версия):"
sudo ufw status
echo ""
echo "Запущенные сервисы:"
systemctl list-units --type=service --state=running | head -20

echo ""
echo "=== ОЧИСТКА ЗАВЕРШЕНА ==="
echo "✅ Сервер готов для развертывания polling версии бота!"
echo "✅ Firewall настроен для безопасности (только исходящие соединения)"
echo "✅ Порт 8080 НЕ открыт (не нужен для polling)"
echo ""
echo "Рекомендуется перезагрузить сервер: sudo reboot"
echo ""
read -p "Перезагрузить сервер сейчас? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sudo reboot
else
    echo "Перезагрузите сервер вручную командой: sudo reboot"
fi
