from aiogram import Bot, Dispatcher, types
from aiogram.types import ReplyKeyboardMarkup, KeyboardButton
from aiogram.filters import Command
import asyncio
import logging
import logging.handlers
from database import get_joke
from config import Config
import sys
import signal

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

# Обработчик команды /status
@dp.message(Command("status"))
async def status_command(message: types.Message):
    try:
        bot_info = await bot.get_me()
        status_text = f"🤖 Бот работает!\n"
        status_text += f"👤 Имя: {bot_info.first_name}\n"
        status_text += f"🔗 Username: @{bot_info.username}\n"
        status_text += f"🆔 ID: {bot_info.id}\n"
        status_text += f"📊 Статус: Активен"
        
        await message.answer(status_text)
        logger.info(f"User {message.from_user.id} requested bot status")
    except Exception as e:
        logger.error(f"Error in status command: {e}")
        await message.answer("Ошибка при получении статуса бота 😔")

# Обработчик команды /help
@dp.message(Command("help"))
async def help_command(message: types.Message):
    help_text = "📚 Доступные команды:\n\n"
    help_text += "/start - Запустить бота и показать меню\n"
    help_text += "/status - Показать статус бота\n"
    help_text += "/help - Показать эту справку\n\n"
    help_text += "🎭 Категории анекдотов:\n"
    help_text += "• Вовочка - анекдоты про Вовочку\n"
    help_text += "• Штирлиц - анекдоты про Штирлица\n"
    help_text += "• Национальности - анекдоты про национальности\n"
    help_text += "• Всё на свете - разные анекдоты\n\n"
    help_text += "💡 Просто нажмите на кнопку с нужной категорией!"
    
    await message.answer(help_text)
    logger.info(f"User {message.from_user.id} requested help")

# Обработчик команды /ping
@dp.message(Command("ping"))
async def ping_command(message: types.Message):
    await message.answer("🏓 Pong!")
    logger.info(f"User {message.from_user.id} pinged the bot")

# Graceful shutdown
async def shutdown(signal, loop):
    """Graceful shutdown при получении сигнала"""
    logger.info(f"Received exit signal {signal.name}...")
    
    # Удаляем webhook если был установлен
    try:
        await bot.delete_webhook(drop_pending_updates=True)
        logger.info("Webhook removed")
    except Exception as e:
        logger.warning(f"Error removing webhook: {e}")
    
    # Останавливаем диспетчер
    await dp.stop_polling()
    
    # Закрываем сессию бота
    await bot.session.close()
    
    # Останавливаем event loop
    loop.stop()
    logger.info("Shutdown complete.")

async def main():
    """Основная функция запуска бота"""
    try:
        # Проверяем конфигурацию
        Config.validate()
        logger.info("Configuration validated successfully")
        
        # Удаляем webhook если был установлен ранее
        try:
            await bot.delete_webhook(drop_pending_updates=True)
            logger.info("Old webhook removed")
        except Exception as e:
            logger.info("No webhook to remove")
        
        # Настраиваем обработчики сигналов для graceful shutdown
        loop = asyncio.get_event_loop()
        for sig in (signal.SIGTERM, signal.SIGINT):
            loop.add_signal_handler(sig, lambda s=sig: asyncio.create_task(shutdown(s, loop)))
        
        logger.info("Starting bot with polling...")
        
        # Запускаем бота с polling
        await dp.start_polling(bot, skip_updates=True)
        
    except Exception as e:
        logger.error(f"Critical error in main: {e}")
        raise
    finally:
        logger.info("Bot stopped")

if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        logger.info("Bot stopped by user")
    except Exception as e:
        logger.error(f"Bot crashed: {e}")
        sys.exit(1)
