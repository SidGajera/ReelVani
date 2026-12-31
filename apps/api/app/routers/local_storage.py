"""Local-only signed upload/download routes (active ONLY when STORAGE_DRIVER=local)."""
from __future__ import annotations

import hashlib

from fastapi import APIRouter, Request, Response
from fastapi.responses import FileResponse

from app.core.config import get_settings
from app.core.errors import AppError
from app.services.storage import safe_local_path, verify_local_token

router = APIRouter(prefix="/local-storage", tags=["local-storage"], include_in_schema=False)


def _require_local_driver() -> tuple[str, str]:
    s = get_settings()
    if s.storage_driver != "local":
        raise AppError(404, "not_found", "Not found.")
    return str(s.resolved_media_root), s.jwt_secret or "local-storage-dev-key"


@router.put("/upload/{token}")
async def local_put_upload(token: str, request: Request) -> Response:
    from pathlib import Path

    root_str, secret = _require_local_driver()
    root = Path(root_str)
    # Accept either upload_part or put_object token.
    try:
        data = verify_local_token(token, expected_action="upload_part", secret=secret)
        dest_key = f"{data['k']}.part.{int(data['p'])}"
    except AppError:
        data = verify_local_token(token, expected_action="put_object", secret=secret)
        dest_key = str(data["k"])

    dest = safe_local_path(root, dest_key)
    dest.parent.mkdir(parents=True, exist_ok=True)
    body = await request.body()
    dest.write_bytes(body)
    etag = f'"{hashlib.md5(body, usedforsecurity=False).hexdigest()}"'
    return Response(status_code=200, headers={"ETag": etag})


@router.get("/download/{token}")
async def local_get_download(token: str) -> FileResponse:
    from pathlib import Path

    root_str, secret = _require_local_driver()
    root = Path(root_str)
    data = verify_local_token(token, expected_action="get_object", secret=secret)
    target = safe_local_path(root, str(data["k"]))
    if not target.exists():
        raise AppError(404, "asset_object_missing", "Object not found.")
    dl_name = data.get("dl")
    if isinstance(dl_name, str) and dl_name:
        return FileResponse(path=str(target), filename=dl_name)
    return FileResponse(path=str(target))
