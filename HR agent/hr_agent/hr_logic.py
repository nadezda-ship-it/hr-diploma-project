from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
from html import escape
from typing import Any

from .sheets import GoogleSheetsExporter
from .storage import JsonStorage
from .telegram_api import TelegramBotApi


BOT_NAME = "Nadya HR Assistant"
COMPANY_NAME = "Nadya Talent Solutions"

VACANCIES = [
    {
        "code": "python_backend",
        "title": "Python Backend Developer",
        "level": "Middle",
        "format": "Full-time, remote",
        "summary": "Разработка внутренних HR и recruiting-сервисов на Python.",
        "highlights": [
            "FastAPI и REST API",
            "SQL, интеграции и автоматизация процессов",
            "Развитие внутренних HR-инструментов компании",
        ],
        "skills": {"python", "api", "sql", "fastapi", "django"},
    },
    {
        "code": "frontend",
        "title": "Frontend Developer",
        "level": "Middle",
        "format": "Hybrid",
        "summary": "Создание интерфейсов для кандидатов и HR-команды.",
        "highlights": [
            "React и TypeScript",
            "Адаптивные интерфейсы для внутренних продуктов",
            "Совместная работа с backend и HR-командой",
        ],
        "skills": {"javascript", "typescript", "react", "css", "frontend"},
    },
    {
        "code": "recruiter",
        "title": "IT Recruiter",
        "level": "Middle/Senior",
        "format": "Full-time",
        "summary": "Полный цикл найма: поиск, интервью, коммуникация с кандидатами.",
        "highlights": [
            "Sourcing и первичная оценка кандидатов",
            "Коммуникация с hiring-менеджерами",
            "Ведение воронки подбора и candidate experience",
        ],
        "skills": {"recruiting", "hr", "sourcing", "interview", "communication"},
    },
]

ACTION_VACANCIES = "menu:vacancies"
ACTION_MATCH = "menu:match"
ACTION_APPLY = "menu:apply"
ACTION_INTERVIEW = "menu:interview"
ACTION_FAQ = "menu:faq"
ACTION_CONTACTS = "menu:contacts"
ACTION_CANCEL = "menu:cancel"

COMMAND_ACTIONS = {
    "/vacancies": ACTION_VACANCIES,
    "/match": ACTION_MATCH,
    "/apply": ACTION_APPLY,
    "/interview": ACTION_INTERVIEW,
    "/faq": ACTION_FAQ,
    "/contacts": ACTION_CONTACTS,
    "/about": "about",
}


@dataclass
class IncomingEvent:
    user_id: int
    chat_id: int
    first_name: str
    username: str | None
    text: str = ""
    callback_data: str | None = None


class HrAgent:
    def __init__(
        self,
        storage: JsonStorage,
        hr_chat_id: int | None = None,
        sheets_exporter: GoogleSheetsExporter | None = None,
    ) -> None:
        self.storage = storage
        self.hr_chat_id = hr_chat_id
        self.sheets_exporter = sheets_exporter

    def handle_update(self, api: TelegramBotApi, update: dict[str, Any]) -> None:
        if callback_query := update.get("callback_query"):
            callback = self._parse_callback(callback_query)
            api.answer_callback_query(callback_query["id"])
            self._handle_event(api, callback)
            return

        message_data = update.get("message")
        if not message_data or "text" not in message_data:
            return

        self._handle_event(api, self._parse_message(message_data))

    def _handle_event(self, api: TelegramBotApi, event: IncomingEvent) -> None:
        action = self._normalize_action(event)
        if action in {"/start", "/menu"}:
            self._reset_state(event.user_id)
            self._send_welcome(api, event.chat_id, event.first_name)
            return

        if action in COMMAND_ACTIONS:
            mapped_action = COMMAND_ACTIONS[action]
            if mapped_action == "about":
                api.send_message(event.chat_id, self._about_text(), reply_markup=self._menu_markup())
                return
            action = mapped_action

        if action in {"/cancel", ACTION_CANCEL, "отменить сценарий"}:
            self._reset_state(event.user_id)
            api.send_message(
                event.chat_id,
                "Текущий сценарий отменён. Выберите следующий шаг в меню ниже.",
                reply_markup=self._menu_markup(),
            )
            return

        state = self.storage.get_user_state(event.user_id)
        if state["stage"] != "idle":
            if action.startswith("menu:"):
                self._reset_state(event.user_id)
            else:
                self._continue_dialog(api, event, state)
                return

        self._handle_menu_action(api, event, action)

    def _parse_message(self, message_data: dict[str, Any]) -> IncomingEvent:
        user = message_data["from"]
        return IncomingEvent(
            user_id=user["id"],
            chat_id=message_data["chat"]["id"],
            text=message_data["text"].strip(),
            first_name=user.get("first_name", "кандидат"),
            username=user.get("username"),
        )

    def _parse_callback(self, callback_query: dict[str, Any]) -> IncomingEvent:
        user = callback_query["from"]
        return IncomingEvent(
            user_id=user["id"],
            chat_id=callback_query["message"]["chat"]["id"],
            first_name=user.get("first_name", "кандидат"),
            username=user.get("username"),
            callback_data=callback_query.get("data"),
        )

    def _normalize_action(self, event: IncomingEvent) -> str:
        if event.callback_data:
            return event.callback_data
        return event.text.strip().lower()

    def _handle_menu_action(self, api: TelegramBotApi, event: IncomingEvent, action: str) -> None:
        if action in {"вакансии", ACTION_VACANCIES}:
            api.send_message(event.chat_id, self._vacancies_text(), reply_markup=self._vacancies_markup())
            return

        if action in {"faq", ACTION_FAQ}:
            api.send_message(event.chat_id, self._faq_text(), reply_markup=self._menu_markup())
            return

        if action in {"контакты", ACTION_CONTACTS}:
            api.send_message(event.chat_id, self._contacts_text(), reply_markup=self._menu_markup())
            return

        if action in {"подобрать вакансию", ACTION_MATCH}:
            self.storage.set_user_state(
                event.user_id,
                {"stage": "matching_skills", "draft": {"started_at": self._timestamp()}},
            )
            api.send_message(
                event.chat_id,
                (
                    "Напишите ваши ключевые навыки через запятую.\n"
                    "Например: Python, SQL, FastAPI, API."
                ),
                reply_markup=self._cancel_markup(),
            )
            return

        if action in {"оставить отклик", ACTION_APPLY}:
            self.storage.set_user_state(
                event.user_id,
                {"stage": "application_name", "draft": {"started_at": self._timestamp()}},
            )
            api.send_message(
                event.chat_id,
                "Начинаем оформление отклика.\n\nКак вас зовут?",
                reply_markup=self._cancel_markup(),
            )
            return

        if action in {"записаться на интервью", ACTION_INTERVIEW}:
            self.storage.set_user_state(
                event.user_id,
                {"stage": "interview_name", "draft": {"started_at": self._timestamp()}},
            )
            api.send_message(
                event.chat_id,
                "Оформим заявку на интервью.\n\nКак вас зовут?",
                reply_markup=self._cancel_markup(),
            )
            return

        api.send_message(
            event.chat_id,
            (
                f"Я {BOT_NAME}. Нажмите /start, чтобы открыть меню, "
                "или используйте кнопки ниже для выбора сценария."
            ),
            reply_markup=self._menu_markup(),
        )

    def _continue_dialog(self, api: TelegramBotApi, event: IncomingEvent, state: dict[str, Any]) -> None:
        stage = state["stage"]
        draft = state.get("draft", {})

        if stage == "matching_skills":
            matches = self._match_vacancies(event.text)
            self._reset_state(event.user_id)
            api.send_message(event.chat_id, matches, reply_markup=self._menu_markup())
            return

        if stage == "application_name":
            draft["name"] = event.text
            self._save_state(event.user_id, "application_contact", draft)
            api.send_message(
                event.chat_id,
                "Укажите телефон, email или Telegram для связи.",
                reply_markup=self._cancel_markup(),
            )
            return

        if stage == "application_contact":
            draft["contact"] = event.text
            self._save_state(event.user_id, "application_role", draft)
            api.send_message(
                event.chat_id,
                "На какую позицию хотите откликнуться?",
                reply_markup=self._cancel_markup(),
            )
            return

        if stage == "application_role":
            draft["desired_role"] = event.text
            self._save_state(event.user_id, "application_experience", draft)
            api.send_message(
                event.chat_id,
                "Кратко опишите ваш опыт, сильные стороны и стек.",
                reply_markup=self._cancel_markup(),
            )
            return

        if stage == "application_experience":
            draft["experience"] = event.text
            draft["candidate_user_id"] = event.user_id
            draft["candidate_username"] = event.username
            draft["submitted_at"] = self._timestamp()
            self.storage.save_application(draft)
            self._export_application(draft)
            self._notify_hr_about_application(api, draft)
            self._reset_state(event.user_id)
            api.send_message(
                event.chat_id,
                (
                    "<b>Спасибо! Отклик успешно сохранён.</b>\n\n"
                    "HR-команда получила вашу заявку и свяжется с вами по указанным контактам "
                    "после первичной проверки."
                ),
                reply_markup=self._menu_markup(),
            )
            return

        if stage == "interview_name":
            draft["name"] = event.text
            self._save_state(event.user_id, "interview_contact", draft)
            api.send_message(
                event.chat_id,
                "Укажите удобный контакт: телефон, Telegram или email.",
                reply_markup=self._cancel_markup(),
            )
            return

        if stage == "interview_contact":
            draft["contact"] = event.text
            self._save_state(event.user_id, "interview_role", draft)
            api.send_message(
                event.chat_id,
                "На какую вакансию или направление хотите записаться на интервью?",
                reply_markup=self._cancel_markup(),
            )
            return

        if stage == "interview_role":
            draft["role"] = event.text
            self._save_state(event.user_id, "interview_time", draft)
            api.send_message(
                event.chat_id,
                "Когда вам удобно? Напишите день и время в свободной форме.",
                reply_markup=self._cancel_markup(),
            )
            return

        if stage == "interview_time":
            draft["preferred_time"] = event.text
            draft["candidate_user_id"] = event.user_id
            draft["candidate_username"] = event.username
            draft["submitted_at"] = self._timestamp()
            self.storage.save_interview_request(draft)
            self._export_interview_request(draft)
            self._notify_hr_about_interview(api, draft)
            self._reset_state(event.user_id)
            api.send_message(
                event.chat_id,
                (
                    "<b>Запрос на интервью сохранён.</b>\n\n"
                    "HR-команда получила заявку и свяжется с вами для подтверждения времени "
                    "и следующего этапа."
                ),
                reply_markup=self._menu_markup(),
            )
            return

        self._reset_state(event.user_id)
        api.send_message(
            event.chat_id,
            "Состояние диалога сброшено. Выберите нужное действие в меню.",
            reply_markup=self._menu_markup(),
        )

    def _send_welcome(self, api: TelegramBotApi, chat_id: int, first_name: str) -> None:
        safe_name = escape(first_name)
        api.send_message(
            chat_id,
            (
                f"<b>Здравствуйте, {safe_name}!</b>\n\n"
                f"Я <b>{BOT_NAME}</b> компании <b>{COMPANY_NAME}</b>.\n"
                "Помогу ознакомиться с вакансиями, подобрать подходящую роль, "
                "оставить отклик и записаться на интервью.\n\n"
                "Для сброса текущего сценария используйте кнопку «Отменить сценарий» или команду /cancel."
            ),
            reply_markup=self._menu_markup(),
        )

    def _vacancies_text(self) -> str:
        parts = ["<b>Открытые вакансии</b>", "Актуальные позиции для демонстрации работы HR-бота:\n"]
        for vacancy in VACANCIES:
            parts.append(
                (
                    f"<b>{vacancy['title']}</b>\n"
                    f"Уровень: {vacancy['level']}\n"
                    f"Формат: {vacancy['format']}\n"
                    f"{vacancy['summary']}\n"
                    f"Ключевые задачи: {', '.join(vacancy['highlights'])}\n"
                )
            )
        parts.append("Вы можете сразу оставить отклик или запросить интервью.")
        return "\n".join(parts)

    def _faq_text(self) -> str:
        return (
            "<b>FAQ</b>\n"
            "1. Как откликнуться?\n"
            "Нажмите «Оставить отклик» и заполните короткую форму.\n\n"
            "2. Как проходит интервью?\n"
            "Сначала отправляется заявка, затем HR подтверждает удобное время и формат интервью.\n\n"
            "3. Как подобрать вакансию?\n"
            "Нажмите «Подобрать вакансию» и отправьте ваш стек или ключевые навыки.\n\n"
            "4. Что умеет бот?\n"
            "Показывает вакансии, собирает отклики, принимает заявки на интервью и сохраняет данные кандидатов."
        )

    def _contacts_text(self) -> str:
        return (
            "<b>Контакты HR-команды</b>\n"
            f"Компания: {COMPANY_NAME}\n"
            "Email: hr@nadya-talent.demo\n"
            "Telegram: @Nadya_hr_assistant_bot\n"
            "Время ответа HR: Пн-Пт, 10:00-18:00"
        )

    def _about_text(self) -> str:
        return (
            f"<b>{BOT_NAME}</b>\n"
            "Демонстрационный Telegram-бот для автоматизации первичного HR-взаимодействия.\n\n"
            "Возможности:\n"
            "• показ вакансий;\n"
            "• подбор роли по навыкам;\n"
            "• сбор откликов кандидатов;\n"
            "• запись на интервью;\n"
            "• сохранение заявок в локальное хранилище и внешние сервисы."
        )

    def _match_vacancies(self, raw_skills: str) -> str:
        skills = {skill.strip().lower() for skill in raw_skills.split(",") if skill.strip()}
        if not skills:
            return "Я не увидел навыков в сообщении. Попробуйте ещё раз через пункт «Подобрать вакансию»."

        scored: list[tuple[int, dict[str, Any]]] = []
        for vacancy in VACANCIES:
            score = len(skills & vacancy["skills"])
            scored.append((score, vacancy))

        scored.sort(key=lambda item: item[0], reverse=True)
        best_score = scored[0][0]
        if best_score == 0:
            return (
                "Пока нет точного совпадения по стеку.\n\n"
                "Но вы всё равно можете оставить отклик, и HR-команда рассмотрит кандидатуру вручную."
            )

        matches = [item for item in scored if item[0] == best_score]
        lines = ["<b>Подходящие вакансии</b>", "На основе указанных навыков лучше всего подходят:\n"]
        for score, vacancy in matches:
            lines.append(
                (
                    f"<b>{vacancy['title']}</b>\n"
                    f"Совпадений по навыкам: {score}\n"
                    f"Формат: {vacancy['format']}\n"
                    f"{vacancy['summary']}\n"
                )
            )
        lines.append("Если хотите, можно сразу оставить отклик.")
        return "\n".join(lines)

    def _notify_hr_about_application(self, api: TelegramBotApi, draft: dict[str, Any]) -> None:
        if self.hr_chat_id is None:
            return
        text = (
            "<b>Новый отклик</b>\n"
            f"Имя: {escape(draft.get('name', ''))}\n"
            f"Контакт: {escape(draft.get('contact', ''))}\n"
            f"Позиция: {escape(draft.get('desired_role', ''))}\n"
            f"Опыт: {escape(draft.get('experience', ''))}\n"
            f"Telegram: {escape(self._username_text(draft.get('candidate_username')))}\n"
            f"Дата: {escape(draft.get('submitted_at', ''))}"
        )
        api.send_message(self.hr_chat_id, text, reply_markup=self._hr_notification_markup())

    def _notify_hr_about_interview(self, api: TelegramBotApi, draft: dict[str, Any]) -> None:
        if self.hr_chat_id is None:
            return
        text = (
            "<b>Новая заявка на интервью</b>\n"
            f"Имя: {escape(draft.get('name', ''))}\n"
            f"Контакт: {escape(draft.get('contact', ''))}\n"
            f"Направление: {escape(draft.get('role', ''))}\n"
            f"Удобное время: {escape(draft.get('preferred_time', ''))}\n"
            f"Telegram: {escape(self._username_text(draft.get('candidate_username')))}\n"
            f"Дата: {escape(draft.get('submitted_at', ''))}"
        )
        api.send_message(self.hr_chat_id, text, reply_markup=self._hr_notification_markup())

    def _export_application(self, draft: dict[str, Any]) -> None:
        if self.sheets_exporter is None:
            return
        try:
            self.sheets_exporter.append_application(draft)
        except Exception as exc:  # pragma: no cover
            print(f"Google Sheets export failed for application: {exc}")

    def _export_interview_request(self, draft: dict[str, Any]) -> None:
        if self.sheets_exporter is None:
            return
        try:
            self.sheets_exporter.append_interview_request(draft)
        except Exception as exc:  # pragma: no cover
            print(f"Google Sheets export failed for interview request: {exc}")

    def _username_text(self, username: str | None) -> str:
        if username:
            return f"@{username}"
        return "не указан"

    def _save_state(self, user_id: int, stage: str, draft: dict[str, Any]) -> None:
        self.storage.set_user_state(user_id, {"stage": stage, "draft": draft})

    def _reset_state(self, user_id: int) -> None:
        self.storage.set_user_state(user_id, {"stage": "idle", "draft": {}})

    def _menu_markup(self) -> dict[str, Any]:
        return {
            "keyboard": [
                [
                    {"text": "Вакансии"},
                    {"text": "Подобрать вакансию"},
                ],
                [
                    {"text": "Оставить отклик"},
                    {"text": "Записаться на интервью"},
                ],
                [
                    {"text": "FAQ"},
                    {"text": "Контакты"},
                ],
            ],
            "resize_keyboard": True,
        }

    def _vacancies_markup(self) -> dict[str, Any]:
        return self._menu_markup()

    def _cancel_markup(self) -> dict[str, Any]:
        return {
            "keyboard": [[{"text": "Отменить сценарий"}]],
            "resize_keyboard": True,
        }

    def _hr_notification_markup(self) -> dict[str, Any]:
        return {"inline_keyboard": [[{"text": "Открыть меню бота", "callback_data": "/menu"}]]}

    def _timestamp(self) -> str:
        return datetime.now(timezone.utc).isoformat()
