import os
from dotenv import load_dotenv

# Загружаем переменные окружения из .env файла
load_dotenv()

class Config:
    # Telegram Bot
    BOT_TOKEN = os.getenv("BOT_TOKEN")
    
    # Polling настройки
    POLLING_TIMEOUT = int(os.getenv("POLLING_TIMEOUT", "30"))
    POLLING_LIMIT = int(os.getenv("POLLING_LIMIT", "100"))
    
    # Логирование
    LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
    LOG_FILE = os.getenv("LOG_FILE", "bot_polling.log")
    
    # Database
    CSV_FILE = "anekdoty.csv"
    
    @classmethod
    def validate(cls):
        """Проверяет обязательные параметры конфигурации"""
        if not cls.BOT_TOKEN:
            raise ValueError("BOT_TOKEN не установлен в переменных окружения")
