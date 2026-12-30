"""Step 9 worker render tests: real FFmpeg 5s golden-file render, partial failure, cancel, timeout, fair queue."""
from __future__ import annotations

import asyncio
import json
import shutil
import subprocess
from pathlib import Path
from typing import Any

import pytest

from worker.fair_queue import FairRoundRobinQueue, QueueWaitMetrics
from worker.job import JobState
from worker.tasks.audio_filters import is_within_loudness_target, parse_loudnorm_integrated_lufs
from worker.tasks.render import (
    RenderOutputSpec,
    assert_no_tailored_for_in_export,
    build_ass_captions,
    build_render_ffmpeg_args,
    parse_ffmpeg_progress_pct,
    render_job_outputs,
    select_source_storage_key,
)


class _LocalTestStorage:
    def __init__(self, root: Path) -> None:
        self.root = root
        self.uploaded: dict[str, Path] = {}

    async def download_to_path(self, storage_key: str, dest: Path) -> None:
        src = self.root / storage_key
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)

    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int:
        _ = content_type
        dest = self.root / "bucket" / storage_key
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, dest)
        self.uploaded[storage_key] = dest
        return dest.stat().st_size


def test_proxy_guard_and_tailored_for_forbidden() -> None:
    with pytest.raises(ValueError, match="proxy"):
        select_source_storage_key("biz-1/asset-1/proxy.mp4")
    assert select_source_storage_key("biz-1/asset-1/original.mp4") == "biz-1/asset-1/original.mp4"

    with pytest.raises(ValueError, match="Tailored for"):
        assert_no_tailored_for_in_export("Tailored for Gajera Mills")

    with pytest.raises(ValueError, match="Tailored for"):
        build_ass_captions([{"text": "Tailored for Shop", "start_ms": 0, "end_ms": 1000}])


def test_progress_parser_and_fair_round_robin_queue_metrics() -> None:
    assert parse_ffmpeg_progress_pct("out_time_us=2500000", 5000) == 50
    assert parse_ffmpeg_progress_pct("out_time_us=5000000", 5000) == 99
    assert parse_ffmpeg_progress_pct("progress=end", 5000) == 100

    metrics = QueueWaitMetrics()
    q = FairRoundRobinQueue(metrics=metrics)
    q.enqueue("a1", "biz-a", now=10.0)
    q.enqueue("a2", "biz-a", now=11.0)
    q.enqueue("a3", "biz-a", now=12.0)
    q.enqueue("b1", "biz-b", now=13.0)
    q.enqueue("c1", "biz-c", now=14.0)

    order = [item.job_id for item in [q.dequeue(now=20.0 + i) for i in range(5)] if item is not None]
    assert order == ["a1", "b1", "c1", "a2", "a3"]
    snap = metrics.snapshot()
    assert snap["count"] == 5
    assert float(snap["p95_s"]) >= float(snap["avg_s"]) > 0.0


@pytest.mark.asyncio
async def test_golden_file_5s_render_checks_duration_resolution_and_loudness(tmp_path: Path) -> None:
    """Render a real 5-second synthetic 1080x1920 fixture via FFmpeg and probe the output."""
    if shutil.which("ffmpeg") is None or shutil.which("ffprobe") is None:
        pytest.skip("ffmpeg/ffprobe not installed")

    src_key = "biz-1/asset-1/original.mp4"
    src_file = tmp_path / src_key
    src_file.parent.mkdir(parents=True, exist_ok=True)

    # Create a 5s 1080x1920 @ 30fps video + 1kHz sine tone fixture.
    gen_cmd = [
        "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
        "-f", "lavfi", "-i", "color=c=0x1e293b:s=1080x1920:r=30:d=5",
        "-f", "lavfi", "-i", "sine=frequency=1000:sample_rate=48000:duration=5",
        "-af", "volume=-10dB",
        "-c:v", "libx264", "-preset", "ultrafast", "-pix_fmt", "yuv420p",
        "-c:a", "aac", "-b:a", "128k",
        str(src_file),
    ]
    proc = subprocess.run(gen_cmd, capture_output=True, text=True, check=False)  # noqa: S603
    assert proc.returncode == 0, proc.stderr

    storage = _LocalTestStorage(tmp_path)
    edl: dict[str, Any] = {
        "schema_version": "1.0",
        "video_clips": [
            {
                "id": "c1",
                "source_asset_id": "asset-1",
                "in_ms": 0,
                "out_ms": 5000,
                "speed": 1.0,
                "crop_keyframes": [{"at_ms": 0, "scale": 1.05, "x": 0.5, "y": 0.5}],
            }
        ],
        "captions": {
            "language": "en",
            "style_preset": "kesar",
            "words": [
                {"text": "Fresh", "start_ms": 0, "end_ms": 1000},
                {"text": "grain", "start_ms": 1050, "end_ms": 2000},
                {"text": "daily", "start_ms": 2050, "end_ms": 3000},
            ],
        },
        "audio": {"eq_preset": "voice_clarity", "ducking_enabled": False},
        "overlays": {"logo_position": "top_right", "tailored_for_mark": {"enabled": True, "text": "Tailored for Test", "preview_only": True}},
        "output": {"aspect_ratio": "9:16", "width": 1080, "height": 1920, "fps": 30, "watermark_free": False},
    }

    # Double-check filter graph never leaks preview-only "Tailored for".
    built = build_render_ffmpeg_args(
        edl=edl,
        source_paths={"asset-1": src_file},
        output_path=tmp_path / "check.mp4",
        watermark_free=False,
        max_threads=2,
    )
    assert "tailored for" not in " ".join(built).lower()
    assert "Reelvani" in " ".join(built)

    progress_seen: list[int] = []

    async def _on_progress(pct: int, stage: str) -> None:
        _ = stage
        progress_seen.append(pct)

    result = await render_job_outputs(
        job_id="job-golden",
        business_id="biz-1",
        edl=edl,
        source_keys={"asset-1": src_key},
        outputs=[
            RenderOutputSpec(output_id="out-reel", kind="reel_mp4", variant="9:16"),
            RenderOutputSpec(output_id="out-srt", kind="captions_srt", variant="srt"),
        ],
        storage=storage,
        watermark_free=False,
        scratch_root=tmp_path / "scratch",
        max_threads=2,
        timeout_seconds=120.0,
        on_progress=_on_progress,
    )

    assert result.state == JobState.DONE
    assert result.progress_pct == 100
    assert result.scratch_cleaned is True
    assert len(progress_seen) >= 1 and progress_seen[-1] == 100

    reel_out = storage.uploaded["biz-1/job-golden/exports/out-reel.mp4"]
    srt_out = storage.uploaded["biz-1/job-golden/exports/out-srt.srt"]
    assert "tailored for" not in srt_out.read_text(encoding="utf-8").lower()

    # Probe resolution, codec, profile, fps, duration.
    ffprobe_bin = shutil.which("ffprobe")
    assert ffprobe_bin is not None
    probe = subprocess.run(  # noqa: S603
        [
            ffprobe_bin, "-v", "error", "-print_format", "json",
            "-show_streams", "-show_format", str(reel_out),
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    info = json.loads(probe.stdout)
    v_stream = next(s for s in info["streams"] if s["codec_type"] == "video")
    a_stream = next(s for s in info["streams"] if s["codec_type"] == "audio")
    assert v_stream["codec_name"] == "h264"
    assert v_stream["profile"] == "High"
    assert int(v_stream["width"]) == 1080
    assert int(v_stream["height"]) == 1920
    assert v_stream["r_frame_rate"] == "30/1"
    assert a_stream["codec_name"] == "aac"
    duration_s = float(info["format"]["duration"])
    assert 4.75 <= duration_s <= 5.25, f"unexpected duration: {duration_s}"

    # Measure integrated loudness via loudnorm analysis pass.
    ffmpeg_bin = shutil.which("ffmpeg")
    assert ffmpeg_bin is not None
    ln_proc = subprocess.run(  # noqa: S603
        [
            ffmpeg_bin, "-hide_banner", "-i", str(reel_out),
            "-af", "loudnorm=I=-14.0:TP=-1.5:LRA=11.0:print_format=json",
            "-f", "null", "-",
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    measured = parse_loudnorm_integrated_lufs(ln_proc.stderr)
    assert measured is not None, ln_proc.stderr[-300:]
    assert is_within_loudness_target(measured, target_lufs=-14.0, tolerance_lu=1.0), f"loudness={measured}"


@pytest.mark.asyncio
async def test_partial_failure_and_targeted_retry_cleans_scratch(tmp_path: Path) -> None:
    src_key = "biz-1/asset-1/original.mp4"
    src_file = tmp_path / src_key
    src_file.parent.mkdir(parents=True, exist_ok=True)
    src_file.write_bytes(b"fake-video-bytes")
    storage = _LocalTestStorage(tmp_path)

    attempts: dict[str, int] = {}

    async def _flaky_runner(
        spec: RenderOutputSpec,
        scratch_dir: Path,
        source_paths: dict[str, Path],
    ) -> tuple[Path, str]:
        _ = source_paths
        attempts[spec.output_id] = attempts.get(spec.output_id, 0) + 1
        if spec.output_id == "o2" and attempts["o2"] == 1:
            raise RuntimeError("simulated encoder crash")
        out = scratch_dir / f"{spec.output_id}.mp4"
        out.write_bytes(b"rendered-ok")
        return out, "video/mp4"

    specs = [
        RenderOutputSpec(output_id="o1", kind="reel_mp4"),
        RenderOutputSpec(output_id="o2", kind="square_mp4"),
    ]
    res1 = await render_job_outputs(
        job_id="job-partial",
        business_id="biz-1",
        edl={"video_clips": []},
        source_keys={"asset-1": src_key},
        outputs=specs,
        storage=storage,
        scratch_root=tmp_path / "scratch",
        output_runner=_flaky_runner,
    )
    assert res1.state == JobState.PARTIAL
    assert res1.failed_output_ids == ["o2"]
    assert res1.scratch_cleaned is True
    assert "biz-1/job-partial/exports/o1.mp4" in storage.uploaded

    # P1-21 targeted retry: ONLY failed output o2 runs.
    res2 = await render_job_outputs(
        job_id="job-partial",
        business_id="biz-1",
        edl={"video_clips": []},
        source_keys={"asset-1": src_key},
        outputs=specs,
        only_output_ids={"o2"},
        storage=storage,
        scratch_root=tmp_path / "scratch",
        output_runner=_flaky_runner,
    )
    assert res2.state == JobState.DONE
    assert attempts["o1"] == 1  # untouched
    assert attempts["o2"] == 2
    assert res2.scratch_cleaned is True


@pytest.mark.asyncio
async def test_cancel_mid_run_and_timeout_clean_scratch(tmp_path: Path) -> None:
    src_key = "biz-1/asset-1/original.mp4"
    src_file = tmp_path / src_key
    src_file.parent.mkdir(parents=True, exist_ok=True)
    src_file.write_bytes(b"fake-video-bytes")
    storage = _LocalTestStorage(tmp_path)

    step = 0

    async def _is_cancelled() -> bool:
        return step >= 1

    async def _slow_runner(
        spec: RenderOutputSpec,
        scratch_dir: Path,
        source_paths: dict[str, Path],
    ) -> tuple[Path, str]:
        nonlocal step
        _ = source_paths
        step += 1
        out = scratch_dir / f"{spec.output_id}.mp4"
        out.write_bytes(b"done")
        return out, "video/mp4"

    res_cancel = await render_job_outputs(
        job_id="job-cancel",
        business_id="biz-1",
        edl={"video_clips": []},
        source_keys={"asset-1": src_key},
        outputs=[
            RenderOutputSpec(output_id="o1", kind="reel_mp4"),
            RenderOutputSpec(output_id="o2", kind="square_mp4"),
        ],
        storage=storage,
        scratch_root=tmp_path / "scratch",
        is_cancelled=_is_cancelled,
        output_runner=_slow_runner,
    )
    assert res_cancel.state == JobState.CANCELLED
    assert res_cancel.scratch_cleaned is True
    assert "biz-1/job-cancel/exports/o1.mp4" in storage.uploaded
    assert "biz-1/job-cancel/exports/o2.mp4" not in storage.uploaded

    async def _hang_runner(
        spec: RenderOutputSpec,
        scratch_dir: Path,
        source_paths: dict[str, Path],
    ) -> tuple[Path, str]:
        _ = (spec, scratch_dir, source_paths)
        await asyncio.sleep(2.0)
        raise AssertionError("should have timed out")

    async def _run_with_timeout(
        spec: RenderOutputSpec,
        scratch_dir: Path,
        source_paths: dict[str, Path],
    ) -> tuple[Path, str]:
        return await asyncio.wait_for(_hang_runner(spec, scratch_dir, source_paths), timeout=0.05)

    res_timeout = await render_job_outputs(
        job_id="job-timeout",
        business_id="biz-1",
        edl={"video_clips": []},
        source_keys={"asset-1": src_key},
        outputs=[RenderOutputSpec(output_id="o1", kind="reel_mp4")],
        storage=storage,
        scratch_root=tmp_path / "scratch",
        output_runner=_run_with_timeout,
    )
    assert res_timeout.state == JobState.FAILED
    assert res_timeout.outputs[0].error_code == "timeout"
    assert res_timeout.scratch_cleaned is True
