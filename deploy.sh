#!/bin/bash

# Скрипт для развертывания Telegram бота на сервере

set -e  # Останавливаем выполнение при ошибке

echo "=== Развертывание Telegram бота ==="

# Проверяем наличие необходимых файлов
required_files=("bot_improved.py" "database.py" "config.py" "requirements.txt")
for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo "ОШИБКА: Файл $file не найден!"
        exit 1
    fi
done

# Делаем скрипты исполняемыми
chmod +x start_bot.sh restart_bot.sh auto_restart.sh

# Создаем .env файл если его нет
if [ ! -f ".env" ]; then
    echo "Создаем .env файл из примера..."
    if [ -f "env_example.txt" ]; then
        cp env_example.txt .env
        echo "ВНИМАНИЕ: Отредактируйте файл .env и настройте параметры!"
        echo "Обязательно установите BOT_TOKEN и WEBHOOK_URL"
    else
        echo "ОШИБКА: Файл env_example.txt не найден!"
        exit 1
    fi
fi

# Создаем виртуальное окружение
if [ ! -d "venv" ]; then
    echo "Создаем виртуальное окружение..."
    python3 -m venv venv
fi

# Активируем виртуальное окружение и устанавливаем зависимости
echo "Устанавливаем зависимости..."
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# Проверяем конфигурацию
echo "Проверяем конфигурацию..."
python -c "from config import Config; Config.validate(); print('Конфигурация корректна')"

echo ""
echo "=== Развертывание завершено ==="
echo ""
echo "Для запуска бота используйте:"
echo "  ./restart_bot.sh start     - запустить бота"
echo "  ./restart_bot.sh stop      - остановить бота"
echo "  ./restart_bot.sh restart   - перезапустить бота"
echo "  ./restart_bot.sh status    - проверить статус"
echo ""
echo "Для автоматического мониторинга:"
echo "  ./auto_restart.sh          - запустить авто-перезапуск"
echo ""
echo "Для настройки автозапуска при загрузке системы:"
echo "  1. Отредактируйте файл systemd_service"
echo "  2. Скопируйте его в /etc/systemd/system/"
echo "  3. Выполните: sudo systemctl enable telegram-bot"
echo "  4. Запустите: sudo systemctl start telegram-bot"
