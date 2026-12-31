"""ETag, cursor pagination, and semver comparison helpers for mobile API readiness."""
from __future__ import annotations

import base64
import hashlib
import json
import uuid
from datetime import UTC, datetime


def compute_etag(payload_bytes: bytes) -> str:
    """Return a strong quoted SHA-256 ETag."""
    digest = hashlib.sha256(payload_bytes).hexdigest()[:24]
    return f'"{digest}"'


def etag_matches(if_none_match: str | None, etag: str) -> bool:
    if not if_none_match:
        return False
    target = etag.strip().removeprefix("W/").strip()
    for part in if_none_match.split(","):
        candidate = part.strip()
        if candidate == "*":
            return True
        if candidate.removeprefix("W/").strip() == target:
            return True
    return False


def encode_cursor(ts: datetime, item_id: uuid.UUID | str) -> str:
    raw = json.dumps({"ts": ts.astimezone(UTC).isoformat(), "id": str(item_id)}).encode("utf-8")
    return base64.urlsafe_b64encode(raw).decode("ascii").rstrip("=")


def decode_cursor(cursor: str) -> tuple[datetime, uuid.UUID] | None:
    try:
        padded = cursor + "=" * (-len(cursor) % 4)
        parsed = json.loads(base64.urlsafe_b64decode(padded.encode("ascii")).decode("utf-8"))
        ts = datetime.fromisoformat(str(parsed["ts"]).replace("Z", "+00:00"))
        if ts.tzinfo is None:
            ts = ts.replace(tzinfo=UTC)
        return ts, uuid.UUID(str(parsed["id"]))
    except Exception:  # noqa: BLE001
        return None


def parse_semver(raw: str) -> tuple[int, int, int] | None:
    parts = raw.strip().lstrip("vV").split(".")
    if not parts or len(parts) > 3:
        return None
    nums: list[int] = []
    for p in parts:
        digits = "".join(ch for ch in p if ch.isdigit())
        if not digits:
            return None
        nums.append(int(digits))
    while len(nums) < 3:
        nums.append(0)
    return nums[0], nums[1], nums[2]


def is_version_below(current: str, minimum: str) -> bool:
    cur = parse_semver(current)
    min_v = parse_semver(minimum)
    if cur is None or min_v is None:
        return False
    return cur < min_v
