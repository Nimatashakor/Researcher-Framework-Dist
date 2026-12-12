from __future__ import annotations

from pathlib import Path
from typing import Any

def evaluate_tool_use(
    raw_or_payload: str | dict[str, Any],
    *,
    cwd: str | Path | None = ...,
) -> tuple[str, str, str, dict[str, Any]]: ...

def main(argv: list[str] | None = ...) -> int: ...
