from __future__ import annotations

import json
from typing import Any
from urllib import parse, request


class TelegramBotApi:
    def __init__(self, token: str, timeout: int = 30) -> None:
        self.base_url = f"https://api.telegram.org/bot{token}/"
        self.timeout = timeout

    def get_updates(self, offset: int = 0, timeout: int = 30) -> list[dict[str, Any]]:
        payload = {"offset": offset, "timeout": timeout}
        response = self._post("getUpdates", payload)
        return response.get("result", [])

    def delete_webhook(self) -> None:
        self._post("deleteWebhook", {"drop_pending_updates": False})

    def answer_callback_query(self, callback_query_id: str, text: str | None = None) -> None:
        payload: dict[str, Any] = {"callback_query_id": callback_query_id}
        if text:
            payload["text"] = text
        self._post("answerCallbackQuery", payload)

    def send_message(
        self,
        chat_id: int,
        text: str,
        reply_markup: dict[str, Any] | None = None,
    ) -> None:
        payload: dict[str, Any] = {
            "chat_id": chat_id,
            "text": text,
            "parse_mode": "HTML",
        }
        if reply_markup:
            payload["reply_markup"] = reply_markup
        self._post("sendMessage", payload)

    def _post(self, method: str, payload: dict[str, Any]) -> dict[str, Any]:
        encoded = parse.urlencode(self._prepare_payload(payload)).encode("utf-8")
        req = request.Request(
            url=self.base_url + method,
            data=encoded,
            headers={"Content-Type": "application/x-www-form-urlencoded"},
            method="POST",
        )
        with request.urlopen(req, timeout=self.timeout + 10) as response:
            data = json.loads(response.read().decode("utf-8"))
            if not data.get("ok"):
                raise RuntimeError(f"Telegram API error in {method}: {data}")
            return data

    def _prepare_payload(self, payload: dict[str, Any]) -> dict[str, str]:
        prepared: dict[str, str] = {}
        for key, value in payload.items():
            if isinstance(value, (dict, list)):
                prepared[key] = json.dumps(value, ensure_ascii=False)
            else:
                prepared[key] = str(value)
        return prepared
