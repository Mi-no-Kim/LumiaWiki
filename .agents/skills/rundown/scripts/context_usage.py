"""Print the latest context usage recorded for the current local Codex chat."""

import json
import os
from pathlib import Path
from uuid import UUID


def latest_usage() -> tuple[int, int] | None:
    thread_id = str(UUID(os.environ.get("CODEX_THREAD_ID", "")))
    codex_home = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex")
    sessions = codex_home / "sessions"
    rollout = max(
        sessions.glob(f"*/*/*/rollout-*-{thread_id}.jsonl"),
        key=lambda path: path.stat().st_mtime_ns,
        default=None,
    )
    if rollout is None:
        return None

    with rollout.open("rb") as log:
        # Bound reads in long chats and skip the partial line at the start of the tail.
        tail_start = max(0, log.seek(0, os.SEEK_END) - 2 * 1024 * 1024)
        log.seek(tail_start)
        if tail_start:
            log.readline()
        lines = log.read().splitlines()

    for line in reversed(lines):
        if b'"token_count"' not in line:
            continue
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if event.get("type") != "event_msg":
            continue
        payload = event.get("payload") or {}
        if payload.get("type") != "token_count":
            continue
        info = payload.get("info") or {}
        if not info:
            continue

        limit = info.get("model_context_window")
        used = (info.get("last_token_usage") or {}).get("total_tokens")
        if type(limit) is int and type(used) is int and limit > 0 and used > 0:
            return used, limit
        return None
    return None


if __name__ == "__main__":
    try:
        usage = latest_usage()
    except (OSError, ValueError):
        usage = None

    if usage is None:
        print("대화 컨텍스트 사용량 확인 불가")
    else:
        used, limit = usage
        print(f"대화 컨텍스트 약 {used / limit:.0%} 사용 ({used:,}/{limit:,} 토큰)")
