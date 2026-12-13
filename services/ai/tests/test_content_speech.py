"""Speech-to-text on a synthetic clip (open work plan step 7). Needs the content group and pinned weights.

The clip is synthetic (see tests/fixtures/README.md), so the check is loose: most spoken words must come back.
Real recordings are harder; this shows only that the pipeline, model and provenance work end to end.
"""

from __future__ import annotations

import hashlib
import re
import shutil
from pathlib import Path

import pytest

pytest.importorskip("faster_whisper")

from lawvault_ai.content import runner, steps
from lawvault_ai.content.registry import ModelUnavailableError, pinned

FIXTURE = Path(__file__).parent / "fixtures" / "speech-en.wav"
FIXTURE_SHA256 = "093edad1c4819551be158ad9da0ed1e8f7d86754cfcf72faafa0e1478b6dc884"
SPOKEN = (
    "The white car left the market near the bus stand. "
    "The driver called his brother and asked him to bring the bag."
)


def _words(text: str) -> list[str]:
    return re.findall(r"[a-z]+", text.lower())


def _weights_or_skip() -> None:
    try:
        pinned("faster-whisper-small")
    except ModelUnavailableError as e:
        pytest.skip(f"pinned Whisper weights not present: {e}")


def test_fixture_is_the_recorded_clip() -> None:
    assert hashlib.sha256(FIXTURE.read_bytes()).hexdigest() == FIXTURE_SHA256


@pytest.mark.skipif(not shutil.which("ffmpeg"), reason="ffmpeg not installed")
def test_synthetic_speech_is_transcribed_with_provenance(tmp_path: Path) -> None:
    _weights_or_skip()
    clip = tmp_path / "clip.wav"
    clip.write_bytes(FIXTURE.read_bytes())

    out = runner.analyse(clip, "audio/wav", "AUDIO", tmp_path)
    assert out.status == "SUCCEEDED", out.failed
    tr = {r.pipeline: r for r in out.runs}["transcript"]
    [x] = tr.extracted
    assert x.kind == "TRANSCRIPT"
    assert x.language == "en"

    # Loose check: at least 80 % of the spoken words appear in the transcript (synthetic voice, small model).
    said, heard = _words(SPOKEN), set(_words(x.text or ""))
    overlap = sum(w in heard for w in said) / len(said)
    assert overlap >= 0.8, (overlap, x.text)

    # Segments are ordered and inside the clip; the run names the pinned model and its weights hash.
    segs = x.content["segments"]
    assert segs
    assert all(0 <= s["start"] <= s["end"] <= x.content["duration"] + 0.5 for s in segs)
    assert [s["start"] for s in segs] == sorted(s["start"] for s in segs)
    model = pinned("faster-whisper-small")
    assert tr.model is not None
    assert tr.model.sha256 == model.sha256
    assert tr.tool == "faster-whisper"
    assert "check against the audio" in (tr.limitations or "")
    # The evidence copy is only read.
    assert clip.read_bytes() == FIXTURE.read_bytes()


def test_silence_reports_no_speech(tmp_path: Path) -> None:
    """Silence must give a warning, not invented words."""
    _weights_or_skip()
    import wave

    quiet = tmp_path / "quiet.wav"
    with wave.open(str(quiet), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(16000)
        w.writeframes(b"\x00\x00" * 16000 * 3)
    r = steps.transcribe(quiet)
    assert r.extracted == []
    assert "no speech detected" in r.warnings
