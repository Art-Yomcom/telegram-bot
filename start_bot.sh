#!/bin/bash

# Скрипт для запуска Telegram бота
# Используется для автоматического перезапуска на прерываемом сервере

# Переходим в директорию скрипта
cd "$(dirname "$0")"

# Проверяем наличие виртуального окружения
if [ ! -d "venv" ]; then
    echo "Создаем виртуальное окружение..."
    python3 -m venv venv
fi

# Активируем виртуальное окружение
source venv/bin/activate

# Устанавливаем зависимости
echo "Устанавливаем зависимости..."
pip install -r requirements.txt

# Проверяем наличие .env файла
if [ ! -f ".env" ]; then
    echo "ОШИБКА: Файл .env не найден!"
    echo "Скопируйте env_example.txt в .env и настройте параметры"
    exit 1
fi

# Запускаем бота
echo "Запускаем Telegram бота..."
python bot_improved.py
