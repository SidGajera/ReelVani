"""Step 9 render worker: EDL -> FFmpeg filter graph, -progress parsing, partial outputs, limits.

Rules enforced:
- Downloads original source files to a per-job scratch dir (NEVER /proxy.mp4).
- Arg lists ONLY (never shell=True).
- Single FFmpeg filter graph per video output: cuts, speed, crop/punch-in, libass captions, logo, audio.
- Encoding spec: H.264 High profile, AAC, 1080x1920 (or 1080x1080), 30 fps, +faststart, CRF 20, veryfast.
- Never renders "Tailored for" text in exports. Adds subtle Reelvani mark on Free plan only.
- Independent per-output rendering (partial state + P1-21 targeted retry).
- Strict timeout, POSIX memory limit, thread cap, runaway FFmpeg kill, scratch cleanup in finally.
"""
from __future__ import annotations

import asyncio
import logging
import os
import shutil
import tempfile
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Literal, Protocol

from worker.job import JobEnvelope, JobOutcome, JobState
from worker.tasks.audio_filters import TARGET_LUFS, build_eq_filter, build_loudnorm_filter

log = logging.getLogger("reelvani.worker.render")

OutputKind = Literal[
    "reel_mp4",
    "square_mp4",
    "cover_jpg",
    "captions_srt",
    "audio_mp3",
    "lang_variant",
    "hook_variant",
]

TASK_NAME = "render"

_FORBIDDEN_PREVIEW_PHRASE = "tailored for"
_FREE_PLAN_MARK = "Reelvani"
_FONT_BY_LANG: dict[str, str] = {
    "gu": "Noto Sans Gujarati",
    "hi": "Noto Sans Devanagari",
    "mr": "Noto Sans Devanagari",
    "en": "Plus Jakarta Sans",
}


class RenderStorage(Protocol):
    async def download_to_path(self, storage_key: str, dest: Path) -> None: ...
    async def upload_from_path(self, src: Path, storage_key: str, content_type: str) -> int: ...


@dataclass(frozen=True)
class RenderOutputSpec:
    output_id: str
    kind: OutputKind
    variant: str | None = None


@dataclass(frozen=True)
class RenderOutputResult:
    output_id: str
    kind: OutputKind
    state: str
    storage_key: str | None = None
    bytes_written: int = 0
    error_code: str | None = None


@dataclass(frozen=True)
class RenderJobResult:
    state: str
    progress_pct: int
    outputs: list[RenderOutputResult] = field(default_factory=list)
    failed_output_ids: list[str] = field(default_factory=list)
    scratch_cleaned: bool = True


def select_source_storage_key(storage_key: str) -> str:
    """Enforce rule: render workers always download originals, never proxy files."""
    normalized = storage_key.strip().replace("\\", "/").lower()
    filename = normalized.rsplit("/", 1)[-1]
    if not normalized or filename.startswith("proxy") or "/proxy." in normalized:
        raise ValueError(f"Refusing to render from proxy storage key: {storage_key}")
    return storage_key


def assert_no_tailored_for_in_export(text: str) -> None:
    """Hard product rule: 'Tailored for [Business]' never appears in exported files."""
    if _FORBIDDEN_PREVIEW_PHRASE in text.lower():
        raise ValueError("Forbidden preview-only 'Tailored for' text detected in export payload")


def _escape_ffmpeg_filter_path(path: Path) -> str:
    raw = str(path.resolve()).replace("\\", "/")
    return raw.replace(":", r"\:").replace("'", r"\'")


def _atempo_chain(speed: float) -> str:
    """FFmpeg atempo supports 0.5..2.0 per stage; chain safely for 0.25..4.0."""
    rem = max(0.25, min(4.0, speed))
    stages: list[str] = []
    while rem < 0.5:
        stages.append("atempo=0.5")
        rem /= 0.5
    while rem > 2.0:
        stages.append("atempo=2.0")
        rem /= 2.0
    stages.append(f"atempo={rem:.4f}")
    return ",".join(stages)


def _logo_overlay_coords(position: str) -> str | None:
    mapping = {
        "top_left": "36:36",
        "top_right": "W-w-36:36",
        "bottom_left": "36:H-h-96",
        "bottom_right": "W-w-36:H-h-96",
    }
    return mapping.get(position)


def _format_ass_time(ms: int) -> str:
    total_cs = max(0, ms) // 10
    cs = total_cs % 100
    total_s = total_cs // 100
    s = total_s % 60
    total_m = total_s // 60
    m = total_m % 60
    h = total_m // 60
    return f"{h}:{m:02d}:{s:02d}.{cs:02d}"


def _format_srt_time(ms: int) -> str:
    clamped = max(0, ms)
    hrs, rem = divmod(clamped, 3_600_000)
    mins, rem = divmod(rem, 60_000)
    secs, millis = divmod(rem, 1000)
    return f"{hrs:02d}:{mins:02d}:{secs:02d},{millis:03d}"


def _group_caption_cues(words: list[dict[str, Any]], max_words: int = 4) -> list[tuple[int, int, str]]:
    cues: list[tuple[int, int, str]] = []
    for i in range(0, len(words), max_words):
        chunk = words[i : i + max_words]
        if not chunk:
            continue
        start_ms = int(chunk[0].get("start_ms", 0))
        end_ms = max(start_ms + 100, int(chunk[-1].get("end_ms", start_ms + 400)))
        text = " ".join(str(w.get("text", "")).strip() for w in chunk if str(w.get("text", "")).strip())
        if text:
            assert_no_tailored_for_in_export(text)
            cues.append((start_ms, end_ms, text))
    return cues


def build_ass_captions(
    words: list[dict[str, Any]],
    *,
    language: str = "gu",
    style_preset: str = "clean_bottom",
    width: int = 1080,
    height: int = 1920,
    hook_override_text: str | None = None,
) -> str:
    """Generate ASS subtitle script for libass burn-in (Noto fonts + gold Kesar style)."""
    font_name = _FONT_BY_LANG.get(language, "Plus Jakarta Sans")
    # ASS colours use &HAABBGGRR. Kesar gold #F59E0B -> &H000B9EF5.
    primary_colour = "&H000B9EF5" if style_preset == "kesar" else "&H00FFFFFF"
    outline_colour = "&H00190F0B"
    font_size = 56 if width >= 1080 else 36

    lines = [
        "[Script Info]",
        "ScriptType: v4.00+",
        f"PlayResX: {width}",
        f"PlayResY: {height}",
        "WrapStyle: 0",
        "ScaledBorderAndShadow: yes",
        "",
        "[V4+ Styles]",
        "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding",
        f"Style: Default,{font_name},{font_size},{primary_colour},&H000000FF,{outline_colour},&H64000000,1,0,0,0,100,100,0,0,1,3,1,2,64,64,220,1",
        "",
        "[Events]",
        "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text",
    ]
    if hook_override_text:
        assert_no_tailored_for_in_export(hook_override_text)
        safe = hook_override_text.replace("\n", " ").replace("{", "(").replace("}", ")")
        lines.append(f"Dialogue: 0,0:00:00.00,0:00:02.50,Default,,0,0,0,,{safe}")

    for start_ms, end_ms, text in _group_caption_cues(words):
        safe = text.replace("\n", " ").replace("{", "(").replace("}", ")")
        lines.append(
            f"Dialogue: 0,{_format_ass_time(start_ms)},{_format_ass_time(end_ms)},Default,,0,0,0,,{safe}"
        )
    content = "\n".join(lines) + "\n"
    assert_no_tailored_for_in_export(content)
    return content


def build_srt_from_edl(edl: dict[str, Any]) -> str:
    captions = edl.get("captions", {}) if isinstance(edl.get("captions"), dict) else {}
    words = captions.get("words", []) if isinstance(captions.get("words"), list) else []
    cues = _group_caption_cues(words)
    blocks = [
        f"{idx}\n{_format_srt_time(start)} --> {_format_srt_time(end)}\n{text}"
        for idx, (start, end, text) in enumerate(cues, start=1)
    ]
    out = ("\n\n".join(blocks) + "\n") if blocks else ""
    assert_no_tailored_for_in_export(out)
    return out


def compute_edl_duration_ms(edl: dict[str, Any]) -> int:
    clips = edl.get("video_clips", [])
    if not isinstance(clips, list) or not clips:
        return 0
    total = 0.0
    for clip in clips:
        in_ms = int(clip.get("in_ms", 0))
        out_ms = int(clip.get("out_ms", in_ms))
        speed = max(0.25, min(4.0, float(clip.get("speed", 1.0))))
        if out_ms > in_ms:
            total += (out_ms - in_ms) / speed
    return max(0, int(round(total)))


def parse_ffmpeg_progress_pct(line: str, total_duration_ms: int) -> int | None:
    """Parse ffmpeg -progress key=value lines into clamped 0..100 progress."""
    stripped = line.strip()
    if stripped == "progress=end":
        return 100
    if total_duration_ms <= 0:
        return None
    if stripped.startswith("out_time_us="):
        raw = stripped.split("=", 1)[1].strip()
        if raw.isdigit():
            elapsed_ms = int(raw) / 1000.0
            return max(0, min(99, int((elapsed_ms / total_duration_ms) * 100)))
    if stripped.startswith("out_time_ms="):
        raw = stripped.split("=", 1)[1].strip()
        if raw.isdigit():
            elapsed_ms = int(raw) / 1000.0
            return max(0, min(99, int((elapsed_ms / total_duration_ms) * 100)))
    return None


def _max_punch_in_scale(clip: dict[str, Any]) -> float:
    kfs = clip.get("crop_keyframes", [])
    if not isinstance(kfs, list) or not kfs:
        return 1.0
    scales = [float(k.get("scale", 1.0)) for k in kfs if isinstance(k, dict)]
    return max(1.0, min(2.0, max(scales, default=1.0)))


def build_render_ffmpeg_args(
    *,
    edl: dict[str, Any],
    source_paths: dict[str, Path],
    output_path: Path,
    target_width: int = 1080,
    target_height: int = 1920,
    ass_path: Path | None = None,
    logo_path: Path | None = None,
    music_path: Path | None = None,
    watermark_free: bool = False,
    max_threads: int = 2,
    ffmpeg_bin: str = "ffmpeg",
) -> list[str]:
    """Build ONE FFmpeg arg-list command from the EDL (cuts, speed, crop, libass, logo, audio)."""
    clips = edl.get("video_clips", [])
    if not isinstance(clips, list) or not clips:
        raise ValueError("EDL contains no video_clips to render")

    args: list[str] = [ffmpeg_bin, "-y", "-hide_banner", "-progress", "pipe:1", "-nostats"]
    input_idx_by_asset: dict[str, int] = {}
    ordered_inputs: list[Path] = []
    for clip in clips:
        aid = str(clip["source_asset_id"])
        if aid not in source_paths:
            raise ValueError(f"Missing downloaded source for asset {aid}")
        if aid not in input_idx_by_asset:
            input_idx_by_asset[aid] = len(ordered_inputs)
            ordered_inputs.append(source_paths[aid])

    logo_idx: int | None = None
    if logo_path is not None:
        logo_idx = len(ordered_inputs)
        ordered_inputs.append(logo_path)

    music_idx: int | None = None
    if music_path is not None:
        music_idx = len(ordered_inputs)
        ordered_inputs.append(music_path)

    for p in ordered_inputs:
        args.extend(["-i", str(p)])

    filter_parts: list[str] = []
    concat_inputs: list[str] = []
    for idx, clip in enumerate(clips):
        aid = str(clip["source_asset_id"])
        src_i = input_idx_by_asset[aid]
        start_s = max(0.0, int(clip.get("in_ms", 0)) / 1000.0)
        end_s = max(start_s + 0.05, int(clip.get("out_ms", 1000)) / 1000.0)
        speed = max(0.25, min(4.0, float(clip.get("speed", 1.0))))
        scale_factor = _max_punch_in_scale(clip)
        pre_w = int(round(target_width * scale_factor))
        pre_h = int(round(target_height * scale_factor))
        # Ensure even dimensions for libx264 yuv420p.
        pre_w += pre_w % 2
        pre_h += pre_h % 2

        v_chain = (
            f"[{src_i}:v]trim=start={start_s:.3f}:end={end_s:.3f},"
            f"setpts=(PTS-STARTPTS)/{speed:.4f},"
            f"scale={pre_w}:{pre_h}:force_original_aspect_ratio=increase,"
            f"crop={target_width}:{target_height},fps=30,format=yuv420p[v{idx}]"
        )
        a_chain = (
            f"[{src_i}:a]atrim=start={start_s:.3f}:end={end_s:.3f},"
            f"asetpts=PTS-STARTPTS,{_atempo_chain(speed)}[a{idx}]"
        )
        filter_parts.append(v_chain)
        filter_parts.append(a_chain)
        concat_inputs.append(f"[v{idx}][a{idx}]")

    if len(clips) == 1:
        v_cur = "[v0]"
        a_cur = "[a0]"
    else:
        filter_parts.append(f"{''.join(concat_inputs)}concat=n={len(clips)}:v=1:a=1[vc][ac]")
        v_cur = "[vc]"
        a_cur = "[ac]"

    if ass_path is not None:
        esc_ass = _escape_ffmpeg_filter_path(ass_path)
        filter_parts.append(f"{v_cur}ass='{esc_ass}'[vsub]")
        v_cur = "[vsub]"

    overlays = edl.get("overlays", {}) if isinstance(edl.get("overlays"), dict) else {}
    logo_pos = str(overlays.get("logo_position", "top_right"))
    coords = _logo_overlay_coords(logo_pos)
    if logo_idx is not None and coords is not None:
        filter_parts.append(f"[{logo_idx}:v]scale=140:-1[logo_s]")
        filter_parts.append(f"{v_cur}[logo_s]overlay={coords}[vlogo]")
        v_cur = "[vlogo]"

    if not watermark_free:
        filter_parts.append(
            f"{v_cur}drawtext=text='{_FREE_PLAN_MARK}':x=W-tw-36:y=H-th-48:"
            "fontsize=28:fontcolor=white@0.82:shadowcolor=black@0.6:shadowx=1:shadowy=1[vout]"
        )
    else:
        filter_parts.append(f"{v_cur}null[vout]")

    audio_cfg = edl.get("audio", {}) if isinstance(edl.get("audio"), dict) else {}
    eq_filter = build_eq_filter(str(audio_cfg.get("eq_preset", "voice_clarity")))
    loudnorm = build_loudnorm_filter(target_lufs=TARGET_LUFS)
    if music_idx is not None and bool(audio_cfg.get("ducking_enabled", True)):
        filter_parts.append(f"{a_cur}{eq_filter}[vox]")
        filter_parts.append(
            f"[{music_idx}:a][vox]sidechaincompress=threshold=0.03:ratio=6.0:attack=20:release=250[ducked]"
        )
        filter_parts.append(f"[vox][ducked]amix=inputs=2:duration=first,{loudnorm}[aout]")
    else:
        filter_parts.append(f"{a_cur}{eq_filter},{loudnorm}[aout]")

    graph = ";".join(filter_parts)
    assert_no_tailored_for_in_export(graph)

    args.extend(
        [
            "-filter_complex", graph,
            "-map", "[vout]",
            "-map", "[aout]",
            "-c:v", "libx264",
            "-profile:v", "high",
            "-preset", "veryfast",
            "-crf", "20",
            "-r", "30",
            "-pix_fmt", "yuv420p",
            "-movflags", "+faststart",
            "-c:a", "aac",
            "-b:a", "128k",
            "-ar", "48000",
            "-threads", str(max(1, max_threads)),
            str(output_path),
        ]
    )
    return args


def build_audio_mp3_args(
    *,
    edl: dict[str, Any],
    source_paths: dict[str, Path],
    output_path: Path,
    max_threads: int = 2,
    ffmpeg_bin: str = "ffmpeg",
) -> list[str]:
    clips = edl.get("video_clips", [])
    if not isinstance(clips, list) or not clips:
        raise ValueError("EDL contains no video_clips for MP3 export")
    src = source_paths[str(clips[0]["source_asset_id"])]
    audio_cfg = edl.get("audio", {}) if isinstance(edl.get("audio"), dict) else {}
    eq_filter = build_eq_filter(str(audio_cfg.get("eq_preset", "voice_clarity")))
    loudnorm = build_loudnorm_filter(target_lufs=TARGET_LUFS)
    return [
        ffmpeg_bin,
        "-y",
        "-hide_banner",
        "-i", str(src),
        "-vn",
        "-af", f"{eq_filter},{loudnorm}",
        "-c:a", "libmp3lame",
        "-b:a", "128k",
        "-threads", str(max(1, max_threads)),
        str(output_path),
    ]


def build_cover_jpg_args(
    *,
    source_video: Path,
    output_path: Path,
    logo_path: Path | None = None,
    seek_seconds: float = 0.5,
    ffmpeg_bin: str = "ffmpeg",
) -> list[str]:
    args = [ffmpeg_bin, "-y", "-hide_banner", "-ss", f"{max(0.0, seek_seconds):.2f}", "-i", str(source_video)]
    if logo_path is not None:
        args.extend(
            [
                "-i", str(logo_path),
                "-filter_complex", "[0:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920[bg];[1:v]scale=160:-1[lg];[bg][lg]overlay=W-w-48:48[out]",
                "-map", "[out]",
            ]
        )
    else:
        args.extend(["-vf", "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920"])
    args.extend(["-frames:v", "1", "-q:v", "3", str(output_path)])
    return args


def _make_preexec_memory_limiter(memory_limit_mb: int) -> Callable[[], None] | None:
    if os.name == "nt":
        return None
    limit_bytes = max(256, memory_limit_mb) * 1024 * 1024

    def _limit() -> None:
        import resource

        setrlimit = getattr(resource, "setrlimit", None)
        rlimit_as = getattr(resource, "RLIMIT_AS", None)
        if setrlimit is not None and rlimit_as is not None:
            setrlimit(rlimit_as, (limit_bytes, limit_bytes))

    return _limit


async def _terminate_process(proc: asyncio.subprocess.Process) -> None:
    if proc.returncode is not None:
        return
    try:
        proc.terminate()
        await asyncio.wait_for(proc.wait(), timeout=3.0)
    except (TimeoutError, ProcessLookupError):
        try:
            proc.kill()
            await proc.wait()
        except ProcessLookupError:
            pass


async def run_ffmpeg_with_limits(
    args: list[str],
    *,
    total_duration_ms: int,
    timeout_seconds: float = 180.0,
    memory_limit_mb: int = 1024,
    is_cancelled: Callable[[], Awaitable[bool]] | None = None,
    on_progress: Callable[[int], Awaitable[None]] | None = None,
) -> tuple[int, str]:
    """Execute FFmpeg arg list with timeout, POSIX memory limit, progress parsing, and cancel kill."""
    preexec = _make_preexec_memory_limiter(memory_limit_mb)
    kwargs: dict[str, Any] = {
        "stdout": asyncio.subprocess.PIPE,
        "stderr": asyncio.subprocess.PIPE,
    }
    if preexec is not None:
        kwargs["preexec_fn"] = preexec

    proc = await asyncio.create_subprocess_exec(*args, **kwargs)
    last_pct = -1

    async def _pump_progress() -> None:
        nonlocal last_pct
        if proc.stdout is None:
            return
        while True:
            raw = await proc.stdout.readline()
            if not raw:
                break
            if is_cancelled is not None and await is_cancelled():
                await _terminate_process(proc)
                raise asyncio.CancelledError("Render cancelled mid-run")
            pct = parse_ffmpeg_progress_pct(raw.decode("utf-8", errors="ignore"), total_duration_ms)
            if pct is not None and pct != last_pct:
                last_pct = pct
                if on_progress is not None:
                    await on_progress(pct)

    async def _wait_all() -> bytes:
        _, stderr_bytes = await asyncio.gather(_pump_progress(), proc.stderr.read() if proc.stderr else asyncio.sleep(0, result=b""))
        await proc.wait()
        return stderr_bytes if isinstance(stderr_bytes, bytes) else b""

    try:
        stderr_bytes = await asyncio.wait_for(_wait_all(), timeout=timeout_seconds)
    except (TimeoutError, asyncio.CancelledError):
        await _terminate_process(proc)
        raise

    return proc.returncode or 0, stderr_bytes.decode("utf-8", errors="ignore")


async def render_job_outputs(
    *,
    job_id: str,
    business_id: str,
    edl: dict[str, Any],
    source_keys: dict[str, str],
    outputs: list[RenderOutputSpec],
    storage: RenderStorage,
    watermark_free: bool = False,
    logo_storage_key: str | None = None,
    music_storage_key: str | None = None,
    only_output_ids: set[str] | None = None,
    scratch_root: Path | None = None,
    max_threads: int = 2,
    timeout_seconds: float = 180.0,
    memory_limit_mb: int = 1024,
    is_cancelled: Callable[[], Awaitable[bool]] | None = None,
    on_progress: Callable[[int, str], Awaitable[None]] | None = None,
    output_runner: Callable[[RenderOutputSpec, Path, dict[str, Path]], Awaitable[tuple[Path, str]]] | None = None,
) -> RenderJobResult:
    """Render each requested output independently into scratch, upload exports, and always clean scratch."""
    base_dir = scratch_root or Path(tempfile.gettempdir())
    scratch_dir = base_dir / f"reelvani-render-{job_id}"
    scratch_dir.mkdir(parents=True, exist_ok=True)
    selected = [o for o in outputs if (only_output_ids is None or o.output_id in only_output_ids)]
    results: list[RenderOutputResult] = []
    failed_ids: list[str] = []
    cancelled = False
    total_ms = compute_edl_duration_ms(edl)

    try:
        # 1. Download original sources only (never proxy).
        source_paths: dict[str, Path] = {}
        for aid, key in source_keys.items():
            safe_key = select_source_storage_key(key)
            dest = scratch_dir / f"src-{aid}{Path(safe_key).suffix or '.mp4'}"
            await storage.download_to_path(safe_key, dest)
            source_paths[aid] = dest

        logo_path: Path | None = None
        if logo_storage_key:
            logo_path = scratch_dir / f"logo{Path(logo_storage_key).suffix or '.png'}"
            await storage.download_to_path(logo_storage_key, logo_path)

        music_path: Path | None = None
        if music_storage_key:
            music_path = scratch_dir / f"music{Path(music_storage_key).suffix or '.mp3'}"
            await storage.download_to_path(music_storage_key, music_path)

        captions = edl.get("captions", {}) if isinstance(edl.get("captions"), dict) else {}
        words = captions.get("words", []) if isinstance(captions.get("words"), list) else []
        style_preset = str(captions.get("style_preset", "clean_bottom"))
        base_lang = str(captions.get("language", "gu"))

        # 2. Render each output independently (partial success safe).
        total_outputs = max(1, len(selected))
        for idx, spec in enumerate(selected):
            if is_cancelled is not None and await is_cancelled():
                cancelled = True
                results.append(RenderOutputResult(output_id=spec.output_id, kind=spec.kind, state=JobState.CANCELLED))
                continue

            try:
                if output_runner is not None:
                    out_file, mime = await output_runner(spec, scratch_dir, source_paths)
                else:
                    out_file, mime = await _render_single_output(
                        spec=spec,
                        edl=edl,
                        scratch_dir=scratch_dir,
                        source_paths=source_paths,
                        logo_path=logo_path,
                        music_path=music_path,
                        words=words,
                        style_preset=style_preset,
                        base_lang=base_lang,
                        watermark_free=watermark_free,
                        max_threads=max_threads,
                        timeout_seconds=timeout_seconds,
                        memory_limit_mb=memory_limit_mb,
                        total_ms=total_ms,
                        is_cancelled=is_cancelled,
                        on_progress=on_progress,
                        output_index=idx,
                        total_outputs=total_outputs,
                    )
                ext = out_file.suffix or ".bin"
                export_key = f"{business_id}/{job_id}/exports/{spec.output_id}{ext}"
                size_bytes = await storage.upload_from_path(out_file, export_key, mime)
                results.append(
                    RenderOutputResult(
                        output_id=spec.output_id,
                        kind=spec.kind,
                        state=JobState.DONE,
                        storage_key=export_key,
                        bytes_written=size_bytes,
                    )
                )
            except asyncio.CancelledError:
                cancelled = True
                results.append(RenderOutputResult(output_id=spec.output_id, kind=spec.kind, state=JobState.CANCELLED))
            except TimeoutError:
                log.warning("render output timed out", extra={"job_id": job_id, "output_id": spec.output_id})
                failed_ids.append(spec.output_id)
                results.append(
                    RenderOutputResult(
                        output_id=spec.output_id,
                        kind=spec.kind,
                        state=JobState.FAILED,
                        error_code="timeout",
                    )
                )
            except Exception as exc:
                log.warning(
                    "render output failed",
                    extra={"job_id": job_id, "output_id": spec.output_id, "error_class": type(exc).__name__},
                )
                failed_ids.append(spec.output_id)
                results.append(
                    RenderOutputResult(
                        output_id=spec.output_id,
                        kind=spec.kind,
                        state=JobState.FAILED,
                        error_code="render_output_failed",
                    )
                )

            if on_progress is not None:
                await on_progress(int(((idx + 1) / total_outputs) * 100), f"finished_{spec.kind}")

    finally:
        # 5. Always clean scratch directory, even on partial failure, timeout, or cancel.
        shutil.rmtree(scratch_dir, ignore_errors=True)

    done_count = sum(1 for r in results if r.state == JobState.DONE)
    if cancelled:
        final_state = JobState.CANCELLED
    elif done_count == len(selected) and not failed_ids:
        final_state = JobState.DONE
    elif done_count > 0 and failed_ids:
        final_state = JobState.PARTIAL
    else:
        final_state = JobState.FAILED

    pct = 100 if final_state == JobState.DONE else int((done_count / max(1, len(selected))) * 100)
    return RenderJobResult(
        state=final_state,
        progress_pct=pct,
        outputs=results,
        failed_output_ids=failed_ids,
        scratch_cleaned=not scratch_dir.exists(),
    )


async def _render_single_output(
    *,
    spec: RenderOutputSpec,
    edl: dict[str, Any],
    scratch_dir: Path,
    source_paths: dict[str, Path],
    logo_path: Path | None,
    music_path: Path | None,
    words: list[dict[str, Any]],
    style_preset: str,
    base_lang: str,
    watermark_free: bool,
    max_threads: int,
    timeout_seconds: float,
    memory_limit_mb: int,
    total_ms: int,
    is_cancelled: Callable[[], Awaitable[bool]] | None,
    on_progress: Callable[[int, str], Awaitable[None]] | None,
    output_index: int,
    total_outputs: int,
) -> tuple[Path, str]:
    async def _forward_progress(inner_pct: int) -> None:
        if on_progress is None:
            return
        span = 100.0 / max(1, total_outputs)
        overall = min(99, int(output_index * span + (inner_pct / 100.0) * span))
        await on_progress(overall, f"rendering_{spec.kind}")

    if spec.kind == "captions_srt":
        srt_path = scratch_dir / f"{spec.output_id}.srt"
        srt_path.write_text(build_srt_from_edl(edl), encoding="utf-8")
        return srt_path, "text/plain; charset=utf-8"

    if spec.kind == "audio_mp3":
        mp3_path = scratch_dir / f"{spec.output_id}.mp3"
        args = build_audio_mp3_args(edl=edl, source_paths=source_paths, output_path=mp3_path, max_threads=max_threads)
        rc, stderr_text = await run_ffmpeg_with_limits(
            args,
            total_duration_ms=total_ms,
            timeout_seconds=timeout_seconds,
            memory_limit_mb=memory_limit_mb,
            is_cancelled=is_cancelled,
            on_progress=_forward_progress,
        )
        if rc != 0:
            raise RuntimeError(f"ffmpeg mp3 failed (rc={rc}): {stderr_text[-240:]}")
        return mp3_path, "audio/mpeg"

    if spec.kind == "cover_jpg":
        first_src = next(iter(source_paths.values()))
        jpg_path = scratch_dir / f"{spec.output_id}.jpg"
        args = build_cover_jpg_args(source_video=first_src, output_path=jpg_path, logo_path=logo_path)
        rc, stderr_text = await run_ffmpeg_with_limits(
            args,
            total_duration_ms=1000,
            timeout_seconds=min(60.0, timeout_seconds),
            memory_limit_mb=memory_limit_mb,
            is_cancelled=is_cancelled,
        )
        if rc != 0:
            raise RuntimeError(f"ffmpeg cover failed (rc={rc}): {stderr_text[-240:]}")
        return jpg_path, "image/jpeg"

    target_w, target_h = (1080, 1080) if spec.kind == "square_mp4" else (1080, 1920)
    lang = spec.variant if (spec.kind == "lang_variant" and spec.variant in _FONT_BY_LANG) else base_lang
    hook_text = f"Hook {spec.variant.rsplit('_', 1)[-1]}" if (spec.kind == "hook_variant" and spec.variant) else None
    ass_path: Path | None = None
    if words or hook_text:
        ass_path = scratch_dir / f"{spec.output_id}.ass"
        ass_path.write_text(
            build_ass_captions(
                words,
                language=lang,
                style_preset=style_preset,
                width=target_w,
                height=target_h,
                hook_override_text=hook_text,
            ),
            encoding="utf-8",
        )

    mp4_path = scratch_dir / f"{spec.output_id}.mp4"
    args = build_render_ffmpeg_args(
        edl=edl,
        source_paths=source_paths,
        output_path=mp4_path,
        target_width=target_w,
        target_height=target_h,
        ass_path=ass_path,
        logo_path=logo_path,
        music_path=music_path,
        watermark_free=watermark_free,
        max_threads=max_threads,
    )
    rc, stderr_text = await run_ffmpeg_with_limits(
        args,
        total_duration_ms=total_ms,
        timeout_seconds=timeout_seconds,
        memory_limit_mb=memory_limit_mb,
        is_cancelled=is_cancelled,
        on_progress=_forward_progress,
    )
    if rc != 0:
        raise RuntimeError(f"ffmpeg render failed (rc={rc}): {stderr_text[-240:]}")
    return mp4_path, "video/mp4"


async def handle(envelope: JobEnvelope) -> JobOutcome:
    """Entry point invoked by arq render queue worker."""
    return JobOutcome(
        state=JobState.QUEUED,
        outputs={"stage": f"{TASK_NAME}_awaiting_storage_binding", "job_id": envelope.job_id},
    )
