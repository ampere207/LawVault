"""Client for the API's read-only copilot tools. Every call carries the scope token; the API re-checks it."""

from __future__ import annotations

import contextlib
from typing import Protocol

import httpx

from lawvault_ai.copilot.records import Record


class ToolDeniedError(Exception):
    """The API refused (403) or does not know the item in this case (404). Never retried, never widened."""

    def __init__(self, status: int, code: str) -> None:
        super().__init__(code)
        self.status = status
        self.code = code


class Tools(Protocol):
    def call(self, name: str, **args: object) -> list[Record]: ...


class HttpTools:
    def __init__(self, api_url: str, service_token: str, scope_token: str, timeout: float = 20.0) -> None:
        self._client = httpx.Client(
            base_url=f"{api_url.rstrip('/')}/internal/copilot/tools",
            headers={"x-lv-service-token": service_token, "authorization": f"Bearer {scope_token}"},
            timeout=timeout,
        )

    def call(self, name: str, **args: object) -> list[Record]:
        body = {k: v for k, v in args.items() if v is not None}
        r = self._client.post(f"/{name}", json=body)
        if r.status_code in (401, 403, 404):
            code = "DENIED"
            with contextlib.suppress(ValueError):
                code = str(r.json().get("code", code))
            raise ToolDeniedError(r.status_code, code)
        r.raise_for_status()
        return [Record.model_validate(x) for x in r.json().get("records", [])]

    def close(self) -> None:
        self._client.close()
