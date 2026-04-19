from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class Config:
    telegram_token: str
    data_dir: Path
    hr_chat_id: int | None = None
    google_service_account_file: Path | None = None
    google_spreadsheet_id: str | None = None
    poll_timeout: int = 30
    retry_delay_seconds: int = 5


def load_config(env_path: str = ".env") -> Config:
    env_values = _read_env_file(Path(env_path))
    telegram_token = env_values.get("TELEGRAM_BOT_TOKEN") or os.getenv("TELEGRAM_BOT_TOKEN")
    if not telegram_token:
        raise RuntimeError("TELEGRAM_BOT_TOKEN is not set. Add it to .env or environment variables.")

    data_dir_value = env_values.get("DATA_DIR") or os.getenv("DATA_DIR") or "data"
    hr_chat_id_value = env_values.get("HR_CHAT_ID") or os.getenv("HR_CHAT_ID")
    google_service_account_value = (
        env_values.get("GOOGLE_SERVICE_ACCOUNT_FILE") or os.getenv("GOOGLE_SERVICE_ACCOUNT_FILE")
    )
    google_spreadsheet_id_value = env_values.get("GOOGLE_SPREADSHEET_ID") or os.getenv("GOOGLE_SPREADSHEET_ID")
    poll_timeout_value = env_values.get("POLL_TIMEOUT") or os.getenv("POLL_TIMEOUT") or "30"
    retry_delay_value = env_values.get("RETRY_DELAY_SECONDS") or os.getenv("RETRY_DELAY_SECONDS") or "5"

    return Config(
        telegram_token=telegram_token,
        data_dir=Path(data_dir_value),
        hr_chat_id=int(hr_chat_id_value) if hr_chat_id_value else None,
        google_service_account_file=Path(google_service_account_value) if google_service_account_value else None,
        google_spreadsheet_id=google_spreadsheet_id_value or None,
        poll_timeout=int(poll_timeout_value),
        retry_delay_seconds=int(retry_delay_value),
    )


def _read_env_file(path: Path) -> dict[str, str]:
    if not path.exists():
        return {}

    values: dict[str, str] = {}
    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        values[key.strip()] = value.strip().strip('"').strip("'")
    return values
