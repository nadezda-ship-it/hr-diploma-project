from __future__ import annotations

import json
from pathlib import Path
from typing import Any


class JsonStorage:
    def __init__(self, data_dir: Path) -> None:
        self.data_dir = data_dir
        self.data_dir.mkdir(parents=True, exist_ok=True)
        self.user_state_file = self.data_dir / "user_state.json"
        self.applications_file = self.data_dir / "applications.json"
        self.interviews_file = self.data_dir / "interviews.json"

    def get_user_state(self, user_id: int) -> dict[str, Any]:
        state = self._read_json(self.user_state_file, default={})
        return state.get(str(user_id), {"stage": "idle", "draft": {}})

    def set_user_state(self, user_id: int, payload: dict[str, Any]) -> None:
        state = self._read_json(self.user_state_file, default={})
        state[str(user_id)] = payload
        self._write_json(self.user_state_file, state)

    def save_application(self, application: dict[str, Any]) -> None:
        applications = self._read_json(self.applications_file, default=[])
        applications.append(application)
        self._write_json(self.applications_file, applications)

    def save_interview_request(self, request: dict[str, Any]) -> None:
        interviews = self._read_json(self.interviews_file, default=[])
        interviews.append(request)
        self._write_json(self.interviews_file, interviews)

    def _read_json(self, path: Path, default: Any) -> Any:
        if not path.exists():
            return default
        try:
            return json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            return default

    def _write_json(self, path: Path, payload: Any) -> None:
        path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
