"""Golden tests for plate normalisation, entity extraction and provenance records (no models needed)."""

from __future__ import annotations

from datetime import UTC, datetime
from pathlib import Path

import pytest

from lawvault_ai.content.entities import extract_entities, luhn_ok
from lawvault_ai.content.plates import find_plates, normalize_plate
from lawvault_ai.content.provenance import Derivative, Extracted, StepResult, jcs, sha256_hex
from lawvault_ai.content.registry import ModelUnavailableError, PinnedModel, pinned


@pytest.mark.parametrize(
    ("raw", "want"),
    [
        ("KA 09 AB 1234", ("KA 09 AB 1234", False)),
        ("ka09ab1234", ("KA 09 AB 1234", False)),
        ("KA-9-AB-1234", ("KA 09 AB 1234", False)),
        ("DL 3C AB 1234", ("DL 03 CAB 1234", False)),  # Delhi: district + category letter
        ("DL3CAB1234", ("DL 03 CAB 1234", False)),
        ("MH 12 DE 1433", ("MH 12 DE 1433", False)),
        ("KA O9 AB I234", ("KA 09 AB 1234", True)),
        ("22 BH 1234 AA", ("22 BH 1234 AA", False)),
        ("TN 01 1234", ("TN 01 1234", False)),
        ("HELLO WORLD", None),
        ("1234567890", None),
    ],
)
def test_normalize_plate(raw: str, want: tuple[str, bool] | None) -> None:
    assert normalize_plate(raw) == want


def test_find_plates_in_text() -> None:
    text = "Car KA 09 AB 1234 seen near toll; second vehicle MH12DE1433.\nKA O9 AB I234 (blurred)"
    hits = find_plates(text)
    assert [h.normalized for h in hits] == ["KA 09 AB 1234", "MH 12 DE 1433", "KA 09 AB 1234"]
    assert [h.corrected for h in hits] == [False, False, True]
    assert text[hits[0].start : hits[0].end] == "KA 09 AB 1234"


def test_entities_golden() -> None:
    text = (
        "Call +91 98765 43210 or 08123456789. Mail ravi.k@example.org, pay ravi@okaxis. "
        "IMEI 490154203237518 (bad: 490154203237519). Router 192.168.1.20 mac AA:BB:CC:DD:EE:0F. "
        "Vehicle KA 09 AB 1234. Gateway 10.0.0.1."
    )
    got = [(e.type, e.normalized, e.confidence) for e in extract_entities(text, "fixture")]
    assert got == [
        ("PHONE", "+919876543210", "MEDIUM"),
        ("PHONE", "+918123456789", "MEDIUM"),
        ("EMAIL", "ravi.k@example.org", "HIGH"),
        ("UPI_ID", "ravi@okaxis", "MEDIUM"),
        ("IMEI", "490154203237518", "HIGH"),
        ("IP_ADDRESS", "192.168.1.20", "HIGH"),
        ("MAC_ADDRESS", "AA:BB:CC:DD:EE:0F", "HIGH"),
        ("VEHICLE_NUMBER", "KA 09 AB 1234", "HIGH"),
        ("IP_ADDRESS", "10.0.0.1", "HIGH"),
    ]


def test_luhn() -> None:
    assert luhn_ok("490154203237518")
    assert not luhn_ok("490154203237519")


def test_provenance_record_hashes_config_and_outputs() -> None:
    t = datetime(2026, 12, 3, 12, 0, tzinfo=UTC)
    r = StepResult("ela", "pillow", "12.0", {"quality": 90, "amplify": "max-to-255"}, t, finished=t)
    r.derivatives.append(Derivative("ela-heatmap.png", "image/png", b"png-bytes", "ELA heatmap"))
    r.extracted.append(Extracted("ELA", content={"maxDiff": 12}, derivative="ela-heatmap.png"))
    rec = r.record("a" * 64, host="test-host")
    assert jcs({"b": 1, "a": [True, "x"]}) == b'{"a":[true,"x"],"b":1}'
    assert rec["configSha256"] == sha256_hex(b'{"amplify":"max-to-255","quality":90}')
    assert rec["inputSha256"] == ["a" * 64]
    extracted = [{"kind": "ELA", "content": {"maxDiff": 12}, "derivativeName": "ela-heatmap.png"}]
    assert rec["outputSha256"] == [sha256_hex(b"png-bytes"), sha256_hex(jcs(extracted))]
    assert rec["startedAt"] == "2026-12-03T12:00:00.000Z"
    assert rec["modelName"] is None


def test_registry_refuses_unpinned_and_mismatched(tmp_path: Path) -> None:
    w = tmp_path / "w.bin"
    w.write_bytes(b"weights")
    good = PinnedModel("m", "r1", "MIT", w, sha256_hex(b"weights"))
    bad = PinnedModel("m", "r1", "MIT", w, "0" * 64)
    assert pinned("m", {"m": good}) == good
    with pytest.raises(ModelUnavailableError, match="not pinned"):
        pinned("other", {"m": good})
    w.write_bytes(b"tampered")
    with pytest.raises(ModelUnavailableError, match="do not match"):
        pinned("m", {"m": bad})
