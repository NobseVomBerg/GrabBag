"""Delete nanobot sessions by key prefix, offline (no nanobot process running).

Usage (with nanobot's own interpreter):
    <nanobot>/.venv/Scripts/python.exe -I delete_sessions.py <prefix-or-key> [...] [--idle-minutes N] [--apply]

--idle-minutes N  only sessions whose last activity is at least N minutes ago
--apply           delete; without it the script only lists the matches
"""

from __future__ import annotations

import sys
from datetime import datetime
from pathlib import Path


def _idle_minutes(updated_at: object, now: datetime) -> float:
    if not isinstance(updated_at, str):
        return float("inf")
    try:
        ts = datetime.fromisoformat(updated_at)
    except ValueError:
        return float("inf")
    return (now.timestamp() - ts.timestamp()) / 60


def main(argv: list[str]) -> int:
    apply = "--apply" in argv
    args = [arg for arg in argv if arg != "--apply"]
    min_idle = 0.0
    if "--idle-minutes" in args:
        index = args.index("--idle-minutes")
        min_idle = float(args[index + 1])
        del args[index:index + 2]
    if not args:
        print(__doc__)
        return 2

    from nanobot.session.manager import SessionManager

    manager = SessionManager(Path.home() / ".nanobot" / "workspace")
    now = datetime.now()
    matches = sorted(
        (str(item["key"]), _idle_minutes(item.get("updated_at"), now))
        for item in manager.list_sessions()
        if any(str(item["key"]).startswith(prefix) for prefix in args)
    )
    count = 0
    for key, idle in matches:
        if idle < min_idle:
            print(f"keep {key} (idle {idle:.0f} min)")
            continue
        if apply:
            manager.delete_session(key)
        print(("deleted " if apply else "would delete ") + key)
        count += 1
    print(f"{count} session(s) {'deleted' if apply else 'matched'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
