# Presentation Guide

## BotFather setup texts

### Description

Nadya HR Assistant helps candidates view vacancies, choose a suitable role, submit an application, and request an interview in a simple Telegram dialogue.

### About

HR bot for vacancies, applications, and interviews.

### Commands

Use this list in `@BotFather` -> `/setcommands`:

```text
start - Open the main menu
vacancies - Show open positions
match - Match a role by skills
apply - Submit an application
interview - Request an interview
faq - Show FAQ
contacts - Show HR contacts
about - About the project
cancel - Cancel the current scenario
```

## Demo flow for diploma defense

1. Start the bot with `/start`.
2. Open `Вакансии` to demonstrate vacancy cards.
3. Open `Подобрать вакансию` and enter a stack like `Python, SQL, FastAPI`.
4. Open `Оставить отклик` and complete the mini-form.
5. Show saved data in `data/applications.json`.
6. Open `FAQ` and `Контакты` as supporting sections.

## What to say during the demo

- The bot automates the first stage of communication with candidates.
- It reduces repetitive HR work and structures incoming applications.
- It can be extended with Google Sheets, CRM, or HR chat notifications.
- The project demonstrates Telegram Bot API integration, state management, and data persistence.
