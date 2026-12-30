#!/usr/bin/env python3
"""Export FastAPI OpenAPI schema to packages/shared-contracts/openapi.json."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
API_DIR = ROOT / "apps" / "api"
OUT_FILE = ROOT / "packages" / "shared-contracts" / "openapi.json"

sys.path.insert(0, str(API_DIR))

from app.main import app


def main() -> None:
    schema = app.openapi()
    OUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    OUT_FILE.write_text(json.dumps(schema, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"Wrote {OUT_FILE.relative_to(ROOT)} ({len(schema.get('paths', {}))} paths)")


if __name__ == "__main__":
    main()
