#!/bin/bash

# Скрипт для перезапуска Telegram бота (polling версия)
# Используется для автоматического восстановления после прерывания

# Переходим в директорию скрипта
cd "$(dirname "$0")"

# Файл с PID процесса
PID_FILE="bot_polling.pid"

# Функция для остановки бота
stop_bot() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p $PID > /dev/null 2>&1; then
            echo "Останавливаем бота (PID: $PID)..."
            kill $PID
            sleep 2
            
            # Принудительно убиваем если не остановился
            if ps -p $PID > /dev/null 2>&1; then
                echo "Принудительно останавливаем бота..."
                kill -9 $PID
            fi
        fi
        rm -f "$PID_FILE"
    fi
}

# Функция для запуска бота
start_bot() {
    echo "Запускаем бота (polling)..."
    nohup ./start_bot_polling.sh > bot_polling.log 2>&1 &
    echo $! > "$PID_FILE"
    echo "Бот запущен с PID: $!"
}

# Функция для проверки статуса бота
check_bot_status() {
    if [ -f "$PID_FILE" ]; then
        PID=$(cat "$PID_FILE")
        if ps -p $PID > /dev/null 2>&1; then
            echo "Бот работает (PID: $PID)"
            return 0
        else
            echo "Бот не работает (PID: $PID не найден)"
            return 1
        fi
    else
        echo "Файл PID не найден"
        return 1
    fi
}

# Основная логика
case "$1" in
    start)
        if check_bot_status; then
            echo "Бот уже запущен"
        else
            start_bot
        fi
        ;;
    stop)
        stop_bot
        echo "Бот остановлен"
        ;;
    restart)
        echo "Перезапускаем бота..."
        stop_bot
        sleep 2
        start_bot
        ;;
    status)
        if check_bot_status; then
            exit 0
        else
            exit 1
        fi
        ;;
    *)
        echo "Использование: $0 {start|stop|restart|status}"
        exit 1
        ;;
esac
