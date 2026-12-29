#!/usr/bin/env python3
"""Reconciles media_assets rows against files on disk. Exit code 1 on any problem (run in CI and after deploys).

Reports: rows with missing files, files with no row, checksum mismatches, invalid keys.
Only walks the disk here (never at request time).
"""
import hashlib
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "apps" / "api"))

from sqlalchemy import select  # noqa: E402

from app.core.config import get_settings  # noqa: E402
from app.core.storage_key import InvalidStorageKey, validate_storage_key  # noqa: E402
from app.db.models import MediaAsset  # noqa: E402
from app.db.session import SessionLocal  # noqa: E402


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
    root = (Path(__file__).resolve().parents[1] / "apps" / "api" / s.media_root).resolve()
    problems: list[str] = []
    with SessionLocal() as db:
        rows = db.execute(select(MediaAsset.storage_key, MediaAsset.checksum_sha256, MediaAsset.status)).all()
    keys = set()
    for key, checksum, status in rows:
        if status == "deleted":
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
