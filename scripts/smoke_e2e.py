"""Live HTTP-only end-to-end smoke test (zero DB seeding, zero direct function calls).

Usage:
    python scripts/smoke_e2e.py /path/to/clip.mp4 [--api-url http://127.0.0.1:8000] [--otp-log path]

Requires running:
    - FastAPI API (uvicorn app.main:app)
    - Outbox dispatcher (python -m worker.dispatcher)
    - arq media worker (arq worker.arq_app.MediaWorkerSettings)
    - arq render worker (arq worker.arq_app.RenderWorkerSettings)
"""
from __future__ import annotations

import argparse
import json
import random
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
import uuid
from pathlib import Path
from typing import Any

_OTP_RE = re.compile(r"DEV_CONSOLE_SMS.*code=(\d{6})")


def _http_json(
    method: str,
    url: str,
    *,
    body: dict[str, Any] | None = None,
    headers: dict[str, str] | None = None,
    timeout: float = 30.0,
) -> tuple[int, dict[str, Any]]:
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req_headers = {"Accept": "application/json"}
    if body is not None:
        req_headers["Content-Type"] = "application/json"
    if headers:
        req_headers.update(headers)
    req = urllib.request.Request(url, data=data, headers=req_headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            raw = resp.read().decode("utf-8")
            return resp.status, json.loads(raw) if raw else {}
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", errors="ignore")
        raise RuntimeError(f"{method} {url} -> HTTP {exc.code}: {raw}") from exc


def _http_put_file(url: str, path: Path, content_type: str, timeout: float = 120.0) -> tuple[int, str]:
    data = path.read_bytes()
    req = urllib.request.Request(
        url,
        data=data,
        headers={"Content-Type": content_type, "Content-Length": str(len(data))},
        method="PUT",
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        etag = resp.headers.get("ETag") or '"part1"'
        return resp.status, etag


def _http_download(url: str, dest: Path, timeout: float = 120.0) -> int:
    with urllib.request.urlopen(url, timeout=timeout) as resp:
        content = resp.read()
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(content)
    return len(content)


def _read_latest_otp(otp_log: Path, min_offset: int, timeout_s: float = 15.0) -> str:
    deadline = time.monotonic() + timeout_s
    while time.monotonic() < deadline:
        if otp_log.exists():
            with otp_log.open("rb") as fh:
                fh.seek(0)
                prefix = fh.read(2)
                fh.seek(min_offset)
                raw = fh.read()
            if prefix in (b"\xff\xfe", b"\xfe\xff"):
                text = raw.decode("utf-16-le" if prefix == b"\xff\xfe" else "utf-16-be", errors="ignore")
            else:
                text = raw.decode("utf-8", errors="ignore")
            matches = _OTP_RE.findall(text)
            if matches:
                return matches[-1]
        time.sleep(0.5)
    raise RuntimeError(f"Timed out waiting for DEV_CONSOLE_SMS OTP in {otp_log}")


def _guess_mime(video_path: Path) -> str:
    ext = video_path.suffix.lower()
    if ext == ".mov":
        return "video/quicktime"
    if ext == ".webm":
        return "video/webm"
    return "video/mp4"


def run_smoke(
    video_path: Path,
    *,
    api_url: str,
    otp_log: Path | None,
    otp_code: str | None,
    output_path: Path,
    render_timeout_s: float,
) -> int:
    if not video_path.exists() or not video_path.is_file():
        print(f"ERROR: video file not found: {video_path}", file=sys.stderr)
        return 2

    base = api_url.rstrip("/")
    st, ready = _http_json("GET", f"{base}/ready")
    print(f"0. GET /ready -> {st} {json.dumps(ready)}")
    if st != 200:
        raise RuntimeError(f"API not ready: {ready}")

    phone = f"+91989900{random.randint(1000, 9999)}"
    log_offset = otp_log.stat().st_size if (otp_log and otp_log.exists()) else 0
    st, otp_req = _http_json("POST", f"{base}/auth/otp/request", body={"phone_e164": phone})
    print(f"1. POST /auth/otp/request -> {st} {json.dumps(otp_req)}")

    if otp_code:
        code = otp_code
    elif otp_log is not None:
        code = _read_latest_otp(otp_log, log_offset)
        print("   RECEIVED_OTP_VIA_WORKER=True")
    else:
        code = input("Enter 6-digit OTP printed by media worker console: ").strip()

    st, ver = _http_json(
        "POST",
        f"{base}/auth/otp/verify",
        body={"phone_e164": phone, "code": code, "device": "smoke-e2e"},
    )
    print(f"2. POST /auth/otp/verify -> {st} is_new_user={ver['is_new_user']} expires_in={ver['expires_in_seconds']}")
    auth_headers = {"Authorization": f"Bearer {ver['access_token']}"}

    st, biz = _http_json(
        "POST",
        f"{base}/businesses",
        headers=auth_headers,
        body={"name": "Smoke E2E Studio", "category": "flour_mill", "language_default": "en", "city": "Surat"},
    )
    biz_id = biz["id"]
    print(f"3. POST /businesses -> {st} business_id={biz_id} role={biz['role']}")
    biz_headers = {**auth_headers, "X-Business-Id": biz_id}

    size_bytes = video_path.stat().st_size
    mime = _guess_mime(video_path)
    st, up = _http_json(
        "POST",
        f"{base}/assets/uploads",
        headers=biz_headers,
        body={"kind": "source_video", "mime": mime, "bytes": size_bytes},
    )
    asset_id = up["asset_id"]
    print(f"4. POST /assets/uploads -> {st} asset_id={asset_id} parts={len(up['parts'])} expires_in={up['expires_in_seconds']}")

    # Support single-part and multi-part presigned uploads.
    completed_parts: list[dict[str, Any]] = []
    part_size = int(up.get("part_size_bytes") or size_bytes)
    with video_path.open("rb") as fh:
        for part in up["parts"]:
            chunk = fh.read(part_size)
            tmp_part = output_path.parent / f".part_{part['part_number']}"
            tmp_part.parent.mkdir(parents=True, exist_ok=True)
            tmp_part.write_bytes(chunk)
            try:
                put_st, etag = _http_put_file(part["url"], tmp_part, mime)
            finally:
                tmp_part.unlink(missing_ok=True)
            print(f"5. PUT part {part['part_number']} -> {put_st} ETag={etag}")
            completed_parts.append({"part_number": part["part_number"], "etag": etag})

    st, comp = _http_json(
        "POST",
        f"{base}/assets/uploads/{asset_id}/complete",
        headers=biz_headers,
        body={"upload_id": up["upload_id"], "parts": completed_parts},
    )
    print(f"6. POST /assets/uploads/{asset_id}/complete -> {st} {json.dumps(comp)}")

    # Poll until media worker verifies size, magic bytes, and ffprobe.
    verified_asset: dict[str, Any] | None = None
    verify_deadline = time.monotonic() + 60.0
    while time.monotonic() < verify_deadline:
        time.sleep(0.5)
        _, asset_list = _http_json("GET", f"{base}/assets?kind=source_video", headers=biz_headers)
        verified_asset = next((a for a in asset_list.get("items", []) if a["id"] == asset_id), None)
        if verified_asset and verified_asset["status"] != "uploading":
            break
    if not verified_asset or verified_asset["status"] != "ready":
        raise RuntimeError(f"Uploaded asset did not reach ready: {verified_asset}")
    print(
        f"7. Asset verified -> status={verified_asset['status']} "
        f"width={verified_asset['width']} height={verified_asset['height']} "
        f"duration_ms={verified_asset['duration_ms']} bytes={verified_asset['bytes']}"
    )

    clip_duration_ms = max(1000, min(180_000, int(verified_asset["duration_ms"])))
    st, proj = _http_json(
        "POST",
        f"{base}/projects",
        headers=biz_headers,
        body={
            "title": "Smoke E2E Reel",
            "edl": {
                "schema_version": "1.0",
                "video_clips": [
                    {
                        "id": "c1",
                        "source_asset_id": asset_id,
                        "in_ms": 0,
                        "out_ms": clip_duration_ms,
                        "speed": 1.0,
                        "crop_keyframes": [],
                    }
                ],
                "captions": {"language": "en", "style_preset": "kesar", "words": []},
                "audio": {"eq_preset": "voice_clarity", "ducking_enabled": False},
                "overlays": {
                    "logo_position": "none",
                    "tailored_for_mark": {"enabled": True, "text": "Tailored for Smoke Test", "preview_only": True},
                },
                "output": {"aspect_ratio": "9:16", "width": 1080, "height": 1920, "fps": 30, "watermark_free": False},
            },
        },
    )
    project_id = proj["project_id"]
    print(f"8. POST /projects -> {st} project_id={project_id} edl_version={proj['edl_version']}")

    t_render_start = time.monotonic()
    st, gen = _http_json(
        "POST",
        f"{base}/projects/{project_id}/generate",
        headers=biz_headers,
        body={"idempotency_key": f"smoke-{uuid.uuid4().hex[:16]}", "options": {"reel_9_16": True}},
    )
    job_id = gen["job_id"]
    print(f"9. POST /projects/{project_id}/generate -> {st} job_id={job_id} state={gen['state']} outputs={len(gen['outputs'])}")

    job: dict[str, Any] = {}
    poll_idx = 0
    deadline = time.monotonic() + render_timeout_s
    while time.monotonic() < deadline:
        time.sleep(1.0)
        _, job = _http_json("GET", f"{base}/jobs/{job_id}", headers=biz_headers)
        print(f"   poll={poll_idx} state={job['state']} pct={job['progress_pct']} stage={job['stage']} err={job['error_code']}")
        poll_idx += 1
        if job["state"] in ("done", "failed", "cancelled", "partial"):
            break
    render_elapsed_s = time.monotonic() - t_render_start
    if job.get("state") != "done":
        raise RuntimeError(f"Render job failed: {job}")
    print(f"10. Render complete in {render_elapsed_s:.2f}s (target < 120.00s for 30s reel)")

    _, exports = _http_json("GET", f"{base}/assets?kind=export", headers=biz_headers)
    export_asset = next(iter(exports.get("items", [])), None)
    if not export_asset:
        raise RuntimeError("No export asset returned by GET /assets?kind=export")
    _, signed = _http_json("GET", f"{base}/assets/{export_asset['id']}/url", headers=biz_headers)
    downloaded_bytes = _http_download(signed["url"], output_path)
    print(f"11. Downloaded export -> asset_id={export_asset['id']} bytes={downloaded_bytes} path={output_path}")

    ffprobe_bin = shutil.which("ffprobe")
    if ffprobe_bin:
        probe = subprocess.run(
            [
                ffprobe_bin, "-v", "error",
                "-show_entries", "stream=codec_name,profile,width,height,r_frame_rate",
                "-show_entries", "format=duration,size",
                "-of", "default=noprint_wrappers=1",
                str(output_path),
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        print("12. ffprobe output:")
        print(probe.stdout.strip())
    return 0


def main() -> None:
    parser = argparse.ArgumentParser(description="Live HTTP-only ReelVani end-to-end smoke test")
    parser.add_argument("video", type=Path, help="Full path to source video file")
    parser.add_argument("--api-url", default="http://127.0.0.1:8000", help="Base URL of running API")
    parser.add_argument("--otp-log", type=Path, default=None, help="Path to media worker log for DEV_CONSOLE_SMS OTP")
    parser.add_argument("--otp-code", default=None, help="Explicit 6-digit OTP code (optional)")
    parser.add_argument("--output", type=Path, default=Path("smoke_downloaded_export.mp4"), help="Output MP4 path")
    parser.add_argument("--render-timeout", type=float, default=180.0, help="Max seconds to wait for render")
    args = parser.parse_args()
    raise SystemExit(
        run_smoke(
            args.video,
            api_url=args.api_url,
            otp_log=args.otp_log,
            otp_code=args.otp_code,
            output_path=args.output,
            render_timeout_s=args.render_timeout,
        )
    )


if __name__ == "__main__":
    main()
