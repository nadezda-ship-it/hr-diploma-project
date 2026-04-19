# HR Agent Telegram Bot

Простой HR-агент в виде Telegram-бота на Python.

## Что умеет

- показывает открытые вакансии;
- подбирает роль по навыкам;
- принимает отклики кандидатов;
- принимает заявки на интервью;
- использует удобное Telegram-меню для навигации;
- уведомляет HR-команду в отдельный Telegram-чат;
- выгружает отклики и интервью в Google Sheets;
- сохраняет данные локально в JSON-файлы.

## Структура

- `bot.py` — точка входа;
- `hr_agent/app.py` — цикл long polling;
- `hr_agent/hr_logic.py` — сценарии HR-бота;
- `hr_agent/telegram_api.py` — работа с Telegram Bot API;
- `hr_agent/storage.py` — локальное JSON-хранилище;
- `hr_agent/config.py` — загрузка конфигурации.

## Запуск

1. Установите Python 3.11+.
2. Скопируйте `.env.example` в `.env`.
3. Вставьте токен Telegram-бота в `TELEGRAM_BOT_TOKEN`.
4. При необходимости укажите `HR_CHAT_ID`, `GOOGLE_SERVICE_ACCOUNT_FILE` и `GOOGLE_SPREADSHEET_ID`.
5. Установите зависимости:

```bash
pip install -r requirements.txt
```

6. Запустите:

```bash
python bot.py
```

## Как получить токен

1. Откройте `@BotFather` в Telegram.
2. Выполните команду `/newbot`.
3. Задайте имя и username бота.
4. Скопируйте выданный токен в `.env`.

## Данные

После запуска бот создаёт папку `data/`:

- `data/user_state.json` — текущее состояние диалогов;
- `data/applications.json` — отклики кандидатов;
- `data/interviews.json` — запросы на интервью.

## HR-уведомления

Если указать `HR_CHAT_ID`, бот будет отправлять в этот чат:

- новые отклики;
- новые заявки на интервью.

Чтобы получить `HR_CHAT_ID`, добавьте бота в нужный чат, отправьте туда сообщение и посмотрите `chat.id` через Telegram Bot API `getUpdates`.

## Google Sheets

Для выгрузки в таблицу укажите:

- `GOOGLE_SERVICE_ACCOUNT_FILE` — путь к JSON-файлу service account;
- `GOOGLE_SPREADSHEET_ID` — идентификатор таблицы Google Sheets.

Бот автоматически создаст листы `Applications` и `Interviews`, если их ещё нет, и будет добавлять туда новые строки.

## Идеи для следующего шага

- добавление реальных вакансий из базы или API;
- фильтрация кандидатов по обязательным вопросам.

## Для защиты диплома

В проект добавлен файл `PRESENTATION_GUIDE.md` с:

- готовыми текстами для `@BotFather`;
- списком команд;
- кратким сценарием демонстрации;
- тезисами, которые можно озвучить на защите.
