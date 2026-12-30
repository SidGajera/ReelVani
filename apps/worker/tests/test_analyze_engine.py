"""Tests for Step 7 worker analyze engine (silencedetect, jump cuts, punch-ins, hook check)."""
from worker.tasks.analyze_engine import (
    build_silencedetect_args,
    parse_silencedetect_stderr,
    score_first_3s_hook,
    suggest_dead_air_cuts,
    suggest_jump_cuts_from_words,
    suggest_punch_ins_from_peaks,
)


def test_silencedetect_parser_and_dead_air_cuts() -> None:
    args = build_silencedetect_args("scratch/clip.mp4")
    assert args[0] == "ffmpeg" and "silencedetect=" in " ".join(args)

    stderr = (
        "[silencedetect @ 0x1] silence_start: 1.20\n"
        "[silencedetect @ 0x1] silence_end: 2.40 | silence_duration: 1.20\n"
        "[silencedetect @ 0x1] silence_start: 5.00\n"
        "[silencedetect @ 0x1] silence_end: 5.30 | silence_duration: 0.30\n"
    )
    ranges = parse_silencedetect_stderr(stderr)
    assert len(ranges) == 2
    cuts = suggest_dead_air_cuts(ranges)
    assert len(cuts) == 1
    assert cuts[0].kind == "dead_air"


def test_jump_cuts_punch_ins_and_hook_check() -> None:
    words = [
        {"text": "Hello", "end_ms": 500},
        {"text": "friends.", "end_ms": 1100},
        {"text": "Fresh", "end_ms": 1600},
        {"text": "oil!", "end_ms": 2100},
    ]
    jumps = suggest_jump_cuts_from_words(words)
    assert len(jumps) == 2 and jumps[0].kind == "jump_cut"

    punches = suggest_punch_ins_from_peaks([2500, 99999], clip_duration_ms=10_000)
    assert len(punches) == 1 and punches[0].kind == "punch_in"

    weak = score_first_3s_hook("Hi guys")
    strong = score_first_3s_hook("Fresh wood-pressed peanut oil pressed right this morning")
    assert (weak.score or 0) < (strong.score or 0)
