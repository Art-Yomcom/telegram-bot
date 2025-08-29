from aiogram import Bot, Dispatcher, types
from aiogram.types import ReplyKeyboardMarkup, KeyboardButton
from aiogram.filters import Command
import asyncio
import logging
import logging.handlers
from quart import Quart, request
from database import get_joke
from config import Config
import sys

# Настройка логирования
def setup_logging():
    """Настраивает логирование с ротацией файлов"""
    log_formatter = logging.Formatter(
        '%(asctime)s - %(name)s - %(levelname)s - %(message)s'
    )
    
    # Логирование в файл с ротацией
    file_handler = logging.handlers.RotatingFileHandler(
        Config.LOG_FILE, maxBytes=10*1024*1024, backupCount=5
    )
    file_handler.setFormatter(log_formatter)
    
    # Логирование в консоль
    console_handler = logging.StreamHandler(sys.stdout)
    console_handler.setFormatter(log_formatter)
    
    # Настройка корневого логгера
    root_logger = logging.getLogger()
    root_logger.setLevel(getattr(logging, Config.LOG_LEVEL))
    root_logger.addHandler(file_handler)
    root_logger.addHandler(console_handler)
    
    return logging.getLogger(__name__)

# Инициализация логгера
logger = setup_logging()

# Инициализация бота и диспетчера
bot = Bot(token=Config.BOT_TOKEN)
dp = Dispatcher()

# Создаём кнопки
buttons = ["Вовочка", "Штирлиц", "Национальности", "Всё на свете"]
keyboard = ReplyKeyboardMarkup(
    keyboard=[[KeyboardButton(text=b)] for b in buttons], 
    resize_keyboard=True
)

# Команда /start
@dp.message(Command("start"))
async def start(message: types.Message):
    try:
        logger.info(f"User {message.from_user.id} started the bot")
        welcome_text = "Привет! Выбирай категорию анекдота:"
        await message.answer(welcome_text, reply_markup=keyboard)
    except Exception as e:
        logger.error(f"Error in start command: {e}")
        await message.answer("Произошла ошибка при запуске бота 😔")

# Обработчик нажатия кнопок
@dp.message(lambda message: message.text in buttons)
async def send_joke(message: types.Message):
    try:
        logger.info(f"User {message.from_user.id} requested a joke from category: {message.text}")
        joke = get_joke(message.text, Config.CSV_FILE)
        if joke:
            await message.answer(joke)
        else:
            await message.answer("Извините, анекдот не найден 😔")
            logger.warning(f"No joke found for category: {message.text}")
    except Exception as e:
        logger.error(f"Error sending joke: {e}")
        await message.answer("Произошла ошибка при обработке запроса 😔")

# Обработчик неизвестных сообщений
@dp.message()
async def handle_unknown(message: types.Message):
    logger.info(f"User {message.from_user.id} sent unknown message: {message.text}")
    await message.answer("Пожалуйста, используйте кнопки для выбора категории анекдота 😊")

# Quart веб-сервер
app = Quart(__name__)

@app.route(Config.WEBHOOK_PATH, methods=["POST"])
async def webhook():
    try:
        logger.info("Received a webhook update")
        update = types.Update.model_validate(await request.json)
        await dp.feed_update(bot, update)
        return "OK", 200
    except Exception as e:
        logger.error(f"Error processing webhook: {e}")
        return "Internal Server Error", 500

@app.route("/health", methods=["GET"])
async def health_check():
    """Health check endpoint для мониторинга"""
    try:
        # Проверяем доступность бота
        bot_info = await bot.get_me()
        return {
            "status": "healthy",
            "bot_username": bot_info.username,
            "timestamp": asyncio.get_event_loop().time()
        }, 200
    except Exception as e:
        logger.error(f"Health check failed: {e}")
        return {"status": "unhealthy", "error": str(e)}, 500

@app.route("/", methods=["GET"])
async def root():
    """Корневой endpoint"""
    return {"message": "Telegram Bot is running", "status": "active"}, 200

async def main():
    """Основная функция запуска бота"""
    try:
        # Проверяем конфигурацию
        Config.validate()
        logger.info("Configuration validated successfully")
        
        # Удаляем старый вебхук
        await bot.delete_webhook(drop_pending_updates=True)
        logger.info("Old webhook deleted")
        
        # Устанавливаем новый вебхук
        await bot.set_webhook(Config.WEBHOOK_URL)
        logger.info(f"Webhook установлен: {Config.WEBHOOK_URL}")
        
        # Запускаем Quart сервер
        logger.info(f"Starting server on {Config.HOST}:{Config.PORT}")
        await app.run_task(host=Config.HOST, port=Config.PORT)
        
    except Exception as e:
        logger.error(f"Critical error in main: {e}")
        raise
    finally:
        logger.info("Shutting down bot...")
        await bot.session.close()

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        logger.info("Bot stopped by user")
    except Exception as e:
        logger.error(f"Bot crashed: {e}")
        sys.exit(1)
