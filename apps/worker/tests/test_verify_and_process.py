"""Tests for worker verify_and_process magic bytes, FFmpeg arg lists, and image variants."""
from worker.tasks.verify_and_process import (
    IMMUTABLE_CACHE_CONTROL,
    build_ffprobe_args,
    build_image_variant_specs,
    build_proxy_transcode_args,
    build_thumbnail_args,
    build_waveform_args,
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
