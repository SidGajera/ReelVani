#!/usr/bin/env python3
"""Reconciles assets rows against files on disk. Exit code 1 on any problem (run in CI and after deploys)."""
import hashlib
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "apps" / "api"))

from app.core.config import get_settings
from app.core.storage_key import InvalidStorageKey, validate_storage_key
from app.db.models import Asset
from app.db.session import SessionLocal
from sqlalchemy import select


def sha256(p: Path) -> str:
    h = hashlib.sha256()
    with p.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    s = get_settings()
    if s.storage_driver != "local":
        print("storage_driver is not local, skipping disk walk")
        return 0
    root = s.resolved_media_root
    problems: list[str] = []
    with SessionLocal() as db:
        rows = db.execute(select(Asset.storage_key, Asset.sha256, Asset.deleted_at)).all()
    keys = set()
    for key, checksum, deleted_at in rows:
        if deleted_at is not None:
            continue
        keys.add(key)
        try:
            validate_storage_key(key)
        except InvalidStorageKey as e:
            problems.append(f"INVALID KEY {key}: {e}")
            continue
        path = root / key
        if not path.is_file():
            problems.append(f"MISSING FILE for row {key}")
        elif checksum and sha256(path) != checksum:
            problems.append(f"CHECKSUM MISMATCH {key}")
    for p in root.rglob("*"):
        if p.is_file() and p.name not in {".gitkeep", "README.md"} and "tmp" not in p.relative_to(root).parts[:1]:
            rel = p.relative_to(root).as_posix()
            if rel not in keys:
                problems.append(f"ORPHAN FILE (no row) {rel}")
    for line in problems:
        print(line)
    print(f"checked {len(rows)} rows, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
