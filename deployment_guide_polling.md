# 🚀 Руководство по развертыванию Telegram бота (Polling версия)

## 🔄 Основные изменения при переходе на polling:

### ❌ Что НЕ нужно для polling:
- **Открытие порта 8080** - `sudo ufw allow 8080/tcp`
- **Публичный IP адрес** сервера
- **Настройка webhook URL**
- **Открытие портов для входящих соединений**

### ✅ Что нужно для polling:
- **Только исходящие соединения** к Telegram API
- **Порт 443 (HTTPS)** для исходящих соединений к `api.telegram.org`

## 📋 Пошаговый план развертывания:

### 1. Подготовка сервера

```bash
# Обновите систему
sudo apt update && sudo apt upgrade -y

# Установите необходимые пакеты
sudo apt install -y python3 python3-pip python3-venv git curl wget
```

### 2. Настройка безопасности (polling версия)

```bash
# Настройка firewall для polling
sudo ufw --force reset
sudo ufw default deny incoming    # Блокируем все входящие
sudo ufw default allow outgoing   # Разрешаем все исходящие
sudo ufw allow 22/tcp            # Только SSH
sudo ufw enable

# Проверьте статус
sudo ufw status
```

**Результат должен быть:**
```
Status: active

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW IN    Anywhere
22/tcp (v6)               ALLOW IN    Anywhere (v6)

22/tcp                     ALLOW OUT   Anywhere
22/tcp (v6)               ALLOW OUT   Anywhere (v6)
```

### 3. Клонирование и настройка проекта

```bash
# Клонируйте репозиторий
git clone https://github.com/Art-Yomcom/telegram-bot.git
cd telegram-bot

# Сделайте скрипты исполняемыми
chmod +x *polling*.sh

# Запустите скрипт развертывания
./deploy_polling.sh
```

### 4. Настройка переменных окружения

```bash
# Отредактируйте .env файл
nano .env
```

**Содержимое .env файла:**
```env
# Telegram Bot Token (получите у @BotFather)
BOT_TOKEN=your_actual_bot_token_here

# Polling настройки (опционально)
POLLING_TIMEOUT=30
POLLING_LIMIT=100

# Логирование
LOG_LEVEL=INFO
LOG_FILE=bot_polling.log
```

### 5. Запуск бота

#### Ручной запуск:
```bash
./restart_bot_polling.sh start
```

#### Автоматический мониторинг (рекомендуется):
```bash
# Запуск в фоне
nohup ./auto_restart_polling.sh > auto_restart_polling.log 2>&1 &

# Проверка логов
tail -f auto_restart_polling.log
```

### 6. Проверка работоспособности

```bash
# Проверьте статус бота
./restart_bot_polling.sh status

# Проверьте логи
tail -f bot_polling.log

# Проверьте доступность Telegram API
curl -I https://api.telegram.org
```

## 🔒 Безопасность polling версии:

### Firewall настройки:
```bash
# Статус firewall
sudo ufw status

# Детальная информация
sudo ufw status verbose

# Правила
sudo ufw show added
```

### Проверка открытых портов:
```bash
# Проверьте что порт 8080 НЕ открыт
sudo netstat -tlnp | grep :8080

# Проверьте все слушающие порты
sudo netstat -tlnp
```

## 🌐 Как работает polling:

```
Ваш сервер → Интернет → api.telegram.org
    ↑           ↑           ↑
  Исходящие   Исходящие   Telegram API
  соединения  соединения   (порт 443)
```

**Вместо webhook:**
```
Интернет → Ваш сервер (порт 8080)
    ↑           ↑
  Webhook    Входящие
  запросы    соединения
```

## 🚀 Преимущества для прерываемых серверов:

1. **🔒 Нет открытых портов** - сервер невидим из интернета
2. **🔄 Автоматическое восстановление** после прерывания
3. **🌐 Работает за любым NAT** и firewall
4. **💪 Лучше защищен** от атак
5. **📱 Простая настройка** - только токен бота

## 🔧 Управление ботом:

```bash
# Запуск
./restart_bot_polling.sh start

# Остановка
./restart_bot_polling.sh stop

# Перезапуск
./restart_bot_polling.sh restart

# Статус
./restart_bot_polling.sh status

# Автоматический мониторинг
./auto_restart_polling.sh
```

## 📊 Мониторинг:

```bash
# Логи бота
tail -f bot_polling.log

# Логи авто-перезапуска
tail -f auto_restart_polling.log

# Статус процессов
ps aux | grep bot_polling
```

## ⚠️ Важные моменты:

1. **Порт 8080 НЕ нужен** для polling версии
2. **Firewall блокирует** все входящие соединения
3. **Только исходящие** соединения к Telegram API
4. **Автоматический перезапуск** каждые 30 секунд при сбое

## 🎯 Результат:

После выполнения всех шагов у вас будет:
- ✅ Безопасный сервер без открытых портов
- ✅ Работающий Telegram бот на polling
- ✅ Автоматическое восстановление после сбоев
- ✅ Готовность к работе на прерываемом сервере

---

**Polling версия - идеальное решение для прерываемых серверов! 🚀**
