from __future__ import annotations

import time

from .config import Config, load_config
from .hr_logic import HrAgent
from .sheets import GoogleSheetsExporter
from .storage import JsonStorage
from .telegram_api import TelegramBotApi


def run() -> None:
    config = load_config()
    storage = JsonStorage(config.data_dir)
    api = TelegramBotApi(config.telegram_token, timeout=config.poll_timeout)
    sheets_exporter = None
    if config.google_service_account_file and config.google_spreadsheet_id:
        sheets_exporter = GoogleSheetsExporter(
            service_account_file=config.google_service_account_file,
            spreadsheet_id=config.google_spreadsheet_id,
        )
    agent = HrAgent(storage, hr_chat_id=config.hr_chat_id, sheets_exporter=sheets_exporter)
    offset = 0

    api.delete_webhook()
    print("HR bot started. Press Ctrl+C to stop.")

    while True:
        try:
            updates = api.get_updates(offset=offset, timeout=config.poll_timeout)
            for update in updates:
                offset = update["update_id"] + 1
                agent.handle_update(api, update)
        except KeyboardInterrupt:
            print("\nHR bot stopped.")
            return
        except Exception as exc:  # pragma: no cover - resilience for network/runtime issues
            print(f"Bot loop error: {exc}")
            time.sleep(config.retry_delay_seconds)
