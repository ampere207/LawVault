"""Tamper screening rules (spec §13.6): each rule fires on an injected inconsistency and stays quiet on clean
data."""

from __future__ import annotations

from datetime import UTC, datetime
from typing import Any

import numpy as np
import pytest

from lawvault_ai.content.provenance import Extracted, StepResult
from lawvault_ai.tamper.ela import block_score
from lawvault_ai.tamper.rules import ELA_THRESHOLD, Claims, exif_time, pdf_time, screen

T0 = datetime(2026, 12, 1, 8, 33, 11, tzinfo=UTC)  # 14:03:11 IST


def _run(pipeline: str, kind: str, content: dict[str, Any]) -> StepResult:
    r = StepResult(pipeline, "t", "1", {}, T0)
    r.extracted.append(Extracted(kind, content=content))
    return r


def _exif(**tags: Any) -> StepResult:
    return _run("exif", "EXIF", {"summary": {}, "tags": tags})


def _claims(**kw: Any) -> Claims:
    base: dict[str, Any] = {
        "mime_type": "image/jpeg",
        "original_filename": "photo.jpg",
        "captured_at": T0,
        "captured_source": "DEVICE",
        "received_at": T0.replace(hour=12),
        "lat": 12.9716,
        "lon": 77.5946,
        "accuracy_m": 10.0,
        "location_source": "GPS",
    }
    return Claims(**{**base, **kw})


CLEAN = {
    "DateTimeOriginal": "2026:12:01 14:03:11",
    "OffsetTimeOriginal": "+05:30",
    "GPSLatitude": 12.9717,
    "GPSLongitude": 77.5947,
    "Software": "Android 15",
    "FileTypeExtension": "JPG",
    "MIMEType": "image/jpeg",
}


def rules(findings: list[Any]) -> set[str]:
    return {f.rule for f in findings}


def test_clean_item_has_no_findings() -> None:
    assert screen(_claims(), [_exif(**CLEAN)]) == []


def test_exif_time_vs_device_claim_and_assumed_offset() -> None:
    f = screen(_claims(), [_exif(**{**CLEAN, "DateTimeOriginal": "2026:12:01 16:03:11"})])
    assert rules(f) == {"exif-time-vs-claim"}
    assert f[0].kind == "METADATA_INCONSISTENT"
    assert f[0].details["deltaSeconds"] == 7200
    # no offset in EXIF: IST is assumed and said so
    t, assumed = exif_time("2026:12:01 14:03:11") or (None, None)
    assert assumed is True
    assert t == T0
    # EXIF-sourced capture time is not compared with itself
    assert (
        screen(
            _claims(captured_source="EXIF"), [_exif(**{**CLEAN, "DateTimeOriginal": "2020:01:01 00:00:00"})]
        )
        == []
    )


def test_exif_after_server_receipt() -> None:
    f = screen(_claims(captured_at=None), [_exif(**{**CLEAN, "DateTimeOriginal": "2026:12:02 14:03:11"})])
    assert rules(f) == {"exif-after-receipt"}


def test_gps_distance_uses_accuracy() -> None:
    far = {**CLEAN, "GPSLatitude": 12.99, "GPSLongitude": 77.5946}  # ~2 km north
    f = screen(_claims(), [_exif(**far)])
    assert rules(f) == {"exif-gps-vs-app"}
    assert f[0].kind == "LOCATION_TIME_CONFLICT"
    assert screen(_claims(accuracy_m=1000.0), [_exif(**far)]) == []  # within 3x accuracy
    assert screen(_claims(location_source="MANUAL"), [_exif(**far)]) == []


def test_editing_software_and_format() -> None:
    f = screen(_claims(), [_exif(**{**CLEAN, "Software": "Adobe Photoshop 25.0"})])
    assert rules(f) == {"editing-software"}
    f = screen(_claims(original_filename="scan.png"), [_exif(**CLEAN)])
    assert rules(f) == {"container-vs-extension"}
    assert f[0].kind == "FORMAT_CHANGE"
    assert screen(_claims(original_filename="photo.jpeg"), [_exif(**CLEAN)]) == []


def test_pdf_dates() -> None:
    assert pdf_time("D:20240105101500+05'30'") == datetime(2024, 1, 5, 4, 45, tzinfo=UTC)
    doc = _run(
        "document",
        "DOC_META",
        {"pages": 1, "info": {"CreationDate": "D:20240105101500Z", "ModDate": "D:20240101000000Z"}},
    )
    c = _claims(mime_type="application/pdf", original_filename="a.pdf", captured_at=None)
    assert rules(screen(c, [doc])) == {"pdf-modified-before-created"}


def test_video_resolution_change() -> None:
    seg = _run("video_segments", "MEDIA_INFO", {"keyframes": 3, "segments": [
        {"size": [1920, 1080], "from": 0.0}, {"size": [1280, 720], "from": 4.0}]})  # fmt: skip
    c = _claims(mime_type="video/mp4", original_filename="v.mp4", captured_at=None)
    assert rules(screen(c, [seg])) == {"video-resolution-change"}


def test_ela_threshold_and_block_score() -> None:
    ela = _run("ela", "ELA", {"score": ELA_THRESHOLD + 0.05, "scoreVersion": "ela-block-1", "quality": 90})
    f = screen(_claims(captured_at=None), [ela])
    assert rules(f) == {"ela-region"}
    assert f[0].model_version == "ela-block-1"
    low = _run("ela", "ELA", {"score": ELA_THRESHOLD - 0.05})
    assert screen(_claims(captured_at=None), [low]) == []
    flat = np.full((64, 64), 3, dtype=np.uint8)
    hot = flat.copy()
    hot[:32, :32] = 60
    edges = np.zeros((64, 64), dtype=np.uint8)
    assert block_score(flat, edges)["score"] == pytest.approx(0.0)
    assert block_score(hot, edges)["score"] > 0.8


def test_finding_json_has_limitations_and_version() -> None:
    f = screen(_claims(), [_exif(**{**CLEAN, "Software": "Snapseed"})])[0].as_json()
    assert f["modelVersion"] == "tamper-rules-1"
    assert "innocent" in f["limitations"]


def test_screening_config_is_jcs_stable() -> None:
    """The API recomputes configSha256 with RFC 8785, which writes 250.0 as 250: no integral floats."""
    from lawvault_ai.tamper.rules import screening_run

    cfg = screening_run([], T0).config
    assert not [k for k, v in cfg.items() if isinstance(v, float) and v.is_integer()]
