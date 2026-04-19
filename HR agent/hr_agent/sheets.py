from __future__ import annotations

from pathlib import Path
from typing import Any


class GoogleSheetsExporter:
    def __init__(self, service_account_file: Path, spreadsheet_id: str) -> None:
        from google.oauth2.service_account import Credentials
        from googleapiclient.discovery import build

        scopes = ["https://www.googleapis.com/auth/spreadsheets"]
        credentials = Credentials.from_service_account_file(str(service_account_file), scopes=scopes)
        self.service = build("sheets", "v4", credentials=credentials, cache_discovery=False)
        self.spreadsheet_id = spreadsheet_id

    def append_application(self, application: dict[str, Any]) -> None:
        self._ensure_sheet("Applications")
        row = [
            application.get("submitted_at", ""),
            application.get("name", ""),
            application.get("contact", ""),
            application.get("desired_role", ""),
            application.get("experience", ""),
            str(application.get("candidate_user_id", "")),
            application.get("candidate_username", "") or "",
        ]
        self._append_row("Applications!A:G", row)

    def append_interview_request(self, request: dict[str, Any]) -> None:
        self._ensure_sheet("Interviews")
        row = [
            request.get("submitted_at", ""),
            request.get("name", ""),
            request.get("contact", ""),
            request.get("role", ""),
            request.get("preferred_time", ""),
            str(request.get("candidate_user_id", "")),
            request.get("candidate_username", "") or "",
        ]
        self._append_row("Interviews!A:G", row)

    def _ensure_sheet(self, title: str) -> None:
        spreadsheet = self.service.spreadsheets().get(spreadsheetId=self.spreadsheet_id).execute()
        sheet_titles = {sheet["properties"]["title"] for sheet in spreadsheet.get("sheets", [])}
        if title in sheet_titles:
            return

        self.service.spreadsheets().batchUpdate(
            spreadsheetId=self.spreadsheet_id,
            body={"requests": [{"addSheet": {"properties": {"title": title}}}]},
        ).execute()
        self._append_row(f"{title}!A1:G1", self._headers_for_sheet(title))

    def _headers_for_sheet(self, title: str) -> list[str]:
        if title == "Applications":
            return ["Submitted At", "Name", "Contact", "Role", "Experience", "User ID", "Username"]
        return ["Submitted At", "Name", "Contact", "Role", "Preferred Time", "User ID", "Username"]

    def _append_row(self, range_name: str, row: list[str]) -> None:
        self.service.spreadsheets().values().append(
            spreadsheetId=self.spreadsheet_id,
            range=range_name,
            valueInputOption="USER_ENTERED",
            insertDataOption="INSERT_ROWS",
            body={"values": [row]},
        ).execute()
