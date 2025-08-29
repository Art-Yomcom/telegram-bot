import os
from dotenv import load_dotenv

# Загружаем переменные окружения из .env файла
load_dotenv()

class Config:
    # Telegram Bot
    BOT_TOKEN = os.getenv("BOT_TOKEN")
    
    # Webhook
    WEBHOOK_URL = os.getenv("WEBHOOK_URL", "http://localhost:8080/webhook/")
    WEBHOOK_PATH = "/webhook/"
    
    # Server
    HOST = os.getenv("HOST", "0.0.0.0")
    PORT = int(os.getenv("PORT", 8080))
    
    # Logging
    LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
    LOG_FILE = os.getenv("LOG_FILE", "bot.log")
    
    # Database
    CSV_FILE = "anekdoty.csv"
    
    @classmethod
    def validate(cls):
        """Проверяет обязательные параметры конфигурации"""
        if not cls.BOT_TOKEN:
            raise ValueError("BOT_TOKEN не установлен в переменных окружения")
        if not cls.WEBHOOK_URL:
            raise ValueError("WEBHOOK_URL не установлен в переменных окружения")
