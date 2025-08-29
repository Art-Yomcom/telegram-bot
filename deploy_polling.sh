#!/bin/bash

# Скрипт для развертывания Telegram бота (polling версия) на сервере

set -e  # Останавливаем выполнение при ошибке

echo "=== Развертывание Telegram бота (Polling версия) ==="

# Проверяем наличие необходимых файлов
required_files=("bot_polling.py" "database.py" "config_polling.py" "requirements.txt")
for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo "ОШИБКА: Файл $file не найден!"
        exit 1
    fi
done

# Делаем скрипты исполняемыми
chmod +x start_bot_polling.sh restart_bot_polling.sh auto_restart_polling.sh

# Создаем .env файл если его нет
if [ ! -f ".env" ]; then
    echo "Создаем .env файл из примера..."
    if [ -f "env_example_polling.txt" ]; then
        cp env_example_polling.txt .env
        echo "ВНИМАНИЕ: Отредактируйте файл .env и настройте параметры!"
        echo "Обязательно установите BOT_TOKEN"
    else
        echo "ОШИБКА: Файл env_example_polling.txt не найден!"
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
python -c "from config_polling import Config; Config.validate(); print('Конфигурация корректна')"

echo ""
echo "=== Развертывание завершено ==="
echo ""
echo "Для запуска бота (polling) используйте:"
echo "  ./restart_bot_polling.sh start     - запустить бота"
echo "  ./restart_bot_polling.sh stop      - остановить бота"
echo "  ./restart_bot_polling.sh restart   - перезапустить бота"
echo "  ./restart_bot_polling.sh status    - проверить статус"
echo ""
echo "Для автоматического мониторинга:"
echo "  ./auto_restart_polling.sh          - запустить авто-перезапуск"
echo ""
echo "Преимущества polling версии:"
echo "  ✅ Не требует публичного IP или домена"
echo "  ✅ Работает за NAT и firewall"
echo "  ✅ Лучше подходит для прерываемых серверов"
echo "  ✅ Автоматически восстанавливается после сбоев"
echo ""
echo "Для запуска в фоне:"
echo "  nohup ./auto_restart_polling.sh > auto_restart_polling.log 2>&1 &"
