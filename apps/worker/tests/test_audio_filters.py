"""Step 8 worker audio filter tests: EQ, ducking, and -14 LUFS loudness within 1 LU."""
from worker.tasks.audio_filters import (
    TARGET_LUFS,
    build_audio_master_args,
    build_ducking_filter,
    build_eq_filter,
    is_within_loudness_target,
    parse_loudnorm_integrated_lufs,
)


def test_eq_ducking_and_master_args_use_arg_lists() -> None:
    assert "equalizer" in build_eq_filter("voice_clarity")
    assert "equalizer" in build_eq_filter("warm")
    assert "sidechaincompress" in build_ducking_filter()

    args = build_audio_master_args(
        "scratch/voice.wav",
        "scratch/out.m4a",
        eq_preset="warm",
        input_music="scratch/music.mp3",
    )
    assert args[0] == "ffmpeg"
    joined = " ".join(args)
    assert "loudnorm=I=-14.0" in joined
    assert "sidechaincompress" in joined


def test_loudness_target_within_1_lu() -> None:
    sample_stderr = """
    [Parsed_loudnorm_0 @ 0x1]
    {
        "input_i" : "-14.32",
        "input_tp" : "-1.60",
        "input_lra" : "7.20"
    }
    """
    measured = parse_loudnorm_integrated_lufs(sample_stderr)
    assert measured is not None
    assert is_within_loudness_target(measured, target_lufs=TARGET_LUFS, tolerance_lu=1.0) is True
    assert is_within_loudness_target(-11.5, target_lufs=TARGET_LUFS, tolerance_lu=1.0) is False
