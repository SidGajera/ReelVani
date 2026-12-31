"""Tests for worker verify_and_process magic bytes, FFmpeg arg lists, and image variants."""
from __future__ import annotations

import shutil
import subprocess
from pathlib import Path

import pytest

from worker.tasks.verify_and_process import (
    IMMUTABLE_CACHE_CONTROL,
    TransientVerificationError,
    build_ffprobe_args,
    build_image_variant_specs,
    build_proxy_transcode_args,
    build_thumbnail_args,
    build_waveform_args,
    handle_verify_asset_upload,
    verify_asset_file,
    verify_uploaded_bytes,
)


def test_worker_rejects_renamed_exe_and_accepts_valid_mp4() -> None:
    exe = verify_uploaded_bytes(
        kind="source_video",
        declared_mime="video/mp4",
        actual_bytes=50_000,
        header=b"MZ\x90\x00\x03\x00\x00\x00",
    )
    assert exe.status == "rejected"
    assert exe.reason == "invalid_magic_bytes"

    ok = verify_uploaded_bytes(
        kind="source_video",
        declared_mime="video/mp4",
        actual_bytes=50_000,
        header=b"\x00\x00\x00\x20ftypisom\x00\x00\x02\x00",
        duration_ms=42_000,
    )
    assert ok.status == "ready"
    assert ok.enqueue_proxy is True
    assert ok.enqueue_thumbnail is True
    assert ok.enqueue_waveform is True
    assert ok.enqueue_variants is True


def test_ffmpeg_arg_lists_and_immutable_variants() -> None:
    proxy = build_proxy_transcode_args("scratch/in.mp4", "scratch/proxy.mp4")
    assert proxy[0] == "ffmpeg"
    assert "720:1280" in " ".join(proxy)
    assert "-map_metadata" in proxy and "-1" in proxy
    assert build_ffprobe_args("scratch/in.mp4")[0] == "ffprobe"
    assert build_thumbnail_args("scratch/in.mp4", "scratch/thumb.jpg")[0] == "ffmpeg"
    assert build_waveform_args("scratch/in.mp4", "scratch/wave.f32")[0] == "ffmpeg"

    specs = build_image_variant_specs("biz-1", "asset-1", "abcdef0123456789")
    assert len(specs) == 6 * 3  # 6 widths x (webp, avif, jpg)
    widths = {s.width for s in specs}
    assert widths == {64, 128, 256, 320, 640, 1080}
    assert all(s.cache_control == IMMUTABLE_CACHE_CONTROL for s in specs)


@pytest.mark.asyncio
async def test_verify_asset_file_checks_size_magic_and_ffprobe(tmp_path: Path) -> None:
    ffmpeg_bin = shutil.which("ffmpeg")
    if ffmpeg_bin is None or shutil.which("ffprobe") is None:
        pytest.skip("ffmpeg/ffprobe not installed")

    # 1. Empty file -> rejected.
    empty = tmp_path / "empty.mp4"
    empty.write_bytes(b"")
    r_empty = await verify_asset_file(empty, kind="source_video", declared_mime="video/mp4")
    assert r_empty.status == "rejected" and r_empty.reason == "empty_file"

    # 2. Renamed .exe -> rejected.
    exe = tmp_path / "bad.mp4"
    exe.write_bytes(b"MZ\x90\x00" + b"\x00" * 128)
    r_exe = await verify_asset_file(exe, kind="source_video", declared_mime="video/mp4")
    assert r_exe.status == "rejected" and r_exe.reason == "invalid_magic_bytes"

    # 3. Valid ftyp header but corrupt body failing ffprobe -> rejected.
    corrupt = tmp_path / "corrupt.mp4"
    corrupt.write_bytes(b"\x00\x00\x00\x20ftypisom\x00\x00\x02\x00" + b"GARBAGE" * 64)
    r_corrupt = await verify_asset_file(corrupt, kind="source_video", declared_mime="video/mp4")
    assert r_corrupt.status == "rejected" and r_corrupt.reason == "ffprobe_failed"

    # 4. Real valid 2s MP4 -> ready with probed dimensions, duration_ms, and sha256.
    valid = tmp_path / "valid.mp4"
    proc = subprocess.run(  # noqa: S603
        [
            ffmpeg_bin, "-y", "-hide_banner", "-loglevel", "error",
            "-f", "lavfi", "-i", "color=c=0x111827:s=1080x1920:r=30:d=2",
            "-f", "lavfi", "-i", "sine=frequency=440:sample_rate=48000:duration=2",
            "-c:v", "libx264", "-preset", "ultrafast", "-pix_fmt", "yuv420p",
            "-c:a", "aac", "-b:a", "96k",
            str(valid),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    assert proc.returncode == 0, proc.stderr
    r_ok = await verify_asset_file(
        valid,
        kind="source_video",
        declared_mime="video/mp4",
        declared_bytes=valid.stat().st_size,
    )
    assert r_ok.status == "ready"
    assert r_ok.width == 1080
    assert r_ok.height == 1920
    assert r_ok.duration_ms is not None and 1800 <= r_ok.duration_ms <= 2200
    assert r_ok.sha256 is not None and len(r_ok.sha256) == 64

    # 5. Size mismatch -> rejected.
    r_mismatch = await verify_asset_file(
        valid,
        kind="source_video",
        declared_mime="video/mp4",
        declared_bytes=valid.stat().st_size + 10,
    )
    assert r_mismatch.status == "rejected" and r_mismatch.reason == "size_mismatch"


@pytest.mark.asyncio
async def test_transient_storage_and_ffprobe_errors_retry_instead_of_rejecting(
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    from arq import Retry

    from worker import arq_app

    class _FlakyStorage:
        async def download_to_path(self, storage_key: str, dest: Path) -> None:
            _ = (storage_key, dest)
            raise ConnectionError("temporary object storage timeout")

    # 1. Transient storage error -> retryable=True, NOT rejected.
    res_storage = await handle_verify_asset_upload(
        asset_id="a-retry-1",
        storage_key="biz/a-retry-1/original",
        kind="source_video",
        declared_mime="video/mp4",
        declared_bytes=1024,
        storage=_FlakyStorage(),
        scratch_root=tmp_path / "scratch",
    )
    assert res_storage.status == "retry"
    assert res_storage.retryable is True
    assert res_storage.reason == "storage_transient_error"

    # 2. Transient ffprobe error -> retryable=True, NOT rejected.
    sample = tmp_path / "sample.mp4"
    sample.write_bytes(b"\x00\x00\x00\x20ftypisom\x00\x00\x02\x00" + b"\x00" * 128)

    async def _timeout_probe(_path: Path, timeout_seconds: float = 20.0) -> dict[str, object]:
        _ = timeout_seconds
        raise TransientVerificationError("ffprobe_timeout")

    monkeypatch.setattr("worker.tasks.verify_and_process._run_ffprobe", _timeout_probe)
    res_probe = await verify_asset_file(sample, kind="source_video", declared_mime="video/mp4")
    assert res_probe.status == "retry"
    assert res_probe.retryable is True
    assert res_probe.reason == "ffprobe_timeout"

    # 3. arq run_media_job raises arq.Retry when attempts remain, and fails without rejecting at cap.
    async def _fake_pool(_ctx: dict[str, object]) -> object:
        return object()

    monkeypatch.setattr(arq_app, "_ensure_pg_pool", _fake_pool)
    payload = {
        "business_id": "biz-1",
        "topic": "asset.verify_and_process",
        "job_id": "ev-1",
        "payload": {
            "asset_id": "a-retry-1",
            "storage_key": "biz/a-retry-1/original",
            "kind": "source_video",
            "declared_mime": "video/mp4",
            "declared_bytes": 1024,
        },
    }
    with pytest.raises(Retry):
        await arq_app.run_media_job({"storage": _FlakyStorage(), "job_try": 1}, payload)

    final = await arq_app.run_media_job({"storage": _FlakyStorage(), "job_try": 3}, payload)
    assert final["status"] == "failed"
    assert final["error_code"] == "storage_transient_error"
    assert final["attempts"] == 3

    # 4. Permanent bad file (renamed .exe) MUST still be rejected immediately (retryable=False).
    exe_file = tmp_path / "exe.mp4"
    exe_file.write_bytes(b"MZ\x90\x00" + b"\x00" * 128)
    r_bad = await verify_asset_file(exe_file, kind="source_video", declared_mime="video/mp4")
    assert r_bad.status == "rejected"
    assert r_bad.retryable is False
