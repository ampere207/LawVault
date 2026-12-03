"""Pair features for the learned correlation model (spec §13.4 B).

One function, :func:`pair_features`, is used for training (synthetic + investigator labels) and in
production, so the model never sees features computed two different ways. Missing signals are ``NaN``
(XGBoost learns a default direction for them) and every signal also has an explicit ``*_both`` presence
flag: the model learns from missingness instead of treating a missing value as zero.

Not computed (yet): timestamp/location source one-hots and accuracy (synthetic data has one source),
embedding cosine and audio fingerprints (spec MAY), same task / task type (no tasks in the synthetic set).
Same case is deliberately *not* a feature: in production every scored pair is already within one case
(candidate retrieval), and in the evaluation set the case defines the label, so it would leak."""

from __future__ import annotations

import math
import re
from collections import Counter
from dataclasses import dataclass, field
from datetime import datetime

NAN = float("nan")
EARTH_RADIUS_M = 6_371_008.8
MEDIA_TYPES = ("image", "video", "audio", "document")
MEDIA_PAIRS = tuple(f"{a}+{b}" for i, a in enumerate(MEDIA_TYPES) for b in MEDIA_TYPES[i:])
_TOKEN = re.compile(r"[a-z0-9@+.]{2,}")
_GEOHASH = "0123456789bcdefghjkmnpqrstuvwxyz"


@dataclass(frozen=True)
class PairItem:
    """What the model knows about one evidence item: claimed metadata plus content-analysis outputs."""

    evidence_id: str
    timestamp: datetime | None = None
    lat: float | None = None
    lon: float | None = None
    device_id: str | None = None
    user_id: str | None = None
    file_hash: str | None = None
    media_type: str | None = None
    entities: frozenset[str] = field(default_factory=frozenset)  # "TYPE:normalised"
    objects: frozenset[str] = field(default_factory=frozenset)
    text: str = ""
    phash: str | None = None  # 16 hex digits


METADATA_FEATURES = (
    "dt_s",
    "log_dt",
    "same_day",
    "ts_both",
    "dist_m",
    "log_dist",
    "same_gh6",
    "same_gh7",
    "loc_both",
    "same_device",
    "device_both",
    "same_user",
    "user_both",
    "same_hash",
)
CONTENT_FEATURES = (
    "phash_ham",
    "phash_both",
    "text_cos",
    "text_both",
    "shared_entities",
    "shared_plate",
    "shared_phone",
    "entities_both",
    "obj_jaccard",
    "obj_both",
    *(f"media_{p}" for p in MEDIA_PAIRS),
)
FEATURES = METADATA_FEATURES + CONTENT_FEATURES
FLAG_FEATURES = tuple(f for f in FEATURES if f.endswith("_both"))


def haversine_m(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * EARTH_RADIUS_M * math.asin(min(1.0, math.sqrt(a)))


def geohash(lat: float, lon: float, precision: int) -> str:
    lat_r, lon_r = [-90.0, 90.0], [-180.0, 180.0]
    out: list[str] = []
    bits, ch, even = 0, 0, True
    while len(out) < precision:
        rng, val = (lon_r, lon) if even else (lat_r, lat)
        mid = (rng[0] + rng[1]) / 2
        if val >= mid:
            ch, rng[0] = (ch << 1) | 1, mid
        else:
            ch, rng[1] = ch << 1, mid
        even, bits = not even, bits + 1
        if bits == 5:
            out.append(_GEOHASH[ch])
            bits, ch = 0, 0
    return "".join(out)


def _tf(text: str) -> Counter[str]:
    return Counter(_TOKEN.findall(text.lower()))


def text_cosine(a: str, b: str) -> float:
    ta, tb = _tf(a), _tf(b)
    if not ta or not tb:
        return NAN
    dot = sum(v * tb[k] for k, v in ta.items())
    return dot / math.sqrt(sum(v * v for v in ta.values()) * sum(v * v for v in tb.values()))


def _same(a: str | None, b: str | None) -> float:
    return NAN if not a or not b else float(a == b)


def pair_features(a: PairItem, b: PairItem) -> dict[str, float]:
    """Symmetric in a and b."""
    f: dict[str, float] = dict.fromkeys(FEATURES, NAN)
    if a.timestamp is not None and b.timestamp is not None:
        dt = abs((a.timestamp - b.timestamp).total_seconds())
        f.update(dt_s=dt, log_dt=math.log10(1 + dt), same_day=float(a.timestamp.date() == b.timestamp.date()))
    f["ts_both"] = float(a.timestamp is not None and b.timestamp is not None)
    if None not in (a.lat, a.lon, b.lat, b.lon):
        if a.lat is None or a.lon is None or b.lat is None or b.lon is None:  # for the type checker
            raise AssertionError
        d = haversine_m(a.lat, a.lon, b.lat, b.lon)
        f.update(
            dist_m=d,
            log_dist=math.log10(1 + d),
            same_gh6=float(geohash(a.lat, a.lon, 6) == geohash(b.lat, b.lon, 6)),
            same_gh7=float(geohash(a.lat, a.lon, 7) == geohash(b.lat, b.lon, 7)),
            loc_both=1.0,
        )
    else:
        f["loc_both"] = 0.0
    f["same_device"] = _same(a.device_id, b.device_id)
    f["device_both"] = float(bool(a.device_id and b.device_id))
    f["same_user"] = _same(a.user_id, b.user_id)
    f["user_both"] = float(bool(a.user_id and b.user_id))
    f["same_hash"] = 0.0 if not a.file_hash or not b.file_hash else float(a.file_hash == b.file_hash)

    if a.phash and b.phash:
        f["phash_ham"] = float(bin(int(a.phash, 16) ^ int(b.phash, 16)).count("1"))
    f["phash_both"] = float(bool(a.phash and b.phash))
    f["text_cos"] = text_cosine(a.text, b.text)
    f["text_both"] = float(not math.isnan(f["text_cos"]))
    if a.entities and b.entities:
        shared = a.entities & b.entities
        f.update(
            shared_entities=float(len(shared)),
            shared_plate=float(sum(e.startswith("PLATE:") for e in shared)),
            shared_phone=float(sum(e.startswith(("PHONE:", "UPI:", "IMEI:")) for e in shared)),
        )
    f["entities_both"] = float(bool(a.entities and b.entities))
    if a.objects and b.objects:
        f["obj_jaccard"] = len(a.objects & b.objects) / len(a.objects | b.objects)
    f["obj_both"] = float(bool(a.objects and b.objects))
    ma, mb = sorted(
        (a.media_type or "", b.media_type or ""),
        key=lambda m: (m not in MEDIA_TYPES, MEDIA_TYPES.index(m) if m in MEDIA_TYPES else 0),
    )
    for p in MEDIA_PAIRS:
        f[f"media_{p}"] = float(p == f"{ma}+{mb}")
    return f


def vector(f: dict[str, float], names: tuple[str, ...] = FEATURES) -> list[float]:
    return [f[n] for n in names]
