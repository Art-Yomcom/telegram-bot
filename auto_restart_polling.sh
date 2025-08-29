#!/bin/bash

# Скрипт автоматического мониторинга и перезапуска Telegram бота (polling версия)
# Запускается в фоне и проверяет статус бота каждые 30 секунд

# Переходим в директорию скрипта
cd "$(dirname "$0")"

# Настройки
CHECK_INTERVAL=30  # Интервал проверки в секундах
LOG_FILE="auto_restart_polling.log"
MAX_RESTARTS=10   # Максимальное количество перезапусков в час
RESTART_COUNT_FILE="restart_count_polling.txt"

# Функция логирования
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Функция для получения количества перезапусков в текущем часе
get_restart_count() {
    local current_hour=$(date '+%Y-%m-%d %H')
    if [ -f "$RESTART_COUNT_FILE" ]; then
        local file_hour=$(head -n1 "$RESTART_COUNT_FILE" 2>/dev/null)
        local count=$(tail -n1 "$RESTART_COUNT_FILE" 2>/dev/null)
        
        if [ "$file_hour" = "$current_hour" ] && [ -n "$count" ]; then
            echo "$count"
        else
            echo "0"
        fi
    else
        echo "0"
    fi
}

# Функция для увеличения счетчика перезапусков
increment_restart_count() {
    local current_hour=$(date '+%Y-%m-%d %H')
    local current_count=$(get_restart_count)
    local new_count=$((current_count + 1))
    
    echo "$current_hour" > "$RESTART_COUNT_FILE"
    echo "$new_count" >> "$RESTART_COUNT_FILE"
}

# Функция для проверки и перезапуска бота
check_and_restart() {
    # Проверяем статус бота
    if ./restart_bot_polling.sh status > /dev/null 2>&1; then
        log_message "Бот работает нормально (polling)"
        return 0
    fi
    
    # Бот не работает, проверяем лимит перезапусков
    local restart_count=$(get_restart_count)
    if [ "$restart_count" -ge "$MAX_RESTARTS" ]; then
        log_message "Достигнут лимит перезапусков ($MAX_RESTARTS) в текущем часе. Ожидаем следующего часа."
        return 1
    fi
    
    # Перезапускаем бота
    log_message "Бот не работает. Перезапускаем... (попытка $((restart_count + 1))/$MAX_RESTARTS)"
    ./restart_bot_polling.sh restart
    
    # Увеличиваем счетчик перезапусков
    increment_restart_count
    
    # Ждем немного для стабилизации
    sleep 10
    
    # Проверяем, запустился ли бот
    if ./restart_bot_polling.sh status > /dev/null 2>&1; then
        log_message "Бот успешно перезапущен (polling)"
    else
        log_message "ОШИБКА: Не удалось перезапустить бота"
    fi
}

# Функция для очистки при выходе
cleanup() {
    log_message "Автоматический перезапуск остановлен"
    exit 0
}

# Устанавливаем обработчик сигналов
trap cleanup SIGINT SIGTERM

# Основной цикл
log_message "Запуск автоматического мониторинга бота (polling, интервал: ${CHECK_INTERVAL}с)"

# Запускаем бота если он не запущен
if ! ./restart_bot_polling.sh status > /dev/null 2>&1; then
    log_message "Бот не запущен. Запускаем впервые (polling)..."
    ./restart_bot_polling.sh start
    sleep 5
fi

# Основной цикл мониторинга
while true; do
    check_and_restart
    sleep "$CHECK_INTERVAL"
done
