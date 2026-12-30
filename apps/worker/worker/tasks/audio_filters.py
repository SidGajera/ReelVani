"""Worker FFmpeg audio EQ, -14 LUFS loudness normalization, and ducking filter builders.

All FFmpeg invocations use arg lists ONLY (never shell=True).
"""
from __future__ import annotations

import json
import re

_LOUDNORM_JSON_RE = re.compile(r"\{[^{}]*\"input_i\"[^{}]*\}", re.DOTALL)

TARGET_LUFS = -14.0
LOUDNESS_TOLERANCE_LU = 1.0


def build_eq_filter(preset: str) -> str:
    """Return FFmpeg audio EQ filter string for voice clarity or warm presets."""
    if preset == "warm":
        return "highpass=f=70,equalizer=f=220:width_type=o:width=1.2:g=2.5,equalizer=f=3500:width_type=o:width=1.0:g=-1.0"
    if preset == "voice_clarity":
        return "highpass=f=85,equalizer=f=300:width_type=o:width=1.0:g=-1.5,equalizer=f=3200:width_type=o:width=1.2:g=3.0"
    return "anull"


def build_loudnorm_filter(
    *,
    target_lufs: float = TARGET_LUFS,
    true_peak_db: float = -1.5,
    lra: float = 11.0,
) -> str:
    return f"loudnorm=I={target_lufs}:TP={true_peak_db}:LRA={lra}"


def build_ducking_filter(*, threshold: float = 0.03, ratio: float = 6.0, release_ms: int = 250) -> str:
    """Sidechain compress background music under spoken voiceover."""
    return (
        f"[1:a][0:a]sidechaincompress=threshold={threshold}:ratio={ratio}:"
        f"attack=20:release={release_ms}[ducked];[0:a][ducked]amix=inputs=2:duration=first"
    )


def build_audio_master_args(
    input_voice: str,
    output_path: str,
    *,
    eq_preset: str = "voice_clarity",
    input_music: str | None = None,
) -> list[str]:
    """Build arg-list FFmpeg command normalizing final audio to -14 LUFS."""
    eq = build_eq_filter(eq_preset)
    ln = build_loudnorm_filter(target_lufs=TARGET_LUFS)
    if input_music:
        graph = f"[0:a]{eq}[vox];{build_ducking_filter().replace('[0:a]', '[vox]')},{ln}[out]"
        return [
            "ffmpeg",
            "-y",
            "-i", input_voice,
            "-i", input_music,
            "-filter_complex", graph,
            "-map", "[out]",
            "-c:a", "aac",
            "-b:a", "128k",
            output_path,
        ]
    return [
        "ffmpeg",
        "-y",
        "-i", input_voice,
        "-af", f"{eq},{ln}",
        "-c:a", "aac",
        "-b:a", "128k",
        output_path,
    ]


def parse_loudnorm_integrated_lufs(stderr_text: str) -> float | None:
    """Extract integrated loudness (LUFS) from ffmpeg loudnorm JSON report."""
    match = _LOUDNORM_JSON_RE.search(stderr_text)
    if not match:
        return None
    data = json.loads(match.group(0))
    raw = data.get("input_i")
    if raw is None:
        return None
    return float(raw)


def is_within_loudness_target(
    measured_lufs: float,
    *,
    target_lufs: float = TARGET_LUFS,
    tolerance_lu: float = LOUDNESS_TOLERANCE_LU,
) -> bool:
    return abs(measured_lufs - target_lufs) <= tolerance_lu
