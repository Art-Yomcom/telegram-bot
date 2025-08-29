# Telegram Bot - Анекдоты

Телеграм бот для отправки анекдотов по категориям с автоматическим перезапуском на прерываемых серверах.

## Особенности

- 📱 Telegram бот с inline клавиатурой
- 🎭 Категории анекдотов: Вовочка, Штирлиц, Национальности, Всё на свете
- 🔄 Автоматический перезапуск при сбоях
- 📊 Health check endpoints
- 📝 Подробное логирование с ротацией
- 🚀 Готов к развертыванию на прерываемых серверах

## Структура проекта

```
telegram_bot2/
├── bot_improved.py          # Основной файл бота (улучшенная версия)
├── bot.py                   # Оригинальный файл бота
├── database.py              # Работа с базой данных анекдотов
├── parse_jokes.py           # Парсер анекдотов
├── config.py                # Конфигурация
├── requirements.txt         # Зависимости Python
├── env_example.txt          # Пример переменных окружения
├── start_bot.sh            # Скрипт запуска бота
├── restart_bot.sh          # Скрипт управления ботом
├── auto_restart.sh         # Автоматический мониторинг и перезапуск
├── deploy.sh               # Скрипт развертывания
├── systemd_service         # Пример systemd сервиса
├── anekdoty.csv            # База анекдотов
└── README.md               # Документация
```

## Установка и настройка

### 1. Клонирование и настройка

```bash
# Клонируйте репозиторий
git clone <your-repo-url>
cd telegram_bot2

# Сделайте скрипты исполняемыми
chmod +x *.sh

# Запустите скрипт развертывания
./deploy.sh
```

### 2. Настройка переменных окружения

Скопируйте `env_example.txt` в `.env` и настройте параметры:

```bash
cp env_example.txt .env
nano .env
```

Обязательные параметры:
```env
BOT_TOKEN=your_telegram_bot_token
WEBHOOK_URL=http://your_server_ip:8080/webhook/
```

### 3. Запуск бота

#### Ручной запуск:
```bash
./restart_bot.sh start
```

#### Автоматический мониторинг:
```bash
./auto_restart.sh
```

#### Проверка статуса:
```bash
./restart_bot.sh status
```

## Развертывание на прерываемом сервере

### Вариант 1: Автоматический скрипт (рекомендуется)

```bash
# Запуск в фоне с автоматическим перезапуском
nohup ./auto_restart.sh > auto_restart.log 2>&1 &

# Проверка логов
tail -f auto_restart.log
```

### Вариант 2: Systemd сервис

1. Отредактируйте `systemd_service`:
   - Замените `your_username` на имя пользователя
   - Укажите правильный путь в `WorkingDirectory` и `ExecStart`

2. Установите сервис:
```bash
sudo cp systemd_service /etc/systemd/system/telegram-bot.service
sudo systemctl daemon-reload
sudo systemctl enable telegram-bot
sudo systemctl start telegram-bot
```

3. Управление сервисом:
```bash
sudo systemctl status telegram-bot
sudo systemctl restart telegram-bot
sudo systemctl stop telegram-bot
```

## Мониторинг и логи

### Логи бота
- `bot.log` - основные логи бота
- `auto_restart.log` - логи автоматического перезапуска

### Health check endpoints
- `http://your_server:8080/` - статус бота
- `http://your_server:8080/health` - детальная проверка здоровья

### Просмотр логов
```bash
# Логи бота
tail -f bot.log

# Логи авто-перезапуска
tail -f auto_restart.log

# Статус systemd сервиса
sudo journalctl -u telegram-bot -f
```

## Управление ботом

### Основные команды
```bash
./restart_bot.sh start      # Запустить
./restart_bot.sh stop       # Остановить
./restart_bot.sh restart    # Перезапустить
./restart_bot.sh status     # Проверить статус
```

### Автоматический режим
```bash
# Запуск мониторинга
./auto_restart.sh

# Остановка мониторинга
pkill -f auto_restart.sh
```

## Безопасность

- ✅ Токен бота вынесен в переменные окружения
- ✅ Логирование всех действий
- ✅ Ограничение количества перезапусков
- ✅ Graceful shutdown

## Устранение неполадок

### Бот не запускается
1. Проверьте `.env` файл
2. Убедитесь, что все зависимости установлены
3. Проверьте логи: `tail -f bot.log`

### Проблемы с webhook
1. Проверьте доступность порта 8080
2. Убедитесь, что WEBHOOK_URL корректный
3. Проверьте firewall на сервере

### Частые перезапуски
1. Проверьте логи на ошибки
2. Убедитесь в стабильности интернет-соединения
3. Проверьте доступность Telegram API

## Поддержка

При возникновении проблем:
1. Проверьте логи
2. Убедитесь в корректности конфигурации
3. Проверьте статус сервиса: `./restart_bot.sh status`

## Лицензия

MIT License
