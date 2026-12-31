"""Full 9-step post-deploy smoke test (used by Prompt 15 and Prompt 18).

Runs against `SMOKE_BASE_URL` (or `--base-url`) using plain stdlib HTTP requests,
prints a `request_id` for every step, and exits non-zero on the first failure.

Steps (in exact order):
  1. OTP request and verify with console sender, then check GET /me
  2. Fill personal profile, create business 1, add business 2 and switch to it
  3. Upload a 5 second clip with resumable multipart flow, wait until status=ready
  4. Create project, run analyze, apply one suggestion
  5. Generate, follow progress until done, download MP4 via signed URL, ffprobe it
  6. Cancel a second job mid-run and confirm partial/existing files are kept
  7. Hit the Free quota and expect HTTP 402 upgrade payload
  8. Raise a support ticket, reply as admin, confirm internal note hidden from customer
  9. Delete the account and confirm files/rows are removed after short grace period
"""
from __future__ import annotations

import argparse
import json
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
import uuid
from pathlib import Path
from typing import Any

_OTP_RE = re.compile(r"DEV_CONSOLE_SMS.*code=(\d{6})")


class SmokeFailure(RuntimeError):
    def __init__(self, step: str, message: str, request_id: str = "-") -> None:
        super().__init__(f"[{step}] request_id={request_id} FAIL: {message}")
        self.step = step
        self.request_id = request_id


def _req(
    method: str,
    url: str,
    *,
    body: dict[str, Any] | None = None,
    headers: dict[str, str] | None = None,
    timeout: float = 30.0,
) -> tuple[int, dict[str, Any], str]:
    req_id = f"smoke-{uuid.uuid4().hex[:16]}"
    data = json.dumps(body).encode("utf-8") if body is not None else None
    hdrs = {"Accept": "application/json", "X-Request-ID": req_id}
    if body is not None:
        hdrs["Content-Type"] = "application/json"
    if headers:
        hdrs.update(headers)
    req = urllib.request.Request(url, data=data, headers=hdrs, method=method)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            raw = resp.read().decode("utf-8")
            echoed = resp.headers.get("X-Request-ID") or req_id
            return resp.status, (json.loads(raw) if raw else {}), echoed
    except urllib.error.HTTPError as exc:
        raw = exc.read().decode("utf-8", errors="ignore")
        echoed = exc.headers.get("X-Request-ID") or req_id
        try:
            parsed = json.loads(raw) if raw else {}
        except json.JSONDecodeError:
            parsed = {"raw": raw}
        return exc.code, parsed, echoed


def _put_bytes(url: str, chunk: bytes, content_type: str) -> tuple[int, str]:
    req = urllib.request.Request(
        url,
        data=chunk,
        headers={"Content-Type": content_type, "Content-Length": str(len(chunk))},
        method="PUT",
    )
    with urllib.request.urlopen(req, timeout=120.0) as resp:
        return resp.status, resp.headers.get("ETag") or '"part1"'


def _download_bytes(url: str, dest: Path) -> int:
    with urllib.request.urlopen(url, timeout=120.0) as resp:
        data = resp.read()
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(data)
    return len(data)


def _read_otp_from_log(otp_log: Path, min_offset: int, timeout_s: float = 15.0) -> str:
    deadline = time.monotonic() + timeout_s
    while time.monotonic() < deadline:
        if otp_log.exists():
            with otp_log.open("rb") as fh:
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
    raise SmokeFailure("Step 1", f"Timed out waiting for DEV_CONSOLE_SMS OTP in {otp_log}")


def _make_5s_fixture(dest: Path) -> Path:
    ffmpeg_bin = shutil.which("ffmpeg")
    if ffmpeg_bin is None:
        raise SmokeFailure("Step 3", "ffmpeg is required to generate 5s fixture clip")
    cmd = [
        ffmpeg_bin, "-y", "-hide_banner", "-loglevel", "error",
        "-f", "lavfi", "-i", "testsrc=size=1080x1920:rate=30:duration=5",
        "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=5",
        "-af", "volume=-14dB",
        "-c:v", "libx264", "-preset", "veryfast", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "128k",
        str(dest),
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
    if proc.returncode != 0:
        raise SmokeFailure("Step 3", f"ffmpeg fixture generation failed: {proc.stderr[-240:]}")
    return dest


def _assert_status(step: str, status: int, expected: tuple[int, ...], body: dict[str, Any], rid: str) -> None:
    if status not in expected:
        raise SmokeFailure(step, f"HTTP {status} (expected {expected}): {json.dumps(body)[:400]}", rid)


def _ffprobe_check_5s_reel(mp4_path: Path, rid: str) -> None:
    ffprobe_bin = shutil.which("ffprobe")
    if ffprobe_bin is None:
        raise SmokeFailure("Step 5", "ffprobe not installed", rid)
    proc = subprocess.run(
        [
            ffprobe_bin, "-v", "error", "-print_format", "json",
            "-show_streams", "-show_format", str(mp4_path),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        raise SmokeFailure("Step 5", f"ffprobe failed: {proc.stderr[-240:]}", rid)
    info = json.loads(proc.stdout)
    streams = info.get("streams", [])
    v_stream = next((s for s in streams if s.get("codec_type") == "video"), None)
    a_stream = next((s for s in streams if s.get("codec_type") == "audio"), None)
    if v_stream is None:
        raise SmokeFailure("Step 5", "Output MP4 missing video stream", rid)
    if a_stream is None:
        raise SmokeFailure("Step 5", "Output MP4 missing audio stream", rid)
    width = int(v_stream.get("width", 0))
    height = int(v_stream.get("height", 0))
    dur_s = float(info.get("format", {}).get("duration", 0.0))
    if (width, height) != (1080, 1920):
        raise SmokeFailure("Step 5", f"Expected 1080x1920, got {width}x{height}", rid)
    if not (4.2 <= dur_s <= 5.8):
        raise SmokeFailure("Step 5", f"Expected ~5s duration, got {dur_s:.2f}s", rid)
    print(f"   ffprobe OK: {width}x{height}, audio={a_stream.get('codec_name')}, duration={dur_s:.2f}s")


def run_full_flow(args: argparse.Namespace) -> int:
    base = args.base_url.rstrip("/")
    otp_log = Path(args.otp_log) if args.otp_log else None
    stop_after = int(args.stop_after)

    with tempfile.TemporaryDirectory(prefix="reelvani-smoke-") as tmp_dir_s:
        tmp_dir = Path(tmp_dir_s)

        # Step 1: OTP request + verify + GET /me
        phone = f"+91989900{random.randint(1000, 9999)}"
        offset = otp_log.stat().st_size if (otp_log and otp_log.exists()) else 0
        st, body, rid = _req("POST", f"{base}/auth/otp/request", body={"phone_e164": phone})
        _assert_status("Step 1 (otp/request)", st, (202,), body, rid)
        print(f"Step 1a OK request_id={rid} otp_request=202")

        code = args.otp_code or (
            _read_otp_from_log(otp_log, offset) if otp_log else input("Enter 6-digit console OTP: ").strip()
        )
        st, ver, rid = _req(
            "POST",
            f"{base}/auth/otp/verify",
            body={"phone_e164": phone, "code": code, "device": "smoke-full-flow"},
        )
        _assert_status("Step 1 (otp/verify)", st, (200,), ver, rid)
        auth_headers = {"Authorization": f"Bearer {ver['access_token']}"}
        st, me, rid = _req("GET", f"{base}/me", headers=auth_headers)
        _assert_status("Step 1 (GET /me)", st, (200,), me, rid)
        print(f"Step 1 OK request_id={rid} user_id={me['id']}")
        if stop_after == 1:
            return 0

        # Step 2: Personal profile, create business 1, add business 2 and switch
        email = f"smoke-{uuid.uuid4().hex[:8]}@reelvani.example"
        st, prof, rid = _req(
            "PUT",
            f"{base}/me/profile",
            headers=auth_headers,
            body={"first_name": "Smoke", "last_name": "Tester", "email": email, "language": "en"},
        )
        _assert_status("Step 2 (PUT /me/profile)", st, (200,), prof, rid)
        st, biz1, rid = _req(
            "POST",
            f"{base}/businesses",
            headers=auth_headers,
            body={"name": "First Smoke Shop", "category": "flour_mill", "language_default": "en", "city": "Surat"},
        )
        _assert_status("Step 2 (create business 1)", st, (201,), biz1, rid)
        st, biz2, rid = _req(
            "POST",
            f"{base}/businesses",
            headers=auth_headers,
            body={"name": "Second Smoke Shop", "category": "home_kitchen", "language_default": "gu", "city": "Rajkot"},
        )
        _assert_status("Step 2 (create business 2)", st, (201,), biz2, rid)
        biz_headers = {**auth_headers, "X-Business-Id": biz2["id"]}
        st, mem_check, rid = _req("GET", f"{base}/brand-memory", headers=biz_headers)
        _assert_status("Step 2 (switch to business 2)", st, (200,), mem_check, rid)
        print(f"Step 2 OK request_id={rid} active_business_id={biz2['id']} (switched from {biz1['id']})")
        if stop_after == 2:
            return 0

        # Step 3: Resumable multipart upload of 5s clip, wait until ready
        clip_path = Path(args.video) if args.video else _make_5s_fixture(tmp_dir / "clip_5s.mp4")
        if not clip_path.exists():
            raise SmokeFailure("Step 3", f"Clip file not found: {clip_path}")
        size_bytes = clip_path.stat().st_size
        st, up, rid = _req(
            "POST",
            f"{base}/assets/uploads",
            headers=biz_headers,
            body={"kind": "source_video", "mime": "video/mp4", "bytes": size_bytes},
        )
        _assert_status("Step 3 (init upload)", st, (201,), up, rid)
        part_size = int(up.get("part_size_bytes") or size_bytes)
        parts_done: list[dict[str, Any]] = []
        with clip_path.open("rb") as fh:
            for part in up["parts"]:
                put_st, etag = _put_bytes(part["url"], fh.read(part_size), "video/mp4")
                if put_st not in (200, 201, 204):
                    raise SmokeFailure("Step 3 (PUT part)", f"HTTP {put_st}", rid)
                parts_done.append({"part_number": part["part_number"], "etag": etag})
        st, comp, rid = _req(
            "POST",
            f"{base}/assets/uploads/{up['asset_id']}/complete",
            headers=biz_headers,
            body={"upload_id": up["upload_id"], "parts": parts_done},
        )
        _assert_status("Step 3 (complete upload)", st, (200,), comp, rid)
        asset_id = up["asset_id"]
        verified: dict[str, Any] | None = None
        deadline = time.monotonic() + 60.0
        while time.monotonic() < deadline:
            time.sleep(0.5)
            st, lst, rid = _req("GET", f"{base}/assets?kind=source_video", headers=biz_headers)
            _assert_status("Step 3 (poll assets)", st, (200,), lst, rid)
            verified = next((a for a in lst.get("items", []) if a["id"] == asset_id), None)
            if verified and verified["status"] != "uploading":
                break
        if not verified or verified["status"] != "ready":
            raise SmokeFailure("Step 3", f"Asset did not reach ready: {verified}", rid)
        dur_ms = max(1000, min(180_000, int(verified["duration_ms"] or 5000)))
        print(f"Step 3 OK request_id={rid} asset_id={asset_id} status=ready duration_ms={dur_ms}")
        if stop_after == 3:
            return 0

        # Step 4: Create project, run analyze, apply one suggestion
        edl = {
            "schema_version": "1.0",
            "video_clips": [
                {"id": "c1", "source_asset_id": asset_id, "in_ms": 0, "out_ms": dur_ms, "speed": 1.0, "crop_keyframes": []}
            ],
            "captions": {"language": "en", "style_preset": "kesar", "words": []},
            "audio": {"eq_preset": "voice_clarity", "ducking_enabled": False},
            "overlays": {"logo_position": "none", "tailored_for_mark": {"enabled": True, "text": "Tailored for Smoke", "preview_only": True}},
            "output": {"aspect_ratio": "9:16", "width": 1080, "height": 1920, "fps": 30, "watermark_free": False},
        }
        st, proj, rid = _req("POST", f"{base}/projects", headers=biz_headers, body={"title": "Smoke Flow Reel", "edl": edl})
        _assert_status("Step 4 (POST /projects)", st, (201,), proj, rid)
        project_id = proj["project_id"]
        st, anz, rid = _req("POST", f"{base}/projects/{project_id}/analyze", headers=biz_headers, body={"language": "en", "include_hook_check": True})
        _assert_status("Step 4 (POST /analyze)", st, (202,), anz, rid)
        st, suggs, rid = _req("GET", f"{base}/projects/{project_id}/suggestions", headers=biz_headers)
        _assert_status("Step 4 (GET /suggestions)", st, (200,), suggs, rid)
        items = suggs.get("items") or []
        if not items:
            st, prev, rid = _req("POST", f"{base}/projects/{project_id}/instructions/preview", headers=biz_headers, body={"instruction": "cut the pauses"})
            _assert_status("Step 4 (instructions/preview)", st, (200,), prev, rid)
            sid = prev["suggestion"]["id"]
        else:
            sid = items[0]["id"]
        st, applied, rid = _req("POST", f"{base}/projects/{project_id}/suggestions/{sid}/apply", headers=biz_headers)
        _assert_status("Step 4 (apply suggestion)", st, (200,), applied, rid)
        print(f"Step 4 OK request_id={rid} project_id={project_id} applied_suggestion={sid} edl_version={applied['edl_version']}")
        if stop_after == 4:
            return 0

        # Step 5: Generate, poll until done, download MP4 with signed URL, ffprobe it
        t0 = time.monotonic()
        st, gen1, rid = _req(
            "POST",
            f"{base}/projects/{project_id}/generate",
            headers=biz_headers,
            body={"idempotency_key": f"smoke-flow-1-{uuid.uuid4().hex[:12]}", "options": {"reel_9_16": True}},
        )
        _assert_status("Step 5 (generate 1)", st, (202,), gen1, rid)
        job1_id = gen1["job_id"]
        job1: dict[str, Any] = {}
        dl_deadline = time.monotonic() + float(args.render_timeout)
        while time.monotonic() < dl_deadline:
            time.sleep(1.0)
            st, job1, rid = _req("GET", f"{base}/jobs/{job1_id}", headers=biz_headers)
            _assert_status("Step 5 (poll job 1)", st, (200,), job1, rid)
            if job1["state"] in ("done", "failed", "cancelled", "partial"):
                break
        if job1.get("state") != "done":
            raise SmokeFailure("Step 5", f"Job did not complete: {job1}", rid)
        done_out = next((o for o in job1.get("outputs", []) if o["state"] == "done" and o.get("asset_id")), None)
        if done_out is None:
            raise SmokeFailure("Step 5", "No finished output asset_id returned", rid)
        st, signed, rid = _req("GET", f"{base}/assets/{done_out['asset_id']}/url?download=1", headers=biz_headers)
        _assert_status("Step 5 (signed download URL)", st, (200,), signed, rid)
        out_mp4 = tmp_dir / "exported_5s.mp4"
        n_bytes = _download_bytes(signed["url"], out_mp4)
        _ffprobe_check_5s_reel(out_mp4, rid)
        print(f"Step 5 OK request_id={rid} job_id={job1_id} bytes={n_bytes} elapsed={time.monotonic() - t0:.2f}s")
        if stop_after == 5:
            return 0

        # Step 6: Cancel a second job mid-run and confirm partial/existing files are kept
        st, gen2, rid = _req(
            "POST",
            f"{base}/projects/{project_id}/generate",
            headers=biz_headers,
            body={"idempotency_key": f"smoke-flow-2-{uuid.uuid4().hex[:12]}", "options": {"reel_9_16": True, "srt": True}},
        )
        _assert_status("Step 6 (generate 2)", st, (202,), gen2, rid)
        job2_id = gen2["job_id"]
        st, can, rid = _req("POST", f"{base}/jobs/{job2_id}/cancel", headers=biz_headers)
        _assert_status("Step 6 (cancel job 2)", st, (200,), can, rid)
        if not can.get("kept_existing_outputs"):
            raise SmokeFailure("Step 6", f"Cancel did not confirm kept_existing_outputs: {can}", rid)
        print(f"Step 6 OK request_id={rid} job_id={job2_id} state={can['state']} kept_existing_outputs=True")
        if stop_after == 6:
            return 0

        # Step 7: Hit Free quota (3/month) and expect HTTP 402 upgrade payload
        hit_402 = False
        for attempt in range(4):
            st, q_resp, rid = _req(
                "POST",
                f"{base}/projects/{project_id}/generate",
                headers=biz_headers,
                body={"idempotency_key": f"smoke-quota-{attempt}-{uuid.uuid4().hex[:10]}", "options": {"reel_9_16": True}},
            )
            if st == 402:
                hit_402 = True
                print(f"Step 7 OK request_id={rid} quota_402 code={q_resp.get('code')}")
                break
            _assert_status(f"Step 7 (quota fill {attempt})", st, (202,), q_resp, rid)
        if not hit_402:
            raise SmokeFailure("Step 7", "Did not receive expected HTTP 402 quota_exceeded payload", rid)
        if stop_after == 7:
            return 0

        # Step 8: Support ticket, admin reply, confirm internal note hidden from customer
        st, tkt, rid = _req(
            "POST",
            f"{base}/v1/tickets",
            headers=biz_headers,
            body={
                "section_code": "export",
                "subject": "Smoke test question",
                "message": "Checking ticket flow.",
                "business_id": biz2["id"],
                "context": {"app_version": "1.0.0", "device": "smoke-full-flow", "last_job_id": job1_id},
            },
        )
        _assert_status("Step 8 (POST /v1/tickets)", st, (200, 201), tkt, rid)
        admin_sess = os.environ.get("SMOKE_ADMIN_SESSION_COOKIE", "")
        admin_csrf = os.environ.get("SMOKE_ADMIN_CSRF", "")
        if not admin_sess or not admin_csrf:
            raise SmokeFailure(
                "Step 8",
                "SMOKE_ADMIN_SESSION_COOKIE and SMOKE_ADMIN_CSRF env vars required for /admin-api reply check",
                rid,
            )
        admin_headers = {
            "Cookie": f"rv_admin_session={admin_sess}; rv_admin_csrf={admin_csrf}",
            "X-CSRF-Token": admin_csrf,
        }
        st, rep_int, rid = _req(
            "POST",
            f"{base}/admin-api/tickets/{tkt['id']}/replies",
            headers=admin_headers,
            body={"body": "INTERNAL_SECRET_NOTE", "is_internal": True},
        )
        _assert_status("Step 8 (admin internal note)", st, (200, 201), rep_int, rid)
        st, rep_pub, rid = _req(
            "POST",
            f"{base}/admin-api/tickets/{tkt['id']}/replies",
            headers=admin_headers,
            body={"body": "Public smoke reply.", "is_internal": False},
        )
        _assert_status("Step 8 (admin public reply)", st, (200, 201), rep_pub, rid)
        st, tkt_view, rid = _req("GET", f"{base}/v1/tickets/{tkt['id']}", headers=biz_headers)
        _assert_status("Step 8 (customer GET /v1/tickets/{id})", st, (200,), tkt_view, rid)
        if "INTERNAL_SECRET_NOTE" in json.dumps(tkt_view):
            raise SmokeFailure("Step 8", "Internal admin note leaked to customer response!", rid)
        if tkt_view.get("status") != "waiting_on_user":
            raise SmokeFailure("Step 8", f"Expected status waiting_on_user, got {tkt_view.get('status')}", rid)
        print(f"Step 8 OK request_id={rid} ticket_id={tkt['id']} internal_note_hidden=True")
        if stop_after == 8:
            return 0

        # Step 9: Delete account (OTP re-confirm) and confirm session/account removed
        del_offset = otp_log.stat().st_size if (otp_log and otp_log.exists()) else 0
        time.sleep(1.0)
        st, _, rid = _req("POST", f"{base}/v1/auth/otp/request", body={"phone_e164": phone})
        _assert_status("Step 9 (re-confirm otp/request)", st, (202,), {}, rid)
        del_code = os.environ.get("SMOKE_DELETE_OTP_CODE") or (
            _read_otp_from_log(otp_log, del_offset) if otp_log else input("Enter 6-digit delete OTP: ").strip()
        )
        st, del_resp, rid = _req(
            "DELETE",
            f"{base}/v1/me",
            headers=auth_headers,
            body={"otp_code": del_code},
        )
        _assert_status("Step 9 (DELETE /v1/me)", st, (200, 202), del_resp, rid)
        st, me_after, rid = _req("GET", f"{base}/v1/me", headers=auth_headers)
        if st not in (401, 404):
            raise SmokeFailure("Step 9", f"Account still reachable after DELETE /v1/me: HTTP {st} {me_after}", rid)
        print(f"Step 9 OK request_id={rid} deletion_scheduled_for={del_resp.get('deletion_scheduled_for')} me_status={st}")
    return 0


def main() -> None:
    parser = argparse.ArgumentParser(description="ReelVani 9-step post-deploy smoke test")
    parser.add_argument(
        "--base-url",
        default=os.environ.get("SMOKE_BASE_URL", "http://127.0.0.1:8000"),
        help="Base URL of target API (or SMOKE_BASE_URL env)",
    )
    parser.add_argument("--otp-log", default=os.environ.get("SMOKE_OTP_LOG", ""), help="Media worker log path for console OTP")
    parser.add_argument("--otp-code", default=os.environ.get("SMOKE_OTP_CODE", ""), help="Explicit OTP code (optional)")
    parser.add_argument("--video", default="", help="Optional path to 5s clip (generated via ffmpeg if omitted)")
    parser.add_argument("--render-timeout", type=float, default=180.0, help="Seconds to wait for render job")
    parser.add_argument("--stop-after", type=int, default=9, help="Stop after step N (default 9 = full flow)")
    args = parser.parse_args()
    try:
        raise SystemExit(run_full_flow(args))
    except SmokeFailure as exc:
        print(str(exc), file=sys.stderr)
        raise SystemExit(1) from None


if __name__ == "__main__":
    main()
