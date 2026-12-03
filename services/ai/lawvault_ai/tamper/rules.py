"""Metadata consistency rules and ELA flagging (spec §13.6), run after content analysis of one original.

Every rule compares claims that were already extracted (EXIF, PDF info, ffprobe, ELA) with what the evidence
record says (device capture time, app GPS, server receipt, declared file type). A finding is a reason to
look, never a conclusion: metadata is written by software and can be wrong for innocent reasons. Tolerances:
ADR-009."""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from datetime import UTC, datetime, timedelta, timezone
from typing import Any

from lawvault_ai.content.provenance import StepResult, now
from lawvault_ai.correlation.features import haversine_m
from lawvault_ai.tamper.ela import ELA_VERSION

RULESET_VERSION = "tamper-rules-1"
ENGINE = "lawvault-tamper"

TIME_TOLERANCE_S = 300
RECEIPT_SLACK_S = 300
GPS_TOLERANCE_M = 250.0
GPS_ACCURACY_FACTOR = 3.0
PDF_SLACK_S = 60
ELA_THRESHOLD = 0.80  # E3: clean false-positive rate <= 5 % on the calibration split
ASSUMED_OFFSET = timezone(timedelta(hours=5, minutes=30))  # IST when EXIF carries no offset

EDITORS = re.compile(
    r"photoshop|lightroom|gimp|snapseed|picsart|canva|pixlr|affinity|facetune|remini|faceapp|meitu|"
    r"photoroom|inshot|capcut|kinemaster|premiere|after effects|final cut|davinci|ilovepdf|smallpdf|"
    r"pdf ?escape|sejda",
    re.IGNORECASE,
)
EDITOR_TAGS = ("Software", "CreatorTool", "ProcessingSoftware", "HistorySoftwareAgent", "Producer")

# File extensions that name the same container.
_EXT = {"jpeg": "jpg", "jpe": "jpg", "tiff": "tif", "m4v": "mp4", "mpeg": "mpg", "htm": "html", "qt": "mov"}

LIMITS = {
    "ELA_SUSPECT": "ELA flags resaves, filters, sharp edges and text as readily as edits "
    "(E3: weak separation). Look at the heatmap with the original; it does not show that the image was "
    "altered.",
    "METADATA_INCONSISTENT": "Embedded metadata is written by software and is often wrong for innocent "
    "reasons (clock not set, time zone, an app that re-saves). A mismatch is a question to ask the "
    "collector.",
    "LOCATION_TIME_CONFLICT": "GPS fixes drift indoors and between apps; EXIF GPS may come from a cached "
    "fix.",
    "FORMAT_CHANGE": "Renamed files and re-encoded media are common after sharing; ask how the file was "
    "obtained.",
}


@dataclass
class Claims:
    """What the evidence record says, from the analysis job's start payload."""

    mime_type: str
    original_filename: str
    captured_at: datetime | None = None
    captured_source: str | None = None
    received_at: datetime | None = None
    lat: float | None = None
    lon: float | None = None
    accuracy_m: float | None = None
    location_source: str | None = None

    @classmethod
    def from_start(cls, ev: dict[str, Any]) -> Claims:
        def ts(v: Any) -> datetime | None:  # noqa: ANN401 — JSON value
            return datetime.fromisoformat(str(v).replace("Z", "+00:00")) if v else None

        return cls(
            mime_type=str(ev.get("mimeType", "")).lower(),
            original_filename=str(ev.get("originalFilename", "")),
            captured_at=ts(ev.get("capturedAt")),
            captured_source=ev.get("capturedAtSource"),
            received_at=ts(ev.get("receivedAt")),
            lat=ev.get("lat"),
            lon=ev.get("lon"),
            accuracy_m=ev.get("accuracyM"),
            location_source=ev.get("locationSource"),
        )


@dataclass
class Finding:
    kind: str
    rule: str
    score: float
    summary: str
    details: dict[str, Any] = field(default_factory=dict)
    model_version: str = RULESET_VERSION

    def as_json(self) -> dict[str, Any]:
        return {
            "kind": self.kind,
            "rule": self.rule,
            "score": round(max(0.0, min(1.0, self.score)), 4),
            "summary": self.summary,
            "details": self.details,
            "limitations": LIMITS[self.kind],
            "modelVersion": self.model_version,
        }


# ---- parsing helpers --------------------------------------------------------------------------------

_EXIF_TS = re.compile(r"^(\d{4}):(\d{2}):(\d{2})[ T](\d{2}):(\d{2}):(\d{2})(?:\.\d+)?(Z|[+-]\d{2}:\d{2})?$")
_PDF_TS = re.compile(r"^D:(\d{4})(\d{2})?(\d{2})?(\d{2})?(\d{2})?(\d{2})?(Z|[+-]\d{2}'?\d{2}'?)?")


def _tz(s: str | None) -> timezone | None:
    if not s:
        return None
    if s == "Z":
        return UTC
    s = s.replace("'", "")
    sign = -1 if s[0] == "-" else 1
    hh, mm = int(s[1:3]), int(s[-2:]) if len(s) >= 5 else 0
    return timezone(sign * timedelta(hours=hh, minutes=mm))


def exif_time(value: Any, offset: Any = None) -> tuple[datetime, bool] | None:  # noqa: ANN401 — EXIF value
    """EXIF 'YYYY:MM:DD HH:MM:SS[±HH:MM]' → (aware datetime, offset_assumed)."""
    m = _EXIF_TS.match(str(value).strip()) if value else None
    if not m or m.group(1) == "0000":
        return None
    y, mo, d, h, mi, s = (int(g) for g in m.groups()[:6])
    tz = _tz(m.group(7)) or _tz(str(offset) if offset else None)
    try:
        return datetime(y, mo, d, h, mi, s, tzinfo=tz or ASSUMED_OFFSET), tz is None
    except ValueError:
        return None


def pdf_time(value: Any) -> datetime | None:  # noqa: ANN401 — PDF info value
    m = _PDF_TS.match(str(value).strip()) if value else None
    if not m:
        return None
    y, mo, d, h, mi, s = (
        int(g) if g else dflt for g, dflt in zip(m.groups()[:6], (0, 1, 1, 0, 0, 0), strict=True)
    )
    try:
        return datetime(y, mo, d, h, mi, s, tzinfo=_tz(m.group(7)) or UTC)
    except ValueError:
        return None


def _ext(name: str) -> str:
    e = name.rsplit(".", 1)[-1].lower() if "." in name else ""
    return _EXT.get(e, e)


def _content(runs: list[StepResult], pipeline: str, kind: str | None = None) -> dict[str, Any] | None:
    for r in runs:
        if r.pipeline == pipeline and r.status == "SUCCEEDED":
            for x in r.extracted:
                if (kind is None or x.kind == kind) and isinstance(x.content, dict):
                    return x.content
    return None


def _fmt_delta(s: float) -> str:
    s = abs(s)
    return f"{s / 3600:.1f} h" if s >= 3600 else f"{s / 60:.0f} min" if s >= 60 else f"{s:.0f} s"


# ---- rules ------------------------------------------------------------------------------------------


def _time_rules(tags: dict[str, Any], c: Claims) -> list[Finding]:
    out: list[Finding] = []
    parsed = exif_time(tags.get("DateTimeOriginal") or tags.get("CreateDate"), tags.get("OffsetTimeOriginal"))
    if not parsed:
        return out
    t, assumed = parsed
    base = {"exifTime": t.isoformat(), "offsetAssumed": "+05:30" if assumed else None}
    if c.captured_at and c.captured_source not in (None, "EXIF", "SERVER"):
        d = (t - c.captured_at).total_seconds()
        if abs(d) > TIME_TOLERANCE_S:
            out.append(
                Finding(
                    "METADATA_INCONSISTENT",
                    "exif-time-vs-claim",
                    min(1.0, abs(d) / 86400),
                    f"EXIF capture time differs from the recorded capture time by {_fmt_delta(d)}",
                    {
                        **base,
                        "claimedTime": c.captured_at.isoformat(),
                        "claimSource": c.captured_source,
                        "deltaSeconds": round(d),
                        "toleranceSeconds": TIME_TOLERANCE_S,
                    },
                )
            )
    if c.received_at and (t - c.received_at).total_seconds() > RECEIPT_SLACK_S:
        d = (t - c.received_at).total_seconds()
        out.append(
            Finding(
                "METADATA_INCONSISTENT",
                "exif-after-receipt",
                min(1.0, d / 86400),
                f"EXIF capture time is {_fmt_delta(d)} after the server received the file",
                {**base, "receivedAt": c.received_at.isoformat(), "deltaSeconds": round(d)},
            )
        )
    return out


def _gps_rule(tags: dict[str, Any], c: Claims) -> list[Finding]:
    lat, lon = tags.get("GPSLatitude"), tags.get("GPSLongitude")
    if not isinstance(lat, int | float) or not isinstance(lon, int | float) or (lat == 0 and lon == 0):
        return []
    if c.lat is None or c.lon is None or c.location_source not in ("GPS", "NETWORK"):
        return []
    d = haversine_m(float(lat), float(lon), c.lat, c.lon)
    tol = max(GPS_TOLERANCE_M, GPS_ACCURACY_FACTOR * (c.accuracy_m or 0.0))
    if d <= tol:
        return []
    km = f"{d / 1000:.1f} km" if d >= 1000 else f"{d:.0f} m"
    return [
        Finding(
            "LOCATION_TIME_CONFLICT",
            "exif-gps-vs-app",
            min(1.0, d / (10 * tol)),
            f"EXIF GPS is {km} from the location the app recorded",
            {
                "exif": [lat, lon],
                "recorded": [c.lat, c.lon],
                "recordedSource": c.location_source,
                "distanceM": round(d),
                "toleranceM": round(tol),
            },
        )
    ]


def _software_rule(tags: dict[str, Any]) -> list[Finding]:
    for k in EDITOR_TAGS:
        v = tags.get(k)
        if isinstance(v, list):
            v = " ".join(str(x) for x in v)
        if v and (m := EDITORS.search(str(v))):
            return [
                Finding(
                    "METADATA_INCONSISTENT",
                    "editing-software",
                    0.5,
                    f"Metadata names editing software ({m.group(0)}) in {k}",
                    {"tag": k, "value": str(v)[:200]},
                )
            ]
    return []


def _pdf_rule(tags: dict[str, Any], info: dict[str, Any] | None) -> list[Finding]:
    created = pdf_time((info or {}).get("CreationDate"))
    modified = pdf_time((info or {}).get("ModDate"))
    if not (created and modified):
        ec, em = exif_time(tags.get("CreateDate")), exif_time(tags.get("ModifyDate"))
        created, modified = (ec[0] if ec else None), (em[0] if em else None)
    if not (created and modified):
        return []
    d = (created - modified).total_seconds()
    if d <= PDF_SLACK_S:
        return []
    return [
        Finding(
            "METADATA_INCONSISTENT",
            "pdf-modified-before-created",
            min(1.0, d / 86400),
            f"PDF modification date is {_fmt_delta(d)} before its creation date",
            {"created": created.isoformat(), "modified": modified.isoformat()},
        )
    ]


def _format_rule(tags: dict[str, Any], c: Claims) -> list[Finding]:
    detected_ext = str(tags.get("FileTypeExtension") or "").lower()
    detected_mime = str(tags.get("MIMEType") or "").lower()
    named = _ext(c.original_filename)
    out: list[Finding] = []
    if detected_ext and named and _EXT.get(detected_ext, detected_ext) != named:
        out.append(
            Finding(
                "FORMAT_CHANGE",
                "container-vs-extension",
                0.6,
                f"File content is {detected_ext.upper()} but the file name ends in .{named}",
                {
                    "detected": detected_ext,
                    "fileName": c.original_filename,
                    "detectedMime": detected_mime or None,
                },
            )
        )
    elif detected_mime and c.mime_type and detected_mime != c.mime_type:
        out.append(
            Finding(
                "FORMAT_CHANGE",
                "container-vs-declared-type",
                0.4,
                f"File content is {detected_mime} but it was registered as {c.mime_type}",
                {"detectedMime": detected_mime, "declaredMime": c.mime_type},
            )
        )
    return out


def _video_rule(segments: dict[str, Any] | None, media: dict[str, Any] | None) -> list[Finding]:
    out: list[Finding] = []
    segs = (segments or {}).get("segments") or []
    if len(segs) > 1:
        out.append(
            Finding(
                "FORMAT_CHANGE",
                "video-resolution-change",
                min(1.0, 0.3 * (len(segs) - 1)),
                f"Video resolution changes {len(segs) - 1} time(s) between segments",
                {"segments": segs[:20]},
            )
        )
    video = [s for s in (media or {}).get("streams", []) if s.get("codec_type") == "video"]
    if len({(s.get("codec_name"), s.get("width"), s.get("height")) for s in video}) > 1:
        out.append(
            Finding(
                "FORMAT_CHANGE",
                "video-streams-differ",
                0.4,
                "The file holds video streams with different codecs or resolutions",
                {"streams": video[:10]},
            )
        )
    return out


def _ela_rule(ela: dict[str, Any] | None) -> list[Finding]:
    if not ela or "score" not in ela or float(ela["score"]) < ELA_THRESHOLD:
        return []
    return [
        Finding(
            "ELA_SUSPECT",
            "ela-region",
            float(ela["score"]),
            "One region of the image resaves differently from the rest (ELA screening signal)",
            {
                **{k: ela[k] for k in ("score", "ratioMedian", "ratioMax", "quality") if k in ela},
                "threshold": ELA_THRESHOLD,
                "heatmap": "ela-heatmap.png",
            },
            model_version=str(ela.get("scoreVersion") or ELA_VERSION),
        )
    ]


def screen(claims: Claims, runs: list[StepResult]) -> list[Finding]:
    exif = _content(runs, "exif", "EXIF") or {}
    tags: dict[str, Any] = exif.get("tags") or {}
    doc = _content(runs, "document", "DOC_META") or {}
    findings = [
        *_time_rules(tags, claims),
        *_gps_rule(tags, claims),
        *_software_rule(tags),
        *_format_rule(tags, claims),
        *_video_rule(_content(runs, "video_segments"), _content(runs, "media_info")),
        *_ela_rule(_content(runs, "ela", "ELA")),
    ]
    if claims.mime_type == "application/pdf":
        findings += _pdf_rule(tags, doc.get("info"))
    return findings


def screening_run(findings: list[Finding], started: datetime) -> StepResult:
    """Provenance record of the screening itself (versions and tolerances), stored like any pipeline run."""
    cfg = {
        "ruleset": RULESET_VERSION,
        "ela": ELA_VERSION,
        "timeToleranceS": TIME_TOLERANCE_S,
        "receiptSlackS": RECEIPT_SLACK_S,
        "gpsToleranceM": int(GPS_TOLERANCE_M),  # JCS writes 250.0 as 250: keep integers integral
        "gpsAccuracyFactor": int(GPS_ACCURACY_FACTOR),
        "pdfSlackS": PDF_SLACK_S,
        "elaThreshold": ELA_THRESHOLD,
        "assumedOffset": "+05:30",
    }
    r = StepResult("tamper", ENGINE, RULESET_VERSION, cfg, started)
    r.warnings = [f"{f.kind}: {f.summary}" for f in findings][:20]
    r.limitations = "Screening signals for human review; a flag is not a finding of tampering."
    r.finished = now()
    return r
